SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTeleBetApprovalFundInComplete] (
/*
	版面：E城電投確認完成後的處理
	Remark：update TelebetTranDtl的Amount比例是參考sp:[spa].[SetProcessTelebetWalletTran]

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);

	EXEC spa.SetProcessTeleBetApprovalFundInComplete @pTelebetTranDtlRID = 34000000010038,      -- bigint
													 @pUpdBy = 1000000000
													 @pMainCompNo = 34,             -- int
													 @pTestMode = 0,               -- int
													 @pNonceToken = '',            -- varchar(64)
													 @pErrCode = @pErrCode OUTPUT, -- int
													 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	SELECT @pErrCode, @pErrMsg

*/
	@pTelebetTranDtlRID BIGINT,
	@pUpdBy			BIGINT,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sUUID					VARCHAR(30),
		@sCustWinLossTranRID	BIGINT,
		@sLocation              VARCHAR(50),
		@sSpParam				NVARCHAR(300),
		@sRowID					BIGINT,
		@sIsAddCapital			VARCHAR(1) = 'N',
		@sRatio					NUMERIC(18,4) = 0,
		@sAdmissionID			BIGINT,
		@sResponseStatus		CHAR(1)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF(@pTelebetTranDtlRID > 0)
		BEGIN
			SELECT @sAdmissionID = ttd.AdmissionID, @sResponseStatus = ttd.ResponseStatus
			FROM dbo.TelebetTranDtl ttd WITH(ROWLOCK,UPDLOCK)
			WHERE ttd.RowID = @pTelebetTranDtlRID

			IF EXISTS(SELECT 1 
					  FROM dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
					  WHERE ttpti.AdmissionID = @sAdmissionID AND 
							ttpti.PlayType = 'BPLAY') --存在B數單，要用B數單戶口的佔成
			BEGIN
				SELECT @sRatio = ISNULL(ebpta.wRatio,0) --因為有可能有偷食，需要用返戶口的Ratio
				FROM SUNERP.dbo.TelebetTran tt WITH(NOLOCK)
				INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK) ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
				LEFT JOIN RollsMary.dbo.eBPlayTran ebpt WITH(NOLOCK) ON ebpt.wRefNo = ttpti.RefNo
				LEFT JOIN RollsMary.dbo.eBPlayTranAgent ebpta WITH(NOLOCK) ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
				WHERE tt.AdmissionID = @sAdmissionID
			END
			ELSE
			BEGIN
				SELECT @sRatio = tt.Ratio
				FROM dbo.TelebetTran tt WITH(NOLOCK)
				WHERE tt.AdmissionID = @sAdmissionID
			END

			IF EXISTS(SELECT 1 FROM dbo.TelebetTranDtlFundInRef WHERE TelebetTranDtlRID = @pTelebetTranDtlRID AND ActionType = 'MARKER') --存在借貸單
			BEGIN
				;WITH cteAmount AS (
					SELECT 
					    ttd.RowID,
						MAX(ttd.Amount) AS Amount,
						@sRatio AS Ratio,
						SUM(CASE WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM') THEN iou.wAmount ELSE 0 END) AS AmountS, -- 'HOLD_STORE' 計入CASH
 						SUM(CASE WHEN iou.wRollSource IN ('IOU') THEN iou.wAmount ELSE 0 END) AS AmountI,
						SUM(CASE WHEN iou.wRollSource IN ('CIO') THEN iou.wAmount ELSE 0 END) AS AmountCI,
						SUM(CASE WHEN iou.wRollSource IN ('MTHINT') THEN iou.wAmount ELSE 0 END) AS AmountMI
					FROM dbo.TelebetTranDtlFundInRef ttdfir WITH(NOLOCK)
					INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK) ON ttd.RowID = ttdfir.TelebetTranDtlRID
					LEFT JOIN RollsMary.dbo.eIOUTran iou WITH(NOLOCK) ON iou.wGuid = ttdfir.UUID
					WHERE iou.wTranType IN ('SO', 'IO', 'CIO','PO') AND
							ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRID AND
							ttdfir.ActionType = 'MARKER'
					GROUP BY ttd.RowID
				),cteAllAmount AS(
					SELECT ca.RowID, (ca.Amount - (ISNULL(ca.AmountS,0) + ISNULL(ca.AmountI,0) + ISNULL(ca.AmountCI,0) + ISNULL(ca.AmountMI,0))/(1 - ca.Ratio/100)) AS AmountC , 
							(ca.AmountS/(1 - ca.Ratio/100)) AS AmountS, (ca.AmountI/(1 - ca.Ratio/100)) AS AmountI, (ca.AmountCI/(1 - ca.Ratio/100)) AS AmountCI, (ca.AmountMI/(1 - ca.Ratio/100)) AS AmountMI
					FROM cteAmount ca
				)

				UPDATE ttd
				SET ttd.AmountC = ISNULL(aa.AmountC,0), 
					ttd.AmountS = ISNULL(aa.AmountS,0), 
					ttd.AmountI = ISNULL(aa.AmountI,0), 
					ttd.AmountCI = ISNULL(aa.AmountCI,0), 
					ttd.AmountMI = ISNULL(aa.AmountMI,0),
					ttd.SysStatus = 'C',
					ttd.UpdBy = @pUpdBy,
					ttd.UpdDT = @sUpdDt
				FROM dbo.TelebetTranDtl ttd
				INNER JOIN cteAllAmount aa ON aa.RowID = ttd.RowID
			END
			ELSE
			BEGIN
				--沒有借貸單，直接update AmountC為Amount
				UPDATE ttd 
				SET ttd.AmountC = ttd.Amount,
					ttd.SysStatus = 'C',
					ttd.UpdBy = @pUpdBy,
					ttd.UpdDT = @sUpdDt
				FROM dbo.TelebetTranDtl ttd
				WHERE ttd.RowID = @pTelebetTranDtlRID
			END

			;WITH TelebetTranDtlTotalAmount AS(
				SELECT SUM(ttd.Amount) AS TotAmount, 
					   SUM(ttd.AmountC) AS TotAmountC,
					   SUM(ttd.AmountS) AS TotAmountS,
					   SUM(ttd.AmountI) AS TotAmountI,
					   SUM(ttd.AmountCI) AS TotAmountCI,
					   SUM(ttd.AmountMI) AS TotAmountMI
				FROM dbo.TelebetTranDtl ttd WITH(ROWLOCK)
				WHERE ttd.AdmissionID = @sAdmissionID AND 
					  ttd.SysStatus = 'C'
			)
			UPDATE ttd
			SET ttd.TotAmount = ttdta.TotAmount,
				ttd.TotAmountC = ttdta.TotAmountC,
				ttd.TotAmountS = ttdta.TotAmountS,
				ttd.TotAmountI = ttdta.TotAmountI,
				ttd.TotAmountCI = ttdta.TotAmountCI,
				ttd.TotAmountMI = ttdta.TotAmountMI
			FROM dbo.TelebetTranDtl ttd
			INNER JOIN TelebetTranDtlTotalAmount ttdta ON 1 = 1
			WHERE ttd.RowID = @pTelebetTranDtlRID
            
			UPDATE tt
			SET tt.SysStage = IIF(@sResponseStatus = 'S','303','302'), --call api fundInComplete成功為303,否則為302
				tt.UpdBy = @pUpdBy,
				tt.UpdDT = @sUpdDt
            FROM dbo.TelebetTran tt
			WHERE tt.AdmissionID = @sAdmissionID

			--R#55509,OP#23496,v1確認完成之後，買碼和加彩都要update eCustWinLossTran的data
			EXEC spa.SetProcessTelebetCustWinLossTran @pTelebetTranDtlRID = @pTelebetTranDtlRID,      -- bigint
												  @pUpdBy = @pUpdBy,                  -- bigint
												  @pMainCompNo = @pMainCompNo,             -- int
												  @pTestMode = @pTestMode,               -- int
												  @pNonceToken = @pNonceToken,            -- varchar(64)
												  @pReturnResultSet = 'N',       -- char(1)
												  @pErrCode = @pErrCode OUTPUT, -- int
												  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg, 11, 1);
			END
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
