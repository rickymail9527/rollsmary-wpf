SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUNMD_SetAgentDatingParticipant] (
    /*
		EXEC [apiSet].[SUNMD_SetAgentDatingParticipant] 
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
    INTO #sDataSet_SetContactTranParticipant
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  
			RowID BIGINT, 
			wContactTranRid BIGINT, 
			wAgentCodeIn VARCHAR(14), 
			wParticipated CHAR(1), 
			wStatus CHAR(1), 
			wCrtDt DATETIME2, 
			wCrtBy BIGINT, 
			wUpdDt DATETIME2, 
			wUpdBy BIGINT
		   );

	SELECT @sActionType = CASE WHEN ISNULL(ctp.RowID, -1) = -1 THEN 'I' ELSE 'U' END
	FROM #sDataSet_SetContactTranParticipant AS sctp
	LEFT JOIN CRM.dbo.eContactTranParticipant AS ctp ON sctp.RowID = ctp.RowID

    SET @pXML = (	SELECT TOP 1
				    sctp.RowID,
				    sctp.wContactTranRid,
				    sctp.wAgentCodeIn,
				    sctp.wParticipated,
				    sctp.wStatus,
					wCrtDt = CASE WHEN @sActionType = 'I' THEN dbo.fnUTC8Now() ELSE d.wCrtDt END,
				    wCrtBy = ISNULL(mcu.RowID, 1000000000),
					wUpdDt = dbo.fnUTC8Now() ,
					wUpdBy = ISNULL(mu.RowID, 1000000000)			    
				FROM #sDataSet_SetContactTranParticipant AS sctp
				LEFT JOIN CRM.dbo.eContactTranParticipant d ON d.RowID = sctp.RowID
				LEFT JOIN dbo.mUsr AS mu ON mu.RowID = sctp.wUpdBy
				LEFT JOIN dbo.mUsr AS mcu ON mcu.RowID = sctp.wCrtBy
				FOR XML RAW('Record'), ROOT('DataSet')
			 );

   -- SELECT @pXML;

    INSERT INTO @sRtn
    EXEC CRM.spa.SetContactTranParticipant @pXML = @pXML, -- xml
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
