SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalSCMv3TelebetPitTranCapitalWithTips] (
/*
	Remark:OP#29655,場面里電投客人如果有小費，在離檯備註要顯示小費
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
	EXEC [SUNERP].[util].[RecalSCMv3TelebetPitTranCapitalWithTips] @pPitDate = NULL,             -- date
										@pAdmissionID = 3191446,            -- BIGINT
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
			@sRecCount INT = 0,
		    @sRuningIndex INT = 1,
			@sChangeZone_RecCount INT = 0,
			@sChangeZone_RuningIndex INT = 1,
			@sAdmissionID BIGINT,
			@sCompNo INT,
			@sCageCodeIn VARCHAR(14),
			@sSwitchZoneCount INT,
			@sCheckInPitDate DATE,
			@sCheckOutPitDate DATE,
			@sCheckInDateTime DATETIME2(7),
			@sCheckOutDateTime DATETIME2(7),
			@sAdmissionIDCheckInDateTime DATETIME2(7),
			@sAdmissionIDCheckOutDateTime DATETIME2(7),
			@sSysStatus VARCHAR(1),

			@sRollTranNo VARCHAR(14),
			@sPitTranRid  BIGINT,
			@sPitTranRecStatus CHAR(1),
			@sXMLPitTranCapitalStr XML,
			
			@sMainCompNo INT = 95,
			@sUpdBy	BIGINT = 1000000000,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sShiftCurDate DATE = DATEADD(DAY,-1,GETDATE()), --因為未離場的，需要計算到截更的日期
			@sValidDate DATE = '2019-03-31'; --E城電投的轉碼卡是2019-03-31之後才會有的，發現有些轉碼卡是以前就有的了，而且入編編號跟E城一樣，防止delete的時候出錯


	CREATE TABLE #sGenSCMv3TelebetPitTran_CheckOutAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1), --電投場面記錄和轉碼卡 同  ChangeZone不同
		IsChangeZoneFail VARCHAR(1), --ChangeZone失敗
		IsErrTelebetGameHisSwithZoneCount VARCHAR(1) --TelebetGameHis的SwithZoneCount有問題
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_CheckOutAdmissionID(AdmissionID)

	CREATE TABLE #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID(
		AdmissionID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID(AdmissionID)

	CREATE TABLE #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1) --電投場面記錄和轉碼卡 同  ChangeZone不同
	)
	CREATE INDEX INDEX_AdmissionID ON #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID(AdmissionID)

	CREATE TABLE #sGenSCMv3TelebetPitTran_CheckInAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1), --電投場面記錄和轉碼卡 同  ChangeZone不同
		IsChangeZoneFail VARCHAR(1), --ChangeZone失敗
		IsErrTelebetGameHisSwithZoneCount VARCHAR(1) --TelebetGameHis的SwithZoneCount有問題
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_CheckInAdmissionID(AdmissionID)

	CREATE TABLE #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID(
		AdmissionID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID(AdmissionID)

	CREATE TABLE #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1) --電投場面記錄和轉碼卡 同  ChangeZone不同
	)
	CREATE INDEX INDEX_AdmissionID ON #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID(AdmissionID)

	CREATE TABLE #sGenSCMv3TelebetPitTran_NeedGenAdmissionID(
		RowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		AdmissionID BIGINT,
		SysStatus VARCHAR(1) --O未離場/C已離場
	)

	--這個Table是用找到SwithZoneCount對應的PitTran
	CREATE TABLE #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran(
		AdmissionID BIGINT,
		SwitchZoneCount INT,
		RollTranNo VARCHAR(14),
		PitTranRID BIGINT
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_PitTranCapitalNeedGenTips(
		RowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		AdmissionID BIGINT,
		SwitchZoneCount INT,
		RollTranNo VARCHAR(14),
		RowID BIGINT,
		PitTranRID BIGINT,
		SeqNo INT,
		PitDate DATE,
		RecType VARCHAR(10),
		LeaveAction VARCHAR(10),
		Amt NUMERIC(18,4),
		AmtType VARCHAR(10),
		IsAddCapital CHAR(1),
		RecStatus  CHAR(1),
		UUID VARCHAR(30),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		VoidUUID VARCHAR(30),
		VoidBy BIGINT,
		VoidDT DATETIME2(7),
		RecordState VARCHAR(1)
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_ChangeZoneCount(
		RowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		SwitchZoneCount INT,
		CheckInDateTime DATETIME2(7),
		CheckOutDateTime DATETIME2(7)
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt(
		CapitalAmt NUMERIC(18,4) DEFAULT 0,
		CapitalCAmt NUMERIC(18,4) DEFAULT 0,
		CapitalMAmt NUMERIC(18,4) DEFAULT 0,
		CapitalWCAmt NUMERIC(18,4) DEFAULT 0,
		Tips NUMERIC(18,4) DEFAULT 0
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt(
		CapitalAmt NUMERIC(18,4) DEFAULT 0,
		CapitalCAmt NUMERIC(18,4) DEFAULT 0,
		CapitalMAmt NUMERIC(18,4) DEFAULT 0,
		CapitalWCAmt NUMERIC(18,4) DEFAULT 0,
		Tips NUMERIC(18,4) DEFAULT 0
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_PitTranCapital(
		RowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		PitTranRID BIGINT,
		PitDate DATE,
		RecType VARCHAR(10),
		LeaveAction VARCHAR(10),
		Amt NUMERIC(18,4),
		AmtType VARCHAR(10),
		IsAddCapital CHAR(1)
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_PitTranCapitalLeave(
		RowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		PitTranRID BIGINT,
		PitDate DATE,
		RecType VARCHAR(10),
		LeaveAction VARCHAR(10),
		Amt NUMERIC(18,4),
		AmtType VARCHAR(10),
		IsAddCapital CHAR(1)
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_ChangeZoneNotMappingTelebetGameHis(
		AdmissionID BIGINT
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_TelebetTranDtl(
		RowID BIGINT,
		AdmissionID BIGINT,
		TelbTranVer INT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		PitDate DATE,
		CrtTimestamp DATETIME2(7),
		ActionType VARCHAR(20),
		Amount NUMERIC(18, 4),
		AmountC NUMERIC(18, 4),
		AmountS NUMERIC(18, 4),
		AmountI NUMERIC(18, 4),
		AmountCI NUMERIC(18, 4),
		AmountMI NUMERIC(18, 4),
		SysStatus CHAR(1),
		ResponseStatus CHAR(1),
		UUID VARCHAR(30),
		RefRID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_TelebetTranDtl(AdmissionID)


	CREATE TABLE #sGenSCMv3TelebetPitTran_TelebetGameHist(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		AdmissionID BIGINT,
		TranTypeCd VARCHAR(20),
		TranDateTime DATETIME2(7),
		PitDate DATE,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
		BetAmt NUMERIC(18, 4),
		BetResult VARCHAR(5),
		WinlossAmt NUMERIC(18, 4),
		CashChipAmt NUMERIC(18, 4),
		NNChipAmt NUMERIC(18, 4),
		SwitchZoneCount INT,
		RecStatus VARCHAR(1),
		ImportRID BIGINT,
		FundInRID BIGINT,
		HasSeat CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_TelebetGameHist(AdmissionID)

	CREATE TABLE #sGenSCMv3TelebetPitTran_TelebetChangeZone(
		RowID BIGINT,
		CrtTimestamp DATETIME2(7),
		AdmissionID BIGINT,
		FromZoneCD VARCHAR(10),
		ToZoneCD VARCHAR(10),
		TableCheckOutAmt NUMERIC(18, 4),
		SwitchZoneCount INT,
		FundInCAmt NUMERIC(18, 4),
		FundInMAmt NUMERIC(18, 4),
		FundOutAmt NUMERIC(18, 4),
		WinlossAmt NUMERIC(18, 4),
		BetAmt NUMERIC(18, 4),
		RollingAmt NUMERIC(18, 4),
		CapitalAmt NUMERIC(18, 4),
		CapitalCAmt NUMERIC(18, 4),
		CapitalMAmt NUMERIC(18, 4),
		CapitalWCAmt NUMERIC(18, 4),
		Tips NUMERIC(18, 4)
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_TelebetChangeZone(AdmissionID)
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = ''; 

	BEGIN TRY	                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		-----------------------------------------------------------------------------------------begin 已經離場的-----------------------------------------------------------------------------------------
		--1.insert滿足條件的已經離場的入場編號
		;WITH cteCheckOutAdmissionID AS (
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
		)
		INSERT INTO #sGenSCMv3TelebetPitTran_CheckOutAdmissionID
		(
		    AdmissionID,
		    IsDiffPitTranAmt,
		    IsDiffPitTranCount,
		    IsChangeZoneFail,
		    IsErrTelebetGameHisSwithZoneCount
		)
		SELECT tgh.AdmissionID,'N','N','N','N'
		FROM cteCheckOutAdmissionID ccoa
		INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = ccoa.AdmissionID
		WHERE tgh.RecStatus = 'A' AND
			  tgh.TranTypeCd = 'PT'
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
			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID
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
			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID
			(
			    AdmissionID
			)
			SELECT cptaed.AdmissionID
			FROM ctePitTranAmtErrorData cptaed
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID coedtaa ON coedtaa.AdmissionID = cptaed.AdmissionID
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
			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID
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
			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID
			(
			    AdmissionID
			)
			SELECT cdpt.AdmissionID
			FROM cteDiffPitTran cdpt
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID coedtca ON coedtca.AdmissionID = cdpt.AdmissionID
			WHERE coedtca.AdmissionID IS NULL

			UPDATE scia
			SET scia.IsDiffPitTranAmt = IIF(ciedtaa.AdmissionID IS NOT NULL,'Y','N'),
				scia.IsDiffPitTranCount = IIF(ciedtca.AdmissionID IS NOT NULL,'Y','N') 
			FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scia
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID ciedtaa ON ciedtaa.AdmissionID = scia.AdmissionID
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID ciedtca ON ciedtca.AdmissionID = scia.AdmissionID
			WHERE ciedtaa.AdmissionID IS NOT NULL OR 
				  ciedtca.AdmissionID IS NOT NULL

			--4.找出TelebetGameHis最後的SwitchZoneCount和changeZone不一樣的入場編號,因為最後一定要離場MEX,所以最後的SwitchZoneCount一定要和changeZone一樣,否則是ChangeZone失敗
			;WITH cteTelebetGameHistMaxSwitchZoneCount AS(
				SELECT coea.AdmissionID,MAX(tgh.SwitchZoneCount) AS MaxSwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID coea
				LEFT JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON coea.AdmissionID = tgh.AdmissionID
				GROUP BY coea.AdmissionID
			),cteChangeZoneMaxSwitchZoneCount AS(
				SELECT coea.AdmissionID,ISNULL(COUNT(tcz.RowID),0) AS MaxSwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID coea
				LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = coea.AdmissionID
				GROUP BY coea.AdmissionID
			),cteDiffMaxSwitchZoneCount AS(
				SELECT cczmszc.AdmissionID
				FROM cteTelebetGameHistMaxSwitchZoneCount ctghmszc
				INNER JOIN cteChangeZoneMaxSwitchZoneCount cczmszc ON cczmszc.AdmissionID = ctghmszc.AdmissionID
				WHERE ctghmszc.MaxSwitchZoneCount <> cczmszc.MaxSwitchZoneCount
				GROUP BY cczmszc.AdmissionID
			)
			UPDATE scoa
			SET scoa.IsChangeZoneFail = 'Y'
			FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
			INNER JOIN cteDiffMaxSwitchZoneCount cdmszc ON cdmszc.AdmissionID = scoa.AdmissionID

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
			UPDATE scoa
			SET scoa.IsChangeZoneFail = 'Y'
			FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
			INNER JOIN cteChangeZoneSameZone cczsz ON cczsz.AdmissionID = scoa.AdmissionID
		
	
			--5.找出TelebetGameHis裡面SwitchZoneCount錯誤的入場編號
			;WITH cteTelebetGameHis AS(
				SELECT tgh.AdmissionID, tgh.SwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID coea
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = coea.AdmissionID
				GROUP BY tgh.AdmissionID, tgh.SwitchZoneCount
				HAVING COUNT(DISTINCT tgh.CageCodeIn) > 1
			),cteTelebetGameHisAdmissionID AS(
				SELECT ctgh.AdmissionID
				FROM cteTelebetGameHis ctgh
				GROUP BY ctgh.AdmissionID
			)
			UPDATE scoa
			SET scoa.IsErrTelebetGameHisSwithZoneCount = 'Y'
			FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa
			INNER JOIN cteTelebetGameHisAdmissionID ctgha ON ctgha.AdmissionID = scoa.AdmissionID

			INSERT INTO #sGenSCMv3TelebetPitTran_NeedGenAdmissionID
			(
			    AdmissionID,
			    SysStatus
			)
			SELECT scoa.AdmissionID,
				   'C'
			FROM #sGenSCMv3TelebetPitTran_CheckOutAdmissionID scoa 
			WHERE scoa.IsDiffPitTranAmt = 'N' AND 
				  scoa.IsDiffPitTranCount = 'N' AND
			      scoa.IsChangeZoneFail = 'N' AND 
			      scoa.IsErrTelebetGameHisSwithZoneCount = 'N'
			ORDER BY scoa.AdmissionID

		END

		-----------------------------------------------------------------------------------------end 已經離場的-----------------------------------------------------------------------------------------




		-----------------------------------------------------------------------------------------begin 未離場的-----------------------------------------------------------------------------------------

		--1.insert滿足條件的未離場並且有小費的入場編號
		;WITH cteCheckInAdmissionID AS(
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
		)
		INSERT INTO #sGenSCMv3TelebetPitTran_CheckInAdmissionID
		(
		    AdmissionID,
		    IsDiffPitTranAmt,
		    IsDiffPitTranCount,
		    IsChangeZoneFail,
		    IsErrTelebetGameHisSwithZoneCount
		)
		SELECT tgh.AdmissionID,'N','N','N','N'
		FROM cteCheckInAdmissionID ccia
		INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = ccia.AdmissionID
		WHERE tgh.RecStatus = 'A' AND
			  tgh.TranTypeCd = 'PT'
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
			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID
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
			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID
			(
			    AdmissionID
			)
			SELECT cptaed.AdmissionID
			FROM ctePitTranAmtErrorData cptaed
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID ciedtaa ON ciedtaa.AdmissionID = cptaed.AdmissionID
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
			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID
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
			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID
			(
			    AdmissionID
			)
			SELECT cdpt.AdmissionID
			FROM cteDiffPitTran cdpt
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID ciedtca ON ciedtca.AdmissionID = cdpt.AdmissionID
			WHERE ciedtca.AdmissionID IS NULL

			UPDATE scia
			SET scia.IsDiffPitTranAmt = IIF(ciedtaa.AdmissionID IS NOT NULL,'Y','N'),
				scia.IsDiffPitTranCount = IIF(ciedtca.AdmissionID IS NOT NULL,'Y','N')
			FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID ciedtaa ON ciedtaa.AdmissionID = scia.AdmissionID
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID ciedtca ON ciedtca.AdmissionID = scia.AdmissionID
			WHERE ciedtaa.AdmissionID IS NOT NULL OR 
				  ciedtca.AdmissionID IS NOT NULL

			--4.找出TelebetGameHis最後的SwitchZoneCount和changeZone不一樣的入場編號,因為最後一定要離場MEX,所以最後的SwitchZoneCount一定要和changeZone一樣,否則是ChangeZone失敗
			;WITH cteTelebetGameHistMaxSwitchZoneCount AS(
				SELECT scia.AdmissionID,MAX(tgh.SwitchZoneCount) AS MaxSwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
				LEFT JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON scia.AdmissionID = tgh.AdmissionID
				GROUP BY scia.AdmissionID
			),cteChangeZoneMaxSwitchZoneCount AS(
				SELECT scia.AdmissionID,ISNULL(COUNT(tcz.RowID),0) AS MaxSwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
				LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = scia.AdmissionID
				GROUP BY scia.AdmissionID
			),cteDiffMaxSwitchZoneCount AS(
				SELECT cczmszc.AdmissionID
				FROM cteTelebetGameHistMaxSwitchZoneCount ctghmszc
				INNER JOIN cteChangeZoneMaxSwitchZoneCount cczmszc ON cczmszc.AdmissionID = ctghmszc.AdmissionID
				WHERE ctghmszc.MaxSwitchZoneCount <> cczmszc.MaxSwitchZoneCount
				GROUP BY cczmszc.AdmissionID
			)
			UPDATE scia
			SET scia.IsChangeZoneFail = 'Y'
			FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
			INNER JOIN cteDiffMaxSwitchZoneCount cdmszc ON cdmszc.AdmissionID = scia.AdmissionID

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
			UPDATE scia
			SET scia.IsChangeZoneFail = 'Y'
			FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
			INNER JOIN cteChangeZoneSameZone cczsz ON cczsz.AdmissionID = scia.AdmissionID
		
	
			--5.找出TelebetGameHis裡面SwitchZoneCount錯誤的入場編號
			;WITH cteTelebetGameHis AS(
				SELECT tgh.AdmissionID, tgh.SwitchZoneCount
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = scia.AdmissionID
				GROUP BY tgh.AdmissionID, tgh.SwitchZoneCount
				HAVING COUNT(DISTINCT tgh.CageCodeIn) > 1
			),cteTelebetGameHisAdmissionID AS(
				SELECT ctgh.AdmissionID
				FROM cteTelebetGameHis ctgh
				GROUP BY ctgh.AdmissionID
			)
			UPDATE scia
			SET scia.IsErrTelebetGameHisSwithZoneCount = 'Y'
			FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia
			INNER JOIN cteTelebetGameHisAdmissionID ctgha ON ctgha.AdmissionID = scia.AdmissionID

			;WITH cteRightAdmissionID  AS(
				SELECT scia.AdmissionID
				FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia 
				WHERE scia.IsDiffPitTranAmt = 'N' AND 
					  scia.IsDiffPitTranCount = 'N' AND
					  scia.IsChangeZoneFail = 'N' AND 
					  scia.IsErrTelebetGameHisSwithZoneCount = 'N'
			),cteWithTipsAdmissionID  AS(
				SELECT cra.AdmissionID
				FROM cteRightAdmissionID cra 
				INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = cra.AdmissionID
				WHERE tgh.TranTypeCd = 'PT' AND 
					  tgh.RecStatus = 'A'
				GROUP BY cra.AdmissionID
			)
			INSERT INTO #sGenSCMv3TelebetPitTran_NeedGenAdmissionID
			(
			    AdmissionID,
			    SysStatus
			)
			SELECT scia.AdmissionID,
				   'O'
			FROM #sGenSCMv3TelebetPitTran_CheckInAdmissionID scia 
			WHERE scia.IsDiffPitTranAmt = 'N' AND 
				  scia.IsDiffPitTranCount = 'N' AND
			      scia.IsChangeZoneFail = 'N' AND 
			      scia.IsErrTelebetGameHisSwithZoneCount = 'N'
			ORDER BY scia.AdmissionID
		END

		--Mapping SwithZoneCount和PitTran
		;WITH cteTelebetGameHis  AS(
			SELECT tgh.*
			FROM #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga 
			INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = nga.AdmissionID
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
			SELECT nga.AdmissionID,tcz.SwitchZoneCount,tcs.CompNo,tcs.CageCodeIn
			FROM #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga
			LEFT JOIN cteTelebetGameHisMinTranDateTime ctghmtdt ON ctghmtdt.AdmissionID = nga.AdmissionID
			LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = nga.AdmissionID AND tcz.CrtTimestamp >= ctghmtdt.MinTranDateTime
			INNER JOIN dbo.TelebetCompSet tcs ON tcs.ZoneCD = tcz.FromZoneCD
			GROUP BY nga.AdmissionID,tcz.SwitchZoneCount,tcs.CompNo,tcs.CageCodeIn

			UNION ALL

			--加上最後一次changeZone的記錄
			SELECT ctgh.AdmissionID, ctgh.SwitchZoneCount, ctgh.CompNo, ctgh.CageCodeIn
			FROM cteTelebetGameHisMaxSwithZoneCount ctghmszc
			INNER JOIN cteTelebetGameHis ctgh ON ctgh.AdmissionID = ctghmszc.AdmissionID AND ctgh.SwitchZoneCount = ctghmszc.MaxSwitchZoneCount
			GROUP BY ctgh.AdmissionID, ctgh.SwitchZoneCount, ctgh.CompNo, ctgh.CageCodeIn
	
		),ctePitTranRowNum AS(
			SELECT ROW_NUMBER() OVER(PARTITION BY nga.AdmissionID ORDER BY pt.CrtTimestamp) AS RowNum,nga.AdmissionID, ert.wTranNo AS RollTranNo, pt.RowID AS PitTranRID, pt.CompNo, pt.CageCodeIn
			FROM #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga 
			INNER JOIN RollsMary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = nga.AdmissionID
			INNER JOIN dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
		),cteChangeZoneRowNum AS(
			SELECT ROW_NUMBER() OVER(PARTITION BY cczc.AdmissionID ORDER BY cczc.SwitchZoneCount) AS RowNum,cczc.AdmissionID,cczc.SwitchZoneCount, cczc.CompNo, cczc.CageCodeIn
			FROM cteChangeZoneCompNo cczc
		),cteMappingChangeZoneCountAndPitTran AS(
			SELECT cczrn.AdmissionID,cptrn.RollTranNo,cptrn.PitTranRID,cczrn.SwitchZoneCount
			FROM cteChangeZoneRowNum cczrn
			LEFT JOIN ctePitTranRowNum cptrn ON cptrn.AdmissionID = cczrn.AdmissionID AND cptrn.RowNum = cczrn.RowNum
		)
		INSERT INTO #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran
		(
			AdmissionID,
			SwitchZoneCount,
			RollTranNo,
			PitTranRID
		)
		SELECT  cmczcapt.AdmissionID,
				cmczcapt.SwitchZoneCount,
				cmczcapt.RollTranNo,
				cmczcapt.PitTranRID
		FROM cteMappingChangeZoneCountAndPitTran cmczcapt
		ORDER BY cmczcapt.AdmissionID,cmczcapt.SwitchZoneCount

		-----------------------------------------------------------------------------------------end 未離場的-------------------------------------------------------------------------------------------

		--用臨時表存住TelebetTranDtl
		INSERT INTO #sGenSCMv3TelebetPitTran_TelebetTranDtl
		(
		    RowID,
		    AdmissionID,
		    TelbTranVer,
		    CompNo,
		    CageCodeIn,
		    PitDate,
		    CrtTimestamp,
		    ActionType,
		    Amount,
		    AmountC,
		    AmountS,
		    AmountI,
		    AmountCI,
		    AmountMI,
		    SysStatus,
		    ResponseStatus,
		    UUID,
		    RefRID
		)
		SELECT ttd.RowID,
		    ttd.AdmissionID,
		    ttd.TelbTranVer,
		    ttd.CompNo,
		    ttd.CageCodeIn,
		    ttd.PitDate,
		    ttd.CrtTimestamp,
		    ttd.ActionType,
		    ttd.Amount,
		    ttd.AmountC,
		    ttd.AmountS,
		    ttd.AmountI,
		    ttd.AmountCI,
		    ttd.AmountMI,
		    ttd.SysStatus,
		    ttd.ResponseStatus,
		    ttd.UUID,
		    ttd.RefRID
		FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
		INNER JOIN #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga ON nga.AdmissionID = ttd.AdmissionID

		--用臨時表存住TelebetGameHist
		INSERT INTO #sGenSCMv3TelebetPitTran_TelebetGameHist
		(
		    RowID,
		    CompNo,
		    CageCodeIn,
		    AdmissionID,
		    TranTypeCd,
		    TranDateTime,
		    PitDate,
		    PitYear,
		    PitMonth,
		    BetAmt,
		    BetResult,
		    WinlossAmt,
		    CashChipAmt,
		    NNChipAmt,
		    SwitchZoneCount,
		    RecStatus,
		    ImportRID,
		    FundInRID,
		    HasSeat,
		    UpdBy,
		    UpdDT
		)
		SELECT tgh.RowID,
		    tgh.CompNo,
		    tgh.CageCodeIn,
		    tgh.AdmissionID,
		    tgh.TranTypeCd,
		    tgh.TranDateTime,
		    tgh.PitDate,
		    tgh.PitYear,
		    tgh.PitMonth,
		    tgh.BetAmt,
		    tgh.BetResult,
		    tgh.WinlossAmt,
		    tgh.CashChipAmt,
		    tgh.NNChipAmt,
		    tgh.SwitchZoneCount,
		    tgh.RecStatus,
		    tgh.ImportRID,
		    tgh.FundInRID,
		    tgh.HasSeat,
		    tgh.UpdBy,
		    tgh.UpdDT
		FROM dbo.TelebetGameHist tgh WITH(NOLOCK)
		INNER JOIN #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga ON nga.AdmissionID = tgh.AdmissionID

		--用臨時表存住TelebetChangeZone
		INSERT INTO #sGenSCMv3TelebetPitTran_TelebetChangeZone
		(
		    RowID,
		    CrtTimestamp,
		    AdmissionID,
		    FromZoneCD,
		    ToZoneCD,
		    TableCheckOutAmt,
		    SwitchZoneCount,
		    FundInCAmt,
		    FundInMAmt,
		    FundOutAmt,
		    WinlossAmt,
		    BetAmt,
		    RollingAmt,
		    CapitalAmt,
		    CapitalCAmt,
		    CapitalMAmt,
		    CapitalWCAmt,
		    Tips
		)
		SELECT tcz.RowID,
		    tcz.CrtTimestamp,
		    tcz.AdmissionID,
		    tcz.FromZoneCD,
		    tcz.ToZoneCD,
		    tcz.TableCheckOutAmt,
		    tcz.SwitchZoneCount,
		    tcz.FundInCAmt,
		    tcz.FundInMAmt,
		    tcz.FundOutAmt,
		    tcz.WinlossAmt,
		    tcz.BetAmt,
		    tcz.RollingAmt,
		    tcz.CapitalAmt,
		    tcz.CapitalCAmt,
		    tcz.CapitalMAmt,
		    tcz.CapitalWCAmt,
		    tcz.Tips
		FROM dbo.TelebetChangeZone tcz WITH(NOLOCK)
		INNER JOIN #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga ON nga.AdmissionID = tcz.AdmissionID

		SELECT @sRecCount = COUNT(*) FROM #sGenSCMv3TelebetPitTran_NeedGenAdmissionID

		WHILE @sRuningIndex <= @sRecCount 
		BEGIN
			SELECT @sAdmissionID = nga.AdmissionID,
				   @sSysStatus = nga.SysStatus
			FROM #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga
			WHERE nga.RowNum = @sRuningIndex

			IF EXISTS(SELECT 1 FROM #sGenSCMv3TelebetPitTran_ChangeZoneCount)
			BEGIN
				TRUNCATE TABLE #sGenSCMv3TelebetPitTran_ChangeZoneCount
				DBCC CHECKIDENT(#sGenSCMv3TelebetPitTran_ChangeZoneCount,RESEED,1) --重置RowNum從1開始
			END

			SELECT @sAdmissionIDCheckInDateTime = MIN(tgh.TranDateTime), @sAdmissionIDCheckOutDateTime = MAX(tgh.TranDateTime)
			FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
			WHERE tgh.AdmissionID = @sAdmissionID

			IF EXISTS(SELECT 1 FROM #sGenSCMv3TelebetPitTran_TelebetChangeZone tcz WHERE tcz.AdmissionID = @sAdmissionID)
			BEGIN
				--加所有的FromZoneCd
				INSERT INTO #sGenSCMv3TelebetPitTran_ChangeZoneCount
				(
					CompNo,
					CageCodeIn,
					SwitchZoneCount,
					CheckInDateTime,
					CheckOutDateTime
				)
				SELECT tcs.CompNo, tcs.CageCodeIn, tcz.SwitchZoneCount,NULL,tcz.CrtTimestamp
				FROM #sGenSCMv3TelebetPitTran_TelebetChangeZone tcz
				INNER JOIN dbo.TelebetCompSet tcs WITH(NOLOCK) ON tcs.ZoneCD = tcz.FromZoneCD
				WHERE tcz.AdmissionID = @sAdmissionID
				ORDER BY tcz.SwitchZoneCount

				--加最後的ToZoneCd
				;WITH cteTelebetChangeZone AS(
					SELECT tcz.AdmissionID,MAX(tcz.SwitchZoneCount) AS SwitchZoneCount,MAX(tcz.CrtTimestamp) AS MaxCrtTimestamp
					FROM #sGenSCMv3TelebetPitTran_TelebetChangeZone tcz
					WHERE tcz.AdmissionID = @sAdmissionID
					GROUP BY tcz.AdmissionID
				)
				INSERT INTO #sGenSCMv3TelebetPitTran_ChangeZoneCount
				(
					CompNo,
					CageCodeIn,
					SwitchZoneCount,
					CheckInDateTime,
					CheckOutDateTime
				)
				SELECT tcs.CompNo, tcs.CageCodeIn, tcz.SwitchZoneCount + 1, ctcz.MaxCrtTimestamp, @sAdmissionIDCheckOutDateTime --tcz.SwitchZoneCount + 1是因為SwitchZoneCount是changezone前的
				FROM cteTelebetChangeZone ctcz
				INNER JOIN #sGenSCMv3TelebetPitTran_TelebetChangeZone tcz ON tcz.AdmissionID = ctcz.AdmissionID AND tcz.SwitchZoneCount = ctcz.SwitchZoneCount
				INNER JOIN dbo.TelebetCompSet tcs WITH(NOLOCK) ON tcs.ZoneCD = tcz.ToZoneCD

				--更新時間
				UPDATE czcf
				SET czcf.CheckInDateTime = ISNULL(czcto.CheckOutDateTime,@sAdmissionIDCheckInDateTime)
				FROM #sGenSCMv3TelebetPitTran_ChangeZoneCount czcf
				LEFT JOIN #sGenSCMv3TelebetPitTran_ChangeZoneCount czcto ON czcto.RowNum = czcf.RowNum - 1
			END
			ELSE
			BEGIN
				--這裡只會有SwitchZoneCount = 0的，並且只會有一個CageCodeIn
				INSERT INTO #sGenSCMv3TelebetPitTran_ChangeZoneCount
				(
					CompNo,
					CageCodeIn,
					SwitchZoneCount,
					CheckInDateTime,
					CheckOutDateTime
				)
				SELECT tgh.CompNo,tgh.CageCodeIn,tgh.SwitchZoneCount,@sAdmissionIDCheckInDateTime,@sAdmissionIDCheckOutDateTime
				FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
				WHERE tgh.AdmissionID = @sAdmissionID AND
					  tgh.RecStatus = 'A'
				GROUP BY tgh.CompNo,tgh.CageCodeIn,tgh.SwitchZoneCount
				ORDER BY tgh.SwitchZoneCount
			END

			--ChangeZone的記錄和TelebetGameHis不匹配跳過
			IF EXISTS(SELECT 1
					  FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
					  LEFT JOIN #sGenSCMv3TelebetPitTran_ChangeZoneCount czc ON czc.CompNo = tgh.CompNo AND czc.CageCodeIn = tgh.CageCodeIn AND czc.SwitchZoneCount = tgh.SwitchZoneCount
					  WHERE tgh.AdmissionID = @sAdmissionID AND
						    tgh.RecStatus = 'A' AND
							czc.CageCodeIn IS NULL)
			BEGIN
				INSERT INTO #sGenSCMv3TelebetPitTran_ChangeZoneNotMappingTelebetGameHis
				(
				    AdmissionID
				)
				VALUES
				(
					@sAdmissionID  -- AdmissionID - bigint
				)
				SET @sRuningIndex = @sRuningIndex + 1
				CONTINUE;
			END

			SELECT @sChangeZone_RecCount = COUNT(1)
			FROM #sGenSCMv3TelebetPitTran_ChangeZoneCount 

			SET @sChangeZone_RuningIndex = 1

			WHILE @sChangeZone_RuningIndex <= @sChangeZone_RecCount 
			BEGIN
				SET @sCheckInPitDate = NULL
				SET @sCheckOutPitDate = NULL

				SELECT @sCompNo = czc.CompNo,
					   @sCageCodeIn = czc.CageCodeIn,
					   @sSwitchZoneCount = czc.SwitchZoneCount,
					   @sCheckInDateTime = czc.CheckInDateTime,
					   @sCheckOutDateTime = czc.CheckOutDateTime
				FROM #sGenSCMv3TelebetPitTran_ChangeZoneCount czc
				WHERE czc.RowNum = @sChangeZone_RuningIndex

				--MFI和TFI之前做的changeZon跳過，不需要生成場面記錄
				IF @sCheckOutDateTime < @sAdmissionIDCheckInDateTime
				BEGIN
					SET @sChangeZone_RuningIndex = @sChangeZone_RuningIndex + 1
					CONTINUE;
				END

				SELECT @sCheckInPitDate = ps.PitDate
				FROM dbo.PitShift ps WITH(NOLOCK)
				WHERE ps.CageCodeIn = @sCageCodeIn AND @sCheckInDateTime BETWEEN ps.StartDT AND ps.EndDT

				SELECT @sCheckOutPitDate = ps.PitDate
				FROM dbo.PitShift ps WITH(NOLOCK)
				WHERE ps.CageCodeIn = @sCageCodeIn AND @sCheckOutDateTime BETWEEN ps.StartDT AND ps.EndDT

				SELECT @sRollTranNo = mczcapt.RollTranNo, @sPitTranRid = mczcapt.PitTranRID
				FROM #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran mczcapt
				WHERE mczcapt.AdmissionID = @sAdmissionID AND 
				      mczcapt.SwitchZoneCount = @sSwitchZoneCount

				IF(@sSysStatus = 'O' AND @sChangeZone_RuningIndex = @sChangeZone_RecCount)
				BEGIN
					SET @sPitTranRecStatus = 'A'
				END 
				ELSE
				BEGIN
					SET @sPitTranRecStatus = 'T'
				END

				--清空本金備註的temp table
				TRUNCATE TABLE #sGenSCMv3TelebetPitTran_PitTranCapital
				DBCC CHECKIDENT(#sGenSCMv3TelebetPitTran_PitTranCapital,RESEED,1) --重置RowNum從1開始

				--之前所有SwitchZoneCount的記錄，因為要生成本金備註
				TRUNCATE TABLE #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt
				;WITH cteLastTelebetGameHistSum AS (
					SELECT
						WinLossAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),
						FundInCAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.AmountC ELSE 0 END),
						FundInMAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.Amount - ttd.AmountC ELSE 0 END),
						FundOutAmt = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('MFO', 'TFO') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END),
						Tips = -1 * ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'PT' THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0)
					FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
					LEFT JOIN #sGenSCMv3TelebetPitTran_TelebetTranDtl ttd ON tgh.FundInRID = ttd.RowID
					WHERE tgh.AdmissionID = @sAdmissionID AND
							tgh.RecStatus = 'A' AND
							tgh.TranTypeCd IN ('MFI','MFO', 'TFI', 'TFO', 'BH', 'PT') AND
							tgh.SwitchZoneCount < @sSwitchZoneCount
				)
				INSERT INTO #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt
				(
					CapitalAmt,
					CapitalCAmt,
					CapitalMAmt,
					CapitalWCAmt,
					Tips
				)
				SELECT
					ISNULL(cltghs.FundInCAmt, 0) + ISNULL(cltghs.FundInMAmt, 0),
					ISNULL(cltghs.FundInCAmt, 0),
					ISNULL(cltghs.FundInMAmt, 0),
					ISNULL(cltghs.WinLossAmt, 0) - ISNULL(cltghs.FundOutAmt, 0) - ISNULL(cltghs.Tips,0), --其實電投是不會有MFO和TFO的
					ISNULL(cltghs.Tips,0)
				FROM cteLastTelebetGameHistSum cltghs

				-- 如果 WinC 去到負數, 要調整致扣除本金(優先先扣上一場的WC,如果還不夠扣,需要根據C和M的比例去扣)
				UPDATE
					ltgha
				SET
					ltgha.CapitalAmt = ltgha.CapitalAmt + ISNULL(ltgha.CapitalWCAmt, 0),
					ltgha.CapitalCAmt = ltgha.CapitalCAmt + (ltgha.CapitalWCAmt - ROUND((ltgha.CapitalMAmt / ltgha.CapitalAmt) * ltgha.CapitalWCAmt, 0)), --為了總數是正確的，這樣就不會有誤差
					ltgha.CapitalMAmt = ltgha.CapitalMAmt + ROUND((ltgha.CapitalMAmt / ltgha.CapitalAmt) * ltgha.CapitalWCAmt, 0),
					ltgha.CapitalWCAmt = 0
				FROM #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt ltgha
				WHERE
					ltgha.CapitalWCAmt < 0;

				;WITH cteLastTelebetGameHisAmt AS(
					SELECT @sPitTranRid AS PitTranRID,
						1 AS TempIndex,
						@sCheckInPitDate AS PitDate,
						'CAPITAL' AS RecType,
						'' AS LeaveAction,
						ltgh.CapitalCAmt AS Amt,
						'C' AS AmtType,
						'Y' AS IsAddCapital
					FROM #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt ltgh
					WHERE ltgh.CapitalCAmt > 0   
					UNION ALL
					SELECT @sPitTranRid AS PitTranRID,
						2 AS TempIndex,
						@sCheckInPitDate AS PitDate,
						'CAPITAL' AS RecType,
						'' AS LeaveAction,
						ltgh.CapitalMAmt AS Amt,
						'M' AS AmtType,
						'Y' AS IsAddCapital
					FROM #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt ltgh
					WHERE ltgh.CapitalMAmt > 0 
					UNION ALL
					SELECT @sPitTranRid AS PitTranRID,
						3 AS TempIndex,
						@sCheckInPitDate AS PitDate,
						'CAPITAL' AS RecType,
						'' AS LeaveAction,
						ltgh.CapitalWCAmt AS Amt,
						'WC' AS AmtType,
						'Y' AS IsAddCapital
					FROM #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt ltgh
					WHERE ltgh.CapitalWCAmt > 0     
				)
				INSERT INTO #sGenSCMv3TelebetPitTran_PitTranCapital
				(
					PitTranRID,
					PitDate,
					RecType,
					LeaveAction,
					Amt,
					AmtType,
					IsAddCapital
				)
				SELECT ltgha.PitTranRID,
						ltgha.PitDate,
						ltgha.RecType,
						ltgha.LeaveAction,
						ltgha.Amt,
						ltgha.AmtType,
						ltgha.IsAddCapital
				FROM cteLastTelebetGameHisAmt ltgha
				ORDER BY ltgha.TempIndex

				--當前SwitchZoneCount的加彩記錄
				;WITH cteTelebetPitTran_CurrAddCapital AS(
					SELECT ROW_NUMBER() OVER (ORDER BY tgh.TranDateTime) AS AddCapitalIndex, tgh.PitDate, ttd.AmountC, (ttd.Amount - ttd.AmountC) AS AmountM
					FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
					LEFT JOIN #sGenSCMv3TelebetPitTran_TelebetTranDtl ttd ON tgh.FundInRID = ttd.RowID
					WHERE tgh.AdmissionID = @sAdmissionID AND
							tgh.RecStatus = 'A' AND
							tgh.TranTypeCd IN ('MFI','TFI') AND
							tgh.SwitchZoneCount = @sSwitchZoneCount
				),cteTelebetPitTran_CurrAddCapitalAmtAll AS(
					SELECT cac.AddCapitalIndex,
							cac.PitDate,
							cac.AmountC AS Amt,
							'C' AS AmtType
					FROM cteTelebetPitTran_CurrAddCapital cac
					WHERE cac.AmountC > 0
					UNION
					SELECT cac.AddCapitalIndex,
							cac.PitDate,
							cac.AmountM AS Amt,
							'M' AS AmtType
					FROM cteTelebetPitTran_CurrAddCapital cac
					WHERE cac.AmountM > 0
				),cteTelebetPitTran_CurrAddCapitalAmt AS(
					SELECT ROW_NUMBER() OVER (ORDER BY cacaa.AddCapitalIndex,cacaa.AmtType) AS TempIndex,
							cacaa.PitDate,
							cacaa.Amt,
							cacaa.AmtType
					FROM cteTelebetPitTran_CurrAddCapitalAmtAll cacaa
				)
				INSERT INTO #sGenSCMv3TelebetPitTran_PitTranCapital
				(
					PitTranRID,
					PitDate,
					RecType,
					LeaveAction,
					Amt,
					AmtType,
					IsAddCapital
				)
				SELECT @sPitTranRid,
						cacc.PitDate,
						'CAPITAL',
						'',
						cacc.Amt,
						cacc.AmtType,
						'Y'
				FROM cteTelebetPitTran_CurrAddCapitalAmt cacc
				ORDER BY cacc.TempIndex

				INSERT INTO #sGenSCMv3TelebetPitTran_PitTranCapitalNeedGenTips
				(
					AdmissionID,
					SwitchZoneCount,
					RollTranNo ,
					RowID,
				    PitTranRID,
				    SeqNo,
				    PitDate,
				    RecType,
				    LeaveAction,
				    Amt,
				    AmtType,
				    IsAddCapital,
				    RecStatus,
				    UUID,
				    UpdBy,
				    UpdDT,
				    VoidUUID,
				    VoidBy,
				    VoidDT,
					RecordState
				)
				SELECT  @sAdmissionID,
						@sSwitchZoneCount,
						@sRollTranNo,
						0 AS RowID, 
						ptc.PitTranRID AS PitTranRID,	
						ptc.RowNum AS SeqNo,
						ptc.PitDate AS PitDate,	--=eCustWinLossRemark.wDate "pitDate":"2018-11-27",
						ptc.RecType AS RecType, -- =eCustWinLossRemark.wRemarkType, CAPITAL 本金 / LEAVE 離場 
						ptc.LeaveAction AS LeaveAction,-- =eCustWinLossRemark.wAction
						ptc.Amt AS Amt,	-- =eCustWinLossRemark.wAmt
						ptc.AmtType  AS AmtType,	--"amtType":"C", =eCustWinLossRemark.wAmtType
						ptc.IsAddCapital AS IsAddCapital,	-- =eCustWinLossRemark.wIsAddCapital
						'A' AS RecStatus,	
						'' AS UUID,	--"UUID":"",
						@sUpdBy AS UpdBy,	
						@sNow  AS UpdDT,	
						'' AS VoidUUID,
						0 AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
						@sCheckInDateTime AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
						'I' AS RecordState
				FROM #sGenSCMv3TelebetPitTran_PitTranCapital ptc

				--PitTran已經離場了，需要補返離場備註
				IF @sPitTranRecStatus = 'T'
				BEGIN
					--清空離場備註的temp table
					TRUNCATE TABLE #sGenSCMv3TelebetPitTran_PitTranCapitalLeave
					DBCC CHECKIDENT(#sGenSCMv3TelebetPitTran_PitTranCapitalLeave,RESEED,1) --重置RowNum從1開始

					--獲取包括當前SwitchZoneCount之前的所有TelebetGameHis來得到離場備註
					TRUNCATE TABLE #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt
					;WITH cteLastTelebetGameHistSum AS (
						SELECT
							WinLossAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),
							FundInCAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.AmountC ELSE 0 END),
							FundInMAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.Amount - ttd.AmountC ELSE 0 END),
							FundOutAmt = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('MFO', 'TFO') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END),
							Tips = -1 * ISNULL(SUM(CASE WHEN tgh.TranTypeCd = 'PT' THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END), 0)
						FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
						LEFT JOIN #sGenSCMv3TelebetPitTran_TelebetTranDtl ttd ON tgh.FundInRID = ttd.RowID
						WHERE tgh.AdmissionID = @sAdmissionID AND
								tgh.RecStatus = 'A' AND
								tgh.TranTypeCd IN ('MFI','MFO', 'TFI', 'TFO', 'BH', 'PT') AND
								tgh.SwitchZoneCount <= @sSwitchZoneCount
					)
					INSERT INTO #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt
					(
						CapitalAmt,
						CapitalCAmt,
						CapitalMAmt,
						CapitalWCAmt,
						Tips
					)
					SELECT
						ISNULL(cltghs.FundInCAmt, 0) + ISNULL(cltghs.FundInMAmt, 0),
						ISNULL(cltghs.FundInCAmt, 0),
						ISNULL(cltghs.FundInMAmt, 0),
						ISNULL(cltghs.WinLossAmt, 0) - ISNULL(cltghs.FundOutAmt, 0) - ISNULL(cltghs.Tips, 0), --其實電投是不會有MFO和TFO的
						ISNULL(cltghs.Tips, 0)
					FROM cteLastTelebetGameHistSum cltghs

					-- 如果 WinC 去到負數, 要調整致扣除本金(優先先扣上一場的WC,如果還不夠扣,需要根據C和M的比例去扣)
					UPDATE
						cctgha
					SET
						cctgha.CapitalAmt = cctgha.CapitalAmt + ISNULL(cctgha.CapitalWCAmt, 0),
						cctgha.CapitalCAmt = cctgha.CapitalCAmt + (cctgha.CapitalWCAmt - ROUND((cctgha.CapitalMAmt / cctgha.CapitalAmt) * cctgha.CapitalWCAmt, 0)), --為了總數是正確的，這樣就不會有誤差
						cctgha.CapitalMAmt = cctgha.CapitalMAmt + ROUND((cctgha.CapitalMAmt / cctgha.CapitalAmt) * cctgha.CapitalWCAmt, 0),
						cctgha.CapitalWCAmt = 0
					FROM #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt cctgha
					WHERE
						cctgha.CapitalWCAmt < 0;

					;WITH cteCutCurTelebetGameHisAmt AS(
						SELECT @sPitTranRid AS PitTranRID,
							1 AS TempIndex,
							@sCheckOutPitDate AS PitDate,
							'LEAVE' AS RecType,
							IIF(@sChangeZone_RuningIndex=@sChangeZone_RecCount,'D','S') AS LeaveAction, --如果是最後一次changeZone用正常離場的LeaveAction，否則用 轉
							cctgh.CapitalCAmt AS Amt,
							'NIL' AS AmtType, --C離場的時候變成NIL(空白)
							'N' AS IsAddCapital
						FROM #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt cctgh
						WHERE cctgh.CapitalCAmt > 0   
						UNION ALL
						SELECT @sPitTranRid AS PitTranRID,
							2 AS TempIndex,
							@sCheckOutPitDate AS PitDate,
							'LEAVE' AS RecType,
							IIF(@sChangeZone_RuningIndex=@sChangeZone_RecCount,'R','S') AS LeaveAction, --如果是最後一次changeZone用正常離場的LeaveAction，否則用 轉
							cctgh.CapitalMAmt AS Amt,
							'M' AS AmtType,
							'N' AS IsAddCapital
						FROM #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt cctgh
						WHERE cctgh.CapitalMAmt > 0 
						UNION ALL
						SELECT @sPitTranRid AS PitTranRID,
							3 AS TempIndex,
							@sCheckOutPitDate AS PitDate,
							'LEAVE' AS RecType,
							IIF(@sChangeZone_RuningIndex=@sChangeZone_RecCount,'D','S') AS LeaveAction, --如果是最後一次changeZone用正常離場的LeaveAction，否則用 轉
							cctgh.CapitalWCAmt AS Amt,
							'WC' AS AmtType,
							'N' AS IsAddCapital
						FROM #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt cctgh
						WHERE cctgh.CapitalWCAmt > 0
						UNION ALL
						SELECT @sPitTranRid AS PitTranRID,
							4 AS TempIndex,
							@sCheckOutPitDate AS PitDate,
							'LEAVE' AS RecType,
							'TIP' AS LeaveAction, --小費
							cctgh.Tips AS Amt,
							'NIL' AS AmtType, --小費顯示NIL(空白)
							'N' AS IsAddCapital
						FROM #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt cctgh
						WHERE cctgh.Tips > 0      
					)
					INSERT INTO #sGenSCMv3TelebetPitTran_PitTranCapitalLeave
					(
						PitTranRID,
						PitDate,
						RecType,
						LeaveAction,
						Amt,
						AmtType,
						IsAddCapital
					)
					SELECT ccctgha.PitTranRID,
							ccctgha.PitDate,
							ccctgha.RecType,
							ccctgha.LeaveAction,
							ccctgha.Amt,
							ccctgha.AmtType,
							ccctgha.IsAddCapital
					FROM cteCutCurTelebetGameHisAmt ccctgha
					ORDER BY ccctgha.TempIndex

					INSERT INTO #sGenSCMv3TelebetPitTran_PitTranCapitalNeedGenTips
					(
						AdmissionID,
						SwitchZoneCount,
						RollTranNo ,
						RowID,
						PitTranRID,
						SeqNo,
						PitDate,
						RecType,
						LeaveAction,
						Amt,
						AmtType,
						IsAddCapital,
						RecStatus,
						UUID,
						UpdBy,
						UpdDT,
						VoidUUID,
						VoidBy,
						VoidDT,
						RecordState
					)
					SELECT  @sAdmissionID,
							@sSwitchZoneCount,
							@sRollTranNo,
							0 AS RowID, 
							ptcl.PitTranRID AS PitTranRID,	
							ptcl.RowNum AS SeqNo,
							ptcl.PitDate AS PitDate,	--=eCustWinLossRemark.wDate "pitDate":"2018-11-27",
							ptcl.RecType AS RecType, -- =eCustWinLossRemark.wRemarkType, CAPITAL 本金 / LEAVE 離場 
							ptcl.LeaveAction AS LeaveAction,-- =eCustWinLossRemark.wAction
							ptcl.Amt AS Amt,	-- =eCustWinLossRemark.wAmt
							ptcl.AmtType  AS AmtType,	--"amtType":"C", =eCustWinLossRemark.wAmtType
							ptcl.IsAddCapital AS IsAddCapital,	-- =eCustWinLossRemark.wIsAddCapital
							'A' AS RecStatus,	
							'' AS UUID,	--"UUID":"",
							@sUpdBy AS UpdBy,	
							@sNow  AS UpdDT,	
							'' AS VoidUUID,
							0 AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
							@sCheckOutDateTime AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
							'I' --AS RecordState
					FROM #sGenSCMv3TelebetPitTran_PitTranCapitalLeave ptcl
				END

				SET @sChangeZone_RuningIndex = @sChangeZone_RuningIndex + 1;

			END
		
			SET @sRuningIndex = @sRuningIndex + 1;
		END
		
		ALTER TABLE [dbo].[PitTranCapital] DISABLE TRIGGER ALL

		IF EXISTS(SELECT 1 FROM #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran)
		BEGIN
			--刪除無用的PitTranCapital
			DELETE ptc
			FROM dbo.PitTranCapital ptc
			INNER JOIN #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran mczcapt ON mczcapt.PitTranRID = ptc.PitTranRID
		END

		IF EXISTS(SELECT 1 FROM #sGenSCMv3TelebetPitTran_PitTranCapitalNeedGenTips)
		BEGIN				
			SET  @sXMLPitTranCapitalStr = (
				SELECT ptcngt.RowID ,
					ptcngt.PitTranRID ,
					ptcngt.SeqNo ,
					ptcngt.PitDate ,
					@sNow AS CrtTimestamp ,
					ptcngt.RecType ,
					ptcngt.LeaveAction ,
					ptcngt.Amt ,
					ptcngt.AmtType ,
					ptcngt.IsAddCapital ,
					ptcngt.RecStatus,
					ptcngt.UUID ,
					ptcngt.UpdBy ,
					ptcngt.UpdDT ,
					ptcngt.VoidUUID,
					ptcngt.VoidBy,
					ptcngt.VoidDT,
					ptcngt.RecordState
				FROM #sGenSCMv3TelebetPitTran_PitTranCapitalNeedGenTips ptcngt
				ORDER BY ptcngt.RowNum
				FOR XML RAW('Record'), ROOT('DataSet')
			);
				

			EXEC spa.SetPitTranCapital @pXML = @sXMLPitTranCapitalStr,                 -- xml
									   @pMainCompNo = @sMainCompNo,             -- int
									   @pTestMode = @pTestMode, --int
									   @pNonceToken = '',            -- varchar(64)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)
				
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		ALTER TABLE [dbo].[PitTranCapital] ENABLE TRIGGER ALL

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
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_CheckInAdmissionID') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_CheckInAdmissionID
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_NeedGenAdmissionID') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_NeedGenAdmissionID
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_PitTranCapitalNeedGenTips') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_PitTranCapitalNeedGenTips
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_ChangeZoneCount') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_ChangeZoneCount
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_PitTranCapital') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_PitTranCapital
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_PitTranCapitalLeave') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_PitTranCapitalLeave
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_ChangeZoneNotMappingTelebetGameHis') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_ChangeZoneNotMappingTelebetGameHis
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TelebetTranDtl') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TelebetTranDtl
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TelebetGameHist') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TelebetGameHist
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TelebetChangeZone') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TelebetChangeZone

		
END
GO
