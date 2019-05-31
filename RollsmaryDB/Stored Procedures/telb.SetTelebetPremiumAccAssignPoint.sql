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
	@pXML								XML,

    @pErrCode							INT = 0 OUTPUT,
    @pErrMsg							NVARCHAR(200) OUTPUT 

)
AS
BEGIN
	SET NOCOUNT ON;

	--/* DBML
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

	DECLARE
		@sBeginTranCount		INT = 0,
		@sXMLStr				XML,
		@sDefaultCompNo			INT = 34,
		@sDefaultCageCodeIn		VARCHAR(14) = '3400000001',
		@sDefaultZoneCD			VARCHAR(5),
		@sDefaultChipCode		VARCHAR(10) = 'HKDCNY',
		@sTelebetTranRid		BIGINT,
		@sTelebetTranDtlRid		BIGINT,	
		@sAmount_C				NUMERIC(18,4),
		@sAmount_S				NUMERIC(18,4),
		@sAmount_I				NUMERIC(18,4),
		@sAmount_CI				NUMERIC(18,4),
		@sAmount_MI				NUMERIC(18,4),
		@sGuid					VARCHAR(30) = dbo.fnGetGuid(34,'TBW'),
		@sDocHandle				INT;

	CREATE TABLE #sFundOutList (
		wZoneCD				VARCHAR(5),
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wAgentCodeIn		VARCHAR(14),
		wRefRid				BIGINT,
		wWithdrawal_Capital	NUMERIC(18,4),
		wWithdrawal_Win		NUMERIC(18,4),
		wCustCurTableBal	NUMERIC(18,4)
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO #sFundOutList
			( wZoneCD, wRefRid, withdrawal_Capital, withdrawal_Win, wCustCurTableBal )
	SELECT * 
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (	
		wZoneCD					VARCHAR(5),
		wFundOutRid				BIGINT,
		wWithdrawal_Capital		NUMERIC(18,4),
		wWithdrawal_Win			NUMERIC(18,4),
		wCustCurTableBal		NUMERIC(18,4)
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

		SELECT @pErrMsg
		RETURN;
	END

	-- Check CurrCode
	IF (SELECT TOP 1 wCurrCode FROM dbo.eTelebetTran ett WHERE ett.wSessionID = @pFmSessionID) <> @pCurrCode
	BEGIN
		SET @pErrCode = 1006
		SET @pErrMsg = 'ERR_INCORRECT_CURRCODE'

		SELECT @pErrMsg
		RETURN;
	END

	-- Check Ratio
	IF (SELECT TOP 1 ett.wRatio FROM dbo.eTelebetTran ett WHERE ett.wSessionID = @pFmSessionID) <> @pRatio
	BEGIN
		SET @pErrCode = 1006
		SET @pErrMsg = 'ERR_RATIO_NOT_MATCH'

		SELECT @pErrMsg
		RETURN;
	END

	IF (SELECT COUNT(1) FROM dbo.mCustomer mc WHERE mc.wIsTelbPremiumAcc = 'Y' AND mc.RowID = @pFmCustomerRid) = 0
	BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = 'ERR_CUSTOMER_NOT_PREMIUMACC'

		SELECT @pErrMsg
		RETURN;
	END


	IF (SELECT mc.wUpLvlCustomerRid FROM dbo.mCustomer mc WHERE mc.RowID = @pToCustomerRid) <> @pFmCustomerRid
	BEGIN
		SET @pErrCode = 1001
		SET @pErrMsg = 'ERR_UPLVLCUSTOMER_NOT_MATCH'

		SELECT @pErrMsg
		RETURN;
	END

	IF (@pAmount <> (@pAmount_C + @pAmount_S + @pAmount_I + @pAmount_CI + @pAmount_MI))
	BEGIN
		SET @pErrCode = 999
		SET @pErrMsg = 'ERR_AMOUNT_NOT_MATCH'

		SELECT @pErrMsg
		RETURN;
	END

	INSERT INTO #sAgentTelbAmtBal
			( wAgentCodeIn, wCurrCode, wRatio, wAmountBal, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI )		
	SELECT 
		ett.wAgentCodeIn,
		ett.wCurrCode,
		ett.wRatio,
		SUM(ettd.wAmount * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END) AS wAmountBal,
		SUM(ettd.wAmount_C * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END) AS wAmount_C,
		SUM(ettd.wAmount_S * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END) AS wAmount_S,
		SUM(ettd.wAmount_I * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END) AS wAmount_I,
		SUM(ettd.wAmount_CI * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END) AS wAmount_CI,
		SUM(ettd.wAmount_MI * CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE -1 END) AS wAmount_MI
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

	IF (SELECT sawb.wAmountBal FROM #sAgentTelbAmtBal sawb) < @pAmount OR (SELECT COUNT(*) FROM #sAgentTelbAmtBal sawb) = 0
	BEGIN
		SET @pErrCode = 4004
		SET @pErrMsg = 'Credit not enough'
		RETURN;
	END

	SELECT
		@sAmount_C = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_C / sawb.wAmountBal,
		@sAmount_S = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_S / sawb.wAmountBal,
		@sAmount_I = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_I / sawb.wAmountBal,
		@sAmount_CI = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_CI / sawb.wAmountBal,
		@sAmount_MI = @pAmount * (1 - (@pRatio/ 100)) * sawb.wAmount_MI / sawb.wAmountBal
	FROM #sAgentTelbAmtBal sawb

	SET @sAmount_C = @pAmount - (FLOOR(@sAmount_S) + FLOOR(@sAmount_I) + FLOOR(@sAmount_CI) + FLOOR(@sAmount_MI))
	SET @sAmount_S = @pAmount - (FLOOR(@sAmount_C) + FLOOR(@sAmount_I) + FLOOR(@sAmount_CI) + FLOOR(@sAmount_MI))
	SET @sAmount_I = @pAmount - (FLOOR(@sAmount_S) + FLOOR(@sAmount_C) + FLOOR(@sAmount_CI) + FLOOR(@sAmount_MI))
	SET @sAmount_CI = @pAmount - (FLOOR(@sAmount_S) + FLOOR(@sAmount_I) + FLOOR(@sAmount_C) + FLOOR(@sAmount_MI))
	SET @sAmount_MI = @pAmount - (FLOOR(@sAmount_S) + FLOOR(@sAmount_I) + FLOOR(@sAmount_CI) + FLOOR(@sAmount_C))

	UPDATE sawb
	SET 
		sawb.wAmount_C = @sAmount_C,
		sawb.wAmount_S = @sAmount_S,
		sawb.wAmount_I = @sAmount_I,
		sawb.wAmount_CI = @sAmount_CI,
		sawb.wAmount_MI = @sAmount_MI		
	FROM #sAgentTelbAmtBal sawb

	IF (@sAmount_C <> @pAmount_C OR @sAmount_S <> @pAmount_S OR @sAmount_I <> @pAmount_I OR @sAmount_CI <> @pAmount_CI OR @sAmount_MI <> @pAmount_MI)
	BEGIN
		SET @pErrCode = 999
		SET @pErrMsg = 'AMOUNT_NOT_MATCH'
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
					@sDefaultChipCode + CASE WHEN @pRatio > 0 THEN 'B' ELSE 'A' END AS wChipCode,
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
					sfol.wCustCurTableBal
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
					@sDefaultChipCode + CASE WHEN @pRatio > 0 THEN 'B' ELSE 'A' END AS wChipCode,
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
				@sDefaultChipCode + CASE WHEN @pRatio > 0 THEN 'B' ELSE 'A' END AS wChipCode,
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
END
GO
