SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessEasyBetApprovalFundInComplete_Begin] (
/*
	版面：E城電投確認完成後的處理的最後步驟的Begin
	2019-07-17 現在E城的SP, 預設COMPNO 如果不是30的成30  例如說拿ROWID 的

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.SetProcessEasyBetApprovalFundInComplete_Begin @pTelebetTranDtlRID = 34000000010155,      -- bigint
														 @pUUIDChipB = '20190318115005088_3400_STC',
														 @pUUIDMarker = '',
														 @pTelebetWalletTranRID = 34000000010060,
														 @pIsFundInComplete = 'Y',
														 @pUpdBy = 1000000000,
														 @pMainCompNo = 34,             -- int
														 @pTestMode = 0,               -- int
														 @pNonceToken = '',            -- varchar(64)
														 @pErrCode = @pErrCode OUTPUT, -- int
														 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

*/
	@pTelebetTranDtlRID		BIGINT,
	@pUUIDChipB				VARCHAR(30),
	@pUUIDMarker			VARCHAR(30),
	@pTelebetWalletTranRID	BIGINT,
	@pIsFundInComplete		VARCHAR(1) = 'N',
	@pUpdBy					BIGINT,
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
		@sXMLProcessTelebetWalletTran	XML,

		@sAdmissionID					BIGINT,
		@sAgentCodeIn					VARCHAR(14),
		@sCustomerRID					BIGINT,
		@sCurrCode						VARCHAR(3),
		@sRatio							NUMERIC(18,4),
		@sAmount						NUMERIC(18,4),
		@sRefRID						BIGINT,

		@sAssignPointRtnRowID			BIGINT

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	--2019-07-17 現在E城的SP, 預設COMPNO 如果不是30的成30  例如說拿ROWID 的
	SET @pMainCompNo = 30;

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		--一定需要有錢包記錄，否則沒有意義
		IF(@pTelebetWalletTranRID > 0 AND (ISNULL(@pUUIDChipB,'') <> '' OR ISNULL(@pUUIDMarker,'') <> ''))
		BEGIN
			--@pUUIDChipB 和 @pUUIDMarker 正常一次只有一個不為空
			IF ISNULL(@pUUIDMarker,'') <> ''
			BEGIN
				SET @sXMLProcessTelebetWalletTran = (
					SELECT  twt.RowID,
							twt.CompNo,
							twt.CageCodeIn,
							twt.CageDate,
							twt.CageShift,
							twt.PitDate,
							twt.CrtTimestamp,
							twt.AgentCodeIn,
							twt.TranType,
							twt.ActionType,
							twt.StoreType,
							twt.CapitalType,
							twt.CurrCode,
							twt.Ratio,
							twt.Amount,
							twt.AmountC,
							twt.AmountS,
							twt.AmountI,
							twt.AmountCI,
							twt.AmountMI,
							twt.SysStatus, --因為出M的時候還沒存錢到柴戶口，所以這個時候還不能為C
							twt.Remark,
							twt.UUID,
							twt.UUIDChipB,
							@pUUIDMarker AS UUIDMarker,
							@pUpdBy AS UpdBy,
							@sUpdDt AS UpdDT,
							twt.AuthBy,
							'U' AS RecordState,
							0 AS TelebetTranDtlRID --這個地方不需要傳
					FROM dbo.TelebetWalletTran twt
					WHERE twt.RowID = @pTelebetWalletTranRID
					FOR XML RAW('Record'),ROOT('DataSet')
				)

				--更新錢包記錄，錢包操作完成
				EXEC spa.SetProcessTelebetWalletTran @pXML = @sXMLProcessTelebetWalletTran,                 -- xml
													 @pMainCompNo = @pMainCompNo,             -- int
													 @pTestMode = @pTestMode,               -- int
													 @pNonceToken = @pNonceToken,            -- varchar(64)
													 @pReturnResultSet = 'N',       -- char(1)
													 @pErrCode = @pErrCode OUTPUT, -- int
													 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END

			IF ISNULL(@pUUIDChipB,'') <> ''
			BEGIN
				SET @sXMLProcessTelebetWalletTran = (
					SELECT  twt.RowID,
							twt.CompNo,
							twt.CageCodeIn,
							twt.CageDate,
							twt.CageShift,
							twt.PitDate,
							twt.CrtTimestamp,
							twt.AgentCodeIn,
							twt.TranType,
							twt.ActionType,
							twt.StoreType,
							twt.CapitalType,
							twt.CurrCode,
							twt.Ratio,
							twt.Amount,
							twt.AmountC,
							twt.AmountS,
							twt.AmountI,
							twt.AmountCI,
							twt.AmountMI,
							IIF(@pIsFundInComplete = 'Y','C',twt.SysStatus) AS SysStatus,
							twt.Remark,
							twt.UUID,
							@pUUIDChipB AS UUIDChipB,
							twt.UUIDMarker,
							@pUpdBy AS UpdBy,
							@sUpdDt AS UpdDT,
							twt.AuthBy,
							'U' AS RecordState,
							@pTelebetTranDtlRID AS TelebetTranDtlRID
					FROM dbo.TelebetWalletTran twt
					WHERE twt.RowID = @pTelebetWalletTranRID
					FOR XML RAW('Record'),ROOT('DataSet')
				)

				--更新錢包記錄，錢包操作完成
				EXEC spa.SetProcessTelebetWalletTran @pXML = @sXMLProcessTelebetWalletTran,                 -- xml
													 @pMainCompNo = @pMainCompNo,             -- int
													 @pTestMode = @pTestMode,               -- int
													 @pNonceToken = @pNonceToken,            -- varchar(64)
													 @pReturnResultSet = 'N',       -- char(1)
													 @pErrCode = @pErrCode OUTPUT, -- int
													 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END

			IF @pIsFundInComplete = 'Y' AND @pTelebetTranDtlRID > 0 --整個Flow完成才派點出去
			BEGIN
				SELECT @sRatio = twt.Ratio --直接用錢包的Ratio update到TelebetTran的Ratio
				FROM dbo.TelebetWalletTran twt
				WHERE twt.RowID = @pTelebetWalletTranRID

				SELECT @sAdmissionID = ttd.AdmissionID,
					   @sAgentCodeIn = tt.AgentCodeIn,
					   @sCustomerRID = tt.CustomerRID,
					   @sCurrCode = tt.CurrCode,
					   @sAmount = ttd.Amount,
					   @sRefRID = ttd.RefRID
				FROM dbo.TelebetTranDtl ttd
				INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID
				WHERE ttd.RowID =  @pTelebetTranDtlRID
			
				--分配點數
				EXEC apiSet.SCM_ActionEasybetFundInAssignPoint @pRowID = @pTelebetTranDtlRID,                                     -- bigint
															   @pAdmissionID = @sAdmissionID,                               -- bigint
															   @pAgentCodeIn = @sAgentCodeIn,                              -- varchar(14)
															   @pCustomerRID = @sCustomerRID,                               -- bigint
															   @pCurrCode = @sCurrCode,                                 -- varchar(3)
															   @pRatio = @sRatio,                                  -- numeric(18, 4)
															   @pAmount = @sAmount,                                 -- numeric(18, 4)
															   @pRefRID = @sRefRID,                                    -- bigint
															   @pTestMode = @pTestMode,                                  -- int
															   @pErrCode = @pErrCode OUTPUT,                    -- int
															   @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
															   @pTelebetTranDtlRID = @sAssignPointRtnRowID OUTPUT -- bigint

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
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

		   

END


GO
