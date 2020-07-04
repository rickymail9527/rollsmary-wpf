SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditTranPresetAmtDateExtend] (	
	@pXML			XML,
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
		@sBeginTranCount			INT = 0,
	    @sDocHandle					INT,
		@sCreditTranPresetXMLNew    XML,  --TranLog
		@sCreditTranPresetXMLOrg    XML,  --TranLog
		@sNow						DATE,
		@sLoopStart					INT,
		@sAgentCodeIn				VARCHAR(14)

	DECLARE @sReturnRowID TABLE (
	    RowID	BIGINT
	)

	--For VS DBML/EDMX
	--SELECT * FROM @sReturnRowID; RETURN;

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	SET @sNow = dbo.fnUTC8Now();

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eCreditTranPreset
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	    *
	INTO
	    #sDataSet_SetCreditTranPresetAmountDateExtension
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wAgentCodeIn VARCHAR(14), wCurrCode VARCHAR(3), wStatus CHAR(1), wCreditStartDate DATE, wCreditEndDate DATE, 
		wCreditCapitalAmt NUMERIC(18,4), wURemark VARCHAR(20), wCreditCapitalAmt_Org NUMERIC(18,4), wURemark_Org VARCHAR(20), wRemark NVARCHAR(1000), wUpdBy BIGINT, wUpdDt DATETIME2,
		wAuthBy BIGINT,
		wCreditAppRid BIGINT -- For update CreditApplication
	)

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	    END
		SELECT @sAgentCodeIn = wAgentCodeIn FROM #sDataSet_SetCreditTranPresetAmountDateExtension
		-- Delete the latest record in eCreditTranPreset first
		DECLARE @sDelXML XML, @sDelRowID BIGINT
		SELECT TOP 1 @sDelRowID = RowID FROM dbo.eCreditTranPreset WHERE wStatus = 'A' AND wAgentCodeIn = @sAgentCodeIn ORDER BY wUpdDt DESC
		IF NOT EXISTS(SELECT @sDelRowID)
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'沒有最新的臨時額紀錄，不能繼續操作'
			RAISERROR(@pErrMsg, 11, 1)
		END	

		-- If the most updated record exists, delete the record first
		SET @sDelXML = (
			SELECT TOP 1 RowID, wCompNo , wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, 
			wCreditCapitalAmt, wURemark, wCreditCapitalAmt_Org, wURemark_Org, wRemark, wUpdBy, wUpdDt, wAuthBy 
			FROM dbo.eCreditTranPreset WHERE wStatus = 'A' AND wAgentCodeIn = @sAgentCodeIn  ORDER BY wUpdDt DESC
			FOR XML RAW('Record'), ROOT ('DataSet')
		);

		-- Catch the deleted RowID
		INSERT INTO @sReturnRowID
		(
		    RowID
		)
		EXEC [spa].[SetCreditTranPreset] @sDelXML, 'D', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
		IF (@pErrCode != 0)
		BEGIN
			RAISERROR (@pErrMsg, 11, 1)
		END

		-- Delete the RowID first to ensure getting the rowID of the inserted row
		DELETE @sReturnRowID

		-- Insert the changed record into eCreditTranPreset
		INSERT INTO @sReturnRowID
		(
		    RowID
		)
		EXEC spa.SetCreditTranPreset @pXML, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT

		IF (@pErrCode != 0)
		BEGIN
			RAISERROR (@pErrMsg, 11, 1)
		END

		-- Return RowID affected
		SELECT
	        RowID
	    FROM
	        @sReturnRowID
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
		
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
