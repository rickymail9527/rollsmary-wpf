SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_ActionTelebetAssignPoint]
/*
	版面: API
	2019-07-18 新SCM系統不会再發給SUNCITY了
	2019-07-19 新SCM系統要用33的CompNo為default
	2019-07-26 新SCM需要發給UE PEOPLE
*/
(
    @pAdmissionID						BIGINT,
	@pAgentCodeIn						VARCHAR(14),
	@pCustomerRID						BIGINT,
	@pCurrCode							VARCHAR(3),
	@pRatio								NUMERIC(18,4),
	@pAmount							NUMERIC(18,4),
	@pRefRID							BIGINT,
	@pTestMode							INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode							INT = 0 OUTPUT,
    @pErrMsg							NVARCHAR(200) OUTPUT,
	@pTelebetTranDtlRID					BIGINT OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


    SELECT @pErrCode = 0, @pErrMsg = '';

	--IF (
	--		@pAgentCodeIn IN (
	--			'1000026478', '1000031502', '1000070619', '2100050759', '2500038049', '2800027702', 
	--			'2800027760', '2900026386', '3300023414', '5000038624', '8600022348', '9000031869', 
	--			'9000035001', '9500028925', '9500030895', '9500030907', '9700020851'
	--			)
	--		)
	--BEGIN
	--	SET @pErrCode = 2
	--	SET @pErrMsg = N'System maintenance'
	--	RETURN;
	--END

	--Start Checking 
	--如果已經存入成功, 返回成功MODEL
	IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd WHERE ttd.RefRID = @pRefRID AND ttd.ActionType = 'FUND_IN' AND ttd.SysStatus = 'C' AND ttd.ResponseStatus = 'S') > 0
	BEGIN
		SET @pErrCode = 0
		SET @pErrMsg = N''
		SELECT TOP 1 @pTelebetTranDtlRID = ttd.RowID FROM dbo.TelebetTranDtl ttd WHERE ttd.RefRID = @pRefRID AND ttd.ActionType = 'FUND_IN' AND ttd.SysStatus = 'C' AND ttd.ResponseStatus = 'S'
		RETURN;
	END

	-- 不能有小數點
	IF (SELECT patindex('%.%',reverse(replace(rtrim(replace(convert(varchar(100),@pAmount),'0',' ')),' ','0')))-1) > 0
	BEGIN
		SET @pErrCode = 7006
		SET @pErrMsg = 'ERR_AMOUNT_HAVE_DECIMAL_POINT'
		RETURN;
	END

	-- 不能有重覆存入要求RowID
	IF (SELECT COUNT(1) FROM dbo.TelebetTranDtl ttd WHERE ttd.RefRID = @pRefRID AND ttd.ActionType = 'FUND_IN') > 0
	BEGIN
		SET @pErrCode = 7007
		SET @pErrMsg = N'ERR_REFRID_IS_EXIST'
		RETURN;
	END

	-- 特級會員不能夠有多過一種佔成

	-- 代理錢包餘點是否足夠
	DECLARE @vAgentWalletBal TABLE (
		AgentCodeIn			VARCHAR(14),
		CurrCode			VARCHAR(3),
		Ratio				NUMERIC(12,4),
		AmountBal			NUMERIC(18,4),
		AmountFundInBal		NUMERIC(18,4),
		AmountC				NUMERIC(18,4),
		AmountS				NUMERIC(18,4),
		AmountI				NUMERIC(18,4),
		AmountCI			NUMERIC(18,4),
		AmountMI			NUMERIC(18,4)
	)

	INSERT INTO @vAgentWalletBal
	(
	    AgentCodeIn,
	    CurrCode,
	    Ratio,
	    AmountBal,
	    AmountFundInBal,
	    AmountC,
	    AmountS,
	    AmountI,
	    AmountCI,
	    AmountMI
	)
	SELECT 
		twb.AgentCodeIn,
		twb.CurrCode,
		twb.Ratio,
		SUM(twb.Amount) AS AmountBal,
		--OP#22095 好E投錢包轉碼比例， 即是清空錢包的時候需要重新計算轉碼比例，做法是加一pair wActionType IN ('RESET_CASH_IN','RESET_WALLET')數據來平 wActionType = 'CASH_IN' AND wType = 'CAPITAL'
		SUM(CASE WHEN twb.ActionType IN ('CASH_IN','RESET_CASH_IN') AND twb.StoreType = 'CAPITAL' THEN twb.Amount ELSE 0 END) AS AmountFundInBal, 
		SUM(CASE WHEN twb.ActionType IN ('CASH_IN','RESET_CASH_IN') AND twb.StoreType = 'CAPITAL' THEN twb.AmountC ELSE 0 END) AS AmountC,
		SUM(CASE WHEN twb.ActionType IN ('CASH_IN','RESET_CASH_IN') AND twb.StoreType = 'CAPITAL' THEN twb.AmountS ELSE 0 END) AS AmountS,
		SUM(CASE WHEN twb.ActionType IN ('CASH_IN','RESET_CASH_IN') AND twb.StoreType = 'CAPITAL' THEN twb.AmountI ELSE 0 END) AS AmountI,
		SUM(CASE WHEN twb.ActionType IN ('CASH_IN','RESET_CASH_IN') AND twb.StoreType = 'CAPITAL' THEN twb.AmountCI ELSE 0 END) AS AmountCI,
		SUM(CASE WHEN twb.ActionType IN ('CASH_IN','RESET_CASH_IN') AND twb.StoreType = 'CAPITAL' THEN twb.AmountMI ELSE 0 END) AS AmountMI
	FROM dbo.TelebetWalletBal twb
	WHERE 
		twb.AgentCodeIn = @pAgentCodeIn
		AND twb.CurrCode = @pCurrCode
		AND twb.Ratio = @pRatio
	GROUP BY
		twb.AgentCodeIn,
		twb.CurrCode,
		twb.Ratio

	IF (SELECT sawb.AmountBal FROM @vAgentWalletBal sawb) < @pAmount OR (SELECT COUNT(*) FROM @vAgentWalletBal sawb) = 0
	BEGIN
		SET @pErrCode = 7002
		SET @pErrMsg = 'ERR_CREDIT_NOT_ENOUGH'
		RETURN;
	END

	-- 計算錢包本金比例是否正常
	DECLARE
		@sAmountC			NUMERIC(18,4),
		@sAmountS			NUMERIC(18,4),
		@sAmountI			NUMERIC(18,4),
		@sAmountCI			NUMERIC(18,4),
		@sAmountMI			NUMERIC(18,4)

	SELECT
		@sAmountC = @pAmount * sawb.AmountC / sawb.AmountFundInBal,
		@sAmountS = @pAmount * sawb.AmountS / sawb.AmountFundInBal,
		@sAmountI = @pAmount * sawb.AmountI / sawb.AmountFundInBal,
		@sAmountCI = @pAmount * sawb.AmountCI / sawb.AmountFundInBal,
		@sAmountMI = @pAmount * sawb.AmountMI / sawb.AmountFundInBal
	FROM @vAgentWalletBal sawb

	SET @sAmountC = @pAmount * @sAmountC / (@sAmountC + @sAmountS + @sAmountI + @sAmountCI + @sAmountMI)
	SET @sAmountS = @pAmount * @sAmountS / (@sAmountC + @sAmountS + @sAmountI + @sAmountCI + @sAmountMI) 
	SET @sAmountI = @pAmount * @sAmountI / (@sAmountC + @sAmountS + @sAmountI + @sAmountCI + @sAmountMI) 
	SET @sAmountCI = @pAmount * @sAmountCI / (@sAmountC + @sAmountS + @sAmountI + @sAmountCI + @sAmountMI) 
	SET @sAmountMI = @pAmount * @sAmountMI / (@sAmountC + @sAmountS + @sAmountI + @sAmountCI + @sAmountMI)

	SET @sAmountC = CASE WHEN @sAmountC <= 0 THEN 0 ELSE @pAmount - (FLOOR(@sAmountS) + FLOOR(@sAmountI) + FLOOR(@sAmountCI) + FLOOR(@sAmountMI))	END
	SET @sAmountS = CASE WHEN @sAmountS <= 0 THEN	0 ELSE @pAmount - (FLOOR(@sAmountC) + FLOOR(@sAmountI) + FLOOR(@sAmountCI) + FLOOR(@sAmountMI))	END
	SET @sAmountI = CASE WHEN @sAmountI <= 0 THEN	0 ELSE @pAmount - (FLOOR(@sAmountS) + FLOOR(@sAmountC) + FLOOR(@sAmountCI) + FLOOR(@sAmountMI))	END
	SET @sAmountCI = CASE WHEN @sAmountCI <= 0 THEN 0	ELSE @pAmount - (FLOOR(@sAmountS) + FLOOR(@sAmountI) + FLOOR(@sAmountC) + FLOOR(@sAmountMI)) END 
	SET @sAmountMI = CASE WHEN @sAmountMI <= 0 THEN 0	ELSE @pAmount - (FLOOR(@sAmountS) + FLOOR(@sAmountI) + FLOOR(@sAmountCI) + FLOOR(@sAmountC)) END 

	UPDATE sawb
	SET 
		sawb.AmountC = @sAmountC,
		sawb.AmountS = @sAmountS,
		sawb.AmountI = @sAmountI,
		sawb.AmountCI = @sAmountCI,
		sawb.AmountMI = @sAmountMI		
	FROM @vAgentWalletBal sawb

	IF (@sAmountC < 0 OR @sAmountS < 0 OR @sAmountI < 0 OR @sAmountCI < 0 OR @sAmountMI < 0)
	BEGIN
		SET @pErrCode = 999
		SET @pErrMsg = 'System Error'
		RETURN;
	END
	--End Checking 
	-----------------------------------------------------------------------------------------------------------------
	--R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投買點) 寫入Queue
	DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	);

	DECLARE
		@sCurDateTime			DATETIME2(7)= dbo.fnUTC8Now(),
		@sXMLStr				XML,
		--@sDefaultCompNo			INT = 34, 
		@sDefaultCompNo			INT = 33, --新SCM用33的
		--@sDefaultCageCodeIn		VARCHAR(14) = '3400000001', --新SCM用33的
		@sDefaultCageCodeIn		VARCHAR(14) = '3300000001',
		@sCageDate				DATE,
		@sCageShift				CHAR(1),
		--@sDefaultZoneCD			VARCHAR(5) = 'SOL11', --新SCM用33的
		@sDefaultZoneCD			VARCHAR(5) = 'SOL6',
		@sBeginTranCount		INT = 0,
		--@sUUID					VARCHAR(30) = RollsMary.dbo.fnGetGuid(34,'TBW'),
		@sUUID					VARCHAR(30) = RollsMary.dbo.fnGetGuid(33,'TBW'), --新SCM用33的
		@sSysUsrRID				BIGINT = 1000000000;

	SELECT 
		@sCageDate = ecs.wDate,
		@sCageShift = ecs.wShift
	FROM RollsMary.dbo.eCompShift ecs
	WHERE ecs.wCompNo = @sDefaultCompNo
		AND ecs.wCageCodeIn = @sDefaultCageCodeIn
		AND ecs.wComplete = 0

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
		-- Insert record in WalletTran
		SELECT @sXMLStr = (
			SELECT 
				0 AS RowID,
				@sDefaultCompNo AS CompNo,
				@sDefaultCageCodeIn AS CageCodeIn,
				@sCageDate AS CageDate,
				@sCageShift AS CageShift,
				ps.PitDate,
				@sCurDateTime AS CrtTimestamp,
				vawb.AgentCodeIn,
				'CR' AS TranType, 
				'ASSIGN_POINT' AS ActionType,
				'CAPITAL' AS StoreType,
				'' AS CapitalType,
				@pCurrCode AS CurrCode,
				@pRatio AS Ratio,
				@pAmount AS Amount,
				vawb.AmountC AS AmountC,
				vawb.AmountS AS AmountS,
				vawb.AmountI AS AmountI,
				vawb.AmountCI AS AmountCI,
				vawb.AmountMI AS AmountMI,
				'C' AS SysStatus,
				'' AS Remark,
				@sUUID AS UUID,
				'' AS UUIDChipB,
				'' AS UUIDMarker,
				@sSysUsrRID AS UpdBy,
				@sSysUsrRID AS AuthBy,
				'I' AS RecordState
			FROM @vAgentWalletBal vawb
			LEFT JOIN dbo.PitShift ps  --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
					ON ps.CompNo = @sDefaultCompNo
					AND ps.CageCodeIn = @sDefaultCageCodeIn
					AND ps.EndDT = '2099-12-31 00:00:00'
		FOR XML RAW('Record'), ROOT('DataSet'))

		INSERT INTO @sRtnWalletTran ( RowID )		
		EXEC [spa].[SetTelebetWalletTran] @pXML = @sXMLStr,                 -- xml
		                                  @pMainCompNo = 10,             -- int
		                                  @pTestMode = 0,               -- int
		                                  @pNonceToken = '',            -- varchar(64)
		                                  @pReturnResultSet = 'Y',       -- char(1)
		                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		--R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投買點)
		--寫入eQueProcs wProcsType = 'SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS'
		SELECT  @sXMLStr = (
				SELECT RowID 
				FROM @sRtnWalletTran
			FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS',             -- varchar(50)
		                               @pSpParamXML = @sXMLStr,          -- xml
		                               @pErrCode = @pErrCode OUTPUT, -- int
		                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		--R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(買點)
		--寫入eQueProcs wProcsType = 'SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT_SMS'
		SELECT  @sXMLStr = (
				SELECT RowID 
				FROM @sRtnWalletTran
			FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT_SMS',             -- varchar(50)
										@pSpParamXML = @sXMLStr,          -- xml
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- Insert record in TelebetTran
		SELECT @sXMLStr = (
			SELECT 
				@pAdmissionID AS AdmissionID,
				@sDefaultZoneCD AS ZoneCD,
				2 AS TelbTranVer,
				vawb.AgentCodeIn,
				@pCustomerRID AS CustomerRID,
				vawb.CurrCode,
				vawb.Ratio,
				@pAmount AS Amount,
				vawb.AmountC,
				vawb.AmountS,
				vawb.AmountI,
				vawb.AmountCI,
				vawb.AmountMI,
				@sUUID AS UUID,
				@pRefRID AS RefRID,
				'I' AS RecordState
			FROM @vAgentWalletBal vawb
		FOR XML RAW('Record'), ROOT('DataSet'))

		EXEC [spa].[SetProcessTelebetTran] @pMainCompNo = @sDefaultCompNo,                                 -- int
		                                   @pActionType = 'FUND_IN',                                -- varchar(30)
		                                   @pXML = @sXMLStr,                                     -- xml
		                                   @pUpdBy = @sSysUsrRID,                                      -- bigint
		                                   @pTestMode = 0,                                   -- int
		                                   @pNonceToken = '',                                -- varchar(64)
		                                   @pErrCode = @pErrCode OUTPUT,                    -- int
		                                   @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
		                                   @pTelebetTranDtlRid = @pTelebetTranDtlRid OUTPUT -- bigint

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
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
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

END

GO
