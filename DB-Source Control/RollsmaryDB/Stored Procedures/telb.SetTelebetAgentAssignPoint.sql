SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetTelebetAgentAssignPoint]
/*
	版面: API
	修改History: 2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包, 寫入Queue()
*/
(
    @pSessionID							BIGINT,
	@pAgentCodeIn						VARCHAR(14),
	@pCustomerRid						BIGINT,
	@pCurrCode							VARCHAR(3),
	@pRatio								NUMERIC(18,4),
	@pAmount							NUMERIC(18,4),
	@pFundInRid							BIGINT,
	@pCustCurTableBal					NUMERIC(18,4),
	@pAgentTotCustCurTableBal_HKD		NUMERIC(18,4),
	@pAgentTotCustCurTableBal_CNY		NUMERIC(18,4),
	@pAgentTotCustCurTableBal_PHP		NUMERIC(18,4),
    @pErrCode							INT = 0 OUTPUT,
    @pErrMsg							NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;

	/* DBML
	DECLARE @sRtn TABLE (
		wZoneCD					VARCHAR(5),
		wChipCode				VARCHAR(10),
		wTelebetTranDtlRowID	BIGINT,		
		wAmount_C				NUMERIC(18,4),
		wAmount_S				NUMERIC(18,4),
		wAmount_I				NUMERIC(18,4),
		wAmount_CI				NUMERIC(18,4),
		wAmount_MI				NUMERIC(18,4)		
	)

	SELECT * FROM @sRtn sr
	--*/
	SET @pErrCode = 999
	SET @pErrMsg = 'Maintenance time'
	RETURN;

	IF (SELECT patindex('%.%',reverse(replace(rtrim(replace(convert(varchar(100),@pAmount),'0',' ')),' ','0')))-1) > 0
	BEGIN
		SET @pErrCode = 999
		SET @pErrMsg = 'System Error'
		RETURN;
	END


	IF (SELECT COUNT(ettd.RowID) FROM dbo.eTelebetTranDtl ettd WHERE ettd.wRefRid = @pFundInRid) > 0
	BEGIN
		SELECT 
			mtcs.wZoneCD,
			ett.wChipCode,
			ettd.RowID AS wTelebetTranDtlRowID,
			ettd.wAmount_C,
			ettd.wAmount_S,
			ettd.wAmount_I,
			ettd.wAmount_CI,
			ettd.wAmount_MI
		FROM dbo.eTelebetTranDtl ettd 
		INNER JOIN dbo.eTelebetTran ett
			ON ett.RowID = ettd.wTelebetTranRid
		INNER JOIN dbo.mTelebetCompSet mtcs
			ON mtcs.wCompNo = ett.wCompNo
			AND mtcs.wCageCodeIn = ett.wCageCodeIn
		WHERE 
			ettd.wRefRid = @pFundInRid

		RETURN
	END


	CREATE TABLE #sAgentWalletBal (
		wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wRatio					NUMERIC(12,4),
		wAmountBal				NUMERIC(18,4),
		wAmountFundInBal		NUMERIC(18,4),
		wAmount_C				NUMERIC(18,4),
		wAmount_S				NUMERIC(18,4),
		wAmount_I				NUMERIC(18,4),
		wAmount_CI				NUMERIC(18,4),
		wAmount_MI				NUMERIC(18,4)
	)

	CREATE TABLE #sTmpTelebetTran (
		wCustomerRid			BIGINT,
		TelebetTranRid			BIGINT
	)

	CREATE TABLE #sTmpTelbCustRatio (
		wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wRatio					NUMERIC(18,4)
	)

	DECLARE
		@sCurDateTime			DATETIME2(7),
		@sShift					CHAR(1),
		@sXMLStr				XML,
		@sDefaultCompNo			INT = 34,
		@sDefaultCageCodeIn		VARCHAR(14) = '3400000001',
		@sDefaultZoneCD			VARCHAR(5),
		@sDefaultChipCode		VARCHAR(10) = 'EB',
		@sTelebetTranRid		BIGINT,
		@sTelebetTranDtlRid		BIGINT,		
		@sBeginTranCount		INT = 0;

     --OP#20113 好E投錢包SMS  -> 電投戶口錢包 寫入Queue
	 DECLARE @sRtnWalletTran AS TABLE (
		RowID  BIGINT
	 );


	SET @pErrCode = 0001;
	SET @sCurDateTime = dbo.fnUTC8Now();
	SET @sBeginTranCount = @@trancount	
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	SELECT @sShift = ecs.wShift FROM dbo.eCompShift ecs
	WHERE 
		ecs.wCompNo = @sDefaultCompNo
		AND ecs.wCageCodeIn = @sDefaultCageCodeIn
		AND ecs.wStartDateTime < @sCurDateTime
		AND (ecs.wEndDateTime IS NULL OR ecs.wEndDateTime > @sCurDateTime)

	SELECT @sDefaultZoneCD = mtcs.wZoneCD FROM dbo.mTelebetCompSet mtcs
	WHERE 
		mtcs.wCompNo = @sDefaultCompNo
		AND mtcs.wCageCodeIn = @sDefaultCageCodeIn

	;WITH cteAllLvCust AS (
		SELECT mc.RowID AS wCustomerRid FROM dbo.mCustomer mc
		WHERE mc.RowID = @pCustomerRid OR mc.wUpLvlCustomerRid = @pCustomerRid
	)
	INSERT INTO #sTmpTelbCustRatio	( wAgentCodeIn, wCurrCode, wRatio )	
	SELECT ett.wAgentCodeIn, ett.wCurrCode, ett.wRatio FROM dbo.eTelebetTran ett
	INNER JOIN cteAllLvCust alc
		ON alc.wCustomerRid = ett.wCustomerRid
		AND ett.wAgentCodeIn = @pAgentCodeIn
	WHERE 
		ett.wStatus = 'O'
	GROUP BY 
		ett.wAgentCodeIn, ett.wCurrCode, ett.wRatio

	IF (SELECT COUNT(1) FROM #sTmpTelbCustRatio sttcr WHERE sttcr.wRatio <> @pRatio AND sttcr.wCurrCode <> @pCurrCode) > 0
	BEGIN
		SET @pErrCode = 999
		SET @pErrMsg = 'More than one Ratio'
		RETURN;
	END

	-- Check Bal
	INSERT INTO #sAgentWalletBal
			( wAgentCodeIn, wCurrCode, wRatio, wAmountBal, wAmountFundInBal, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI )
	SELECT 
		etawb.wAgentCodeIn,
		etawb.wCurrCode,
		etawb.wRatio,
		SUM(etawb.wAmount) AS wAmountBal,
		--OP#22095 好E投錢包轉碼比例， 即是清空錢包的時候需要重新計算轉碼比例，做法是加一pair wActionType IN ('RESET_CASH_IN','RESET_WALLET')數據來平 wActionType = 'CASH_IN' AND wType = 'CAPITAL'
		SUM(CASE WHEN etawb.wActionType IN ('CASH_IN','RESET_CASH_IN') AND etawb.wType = 'CAPITAL' THEN etawb.wAmount ELSE 0 END) AS wAmountFundInBal, 
		SUM(CASE WHEN etawb.wActionType IN ('CASH_IN','RESET_CASH_IN') AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_C ELSE 0 END) AS wAmount_C,
		SUM(CASE WHEN etawb.wActionType IN ('CASH_IN','RESET_CASH_IN') AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_S ELSE 0 END) AS wAmount_S,
		SUM(CASE WHEN etawb.wActionType IN ('CASH_IN','RESET_CASH_IN') AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_I ELSE 0 END) AS wAmount_I,
		SUM(CASE WHEN etawb.wActionType IN ('CASH_IN','RESET_CASH_IN') AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_CI ELSE 0 END) AS wAmount_CI,
		SUM(CASE WHEN etawb.wActionType IN ('CASH_IN','RESET_CASH_IN') AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_MI ELSE 0 END) AS wAmount_MI
	FROM telb.eTelebetAgentWalletBal etawb
	WHERE 
		etawb.wAgentCodeIn = @pAgentCodeIn
		AND etawb.wCurrCode = @pCurrCode
		AND etawb.wRatio = @pRatio
	GROUP BY
		etawb.wAgentCodeIn,
		etawb.wCurrCode,
		etawb.wRatio

	DECLARE @sIsCheckSum VARCHAR(1) = 'N'
	SELECT @sIsCheckSum = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_SCM_CHECKSUM_ON'

	IF @sIsCheckSum = 'Y' BEGIN
		IF (@pSessionID > 0) BEGIN
			DECLARE 
				@sWinLoss				NUMERIC(18,4),
				@sBalAmount				NUMERIC(18,4)

			SELECT 			
				@sBalAmount = SUM(ettd.wAmount * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END)
			FROM dbo.eTelebetTranDtl ettd
			INNER JOIN dbo.eTelebetTran ett
				ON ett.RowID = ettd.wTelebetTranRid
			WHERE 
				ett.wSessionID = @pSessionID
				AND ettd.wType IN ('FUND_IN', 'FUND_OUT')	
			
			SELECT @sWinLoss = SUM(eebgh.wWinlossAmt) FROM telb.eEasyBetGameHist eebgh
			WHERE eebgh.wSessionID = @pSessionID
			AND eebgh.wTranType = 'BH'

			IF ((ISNULL(@sBalAmount, 0) + ISNULL(@sWinLoss, 0)) <> @pCustCurTableBal) BEGIN
				SET @pErrCode = 7081
				SET @pErrMsg = 'Check sum not match, (' + CAST(@pSessionID AS VARCHAR(10)) + ' : ' + CAST(ISNULL(@sBalAmount, 0) + ISNULL(@sWinLoss, 0) AS VARCHAR(20)) + ')'
			
				RETURN;
			END
		END 
	END

	


	IF (SELECT sawb.wAmountBal FROM #sAgentWalletBal sawb) < @pAmount OR (SELECT COUNT(*) FROM #sAgentWalletBal sawb) = 0
	BEGIN
		SET @pErrCode = 4013
		SET @pErrMsg = 'Credit not enough'
		RETURN;
	END

	DECLARE
		@sAmount_C			NUMERIC(18,4),
		@sAmount_S			NUMERIC(18,4),
		@sAmount_I			NUMERIC(18,4),
		@sAmount_CI			NUMERIC(18,4),
		@sAmount_MI			NUMERIC(18,4),
		@sGuid				VARCHAR(30) = dbo.fnGetGuid(34,'TBW');


	SELECT
		@sAmount_C = @pAmount * sawb.wAmount_C / sawb.wAmountFundInBal,
		@sAmount_S = @pAmount * sawb.wAmount_S / sawb.wAmountFundInBal,
		@sAmount_I = @pAmount * sawb.wAmount_I / sawb.wAmountFundInBal,
		@sAmount_CI = @pAmount * sawb.wAmount_CI / sawb.wAmountFundInBal,
		@sAmount_MI = @pAmount * sawb.wAmount_MI / sawb.wAmountFundInBal
	FROM #sAgentWalletBal sawb

	SET @sAmount_C = @pAmount * @sAmount_C / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI)
	SET @sAmount_S = @pAmount * @sAmount_S / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI) 
	SET @sAmount_I = @pAmount * @sAmount_I / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI) 
	SET @sAmount_CI = @pAmount * @sAmount_CI / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI) 
	SET @sAmount_MI = @pAmount * @sAmount_MI / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI)

	SET @sAmount_C = CASE WHEN @sAmount_C <= 0 THEN 0 ELSE @pAmount - (FLOOR(@sAmount_S) + FLOOR(@sAmount_I) + FLOOR(@sAmount_CI) + FLOOR(@sAmount_MI))	END
	SET @sAmount_S = CASE WHEN @sAmount_S <= 0 THEN	0 ELSE @pAmount - (FLOOR(@sAmount_C) + FLOOR(@sAmount_I) + FLOOR(@sAmount_CI) + FLOOR(@sAmount_MI))	END
	SET @sAmount_I = CASE WHEN @sAmount_I <= 0 THEN	0 ELSE @pAmount - (FLOOR(@sAmount_S) + FLOOR(@sAmount_C) + FLOOR(@sAmount_CI) + FLOOR(@sAmount_MI))	END
	SET @sAmount_CI = CASE WHEN @sAmount_CI <= 0 THEN 0	ELSE @pAmount - (FLOOR(@sAmount_S) + FLOOR(@sAmount_I) + FLOOR(@sAmount_C) + FLOOR(@sAmount_MI)) END 
	SET @sAmount_MI = CASE WHEN @sAmount_MI <= 0 THEN 0	ELSE @pAmount - (FLOOR(@sAmount_S) + FLOOR(@sAmount_I) + FLOOR(@sAmount_CI) + FLOOR(@sAmount_C)) END 

	
	UPDATE sawb
	SET 
		sawb.wAmount_C = @sAmount_C,
		sawb.wAmount_S = @sAmount_S,
		sawb.wAmount_I = @sAmount_I,
		sawb.wAmount_CI = @sAmount_CI,
		sawb.wAmount_MI = @sAmount_MI		
	FROM #sAgentWalletBal sawb


	IF (@sAmount_C < 0 OR @sAmount_S < 0 OR @sAmount_I < 0 OR @sAmount_CI < 0 OR @sAmount_MI < 0)
	BEGIN
		SET @pErrCode = 999
		SET @pErrMsg = 'System Error'
		RETURN;
	END

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

			SELECT @sXMLStr = (
				SELECT 
					34 AS wCompNo,
					'3400000001' AS wCageCodeIn,
					@sCurDateTime AS wDate,
					@sShift AS wShift,
					@sCurDateTime AS wCurDateTime,
					sawb.wAgentCodeIn, 
					'CR' AS wTranType,
					'ASSIGN_POINT' AS wActionType,
					'CAPITAL' AS wType,
					'' AS wCapitalType,
					@pCurrCode AS wCurrCode,
					@pRatio AS wRatio,
					@pAmount AS wAmount,
					sawb.wAmount_C,
					sawb.wAmount_S,
					sawb.wAmount_I,
					sawb.wAmount_CI,
					sawb.wAmount_MI,
					'' AS wRemark,
					@sGuid AS wGuid,
					'' AS wChipGuid,
					'' AS wIOUGuid,
					1000000000 AS wUpdBy,
					1000000000 AS wAuthBy,
					@sCurDateTime AS wUpdDt,
					'C' AS wStatus,
					'I' AS RecordState
				FROM #sAgentWalletBal sawb
			FOR XML RAW('Record'), ROOT('DataSet'))

			INSERT INTO @sRtnWalletTran ( RowID )		
				EXEC [telb].[SetTelebetAgentWalletTran] @pXML = @sXMLStr, -- xml
					@pMainCompNo = 34, -- int
					@pTestMode = 0, -- int
					@pNonceToken = '', -- varchar(64)
					@pRtnTable = 'Y', -- char(1)
					@pErrCode = @pErrCode OUTPUT, -- int
					@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			IF @pErrCode != 0 BEGIN
				RAISERROR (@pErrMsg, 11, 1)
			END

			--2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
			--寫入eQueProcs wProcsType = 'TELEBET_WALLET_AGENT_ASSIGN_POINT_SMS'
			SELECT  @sXMLStr = (
				  SELECT RowID 
					FROM @sRtnWalletTran
				FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[SetQueProcs] 'TELEBET_WALLET_AGENT_ASSIGN_POINT_SMS', @sXMLStr, 0, '';

			SELECT @sXMLStr = (
				SELECT 
					@sDefaultCompNo AS wCompNo,
					@sDefaultCageCodeIn AS wCageCodeIn,
					ma.wAgentCodeIn,
					ma.wAgentCode_Old,
					mc.wTelbCustomerID AS wCustomerID,
					mc.wCustCName,
					mc.RowID AS wCustomerRid,
					'FUND_IN' AS wType,
					@pAmount AS wAmount,
					sawb.wAmount_C,
					sawb.wAmount_S,
					sawb.wAmount_I,
					sawb.wAmount_CI,
					sawb.wAmount_MI,
					sawb.wCurrCode,
					@sDefaultChipCode AS wChipCode,
					0 AS wWinLossAmt,
					203 AS wSysStage,
					2 AS wTelbTranVer,
					0 AS wTelebetTranRid,
					0 AS wTelebetTranDtlRid,
					0 AS wRollTranRid,
					@pSessionID AS wSessionID,
					1000000000 AS wUpdBy,
					@pRatio AS wRatio,
					@pAgentTotCustCurTableBal_HKD AS wAgentTotCustCurTableBal_HKD,
					@pAgentTotCustCurTableBal_CNY AS wAgentTotCustCurTableBal_CNY,
					@pAgentTotCustCurTableBal_PHP AS wAgentTotCustCurTableBal_PHP,
					@pFundInRid AS wRefRid,
					@sDefaultZoneCD AS wZoneCD,
					@sGuid AS wGuid
				FROM dbo.mAgent ma
				INNER JOIN dbo.mCustomer mc
					ON mc.wAgentCodeIn = ma.wAgentCodeIn
				INNER JOIN #sAgentWalletBal sawb
					ON sawb.wAgentCodeIn = ma.wAgentCodeIn
				WHERE 
					ma.wAgentCodeIn = @pAgentCodeIn
					AND mc.RowID = @pCustomerRid
			FOR XML RAW('Record'), ROOT('DataSet'))

			INSERT INTO #sTmpTelebetTran ( wCustomerRid, TelebetTranRid )			
			EXEC spa.SetProcessTelebetTran @pXML = @sXMLStr, -- xml
				@pXMLCheckOutData = NULL, -- xml
				@pActionType = 'I', -- char(1)
				@pUpdBy = 1000000000, -- bigint
				@pMainCompNo = @sDefaultCompNo, -- int
				@pNonceToken = NULL, -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT, -- nvarchar(200)
				@pTelebetTranRid = @sTelebetTranRid OUTPUT, -- bigint
				@pTelebetTranDtlRid = @sTelebetTranDtlRid OUTPUT -- bigint

			IF @pErrCode != 0 BEGIN
				RAISERROR (@pErrMsg, 11, 1)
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

		SELECT @pErrMsg
	    -- Write Log
	  	--EXEC spa.WriteErrorLog 34, 34, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

	END CATCH

	SELECT
		@sDefaultZoneCD AS wZoneCD,
		@sDefaultChipCode AS wChipCode,
		@sTelebetTranDtlRid AS wTelebetTranDtlRowID,
		sawb.wAmount_C,
		sawb.wAmount_S,
		sawb.wAmount_I,
		sawb.wAmount_CI,
		sawb.wAmount_MI		
	FROM #sAgentWalletBal sawb
	

		
	IF OBJECT_ID('tempdb..#sAgentWalletBal') IS NOT NULL
		DROP TABLE #sAgentWalletBal

	IF OBJECT_ID('tempdb..#sTmpTelebetTran') IS NOT NULL
		DROP TABLE #sTmpTelebetTran

	IF OBJECT_ID('tempdb..#sTmpTelbCustRatio') IS NOT NULL
		DROP TABLE #sTmpTelbCustRatio
END
GO
