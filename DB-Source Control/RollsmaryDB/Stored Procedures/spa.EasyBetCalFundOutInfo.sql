SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[EasyBetCalFundOutInfo]

	@pSessionID				BIGINT = 0,
	@pFundOutProcessAmt		NUMERIC(18,4) = 0

AS
BEGIN
SET NOCOUNT ON;
	
	CREATE TABLE #sZoneGameResult
	(
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wZoneCD				VARCHAR(5),
		wSessionID			BIGINT,
		wCapitalAmt_Out		NUMERIC(18,4) DEFAULT 0,
		wWinAmt_Out			NUMERIC(18,4) DEFAULT 0,
		wWinLossAmt			NUMERIC(18,4) DEFAULT 0,
		wCapitalAmt			NUMERIC(18,4) DEFAULT 0,
		wFundOut_Capital	NUMERIC(18,4) DEFAULT 0,
		wFundOut_Win		NUMERIC(18,4) DEFAULT 0
	)

	CREATE TABLE #sEasyBetGameHist (
		RowID						BIGINT, 
		wZoneCD						VARCHAR(5),
		wCompNo						INT, 
		wCageCodeIn					VARCHAR(14), 
		wSessionID					BIGINT, 
		wTranType					VARCHAR(20), 
		wTranDateTime				DATETIME2(7), 
		wBetAmt						NUMERIC, 
		wBetResult					VARCHAR(5), 
		wWinlossAmt					NUMERIC(18,4), 
		wTranAmt					NUMERIC(18,4), 
		wBalBfAmt					NUMERIC(18,4), 
		wBalAmt						NUMERIC(18,4), 
		wNRefTranAmt				NUMERIC(18,4), 
		wNRefBalBfAmt				NUMERIC(18,4), 
		wNRefBalAmt					NUMERIC(18,4), 
		wStatus						VARCHAR(1), 
		wUpdBy						BIGINT, 
		wUpdDt						DATETIME2, 
		wImportRid					BIGINT, 
		wSeqNo						BIGINT, 
		wFundInRid					BIGINT, 
		wFundOutRid					BIGINT, 
		wPropsChipRollTranRid		BIGINT
	)

	CREATE TABLE #sTelebetTran (
		wSessionID					BIGINT, 
		wZoneCD						VARCHAR(5),
		wCurDateTime				DATETIME2(7), 
		wType						VARCHAR(20), 
		wAmount						NUMERIC,  
		wCompNo						INT, 
		wCageCodeIn					VARCHAR(14), 
		wGuid						VARCHAR(30), 
		wAmount_C					NUMERIC(18,4), 
		wAmount_S					NUMERIC(18,4), 
		wAmount_I					NUMERIC(18,4), 
		wAmount_CI					NUMERIC(18,4), 
		wAmount_MI					NUMERIC(18,4), 	
		wWithdrawal_Capital			NUMERIC(18,4), 
		wWithdrawal_Win				NUMERIC(18,4), 
		wRefRid						BIGINT
	)	

	INSERT INTO #sEasyBetGameHist
			( RowID, wZoneCD, wCompNo, wCageCodeIn, wSessionID, wTranType, wTranDateTime, wBetAmt, wBetResult, wWinlossAmt,
				wTranAmt, wBalBfAmt, wBalAmt, wNRefTranAmt, wNRefBalBfAmt, wNRefBalAmt, wStatus, wUpdBy, wUpdDt, wImportRid,
				wSeqNo, wFundInRid, wFundOutRid, wPropsChipRollTranRid )
	SELECT 
		eebgh.RowID, 
		mtcs.wZoneCD,
		eebgh.wCompNo, 
		eebgh.wCageCodeIn, 
		eebgh.wSessionID, 
		eebgh.wTranType, 
		eebgh.wTranDateTime,
		eebgh.wBetAmt, 
		eebgh.wBetResult, 
		eebgh.wWinlossAmt, 
		eebgh.wTranAmt, 
		eebgh.wBalBfAmt, 
		eebgh.wBalAmt,
		eebgh.wNRefTranAmt, 
		eebgh.wNRefBalBfAmt, 
		eebgh.wNRefBalAmt, 
		eebgh.wStatus, 
		eebgh.wUpdBy, 
		eebgh.wUpdDt,
		eebgh.wImportRid, 
		eebgh.wSeqNo, 
		eebgh.wFundInRid, 
		eebgh.wFundOutRid, 
		eebgh.wPropsChipRollTranRid 
	FROM telb.eEasyBetGameHist eebgh
	INNER JOIN dbo.mTelebetCompSet mtcs
		ON mtcs.wCompNo = eebgh.wCompNo
		AND mtcs.wCageCodeIn = eebgh.wCageCodeIn
	WHERE 
		eebgh.wSessionID = @pSessionID
	ORDER BY 
		eebgh.wTranDateTime

	INSERT INTO #sTelebetTran
			( wSessionID, wZoneCD, wCurDateTime, wType, wAmount, wCompNo, wCageCodeIn, wGuid, wAmount_C, wAmount_S,
				wAmount_I, wAmount_CI, wAmount_MI, wWithdrawal_Capital, wWithdrawal_Win, wRefRid )
	SELECT 
		ett.wSessionID, 
		mtcs.wZoneCD,
		ettd.wCurDateTime,
		ettd.wType,
		ettd.wAmount,
		ettd.wCompNo,
		ettd.wCageCodeIn,
		ettd.wGuid,
		ettd.wAmount_C,
		ettd.wAmount_S,
		ettd.wAmount_I,
		ettd.wAmount_CI,
		ettd.wAmount_MI,
		ettd.wWithdrawal_Capital,
		ettd.wWithdrawal_Win,
		ettd.wRefRid
	FROM dbo.eTelebetTran ett
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN dbo.mTelebetCompSet mtcs
		ON mtcs.wCompNo = ettd.wCompNo
		AND mtcs.wCageCodeIn = ettd.wCageCodeIn
	WHERE 
		ett.wSessionID = @pSessionID
		AND ettd.wType IN ('FUND_IN', 'FUND_OUT_PROCESS')


	INSERT INTO #sZoneGameResult
			( wCompNo, wCageCodeIn, wZoneCD, wSessionID, wCapitalAmt_Out, wWinAmt_Out, wWinLossAmt, wCapitalAmt,
				wFundOut_Capital, wFundOut_Win )
	SELECT 
		mtcs.wCompNo,
		mtcs.wCageCodeIn,
		mtcs.wZoneCD,
		@pSessionID,
		0, 
		0,
		0,
		ISNULL(SUM(CASE WHEN stt.wType = 'FUND_IN' THEN stt.wAmount ELSE 0 END), 0) AS wCapitalAmt,
		ISNULL(SUM(CASE WHEN stt.wType = 'FUND_OUT_PROCESS' THEN stt.wWithdrawal_Capital ELSE 0 END), 0) AS wFundOut_Capital,
		ISNULL(SUM(CASE WHEN stt.wType = 'FUND_OUT_PROCESS' THEN stt.wWithdrawal_Win ELSE 0 END), 0) AS wFundOut_Win
	FROM dbo.mTelebetCompSet mtcs
	LEFT JOIN #sTelebetTran stt
		ON stt.wCompNo = mtcs.wCompNo
		AND stt.wCageCodeIn = mtcs.wCageCodeIn
		AND stt.wZoneCD = mtcs.wZoneCD
	GROUP BY
		mtcs.wCompNo,
		mtcs.wCageCodeIn,
		mtcs.wZoneCD,
		stt.wSessionID

	;WITH cteGameHist AS (
		SELECT 
			eebgh.wCompNo,
			eebgh.wCageCodeIn,
			eebgh.wZoneCD,
			eebgh.wSessionID,
			SUM(eebgh.wWinlossAmt) AS wWinLossAmt
		FROM #sEasyBetGameHist eebgh
		WHERE 
			eebgh.wTranType = 'BH'
		GROUP BY
			eebgh.wCompNo,
			eebgh.wCageCodeIn,
			eebgh.wZoneCD,
			eebgh.wSessionID
	)
	UPDATE szgr
	SET 
		szgr.wWinLossAmt = ISNULL(cg.wWinLossAmt, 0) - szgr.wFundOut_Win,
		szgr.wCapitalAmt = szgr.wCapitalAmt - szgr.wFundOut_Capital
	FROM #sZoneGameResult szgr
	INNER JOIN cteGameHist cg
		ON cg.wCompNo = szgr.wCompNo
		AND cg.wCageCodeIn = szgr.wCageCodeIn
		AND cg.wZoneCD = szgr.wZoneCD
		AND cg.wSessionID = szgr.wSessionID

	DELETE #sZoneGameResult
	WHERE 
		wWinLossAmt = 0 
		AND wCapitalAmt = 0
		AND wFundOut_Capital = 0
		AND wFundOut_Win = 0
	
	-- Checking
	DECLARE
		@sTotalWinLoss	NUMERIC(18,4),
		@sTotalCapital	NUMERIC(18,4)

	SELECT 
		@sTotalWinLoss = SUM(szgr.wWinLossAmt), 
		@sTotalCapital = SUM(szgr.wCapitalAmt) 
	FROM #sZoneGameResult szgr
	
	IF @pFundOutProcessAmt > @sTotalCapital + @sTotalWinLoss BEGIN
		RAISERROR('Not enough Amount.', 11, 1);
		GOTO SPReturn
	END

	-- 扣win錢
	IF (@sTotalWinLoss > 0) BEGIN
		DECLARE 
			@sWinZone		VARCHAR(5),
			@sWinLossAmt	NUMERIC(18,4)

		DECLARE win_cursor CURSOR FOR
			SELECT 
				sfor.wZoneCD,
				sfor.wWinLossAmt
			FROM #sZoneGameResult sfor
			WHERE 
				sfor.wWinLossAmt > 0
			ORDER BY
				sfor.wZoneCD
		OPEN win_cursor;
		FETCH NEXT FROM win_cursor INTO @sWinZone, @sWinLossAmt
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF @pFundOutProcessAmt = 0 
				BREAK
			
			IF @pFundOutProcessAmt > @sWinLossAmt BEGIN
				UPDATE szgr SET szgr.wWinAmt_Out = @sWinLossAmt FROM #sZoneGameResult szgr WHERE szgr.wZoneCD = @sWinZone
				SET @pFundOutProcessAmt = @pFundOutProcessAmt - @sWinLossAmt;
			END
			ELSE
			BEGIN
				UPDATE szgr SET szgr.wWinAmt_Out = @pFundOutProcessAmt FROM #sZoneGameResult szgr WHERE szgr.wZoneCD = @sWinZone
				SET @pFundOutProcessAmt = 0;
			END

			FETCH NEXT FROM win_cursor INTO @sWinZone, @sWinLossAmt
		END
		CLOSE win_cursor
		DEALLOCATE win_cursor
	END	

	-- 扣本金錢
	DECLARE 
		@sCapitalZone		VARCHAR(5),
		@sCapitalLossAmt	NUMERIC(18,4)

	DECLARE capital_cursor CURSOR FOR
		SELECT 
			sfor.wZoneCD,
			sfor.wCapitalAmt
		FROM #sZoneGameResult sfor
		WHERE 
			sfor.wCapitalAmt > 0
		ORDER BY
			sfor.wZoneCD
	OPEN capital_cursor;
	FETCH NEXT FROM capital_cursor INTO @sCapitalZone, @sCapitalLossAmt
	WHILE @@FETCH_STATUS = 0
	BEGIN
		IF @pFundOutProcessAmt = 0 
			BREAK
			
		IF @pFundOutProcessAmt > @sCapitalLossAmt BEGIN
			UPDATE szgr SET szgr.wCapitalAmt_Out = @sCapitalLossAmt FROM #sZoneGameResult szgr WHERE szgr.wZoneCD = @sCapitalZone
			SET @pFundOutProcessAmt = @pFundOutProcessAmt - @sCapitalLossAmt;
		END
		ELSE
		BEGIN
			UPDATE szgr SET szgr.wCapitalAmt_Out = @pFundOutProcessAmt FROM #sZoneGameResult szgr WHERE szgr.wZoneCD = @sCapitalZone
			SET @pFundOutProcessAmt = 0;
		END

		FETCH NEXT FROM capital_cursor INTO @sCapitalZone, @sCapitalLossAmt
	END
	CLOSE capital_cursor
	DEALLOCATE capital_cursor

SPReturn:
	SELECT sfor.* FROM #sZoneGameResult sfor	

	IF OBJECT_ID('tempdb..#sTelebetTran') IS NOT NULL
		DROP TABLE #sTelebetTran

	IF OBJECT_ID('tempdb..#sEasyBetGameHist') IS NOT NULL
		DROP TABLE #sEasyBetGameHist

	IF OBJECT_ID('tempdb..#sZoneGameResult') IS NOT NULL
		DROP TABLE #sZoneGameResult

END
GO
