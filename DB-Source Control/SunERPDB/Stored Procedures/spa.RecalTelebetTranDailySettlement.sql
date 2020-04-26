SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[RecalTelebetTranDailySettlement]
	@pPitDate		DATE, -- Required, 無理係一場還是一日, 都必需要提供結算的日期
	@pCageCodeIn	VARCHAR(14), -- Required, 
	@pAdmissionID	BIGINT, -- Required, 主要係 checkout 時, 要即計某一個入場場次

	@pMainCompNo INT ,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID CHAR(1) = 'N',
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(MAX) OUTPUT
-- Excample Call
-- -- 每晚場面截更結算
-- EXEC [spa].[RecalTelebetTranDailySettlement] '2019-03-19', '4300000001', NULL, 43, 0, 'N', '', 0, ''

-- -- 單獨某一場做結算
-- EXEC [spa].[RecalTelebetTranDailySettlement] NULL, '', 6462, 34, 0, 'N', '', 0, ''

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

	DECLARE 
		@sBeginTranCount INT = 0,
		@vNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	IF NOT EXISTS(SELECT TOP 1 1 FROM dbo.PitShift WHERE CageCodeIn = @pCageCodeIn AND PitDate = @pPitDate)
		THROW 50001, N'輸入資料不正確, 找不到適合的 CageCodeIn + PitDate', 1;

	-- 檢查 CageCodeIn + pitdate 有無做過數, 如果無, 就完了
	IF NOT EXISTS(SELECT TOP 1 1 FROM dbo.TelebetGameHist WHERE AdmissionID = @pAdmissionID AND CageCodeIn = @pCageCodeIn AND PitDate = @pPitDate)
		RETURN;

	-- 所有輸的泥碼就係轉碼, 然後剩番個比例
	SELECT
		SeqNo = ROW_NUMBER() OVER (ORDER BY tgh.AdmissionID),
		tgh.AdmissionID,
		CompNo = tgh.CompNo, 
		CageCodeIn = tgh.CageCodeIn,
		Rolling = SUM(tgh.NNChipAmt) * -1,
		RatioC = SUM(ttd.TotAmountC) / SUM(ttd.TotAmount),
		RatioS = SUM(ttd.TotAmountS) / SUM(ttd.TotAmount),
		RatioI = SUM(ttd.TotAmountI) / SUM(ttd.TotAmount),
		RatioCI = SUM(ttd.TotAmountCI) / SUM(ttd.TotAmount),
		RatioMI = SUM(ttd.TotAmountMI) / SUM(ttd.TotAmount),
		RollingC = ROUND(SUM(ttd.TotAmountC) / SUM(ttd.TotAmount) * SUM(tgh.NNChipAmt) * -1, -4),
		RollingS = ROUND(SUM(ttd.TotAmountS) / SUM(ttd.TotAmount) * SUM(tgh.NNChipAmt) * -1, -4),
		RollingI = ROUND(SUM(ttd.TotAmountI) / SUM(ttd.TotAmount) * SUM(tgh.NNChipAmt) * -1, -4),
		RollingCI = ROUND(SUM(ttd.TotAmountCI) / SUM(ttd.TotAmount) * SUM(tgh.NNChipAmt) * -1, -4),
		RollingMI = ROUND(SUM(ttd.TotAmountMI) / SUM(ttd.TotAmount) * SUM(tgh.NNChipAmt) * -1, -4),
		FinalRollingC = 0,
		FinalRollingS = 0,
		FinalRollingI = 0,
		FinalRollingCI = 0,
		FinalRollingMI = 0,
		Adjusted = 0
	INTO
		#tRollingRatio
	FROM
		dbo.TelebetGameHist tgh
	INNER JOIN
		dbo.TelebetTranDtl ttd ON tgh.FundInRID = ttd.RowID
	WHERE
		tgh.AdmissionID = @pAdmissionID AND tgh.PitDate = @pPitDate
	AND
		tgh.RecStatus = 'A' AND tgh.TranTypeCd = 'BH' AND tgh.BetResult = 'L'
	GROUP BY
		tgh.AdmissionID, tgh.CompNo, tgh.CageCodeIn


	-- SELECT * FROM #tRollingRatio;
	-----------------------------------------------------------------
	-- 因為比例問題, 修正尾數
	-----------------------------------------------------------------
	-- 如果單項都多過總數, 已經唔洗計了, 單項就係總數, 其他 0 哂
	UPDATE t SET RollingC = Rolling, RollingS = 0, RollingI = 0, RollingCI = 0, RollingMI = 0 FROM #tRollingRatio t WHERE t.RollingC >= Rolling;
	UPDATE t SET RollingS = Rolling, RollingC = 0, RollingI = 0, RollingCI = 0, RollingMI = 0 FROM #tRollingRatio t WHERE t.RollingS >= Rolling;
	UPDATE t SET RollingI = Rolling, RollingC = 0, RollingS = 0, RollingCI = 0, RollingMI = 0 FROM #tRollingRatio t WHERE t.RollingI >= Rolling;
	UPDATE t SET RollingCI = Rolling, RollingC = 0, RollingS = 0, RollingI = 0, RollingMI = 0 FROM #tRollingRatio t WHERE t.RollingCI >= Rolling;
	UPDATE t SET RollingMI = Rolling, RollingC = 0, RollingS = 0, RollingI = 0, RollingCI = 0 FROM #tRollingRatio t WHERE t.RollingMI >= Rolling;

	-- Round 完 多過本來的金額
	UPDATE
		t
	SET
		Adjusted = 1,
		FinalRollingC = CASE WHEN RatioC > 0.1 THEN 
							Rolling - (RollingS + RollingI + RollingCI + RollingMI) ELSE RollingC END,
		FinalRollingS = CASE WHEN RatioC <= 0.1 AND RatioS > 0.1 THEN 
							Rolling - (RollingC + RollingI + RollingCI + RollingMI) ELSE RollingS END,
		FinalRollingI = CASE WHEN RatioC <= 0.1 AND RatioS <= 0.1 AND RatioI > 0.1 THEN 
							Rolling - (RollingC + RollingS + RollingCI + RollingMI) ELSE RollingI END,
		FinalRollingCI = CASE WHEN RatioC <= 0.1 AND RatioS <= 0.1 AND RatioI <= 0.1 AND RatioCI > 0.1 THEN 
							Rolling - (RollingC + RollingS + RollingI + RollingMI) ELSE RollingCI END,
		FinalRollingMI = CASE WHEN RatioC <= 0.1 AND RatioS <= 0.1 AND RatioI <= 0.1 AND RatioCI <= 0.1 AND RatioMI > 0.1 THEN 
							Rolling - (RollingC + RollingS + RollingI + RollingCI) ELSE RollingMI END
	FROM
		#tRollingRatio t
	WHERE
		RollingC + RollingS + RollingI + RollingCI + RollingMI > Rolling
	
	-- Round 完 少過本來的金額
	UPDATE
		t
	SET
		Adjusted = 1,
		FinalRollingI = CASE WHEN RatioI > 0.1 THEN 
							Rolling - (RollingC + RollingS + RollingCI + RollingMI) ELSE RollingI END,
		FinalRollingCI = CASE WHEN RatioI <= 0.1 AND RatioCI > 0.1 THEN 
							Rolling - (RollingC + RollingS + RollingI + RollingMI) ELSE RollingCI END,
		FinalRollingC = CASE WHEN RatioI <= 0.1 AND RatioCI <= 0.1 AND RatioC > 0.1 THEN 
							Rolling - (RollingS + RollingI + RollingCI + RollingMI) ELSE RollingC END,
		FinalRollingS = CASE WHEN RatioI <= 0.1 AND RatioCI <= 0.1 AND RatioC <= 0.1 AND RatioS > 0.1 THEN 
							Rolling - (RollingC + RollingI + RollingCI + RollingMI) ELSE RollingS END,
		FinalRollingMI = CASE WHEN RatioC <= 0.1 AND RatioS <= 0.1 AND RatioI <= 0.1 AND RatioCI <= 0.1 AND RatioMI > 0.1 THEN 
							Rolling - (RollingC + RollingS + RollingI + RollingCI) ELSE RollingMI END
	FROM
		#tRollingRatio t
	WHERE
		RollingC + RollingS + RollingI + RollingCI + RollingMI < Rolling

	-- 唔需要 Adjust
	UPDATE
		#tRollingRatio
	SET
		Adjusted = 1,
		FinalRollingC = RollingC, 
		FinalRollingS = RollingS, 
		FinalRollingI = RollingI, 
		FinalRollingCI = RollingCI, 
		FinalRollingMI = RollingMI
	WHERE
		Adjusted = 0
	-----------------------------------------------------------------
	-- END 因為比例問題, 修正尾數
	-----------------------------------------------------------------
	-- INSERT TO TelebetTranDailySettlement
	DECLARE @vXmlSettlement NVARCHAR(MAX);

	SET @vXmlSettlement = (
		SELECT
			t.AdmissionID,
			t.CompNo, t.CageCodeIn, 
			CrtTimestamp = @vNow,
			PitDate = @pPitDate, 
			-- This is cage year and cage month actually
			ps.PitYear, ps.PitMonth,
			t.Rolling,
			RollingC = t.FinalRollingC,
			RollingS = t.FinalRollingS,
			RollingI = t.FinalRollingI,
			RollingCI = t.FinalRollingCI,
			RollingMI = t.FinalRollingMI,
			RecordState = CASE WHEN ttds.AdmissionID IS NULL THEN 'I' ELSE 'U' END
		FROM
			#tRollingRatio t
		INNER JOIN
			dbo.PitShift ps ON ps.CageCodeIn = t.CageCodeIn AND ps.PitDate = @pPitDate
		LEFT JOIN
			dbo.TelebetTranDailySettlement ttds ON t.AdmissionID = ttds.AdmissionID AND t.CageCodeIn = ttds.CageCodeIn AND ttds.PitDate = @pPitDate
		FOR XML RAW('Record'), ROOT('DataSet')
	);
	
	EXEC [spa].[SetTelebetTranDailySettlement] @vXmlSettlement, @pMainCompNo, @pTestMode, @pNonceToken, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;

	IF @pErrCode <> 0 BEGIN
		 RAISERROR(14000, @pErrCode, 1) WITH LOG;
	END;

	DROP TABLE #tRollingRatio;
    
END

GO
