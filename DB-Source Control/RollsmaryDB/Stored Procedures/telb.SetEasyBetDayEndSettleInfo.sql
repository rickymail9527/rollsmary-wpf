SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetEasyBetDayEndSettleInfo]

	@pDate			DATE = '2017-11-15',
	@pSessionID		BIGINT = 741740,
	@pAgentCodeIn	VARCHAR(14) = '',
	@pIsCreateRec	CHAR(1) = 'N'

AS
BEGIN
SET NOCOUNT ON;

	CREATE TABLE #sTelebetTranInfo
	(
		RowID						BIGINT,
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wCurDateTime				DATETIME2(7),
		wDate						DATE,
		wYearMth					VARCHAR(6),
		wSessionID					BIGINT,
		wSeqNo						INT,
		wCapital					NUMERIC(18,4),
		wCapital_C					NUMERIC(18,4),
		wCapital_S					NUMERIC(18,4),
		wCapital_I					NUMERIC(18,4),
		wCapital_CI					NUMERIC(18,4),
		wCapital_MI					NUMERIC(18,4),
		wRolling					NUMERIC(18,4),
		wTableCheckOutAmt			NUMERIC(18,4),
		wWinLoss					NUMERIC(18,4),
		wHasBet						CHAR(1),
		wHasFundIn					CHAR(1),
		wTips						NUMERIC(18,4),
		wPropsChipRollTranRid		BIGINT,
		wType						VARCHAR(15),
		wWithdrawal_Capital			NUMERIC(18,4),
		wWithdrawal_Win				NUMERIC(18,4)
	)

	CREATE TABLE #sTelebetTranInfo_CalLst
	(
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),	
		wSessionID					BIGINT,	
		wCapital					NUMERIC(18,4),
		wCapital_C					NUMERIC(18,4),
		wCapital_S					NUMERIC(18,4),
		wCapital_I					NUMERIC(18,4),
		wCapital_CI					NUMERIC(18,4),
		wCapital_MI					NUMERIC(18,4),
		wRolling					NUMERIC(18,4),
		wTableCheckOutAmt			NUMERIC(18,4),
		wWinLoss					NUMERIC(18,4),
		wBetCount					INT,
		wFundInCount				INT,
		wTips						NUMERIC(18,4),
		wPropsChipRollTranRid		BIGINT,
		wWithdrawal_Capital			NUMERIC(18,4),
		wWithdrawal_Win				NUMERIC(18,4),
		wImportRid					BIGINT
	)

	CREATE TABLE #sTmpGameHist (
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wSessionID					BIGINT,
		wTranType					VARCHAR(20),
		wTranDateTime				DATETIME2(7),
		wBetAmt						NUMERIC(18,4),
		wBetResult					VARCHAR(5),
		wWinlossAmt					NUMERIC(18,4),
		wTranAmt					NUMERIC(18,4),
		wBalBfAmt					NUMERIC(18,4),
		wBalAmt						NUMERIC(18,4),
		wNRefTranAmt				NUMERIC(18,4),
		wNRefBalBfAmt				NUMERIC(18,4),
		wNRefBalAmt					NUMERIC(18,4),
		wImportRid					BIGINT,
		wFundInRID					BIGINT,
		wFundOutRID					BIGINT,
		wPropsChipRollTranRid		BIGINT,
		wCapital_C					NUMERIC(18,4),
		wCapital_S					NUMERIC(18,4),
		wCapital_I					NUMERIC(18,4),
		wCapital_CI					NUMERIC(18,4),
		wCapital_MI					NUMERIC(18,4)
	)

	CREATE TABLE #sTeleBetCapitalLst (
		wSessionID					BIGINT,
		wTranDateTime				DATETIME2(7),
		wCapital_C					NUMERIC(18,4),
		wCapital_S					NUMERIC(18,4),
		wCapital_I					NUMERIC(18,4),
		wCapital_CI					NUMERIC(18,4),
		wCapital_MI					NUMERIC(18,4)
	)

	CREATE TABLE #sShiftCutLst (
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wStartDateTime		DATETIME2(7),
		wEndDateTime		DATETIME2(7)
	)

	CREATE TABLE #sTeleBetDtlLst (
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wCurDateTime				DATETIME2(7),
		wSessionID					BIGINT,
		wType						VARCHAR(20),
		wAmount						NUMERIC(18,4),
		wAmount_C					NUMERIC(18,4),
		wAmount_S					NUMERIC(18,4),
		wAmount_I					NUMERIC(18,4),
		wAmount_CI					NUMERIC(18,4),
		wAmount_MI					NUMERIC(18,4),
		wTableCheckOutAmt			NUMERIC(18,4),
		wWithdrawal_Capital			NUMERIC(18,4),
		wWithdrawal_Win				NUMERIC(18,4),
		wRefRid						BIGINT,
		wIsExit						CHAR(1)
	)

	DECLARE 
		@sCurDateTime		DATETIME2(7),
		@sYearMth			VARCHAR(6)

	-- Get Current Date, Set the Data Date
	SET @sCurDateTime = dbo.fnUTC8Now();
	IF (@pDate IS NULL) BEGIN
		SET @pDate = DATEADD(DAY, -1, @sCurDateTime)
	END
	ELSE BEGIN 
		SET @pDate = DATEADD(DAY, -1, @pDate)
	END

	-- Get Place Shift Cut Date, 計算當日拎資料的時間段
	;WITH cteGameZone AS (
		SELECT 
			DISTINCT eebgh.wCompNo, eebgh.wCageCodeIn
		FROM telb.eEasyBetGameHist eebgh 
		WHERE 
			eebgh.wTranDateTime BETWEEN DATEADD(DAY, -1, @sCurDateTime) AND DATEADD(DAY, 1, @sCurDateTime)
	)
	INSERT INTO #sShiftCutLst ( wCompNo, wCageCodeIn, wStartDateTime, wEndDateTime )
	SELECT 
		cgz.wCompNo,
		cgz.wCageCodeIn,
		eps.wEndDateTime AS wStartDateTime,
		eps2.wEndDateTime AS wEndDateTime
	FROM cteGameZone cgz
	INNER JOIN dbo.ePlaceShift eps
		ON eps.wCompNo = cgz.wCompNo
		AND eps.wCageCodeIn = cgz.wCageCodeIn
	LEFT JOIN dbo.ePlaceShift eps2
		ON eps2.wCompNo = cgz.wCompNo
		AND eps2.wCageCodeIn = cgz.wCageCodeIn
	WHERE
		eps.wDate = @pDate
		AND (eps2.wDate = DATEADD(DAY, 1, @pDate) OR eps2.wDate IS NULL)

	-- Get the range of History data
	INSERT INTO #sTmpGameHist
			( wCompNo, wCageCodeIn, wSessionID, wTranType, wTranDateTime, wBetAmt, wBetResult, wWinlossAmt, wTranAmt,
				wBalBfAmt, wBalAmt, wNRefTranAmt, wNRefBalBfAmt, wNRefBalAmt, wImportRid, wFundInRID, wFundOutRID,
				wPropsChipRollTranRid )
	SELECT 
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
		eebgh.wImportRid,
		eebgh.wFundInRid,
		eebgh.wFundOutRid,
		eebgh.wPropsChipRollTranRid
	FROM telb.eEasyBetGameHist eebgh
	INNER JOIN dbo.eTelebetTran ett
		ON ett.wSessionID = eebgh.wSessionID
	INNER JOIN #sShiftCutLst eps
		ON eps.wCompNo = eebgh.wCompNo
		AND eps.wCageCodeIn = eebgh.wCageCodeIn
	WHERE
		eebgh.wTranDateTime >= eps.wStartDateTime	
		AND eebgh.wTranDateTime < eps.wEndDateTime
		AND (eebgh.wSessionID = @pSessionID OR @pSessionID = 0)
		AND (ett.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')

	-- 拎當日的eTelebetTranDtl Data (主要係FUND_IN, FUND_OUT, PLAYEXIT)
	;WITH cteEasyBetSessionLst AS (
		SELECT 
			DISTINCT stgh.wSessionID 
		FROM #sTmpGameHist stgh
	)
	INSERT INTO #sTeleBetDtlLst
			( wCompNo, wCageCodeIn, wCurDateTime, wSessionID, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI,
				wAmount_MI, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win, wRefRid, wIsExit )
	SELECT 
		 ettd.wCompNo,
		 ettd.wCageCodeIn,
		 ettd.wCurDateTime,
		 ett.wSessionID,
		 ettd.wType,
		 ettd.wAmount,
		 ettd.wAmount_C,
		 ettd.wAmount_S,
		 ettd.wAmount_I,
		 ettd.wAmount_CI,
		 ettd.wAmount_MI,
		 CASE WHEN ettd.wType = 'PLAYEXIT' THEN ISNULL(ettco.wTableCheckOutAmt, 0) ELSE 0 END,
		 CASE WHEN ettd.wType = 'PLAYEXIT' THEN ISNULL(ettco.wWithdrawal_Capital, 0) ELSE ettd.wWithdrawal_Capital END,
		 CASE WHEN ettd.wType = 'PLAYEXIT' THEN ISNULL(ettco.wWithdrawal_Win, 0) ELSE ettd.wWithdrawal_Win END,
		 ettd.wRefRid,
		 CASE WHEN ettd.wType = 'PLAYEXIT' THEN ISNULL(ettco.wIsExit, 'N') ELSE 'N' END
	FROM dbo.eTelebetTran ett
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN cteEasyBetSessionLst ceb
		ON ceb.wSessionID = ett.wSessionID
	LEFT JOIN dbo.eTelebetTranCheckOut ettco
		ON ettco.wSessionID = ett.wSessionID
		AND ettco.wCompNo = ettd.wCompNo
		AND ettco.wCageCodeIn = ettd.wCageCodeIn
		AND ettco.wIsExit = 'Y'
	INNER JOIN #sShiftCutLst sscl
		ON sscl.wCompNo = ettd.wCompNo
		AND sscl.wCageCodeIn = ettd.wCageCodeIn
	WHERE 
		ettd.wCurDateTime < sscl.wEndDateTime
		AND ettd.wType IN ('FUND_IN', 'FUND_OUT', 'PLAYEXIT')

	-- 計算本金數, SUM上去的
	INSERT INTO #sTeleBetCapitalLst
			( wSessionID, wTranDateTime, wCapital_C, wCapital_S, wCapital_I, wCapital_CI, wCapital_MI )
	SELECT 
		ettd.wSessionID,
		CASE WHEN ettd.wCurDateTime < sscl.wStartDateTime THEN sscl.wStartDateTime ELSE ettd.wCurDateTime END AS wTranDateTime,
		SUM(SUM(ettd.wAmount_C)) OVER(PARTITION BY ettd.wSessionID ORDER BY CASE WHEN ettd.wCurDateTime < sscl.wStartDateTime THEN sscl.wStartDateTime ELSE ettd.wCurDateTime END) AS wAmount_C,
		SUM(SUM(ettd.wAmount_S)) OVER(PARTITION BY ettd.wSessionID ORDER BY CASE WHEN ettd.wCurDateTime < sscl.wStartDateTime THEN sscl.wStartDateTime ELSE ettd.wCurDateTime END) AS wAmount_S,
		SUM(SUM(ettd.wAmount_I)) OVER(PARTITION BY ettd.wSessionID ORDER BY CASE WHEN ettd.wCurDateTime < sscl.wStartDateTime THEN sscl.wStartDateTime ELSE ettd.wCurDateTime END) AS wAmount_I,
		SUM(SUM(ettd.wAmount_CI)) OVER(PARTITION BY ettd.wSessionID ORDER BY CASE WHEN ettd.wCurDateTime < sscl.wStartDateTime THEN sscl.wStartDateTime ELSE ettd.wCurDateTime END) AS wAmount_CI,
		SUM(SUM(ettd.wAmount_MI)) OVER(PARTITION BY ettd.wSessionID ORDER BY CASE WHEN ettd.wCurDateTime < sscl.wStartDateTime THEN sscl.wStartDateTime ELSE ettd.wCurDateTime END) AS wAmount_MI
	FROM #sTeleBetDtlLst ettd
	INNER JOIN #sShiftCutLst sscl
		ON sscl.wCompNo = ettd.wCompNo
		AND sscl.wCageCodeIn = ettd.wCageCodeIn
	WHERE 
		ettd.wCurDateTime < sscl.wEndDateTime
		AND ettd.wType = 'FUND_IN'
	GROUP BY 
		ettd.wSessionID,
		CASE WHEN ettd.wCurDateTime < sscl.wStartDateTime THEN sscl.wStartDateTime ELSE ettd.wCurDateTime END

	-- Update本金落去返個Hist Data List入面
	;WITH cteCapitalLst AS (
	SELECT 
		stgh.wCompNo,
		stgh.wCageCodeIn,
		stgh.wSessionID,
		stgh.wTranDateTime,
		MAX(CASE WHEN stbcl.wTranDateTime < stgh.wTranDateTime THEN stbcl.wCapital_C ELSE 0 END) AS wCapital_C,
		MAX(CASE WHEN stbcl.wTranDateTime < stgh.wTranDateTime THEN stbcl.wCapital_S ELSE 0 END) AS wCapital_S,
		MAX(CASE WHEN stbcl.wTranDateTime < stgh.wTranDateTime THEN stbcl.wCapital_I ELSE 0 END) AS wCapital_I,
		MAX(CASE WHEN stbcl.wTranDateTime < stgh.wTranDateTime THEN stbcl.wCapital_CI ELSE 0 END) AS wCapital_CI,
		MAX(CASE WHEN stbcl.wTranDateTime < stgh.wTranDateTime THEN stbcl.wCapital_MI ELSE 0 END) AS wCapital_MI,
		stgh.wImportRid
	FROM #sTmpGameHist stgh
	INNER JOIN #sTeleBetCapitalLst stbcl
		ON stbcl.wSessionID = stgh.wSessionID
	GROUP BY
		stgh.wCompNo,
		stgh.wCageCodeIn,
		stgh.wSessionID,
		stgh.wTranDateTime,
		stgh.wImportRid
	)
	UPDATE stgh
	SET 
		stgh.wCapital_C = ccl.wCapital_C,
		stgh.wCapital_S = ccl.wCapital_S,
		stgh.wCapital_I = ccl.wCapital_I,
		stgh.wCapital_CI = ccl.wCapital_CI,
		stgh.wCapital_MI = ccl.wCapital_MI
	FROM #sTmpGameHist stgh
	INNER JOIN cteCapitalLst ccl
		ON ccl.wCompNo = stgh.wCompNo
		AND ccl.wCageCodeIn = stgh.wCageCodeIn
		AND ccl.wSessionID = stgh.wSessionID
		AND ccl.wTranDateTime = stgh.wTranDateTime
		AND ccl.wImportRid = stgh.wImportRid

	-- 開始計算日結數值
	INSERT INTO #sTelebetTranInfo_CalLst
			( wCompNo, wCageCodeIn, wSessionID, wCapital, wCapital_C, wCapital_S, wCapital_I, wCapital_CI, wCapital_MI,
				wRolling, wTableCheckOutAmt, wWinLoss, wBetCount, wFundInCount, wTips, wPropsChipRollTranRid,
				wWithdrawal_Capital, wWithdrawal_Win, wImportRid )
	SELECT 
		stgh.wCompNo,
		stgh.wCageCodeIn,
		stgh.wSessionID,
		SUM(CASE WHEN stgh.wTranType = 'GRN' THEN stgh.wNRefTranAmt ELSE 0 END) AS wCapital,
		stgh.wCapital_C,
		stgh.wCapital_S,
		stgh.wCapital_I,
		stgh.wCapital_CI,
		stgh.wCapital_MI,
		SUM(CASE WHEN stgh.wTranType = 'BH' THEN stgh.wNRefTranAmt * -1 ELSE 0 END) AS wRolling,
		0 AS wTableCheckOutAmt,
		SUM(CASE WHEN stgh.wTranType = 'BH' THEN stgh.wWinlossAmt ELSE 0 END) AS wWinLoss,
		SUM(CASE WHEN wTranType = 'BH' THEN 1 ELSE 0 END) AS wBetCount,
		SUM(CASE WHEN wTranType IN ('GRN', 'GRR') THEN 1 ELSE 0 END) AS wFundInCount,
		0 AS wTips,
		stgh.wPropsChipRollTranRid,
		0,
		0,
		MIN(stgh.wImportRid) AS wImportRid	
	FROM #sTmpGameHist stgh
	WHERE wTranType <> 'FOR'
	GROUP BY
		stgh.wCompNo,
		stgh.wCageCodeIn,
		stgh.wSessionID,
		stgh.wPropsChipRollTranRid,
		stgh.wCapital_C,
		stgh.wCapital_S,
		stgh.wCapital_I,
		stgh.wCapital_CI,
		stgh.wCapital_MI


	-- 計算客人提取
	INSERT INTO #sTelebetTranInfo_CalLst
			( wCompNo, wCageCodeIn, wSessionID, wCapital, wCapital_C, wCapital_S, wCapital_I, wCapital_CI, wCapital_MI,
				wRolling, wTableCheckOutAmt, wWinLoss, wBetCount, wFundInCount, wTips, wPropsChipRollTranRid,
				wWithdrawal_Capital, wWithdrawal_Win, wImportRid )
	SELECT 
		stgh.wCompNo, 
		stgh.wCageCodeIn, 
		stgh.wSessionID, 
		0 AS wCapital,
		stgh.wCapital_C,
		stgh.wCapital_S,
		stgh.wCapital_I,
		stgh.wCapital_CI,
		stgh.wCapital_MI,
		0 AS wRolling,
		SUM(CASE WHEN ISNULL(stbdl.wType, '') = 'PLAYEXIT' AND stgh.wFundOutRID != ISNULL(stbdl.wRefRid, 0) THEN stbdl.wTableCheckOutAmt ELSE 0 END) AS wTableCheckOutAmt,
		0 AS wWinLoss, 
		0 AS wBetCount,
		0 AS wFundInCount,
		0 AS wTips,
		stgh.wPropsChipRollTranRid,
		SUM(CASE WHEN ISNULL(stbdl.wType, '') = 'PLAYEXIT' AND stgh.wFundOutRID != ISNULL(stbdl.wRefRid, 0) THEN stbdl.wWithdrawal_Capital ELSE 0 END) AS wWithdrawal_Capital,
		SUM(CASE WHEN ISNULL(stbdl.wType, '') = 'PLAYEXIT' AND stgh.wFundOutRID != ISNULL(stbdl.wRefRid, 0) THEN stbdl.wWithdrawal_Win ELSE 0 END) AS wWithdrawal_Win,	
		MAX(stgh.wImportRid) AS wImportRid
	FROM #sTmpGameHist stgh
	LEFT JOIN #sTeleBetDtlLst stbdl
		ON stbdl.wCompNo = stgh.wCompNo
		AND stbdl.wCageCodeIn = stgh.wCageCodeIn
		AND stbdl.wSessionID = stgh.wSessionID	
	WHERE 
		stgh.wTranType = 'FOR'
	GROUP BY
		stgh.wCompNo,
		stgh.wCageCodeIn,
		stgh.wSessionID,
		stgh.wPropsChipRollTranRid,
		stgh.wCapital_C,
		stgh.wCapital_S,
		stgh.wCapital_I,
		stgh.wCapital_CI,
		stgh.wCapital_MI

	-- Results
	INSERT INTO #sTelebetTranInfo
			( RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wYearMth, wSessionID, wSeqNo, wCapital, wCapital_C, wCapital_S,
				wCapital_I, wCapital_CI, wCapital_MI, wRolling, wTableCheckOutAmt, wWinLoss, wHasBet, wHasFundIn, wTips,
				wPropsChipRollTranRid, wType, wWithdrawal_Capital, wWithdrawal_Win )
	SELECT 
		ROW_NUMBER() OVER(ORDER BY stticl.wCompNo),
		stticl.wCompNo, 
		stticl.wCageCodeIn, 
		@sCurDateTime,
		@pDate,
		FORMAT(@sCurDateTime, 'yyyyMM'),
		stticl.wSessionID, 
		ROW_NUMBER() OVER (PARTITION BY stticl.wSessionID ORDER BY stticl.wImportRid),
		stticl.wCapital, 
		stticl.wCapital_C, 
		stticl.wCapital_S,
		stticl.wCapital_I, 
		stticl.wCapital_CI, 
		stticl.wCapital_MI, 
		stticl.wRolling, 
		0,-- CASE WHEN stbcl.wIsExit = 'Y' THEN stticl.wTableCheckOutAmt ELSE 0 END,
		stticl.wWinLoss, 
		CASE WHEN stticl.wBetCount > 0 THEN 'Y' ELSE 'N' END, 
		CASE WHEN stticl.wFundInCount > 0 THEN 'Y' ELSE 'N' END, 
		stticl.wTips, 
		stticl.wPropsChipRollTranRid,
		'MARY_DAY_SETTLE' AS wType,
		stticl.wWithdrawal_Capital, 
		stticl.wWithdrawal_Win
	FROM #sTelebetTranInfo_CalLst stticl



	SELECT 
		stti.RowID, stti.wCompNo, stti.wCageCodeIn, stti.wCurDateTime, stti.wDate, stti.wYearMth, stti.wSessionID,
		stti.wSeqNo, stti.wCapital, stti.wCapital_C, stti.wCapital_S, stti.wCapital_I, stti.wCapital_CI,
		stti.wCapital_MI, stti.wRolling, stti.wTableCheckOutAmt, stti.wWinLoss, stti.wHasBet, stti.wHasFundIn,
		stti.wTips, stti.wPropsChipRollTranRid, stti.wType, stti.wWithdrawal_Capital, stti.wWithdrawal_Win 
	FROM #sTelebetTranInfo stti

	IF (@pIsCreateRec = 'Y') BEGIN
		DECLARE
			@sBeginTranCount		INT = 0,
			@sRecCount				INT = 0,
			@sRuningIndex			INT = 1,
			@sRowID					BIGINT = 0,
			@pErrCode				INT = 0,
			@pErrMsg				NVARCHAR(200)


		BEGIN TRY		
			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END

			SELECT @sRecCount = COUNT(*) FROM #sTelebetTranInfo;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowID 10, 'eTelebetTranInfo_EasyBet', @sRowID OUTPUT
					
				UPDATE #sTelebetTranInfo SET RowID = @sRowID WHERE RowID = @sRuningIndex
				SET @sRuningIndex = @sRuningIndex + 1;
			END
			
			INSERT INTO dbo.eTelebetTranInfo_EasyBet
				( RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wYearMth, wSessionID, wSeqNo, wCapital, wCapital_C,
					wCapital_S, wCapital_I, wCapital_CI, wCapital_MI, wRolling, wTableCheckOutAmt, wWinLoss, wHasBet, wHasFundIn,
					wTips, wPropsChipRollTranRid, wType, wWithdrawal_Capital, wWithdrawal_Win )
			SELECT
				 stti.RowID, stti.wCompNo, stti.wCageCodeIn, stti.wCurDateTime, stti.wDate, stti.wYearMth, stti.wSessionID,
				 stti.wSeqNo, stti.wCapital, stti.wCapital_C, stti.wCapital_S, stti.wCapital_I, stti.wCapital_CI,
				 stti.wCapital_MI, stti.wRolling, stti.wTableCheckOutAmt, stti.wWinLoss, stti.wHasBet, stti.wHasFundIn,
				 stti.wTips, stti.wPropsChipRollTranRid, stti.wType, stti.wWithdrawal_Capital, stti.wWithdrawal_Win 
			FROM #sTelebetTranInfo stti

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
	        
			-- Write Log
	  		EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END CATCH
	END


	IF OBJECT_ID('tempdb..#sTelebetTranInfo') IS NOT NULL
		DROP TABLE #sTelebetTranInfo

	IF OBJECT_ID('tempdb..#sTelebetTranInfo_CalLst') IS NOT NULL
		DROP TABLE #sTelebetTranInfo_CalLst

	IF OBJECT_ID('tempdb..#sTmpGameHist') IS NOT NULL
		DROP TABLE #sTmpGameHist

	IF OBJECT_ID('tempdb..#sTeleBetCapitalLst') IS NOT NULL
		DROP TABLE #sTeleBetCapitalLst

	IF OBJECT_ID('tempdb..#sShiftCutLst') IS NOT NULL
		DROP TABLE #sShiftCutLst

	IF OBJECT_ID('tempdb..#sTeleBetDtlLst') IS NOT NULL
		DROP TABLE #sTeleBetDtlLst

END
GO
