SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUNMD_SetAgentDatingUsr] (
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
    INTO #sDataSet_SetContactTranUsr
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT, 
			wContactTranRid BIGINT, 
			wUsrRid BIGINT, 
			wDeptCd VARCHAR(30), 
			wStatus CHAR(1), 
			wCrtDt DATETIME2, 
			wCrtBy BIGINT, 
			wUpdDt DATETIME2, 
			wUpdBy BIGINT
		   );

	--檢查員工編號
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 999 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) = 0 THEN N'找不到員工相關部門/小組' ELSE '' END
		FROM #sDataSet_SetContactTranUsr sctu
		INNER JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sctu.wUsrRid
		WHERE tm.wStatus = 'A' AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
	END

	IF @pErrCode = 0 BEGIN
	SELECT @sActionType = CASE WHEN ISNULL(ctu.RowID, -1) = -1 THEN 'I' ELSE 'U' END
	FROM #sDataSet_SetContactTranUsr AS sctu
	LEFT JOIN CRM.dbo.eContactTranUsr AS ctu ON sctu.RowID = ctu.RowID

    SET @pXML = (	SELECT TOP 1
				    sctu.RowID,
				    sctu.wContactTranRid,
				    sctu.wUsrRid,
				    wDeptCd = de.wCode,
				    sctu.wStatus,
					wCrtDt = CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE d.wCrtDt END,
				    wCrtBy = ISNULL(mcu.RowID, 1000000000),
					wUpdDt = dbo.fnUTC8Now() ,
					wUpdBy = ISNULL(mu.RowID, 1000000000)			    
				FROM #sDataSet_SetContactTranUsr AS sctu
				LEFT JOIN dbo.eTeamMembers tm ON tm.wUsrRID = sctu.wUsrRid 
					AND tm.wStatus = 'A' 
					AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
				LEFT JOIN dbo.mTeam t ON t.RowID = tm.wTeamRID
				LEFT JOIN dbo.mDepartment de ON de.RowID = t.wDeptRID
				LEFT JOIN CRM.dbo.eContactTranUsr d ON d.RowID = sctu.RowID
				LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sctu.wUpdBy
				LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = sctu.wCrtBy
				FOR XML RAW('Record'), ROOT('DataSet')
			 );

   -- SELECT @pXML;

    INSERT INTO @sRtn
    EXEC CRM.spa.SetContactTranUsr @pXML = @pXML, -- xml
		@pActionType = @sActionType,
        @pMainCompNo = NULL, -- int
        @pNonceToken = '', -- varchar(64)
		@pReturnResultSet = 'Y' ,
        @pErrCode = @pErrCode OUTPUT, -- int
        @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
	END

    SELECT RowID from @sRtn; RETURN; 
    

    EXEC sp_xml_removedocument @sDocHandle;

END;
GO
