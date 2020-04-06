SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spa].[SetCounterRolling_Offline]

	/*
		版面:帳房轉碼

		轉碼按需要 提存
	*/

	@pMainCompNo			INT,
	@pRollingXML			XML,
	@pOperateTranDtlXML		XML = NULL,
	@pTransferXML			XML,
	@pNonceToken			VARCHAR(64), 
	@pTryRun				CHAR(1),
	@pGUID					VARCHAR(30) OUTPUT,
	@pIsTransfer			CHAR(1) = 'N',
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,
	@pRollTranRID			BIGINT = 0 OUTPUT,
	@pRollTranDtlRID        BIGINT = 0 OUTPUT,
	@pOfflineParamUpdateXML	XML OUTPUT,
	@pOfflineRIDMappingXML	XML OUTPUT

AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @Result AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action

	)
	-- SELECT * FROM  @Result	RETURN

	DECLARE @sBeginTranCount INT = 0

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';
	
	
	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

			IF @pIsTransfer = 'Y'
			BEGIN -- SetTransferCentre

				EXEC spa.SetTransferCentre
					@pXML = @pTransferXML, -- xml
					@pTryRun = @pTryRun, -- char(1)
					@pNonceToken = @pNonceToken, -- varchar(64)
					@pRtnTable = 'Y', -- char(1)
					@pGUID = @pGUID, -- varchar(30)
					@pErrCode = @pErrCode out, -- int
					@pErrMsg = @pErrMsg out-- nvarchar(200)			

					IF @pErrCode > 0 BEGIN
						RAISERROR ('', 16, 1);
					END	
			END

			IF @pTryRun = 'N' OR @pIsTransfer = 'N'
			BEGIN
				BEGIN -- SetRolling
		
					EXEC spa.SetRolling_Offline
						@pMainCompNo = @pMainCompNo, -- int
					    @pXML = @pRollingXML, -- xml
						@pOperateTranDtlXML = @pOperateTranDtlXML,
					    @pErrCode = @pErrCode OUT, -- int
					    @pErrMsg =	@pErrMsg OUT, -- nvarchar(200)
					    @pRollTranRID = @pRollTranRID OUT, -- bigint
					    @pRollTranDtlRID = @pRollTranDtlRID OUT, -- bigint
					    @pOfflineParamUpdateXML = @pOfflineParamUpdateXML OUT, -- XML
						@pOfflineRIDMappingXML = @pOfflineRIDMappingXML OUT -- XML				    				

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END	
				END
		

			END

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


		

END
GO
