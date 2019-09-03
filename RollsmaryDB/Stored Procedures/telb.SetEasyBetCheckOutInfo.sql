SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetEasyBetCheckOutInfo]
	@pYearMth			VARCHAR(6) = '',
	@pSessionID			BIGINT,
	@pAgentCodeIn		VARCHAR(14) = '',
	@pIsRtnTable		CHAR(1) = 'Y',
	@pIsCreateRec		CHAR(1) = 'N',
	@pErrCode			INT = 0 OUT,
	@pErrMsg			NVARCHAR(200) = '' OUT

AS
BEGIN
SET NOCOUNT ON;

	CREATE TABLE #sShiftLst (
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wYearMth			VARCHAR(6),
		wStartDate			DATE,
		wStartDateTime		DATETIME2(7),
		wEndDate			DATE,
		wEndDateTime		DATETIME2(7)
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
		wRefRid						BIGINT
	)

	CREATE TABLE #sTelebetTranCheckOut
	(
		RowID						BIGINT,
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wCurDateTime				DATETIME2(7),		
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
		wTips						NUMERIC(18,4),
		wPropsChipRollTranRid		BIGINT,
		wFundInAmt					NUMERIC(18,4),
		wWithdrawal_Capital			NUMERIC(18,4),
		wWithdrawal_Win				NUMERIC(18,4),
		wIsExit						CHAR(1),		
		wType						VARCHAR(15)
	)

	CREATE TABLE #sTelebetTranCheckOut_CalLst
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


	-- tmp
	CREATE TABLE #eEasyBetGameInfo
	(
		wSessionID		BIGINT,
		wCompNo			BIGINT,
		wCageCodeIn		VARCHAR(14),
		wCheckOutDateTime	DATETIME2(7)
	)

	--INSERT INTO #eEasyBetGameInfo
	--		( wSessionID, wCompNo, wCageCodeIn, wCheckOutDateTime )
	--	VALUES
	--		( 867704, -- wSessionID - bigint
	--			30, -- wCompNo - bigint
	--			'3000000001', -- wCageCodeIn - varchar(14)
	--			'2018-04-30 11:48:26.4900000'  -- wCheckOutDateTime - datetime2
	--			)

	DECLARE
		@sDate			DATETIME2(7)

	SET @sDate = dbo.fnUTC8Now();

	INSERT INTO #sShiftLst ( wCompNo, wCageCodeIn, wYearMth, wStartDate, wStartDateTime, wEndDate, wEndDateTime )
	SELECT 
		msp.wCompNo, 
		msp.wCageCodeIn, 
		msp.wYear+msp.wMonth AS wYearMth, 
		msp.wStartDate, 
		eps.wEndDateTime AS wStartDateTime, 
		msp.wEndDate, 
		ISNULL(eps2.wEndDateTime, @sDate)
	FROM dbo.mSettlePeriod msp
	INNER JOIN dbo.ePlaceShift eps
		ON eps.wDate = msp.wStartDate
		AND eps.wCompNo = msp.wCompNo
		AND eps.wCageCodeIn = msp.wCageCodeIn
	LEFT JOIN dbo.ePlaceShift eps2
		ON eps2.wDate = DATEADD(DAY, 1, msp.wEndDate)
		AND eps2.wCompNo = msp.wCompNo
		AND eps2.wCageCodeIn = msp.wCageCodeIn
	WHERE 
		msp.wYear + msp.wMonth = @pYearMth


	;WITH cteCheckOutList AS (
		SELECT 
			eebgh.wSessionID
		FROM telb.eEasyBetGameHist eebgh
		INNER JOIN #sShiftLst ssl
			ON ssl.wCompNo = eebgh.wCompNo
			AND ssl.wCageCodeIn = eebgh.wCageCodeIn
		INNER JOIN #eEasyBetGameInfo eebgi
			ON eebgi.wSessionID = eebgh.wSessionID
		WHERE 
			eebgh.wTranDateTime BETWEEN ssl.wStartDateTime AND ssl.wEndDateTime
			AND eebgi.wCheckOutDateTime IS NOT NULL
		GROUP BY
			eebgh.wSessionID
	)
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
	INNER JOIN #sShiftLst ssl
		ON ssl.wCompNo = eebgh.wCompNo
		AND ssl.wCageCodeIn = eebgh.wCageCodeIn
	LEFT JOIN cteCheckOutList col
		ON col.wSessionID = eebgh.wSessionID
	WHERE 
		eebgh.wTranDateTime BETWEEN ssl.wStartDateTime AND ssl.wEndDateTime
		AND col.wSessionID IS NULL
		AND eebgh.wTranType NOT IN ('GTN', 'GTR')
		AND (eebgh.wSessionID = @pSessionID OR @pSessionID = 0)
		AND (ett.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')


	-- 拎當月的eTelebetTranDtl Data (主要係FUND_IN, FUND_OUT)
	;WITH cteEasyBetSessionLst AS (
		-- FUND_IN
		SELECT 			 
			stgh.wSessionID, 
			stgh.wFundInRID
		FROM #sTmpGameHist stgh
		GROUP BY stgh.wSessionID, stgh.wFundInRID
	)
	INSERT INTO #sTeleBetDtlLst
			( wCompNo, wCageCodeIn, wCurDateTime, wSessionID, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI,
				wAmount_MI, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win, wRefRid )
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
		 0,
		 ettd.wWithdrawal_Capital,
		 ettd.wWithdrawal_Win,
		 ettd.wRefRid
	FROM dbo.eTelebetTran ett
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN cteEasyBetSessionLst ceb
		ON ceb.wSessionID = ett.wSessionID
	WHERE 
		(ettd.wType = 'FUND_IN' AND ettd.RowID = ceb.wFundInRID)		

	;WITH cteEasyBetSessionLst AS (
		-- FUND_OUT
		SELECT 
			stgh.wSessionID, 			
			stgh.wFundOutRID
		FROM #sTmpGameHist stgh
		GROUP BY stgh.wSessionID, stgh.wFundOutRID
	)
	INSERT INTO #sTeleBetDtlLst
			( wCompNo, wCageCodeIn, wCurDateTime, wSessionID, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI,
				wAmount_MI, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win, wRefRid )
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
		 0,
		 ettd.wWithdrawal_Capital,
		 ettd.wWithdrawal_Win,
		 ettd.wRefRid
	FROM dbo.eTelebetTran ett
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN cteEasyBetSessionLst ceb
		ON ceb.wSessionID = ett.wSessionID
	WHERE 
		(ettd.wType = 'FUND_OUT' AND ettd.wRefRid = ceb.wFundOutRID)


	-- 計算本金數, SUM上去的
	INSERT INTO #sTeleBetCapitalLst
			( wSessionID, wTranDateTime, wCapital_C, wCapital_S, wCapital_I, wCapital_CI, wCapital_MI )
	SELECT 
		ettd.wSessionID,
		ettd.wCurDateTime AS wTranDateTime,
		SUM(SUM(ettd.wAmount_C)) OVER(PARTITION BY ettd.wSessionID ORDER BY ettd.wCurDateTime) AS wAmount_C,
		SUM(SUM(ettd.wAmount_S)) OVER(PARTITION BY ettd.wSessionID ORDER BY ettd.wCurDateTime) AS wAmount_S,
		SUM(SUM(ettd.wAmount_I)) OVER(PARTITION BY ettd.wSessionID ORDER BY ettd.wCurDateTime) AS wAmount_I,
		SUM(SUM(ettd.wAmount_CI)) OVER(PARTITION BY ettd.wSessionID ORDER BY ettd.wCurDateTime) AS wAmount_CI,
		SUM(SUM(ettd.wAmount_MI)) OVER(PARTITION BY ettd.wSessionID ORDER BY ettd.wCurDateTime) AS wAmount_MI
	FROM #sTeleBetDtlLst ettd
	WHERE 
		ettd.wType = 'FUND_IN'
	GROUP BY 
		ettd.wSessionID,
		ettd.wCurDateTime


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
		stgh.wImportRid,
		stgh.wPropsChipRollTranRid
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
	INSERT INTO #sTelebetTranCheckOut_CalLst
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
		SUM(CASE WHEN stgh.wTranType = 'BH' THEN stgh.wNRefTranAmt * -1 ELSE 0 END) AS wRolling,
		0 AS wTableCheckOutAmt,
		SUM(CASE WHEN stgh.wTranType = 'BH' THEN stgh.wWinlossAmt ELSE 0 END) AS wWinLoss,
		SUM(CASE WHEN wTranType = 'BH' THEN 1 ELSE 0 END) AS wBetCount,
		SUM(CASE WHEN wTranType IN ('GRN', 'GRR') THEN 1 ELSE 0 END) AS wFundInCount,
		0 AS wTips,
		stgh.wPropsChipRollTranRid,
		SUM(ISNULL(stbdl.wWithdrawal_Capital, 0)),
		SUM(ISNULL(stbdl.wWithdrawal_Win, 0)),
		MIN(stgh.wImportRid) AS wImportRid	
	FROM #sTmpGameHist stgh
	LEFT JOIN #sTeleBetDtlLst stbdl
		ON stbdl.wType = 'FUND_OUT'
		AND stbdl.wCompNo = stgh.wCompNo
		AND stbdl.wCageCodeIn = stgh.wCageCodeIn
		AND stbdl.wSessionID = stgh.wSessionID
		AND stbdl.wRefRid = stgh.wFundOutRID
	--WHERE wTranType <> 'FOR'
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
	INSERT INTO #sTelebetTranCheckOut
			( RowID, wCompNo, wCageCodeIn, wCurDateTime, wSessionID, wSeqNo, wCapital, wCapital_C, wCapital_S, wCapital_I,
				wCapital_CI, wCapital_MI, wRolling, wTableCheckOutAmt, wWinLoss, wTips, wPropsChipRollTranRid, wFundInAmt,
				wWithdrawal_Capital, wWithdrawal_Win, wIsExit, wType )		
	SELECT 
		ROW_NUMBER() OVER(ORDER BY stticl.wImportRid),
		stticl.wCompNo, 
		stticl.wCageCodeIn, 
		@sDate,		
		stticl.wSessionID, 
		ROW_NUMBER() OVER (PARTITION BY stticl.wSessionID ORDER BY stticl.wImportRid),
		(stticl.wCapital_C + stticl.wCapital_S + stticl.wCapital_I + stticl.wCapital_CI + stticl.wCapital_MI) AS wCapital,  
		stticl.wCapital_C, 
		stticl.wCapital_S,
		stticl.wCapital_I, 
		stticl.wCapital_CI, 
		stticl.wCapital_MI, 
		stticl.wRolling, 
		0,
		stticl.wWinLoss, 		
		stticl.wTips, 
		stticl.wPropsChipRollTranRid,
		0,
		stticl.wWithdrawal_Capital, 
		stticl.wWithdrawal_Win,
		'N',
		'MARY_CHECKOUT' AS wType		
	FROM #sTelebetTranCheckOut_CalLst stticl

	-- Add Exit Data
	DECLARE @sMaxSeq INT, @sExitDateTime DATETIME2(7)
	SELECT @sMaxSeq = MAX(sttco.wSeqNo) FROM #sTelebetTranCheckOut sttco

	SELECT @sExitDateTime = ettd.wCurDateTime FROM dbo.eTelebetTran ett
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
	WHERE ett.wSessionID = @pSessionID
	AND ettd.wType = 'PLAYEXIT'


	;WITH ctePlayExit AS (
		SELECT 
			stgh.wCompNo,
			stgh.wCageCodeIn,
			stgh.wSessionID,
			stgh.wTranAmt * -1 AS wTranAmt
		FROM #sTmpGameHist stgh
		WHERE stgh.wTranType = 'FOR'
		AND stgh.wTranDateTime > @sExitDateTime
	)
	INSERT INTO #sTelebetTranCheckOut
			( RowID, wCompNo, wCageCodeIn, wCurDateTime, wSessionID, wSeqNo, wCapital, wCapital_C, wCapital_S, wCapital_I,
				wCapital_CI, wCapital_MI, wRolling, wTableCheckOutAmt, wWinLoss, wTips, wPropsChipRollTranRid, wFundInAmt,
				wWithdrawal_Capital, wWithdrawal_Win, wIsExit, wType )	
	SELECT 
		sttco.RowID + 1 AS RowID, 
		sttco.wCompNo, 
		sttco.wCageCodeIn, 
		sttco.wCurDateTime, 
		sttco.wSessionID, 
		@sMaxSeq + 1 AS wSeqNo,
		sttco.wCapital, 
		sttco.wCapital_C, 
		sttco.wCapital_S, 
		sttco.wCapital_I, 
		sttco.wCapital_CI, 
		sttco.wCapital_MI,
		0 AS wRolling, 
		cpe.wTranAmt AS wTableCheckOutAmt, 
		0 AS wWinLoss, 
		sttco.wTips, 
		sttco.wPropsChipRollTranRid,
		0 AS wFundInAmt, 
		CASE WHEN cpe.wTranAmt > sttco.wCapital THEN sttco.wCapital ELSE cpe.wTranAmt END AS wWithdrawal_Capital, 
		CASE WHEN cpe.wTranAmt > sttco.wCapital THEN cpe.wTranAmt - sttco.wCapital ELSE 0 END AS wWithdrawal_Win, 
		'Y' AS wIsExit, 
		sttco.wType 
	FROM #sTelebetTranCheckOut sttco
	INNER JOIN ctePlayExit cpe
		ON cpe.wCompNo = sttco.wCompNo
		AND cpe.wCageCodeIn = sttco.wCageCodeIn
		AND cpe.wSessionID = sttco.wSessionID
	WHERE sttco.wSeqNo = @sMaxSeq


	IF (@pIsCreateRec = 'Y') BEGIN
		BEGIN TRY
			DECLARE
				@sRecCount				INT = 0,
				@sRuningIndex			INT = 1,
				@sRowID					BIGINT = 0,
				@sBeginTranCount		INT
		
			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END

			SELECT @sRecCount = COUNT(*) FROM #sTelebetTranCheckOut;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowID 10, 'eTelebetTranCheckOut', @sRowID OUTPUT
					
				UPDATE #sTelebetTranInfo SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
				SET @sRuningIndex = @sRuningIndex + 1;
			END
			
			INSERT INTO dbo.eTelebetTranCheckOut
					( RowID, wCompNo, wCageCodeIn, wCurDateTime, wSessionID, wSeqNo, wCapital, wCapital_C, wCapital_S, wCapital_I,
						wCapital_CI, wCapital_MI, wRolling, wTableCheckOutAmt, wWinLoss, wTips, wPropsChipRollTranRid, wFundInAmt,
						wWithdrawal_Capital, wWithdrawal_Win, wIsExit, wType )				
			SELECT
				 sttco.RowID, sttco.wCompNo, sttco.wCageCodeIn, sttco.wCurDateTime, sttco.wSessionID, sttco.wSeqNo,
				 sttco.wCapital, sttco.wCapital_C, sttco.wCapital_S, sttco.wCapital_I, sttco.wCapital_CI, sttco.wCapital_MI,
				 sttco.wRolling, sttco.wTableCheckOutAmt, sttco.wWinLoss, sttco.wTips, sttco.wPropsChipRollTranRid,
				 sttco.wFundInAmt, sttco.wWithdrawal_Capital, sttco.wWithdrawal_Win, sttco.wIsExit, sttco.wType
			FROM #sTelebetTranCheckOut sttco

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

	IF (@pIsRtnTable = 'Y') BEGIN
		SELECT 
			stti.*
		FROM #sTelebetTranCheckOut stti
		WHERE stti.wSessionID = @pSessionID
		ORDER BY stti.wSessionID, stti.wSeqNo
	END

	IF OBJECT_ID('tempdb..#sShiftLst') IS NOT NULL
		DROP TABLE #sShiftLst

	IF OBJECT_ID('tempdb..#sTmpGameHist') IS NOT NULL
		DROP TABLE #sTmpGameHist

	IF OBJECT_ID('tempdb..#sTeleBetDtlLst') IS NOT NULL
		DROP TABLE #sTeleBetDtlLst

	IF OBJECT_ID('tempdb..#sTeleBetCapitalLst') IS NOT NULL
		DROP TABLE #sTeleBetCapitalLst

	IF OBJECT_ID('tempdb..#sTelebetTranCheckOut') IS NOT NULL
		DROP TABLE #sTelebetTranCheckOut

	IF OBJECT_ID('tempdb..#sTelebetTranCheckOut_CalLst') IS NOT NULL
		DROP TABLE #sTelebetTranCheckOut_CalLst

	IF OBJECT_ID('tempdb..#eEasyBetGameInfo') IS NOT NULL
		DROP TABLE #eEasyBetGameInfo
end
GO
