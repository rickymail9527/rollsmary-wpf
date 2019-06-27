SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetTelebetAgentAssignPoint]
/*
	版面: API
*/
(
    @pSessionID							BIGINT,
	@pAgentCodeIn						VARCHAR(14),
	@pCustomerRid						BIGINT,
	@pCurrCode							VARCHAR(3),
	@pRatio								NUMERIC(18,4),
	@pAmount							NUMERIC(18,4),
	@pFundInRid							BIGINT,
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
		@sDefaultChipCode		VARCHAR(10) = 'HKDCNY',
		@sTelebetTranRid		BIGINT,
		@sTelebetTranDtlRid		BIGINT,		
		@sBeginTranCount		INT = 0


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
			( wAgentCodeIn, wCurrCode, wRatio, wAmountBal, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI )
	SELECT 
		etawb.wAgentCodeIn,
		etawb.wCurrCode,
		etawb.wRatio,
		SUM(etawb.wAmount) AS wAmountBal,
		SUM(CASE WHEN etawb.wActionType = 'CASH_IN' AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_C ELSE 0 END) AS wAmount_C,
		SUM(CASE WHEN etawb.wActionType = 'CASH_IN' AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_S ELSE 0 END) AS wAmount_S,
		SUM(CASE WHEN etawb.wActionType = 'CASH_IN' AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_I ELSE 0 END) AS wAmount_I,
		SUM(CASE WHEN etawb.wActionType = 'CASH_IN' AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_CI ELSE 0 END) AS wAmount_CI,
		SUM(CASE WHEN etawb.wActionType = 'CASH_IN' AND etawb.wType = 'CAPITAL' THEN etawb.wAmount_MI ELSE 0 END) AS wAmount_MI
	FROM telb.eTelebetAgentWalletBal etawb
	WHERE 
		etawb.wAgentCodeIn = @pAgentCodeIn
		AND etawb.wCurrCode = @pCurrCode
		AND etawb.wRatio = @pRatio
	GROUP BY
		etawb.wAgentCodeIn,
		etawb.wCurrCode,
		etawb.wRatio

	IF (SELECT sawb.wAmountBal FROM #sAgentWalletBal sawb) < @pAmount OR (SELECT COUNT(*) FROM #sAgentWalletBal sawb) = 0
	BEGIN
		SET @pErrCode = 4004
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
		@sAmount_C = @pAmount * sawb.wAmount_C / sawb.wAmountBal,
		@sAmount_S = @pAmount * sawb.wAmount_S / sawb.wAmountBal,
		@sAmount_I = @pAmount * sawb.wAmount_I / sawb.wAmountBal,
		@sAmount_CI = @pAmount * sawb.wAmount_CI / sawb.wAmountBal,
		@sAmount_MI = @pAmount * sawb.wAmount_MI / sawb.wAmountBal
	FROM #sAgentWalletBal sawb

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
	FROM #sAgentWalletBal sawb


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

			EXEC [telb].[SetTelebetAgentWalletTran] @pXML = @sXMLStr, -- xml
				@pMainCompNo = 34, -- int
				@pTestMode = 0, -- int
				@pNonceToken = '', -- varchar(64)
				@pRtnTable = 'N', -- char(1)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			IF @pErrCode != 0 BEGIN
				RAISERROR (@pErrMsg, 11, 1)
			END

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
					@sDefaultChipCode + CASE WHEN @pRatio > 0 THEN 'B' ELSE 'A' END AS wChipCode,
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
		@sDefaultChipCode + CASE WHEN @pRatio > 0 THEN 'B' ELSE 'A' END AS wChipCode,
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
