SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_GetSMSEasyBetSunPeopleDailyInfo] (
	/*
		Remark: R#55694,OP#23490,[SP] 好E投戶口日結 SMS (SUNPEOPLE) （聯盟E城）
		exec [telb].[SCMv3_GetSMSEasyBetSunPeopleDailyInfo] '2019-04-03'
	*/
	@pDate DATE
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sYear VARCHAR(4),
			@sMonth VARCHAR(2)

	DECLARE @rtn TABLE
	(
		wType VARCHAR(15),
		wTotWinLoss_Date NUMERIC(18,0),
		wTotWinLoss_Month NUMERIC(18,0),
		wTotRolling_Date NUMERIC(18,0),
		wTotRolling_Month NUMERIC(18,0),
		wBetCnt INT,
		wFundInCnt INT,
		wTotFundInOutAmt_Date NUMERIC(18,0),
		wTotFundInOutAmt_Month NUMERIC(18,0),
		wTotTableCheckOutAmt  NUMERIC(18,0),
		wSeq INT
	)

	SELECT TOP 1 @sYear = ttds.PitYear, @sMonth = ttds.PitMonth
	FROM SUNERP.dbo.TelebetTranDailySnapshot ttds WITH(NOLOCK)
	WHERE ttds.PitDate = @pDate

	----------------------------------------------------------------------------------
	-- 因為compno 97 無 PitShift & 修改遊戲記錄的關係, 都係要由 game history 搵數先準
	----------------------------------------------------------------------------------
	SELECT
		tgh.AdmissionID, CheckOutDT = MAX(tgh.TranDateTime)
	INTO
		#vAdmissionCheckOut
	FROM
		SUNERP.dbo.TelebetGameHist tgh (nolock)
	WHERE
		tgh.TranTypeCd = 'MEX'
	GROUP BY
		tgh.AdmissionID

	SELECT
		tgh.AdmissionID,
		tgh.CompNo,
		tgh.CageCodeIn,
		tgh.HasSeat,
		FundIn = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('MFI','TFI') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0),
		Withdrawal = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('MFO', 'TFO', 'MEX') THEN -1 * (tgh.CashChipAmt + tgh.NNChipAmt) ELSE 0 END), 0),
		Rolling = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('BH') AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END), 0),
		Winloss = ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt ELSE 0 END), 0),
		TableCheckOutAmt = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'MFO', 'TFI', 'TFO', 'MEX') THEN tgh.CashChipAmt + tgh.NNChipAmt WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt END), 0),
		Bet = ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.BetAmt ELSE 0 END), 0),
		Tips = -1 * ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'PT' THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0)
	INTO
		#vDailySnapShot
	FROM
		SUNERP.dbo.TelebetGameHist tgh (nolock)
	WHERE
		tgh.PitDate = @pDate
	AND
		tgh.RecStatus = 'A'
	GROUP BY
		tgh.AdmissionID, tgh.CompNo, tgh.CageCodeIn, tgh.HasSeat;

	SELECT
		tgh.AdmissionID,
		tgh.CompNo,
		tgh.CageCodeIn,
		tgh.HasSeat,
		FundIn = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('MFI','TFI') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0),
		Withdrawal = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('MFO', 'TFO', 'MEX') THEN -1 * (tgh.CashChipAmt + tgh.NNChipAmt) ELSE 0 END), 0),
		Rolling = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('BH') AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END), 0),
		Winloss = ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt ELSE 0 END), 0),
		TableCheckOutAmt = ISNULL(SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'MFO', 'TFI', 'TFO', 'MEX') THEN tgh.CashChipAmt + tgh.NNChipAmt WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt END), 0),
		Bet = ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.BetAmt ELSE 0 END), 0),
		Tips = -1 * ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'PT' THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0)
	INTO
		#vMthFundInOut
	FROM
		SUNERP.dbo.TelebetGameHist tgh(nolock)
	WHERE
		tgh.PitDate <= @pDate
	AND
		tgh.PitYear = @sYear and tgh.PitMonth = @sMonth
	AND
		tgh.RecStatus = 'A'
	GROUP BY
		tgh.AdmissionID, tgh.CompNo, tgh.CageCodeIn, tgh.HasSeat;
	----------------------------------------------------------------------------------
	-- END
	----------------------------------------------------------------------------------

	;WITH cteDaySum AS(
		SELECT
			wRatio = CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END,
			SUM(ttds.WinLoss / 10000) AS wTotWinLoss_Date,
			SUM(ttds.Rolling / 10000) AS wTotRolling_Date,
			SUM(ttds.FundIn / 10000) AS wTotFundIn_Date,
			SUM(ttds.Withdrawal / 10000) AS wTotWithdrawal_Date,
			SUM(ttds.TableCheckOutAmt / 10000) AS wTotTableCheckOutAmt_Date,
			-- 本日買賣點
			wNetInOut = SUM((ttds.FundIn - ttds.Withdrawal) * (100 - tt.Ratio) / 100 / 10000),
			--wNetInOut = SUM((ttds.FundIn - IIF(tt.pitDate = ps.pitdate, ttds.TableCheckOutAmt, ttds.WithdrawalCapital + ttds.WithdrawalWin + ttds.Tips)) * (100 - tt.Ratio) / 100 / 10000),
			wFundInCnt = SUM(IIF(ttds.FundIn > 0, 1, 0))
		FROM
			#vDailySnapShot ttds
		INNER JOIN
			SUNERP.dbo.TelebetTran tt (nolock) ON ttds.AdmissionID = tt.AdmissionID
		LEFT JOIN
			#vAdmissionCheckOut aco ON ttds.AdmissionID = aco.AdmissionID
		LEFT JOIN
			SUNERP.dbo.PitShift ps ON ttds.CageCodeIn = ps.CageCodeIn and aco.CheckOutDT between ps.StartDT and ps.EndDT
		WHERE
			tt.TelbTranVer = 2
		GROUP BY
			CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END
	),cteDayBetCnt AS(
		SELECT tgh.PitDate AS wDate,
			   CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END AS wRatio,
			   COUNT(DISTINCT tt.CustomerRID) AS wBetCnt
		FROM SUNERP.dbo.TelebetGameHist tgh WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID
		WHERE tgh.PitDate = @pDate AND
			  tt.TelbTranVer = 2 AND
			  tgh.TranTypeCd  = 'BH' AND
			  tgh.RecStatus = 'A'
		GROUP BY tgh.PitDate,
				 CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END
	), cteMthSum AS (
		SELECT 
			CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END AS wRatio,
			SUM(ttds.WinLoss / 10000) AS wTotWinLoss_Month,
			SUM(ttds.Rolling / 10000) AS wTotRolling_Month
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttds.AdmissionID
		WHERE ttds.PitYear = @sYear AND
			  ttds.PitMonth = @sMonth AND
			  tt.TelbTranVer = 2 AND
			  ttds.PitDate <= @pDate --只需要計算PitDate之前的
		GROUP BY CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END
	), cteDayTableCheckOutPoint AS (
		SELECT 			
			CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END AS wRatio,
			SUM(ttds.TableCheckOutAmt) / 10000 AS wTotTableCheckOutAmt
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttds.AdmissionID
		INNER JOIN SUNERP.dbo.PitShift ps ON ps.CompNo = ttds.CompNo AND ps.CageCodeIn = ttds.CageCodeIn AND ps.PitDate = ttds.PitDate
		WHERE ttds.PitDate <= @pDate AND
			  tt.TelbTranVer = 2
		GROUP BY CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END
	), cteMonthlyFundInOut AS (
		SELECT
			wRatio = CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END,
			-- 本日買賣點
			wNetInOut = SUM((fio.FundIn - fio.Withdrawal) * (100 - tt.Ratio) / 100 / 10000)
		FROM
			#vMthFundInOut fio
		INNER JOIN
			SUNERP.dbo.TelebetTran tt (nolock) ON fio.AdmissionID = tt.AdmissionID
		LEFT JOIN
			#vAdmissionCheckOut aco ON fio.AdmissionID = aco.AdmissionID
		LEFT JOIN
			SUNERP.dbo.PitShift ps ON fio.CageCodeIn = ps.CageCodeIn and aco.CheckOutDT between ps.StartDT and ps.EndDT
		WHERE
			tt.TelbTranVer = 2
		GROUP BY
			CASE WHEN tt.Ratio > 50 THEN 100 ELSE tt.Ratio END
	)
	INSERT INTO @rtn
	(
	    wType,
	    wTotWinLoss_Date,
	    wTotWinLoss_Month,
	    wTotRolling_Date,
	    wTotRolling_Month,
	    wBetCnt,
	    wFundInCnt,
	    wTotFundInOutAmt_Date,
	    wTotFundInOutAmt_Month,
	    wTotTableCheckOutAmt,
	    wSeq
	)	
	SELECT 
		CASE WHEN ds.wRatio = 0 THEN 'ZeroRatio' 
			 WHEN ds.wRatio = 50 THEN 'HalfRatio' 
			 ELSE 'FullRatio' END AS wType,
		ROUND(ds.wTotWinLoss_Date, 0, 1) * -1 AS wTotWinLoss_Date,
		ROUND(ms.wTotWinLoss_Month, 0, 1) * -1 AS wTotWinLoss_Month,
		ROUND(ds.wTotRolling_Date, 0, 1) AS wTotRolling_Date,
		ROUND(ms.wTotRolling_Month, 0, 1) AS wTotRolling_Month,	
		dbc.wBetCnt, --投注戶口數
		ds.wFundInCnt,
		ROUND(ds.wNetInOut, 0, 1) AS wTotFundInOutAmt_Date,
		ROUND(mfioa.wNetInOut, 0, 1) AS wTotFundInOutAmt_Month,
		ROUND(ISNULL(cdtcop.wTotTableCheckOutAmt,0), 0, 1) AS wTotTableCheckOutAmt, --PitDate之前所有錢包的餘額 + 當日枱面數
		ds.wRatio
	FROM cteDaySum ds
	INNER JOIN cteDayBetCnt dbc ON dbc.wRatio = ds.wRatio
	INNER JOIN cteMthSum ms ON ms.wRatio = ds.wRatio
	INNER JOIN cteMonthlyFundInOut mfioa ON mfioa.wRatio = ds.wRatio
	LEFT JOIN cteDayTableCheckOutPoint cdtcop ON cdtcop.wRatio = ds.wRatio

	INSERT INTO @rtn
	(
	    wType,
	    wTotWinLoss_Date,
	    wTotWinLoss_Month,
	    wTotRolling_Date,
	    wTotRolling_Month,
	    wBetCnt,
	    wFundInCnt,
	    wTotFundInOutAmt_Date,
	    wTotFundInOutAmt_Month,
	    wTotTableCheckOutAmt,
	    wSeq
	)
	SELECT 
		'ALL' AS wType,
		ROUND(SUM(ds.wTotWinLoss_Date), 0, 1) AS wTotWinLoss_Date,
		ROUND(SUM(ds.wTotWinLoss_Month), 0, 1) AS wTotWinLoss_Month,
		ROUND(SUM(ds.wTotRolling_Date), 0, 1) AS wTotRolling_Date,
		ROUND(SUM(ds.wTotRolling_Month), 0, 1) AS wTotRolling_Month,
		SUM(ds.wBetCnt) AS wBetCnt,
		SUM(ds.wFundInCnt) AS wFundInCnt,
		ROUND(SUM(ds.wTotFundInOutAmt_Date), 0, 1) AS wTotFundInOutAmt_Date,
		ROUND(SUM(ds.wTotFundInOutAmt_Month), 0, 1) AS wTotFundInOutAmt_Month,
		ROUND(SUM(ds.wTotTableCheckOutAmt), 0, 1) AS wTotTableCheckOutAmt,
		999
	FROM @rtn ds


	-- 夾注
	;WITH cteDaySum AS(
		SELECT ttds.PitDate AS wDate,
			   SUM(ttds.WinLoss / 10000) AS wTotWinLoss_Date,
			   SUM(ttds.Rolling / 10000) AS wTotRolling_Date
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttds.AdmissionID
		WHERE ttds.PitDate = @pDate AND
			  tt.TelbTranVer = 2 AND
			  ttds.HasSeat = 'N'
		GROUP BY ttds.PitDate
	),cteDayBetCnt AS(
		SELECT tgh.PitDate AS wDate,
			   SUM(IIF(tgh.TranTypeCd = 'BH',1,0)) AS wBetCnt,
			   COUNT(DISTINCT tt.CustomerRID) AS wFundInCnt
		FROM SUNERP.dbo.TelebetGameHist tgh WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID
		WHERE tgh.PitDate = @pDate AND
			  tt.TelbTranVer = 2 AND
			  tgh.HasSeat = 'N'
		GROUP BY tgh.PitDate
	), cteDayFundInCnt AS(
		SELECT ttds.PitDate AS wDate,
			   COUNT(DISTINCT tt.CustomerRID) AS wFundInCnt
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttds.AdmissionID
		WHERE ttds.PitDate = @pDate AND
			  tt.TelbTranVer = 2 AND
			  ttds.HasSeat = 'N'
		GROUP BY ttds.PitDate
	), cteMthSum AS (
		SELECT 
			CONCAT(ttds.PitYear,ttds.PitMonth) AS wYearMth,
			SUM(ttds.WinLoss / 10000) AS wTotWinLoss_Month,
			SUM(ttds.Rolling / 10000) AS wTotRolling_Month
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttds.AdmissionID
		WHERE ttds.PitYear = @sYear AND
			  ttds.PitMonth = @sMonth AND
			  tt.TelbTranVer = 2 AND 
			  ttds.HasSeat = 'N' AND
			  ttds.PitDate <= @pDate --只需要計算PitDate之前的
		GROUP BY CONCAT(ttds.PitYear,ttds.PitMonth)
	)
	INSERT INTO @rtn
	(
	    wType,
	    wTotWinLoss_Date,
	    wTotWinLoss_Month,
	    wTotRolling_Date,
	    wTotRolling_Month,
	    wBetCnt,
	    wFundInCnt,
	    wTotFundInOutAmt_Date,
	    wTotFundInOutAmt_Month,
	    wTotTableCheckOutAmt,
	    wSeq
	)
	SELECT 
		'HasSeat',
		ds.wTotWinLoss_Date,
		cms.wTotWinLoss_Month,
		ds.wTotRolling_Date,
		cms.wTotRolling_Month,
		cdbc.wBetCnt,
		cdfic.wFundInCnt,
		0,
		0,
		0,
		101
	FROM cteDaySum ds
	INNER JOIN cteDayBetCnt cdbc ON 1 = 1
	INNER JOIN cteDayFundInCnt cdfic ON 1 = 1
	INNER JOIN cteMthSum cms ON 1 = 1 

	SELECT wType,
           wTotWinLoss_Date,
           wTotWinLoss_Month,
           wTotRolling_Date,
           wTotRolling_Month,
           wBetCnt,
           wFundInCnt,
           wTotFundInOutAmt_Date,
           wTotFundInOutAmt_Month,
           wTotTableCheckOutAmt
	FROM @rtn
	ORDER BY wSeq

	DROP TABLE #vAdmissionCheckOut;
	DROP TABLE #vDailySnapShot;
	DROP TABLE #vMthFundInOut;

END
GO
