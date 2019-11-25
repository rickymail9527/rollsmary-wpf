SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [telb].[SCMv3_ActionEasybetPointReturnToAgent] (
	@pAgentCodeIn			VARCHAR(14),
	@pCurrCode				VARCHAR(3),
	@pRatio					NUMERIC(18,4),
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
		@sBeginTranCount INT = 0,
		@sXMLStr NVARCHAR(MAX) = '',
		@pUUID VARCHAR(30),
		@sTotalWalletAmt NUMERIC(18, 4)

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		BEGIN -- Cal Result

			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN;
			END;

			SELECT @sTotalWalletAmt = SUM(twb.Amount) 
			FROM SUNERP.dbo.TelebetWalletBal twb
			WHERE twb.AgentCodeIn = @pAgentCodeIn
				AND twb.CurrCode = @pCurrCode
				AND twb.Ratio = @pRatio

			IF(@sTotalWalletAmt > 0)
			BEGIN 
				SELECT @sXMLStr = (
							SELECT 
								@pAgentCodeIn AS AgentCodeIn,
								@sTotalWalletAmt AS Amount,
								@pCurrCode AS CurrCode,
								N'' AS Remark,
								@pRatio AS Ratio
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

				EXEC SUNERP.spa.SetTelebetWalletCashout @pXML = @sXMLStr,                 -- xml
														@pMainCompNo = 97,             -- int
														@pMainCageCodeIn = '9700000001',        -- varchar(14)
														@pMainCounter = '1',           -- varchar(2)
														@pNonceToken = '',            -- varchar(64)
														@pUpdBy = 1000000000,                  -- bigint
														@pAuthBy = 1000000000,                 -- bigint
														@pTryRun = 'N',                -- char(1)
														@pErrCode = @pErrCode OUTPUT, -- int
														@pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
														@pUUID = @pUUID OUTPUT        -- varchar(30)
			END
			IF @sBeginTranCount = 0
				AND @@trancount > 0
			BEGIN
				COMMIT
			END
			--*/
		END 
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog 97,
			97,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sTeleBetOverfloatPointData') IS NOT NULL
	DROP TABLE #sTeleBetOverfloatPointData
	IF OBJECT_ID('tempdb..#sTeleBetCapitalData') IS NOT NULL
	DROP TABLE #sTeleBetCapitalData
	IF OBJECT_ID('tempdb..#sTeleBetTranData') IS NOT NULL
	DROP TABLE #sTeleBetTranData
END

GO
