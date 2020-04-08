SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_ActionTelebetPremiumAssignPoint] (
	@pAdmissionIDFrom BIGINT,
	@pAdmissionIDTo BIGINT,
	@pCustomerRIDTo BIGINT,
	@pAmount NUMERIC(18, 4),
	@pCustCurTableBalFrom NUMERIC(18, 4),
	@pCustCurTableBalTo NUMERIC(18, 4),
	@pRefRID BIGINT,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
	@pTelebetTranDtlRid BIGINT = 0 OUTPUT,
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
	/*
	--2019-07-19 17:31 新SCM系統要用33的CompNo為default，因为CompNo为34的已經不存在了

	DECLARE @pTelebetTranDtlRid BIGINT,
	        @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiSet].[SCM_ActionTelebetPremiumAssignPoint] @pAdmissionIDFrom = 1,                            -- bigint
	                                                    @pAdmissionIDTo = 2,                              -- bigint
	                                                    @pCustomerRIDTo = 3300020051,                              -- bigint
	                                                    @pAmount = 1000,                                  -- numeric(18, 4)
	                                                    @pCustCurTableBal = 17000,                         -- numeric(18, 4)
	                                                    @pRefRID = 1,                                     -- bigint
	                                                    @pMainCompNo = 0,                                 -- int
	                                                    @pTestMode = 0,                                   -- int
	                                                    @pNonceToken = '',                                -- varchar(64)
	                                                    @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT, -- bigint
	                                                    @pErrCode = @pErrCode OUTPUT,                     -- int
	                                                    @pErrMsg = @pErrMsg OUTPUT                        -- nvarchar(200)
	select @pErrCode, @pErrMsg, @pTelebetTranDtlRid
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	DECLARE
		@sBeginTranCount	INT = 0 ,
		@vLastEasyBetFundInRid	BIGINT = 0,
		@vCapitalC	NUMERIC(18, 4) = 0,
		@vCapitalS	NUMERIC(18, 4) = 0,
		@vCapitalI	NUMERIC(18, 4) = 0,
		@vCapitalCI	NUMERIC(18, 4) = 0,
		@vCapitalMI	NUMERIC(18, 4) = 0,
		@vAmountDiff NUMERIC(18, 4) = 0

	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0, @pErrMsg = '';

    -- 檢查Easybet 是否有充夠金額 fundout
	--IF EXISTS(SELECT 1 FROM dbo.TelebetGameHistBal ghb WHERE ghb.AdmissionID = @pAdmissionIDFrom AND ghb.CustCurTableBal < @pAmount) BEGIN
	--	SET @pErrCode = 50001;
	--	RAISERROR (N'好E投枱面數少於提取金額', 16, 1);
	--END

	-- 檢查進來的枱面數, 只否與game hist的數目一致
	IF NOT EXISTS (SELECT 1 FROM dbo.TelebetGameHistBal WHERE AdmissionID = @pAdmissionIDFrom AND CustCurTableBal = @pCustCurTableBalFrom) 
	BEGIN
		SET @pErrCode = 7009;
		SET @pErrMsg = N'ERR_TABLECHECKOUT_NOT_EQUAL';
		RETURN;
	END
	IF (SELECT ISNULL(CustCurTableBal, 0) FROM dbo.TelebetGameHistBal WHERE AdmissionID = @pAdmissionIDTo) <> @pCustCurTableBalTo
	BEGIN
		SET @pErrCode = 7009;
		SET @pErrMsg = N'ERR_TABLECHECKOUT_NOT_EQUAL';
		RETURN;
	END
	IF @pAmount > @pCustCurTableBalFrom BEGIN
		SET @pErrCode = 7008;
		SET @pErrMsg = 'ERR_WITHDRAWALAMT_MORE_THAN_TABLECHECKOUTAMT';
		RETURN;
	END
	IF (SELECT patindex('%.%',reverse(replace(rtrim(replace(convert(varchar(100),@pAmount),'0',' ')),' ','0')))-1) > 0
	BEGIN
		SET @pErrCode = 7006
		SET @pErrMsg = 'ERR_AMOUNT_HAVE_DECIMAL_POINT';
		RETURN;
	END
	IF (SELECT COUNT(1) FROM RollsMary.dbo.mCustomer mc WHERE mc.RowID = @pCustomerRidTo) = 0
	BEGIN
		SET @pErrCode = 4003
		SET @pErrMsg = 'ERR_CUST_NOT_FOUND';
		RETURN;
	END

	DECLARE @sUpLvlCustRID BIGINT
	SELECT @sUpLvlCustRid = tt.CustomerRID FROM dbo.TelebetTran tt WHERE tt.AdmissionID = @pAdmissionIDFrom
	IF (SELECT COUNT(1) FROM RollsMary.dbo.mCustomer mc WHERE mc.RowID = @pCustomerRidTo AND mc.wUpLvlCustomerRid = @sUpLvlCustRid) = 0
	BEGIN
		SET @pErrCode = 4003
		SET @pErrMsg = 'ERR_CUST_NOT_FOUND';
		RETURN;
	END
	
	BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END;

		-- 計算 WithdrawalCapital / WithdrawalWin
		DECLARE 
			@vCurrentCapital NUMERIC(18, 4) = 0,
			@vCurrentWinLoss NUMERIC(18, 4) = 0,
			@vCurrentwWin NUMERIC(18, 4) = 0,
			@vWithdrawalCapital NUMERIC(18, 4) = 0,
			@vWithdrawalWin NUMERIC(18, 4) = 0;

		SELECT
			@vCurrentCapital = SUM(CASE WHEN ttd.ActionType IN ('FUND_IN', 'TRANSFER_FUND_IN', 'FUND_IN_REQUEST') THEN ttd.Amount ELSE -1 * WithdrawalCapital END),
			@vCurrentwWin = SUM(CASE WHEN ttd.ActionType IN ('FUND_OUT_SUCCESS', 'TRANSFER_FUND_OUT') THEN ttd.WithdrawalWin ELSE 0 END)
		FROM
			dbo.TelebetTranDtl ttd
		WHERE
			ttd.AdmissionID = @pAdmissionIDFrom
		AND
			ttd.SysStatus = 'C'
		AND
			ttd.ActionType IN ('FUND_IN', 'TRANSFER_FUND_IN', 'FUND_IN_REQUEST','FUND_OUT_SUCCESS', 'TRANSFER_FUND_OUT')
			
		-- 全場上下數幾多
		SELECT
			@vCurrentWinLoss = SUM(gh.WinlossAmt)
		FROM
			dbo.TelebetGameHist gh
		WHERE
			gh.TranTypeCd = 'BH' AND gh.RecStatus = 'A' AND gh.AdmissionID = @pAdmissionIDFrom

		-- 剩餘可取出的 win 錢 = 
		SET @vCurrentwWin = @vCurrentWinLoss - @vCurrentwWin;

		SELECT 
			@vWithdrawalWin = ISNULL(CASE WHEN @vCurrentwWin >= @pAmount THEN @pAmount WHEN @vCurrentwWin > 0 THEN @vCurrentwWin ELSE 0 END, 0);
		IF @vWithdrawalWin > 0
			SELECT @vWithdrawalCapital = @pAmount - @vWithdrawalWin;
		ELSE BEGIN
			-- 
			SET @vWithdrawalWin = 0;
			SET @vWithdrawalCapital = @pAmount;
		END;

		-- 1, 找出 Easy Bet 最後fundin
		SELECT 
			TOP 1
			@vLastEasyBetFundInRid = ttd.RowID
		FROM
			dbo.TelebetTranDtl ttd
		WHERE
			ttd.AdmissionID = @pAdmissionIDFrom
		AND
			ttd.SysStatus = 'C'
		AND
			ttd.ActionType IN ('FUND_IN', 'TRANSFER_FUND_IN', 'FUND_IN_REQUEST')
		ORDER BY
			ttd.CrtTimestamp DESC
		;

		-- 2, 計算入場本金分佈
		SELECT 
			 @vCapitalC = ROUND(ttd.TotAmountC / ttd.TotAmount * @pAmount, 0),
			 @vCapitalS = ROUND(ttd.TotAmountS / ttd.TotAmount * @pAmount, 0),
			 @vCapitalI = ROUND(ttd.TotAmountI / ttd.TotAmount * @pAmount, 0),
			 @vCapitalCI = ROUND(ttd.TotAmountCI / ttd.TotAmount * @pAmount, 0),
			 @vCapitalMI = ROUND(ttd.TotAmountMI / ttd.TotAmount * @pAmount, 0)
		FROM
			dbo.TelebetTranDtl ttd
		WHERE
			ttd.RowID = @vLastEasyBetFundInRid

		SET @vAmountDiff = @pAmount - (@vCapitalC + @vCapitalS + @vCapitalI + @vCapitalCI + @vCapitalMI);
		IF @vAmountDiff <> 0 BEGIN
			IF (@vCapitalC > 0) SET @vCapitalC = @vCapitalC + @vAmountDiff;
			ELSE IF (@vCapitalS > 0) SET @vCapitalS = @vCapitalS + @vAmountDiff;
			ELSE IF (@vCapitalI > 0) SET @vCapitalI = @vCapitalI + @vAmountDiff;
			ELSE IF (@vCapitalCI > 0) SET @vCapitalCI = @vCapitalCI + @vAmountDiff;
			ELSE IF (@vCapitalMI > 0) SET @vCapitalMI = @vCapitalMI + @vAmountDiff;
		END

		-- CALL SetProcessTelebetTran
		DECLARE 
			@vTelebetTranXML NVARCHAR(MAX),
			@vTelebetTranErrCode INT,
			@vTelebetTranErrMsg NVARCHAR(200),
			@vTelebetTranDtlRid BIGINT;

		--2019-07-19 17:31 新SCM系統要用33的CompNo為default，因为CompNo为34的已經不存在了
		--SET @vTelebetTranXML = CONCAT('<DataSet>
		--	  <Record AdmissionID="', @pAdmissionIDFrom, '" AdmissionIDTo="', @pAdmissionIDTo, '" CustomerRIDTo="', @pCustomerRIDTo, '" ZoneCD="SOL11" 
		--	  AmountC="', @vCapitalC, '" AmountS="', @vCapitalS, '" AmountI="', @vCapitalI,'" AmountCI="', @vCapitalCI,'" AmountMI="', @vCapitalMI,'" 
		--	  WithdrawalCapital="', @vWithdrawalCapital,'" WithdrawalWin="', @vWithdrawalWin,'" RefRID="', @pRefRID, '"/>
		--	</DataSet>');

		SET @vTelebetTranXML = CONCAT('<DataSet>
			  <Record AdmissionID="', @pAdmissionIDFrom, '" AdmissionIDTo="', @pAdmissionIDTo, '" CustomerRIDTo="', @pCustomerRIDTo, '" ZoneCD="SOL6" 
			  AmountC="', @vCapitalC, '" AmountS="', @vCapitalS, '" AmountI="', @vCapitalI,'" AmountCI="', @vCapitalCI,'" AmountMI="', @vCapitalMI,'" 
			  WithdrawalCapital="', @vWithdrawalCapital,'" WithdrawalWin="', @vWithdrawalWin,'" RefRID="', @pRefRID, '"/>
			</DataSet>');

		EXEC spa.SetProcessTelebetTran @pMainCompNo = 30,                                -- int
									   @pActionType = 'PREMIUM_FUND_IN',                               -- varchar(20)
									   @pXML = @vTelebetTranXML,                                    -- xml
									   @pUpdBy = 1000000000,                                     -- bigint
									   @pTestMode = 0,                                  -- int
									   @pNonceToken = '',                               -- varchar(64)
									   @pErrCode = @vTelebetTranErrCode OUTPUT,                    -- int
									   @pErrMsg = @vTelebetTranErrMsg OUTPUT,                      -- nvarchar(200)
									   @pTelebetTranDtlRid = @vTelebetTranDtlRid OUTPUT -- bigint
		
		SET @pTelebetTranDtlRid = @vTelebetTranDtlRid;

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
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
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;

                -- Write Log
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW; 
	END CATCH
	--*/
END
GO
