SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spa].[RecalTelebetTranDailySnapshot]
	@pPitDate		DATE, -- Required
	@pCageCodeIn	VARCHAR(14), -- Required
	@pAdmissionID	BIGINT, -- Required, 主要係 checkout 時, 要即計某一個入場場次
	@pMainCompNo INT ,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) OUTPUT

-- Excample Call
-- -- 單獨某一場做結算
-- EXEC [spa].[RecalTelebetTranDailySnapshot] '2018-08-19', '3000000001', 973, 30, 0, '', 0, ''
AS
BEGIN
	SET NOCOUNT ON;

	INSERT INTO SUNERP_Log.dbo.SpLog
	(
	    NounceToken,
	    SpName,
	    SpParam,
	    TestMode
	)
	VALUES
	(
	    @pNonceToken,            -- NounceToken - varchar(50)
		OBJECT_NAME(@@PROCID),            -- SpName - varchar(100)
	    CONCAT('@pPitDate = ', @pPitDate, ', @pAdmissionID = ', @pAdmissionID, ', @pMainCompNo = ', @pMainCompNo),           -- SpParam - nvarchar(max)
	    @pTestMode              -- TestMode - int
	)

	IF NOT EXISTS(SELECT 1 FROM dbo.PitShift WHERE CageCodeIn = @pCageCodeIn AND PitDate = @pPitDate)
		THROW 50001, N'輸入資料不正確, 找不到適合的 CageCodeIn + PitDate', 1;

	-- 檢查 CageCodeIn 有無做過數, 如果無, 就完了
	IF NOT EXISTS(SELECT 1 FROM dbo.TelebetGameHist WHERE AdmissionID = @pAdmissionID AND CageCodeIn = @pCageCodeIn) AND
		NOT EXISTS(SELECT 1 FROM dbo.TelebetTranDtl WHERE AdmissionID = @pAdmissionID AND CageCodeIn = @pCageCodeIn)
		RETURN;

	DECLARE 
		@sBeginTranCount INT = 0,
		@vNow DATETIME2 = dbo.fnUTC8Now()

	-- 拎今日的數
	SELECT
		tgh.AdmissionID,
		tgh.CompNo,
		tgh.CageCodeIn,
		tgh.HasSeat,
		CrtTimestamp = @vNow,
		PitDate = @pPitDate, 
		-- This is cage year and cage month actually
		PitYear = CAST('' AS VARCHAR(4)), PitMonth = CAST('' AS VARCHAR(2)),
		FundInTotal = CAST(0 AS NUMERIC(18, 4)),
		FundIn = ISNULL(SUM(CASE WHEN tgh.PitDate = @pPitDate AND tgh.TranTypeCd IN ('MFI','TFI') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0),
		WithdrawalCapital = CAST(0 AS NUMERIC(18, 4)),
		WithdrawalWin = CAST(0 AS NUMERIC(18, 4)),
		RollingTotal = CAST(0 AS NUMERIC(18, 4)),
		Rolling = ISNULL(SUM(CASE WHEN tgh.PitDate = @pPitDate AND tgh.TranTypeCd = 'BH' AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END), 0),
		Exchange = ISNULL(SUM(CASE WHEN tgh.PitDate = @pPitDate AND tgh.TranTypeCd = 'MEX' THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0),
		-- 
		WinlossTotal = CAST(0 AS NUMERIC(18, 4)),
		Winloss = ISNULL(SUM(CASE WHEN tgh.PitDate = @pPitDate AND tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt ELSE 0 END), 0),
		TableCheckOutAmt = ISNULL(SUM(CASE WHEN tgh.PitDate = @pPitDate AND tgh.TranTypeCd IN ('MFI', 'MFO', 'TFI', 'TFO') THEN tgh.CashChipAmt + tgh.NNChipAmt WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt END), 0),
		-- 
		BetTotal = CAST(0 AS NUMERIC(18, 4)),
		Bet = ISNULL(SUM(CASE WHEN tgh.PitDate = @pPitDate AND tgh.TranTypeCd = 'BH' THEN tgh.BetAmt ELSE 0 END), 0),
		Tips = -1 * ISNULL(SUM(CASE WHEN tgh.PitDate = @pPitDate AND tgh.TranTypeCd = 'PT' THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0)
	INTO
		#rtn
	FROM
		dbo.TelebetGameHist tgh (nolock)
	WHERE
		tgh.AdmissionID = @pAdmissionID
	AND
		tgh.PitDate <= @pPitDate
	AND
		tgh.RecStatus = 'A'
	GROUP BY
		tgh.AdmissionID, tgh.CompNo, tgh.CageCodeIn, tgh.HasSeat;

	-- 有 d combination 係gamehistory 無, 但telebettrandtl 有 
	;WITH cteDetail AS (
		SELECT
			ttd.AdmissionID, ttd.CompNo, ttd.CageCodeIn
		FROM
			dbo.TelebetTranDtl ttd (nolock)
		WHERE
			ttd.AdmissionID = @pAdmissionID
		AND
			ttd.PitDate = @pPitDate
		AND
			ttd.ActionType IN ('FUND_OUT_SUCCESS', 'TRANSFER_FUND_OUT')
		AND
			ttd.SysStatus = 'C'
		GROUP BY
			ttd.AdmissionID, ttd.CompNo, ttd.CageCodeIn
	)

	INSERT INTO
		#rtn (AdmissionID, CompNo, CageCodeIn, HasSeat, CrtTimestamp, PitDate, PitYear, PitMonth, 
		FundInTotal, FundIn, WithdrawalCapital, WithdrawalWin, RollingTotal, Rolling, Exchange, WinlossTotal, Winloss,
		TableCheckOutAmt, BetTotal, Bet, Tips)
	SELECT
		d.AdmissionID, d.CompNo, d.CageCodeIn, 'Y', @vNow, @pPitDate, '', '',
		0,0,0,0,0,0,0,0,0,
		0,0,0,0
	FROM
		cteDetail d
	LEFT JOIN
		#rtn r ON d.AdmissionID = r.AdmissionID and d.CageCodeIn = r.CageCodeIn
	WHERE
		r.AdmissionID IS NULL


	;WITH cteTelebetTranDtl AS (
		SELECT
			AdmissionID, CageCodeIn,
			WithdrawalCapital = SUM(ttd.WithdrawalCapital),
			WithdrawalWin = SUM(ttd.WithdrawalWin)
		FROM
			dbo.TelebetTranDtl ttd (nolock)
		WHERE
			ttd.ActionType IN ('FUND_OUT_SUCCESS', 'TRANSFER_FUND_OUT')
		AND
			ttd.SysStatus = 'C'
		AND
			ttd.PitDate = @pPitDate
		GROUP BY
			ttd.AdmissionID, ttd.CageCodeIn	
	)
	----------------------------------------------
	-- Withdrawal 剩係 update 有座位的先
	----------------------------------------------
	UPDATE
		t
	SET
		t.WithdrawalCapital = ttd.WithdrawalCapital,
		t.WithdrawalWin = ttd.WithdrawalWin
	FROM
		#rtn t
	INNER JOIN
		cteTelebetTranDtl ttd ON t.AdmissionID = ttd.AdmissionID AND t.CageCodeIn = ttd.CageCodeIn
	WHERE
		t.HasSeat = 'Y'

	-- 再睇下邊 d 剩係玩夾注
	;WITH cteNoSeatOnly AS (
		SELECT
			r.AdmissionID, r.CageCodeIn
		FROM
			#rtn r
		GROUP BY
			r.AdmissionID, r.CageCodeIn
		HAVING
			SUM(IIF(r.HasSeat = 'Y', 2, 1)) = 1
	), cteTelebetTranDtl AS (
		SELECT
			AdmissionID, CageCodeIn,
			WithdrawalCapital = SUM(ttd.WithdrawalCapital),
			WithdrawalWin = SUM(ttd.WithdrawalWin)
		FROM
			dbo.TelebetTranDtl ttd (nolock)
		WHERE
			ttd.ActionType IN ('FUND_OUT_SUCCESS', 'TRANSFER_FUND_OUT')
		AND
			ttd.SysStatus = 'C'
		AND
			ttd.PitDate = @pPitDate
		GROUP BY
			ttd.AdmissionID, ttd.CageCodeIn	
	)

	UPDATE
		t
	SET
		t.WithdrawalCapital = ttd.WithdrawalCapital,
		t.WithdrawalWin = ttd.WithdrawalWin
	FROM
		#rtn t
	INNER JOIN
		cteNoSeatOnly fil ON t.AdmissionID = fil.AdmissionID AND t.CageCodeIn = fil.CageCodeIn
	INNER JOIN
		cteTelebetTranDtl ttd ON t.AdmissionID = ttd.AdmissionID AND t.CageCodeIn = ttd.CageCodeIn
	WHERE
		t.HasSeat = 'N'
	----------------------------------------------
	-- END Withdrawal 剩係 update 有座位的先
	----------------------------------------------
	UPDATE
		t
	SET
		PitYear = ps.PitYear,
		PitMonth = ps.PitMonth
	FROM
		#rtn t
	INNER JOIN
		dbo.PitShift ps ON t.CageCodeIn = ps.CageCodeIn AND t.PitDate = ps.PitDate

	-- SELECT * FROM #rtn;

	-- INSERT TO TelebetTranDailySnapshot
	-- 因為 snapshot 可能比較忙, 而相信 staging table 唔需要 trigger 或後續動作, 直接 insert 了
	DELETE 
		ttds
	FROM
		#rtn t
	INNER JOIN
		[TelebetTranDailySnapshot] ttds ON ttds.AdmissionID = t.AdmissionID AND ttds.CageCodeIn = t.CageCodeIn AND ttds.HasSeat = t.HasSeat AND ttds.PitDate = t.PitDate;

	INSERT INTO [dbo].[TelebetTranDailySnapshot]
           ([AdmissionID]
           ,[CompNo]
           ,[CageCodeIn]
           ,[HasSeat]
           ,[CrtTimestamp]
           ,[PitDate]
           ,[PitYear]
           ,[PitMonth]
           ,[FundInTotal]
           ,[FundIn]
           ,[WithdrawalCapital]
           ,[WithdrawalWin]
           ,[RollingTotal]
           ,[Rolling]
           ,[WinLossTotal]
           ,[WinLoss]
           ,[TableCheckOutAmt]
           ,[BetTotal]
           ,[Bet]
		   ,[Tips]
		   ,[Exchange])
     SELECT
           [AdmissionID]
           ,[CompNo]
           ,[CageCodeIn]
           ,[HasSeat]
           ,[CrtTimestamp]
           ,[PitDate]
           ,[PitYear]
           ,[PitMonth]
           ,[FundInTotal]
           ,[FundIn]
           ,[WithdrawalCapital]
           ,[WithdrawalWin]
           ,[RollingTotal]
           ,[Rolling]
           ,[WinLossTotal]
           ,[WinLoss]
           ,[TableCheckOutAmt]
           ,[BetTotal]
           ,[Bet]
		   ,[Tips]
		   ,[Exchange]
		FROM
			#rtn t;

	DROP TABLE #rtn;

END

GO
