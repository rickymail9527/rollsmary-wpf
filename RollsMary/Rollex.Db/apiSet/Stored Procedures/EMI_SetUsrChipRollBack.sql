	/**** Withdraw UsrChipTran ****/
CREATE PROCEDURE [apiSet].[EMI_SetUsrChipRollBack]
	(
	  @pTxToken VARCHAR(200),
	  @pErrCode INT = 0 OUTPUT,
	  @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;
		SET FMTONLY OFF;       	

		DECLARE
			@sGuid VARCHAR(30),
			@sNow DATETIME2 = dbo.fnUTC8Now(),
			@sThisTableName VARCHAR(50) = 'eUsrChipTran', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,			
			@pMainCompNo INT = 95,
			@pMainCageCodeIn VARCHAR(14) = '9500000001',
			@pMainCounter VARCHAR(2) = '1';

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';

		BEGIN TRY			
				
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;


			SELECT
				@sGuid = eart.wGuid
			FROM
				dbo.eApiReceiveTran AS eart
			WHERE
				eart.wApiName = 'EMI/V1/PerformExpense'
				AND eart.wCheckKey = @pTxToken;

			--SELECT @sGuid;

            IF ( ISNULL(@sGuid, '') = '' )
				BEGIN
					RAISERROR ('Invalid TxToken;', 16, 1);     
				END;

			EXEC spa.SetTransferCentreRollBack @pMainCompNo, @pMainCageCodeIn, @pMainCounter, 'EMI', '', @sGuid, 'N', 'Y', 1000000000, 1000000000, '', 'Y', @pErrCode OUTPUT, @pErrMsg OUTPUT;

			IF ( @pErrCode != 0 )
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END;
			
			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;
			
		END TRY
		BEGIN CATCH
			DECLARE
				@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);
	        
			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);
			
			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;
	        
	        -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;
	
	END;