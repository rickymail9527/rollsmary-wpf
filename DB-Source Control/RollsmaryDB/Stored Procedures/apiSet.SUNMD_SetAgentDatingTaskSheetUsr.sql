SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUNMD_SetAgentDatingTaskSheetUsr] (
    /*
		EXEC [apiSet].[SUNMD_SetAgentDatingUsr] 
	*/
    @pXML AS  XML,
    @pErrCode INT		   = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE
	   @sDocHandle	  INT,
	   @sActionType	CHAR(1);

	DECLARE @sRtn TABLE (RowID BIGINT);

	--For VS DBML/EDMX
    --SELECT RowID FROM @sRtn AS sr; RETURN;

    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_TaskSheetUsr
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			[RowID] BIGINT ,
			[wTaskSheetRid] BIGINT ,
			[wUsrRid] BIGINT ,
	        [wStatus] CHAR(1) ,
	        [wDeptCd] VARCHAR(30) ,
	        [wRemark] NVARCHAR(500),
	        [wCrtDt] DATETIME2(7) ,
	        [wCrtBy] BIGINT ,
	        [wUpdDt] DATETIME2(7) ,
	        [wUpdBy] BIGINT
		   );

	--檢查員工編號
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 999 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) = 0 THEN N'找不到員工相關部門/小組' ELSE '' END
		FROM #sDataSet_TaskSheetUsr stsu
		INNER JOIN dbo.eTeamMembers tm ON tm.wUsrRID = stsu.wUsrRid
		WHERE tm.wStatus = 'A' AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
	END

	SELECT @sActionType = CASE WHEN ISNULL(ctu.RowID, -1) = -1 THEN 'I' ELSE 'U' END
	FROM #sDataSet_TaskSheetUsr AS sts
	LEFT JOIN CRM.dbo.eTaskSheetUsr AS ctu ON sts.RowID = ctu.RowID

    SET @pXML = (	SELECT TOP 1
				    sts.RowID,
				    sts.wTaskSheetRid,
					sts.wUsrRid,
					sts.wStatus,
				    wDeptCd = de.wCode,
					sts.wRemark,					
					wCrtDt = CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE tsu.wCrtDt END,
				    wCrtBy = ISNULL(mcu.RowID, 1000000000),
					wUpdDt = dbo.fnUTC8Now() ,
					wUpdBy = ISNULL(mu.RowID, 1000000000)
				FROM #sDataSet_TaskSheetUsr AS sts
				LEFT JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sts.wUsrRid 
					AND tm.wStatus = 'A' 
					AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
				LEFT JOIN dbo.mTeam t ON t.RowID = tm.wTeamRID
				LEFT JOIN dbo.mDepartment de ON de.RowID = t.wDeptRID
				LEFT JOIN CRM.dbo.eTaskSheetUsr tsu ON tsu.RowID = sts.RowID
				LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sts.wUpdBy
				LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = sts.wCrtBy
				FOR XML RAW('Record'), ROOT('DataSet')
			 );

   -- SELECT @pXML;

    INSERT INTO @sRtn
    EXEC CRM.spa.SetTaskSheetUsr @pXML = @pXML, -- xml
		@pActionType = @sActionType,
		@pReturnResultSet = 'Y',
        @pMainCompNo = NULL, -- int
        @pErrCode = @pErrCode OUTPUT, -- int
        @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

    SELECT RowID from @sRtn; RETURN; 
    

    EXEC sp_xml_removedocument @sDocHandle;

END;
GO
