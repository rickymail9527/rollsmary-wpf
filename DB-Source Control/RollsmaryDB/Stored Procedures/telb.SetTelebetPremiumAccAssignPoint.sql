SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetTelebetPremiumAccAssignPoint]
/*
	版面: API
*/
(
    @pFmSessionID						BIGINT = -1,
	@pFmAgentCodeIn						VARCHAR(14) = '',
	@pFmCustomerRid						BIGINT = 0,
	@pCurrCode							VARCHAR(3) = 'CNY',
	@pRatio								NUMERIC(18,4) = 0,
	@pAmount							NUMERIC(18,4) = 0,
	
	@pToSessionID						BIGINT = -1,
	@pToCustomerRid						BIGINT = 0,

	@pAmount_C							NUMERIC(18,4) = 0,
	@pAmount_S							NUMERIC(18,4) = 0,
	@pAmount_I							NUMERIC(18,4) = 0,
	@pAmount_CI							NUMERIC(18,4) = 0,
	@pAmount_MI							NUMERIC(18,4) = 0,

	@pAgentTotCustCurTableBal_HKD		NUMERIC(18,4) = 0,
	@pAgentTotCustCurTableBal_CNY		NUMERIC(18,4) = 0,
	@pAgentTotCustCurTableBal_PHP		NUMERIC(18,4) = 0,

	@pFundInRid							BIGINT = 0,
	@pFmCustCurTableBal					NUMERIC(18,4) = 0,
	@pXML								XML,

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

	IF (SELECT patindex('%.%',reverse(replace(rtrim(replace(convert(varchar(100),@pAmount),'0',' ')),' ','0')))-1) > 0
	BEGIN
		SET @pErrCode = 999
		SET @pErrMsg = 'System Error'
		RETURN;
	END

	DECLARE
		@sBeginTranCount		INT = 0,
		@sXMLStr				XML,
		@sDefaultCompNo			INT = 34,
		@sDefaultCageCodeIn		VARCHAR(14) = '3400000001',
		@sDefaultZoneCD			VARCHAR(5),
		@sDefaultChipCode		VARCHAR(10) = 'EB',
		@sTelebetTranRid		BIGINT,
		@sTelebetTranDtlRid		BIGINT,	
		@sAmount_C				NUMERIC(18,4),
		@sAmount_S				NUMERIC(18,4),
		@sAmount_I				NUMERIC(18,4),
		@sAmount_CI				NUMERIC(18,4),
		@sAmount_MI				NUMERIC(18,4),
		@sGuid					VARCHAR(30) = dbo.fnGetGuid(34,'TBW'),
		@sDocHandle				INT,
		@sWinLoss				NUMERIC(18,4);

	CREATE TABLE #sFundOutList (
		wZoneCD				VARCHAR(5),
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wAgentCodeIn		VARCHAR(14),
		wRefRid				BIGINT,
		wWithdrawal_Capital	NUMERIC(18,4),
		wWithdrawal_Win		NUMERIC(18,4)		
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO #sFundOutList
			( wZoneCD, wRefRid, wWithdrawal_Capital, wWithdrawal_Win )
	SELECT * 
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (	
		wZoneCD					VARCHAR(5),
		wFundOutRid				BIGINT,
		wWithdrawal_Capital		NUMERIC(18,4),
		wWithdrawal_Win			NUMERIC(18,4)
	)

	
	UPDATE sfol
	SET 
		sfol.wCompNo = mtcs.wCompNo, 
		sfol.wCageCodeIn = mtcs.wCageCodeIn,
		sfol.wAgentCodeIn = @pFmAgentCodeIn
	FROM #sFundOutList sfol
	INNER JOIN dbo.mTelebetCompSet mtcs
		ON mtcs.wZoneCD = sfol.wZoneCD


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

	SELECT @pErrCode = 0, @pErrMsg = '';

	CREATE TABLE #sAgentTelbAmtBal (
		wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wRatio					NUMERIC(18,4),
		wAmountBal				NUMERIC(18,4),
		wFundInBal				NUMERIC(18,4),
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

	CREATE TABLE #sRtn (
		wZoneCD					VARCHAR(5),
		wChipCode				VARCHAR(10),
		wTelebetTranDtlRowID	BIGINT,		
		wAmount_C				NUMERIC(18,4),
		wAmount_S				NUMERIC(18,4),
		wAmount_I				NUMERIC(18,4),
		wAmount_CI				NUMERIC(18,4),
		wAmount_MI				NUMERIC(18,4)
	)

	SELECT @sDefaultZoneCD = mtcs.wZoneCD FROM dbo.mTelebetCompSet mtcs
	WHERE 
		mtcs.wCompNo = @sDefaultCompNo
		AND mtcs.wCageCodeIn = @sDefaultCageCodeIn

	-- Check SessionID
	IF (SELECT COUNT(1) FROM dbo.eTelebetTran ett WHERE ett.wSessionID = @pFmSessionID) = 0
	BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = 'ERR_SESSIONID_NOT_EXIST'

		RETURN;
	END

	-- Check CurrCode
	IF (SELECT TOP 1 wCurrCode FROM dbo.eTelebetTran ett WHERE ett.wSessionID = @pFmSessionID) <> @pCurrCode
	BEGIN
		SET @pErrCode = 1006
		SET @pErrMsg = 'ERR_INCORRECT_CURRCODE'

		RETURN;
	END

	-- Check Ratio
	IF (SELECT TOP 1 ett.wRatio FROM dbo.eTelebetTran ett WHERE ett.wSessionID = @pFmSessionID) <> @pRatio
	BEGIN
		SET @pErrCode = 1006
		SET @pErrMsg = 'ERR_RATIO_NOT_MATCH'

		RETURN;
	END

	IF (SELECT COUNT(1) FROM dbo.mCustomer mc WHERE mc.wIsTelbPremiumAcc = 'Y' AND mc.RowID = @pFmCustomerRid) = 0
	BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = 'ERR_CUSTOMER_NOT_PREMIUMACC'

		RETURN;
	END


	IF (SELECT mc.wUpLvlCustomerRid FROM dbo.mCustomer mc WHERE mc.RowID = @pToCustomerRid) <> @pFmCustomerRid
	BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = 'ERR_UPLVLCUSTOMER_NOT_MATCH'

		RETURN;
	END

	
	INSERT INTO #sAgentTelbAmtBal
			( wAgentCodeIn, wCurrCode, wRatio, wAmountBal, wFundInBal, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI )		
	SELECT 
		ett.wAgentCodeIn,
		ett.wCurrCode,
		ett.wRatio,
		SUM(ettd.wAmount * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END) AS wAmountBal,
		SUM(ettd.wAmount * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE 0 END) AS wFundInBal,
		SUM(ettd.wAmount_C * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE 0 END) AS wAmount_C,
		SUM(ettd.wAmount_S * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE 0 END) AS wAmount_S,
		SUM(ettd.wAmount_I * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE 0 END) AS wAmount_I,
		SUM(ettd.wAmount_CI * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE 0 END) AS wAmount_CI,
		SUM(ettd.wAmount_MI * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE 0 END) AS wAmount_MI
	FROM dbo.eTelebetTranDtl ettd
	INNER JOIN dbo.eTelebetTran ett
		ON ett.RowID = ettd.wTelebetTranRid
	WHERE 
		ett.wSessionID = @pFmSessionID
		AND ettd.wType IN ('FUND_IN', 'FUND_OUT')
	GROUP BY 
		ett.wAgentCodeIn,
		ett.wCurrCode,
		ett.wRatio

	SELECT @sWinLoss = SUM(eebgh.wWinlossAmt) FROM telb.eEasyBetGameHist eebgh
	WHERE eebgh.wSessionID = @pFmSessionID
	AND eebgh.wTranType = 'BH'

	UPDATE satab SET satab.wAmountBal = wAmountBal + @sWinLoss
	FROM #sAgentTelbAmtBal satab

	IF (SELECT sawb.wAmountBal FROM #sAgentTelbAmtBal sawb) < @pAmount OR (SELECT COUNT(*) FROM #sAgentTelbAmtBal sawb) = 0
	BEGIN
		SET @pErrCode = 4004
		SET @pErrMsg = 'Credit not enough'

		RETURN;
	END

	IF (SELECT COUNT(*) FROM #sAgentTelbAmtBal satab WHERE satab.wRatio = @pRatio AND satab.wCurrCode = @pCurrCode AND (satab.wAmount_C <> @pAmount_C OR satab.wAmount_S <> @pAmount_S
				OR satab.wAmount_I <> @pAmount_I OR satab.wAmount_CI <> @pAmount_CI OR satab.wAmount_MI <> @pAmount_MI)) > 0
	BEGIN
		SET @pErrCode = 7091
		SET @pErrMsg = 'AMOUNT_NOT_MATCH'

		RETURN;
	END

	DECLARE @sIsCheckSum VARCHAR(1) = 'N'
	SELECT @sIsCheckSum = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_SCM_CHECKSUM_ON'

	IF @sIsCheckSum = 'Y' BEGIN
		DECLARE @sAmountBal NUMERIC(18,4)
		SELECT @sAmountBal = sawb.wAmountBal FROM #sAgentTelbAmtBal sawb

		IF @sAmountBal <> (@pFmCustCurTableBal + @pAmount) BEGIN
			SET @pErrCode = 7081
			SET @pErrMsg = 'Check sum not match, (' + CAST(@pFmSessionID AS VARCHAR(10)) + ' : ' + CAST(@sAmountBal AS VARCHAR(20)) + ')'
			
			RETURN;
		END
	END

	
	

	SELECT
		@sAmount_C = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_C / sawb.wFundInBal,
		@sAmount_S = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_S / sawb.wFundInBal,
		@sAmount_I = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_I / sawb.wFundInBal,
		@sAmount_CI = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_CI / sawb.wFundInBal,
		@sAmount_MI = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_MI / sawb.wFundInBal
	FROM #sAgentTelbAmtBal sawb

	SET @sAmount_C = @pAmount * (1 - (@pRatio/ 100)) * @sAmount_C / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI)
	SET @sAmount_S = @pAmount * (1 - (@pRatio/ 100)) * @sAmount_S / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI) 
	SET @sAmount_I = @pAmount * (1 - (@pRatio/ 100)) * @sAmount_I / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI) 
	SET @sAmount_CI = @pAmount * (1 - (@pRatio/ 100)) * @sAmount_CI / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI) 
	SET @sAmount_MI = @pAmount * (1 - (@pRatio/ 100)) * @sAmount_MI / (@sAmount_C + @sAmount_S + @sAmount_I + @sAmount_CI + @sAmount_MI)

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
	FROM #sAgentTelbAmtBal sawb	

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

		-- Funt Out
		SELECT @sXMLStr = (
				SELECT 
					sfol.wCompNo,
					sfol.wCageCodeIn,
					ma.wAgentCodeIn,
					ma.wAgentCode_Old,
					mc.wTelbCustomerID AS wCustomerID,
					mc.wCustCName,
					mc.RowID AS wCustomerRid,
					'FUND_OUT' AS wType,
					'C' AS wSysStatus,
					@pAmount AS wAmount,
					@sAmount_C AS wAmount_C,
					@sAmount_S AS wAmount_S,
					@sAmount_I AS wAmount_I,
					@sAmount_CI AS wAmount_CI,
					@sAmount_MI AS wAmount_MI,
					@pCurrCode AS wCurrCode,
					@sDefaultChipCode AS wChipCode,
					0 AS wWinLossAmt,
					203 AS wSysStage,
					2 AS wTelbTranVer,
					0 AS wTelebetTranRid,
					0 AS wTelebetTranDtlRid,
					0 AS wRollTranRid,
					@pFmSessionID AS wSessionID,
					1000000000 AS wUpdBy,
					@pRatio AS wRatio,
					@pAgentTotCustCurTableBal_HKD AS wAgentTotCustCurTableBal_HKD,
					@pAgentTotCustCurTableBal_CNY AS wAgentTotCustCurTableBal_CNY,
					@pAgentTotCustCurTableBal_PHP AS wAgentTotCustCurTableBal_PHP,
					sfol.wRefRid,
					@sDefaultZoneCD AS wZoneCD,
					@sGuid AS wGuid,
					sfol.wWithdrawal_Capital,
					sfol.wWithdrawal_Win,
					@pFmCustCurTableBal AS wCustCurTableBal
				FROM #sFundOutList sfol
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = sfol.wAgentCodeIn
				INNER JOIN dbo.mCustomer mc
					ON mc.wAgentCodeIn = ma.wAgentCodeIn				
				WHERE 
					ma.wAgentCodeIn = @pFmAgentCodeIn
					AND mc.RowID = @pFmCustomerRid
			FOR XML RAW('Record'), ROOT('DataSet'))

			INSERT INTO #sTmpTelebetTran ( wCustomerRid, TelebetTranRid )			
			EXEC spa.SetProcessTelebetTran @pXML = @sXMLStr, -- xml
				@pXMLCheckOutData = NULL, -- xml
				@pActionType = 'O', -- char(1)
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

			--INSERT INTO #sRtn
			--		( wZoneCD, wChipCode, wTelebetTranDtlRowID, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI )
			--SELECT
			--	@sDefaultZoneCD AS wZoneCD,
			--	@sDefaultChipCode + CASE WHEN @pRatio > 0 THEN 'B' ELSE 'A' END AS wChipCode,
			--	@sTelebetTranDtlRid AS wTelebetTranDtlRowID,
			--	sawb.wAmount_C,
			--	sawb.wAmount_S,
			--	sawb.wAmount_I,
			--	sawb.wAmount_CI,
			--	sawb.wAmount_MI		
			--FROM #sAgentTelbAmtBal sawb


			-- Fund In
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
					@sAmount_C AS wAmount_C,
					@sAmount_S AS wAmount_S,
					@sAmount_I AS wAmount_I,
					@sAmount_CI AS wAmount_CI,
					@sAmount_MI AS wAmount_MI,
					@pCurrCode AS wCurrCode,
					@sDefaultChipCode AS wChipCode,
					0 AS wWinLossAmt,
					203 AS wSysStage,
					2 AS wTelbTranVer,
					0 AS wTelebetTranRid,
					0 AS wTelebetTranDtlRid,
					0 AS wRollTranRid,
					@pToSessionID AS wSessionID,
					1000000000 AS wUpdBy,
					@pRatio AS wRatio,
					CASE WHEN @pCurrCode = 'HKD' THEN @pAmount ELSE 0 END AS wAgentTotCustCurTableBal_HKD,
					CASE WHEN @pCurrCode = 'CNY' THEN @pAmount ELSE 0 END AS wAgentTotCustCurTableBal_CNY,
					CASE WHEN @pCurrCode = 'PHP' THEN @pAmount ELSE 0 END AS wAgentTotCustCurTableBal_PHP,
					@pFundInRid AS wRefRid,
					@sDefaultZoneCD AS wZoneCD,
					@sGuid AS wGuid
				FROM dbo.mAgent ma
				INNER JOIN dbo.mCustomer mc
					ON mc.wAgentCodeIn = ma.wAgentCodeIn				
				WHERE 
					ma.wAgentCodeIn = @pFmAgentCodeIn
					AND mc.RowID = @pToCustomerRid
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

			INSERT INTO #sRtn
					( wZoneCD, wChipCode, wTelebetTranDtlRowID, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI )
			SELECT
				@sDefaultZoneCD AS wZoneCD,
				@sDefaultChipCode AS wChipCode,
				@sTelebetTranDtlRid AS wTelebetTranDtlRowID,
				sawb.wAmount_C,
				sawb.wAmount_S,
				sawb.wAmount_I,
				sawb.wAmount_CI,
				sawb.wAmount_MI		
			FROM #sAgentTelbAmtBal sawb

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
	  	EXEC spa.WriteErrorLog 34, 34, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	SELECT 
		sr.wZoneCD, 
		sr.wChipCode, 
		sr.wTelebetTranDtlRowID, 
		sr.wAmount_C, 
		sr.wAmount_S, 
		sr.wAmount_I, 
		sr.wAmount_CI,
		sr.wAmount_MI 
	FROM #sRtn sr


	IF OBJECT_ID('tempdb..#sAgentTelbAmtBal') IS NOT NULL
		DROP TABLE #sAgentTelbAmtBal

	IF OBJECT_ID('tempdb..#sTmpTelebetTran') IS NOT NULL
		DROP TABLE #sTmpTelebetTran

	IF OBJECT_ID('tempdb..#sFundOutList') IS NOT NULL
		DROP TABLE #sFundOutList

	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
END
GO
