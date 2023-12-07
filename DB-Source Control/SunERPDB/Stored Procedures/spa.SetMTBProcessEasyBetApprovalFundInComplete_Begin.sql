SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMTBProcessEasyBetApprovalFundInComplete_Begin] (
/*
	版面：E城電投確認完成後的處理的最後步驟的Begin

*/
	@pTelebetTranDtlRID		BIGINT,
	@pUUID					VARCHAR(30),
    @pMainCompNo			INT,
	@pTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount				INT = 0,
		@sUpdDt							DATETIME2(7) = dbo.fnUTC8Now(),

		@sAdmissionID					BIGINT,
		@sAgentCodeIn					VARCHAR(14),
		@sCustomerRID					BIGINT,
		@sCurrCode						VARCHAR(3),
		@sRatio							NUMERIC(18,4),
		@sCapitalType					VARCHAR(10),
		@sAmount						NUMERIC(18,4)=0,
		@sAmountCash					NUMERIC(18,4)=0,
		@sAmountMarker					NUMERIC(18,4)=0,
		@sRefRID						BIGINT,

		@sAssignPointRtnRowID			BIGINT
--/*
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	--2019-07-17 現在E城的SP, 預設COMPNO 如果不是30的成30  例如說拿ROWID 的
	SET @pMainCompNo = 34;

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF @pTelebetTranDtlRID > 0 --整個Flow完成才派點出去
		BEGIN
			SELECT 
				@sRatio = twt.Ratio, --直接用錢包的Ratio update到TelebetTran的Ratio
				@sCapitalType = twt.CapitalType
			FROM dbo.TelebetWalletTran twt
			WHERE twt.UUIDChipB = @pUUID

			SELECT @sAdmissionID = ttd.AdmissionID,
					@sAgentCodeIn = tt.AgentCodeIn,
					@sCustomerRID = tt.CustomerRID,
					@sCurrCode = tt.CurrCode,
					@sAmount = ttd.Amount,
					@sRefRID = ttd.RefRID
			FROM dbo.TelebetTranDtl ttd
			INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID
			WHERE ttd.RowID =  @pTelebetTranDtlRID

			IF (@sCapitalType = 'CHIPB')
			BEGIN
				SET @sAmountCash = @sAmount
			END
			ELSE IF (@sCapitalType = 'MARKER')
			BEGIN
				SET @sAmountMarker = @sAmount
			END
			
			--分配點數
			EXEC apiSet.MTB_ActionEasybetFundInAssignPoint @pRowID = @pTelebetTranDtlRID,                                     -- bigint
			                                               @pAdmissionID = @sAdmissionID,                               -- bigint
			                                               @pAgentCodeIn = @sAgentCodeIn,                              -- varchar(14)
			                                               @pCustomerRID = @sCustomerRID,                               -- bigint
			                                               @pCurrCode = @sCurrCode,                                 -- varchar(3)
			                                               @pRatio = @sRatio,                                  -- numeric(18, 4)
			                                               @pAmountCash = @sAmountCash,                             -- numeric(18, 4)
			                                               @pAmountMarker = @sAmountMarker,                           -- numeric(18, 4)
			                                               @pRefRID = @sRefRID,                                    -- bigint
			                                               @pTestMode = 0,                                  -- int
			                                               @pErrCode = @pErrCode OUTPUT,                    -- int
			                                               @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
			                                               @pTelebetTranDtlRID = @sAssignPointRtnRowID OUTPUT -- bigint
			
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		ELSE
		BEGIN
			RAISERROR (N'Error Parameter', 16, 1);
		END

        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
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
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

		   
--*/
END




GO
