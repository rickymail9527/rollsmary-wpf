SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_Larc_bak](
	@pDate			Date,
	@pMainCompNo	INT,
	@pUpdby			bigint,
	@pSMSType		varchar(50),
	@pSMSGrp		varchar(50),
	@pUserType		varchar(10),
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
	SET NOCOUNT ON;

	DECLARE
	    @sBeginTranCount		INT = 0

	DECLARE @sFirstDate DATETIME
	DECLARE @sLastDate DATETIME
	DECLARE @sLastDateOfMonth DATETIME
	DECLARE @sSpecialCompNo NVARCHAR(100)
	SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0))
	SET @sLastDate = DATEADD(DAY, 1, @pDate)
	SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0))
	SELECT @sSpecialCompNo = wValue FROM mSysTable WHERE wItemCode = 'ACCSUM_SPECIALDATE_COMP'
	
	DECLARE @sDay int, @sMonth int
	DECLARE @sMessage nvarchar(4000) = ''
	DECLARE @sUpdbyID varchar(15)

	DECLARE @sSunADailyWL numeric(18,4) = 0, @sSunAMonthlyWL numeric(18,4) = 0, @sSunADailyRolling numeric(18,4) = 0, @sSunAMonthlyRolling numeric(18,4) = 0
	DECLARE @sSunBDailyWL numeric(18,4) = 0, @sSunBMonthlyWL numeric(18,4) = 0, @sSunBDailyRolling numeric(18,4) = 0, @sSunBMonthlyRolling numeric(18,4) = 0

	DECLARE @sLArcADailyWL numeric(18,4) = 0, @sLArcAMonthlyWL numeric(18,4) = 0, @sLArcADailyRolling numeric(18,4) = 0, @sLArcAMonthlyRolling numeric(18,4) = 0
	DECLARE @sLArcBDailyWL numeric(18,4) = 0, @sLArcBMonthlyWL numeric(18,4) = 0, @sLArcBDailyRolling numeric(18,4) = 0, @sLArcBMonthlyRolling numeric(18,4) = 0

	DECLARE @sKINHANGADailyWL numeric(18,4) = 0, @sKINHANGAMonthlyWL numeric(18,4) = 0, @sKINHANGADailyRolling numeric(18,4) = 0, @sKINHANGAMonthlyRolling numeric(18,4) = 0
	DECLARE @sKINHANGBDailyWL numeric(18,4) = 0, @sKINHANGBMonthlyWL numeric(18,4) = 0, @sKINHANGBDailyRolling numeric(18,4) = 0, @sKINHANGBMonthlyRolling numeric(18,4) = 0

	DECLARE @sCHAOADailyWL numeric(18,4) = 0, @sCHAOAMonthlyWL numeric(18,4) = 0, @sCHAOADailyRolling numeric(18,4) = 0, @sCHAOAMonthlyRolling numeric(18,4) = 0
	DECLARE @sCHAOBDailyWL numeric(18,4) = 0, @sCHAOBMonthlyWL numeric(18,4) = 0, @sCHAOBDailyRolling numeric(18,4) = 0, @sCHAOBMonthlyRolling numeric(18,4) = 0

	DECLARE @sSANLIADailyWL numeric(18,4) = 0, @sSANLIAMonthlyWL numeric(18,4) = 0, @sSANLIADailyRolling numeric(18,4) = 0, @sSANLIAMonthlyRolling numeric(18,4) = 0
	DECLARE @sSANLIBDailyWL numeric(18,4) = 0, @sSANLIBMonthlyWL numeric(18,4) = 0, @sSANLIBDailyRolling numeric(18,4) = 0, @sSANLIBMonthlyRolling numeric(18,4) = 0

	DECLARE @sTotADailyWL numeric(18,4) = 0, @sTotAMonthlyWL numeric(18,4) = 0, @sTotADailyRolling numeric(18,4) = 0, @sTotAMonthlyRolling numeric(18,4) = 0
	DECLARE @sTotBDailyWL numeric(18,4) = 0, @sTotBMonthlyWL numeric(18,4) = 0, @sTotBDailyRolling numeric(18,4) = 0, @sTotBMonthlyRolling numeric(18,4) = 0

	DECLARE @sTotDailyCWL numeric(18,4) = 0, @sTotMonthlyCWL numeric(18,4) = 0, @sTotDailyRolling numeric(18,4) = 0, @sTotMonthlyRolling numeric(18,4) = 0

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	
	SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GetDate()));

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	/*
	老闆:4月17日 凱旋門上下數如下:
	(太陽城)A日上353月上5,398月轉193,500;B日下373月上4,116月轉187,800;
	(勵揚)A日下5月下242月轉3,940;B日上104月上295月轉111,360;
	(堅恒)A日上0月上9月轉200;B日下69月上251月轉3,960;
	(洲際)A日上19月下121月轉1,600;B日上147月上1,117月轉22,070;
	(世利)A日上5月上250月轉4,540;B日下3月下86月轉24,410;
	五團A數日上373月上5,294總轉碼:203,780;B數日下194月上5,694總轉碼:349,600;
	五團A+B公務數：日上170月上10,410日轉23,990月轉553,380…會計L

	*/
	BEGIN TRY
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		;WITH cteCompWinLossTran AS (
			SELECT cwlt.wCompNo, cwlt.wDate, cwlt.wCageCodeIn,cwltd.wCompName, cwltd.wCurrCode, cwltd.wChipType,
					SUM(cwltd.wWinLossAmt ) AS wWinLossAmt, 
					SUM(cwltd.wBuyChipAmt) AS wBuyChipAmt,
					SUM(cwltd.wCasinoWinLossAmt) AS wCasinoWinLossAmt,
					--(CASE 
					--WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) > 0 
					--	AND cwlt.wDate < @sLastDateOfMonth THEN 'Y'
					--WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) = 0 
					--	AND cwlt.wDate > @sFirstDate THEN 'Y'	
					--ELSE
					--	'N'
					--END) as wIsDisplay
					(CASE 
					WHEN ((CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) > 0 
						AND cwlt.wDate < @sLastDateOfMonth AND @sLastDateOfMonth <> @pDate) OR (@pDate = @sLastDateOfMonth)) THEN 'Y'
					WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) = 0 
						AND cwlt.wDate > @sFirstDate THEN 'Y'	
					ELSE
						'N'
					END) as wIsDisplay	
			FROM eCompWinLossTran cwlt
			INNER JOIN eCompWinLossTranDtl cwltd
			ON cwlt.RowID = cwltd.wCompWLTranRowID
			INNER JOIN mCompany c
			ON c.wCompNo = cwlt.wCompNo
			WHERE cwlt.wDate >= @sFirstDate AND cwlt.wDate < @sLastDate
			AND cwlt.wCompNo IN (25,26) AND cwltd.wCompName IN ('SUNCITY','L Arc','KIN HANG','CHAO','SAN LI')
			GROUP BY cwlt.wCompNo, cwlt.wDate, cwlt.wCageCodeIn,cwltd.wCompName, cwltd.wCurrCode, cwltd.wChipType
		)
		SELECT  @sSunADailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SUNCITY' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSunBDailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SUNCITY' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSunAMonthlyWL = SUM((CASE WHEN ct.wCompName = 'SUNCITY' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSunBMonthlyWL = SUM((CASE WHEN ct.wCompName = 'SUNCITY' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSunADailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SUNCITY' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSunBDailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SUNCITY' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSunAMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'SUNCITY' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSunBMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'SUNCITY' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				
				@sLArcADailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'L Arc' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sLArcBDailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'L Arc' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sLArcAMonthlyWL = SUM((CASE WHEN ct.wCompName = 'L Arc' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sLArcBMonthlyWL = SUM((CASE WHEN ct.wCompName = 'L Arc' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sLArcADailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'L Arc' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sLArcBDailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'L Arc' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sLArcAMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'L Arc' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sLArcBMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'L Arc' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),

				@sKINHANGADailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'KIN HANG' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sKINHANGBDailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'KIN HANG' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sKINHANGAMonthlyWL = SUM((CASE WHEN ct.wCompName = 'KIN HANG' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sKINHANGBMonthlyWL = SUM((CASE WHEN ct.wCompName = 'KIN HANG' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sKINHANGADailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'KIN HANG' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sKINHANGBDailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'KIN HANG' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sKINHANGAMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'KIN HANG' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sKINHANGBMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'KIN HANG' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),

				@sCHAOADailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'CHAO' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sCHAOBDailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'CHAO' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sCHAOAMonthlyWL = SUM((CASE WHEN ct.wCompName = 'CHAO' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sCHAOBMonthlyWL = SUM((CASE WHEN ct.wCompName = 'CHAO' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sCHAOADailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'CHAO' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sCHAOBDailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'CHAO' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sCHAOAMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'CHAO' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sCHAOBMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'CHAO' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),

				@sSANLIADailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SAN LI' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSANLIBDailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SAN LI' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSANLIAMonthlyWL = SUM((CASE WHEN ct.wCompName = 'SAN LI' AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSANLIBMonthlyWL = SUM((CASE WHEN ct.wCompName = 'SAN LI' AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSANLIADailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SAN LI' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSANLIBDailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SAN LI' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSANLIAMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'SAN LI' AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sSANLIBMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'SAN LI' AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),

				@sTotADailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotBDailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotAMonthlyWL = SUM((CASE WHEN ct.wChipType = 'A' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotBMonthlyWL = SUM((CASE WHEN ct.wChipType = 'B' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotADailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotBDailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotAMonthlyRolling = SUM((CASE WHEN ct.wChipType = 'A' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotBMonthlyRolling = SUM((CASE WHEN ct.wChipType = 'B' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),

				@sTotDailyCWL = SUM((CASE WHEN @pDate = ct.wDate THEN ct.wCasinoWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotMonthlyCWL = SUM(ct.wCasinoWinLossAmt * ISNULL(scr.wFxRate,1)),
				@sTotDailyRolling = SUM((CASE WHEN @pDate = ct.wDate THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
				@sTotMonthlyRolling = SUM(ct.wBuyChipAmt * ISNULL(scr.wFxRate,1))
		FROM cteCompWinLossTran ct
		LEFT JOIN #sCurrRate scr ON ct.wCurrCode = scr.wCurrCode
		WHERE ct.wIsDisplay = 'Y'

		SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby

		SET @sSunADailyWL = ISNULL(@sSunADailyWL,0) SET @sSunAMonthlyWL = ISNULL(@sSunAMonthlyWL,0) SET @sSunADailyRolling = ISNULL(@sSunADailyRolling,0) SET @sSunAMonthlyRolling = ISNULL(@sSunAMonthlyRolling,0)
		SET @sSunBDailyWL = ISNULL(@sSunBDailyWL,0) SET @sSunBMonthlyWL = ISNULL(@sSunBMonthlyWL,0) SET @sSunBDailyRolling = ISNULL(@sSunBDailyRolling,0) SET @sSunBMonthlyRolling = ISNULL(@sSunBMonthlyRolling,0)

		SET @sLArcADailyWL = ISNULL(@sLArcADailyWL,0) SET @sLArcAMonthlyWL = ISNULL(@sLArcAMonthlyWL,0) SET @sLArcADailyRolling = ISNULL(@sLArcADailyRolling,0) SET @sLArcAMonthlyRolling = ISNULL(@sLArcAMonthlyRolling,0)
		SET @sLArcBDailyWL = ISNULL(@sLArcBDailyWL,0) SET @sLArcBMonthlyWL = ISNULL(@sLArcBMonthlyWL,0) SET @sLArcBDailyRolling = ISNULL(@sLArcBDailyRolling,0) SET @sLArcBMonthlyRolling = ISNULL(@sLArcBMonthlyRolling,0)

		SET @sKINHANGADailyWL = ISNULL(@sKINHANGADailyWL,0) SET @sKINHANGAMonthlyWL = ISNULL(@sKINHANGAMonthlyWL,0) SET @sKINHANGADailyRolling = ISNULL(@sKINHANGADailyRolling,0) SET @sKINHANGAMonthlyRolling = ISNULL(@sKINHANGAMonthlyRolling,0)
		SET @sKINHANGBDailyWL = ISNULL(@sKINHANGBDailyWL,0) SET @sKINHANGBMonthlyWL = ISNULL(@sKINHANGBMonthlyWL,0) SET @sKINHANGBDailyRolling = ISNULL(@sKINHANGBDailyRolling,0) SET @sKINHANGBMonthlyRolling = ISNULL(@sKINHANGBMonthlyRolling,0)

		SET @sCHAOADailyWL = ISNULL(@sCHAOADailyWL,0) SET @sCHAOAMonthlyWL = ISNULL(@sCHAOAMonthlyWL,0) SET @sCHAOADailyRolling = ISNULL(@sCHAOADailyRolling,0) SET @sCHAOAMonthlyRolling = ISNULL(@sCHAOAMonthlyRolling,0)
		SET @sCHAOBDailyWL = ISNULL(@sCHAOBDailyWL,0) SET @sCHAOBMonthlyWL = ISNULL(@sCHAOBMonthlyWL,0) SET @sCHAOBDailyRolling = ISNULL(@sCHAOBDailyRolling,0) SET @sCHAOBMonthlyRolling = ISNULL(@sCHAOBMonthlyRolling,0)

		SET @sSANLIADailyWL = ISNULL(@sSANLIADailyWL,0) SET @sSANLIAMonthlyWL = ISNULL(@sSANLIAMonthlyWL,0) SET @sSANLIADailyRolling = ISNULL(@sSANLIADailyRolling,0) SET @sSANLIAMonthlyRolling = ISNULL(@sSANLIAMonthlyRolling,0)
		SET @sSANLIBDailyWL = ISNULL(@sSANLIBDailyWL,0) SET @sSANLIBMonthlyWL = ISNULL(@sSANLIBMonthlyWL,0) SET @sSANLIBDailyRolling = ISNULL(@sSANLIBDailyRolling,0) SET @sSANLIBMonthlyRolling = ISNULL(@sSANLIBMonthlyRolling,0)

		SET @sTotADailyWL = ISNULL(@sTotADailyWL,0) SET @sTotAMonthlyWL = ISNULL(@sTotAMonthlyWL,0) SET @sTotADailyRolling = ISNULL(@sTotADailyRolling,0) SET @sTotAMonthlyRolling = ISNULL(@sTotAMonthlyRolling,0)
		SET @sTotBDailyWL = ISNULL(@sTotBDailyWL,0) SET @sTotBMonthlyWL = ISNULL(@sTotBMonthlyWL,0) SET @sTotBDailyRolling = ISNULL(@sTotBDailyRolling,0) SET @sTotBMonthlyRolling = ISNULL(@sTotBMonthlyRolling,0)

		SET @sTotDailyCWL = ISNULL(@sTotDailyCWL,0) SET @sTotMonthlyCWL = ISNULL(@sTotMonthlyCWL,0) SET @sTotDailyRolling = ISNULL(@sTotDailyRolling,0) SET @sTotMonthlyRolling = ISNULL(@sTotMonthlyRolling,0)

		SET @sUpdbyID = ISNULL(@sUpdbyID,'')

		SET @sMessage = N'老闆:'+CAST(MONTH(@pDate) AS nvarchar(2)) + N'月'+CAST(DAY(@pDate) AS nvarchar(2))+N'日 凱旋門上下數如下:'+CHAR(13)

		+ N'(太陽城)'+N'A日'+(dbo.fnGetWinLossTemplate(@sSunADailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sSunAMonthlyWL))+N'月轉'+CAST(@sSunAMonthlyRolling AS nvarchar(30))+N';'
					+N'B日'+(dbo.fnGetWinLossTemplate(@sSunBDailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sSunBMonthlyWL))+N'月轉'+CAST(@sSunBMonthlyRolling AS nvarchar(30))+N';'+CHAR(13)

		+ N'(勵揚)'+N'A日'+(dbo.fnGetWinLossTemplate(@sLArcADailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sLArcAMonthlyWL))+N'月轉'+CAST(@sLArcAMonthlyRolling AS nvarchar(30))+N';'
					+N'B日'+(dbo.fnGetWinLossTemplate(@sLArcBDailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sLArcBMonthlyWL))+N'月轉'+CAST(@sLArcBMonthlyRolling AS nvarchar(30))+N';'+CHAR(13)

		+ N'(堅恒)'+N'A日'+(dbo.fnGetWinLossTemplate(@sKINHANGADailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sKINHANGAMonthlyWL))+N'月轉'+CAST(@sKINHANGAMonthlyRolling AS nvarchar(30))+N';'
					+N'B日'+(dbo.fnGetWinLossTemplate(@sKINHANGBDailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sKINHANGBMonthlyWL))+N'月轉'+CAST(@sKINHANGBMonthlyRolling AS nvarchar(30))+N';'+CHAR(13)

		+ N'(洲際)'+N'A日'+(dbo.fnGetWinLossTemplate(@sCHAOADailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sCHAOAMonthlyWL))+N'月轉'+CAST(@sCHAOAMonthlyRolling AS nvarchar(30))+N';'
					+N'B日'+(dbo.fnGetWinLossTemplate(@sCHAOBDailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sCHAOBMonthlyWL))+N'月轉'+CAST(@sCHAOBMonthlyRolling AS nvarchar(30))+N';'+CHAR(13)

		+ N'(世利)'+N'A日'+(dbo.fnGetWinLossTemplate(@sSANLIADailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sSANLIAMonthlyWL))+N'月轉'+CAST(@sSANLIAMonthlyRolling AS nvarchar(30))+N';'
					+N'B日'+(dbo.fnGetWinLossTemplate(@sSANLIBDailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sSANLIBMonthlyWL))+N'月轉'+CAST(@sSANLIBMonthlyRolling AS nvarchar(30))+N';'+CHAR(13)

		+ N'五團'+N'A數日'+(dbo.fnGetWinLossTemplate(@sTotADailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sTotAMonthlyWL))+N'月轉'+CAST(@sTotAMonthlyRolling AS nvarchar(30))+N';'
				+N'B數日'+(dbo.fnGetWinLossTemplate(@sTotBDailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sTotBMonthlyWL))+N'月轉'+CAST(@sTotBMonthlyRolling AS nvarchar(30))+N';'+CHAR(13)

		+ N'五團A+B公務數：日'+(dbo.fnGetWinLossTemplate(@sTotDailyCWL))+N'月'+(dbo.fnGetWinLossTemplate(@sTotMonthlyCWL))+N'日轉'+CAST(@sTotDailyRolling AS nvarchar(30))+N'月轉'+CAST(@sTotMonthlyRolling AS nvarchar(30))+N'…會計'+ @sUpdbyID

		
		--SELECT @sMessage

		DECLARE @sInsertXml xml

		SET @sInsertXml = 
		(SELECT 0 AS RowID, 'I' AS RecordState, @pDate AS wDate, @pSMSType AS wSMSType, @pSMSGrp AS wSMSGrp,
		'ACCOUNT' AS wUserType,'' AS wAgentCodeIn, @sMessage AS wMessage, NULL AS wSendDateTime, 'A' AS wStatus, @pUpdby AS wUpdBy,
		GetDate() AS wUpdDt
		FOR XML RAW('Record'), ROOT('DataSet'))
		
		EXEC [spa].[SetSpecialSMS]
			    @pXML		    = @sInsertXml,
			    @pMainCompNo	= 10,
			    @pNonceToken	= null, 
			    @pErrCode		= @pErrCode out,
			    @pErrMsg		= @pErrMsg out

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
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
RETURN 0

GO
