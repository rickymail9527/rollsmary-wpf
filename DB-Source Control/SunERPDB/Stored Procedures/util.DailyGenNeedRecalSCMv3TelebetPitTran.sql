SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[DailyGenNeedRecalSCMv3TelebetPitTran] (
/*
	Remark:這個sp只是為了處理昨天已經離了場，但是在截更後或者離場後改了TelebetGameHis的記錄, 
	或者FundInRequest未Success就做了轉碼交收，後面又手動做FundInComplete的動作等原因，導致PitTran的記錄不正確

	注意：因為有下面幾種情況會導致沒場面記錄，這些情況在這個sp是不做處理的
	1.call changeZone的api失敗了
	2.TelebetGameHis的SwithZoneCount錯誤

	2019-06-22 18:30 fixedE城電投未離場的PitTran
	2019-06-22 19:23 fixedE城電投未離場的PitTran
*/
	@pPitDate	DATE,	--這是離場的日期, TelebetGameHist裡面TranTypeCd為MEX的PitDate
	@pAdmissionID BIGINT,	
	@pFromPitDate DATE, --因為可能考慮到需要Gen一個時間段內的場面記錄，所以加一個時間範圍
	@pToPitDate DATE, --因為可能考慮到需要Gen一個時間段內的場面記錄，所以加一個時間範圍
	@pTestMode	INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT

	/*
	DECLARE	@pErrCode INT,
		    @pErrMsg NVARCHAR(200);
	EXEC [SUNERP].[util].[DailyGenNeedRecalSCMv3TelebetPitTran] @pPitDate = '2019-04-01',             -- date
										@pAdmissionID = 0,            -- BIGINT
										@pFromPitDate = null,     -- date
										@pToPitDate = null, -- date
										@pTestMode = 1,
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
	SELECT @pErrCode, @pErrMsg
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0,
			@sMainCompNo INT = 95,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sShiftCurDate DATE = DATEADD(DAY,-1,GETDATE()), --因為未離場的，需要計算到截更的日期
			@sXML XML

	CREATE TABLE #sGenSCMv3TelebetPitTran_CheckOutAdmissionID(
		AdmissionID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_CheckOutAdmissionID(AdmissionID)

	CREATE TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1), --電投場面記錄和轉碼卡 同  ChangeZone不同
		IsChangeZoneFail VARCHAR(1), --ChangeZone失敗
		IsErrTelebetGameHisSwithZoneCount VARCHAR(1) --TelebetGameHis的SwithZoneCount有問題
	)
	CREATE INDEX INDEX_AdmissionID ON #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID(AdmissionID)

	CREATE TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID(
		AdmissionID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID(AdmissionID)

	CREATE TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1) --電投場面記錄和轉碼卡 同  ChangeZone不同
	)
	CREATE INDEX INDEX_AdmissionID ON #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID(AdmissionID)

	CREATE TABLE #sGenSCMv3TelebetPitTran_CheckInAdmissionID(
		AdmissionID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_CheckInAdmissionID(AdmissionID)

	CREATE TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1), --電投場面記錄和轉碼卡 同  ChangeZone不同
		IsChangeZoneFail VARCHAR(1), --ChangeZone失敗
		IsErrTelebetGameHisSwithZoneCount VARCHAR(1) --TelebetGameHis的SwithZoneCount有問題
	)
	CREATE INDEX INDEX_AdmissionID ON #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID(AdmissionID)

	CREATE TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID(
		AdmissionID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID(AdmissionID)

	CREATE TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1) --電投場面記錄和轉碼卡 同  ChangeZone不同
	)
	CREATE INDEX INDEX_AdmissionID ON #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID(AdmissionID)

	CREATE TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_NeedRecalAdmissionID(
		RowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		AdmissionID BIGINT
	)
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = ''; 

	BEGIN TRY	                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		IF @pPitDate IS NULL AND ISNULL(@pAdmissionID,0) = 0 AND @pFromPitDate IS NULL AND @pToPitDate IS NULL
		BEGIN
			--如果都沒傳param的話，默認是找前一個星期的數據
			SET @pFromPitDate  = DATEADD(DAY,-8,GETDATE())
			SET @pToPitDate = DATEADD(DAY,-1,GETDATE()) 
		END


		-----------------------------------------------------------------------------------------begin 已經離場的-----------------------------------------------------------------------------------------
		--1.insert滿足條件的已經離場的入場編號
		INSERT INTO #sGenSCMv3TelebetPitTran_CheckOutAdmissionID
		(
		    AdmissionID
		)
		SELECT tgh.AdmissionID
		FROM dbo.TelebetGameHist tgh WITH(NOLOCK)
		INNER JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID
		INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK) ON ttd.AdmissionID = tgh.AdmissionID
		WHERE tgh.TranTypeCd = 'MEX' AND
			  tt.TelbTranVer = 1 AND
			  tt.CheckOutDT IS NOT NULL AND
			  tt.SysStatus = 'C' AND
			  ttd.ActionType IN ('FUND_IN_REQUEST','TRANSFER_FUND_IN') AND  --暫時只有這兩個動作需要生成場面記錄
			  ttd.SysStatus = 'C' AND
			  (tgh.AdmissionID = @pAdmissionID OR ISNULL(@pAdmissionID,0) = 0) AND
			  (tgh.PitDate = @pPitDate OR @pPitDate IS NULL) AND
			  (tgh.PitDate >= @pFromPitDate OR @pFromPitDate IS NULL) AND
			  (tgh.PitDate <= @pToPitDate OR @pToPitDate IS NULL)
		GROUP BY tgh.AdmissionID

		IF EXISTS(SELECT 1 FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID)
		BEGIN

			--2.找出已經離場，但是轉碼數,上下數,本金備註,離台備註不正確的入場編號
			;WITH ctePitTran AS(
				SELECT DISTINCT scoa.AdmissionID,
					   pt.RowID AS PitTranRID
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
				INNER JOIN Rollsmary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = scoa.AdmissionID
				INNER JOIN dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
			),ctePitTranRollAmt AS(
				SELECT cpt.AdmissionID,
					  SUM(ptr.WinLoss) AS WinLoss, --上下數是分到每一日的
					  SUM(ptr.Rolling) AS Rolling --轉碼數只是看最後一日的
				FROM ctePitTran cpt
				INNER JOIN dbo.PitTranRoll ptr WITH(NOLOCK) ON ptr.PitTranRID = cpt.PitTranRID
				WHERE (ptr.IsShiftSum = 'Y' OR (ptr.IsShiftSum = 'N' AND ptr.RecStatus = 'A'))
				GROUP BY cpt.AdmissionID
			),ctePitTranCapitalAmt AS( --本金備註 來計算 上下數，再根據上下數來判斷本金備註是否正確
				SELECT cpt.AdmissionID,(SUM(IIF(ptc.RecType = 'LEAVE',ptc.Amt,0)) - SUM(IIF(ptc.RecType = 'CAPITAL' AND ptc.IsAddCapital = 'Y',ptc.Amt,0))) AS WinLoss
				FROM ctePitTran cpt
				INNER JOIN dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = cpt.PitTranRID
				WHERE ptc.RecStatus = 'A'
				GROUP BY cpt.AdmissionID
			),cteTelebetGameHisBal AS(
				SELECT scoa.AdmissionID,
					   SUM(tghb.RollingAmt) AS Rolling,
					   SUM(tghb.WinlossAmt) AS WinLoss
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
				INNER JOIN dbo.TelebetGameHistBal tghb WITH(NOLOCK) ON tghb.AdmissionID = scoa.AdmissionID
				GROUP BY scoa.AdmissionID
			),ctePitTranAmtErrorData AS(
				SELECT ctghb.AdmissionID
				FROM cteTelebetGameHisBal ctghb
				LEFT JOIN ctePitTranRollAmt cptra ON cptra.AdmissionID = ctghb.AdmissionID
				LEFT JOIN ctePitTranCapitalAmt cptca ON cptca.AdmissionID = ctghb.AdmissionID
				WHERE ctghb.Rolling <> ISNULL(cptra.Rolling,0) OR
					  ctghb.WinLoss <> ISNULL(cptra.WinLoss,0) OR
					  ctghb.WinLoss <> ISNULL(cptca.WinLoss,0)
			)
			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID
			(
			    AdmissionID
			)
			SELECT cptaed.AdmissionID
			FROM ctePitTranAmtErrorData cptaed

			--找出已經離場，每日每個公司上下數不同的入場編號
			;WITH ctePitTranRollAmt AS(
				SELECT pt.AdmissionID,
				      pt.CompNo,
					  pt.CageCodeIn,
					  ptr.PitDate,
					  SUM(ptr.WinLoss) AS WinLoss--上下數是分到每一日的
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
				INNER JOIN Rollsmary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = scoa.AdmissionID
				INNER JOIN dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
				INNER JOIN dbo.PitTranRoll ptr WITH(NOLOCK) ON ptr.PitTranRID = pt.RowID
				WHERE (ptr.IsShiftSum = 'Y' OR (ptr.IsShiftSum = 'N' AND ptr.RecStatus = 'A'))
				GROUP BY pt.AdmissionID,pt.CompNo,pt.CageCodeIn,ptr.PitDate
			),cteTelebetGameHisBal AS(
				SELECT tgh.AdmissionID,
					   tgh.CompNo,
					   tgh.CageCodeIn,
					   tgh.PitDate,
					   ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END), 0) AS Rolling,
					   ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt ELSE 0 END), 0) AS WinLoss
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = scoa.AdmissionID
				GROUP BY tgh.AdmissionID,tgh.CompNo,tgh.CageCodeIn,tgh.PitDate
			),ctePitTranAmtErrorData AS(
				SELECT ctghb.AdmissionID
				FROM cteTelebetGameHisBal ctghb
				LEFT JOIN ctePitTranRollAmt cptra ON cptra.AdmissionID = ctghb.AdmissionID AND cptra.CompNo = ctghb.CompNo AND cptra.CageCodeIn = ctghb.CageCodeIn AND cptra.PitDate = ctghb.PitDate
				WHERE ctghb.WinLoss <> ISNULL(cptra.WinLoss,0)
				GROUP BY ctghb.AdmissionID
			)
			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID
			(
			    AdmissionID
			)
			SELECT cptaed.AdmissionID
			FROM ctePitTranAmtErrorData cptaed
			LEFT JOIN #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID coedtaa ON coedtaa.AdmissionID = cptaed.AdmissionID
			WHERE coedtaa.AdmissionID IS NULL

			--3.找出 電投場面記錄和轉碼卡 同  ChangeZone不同的入場編號

			--check PitTran的Count和SwithZoneCount是否一樣
			;WITH ctePitTranSwitchZoneCount  AS(
				SELECT scoa.AdmissionID, COUNT(pt.RowID) AS SwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa 
				LEFT JOIN RollsMary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = scoa.AdmissionID
				LEFT JOIN dbo.PitTran pt ON pt.RollTranNo = ert.wTranNo
				GROUP BY scoa.AdmissionID
			),cteTelebetGameHisMinTranDateTime AS( --MFI或者TFI之後的TelebetChangeZone才需要生成場面記錄
				SELECT scoa.AdmissionID,MIN(tgh.TranDateTime) AS MinTranDateTime
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = scoa.AdmissionID
				WHERE tgh.RecStatus = 'A' AND
					  tgh.TranTypeCd IN ('MFI','TFI')
				GROUP BY scoa.AdmissionID
			),cteChangeZoneSwitchZoneCount AS(
				SELECT scoa.AdmissionID,(ISNULL(COUNT(tcz.RowID),0) + 1) AS SwitchZoneCount --這裡加1是因為TelebetChangeZone沒記錄時PitTran需要有一條記錄
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
				LEFT JOIN cteTelebetGameHisMinTranDateTime ctghmtdt ON ctghmtdt.AdmissionID = scoa.AdmissionID
				LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = scoa.AdmissionID AND tcz.CrtTimestamp >= ctghmtdt.MinTranDateTime
				GROUP BY scoa.AdmissionID
			),cteDiffSwitchZoneCount AS(
				SELECT cczwzc.AdmissionID
				FROM cteChangeZoneSwitchZoneCount cczwzc
				LEFT JOIN ctePitTranSwitchZoneCount ptszc ON ptszc.AdmissionID = cczwzc.AdmissionID
				WHERE cczwzc.SwitchZoneCount <> ptszc.SwitchZoneCount
				GROUP BY cczwzc.AdmissionID
			)
			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID
			(
			    AdmissionID
			)
			SELECT cdszc.AdmissionID
			FROM cteDiffSwitchZoneCount cdszc

			--check每一個changeZone是不是都有對應的PitTran
			;WITH cteTelebetGameHis  AS(
				SELECT tgh.*
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa 
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = scoa.AdmissionID
			), cteTelebetGameHisCompNo  AS(
				SELECT tgh.AdmissionID, tgh.SwitchZoneCount, tgh.CompNo, tgh.CageCodeIn
				FROM cteTelebetGameHis tgh
				GROUP BY tgh.AdmissionID, tgh.SwitchZoneCount, tgh.CompNo, tgh.CageCodeIn
			),cteTelebetGameHisMinTranDateTime AS( --MFI或者TFI之後的TelebetChangeZone才需要生成場面記錄
				SELECT tgh.AdmissionID, MIN(tgh.TranDateTime) AS MinTranDateTime
				FROM cteTelebetGameHis tgh WITH(NOLOCK)
				WHERE tgh.RecStatus = 'A' AND
						tgh.TranTypeCd IN ('MFI','TFI')
				GROUP BY tgh.AdmissionID
			),cteTelebetGameHisMaxSwithZoneCount AS(
				SELECT ctghc.AdmissionID, MAX(ctghc.SwitchZoneCount) AS MaxSwitchZoneCount
				FROM cteTelebetGameHisCompNo ctghc
				GROUP BY ctghc.AdmissionID
			),cteChangeZoneCompNo AS(
				SELECT scoa.AdmissionID,tcz.SwitchZoneCount,tcs.CompNo,tcs.CageCodeIn
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
				LEFT JOIN cteTelebetGameHisMinTranDateTime ctghmtdt ON ctghmtdt.AdmissionID = scoa.AdmissionID
				LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = scoa.AdmissionID AND tcz.CrtTimestamp >= ctghmtdt.MinTranDateTime
				INNER JOIN dbo.TelebetCompSet tcs ON tcs.ZoneCD = tcz.FromZoneCD
				GROUP BY scoa.AdmissionID,tcz.SwitchZoneCount,tcs.CompNo,tcs.CageCodeIn

				UNION ALL

				--加上最後一次changeZone的記錄
				SELECT ctgh.AdmissionID, ctgh.SwitchZoneCount, ctgh.CompNo, ctgh.CageCodeIn
				FROM cteTelebetGameHisMaxSwithZoneCount ctghmszc
				INNER JOIN cteTelebetGameHis ctgh ON ctgh.AdmissionID = ctghmszc.AdmissionID AND ctgh.SwitchZoneCount = ctghmszc.MaxSwitchZoneCount
				GROUP BY ctgh.AdmissionID, ctgh.SwitchZoneCount, ctgh.CompNo, ctgh.CageCodeIn
	
			),ctePitTranRowNum AS(
				SELECT ROW_NUMBER() OVER(PARTITION BY scoa.AdmissionID ORDER BY pt.CrtTimestamp) AS RowNum,scoa.AdmissionID, pt.RowID, pt.CompNo, pt.CageCodeIn
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa 
				INNER JOIN RollsMary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = scoa.AdmissionID
				INNER JOIN dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
			),cteChangeZoneRowNum AS(
				SELECT ROW_NUMBER() OVER(PARTITION BY cczc.AdmissionID ORDER BY cczc.SwitchZoneCount) AS RowNum,cczc.AdmissionID, cczc.CompNo, cczc.CageCodeIn
				FROM cteChangeZoneCompNo cczc
			),cteDiffPitTran AS(
				SELECT cczrn.AdmissionID
				FROM cteChangeZoneRowNum cczrn
				LEFT JOIN ctePitTranRowNum cptrn ON cptrn.AdmissionID = cczrn.AdmissionID AND cptrn.RowNum = cczrn.RowNum
				WHERE cczrn.CompNo <> ISNULL(cptrn.CompNo,0) OR cczrn.CageCodeIn <> ISNULL(cptrn.CageCodeIn,'')
				GROUP BY cczrn.AdmissionID
			)
			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID
			(
			    AdmissionID
			)
			SELECT cdpt.AdmissionID
			FROM cteDiffPitTran cdpt
			LEFT JOIN #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID coedtca ON coedtca.AdmissionID = cdpt.AdmissionID
			WHERE coedtca.AdmissionID IS NULL

			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID
			(
				AdmissionID,
				IsDiffPitTranAmt,
				IsDiffPitTranCount,
				IsChangeZoneFail,
				IsErrTelebetGameHisSwithZoneCount
			)
			SELECT scia.AdmissionID,
				  IIF(ciedtaa.AdmissionID IS NOT NULL,'Y','N'),
				  IIF(ciedtca.AdmissionID IS NOT NULL,'Y','N'),
				  'N',
				  'N'
			FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scia
			LEFT JOIN #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID ciedtaa ON ciedtaa.AdmissionID = scia.AdmissionID
			LEFT JOIN #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID ciedtca ON ciedtca.AdmissionID = scia.AdmissionID
			WHERE ciedtaa.AdmissionID IS NOT NULL OR 
				  ciedtca.AdmissionID IS NOT NULL

			--4.找出TelebetGameHis最後的SwitchZoneCount和changeZone不一樣的入場編號,因為最後一定要離場MEX,所以最後的SwitchZoneCount一定要和changeZone一樣,否則是ChangeZone失敗
			;WITH cteTelebetGameHistMaxSwitchZoneCount AS(
				SELECT coea.AdmissionID,MAX(tgh.SwitchZoneCount) AS MaxSwitchZoneCount
				FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
				LEFT JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON coea.AdmissionID = tgh.AdmissionID
				GROUP BY coea.AdmissionID
			),cteChangeZoneMaxSwitchZoneCount AS(
				SELECT coea.AdmissionID,ISNULL(COUNT(tcz.RowID),0) AS MaxSwitchZoneCount
				FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
				LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = coea.AdmissionID
				GROUP BY coea.AdmissionID
			),cteDiffMaxSwitchZoneCount AS(
				SELECT cczmszc.AdmissionID
				FROM cteTelebetGameHistMaxSwitchZoneCount ctghmszc
				INNER JOIN cteChangeZoneMaxSwitchZoneCount cczmszc ON cczmszc.AdmissionID = ctghmszc.AdmissionID
				WHERE ctghmszc.MaxSwitchZoneCount <> cczmszc.MaxSwitchZoneCount
				GROUP BY cczmszc.AdmissionID
			)
			UPDATE coea
			SET coea.IsChangeZoneFail = 'Y'
			FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
			INNER JOIN cteDiffMaxSwitchZoneCount cdmszc ON cdmszc.AdmissionID = coea.AdmissionID

			--changeZone前和changeZone后的CompNo一样,也算IsChangeZoneFail
			;WITH cteTelebetGameHisAll AS(
				SELECT tgh.AdmissionID, tgh.CompNo, tgh.SwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON scoa.AdmissionID = tgh.AdmissionID
				GROUP BY tgh.AdmissionID, tgh.CompNo, tgh.SwitchZoneCount
			),cteChangeZoneSameZone AS(
				SELECT orga.AdmissionID
				FROM cteTelebetGameHisAll orga
				INNER JOIN cteTelebetGameHisAll newa ON newa.AdmissionID = orga.AdmissionID AND newa.CompNo = orga.CompNo AND newa.SwitchZoneCount = orga.SwitchZoneCount + 1
				GROUP BY orga.AdmissionID
			)
			UPDATE coea
			SET coea.IsChangeZoneFail = 'Y'
			FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
			INNER JOIN cteChangeZoneSameZone cczsz ON cczsz.AdmissionID = coea.AdmissionID
		
	
			--5.找出TelebetGameHis裡面SwitchZoneCount錯誤的入場編號
			;WITH cteTelebetGameHis AS(
				SELECT tgh.AdmissionID, tgh.SwitchZoneCount
				FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = coea.AdmissionID
				GROUP BY tgh.AdmissionID, tgh.SwitchZoneCount
				HAVING COUNT(DISTINCT tgh.CageCodeIn) > 1
			),cteTelebetGameHisAdmissionID AS(
				SELECT ctgh.AdmissionID
				FROM cteTelebetGameHis ctgh
				GROUP BY ctgh.AdmissionID
			)
			UPDATE coea
			SET coea.IsErrTelebetGameHisSwithZoneCount = 'Y'
			FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
			INNER JOIN cteTelebetGameHisAdmissionID ctgha ON ctgha.AdmissionID = coea.AdmissionID

			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_NeedRecalAdmissionID
			(
				AdmissionID
			)
			SELECT coea.AdmissionID
			FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
			WHERE (coea.IsDiffPitTranAmt = 'Y' OR
				   coea.IsDiffPitTranCount = 'Y') AND 
				  coea.IsChangeZoneFail = 'N' AND 
				  coea.IsErrTelebetGameHisSwithZoneCount = 'N'
			ORDER BY coea.AdmissionID

		END

		-----------------------------------------------------------------------------------------end 已經離場的-----------------------------------------------------------------------------------------




		-----------------------------------------------------------------------------------------begin 未離場的-----------------------------------------------------------------------------------------

		--1.insert滿足條件的未離場的入場編號
		INSERT INTO #sGenSCMv3TelebetPitTran_CheckInAdmissionID
		(
		    AdmissionID
		)
		SELECT tgh.AdmissionID
		FROM dbo.TelebetGameHist tgh WITH(NOLOCK)
		INNER JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID
		INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK) ON ttd.AdmissionID = tgh.AdmissionID
		WHERE tt.TelbTranVer = 1 AND
			  tt.CheckOutDT IS NULL AND
			  tt.SysStatus = 'O' AND
			  ttd.ActionType IN ('FUND_IN_REQUEST','TRANSFER_FUND_IN') AND  --暫時只有這兩個動作需要生成場面記錄
			  ttd.SysStatus = 'C' AND
			  (tgh.AdmissionID = @pAdmissionID OR ISNULL(@pAdmissionID,0) = 0) AND
			  (tgh.PitDate = @pPitDate OR @pPitDate IS NULL) AND
			  (tgh.PitDate >= @pFromPitDate OR @pFromPitDate IS NULL) AND
			  (tgh.PitDate <= @pToPitDate OR @pToPitDate IS NULL)
		GROUP BY tgh.AdmissionID

		IF EXISTS(SELECT 1 FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID)
		BEGIN
			--2.找出未離場，但是已經離場的PitTran上下數,本金備註,離台備註不正確的入場編號
			;WITH ctePitTran AS(
				SELECT DISTINCT scia.AdmissionID,
					   pt.RowID AS PitTranRID,
					   pt.RecStatus
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
				INNER JOIN Rollsmary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = scia.AdmissionID
				INNER JOIN dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
			),ctePitTranRollAmt AS( --轉碼數和上下數只計算到當前截更日期，因為電投未離場的PitTranRoll轉碼數和上下數都為為0的
				SELECT cpt.AdmissionID,
					  SUM(ptr.WinLoss) AS WinLoss --上下數是分到每一日的
				FROM ctePitTran cpt
				INNER JOIN dbo.PitTranRoll ptr WITH(NOLOCK) ON ptr.PitTranRID = cpt.PitTranRID
				WHERE (ptr.IsShiftSum = 'Y' OR (ptr.IsShiftSum = 'N' AND ptr.RecStatus = 'A')) AND
					  cpt.RecStatus = 'T' --只是計算已經離場的PitTran，未離場的不會有轉碼數和上下數
				GROUP BY cpt.AdmissionID
			),ctePitTranCapitalAmt AS( --本金備註 來計算 上下數，再根據上下數來判斷本金備註是否正確
				SELECT cpt.AdmissionID,(SUM(IIF(ptc.RecType = 'LEAVE',ptc.Amt,0)) - SUM(IIF(ptc.RecType = 'CAPITAL' AND ptc.IsAddCapital = 'Y',ptc.Amt,0))) AS WinLoss
				FROM ctePitTran cpt
				INNER JOIN dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = cpt.PitTranRID
				WHERE ptc.RecStatus = 'A' AND
					  cpt.RecStatus = 'T' --只是計算已經離場的PitTran，未離場的不會有轉碼數和上下數
				GROUP BY cpt.AdmissionID
			),ctePitTranAmtErrorData AS(
				SELECT cptra.AdmissionID
				FROM ctePitTranRollAmt cptra
				LEFT JOIN ctePitTranCapitalAmt cptca ON cptca.AdmissionID = cptra.AdmissionID
				WHERE cptra.WinLoss <> ISNULL(cptca.WinLoss,0)
			)
			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID
			(
			    AdmissionID
			)
			SELECT cptaed.AdmissionID
			FROM ctePitTranAmtErrorData cptaed

			--找出未離場，每日每個公司上下數不同的入場編號
			;WITH ctePitTranRollAmt AS(
				SELECT pt.AdmissionID,
				      pt.CompNo,
					  pt.CageCodeIn,
					  ptr.PitDate,
					  SUM(ptr.WinLoss) AS WinLoss--上下數是分到每一日的
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scoa
				INNER JOIN Rollsmary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = scoa.AdmissionID
				INNER JOIN dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
				INNER JOIN dbo.PitTranRoll ptr WITH(NOLOCK) ON ptr.PitTranRID = pt.RowID
				WHERE (ptr.IsShiftSum = 'Y' OR (ptr.IsShiftSum = 'N' AND ptr.RecStatus = 'A')) AND
					  ptr.PitDate <= @sShiftCurDate
				GROUP BY pt.AdmissionID,pt.CompNo,pt.CageCodeIn,ptr.PitDate
			),cteTelebetGameHisBal AS(
				SELECT tgh.AdmissionID,
					   tgh.CompNo,
					   tgh.CageCodeIn,
					   tgh.PitDate,
					   ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END), 0) AS Rolling,
					   ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'BH' THEN tgh.WinlossAmt ELSE 0 END), 0) AS WinLoss
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scoa
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = scoa.AdmissionID
				WHERE tgh.PitDate <= @sShiftCurDate
				GROUP BY tgh.AdmissionID,tgh.CompNo,tgh.CageCodeIn,tgh.PitDate
			),ctePitTranAmtErrorData AS(
				SELECT ctghb.AdmissionID
				FROM cteTelebetGameHisBal ctghb
				LEFT JOIN ctePitTranRollAmt cptra ON cptra.AdmissionID = ctghb.AdmissionID AND cptra.CompNo = ctghb.CompNo AND cptra.CageCodeIn = ctghb.CageCodeIn AND cptra.PitDate = ctghb.PitDate
				WHERE ctghb.WinLoss <> ISNULL(cptra.WinLoss,0)
				GROUP BY ctghb.AdmissionID
			)
			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID
			(
			    AdmissionID
			)
			SELECT cptaed.AdmissionID
			FROM ctePitTranAmtErrorData cptaed
			LEFT JOIN #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID ciedtaa ON ciedtaa.AdmissionID = cptaed.AdmissionID
			WHERE ciedtaa.AdmissionID IS NULL

			--3.找出 電投場面記錄和轉碼卡 同  ChangeZone不同的入場編號

			--check PitTran的Count和SwithZoneCount是否一樣
			;WITH ctePitTranSwitchZoneCount  AS(
				SELECT scia.AdmissionID, COUNT(pt.RowID) AS SwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia 
				LEFT JOIN RollsMary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = scia.AdmissionID
				LEFT JOIN dbo.PitTran pt ON pt.RollTranNo = ert.wTranNo
				GROUP BY scia.AdmissionID
			),cteTelebetGameHisMinTranDateTime AS( --MFI或者TFI之後的TelebetChangeZone才需要生成場面記錄
				SELECT scia.AdmissionID,MIN(tgh.TranDateTime) AS MinTranDateTime
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = scia.AdmissionID
				WHERE tgh.RecStatus = 'A' AND
					  tgh.TranTypeCd IN ('MFI','TFI')
				GROUP BY scia.AdmissionID
			),cteChangeZoneSwitchZoneCount AS(
				SELECT scia.AdmissionID,(ISNULL(COUNT(tcz.RowID),0) + 1) AS SwitchZoneCount --這裡加1是因為TelebetChangeZone沒記錄時PitTran需要有一條記錄
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
				LEFT JOIN cteTelebetGameHisMinTranDateTime ctghmtdt ON ctghmtdt.AdmissionID = scia.AdmissionID
				LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = scia.AdmissionID AND tcz.CrtTimestamp >= ctghmtdt.MinTranDateTime
				GROUP BY scia.AdmissionID
			),cteDiffSwitchZoneCount AS(
				SELECT cczwzc.AdmissionID
				FROM cteChangeZoneSwitchZoneCount cczwzc
				LEFT JOIN ctePitTranSwitchZoneCount ptszc ON ptszc.AdmissionID = cczwzc.AdmissionID
				WHERE cczwzc.SwitchZoneCount <> ptszc.SwitchZoneCount
				GROUP BY cczwzc.AdmissionID
			)
			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID
			(
			    AdmissionID
			)
			SELECT cdszc.AdmissionID
			FROM cteDiffSwitchZoneCount cdszc

			--check每一個changeZone是不是都有對應的PitTran
			;WITH cteTelebetGameHis  AS(
				SELECT tgh.*
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia 
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = scia.AdmissionID
			), cteTelebetGameHisCompNo  AS(
				SELECT tgh.AdmissionID, tgh.SwitchZoneCount, tgh.CompNo, tgh.CageCodeIn
				FROM cteTelebetGameHis tgh
				GROUP BY tgh.AdmissionID, tgh.SwitchZoneCount, tgh.CompNo, tgh.CageCodeIn
			),cteTelebetGameHisMinTranDateTime AS( --MFI或者TFI之後的TelebetChangeZone才需要生成場面記錄
				SELECT tgh.AdmissionID, MIN(tgh.TranDateTime) AS MinTranDateTime
				FROM cteTelebetGameHis tgh WITH(NOLOCK)
				WHERE tgh.RecStatus = 'A' AND
						tgh.TranTypeCd IN ('MFI','TFI')
				GROUP BY tgh.AdmissionID
			),cteTelebetGameHisMaxSwithZoneCount AS(
				SELECT ctghc.AdmissionID, MAX(ctghc.SwitchZoneCount) AS MaxSwitchZoneCount
				FROM cteTelebetGameHisCompNo ctghc
				GROUP BY ctghc.AdmissionID
			),cteChangeZoneCompNo AS(
				SELECT scia.AdmissionID,tcz.SwitchZoneCount,tcs.CompNo,tcs.CageCodeIn
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
				LEFT JOIN cteTelebetGameHisMinTranDateTime ctghmtdt ON ctghmtdt.AdmissionID = scia.AdmissionID
				LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = scia.AdmissionID AND tcz.CrtTimestamp >= ctghmtdt.MinTranDateTime
				INNER JOIN dbo.TelebetCompSet tcs ON tcs.ZoneCD = tcz.FromZoneCD
				GROUP BY scia.AdmissionID,tcz.SwitchZoneCount,tcs.CompNo,tcs.CageCodeIn

				UNION ALL

				--加上最後一次changeZone的記錄
				SELECT ctgh.AdmissionID, ctgh.SwitchZoneCount, ctgh.CompNo, ctgh.CageCodeIn
				FROM cteTelebetGameHisMaxSwithZoneCount ctghmszc
				INNER JOIN cteTelebetGameHis ctgh ON ctgh.AdmissionID = ctghmszc.AdmissionID AND ctgh.SwitchZoneCount = ctghmszc.MaxSwitchZoneCount
				GROUP BY ctgh.AdmissionID, ctgh.SwitchZoneCount, ctgh.CompNo, ctgh.CageCodeIn
	
			),ctePitTranRowNum AS(
				SELECT ROW_NUMBER() OVER(PARTITION BY scia.AdmissionID ORDER BY pt.CrtTimestamp) AS RowNum,scia.AdmissionID, pt.RowID, pt.CompNo, pt.CageCodeIn
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia 
				INNER JOIN RollsMary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = scia.AdmissionID
				INNER JOIN dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
			),cteChangeZoneRowNum AS(
				SELECT ROW_NUMBER() OVER(PARTITION BY cczc.AdmissionID ORDER BY cczc.SwitchZoneCount) AS RowNum,cczc.AdmissionID, cczc.CompNo, cczc.CageCodeIn
				FROM cteChangeZoneCompNo cczc
			),cteDiffPitTran AS(
				SELECT cczrn.AdmissionID
				FROM cteChangeZoneRowNum cczrn
				LEFT JOIN ctePitTranRowNum cptrn ON cptrn.AdmissionID = cczrn.AdmissionID AND cptrn.RowNum = cczrn.RowNum
				WHERE cczrn.CompNo <> ISNULL(cptrn.CompNo,0) OR cczrn.CageCodeIn <> ISNULL(cptrn.CageCodeIn,'')
				GROUP BY cczrn.AdmissionID
			)
			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID
			(
			    AdmissionID
			)
			SELECT cdpt.AdmissionID
			FROM cteDiffPitTran cdpt
			LEFT JOIN #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID ciedtca ON ciedtca.AdmissionID = cdpt.AdmissionID
			WHERE ciedtca.AdmissionID IS NULL

			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID
			(
				AdmissionID,
				IsDiffPitTranAmt,
				IsDiffPitTranCount,
				IsChangeZoneFail,
				IsErrTelebetGameHisSwithZoneCount
			)
			SELECT scia.AdmissionID,
				  IIF(ciedtaa.AdmissionID IS NOT NULL,'Y','N'),
				  IIF(ciedtca.AdmissionID IS NOT NULL,'Y','N'),
				  'N',
				  'N'
			FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
			LEFT JOIN #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID ciedtaa ON ciedtaa.AdmissionID = scia.AdmissionID
			LEFT JOIN #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID ciedtca ON ciedtca.AdmissionID = scia.AdmissionID
			WHERE ciedtaa.AdmissionID IS NOT NULL OR 
				  ciedtca.AdmissionID IS NOT NULL

			--4.找出TelebetGameHis最後的SwitchZoneCount和changeZone不一樣的入場編號,因為最後一定要離場MEX,所以最後的SwitchZoneCount一定要和changeZone一樣,否則是ChangeZone失敗
			;WITH cteTelebetGameHistMaxSwitchZoneCount AS(
				SELECT ciea.AdmissionID,MAX(tgh.SwitchZoneCount) AS MaxSwitchZoneCount
				FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
				LEFT JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON ciea.AdmissionID = tgh.AdmissionID
				GROUP BY ciea.AdmissionID
			),cteChangeZoneMaxSwitchZoneCount AS(
				SELECT ciea.AdmissionID,ISNULL(COUNT(tcz.RowID),0) AS MaxSwitchZoneCount
				FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
				LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = ciea.AdmissionID
				GROUP BY ciea.AdmissionID
			),cteDiffMaxSwitchZoneCount AS(
				SELECT cczmszc.AdmissionID
				FROM cteTelebetGameHistMaxSwitchZoneCount ctghmszc
				INNER JOIN cteChangeZoneMaxSwitchZoneCount cczmszc ON cczmszc.AdmissionID = ctghmszc.AdmissionID
				WHERE ctghmszc.MaxSwitchZoneCount <> cczmszc.MaxSwitchZoneCount
				GROUP BY cczmszc.AdmissionID
			)
			UPDATE ciea
			SET ciea.IsChangeZoneFail = 'Y'
			FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			INNER JOIN cteDiffMaxSwitchZoneCount cdmszc ON cdmszc.AdmissionID = ciea.AdmissionID

			--changeZone前和changeZone后的CompNo一样,也算IsChangeZoneFail
			;WITH cteTelebetGameHisAll AS(
				SELECT tgh.AdmissionID, tgh.CompNo, tgh.SwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scoa
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON scoa.AdmissionID = tgh.AdmissionID
				GROUP BY tgh.AdmissionID, tgh.CompNo, tgh.SwitchZoneCount
			),cteChangeZoneSameZone AS(
				SELECT orga.AdmissionID
				FROM cteTelebetGameHisAll orga
				INNER JOIN cteTelebetGameHisAll newa ON newa.AdmissionID = orga.AdmissionID AND newa.CompNo = orga.CompNo AND newa.SwitchZoneCount = orga.SwitchZoneCount + 1
				GROUP BY orga.AdmissionID
			)
			UPDATE ciea
			SET ciea.IsChangeZoneFail = 'Y'
			FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			INNER JOIN cteChangeZoneSameZone cczsz ON cczsz.AdmissionID = ciea.AdmissionID
		
	
			--5.找出TelebetGameHis裡面SwitchZoneCount錯誤的入場編號
			;WITH cteTelebetGameHis AS(
				SELECT tgh.AdmissionID, tgh.SwitchZoneCount
				FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = ciea.AdmissionID
				GROUP BY tgh.AdmissionID, tgh.SwitchZoneCount
				HAVING COUNT(DISTINCT tgh.CageCodeIn) > 1
			),cteTelebetGameHisAdmissionID AS(
				SELECT ctgh.AdmissionID
				FROM cteTelebetGameHis ctgh
				GROUP BY ctgh.AdmissionID
			)
			UPDATE ciea
			SET ciea.IsErrTelebetGameHisSwithZoneCount = 'Y'
			FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			INNER JOIN cteTelebetGameHisAdmissionID ctgha ON ctgha.AdmissionID = ciea.AdmissionID

			INSERT INTO #sDailyGenNeedRecalSCMv3TelebetPitTran_NeedRecalAdmissionID
			(
				AdmissionID
			)
			SELECT ciea.AdmissionID
			FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			WHERE (ciea.IsDiffPitTranAmt = 'Y' OR
				   ciea.IsDiffPitTranCount = 'Y') AND
				  ciea.IsChangeZoneFail = 'N' AND 
				  ciea.IsErrTelebetGameHisSwithZoneCount = 'N'
			ORDER BY ciea.AdmissionID
		END

		-----------------------------------------------------------------------------------------end 未離場的-------------------------------------------------------------------------------------------




		IF EXISTS(SELECT 1 FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_NeedRecalAdmissionID)
		BEGIN
			SELECT @sXML= (SELECT AdmissionID AS pAdmissionID
						   FROM #sDailyGenNeedRecalSCMv3TelebetPitTran_NeedRecalAdmissionID
						   FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCM_V3_RECAL_TELEBET_PITTRAN',             -- varchar(50)
										   @pSpParamXML = @sXML,          -- xml
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
			IF @pErrCode <> 0 
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END


		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;

   END TRY
   BEGIN CATCH
		DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log
					EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;  
	END CATCH

	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_CheckOutAdmissionID') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_CheckOutAdmissionID
	IF OBJECT_ID('tempdb..#sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID') IS NOT NULL
		DROP TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID
	IF OBJECT_ID('tempdb..#sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID') IS NOT NULL
		DROP TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID
	IF OBJECT_ID('tempdb..#sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID') IS NOT NULL
		DROP TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_CheckInAdmissionID') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_CheckInAdmissionID
	IF OBJECT_ID('tempdb..#sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID') IS NOT NULL
		DROP TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID
	IF OBJECT_ID('tempdb..#sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID') IS NOT NULL
		DROP TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID
	IF OBJECT_ID('tempdb..#sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID') IS NOT NULL
		DROP TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID
	IF OBJECT_ID('tempdb..#sDailyGenNeedRecalSCMv3TelebetPitTran_NeedRecalAdmissionID') IS NOT NULL
		DROP TABLE #sDailyGenNeedRecalSCMv3TelebetPitTran_NeedRecalAdmissionID

		
END
GO
