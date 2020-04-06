SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUNMD_SetAgentContact] (
    /*
		EXEC [apiSet].[SUNMD_SetAgentContact]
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
	   @sRowID	  BIGINT	  = 0,
	   @sNow		  DATETIME2 = dbo.fnUTC8Now(),
	   @sActionType	CHAR(1);

    --For VS DBML/EDMX
	--SELECT @sRowID AS RowID; RETURN;

    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SUNMD_SetAgentContact
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wDeptRid BIGINT,
			wTeamRid BIGINT,
			wContactMethod VARCHAR(10),
			wContactCategory varchar(20),
			wContactPersonRid BIGINT,
			wContactNumber VARCHAR(20),
			wContactLocation NVARCHAR(100),
			wContactDateTime DATETIME2(7),
			wContactContent NVARCHAR(2000),
			wCurrCode varchar(3), 
			wExpenseAmt DECIMAL(18, 4),
			wTeamShare VARCHAR(200),
			wDeptShare VARCHAR(200),
			wRemark NVARCHAR(2000),
			wUpdBy BIGINT
		   );

	--檢查員工編號
	IF @pErrCode = 0 BEGIN
		SELECT @pErrCode = CASE WHEN COUNT(*) = 0 THEN 999 ELSE 0 END
			  ,@pErrMsg = CASE WHEN COUNT(*) = 0 THEN N'找不到員工相關部門/小組' ELSE '' END
		FROM #sDataSet_SUNMD_SetAgentContact ssac
		INNER JOIN dbo.eTeamMembers tm ON tm.wUsrRID = ssac.wContactPersonRid
		WHERE tm.wStatus = 'A' AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
	END

	IF @pErrCode = 0 BEGIN
	SELECT @sActionType = CASE WHEN ISNULL(ac.RowID, -1) = -1 THEN 'I' ELSE 'U' END
	FROM #sDataSet_SUNMD_SetAgentContact AS ssac
	LEFT JOIN eAgentContact AS ac ON ac.RowID = ssac.RowID

    SET @pXML = (	SELECT TOP 1
				    ssac.RowID,
				    ssac.wAgentCodeIn,
				    wDeptRid = t.wDeptRID,
				    wTeamRid = tm.wTeamRID,
				    ssac.wContactMethod,
				    ssac.wContactCategory,
				    ssac.wContactPersonRid,
					ssac.wContactNumber,
					ssac.wContactLocation,
					ssac.wContactDateTime,
					ssac.wContactContent,
				    ssac.wCurrCode,
				    ssac.wExpenseAmt,
				    ssac.wTeamShare,
				    ssac.wDeptShare,
				    wRemark = ISNULL(ssac.wRemark, ''),
				    wUpdBy = ISNULL(mu.RowID, 1000000000)			    
				FROM #sDataSet_SUNMD_SetAgentContact AS ssac
				LEFT JOIN dbo.eTeamMembers tm ON tm.wUsrRID = ssac.wContactPersonRid
				LEFT JOIN dbo.mTeam t ON t.RowID = tm.wTeamRID AND t.wYearMth = tm.wYearMth
				LEFT JOIN dbo.mUsr mcu ON mcu.RowID = ssac.wContactPersonRid
				LEFT JOIN mUsr AS mu ON mu.RowID = ssac.wUpdBy
				WHERE tm.wStatus = 'A' AND (tm.wYearMth = '' OR tm.wYearMth = CONVERT(nvarchar(6), GETDATE(), 112))
				FOR XML RAW('Record'), ROOT('DataSet')
			 );

    --SELECT @pXML;

    --INSERT INTO @sRtn
    EXEC spa.SetAgentContact @pXML = @pXML, -- xml
		@pActionType = @sActionType,
        @pMainCompNo = NULL, -- int
        @pNonceToken = '', -- varchar(64)
        @pErrCode = @pErrCode OUTPUT, -- int
        @pErrMsg = @pErrMsg OUTPUT, -- nvarchar(200)
		@pReturnRID = @sRowID OUTPUT
	END

    SELECT @sRowID; RETURN;
    

    EXEC sp_xml_removedocument @sDocHandle;

END;
GO
