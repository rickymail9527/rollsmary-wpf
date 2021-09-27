SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUNMD_SetAgentDatingTaskSheet] (
    /*
		EXEC [apiSet].[SUNMD_SetAgentDatingTaskSheet] 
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
    INTO #sDataSet_SetTaskSheet
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT, wCompNo INT, wCounterRid BIGINT, wDeptCd VARCHAR(30), wUsrRid BIGINT, wDate DATE, wTaskType VARCHAR(30),  
			wSubTaskType VARCHAR(30), wIsInhouse CHAR(1), wContent NVARCHAR(4000), wRemark NVARCHAR(500),  
			wRelateAgentCodeIn VARCHAR(14), wRelatedType VARCHAR(30), wRelatedRid BIGINT, wHasDoc CHAR(1),  
			wStatus CHAR(1), wCrtDt DATETIME2, wCrtBy BIGINT, wUpdDt DATETIME2, wUpdBy BIGINT, 
			wFollowUpDt DATETIME2, wFollowUpBy BIGINT, wTaskSheetStatus VARCHAR(30)
		   );

	--檢查員工編號
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 999 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) = 0 THEN N'找不到員工相關部門/小組' ELSE '' END
		FROM #sDataSet_SetTaskSheet sts
		INNER JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sts.wUsrRid
		WHERE tm.wStatus = 'A' AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
	END

	SELECT @sActionType = CASE WHEN ISNULL(ctu.RowID, -1) = -1 THEN 'I' ELSE 'U' END
	FROM #sDataSet_SetTaskSheet AS sts
	LEFT JOIN CRM.dbo.eTaskSheet AS ctu ON sts.RowID = ctu.RowID

    SET @pXML = (	SELECT TOP 1
				    sts.RowID,
				    wCompNo = sc.wRollexCompNo , --wCompNo
				    sts.wCounterRid,
				    wDeptCd = de.wCode,
				    sts.wUsrRid,
					sts.wDate,
					sts.wTaskType,
					sts.wSubTaskType,
					sts.wIsInhouse,
					sts.wContent,
					sts.wRemark,
					sts.wRelateAgentCodeIn,
					wRelatedType = 'eContactTran',
					sts.wRelatedRid,
					sts.wHasDoc,
					sts.wStatus,
					wCrtDt = CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE ts.wCrtDt END,
				    wCrtBy = ISNULL(mcu.RowID, 1000000000),
					wUpdDt = dbo.fnUTC8Now() ,
					wUpdBy = ISNULL(mu.RowID, 1000000000)	,
					wFollowUpDt = CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE ts.wFollowUpDt END,
					wFollowUpBy = CASE WHEN @sActionType = 'I' THEN ISNULL(mu.RowID, 1000000000) ELSE ts.wFollowUpBy END,
					sts.wTaskSheetStatus    
				FROM #sDataSet_SetTaskSheet AS sts
				LEFT JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sts.wUsrRid 
					AND tm.wStatus = 'A' 
					AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
				LEFT JOIN dbo.mTeam t ON t.RowID = tm.wTeamRID
				LEFT JOIN dbo.mDepartment de ON de.RowID = t.wDeptRID
				LEFT JOIN CRM.dbo.eTaskSheet ts ON ts.RowID = sts.RowID
				LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = sts.wCounterRid AND sc.wStatus = 'A'
				LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sts.wUpdBy
				LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = sts.wCrtBy
				FOR XML RAW('Record'), ROOT('DataSet')
			 );

   -- SELECT @pXML;

    INSERT INTO @sRtn
    EXEC CRM.spa.SetTaskSheet @pXML = @pXML, -- xml
		@pActionType = @sActionType,
        @pMainCompNo = NULL, -- int
        @pNonceToken = '', -- varchar(64)
		@pReturnResultSet = 'Y' ,
        @pErrCode = @pErrCode OUTPUT, -- int
        @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

    SELECT RowID from @sRtn; RETURN; 
    

    EXEC sp_xml_removedocument @sDocHandle;

END;
GO
