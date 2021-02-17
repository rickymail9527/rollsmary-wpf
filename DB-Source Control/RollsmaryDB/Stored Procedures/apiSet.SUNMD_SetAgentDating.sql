SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUNMD_SetAgentDating] (
    /*
		EXEC [apiSet].[SUNMD_SetAgentDating]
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
    INTO #sDataSet_SUNMD_SetAgentDating
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT, 
			wCompNo INT, 
			wContactType VARCHAR(30), 
			wContactTypeName NVARCHAR(100), 
			wRefNo VARCHAR(30), 
			wLocation NVARCHAR(50), 
			wCategoryCd VARCHAR(30), 
			wDeptCd VARCHAR(30), 
			wExpAmount NUMERIC(18,4), 
			wExpAmountCurrCode VARCHAR(3), 
			wDateFrom DATETIME2, 
			wDateTo DATETIME2, 
			wIsFullDay CHAR(1), 
			wContent NVARCHAR(200), 
			wContactStatus VARCHAR(20), 
			wCancelRemark NVARCHAR(500), 
			wStatus CHAR(1), 
			wCrtDt DATETIME2, 
			wCrtBy BIGINT, 
			wUpdDt DATETIME2, 
			wUpdBy BIGINT
		   );

	SELECT @sActionType = CASE WHEN ISNULL(ac.RowID, -1) = -1 THEN 'I' ELSE 'U' END
	FROM #sDataSet_SUNMD_SetAgentDating AS ssad
	LEFT JOIN CRM.dbo.eContactTran AS ac ON ac.RowID = ssad.RowID

    SET @pXML = (	SELECT TOP 1
				    ssad.RowID,
				    ssad.wCompNo,
				    ssad.wContactType,
				    ssad.wContactTypeName,
				    wRefNo = CASE WHEN @sActionType = 'I' THEN '' ELSE ac.wRefNo END,
				    ssad.wLocation,
				    ssad.wCategoryCd,
					ssad.wDeptCd,
					ssad.wExpAmount,
					ssad.wExpAmountCurrCode,
					ssad.wDateFrom,
				    ssad.wDateTo,
				    ssad.wIsFullDay,
				    ssad.wContent,
				    ssad.wContactStatus,
					ssad.wCancelRemark,
					ssad.wStatus,
					ssad.wCrtDt,
				    wCrtBy = ISNULL(mcu.RowID, 1000000000),
					ssad.wUpdDt,
					wUpdBy = ISNULL(mu.RowID, 1000000000)			    
				FROM #sDataSet_SUNMD_SetAgentDating AS ssad
				LEFT JOIN CRM.dbo.eContactTran AS ac ON ac.RowID = ssad.RowID
				LEFT JOIN dbo.mUsr AS mu ON mu.RowID = ssad.wUpdBy
				LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = ssad.wCrtBy
				FOR XML RAW('Record'), ROOT('DataSet')
			 );

   -- SELECT @pXML;

    INSERT INTO @sRtn
    EXEC CRM.spa.SetContactTran @pXML = @pXML, -- xml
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
