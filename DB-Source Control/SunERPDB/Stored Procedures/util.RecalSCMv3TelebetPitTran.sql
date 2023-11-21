SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalSCMv3TelebetPitTran] (
/*
	Remark:這個sp只是為了處理已經離了場，但是場面記錄有問題的

	因為有下面幾種情況會導致沒場面記錄
	1.call changeZone的api失敗了
	2.未處理完FundInRequest之後就changeZone了
	3.FundInRequest未Success就做了轉碼交收，後面又手動做FundInComplete的動作

	解決方案:
	1.call changeZone的api失敗需要看Kibana補返TelebetChangeZone的記錄，然後再做下一步, 這個sp暫時跳過
	2.delete PitTran的相關記錄，轉碼卡不動，因為做了轉碼交收，如果沒轉碼卡，補返，然後重新生成PitTran,
		 記得考慮PitTranCapital的本金備註，離場備註，PitTranRoll的截更，補返之前IsShiftSum = 'Y'的和 RecStatus= 'A' AND IsShiftSum = 'N'的已經離場的上下數
	3.TelebetGameHis的SwithZoneCount有問題的也不做處理，跳過先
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
	EXEC [SUNERP].[util].[RecalSCMv3TelebetPitTran] @pPitDate = NULL,             -- date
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
			@sIsDiffPitTranAmt VARCHAR(1),
			@sIsDiffPitTranCount VARCHAR(1),

			@sAgentCodeIn VARCHAR(14),
			@sYear VARCHAR(4),
			@sMonth VARCHAR(2),
			@sPeriodCodeIn VARCHAR(20),
			@sDate DATE,
			@sShift CHAR(1),
			@sUpdBy	BIGINT = 1000000000,
			@sRefNoBPlay VARCHAR(200),
			@sRefNoOperate VARCHAR(200),
			@sRatio NUMERIC(18,4),
			@sCurrCode VARCHAR(3),
			@sShowType VARCHAR(5),
			@sCardCode VARCHAR(10),

			@sRollTranNo VARCHAR(14),
			@sRollTranDtlRID BIGINT = 0,
			@sRollTranDtlRatioRID BIGINT = 0,
			@sRollTranRID BIGINT,
			@sChipCode VARCHAR(10),
			@sTelbTranVer INT,
			@sCustomerRID BIGINT,
			@sCustName NVARCHAR(30),
			@sAgentCName NVARCHAR(50),
			@sCustNickName NVARCHAR(30),
			@sFxRate NUMERIC(12,6),

			@sPitTranRid  BIGINT,
			@sPitTranRecStatus CHAR(1),
			@sPitTranRollPitDate DATE,
			@sXMLStr XML,
			@sXMLCustStr XML, --Cust
			@sXMLCapitalStr XML,--加彩
			@sXMLCustomerStr XML,--客人Customer
			@sXMLPreferenceStr XML,--Preference
			@sXMLAgentStr	XML, -- Agent
			@sXMLPitTranCapitalLeaveStr XML,
			@sXMLPitTranRollStr XML,
			@sRollingAmt NUMERIC(18,4) = 0,
			@sWinLossAmt NUMERIC(18,4) = 0,
			@sUUID VARCHAR(30),
			@sTempShiftCutDate DATE,

			@sXMLInvalidRollTranStr XML,

			@sMainCompNo INT = 95,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sShiftCurDate DATE = DATEADD(DAY,-1,GETDATE()), --因為未離場的，需要計算到截更的日期
			@sCurDate DATE = GETDATE(),--當前日期
			@sValidDate DATE = '2019-03-31'; --E城電投的轉碼卡是2019-03-31之後才會有的，發現有些轉碼卡是以前就有的了，而且入編編號跟E城一樣，防止delete的時候出錯


	CREATE TABLE #sGenSCMv3TelebetPitTran_CheckOutAdmissionID(
		AdmissionID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_CheckOutAdmissionID(AdmissionID)

	CREATE TABLE #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1), --電投場面記錄和轉碼卡 同  ChangeZone不同
		IsChangeZoneFail VARCHAR(1), --ChangeZone失敗
		IsErrTelebetGameHisSwithZoneCount VARCHAR(1) --TelebetGameHis的SwithZoneCount有問題
	)
	CREATE INDEX INDEX_AdmissionID ON #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID(AdmissionID)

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
		AdmissionID BIGINT
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_CheckInAdmissionID(AdmissionID)

	CREATE TABLE #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID(
		AdmissionID BIGINT,
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1), --電投場面記錄和轉碼卡 同  ChangeZone不同
		IsChangeZoneFail VARCHAR(1), --ChangeZone失敗
		IsErrTelebetGameHisSwithZoneCount VARCHAR(1) --TelebetGameHis的SwithZoneCount有問題
	)
	CREATE INDEX INDEX_AdmissionID ON #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID(AdmissionID)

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
		SysStatus VARCHAR(1), --O未離場/C已離場
		IsDiffPitTranAmt VARCHAR(1), --電投場面記錄和TelebetGameHis 金額不同
		IsDiffPitTranCount VARCHAR(1) --電投場面記錄和轉碼卡 同  ChangeZone不同
	)

	--這個Table是用於未離場的,並且金額正確的，來找到SwithZoneCount對應的PitTran
	CREATE TABLE #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran(
		AdmissionID BIGINT,
		SwitchZoneCount INT,
		PitTranRID BIGINT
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

	CREATE TABLE #sGenSCMv3TelebetPitTran_TmpCardCodeLst(
		RowID INT IDENTITY,
		wCardCode NVARCHAR(10),
		wIsNewCode char(1)		
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_GenPitTran(
		RollTranNo VARCHAR(14),
		PitTranRID BIGINT
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_DeletePitTran(
		PitTranRID BIGINT
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_AllDeletePitTran(
		PitTranRID BIGINT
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

	CREATE TABLE #sGenSCMv3TelebetPitTran_ShiftCutPitTranRoll(
		RowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		RowID			BIGINT,
		PitTranRID		BIGINT, 
		PitDate			DATE, 
		Rolling			NUMERIC(18,4), 
		WinLoss			NUMERIC(18,4), 
		TableAmt		NUMERIC(18,4), 
		UUID			VARCHAR(30), 
		RecStatus		CHAR(1), 
		IsShiftSum		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_ShiftCutPitDate(
		PitDate DATE
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_ChangeZoneNotMappingTelebetGameHis(
		AdmissionID BIGINT
	)

	CREATE TABLE #sGenSCMv3TelebetPitTran_TelebetTran(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CageDate DATE,
		CageShift CHAR(1),
		PitDate DATE,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
		CrtTimestamp DATETIME2(7),
		CheckOutDT DATETIME2(7) NULL,
		AgentCodeIn VARCHAR(14),
		CustomerRID BIGINT,
		TelbTranVer INT,
		AdmissionID BIGINT,
		CurrCode VARCHAR(3),
		Ratio NUMERIC(18, 4),
		IsSCGunner CHAR(1),
		SysStatus CHAR(1),
		SysStage VARCHAR(5),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		UUID VARCHAR(30)
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_TelebetTran(AdmissionID)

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

	CREATE TABLE #sGenSCMv3TelebetPitTran_TelebetTranDailySettlement(
		AdmissionID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14)
	)
	CREATE INDEX INDEX_AdmissionID ON #sGenSCMv3TelebetPitTran_TelebetTranDailySettlement(AdmissionID)

	CREATE TABLE #sGenSCMv3TelebetPitTran_eRollTran(
		RowID BIGINT,
		wTranNo VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wTelbSessionID BIGINT
	)
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = ''; 

	BEGIN TRY	                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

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

			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID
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
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID ciedtaa ON ciedtaa.AdmissionID = scia.AdmissionID
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID ciedtca ON ciedtca.AdmissionID = scia.AdmissionID
			WHERE ciedtaa.AdmissionID IS NOT NULL OR 
				  ciedtca.AdmissionID IS NOT NULL

			--4.找出TelebetGameHis最後的SwitchZoneCount和changeZone不一樣的入場編號,因為最後一定要離場MEX,所以最後的SwitchZoneCount一定要和changeZone一樣,否則是ChangeZone失敗
			;WITH cteTelebetGameHistMaxSwitchZoneCount AS(
				SELECT coea.AdmissionID,MAX(tgh.SwitchZoneCount) AS MaxSwitchZoneCount
				FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
				LEFT JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON coea.AdmissionID = tgh.AdmissionID
				GROUP BY coea.AdmissionID
			),cteChangeZoneMaxSwitchZoneCount AS(
				SELECT coea.AdmissionID,ISNULL(COUNT(tcz.RowID),0) AS MaxSwitchZoneCount
				FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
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
			FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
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
			FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
			INNER JOIN cteChangeZoneSameZone cczsz ON cczsz.AdmissionID = coea.AdmissionID
		
	
			--5.找出TelebetGameHis裡面SwitchZoneCount錯誤的入場編號
			;WITH cteTelebetGameHis AS(
				SELECT tgh.AdmissionID, tgh.SwitchZoneCount
				FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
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
			FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
			INNER JOIN cteTelebetGameHisAdmissionID ctgha ON ctgha.AdmissionID = coea.AdmissionID

			INSERT INTO #sGenSCMv3TelebetPitTran_NeedGenAdmissionID
			(
			    AdmissionID,
			    SysStatus,
			    IsDiffPitTranAmt,
			    IsDiffPitTranCount
			)
			SELECT coea.AdmissionID,
				   'C',
				   coea.IsDiffPitTranAmt,
				   coea.IsDiffPitTranCount
			FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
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

			INSERT INTO #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID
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
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID ciedtaa ON ciedtaa.AdmissionID = scia.AdmissionID
			LEFT JOIN #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID ciedtca ON ciedtca.AdmissionID = scia.AdmissionID
			WHERE ciedtaa.AdmissionID IS NOT NULL OR 
				  ciedtca.AdmissionID IS NOT NULL

			--4.找出TelebetGameHis最後的SwitchZoneCount和changeZone不一樣的入場編號,因為最後一定要離場MEX,所以最後的SwitchZoneCount一定要和changeZone一樣,否則是ChangeZone失敗
			;WITH cteTelebetGameHistMaxSwitchZoneCount AS(
				SELECT ciea.AdmissionID,MAX(tgh.SwitchZoneCount) AS MaxSwitchZoneCount
				FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
				LEFT JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON ciea.AdmissionID = tgh.AdmissionID
				GROUP BY ciea.AdmissionID
			),cteChangeZoneMaxSwitchZoneCount AS(
				SELECT ciea.AdmissionID,ISNULL(COUNT(tcz.RowID),0) AS MaxSwitchZoneCount
				FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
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
			FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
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
			FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			INNER JOIN cteChangeZoneSameZone cczsz ON cczsz.AdmissionID = ciea.AdmissionID
		
	
			--5.找出TelebetGameHis裡面SwitchZoneCount錯誤的入場編號
			;WITH cteTelebetGameHis AS(
				SELECT tgh.AdmissionID, tgh.SwitchZoneCount
				FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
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
			FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			INNER JOIN cteTelebetGameHisAdmissionID ctgha ON ctgha.AdmissionID = ciea.AdmissionID

			INSERT INTO #sGenSCMv3TelebetPitTran_NeedGenAdmissionID
			(
			    AdmissionID,
			    SysStatus,
			    IsDiffPitTranAmt,
			    IsDiffPitTranCount
			)
			SELECT ciea.AdmissionID,
				   'O',
				   ciea.IsDiffPitTranAmt,
				   ciea.IsDiffPitTranCount
			FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			WHERE (ciea.IsDiffPitTranAmt = 'Y' OR
				   ciea.IsDiffPitTranCount = 'Y') AND
				  ciea.IsChangeZoneFail = 'N' AND 
				  ciea.IsErrTelebetGameHisSwithZoneCount = 'N'
			ORDER BY ciea.AdmissionID

			--用於未離場的,並且金額正確的，來找到SwithZoneCount對應的PitTran
			IF EXISTS(SELECT 1 FROM #sGenSCMv3TelebetPitTran_NeedGenAdmissionID WHERE SysStatus = 'O' AND IsDiffPitTranAmt = 'Y' AND IsDiffPitTranCount = 'N')
			BEGIN
				;WITH cteNeedGenAdmissionID_CheckIn  AS(
					SELECT nga.AdmissionID 
					FROM #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga
					WHERE nga.SysStatus = 'O' AND 
						  nga.IsDiffPitTranAmt = 'Y' AND 
						  nga.IsDiffPitTranCount = 'N'
				),cteTelebetGameHis  AS(
					SELECT tgh.*
					FROM cteNeedGenAdmissionID_CheckIn ci 
					INNER JOIN dbo.TelebetGameHist tgh WITH(NOLOCK) ON tgh.AdmissionID = ci.AdmissionID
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
					SELECT ci.AdmissionID,tcz.SwitchZoneCount,tcs.CompNo,tcs.CageCodeIn
					FROM cteNeedGenAdmissionID_CheckIn ci
					LEFT JOIN cteTelebetGameHisMinTranDateTime ctghmtdt ON ctghmtdt.AdmissionID = ci.AdmissionID
					LEFT JOIN dbo.TelebetChangeZone tcz WITH(NOLOCK) ON tcz.AdmissionID = ci.AdmissionID AND tcz.CrtTimestamp >= ctghmtdt.MinTranDateTime
					INNER JOIN dbo.TelebetCompSet tcs ON tcs.ZoneCD = tcz.FromZoneCD
					GROUP BY ci.AdmissionID,tcz.SwitchZoneCount,tcs.CompNo,tcs.CageCodeIn

					UNION ALL

					--加上最後一次changeZone的記錄
					SELECT ctgh.AdmissionID, ctgh.SwitchZoneCount, ctgh.CompNo, ctgh.CageCodeIn
					FROM cteTelebetGameHisMaxSwithZoneCount ctghmszc
					INNER JOIN cteTelebetGameHis ctgh ON ctgh.AdmissionID = ctghmszc.AdmissionID AND ctgh.SwitchZoneCount = ctghmszc.MaxSwitchZoneCount
					GROUP BY ctgh.AdmissionID, ctgh.SwitchZoneCount, ctgh.CompNo, ctgh.CageCodeIn
	
				),ctePitTranRowNum AS(
					SELECT ROW_NUMBER() OVER(PARTITION BY ci.AdmissionID ORDER BY pt.CrtTimestamp) AS RowNum,ci.AdmissionID, pt.RowID AS PitTranRID, pt.CompNo, pt.CageCodeIn
					FROM cteNeedGenAdmissionID_CheckIn ci 
					INNER JOIN RollsMary.dbo.eRollTran ert WITH(NOLOCK) ON ert.wTelbSessionID = ci.AdmissionID
					INNER JOIN dbo.PitTran pt WITH(NOLOCK) ON pt.RollTranNo = ert.wTranNo
				),cteChangeZoneRowNum AS(
					SELECT ROW_NUMBER() OVER(PARTITION BY cczc.AdmissionID ORDER BY cczc.SwitchZoneCount) AS RowNum,cczc.AdmissionID,cczc.SwitchZoneCount, cczc.CompNo, cczc.CageCodeIn
					FROM cteChangeZoneCompNo cczc
				),cteMappingChangeZoneCountAndPitTran AS(
					SELECT cczrn.AdmissionID,cptrn.PitTranRID,cczrn.SwitchZoneCount
					FROM cteChangeZoneRowNum cczrn
					LEFT JOIN ctePitTranRowNum cptrn ON cptrn.AdmissionID = cczrn.AdmissionID AND cptrn.RowNum = cczrn.RowNum
				)
				INSERT INTO #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran
				(
				    AdmissionID,
				    SwitchZoneCount,
				    PitTranRID
				)
				SELECT cmczcapt.AdmissionID,
					   cmczcapt.SwitchZoneCount,
					   cmczcapt.PitTranRID
				FROM cteMappingChangeZoneCountAndPitTran cmczcapt
				ORDER BY cmczcapt.AdmissionID,cmczcapt.SwitchZoneCount
			END
		END

		-----------------------------------------------------------------------------------------end 未離場的-------------------------------------------------------------------------------------------


		--用臨時表存住TelebetTran
		INSERT INTO #sGenSCMv3TelebetPitTran_TelebetTran
		(
		    RowID,
		    CompNo,
		    CageCodeIn,
		    CageDate,
		    CageShift,
		    PitDate,
		    PitYear,
		    PitMonth,
		    CrtTimestamp,
		    CheckOutDT,
		    AgentCodeIn,
		    CustomerRID,
		    TelbTranVer,
		    AdmissionID,
		    CurrCode,
		    Ratio,
		    IsSCGunner,
		    SysStatus,
		    SysStage,
		    UpdBy,
		    UpdDT,
		    UUID
		)
		SELECT tt.RowID,
		    tt.CompNo,
		    tt.CageCodeIn,
		    tt.CageDate,
		    tt.CageShift,
		    tt.PitDate,
		    tt.PitYear,
		    tt.PitMonth,
		    tt.CrtTimestamp,
		    tt.CheckOutDT,
		    tt.AgentCodeIn,
		    tt.CustomerRID,
		    tt.TelbTranVer,
		    tt.AdmissionID,
		    tt.CurrCode,
		    tt.Ratio,
		    tt.IsSCGunner,
		    tt.SysStatus,
		    tt.SysStage,
		    tt.UpdBy,
		    tt.UpdDT,
		    tt.UUID
		FROM dbo.TelebetTran tt WITH(NOLOCK)
		INNER JOIN #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga ON nga.AdmissionID = tt.AdmissionID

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

		--用臨時表存住TelebetChangeZone
		INSERT INTO #sGenSCMv3TelebetPitTran_TelebetTranDailySettlement
		(
		    AdmissionID,
		    CompNo,
		    CageCodeIn
		)
		SELECT ttds.AdmissionID,
			ttds.CompNo,
			ttds.CageCodeIn
		FROM dbo.TelebetTranDailySettlement ttds WITH(NOLOCK)
		INNER JOIN #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga ON nga.AdmissionID = ttds.AdmissionID

		--用臨時表存住eRollTran
		INSERT INTO #sGenSCMv3TelebetPitTran_eRollTran
		(
		    RowID,
		    wTranNo,
		    wCompNo,
		    wCageCodeIn,
		    wTelbSessionID
		)
		SELECT ert.RowID,
			ert.wTranNo,
			ert.wCompNo,
			ert.wCageCodeIn,
			ert.wTelbSessionID
		FROM RollsMary.dbo.eRollTran ert WITH(NOLOCK)
		INNER JOIN #sGenSCMv3TelebetPitTran_NeedGenAdmissionID nga ON nga.AdmissionID = ert.wTelbSessionID
		WHERE ert.wInDateTime >= @sValidDate


		SELECT @sRecCount = COUNT(*) FROM #sGenSCMv3TelebetPitTran_NeedGenAdmissionID

		WHILE @sRuningIndex <= @sRecCount 
		BEGIN
			SELECT @sAdmissionID = nga.AdmissionID,
				   @sSysStatus = nga.SysStatus,
				   @sIsDiffPitTranAmt = nga.IsDiffPitTranAmt,
				   @sIsDiffPitTranCount = nga.IsDiffPitTranCount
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

			--無效的轉碼卡要刪除,此時無效轉碼卡的定義是：在有效的TelebetChangeZone裡面不存在，並且在TelebetTranDailySettlement也不存在
			IF EXISTS(SELECT 1
					  FROM  #sGenSCMv3TelebetPitTran_eRollTran ert
					  LEFT JOIN #sGenSCMv3TelebetPitTran_ChangeZoneCount czc ON czc.CompNo = ert.wCompNo AND czc.CageCodeIn = ert.wCageCodeIn AND czc.CheckOutDateTime > @sAdmissionIDCheckInDateTime
					  LEFT JOIN #sGenSCMv3TelebetPitTran_TelebetTranDailySettlement ttds ON ttds.AdmissionID = ert.wTelbSessionID AND ttds.CompNo = ert.wCompNo AND ttds.CageCodeIn = ert.wCageCodeIn
					  WHERE ert.wTelbSessionID = @sAdmissionID AND
						    czc.RowNum IS NULL AND
							ttds.CompNo IS NULL)
			BEGIN
				SELECT @sXMLInvalidRollTranStr = (
					SELECT DISTINCT ert.wTranNo AS RollTranNo
					FROM #sGenSCMv3TelebetPitTran_eRollTran ert
					LEFT JOIN #sGenSCMv3TelebetPitTran_ChangeZoneCount czc WITH(NOLOCK) ON czc.CompNo = ert.wCompNo AND czc.CageCodeIn = ert.wCageCodeIn AND czc.CheckOutDateTime > @sAdmissionIDCheckInDateTime
					LEFT JOIN #sGenSCMv3TelebetPitTran_TelebetTranDailySettlement ttds ON ttds.AdmissionID = ert.wTelbSessionID AND ttds.CompNo = ert.wCompNo AND ttds.CageCodeIn = ert.wCageCodeIn
					WHERE ert.wTelbSessionID = @sAdmissionID AND
						czc.RowNum IS NULL AND
						ttds.CompNo IS NULL
					FOR XML RAW('Record'),
					ROOT('DataSet')
				);

				EXEC [util].[DeleteInvalidRollTran] @pXML = @sXMLInvalidRollTranStr,      -- bigint
										@pTestMode = @pTestMode,               -- int
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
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

				SELECT @sAgentCodeIn = tt.AgentCodeIn,
					@sCurrCode = tt.CurrCode, 
					@sShowType = IIF(tt.Ratio = 0, 'E', 'BE'),
					@sCustomerRID = tt.CustomerRID,
					@sTelbTranVer = tt.TelbTranVer,
					@sRatio = tt.Ratio
				FROM #sGenSCMv3TelebetPitTran_TelebetTran tt
				WHERE tt.AdmissionID = @sAdmissionID

				SET @sRollTranNo = NULL

				SELECT @sRollTranNo = ert.wTranNo
				FROM #sGenSCMv3TelebetPitTran_eRollTran ert WITH(NOLOCK)
				WHERE ert.wTelbSessionID = @sAdmissionID AND
					  ert.wCageCodeIn = @sCageCodeIn

				IF ISNULL(@sRollTranNo,'') = ''
				BEGIN
					--轉碼卡不存在，需要先新增轉碼卡

					--取ChipCode
					SELECT @sChipCode = (CASE WHEN @sTelbTranVer = 1 THEN TelebetChipCode ELSE EasyBetChipCode END) 
					FROM dbo.TelebetCompSet 
					WHERE CompNo = @sCompNo AND 
						  CageCodeIn = @sCageCodeIn;

					SELECT @sRefNoOperate = ttpti.RefNo
					FROM dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
					WHERE ttpti.AdmissionID = @sAdmissionID AND
							ttpti.PlayType = 'OPERATE' AND
							ISNULL(ttpti.RefNo,'') <> '' 

					SELECT @sRefNoBPlay = ttpti.RefNo
					FROM dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
					WHERE ttpti.AdmissionID = @sAdmissionID AND
							ttpti.PlayType = 'BPLAY' AND
							ISNULL(ttpti.RefNo,'') <> '' 

					SELECT @sDate = ecs.wDate, @sShift = ecs.wShift
					FROM RollsMary.dbo.eCompShift ecs WITH(NOLOCK)
					WHERE ecs.wCompNo = @sCompNo AND
						  ecs.wCageCodeIn = @sCageCodeIn AND
						  @sCheckInDateTime BETWEEN ecs.wStartDateTime AND ecs.wEndDateTime

					IF @sDate IS NULL --正常不會為NULL
					BEGIN
						SET @sDate = @sCheckInPitDate
					END

					IF @sShift IS NULL --正常不會NULL
					BEGIN
						SET @sShift = '1'
					END

					SELECT @sYear = msp.wYear, @sMonth = msp.wMonth, @sPeriodCodeIn = msp.wPeriodCodeIn
					FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
					WHERE msp.wCompNo = @sCompNo AND
							msp.wCageCodeIn = @sCageCodeIn AND
							(@sDate BETWEEN msp.wStartDate AND msp.wEndDate)


					SET @sFxRate = ISNULL((SELECT TOP 1 wFxRate	FROM RollsMary.dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYear+@sMonth, '', '')), 0)

					SELECT @sCustName = mc.wCustCName,
						   @sCustNickName = mc.wNickName
					FROM RollsMary.dbo.mCustomer mc WITH(NOLOCK)
					WHERE mc.RowID = @sCustomerRID 

					SELECT @sAgentCName = ma.wCName
					FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
					WHERE ma.wAgentCodeIn = @sAgentCodeIn


					TRUNCATE TABLE #sGenSCMv3TelebetPitTran_TmpCardCodeLst
					IF @sRatio = 0
					BEGIN
						INSERT INTO #sGenSCMv3TelebetPitTran_TmpCardCodeLst
						(
							wCardCode,
							wIsNewCode
						)
						EXEC Rollsmary.spq.GetCardCode_EasyBet 
									@pCompNo = @sCompNo, -- int
									@pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
									@pType = '', -- varchar(10)
									@pRefNo = '', -- varchar(20)
									@pCount = 1
					END
					ELSE
					BEGIN
						INSERT INTO #sGenSCMv3TelebetPitTran_TmpCardCodeLst
						(
							wCardCode,
							wIsNewCode
						)
						EXEC Rollsmary.spq.GetCardCode_EasyBet 
									@pCompNo = @sCompNo, -- int
									@pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
									@pType = 'BPLAY', -- varchar(10)
									@pRefNo = '', -- varchar(20)
									@pCount = 1
					END

					SELECT @sCardCode = wCardCode
					FROM #sGenSCMv3TelebetPitTran_TmpCardCodeLst
				 
					EXEC RollsMary.spa.GetRowID @pCompNo = @sCompNo,                    -- int
						  @pTableName = 'eRollTran',                -- varchar(50)
						  @pReturnRID = @sRollTranRID OUTPUT -- bigint

					EXEC RollsMary.spa.GetRowID @pCompNo = @sCompNo,                    -- int
								  @pTableName = 'eRollTranDtl',                -- varchar(50)
								  @pReturnRID = @sRollTranDtlRID OUTPUT -- bigint

					EXEC RollsMary.spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
									  @pTableName = 'eRollTranDtlRatio',                 -- varchar(50)
									  @pRecNum = 5,                     -- bigint
									  @pReturnRID = @sRollTranDtlRatioRID OUTPUT -- bigint

					SET @sRollTranDtlRatioRID -= 4

					INSERT INTO RollsMary.dbo.eRollTran
					(
						RowID,
						wCompNo,
						wCageCodeIn,
						wTranNo,
						wDate,
						wShift,
						wInDateTime,
						wOutDateTime,
						wCounter,
						wRollCount,
						wChipCode,
						wAgentCodeIn,
						wCurrCode,
						wCardCode,
						wRolling,
						wRollingKey,
						wCustWinLoss,
						wStatus,
						wStatus_Place,
						wStatus_SMS,
						wPeriodCodeIn,
						wUpdBy,
						wUpdDt,
						wAgentStaffName,
						wSettleInstantTranNo,
						wIsOperateTran,
						wIsGrpFirst,
						wIsCageFirst,
						wFxRate,
						wIsPotentialAgent,
						wPotentialFollowUpBy,
						wPotentialFollowUpDt,
						wTableType,
						wRefNoOperate,
						wRefNoForeign,
						wRefNoBPlay,
						wShowType,
						wTelbSessionID,
						wCustType,
						wPlayType,
						wIsSCGunner,
						wPointSettleType,
						wTableCheckOutAmt,
						wTips,
						wWinLoss,
						wGuid,
						wArchive,
						wIsSkipNation,
						wSettleCurrCode
					)
					VALUES (
						@sRollTranRID,
						@sCompNo,
						@sCageCodeIn,
						CAST(@sRollTranRID AS VARCHAR(14)),
						@sDate,
						@sShift,
						@sCheckInDateTime,
						@sAdmissionIDCheckOutDateTime,--離場時間用整個入場編號的離場時間
						'1',
						'0',
						@sChipCode, --ChipCode從TelebetCompSet取
						@sAgentCodeIn,
						@sCurrCode,
						@sCardCode,
						0.0000,
						0.0000,
						NULL,
						'C',
						'C',
						'C',
						@sPeriodCodeIn,
						@sUpdBy,
						@sNow,
						@sAgentCName,
						NULL,
						'N',
						'N',
						'N',
						1.000000,
						'N',
						NULL,
						NULL,
						'',
						ISNULL(@sRefNoOperate,''),
						'',
						ISNULL(@sRefNoBPlay,''),
						@sShowType,
						@sAdmissionID,
						'N',
						'TEL',
						'Y',
						'',
						0.0000,
						0.0000,
						0.0000,
						'',
						'N',
						'N',
						@sCurrCode
						)

					INSERT INTO RollsMary.dbo.eRollTranDtl
					(
						RowID,
						wCompNo,
						wCageCodeIn,
						wTranNo,
						wSeqNo,
						wDate,
						wShift,
						wPeriodCodeIn,
						wRollDateTime,
						wCashType,
						wRolling,
						wDailyBal,
						wMthBal,
						wRemark,
						wSetType,
						wUpdBy,
						wUpdDt,
						wPrtPage,
						wPrtRow,
						wRollTranBal,
						wIOURefNo,
						wSettleInstantTranNo,
						wYear,
						wMonth,
						wAgentCodeIn,
						wCageDailyBal,
						wCageMthBal,
						wCurrCode,
						wFxRate,
						wIsMthInterestRoll,
						wIsLocalCapital,
						wAuthBy,
						wFxRateChip,
						wRollingHKD,
						wTelbSessionID,
						wRollSource,
						wGuid,
						wArchive,
						wSettleCurrCode,
						wSettleInstantRefNo
					)
					VALUES (
						@sRollTranDtlRID,
						@sCompNo,
						@sCageCodeIn,
						CAST(@sRollTranRID AS VARCHAR(14)),
						1,
						@sDate,
						@sShift,
						@sPeriodCodeIn,
						@sCheckInDateTime,
						'N',
						0,
						0,
						0,
						N'E城出碼電投確認自動生成',
						'KEY',
						@sUpdBy,
						@sNow,
						0,
						0,
						0,
						'',
						'',
						@sYear,
						@sMonth,
						@sAgentCodeIn,
						0,
						0,
						@sCurrCode,
						@sFxRate,
						'N',
						'N',
						NULL,
						1.000000,
						0,
						'',
						'',
						'',
						'N',
						@sCurrCode,
						''
						)

					INSERT INTO RollsMary.dbo.eRollTranDtlRatio
					(
						RowID,
						wReferRID,
						wRollTypeCode,
						wRollInput,
						wRollRatio,
						wRatio,
						wUpdBy,
						wUpdDt,
						wArchive
					)
					VALUES
					(   @sRollTranDtlRatioRID,             -- RowID - bigint
						@sRollTranDtlRID,             -- wReferRID - bigint
						'C',            -- wRollTypeCode - varchar(5)
						0,          -- wRollInput - numeric(18, 4)
						0,          -- wRollRatio - numeric(18, 4)
						0,          -- wRatio - numeric(18, 4)
						@sUpdBy,             -- wUpdBy - bigint
						@sNow, -- wUpdDt - datetime2(7)
						''             -- wArchive - varchar(1)
						),
					(   @sRollTranDtlRatioRID + 1,             -- RowID - bigint
						@sRollTranDtlRID,             -- wReferRID - bigint
						'CI',            -- wRollTypeCode - varchar(5)
						0,          -- wRollInput - numeric(18, 4)
						0,          -- wRollRatio - numeric(18, 4)
						0,          -- wRatio - numeric(18, 4)
						@sUpdBy,             -- wUpdBy - bigint
						@sNow, -- wUpdDt - datetime2(7)
						''             -- wArchive - varchar(1)
						),
					(   @sRollTranDtlRatioRID + 2,             -- RowID - bigint
						@sRollTranDtlRID,             -- wReferRID - bigint
						'I',            -- wRollTypeCode - varchar(5)
						0,          -- wRollInput - numeric(18, 4)
						0,          -- wRollRatio - numeric(18, 4)
						0,          -- wRatio - numeric(18, 4)
						@sUpdBy,             -- wUpdBy - bigint
						@sNow, -- wUpdDt - datetime2(7)
						''             -- wArchive - varchar(1)
						),
					(   @sRollTranDtlRatioRID + 3,             -- RowID - bigint
						@sRollTranDtlRID,             -- wReferRID - bigint
						'MI',            -- wRollTypeCode - varchar(5)
						0,          -- wRollInput - numeric(18, 4)
						0,          -- wRollRatio - numeric(18, 4)
						0,          -- wRatio - numeric(18, 4)
						@sUpdBy,             -- wUpdBy - bigint
						@sNow, -- wUpdDt - datetime2(7)
						''             -- wArchive - varchar(1)
						),
					(   @sRollTranDtlRatioRID + 4,             -- RowID - bigint
						@sRollTranDtlRID,             -- wReferRID - bigint
						'S',            -- wRollTypeCode - varchar(5)
						0,          -- wRollInput - numeric(18, 4)
						0,          -- wRollRatio - numeric(18, 4)
						0,          -- wRatio - numeric(18, 4)
						@sUpdBy,             -- wUpdBy - bigint
						@sNow, -- wUpdDt - datetime2(7)
						''             -- wArchive - varchar(1)
						)

					--新增轉碼卡的時候,如果有B數單，需要Insert到eRollTranDtlBPlay
					IF ISNULL(@sRefNoBPlay,'') <> ''
					BEGIN
						INSERT INTO Rollsmary.dbo.eRollTranDtlBPlay
						(
							wTranNo,
							wReferRID,
							wBPlayTranRefNo,
							wBPlayTranDtlRID,
							wUpdBy,
							wUpdDt,
							wArchive
						)
						SELECT CAST(@sRollTranRID AS VARCHAR(14)),
							   @sRollTranDtlRID,
							   ebpt.wRefNo,
							   ebptd.RowID,
							   @sUpdBy,
							   @sNow,
							   'N'
						FROM Rollsmary.dbo.eBPlayTran ebpt
						INNER JOIN Rollsmary.dbo.eBPlayTranDtl ebptd ON ebptd.wBPlayTranRID = ebpt.RowID
						WHERE ebpt.wRefNo = @sRefNoBPlay
					END

					SET @sRollTranNo = CAST(@sRollTranRID AS VARCHAR(14))
				END

				SET @sPitTranRid = 0
				--未離場的最好暫時不刪PitTran
				IF @sSysStatus = 'O' AND @sIsDiffPitTranAmt = 'Y' AND  @sIsDiffPitTranCount = 'N'
				BEGIN
					SELECT @sPitTranRid = mczcapt.PitTranRID
					FROM #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran mczcapt
					WHERE mczcapt.AdmissionID = @sAdmissionID AND
							mczcapt.SwitchZoneCount = @sSwitchZoneCount

					IF ISNULL(@sPitTranRid,0) = 0
					BEGIN
						SET @pErrCode = 3001;
						SET @pErrMsg = N'未離場,金額不正確的PitTranRid Mapping SwithZoneCount有問題'
						RAISERROR (@pErrMsg, 16, 1);
					END
					

					TRUNCATE TABLE #sGenSCMv3TelebetPitTran_DeletePitTran

					INSERT INTO #sGenSCMv3TelebetPitTran_DeletePitTran
					(
						PitTranRID
					)
					SELECT @sPitTranRid

					--刪除PitTranCapital
					DELETE ptc
					FROM #sGenSCMv3TelebetPitTran_DeletePitTran dpt
					INNER JOIN dbo.PitTranCapital ptc ON ptc.PitTranRID = dpt.PitTranRID

					--刪除PitTranRoll
					DELETE ptr
					FROM #sGenSCMv3TelebetPitTran_DeletePitTran dpt
					INNER JOIN dbo.PitTranRoll ptr ON ptr.PitTranRID = dpt.PitTranRID
				END
				ELSE
				BEGIN
					--已經存在的PitTranRID要刪除，重新生成
					IF EXISTS( SELECT 1 
							   FROM dbo.PitTran pt 
							   LEFT JOIN #sGenSCMv3TelebetPitTran_GenPitTran gpt ON gpt.PitTranRID = pt.RowID
							   WHERE pt.RollTranNo = @sRollTranNo AND 
									 gpt.PitTranRID IS NULL)
					BEGIN
						TRUNCATE TABLE #sGenSCMv3TelebetPitTran_DeletePitTran

						INSERT INTO #sGenSCMv3TelebetPitTran_DeletePitTran
						(
							PitTranRID
						)
						SELECT pt.RowID
						FROM dbo.PitTran pt 
						LEFT JOIN #sGenSCMv3TelebetPitTran_GenPitTran gpt ON gpt.PitTranRID = pt.RowID
						WHERE pt.RollTranNo = @sRollTranNo AND 
								gpt.PitTranRID IS NULL
						GROUP BY pt.RowID

						--刪除PitTranCapital
						DELETE ptc
						FROM #sGenSCMv3TelebetPitTran_DeletePitTran dpt
						INNER JOIN dbo.PitTranCapital ptc ON ptc.PitTranRID = dpt.PitTranRID

						--刪除PitTranRoll
						DELETE ptr
						FROM #sGenSCMv3TelebetPitTran_DeletePitTran dpt
						INNER JOIN dbo.PitTranRoll ptr ON ptr.PitTranRID = dpt.PitTranRID

						--刪除PitTranCust
						DELETE ptc
						FROM #sGenSCMv3TelebetPitTran_DeletePitTran dpt
						INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID = dpt.PitTranRID

						--刪除PitTranSeat
						DELETE pts
						FROM #sGenSCMv3TelebetPitTran_DeletePitTran dpt
						INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID = dpt.PitTranRID

						--刪除PitTran
						DELETE pt
						FROM #sGenSCMv3TelebetPitTran_DeletePitTran dpt
						INNER JOIN dbo.PitTran pt ON pt.RowID = dpt.PitTranRID

						INSERT INTO #sGenSCMv3TelebetPitTran_AllDeletePitTran
						(
							PitTranRID
						)
						SELECT dpt.PitTranRID
						FROM #sGenSCMv3TelebetPitTran_DeletePitTran dpt
					END

				END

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
					SELECT 0 AS PitTranRID,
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
					SELECT 0 AS PitTranRID,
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
					SELECT 0 AS PitTranRID,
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
				SELECT 0,
						cacc.PitDate,
						'CAPITAL',
						'',
						cacc.Amt,
						cacc.AmtType,
						'Y'
				FROM cteTelebetPitTran_CurrAddCapitalAmt cacc
				ORDER BY cacc.TempIndex

				--補返本金備註
				IF ISNULL(@sPitTranRid,0) > 0
				BEGIN
					SELECT @sXMLCapitalStr = (
						SELECT  0 AS RowID, 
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
								'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
								@sCheckInDateTime AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
								'I' AS RecordState
						FROM #sGenSCMv3TelebetPitTran_PitTranCapital ptc
						FOR XML RAW('Record'),
						ROOT('DataSet')
					);

					SET @sPitTranRollPitDate = IIF(@sPitTranRecStatus ='T',@sCheckInPitDate,@sCurDate)

					EXEC spa.SetPitTranCapital_ByReferID @pXMLCapital = @sXMLCapitalStr,          -- xml
															@pInputType = 'SCM',             -- varchar(10)
															@pMacAddress = '',            -- varchar(100)
															@pPitTranRID = @sPitTranRid,  -- 
															@pRolling = 0,             -- numeric(18, 4)
															@pWinLoss = 0,             -- numeric(18, 4)
															@pRollPitDate = @sPitTranRollPitDate, --這個時候轉碼數和上下數為0,先用離場日期來生成PitTranRoll
															@pUpdBy = @sUpdBy,
															@pMainCompNo = @sMainCompNo,             -- int
															@pTestMode = @pTestMode,               -- int
															@pErrCode = @pErrCode OUTPUT, -- int
															@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END
				ELSE
				BEGIN
					SET @sXMLStr = (
					SELECT 0 AS RowID,  -- bigint
							@sCompNo AS CompNo, -- int =eCustWinLossTran.wCompNo
							@sCageCodeIn AS CageCodeIn, -- varchar =eCustWinLossTran.wCageCodeIn
							@sCheckInPitDate AS PitDate,--要改爲從PitShift取  =eCustWinLossTran.wDate
							@sCheckInDateTime AS CheckInDT, -- =eCustWinLossTran.wStartTime
							@sCheckOutDateTime AS CheckOutDT, -- = eCustWinLossTran.wEndTime
							@sAgentCodeIn AS AgentCodeIn, -- =eCustWinLossTran.wAgentCodeIn 
							'NONE' AS PitAuthType,-- 2019-03-11 OP#24352 不需要操作人，操作人全部空白就可以了
							'AGENT' AS AgentType, 
							'' AS MDAgentType, -- =eCustWinLossTran.wMDAgentType
							@sRollTranNo AS RollTranNo,
							ISNULL(@sAgentCName,'') AS AgentStaffName,  -- =eCustWinLossTran.wAgentStaffName
							@sCurrCode AS CurrCode, -- eCustWinLossTran.wCurrCode
							@sChipCode AS ChipCode, --ChipCode從TelebetCompSet取
							'TEL_RM' AS PlayType, -- =eCustWinLossTran.wPlayType
							@sFxRate AS FxRate,-- =eCustWinLossTran.wFxRate
							IIF(ISNULL(@sRefNoOperate,'') <> '','OP','') AS OperateType, -- =eCustWinLossTran.wOperateType
							'' AS RouteUsrID, --=eCustWinLossTran.wRouteUsrID
							'' AS Remark, -- =eCustWinLossTran.wRemark
							'' AS SMSRemark,-- =eCustWinLossTran.wSMSRemark
							@sAdmissionID AS AdmissionID,
							'' AS MacAddress,
							@sPitTranRecStatus AS RecStatus, --P/A/T,最後一次，如果電投未離場，那場面也要未離場，否則為離場
							'SCM' AS InputType,
							0 AS TableRID,-- =eCustWinLossTran.wTableCodeIn, 
							'' AS SeatType, -- =eCustWinLossTran.wSeatType
							'N' AS OccupiedTable,-- =eCustWinLossTran.wOccupiedTable
							0 AS SeatID, -- eCustWinLossDtl.wSeatID
							'N' AS IsTableUp,--eCustWinLossTran.wIsGambleTableUp
							0 AS TableUpAmt,--eCustWinLossTran.wGambleTableUpAmt
							0 AS FollowBy, --PitTran 不需要操作人，操作人全部空白就可以了
							0 AS TableAmt,
							0 AS TmpTableAmt,
							'N' AS IsSendSMS,
							0 AS Rolling,--eCustWinLossTran.wRollingAmt，
							0 AS WinLoss, --eCustWinLossTran.wWinLoss
							@sUpdBy AS UpdBy,
							@sNow AS UpdDT
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

					SELECT @sXMLCustStr = (
						SELECT  0 AS RowID,
								0 AS PitTranRID,
								'TELBCUST' AS CustType,
								@sCustomerRID AS ReferRID,--TELBCUST對應的ReferRID爲
								ISNULL(@sCustName,'') AS CustName, 
								ISNULL(@sCustNickName,'') AS NickName,
								@sUpdBy AS UpdBy,
								@sNow AS UpdDT, 
								'I' AS RecordState
						FOR XML RAW('Record'),
						ROOT('DataSet')
					);

					SELECT @sXMLCapitalStr = (
						SELECT  0 AS RowID, 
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
								'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
								@sCheckInDateTime AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
								'I' AS RecordState
						FROM #sGenSCMv3TelebetPitTran_PitTranCapital ptc
						FOR XML RAW('Record'),
						ROOT('DataSet')
					);

					--Customer不用Param in
					SELECT @sXMLCustomerStr = N'<DataSet></DataSet>';

					--客人喜好不用Param in
					SELECT @sXMLPreferenceStr = N'<DataSet></DataSet>';

					--Agnet 不用Param In
					SELECT @sXMLAgentStr = N'<DataSet></DataSet>';

					EXEC spa.SetPit @pXML = @sXMLStr,                 -- xml
									@pXMLCust = @sXMLCustStr,             -- xml
									@pXMLCapital = @sXMLCapitalStr,          -- xml
									@pXMLCustomer = @sXMLCustomerStr,         -- xml
									@pXMLPreference = @sXMLPreferenceStr,       -- xml
									@pXMLAgent = @sXMLAgentStr,            -- xml
									@pIsBlackList = 'N',
									@pAuthBy = 0,
									@pMainCompNo = @sMainCompNo,             -- int
									@pTestMode = @pTestMode,               -- int
									@pErrCode = @pErrCode OUTPUT, -- int
									@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END

					--因為EXEC spa.SetPit的Return會報error:(8164) An INSERT EXEC statement cannot be nested.
					SELECT TOP 1 @sPitTranRid = pt.RowID
					FROM dbo.PitTran pt
					WHERE pt.RollTranNo = @sRollTranNo
					ORDER BY pt.CrtTimestamp DESC
				END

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

					SELECT @sXMLPitTranCapitalLeaveStr = (
						SELECT  0 AS RowID, 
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
								'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
								@sCheckOutDateTime AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
								'I' AS RecordState
						FROM #sGenSCMv3TelebetPitTran_PitTranCapitalLeave ptcl
						FOR XML RAW('Record'),
						ROOT('DataSet')
					);

					--轉碼數取總數
					SELECT @sRollingAmt = ISNULL(SUM(-1 * tgh.NNChipAmt), 0)
					FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
					WHERE tgh.AdmissionID = @sAdmissionID AND 
							tgh.SwitchZoneCount = @sSwitchZoneCount AND
							tgh.RecStatus = 'A' AND
							tgh.TranTypeCd IN ('BH')  AND tgh.BetResult = 'L'
					
					--上下數取離場當日的，後面的code會補回截更的每日上下數
					SELECT	@sWinLossAmt = ISNULL(SUM(tgh.WinlossAmt),0)
					FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
					WHERE tgh.AdmissionID = @sAdmissionID AND 
							tgh.SwitchZoneCount = @sSwitchZoneCount AND
							tgh.PitDate = @sCheckOutPitDate AND 
							tgh.RecStatus = 'A' AND
							tgh.TranTypeCd IN ('BH') ;

					--update 離場備註,轉碼數,輸贏數
					EXEC spa.SetPitTranCapital_ByReferID @pXMLCapital = @sXMLPitTranCapitalLeaveStr,          -- xml
															@pInputType = 'SCM',             -- varchar(10)
															@pMacAddress = '',            -- varchar(100)
															@pPitTranRID = @sPitTranRid,  -- 
															@pRolling = @sRollingAmt,             -- numeric(18, 4)
															@pWinLoss = @sWinLossAmt,             -- numeric(18, 4)
															@pRollPitDate = @sCheckOutPitDate, -- 以防個客輸哂錢, PitTranRoll的PitDate沒時間問題，要單獨入
															@pUpdBy = @sUpdBy,
															@pMainCompNo = @sMainCompNo,             -- int
															@pTestMode = @pTestMode,               -- int
															@pErrCode = @pErrCode OUTPUT, -- int
															@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END

				--清空每個截更日期的Temp table
				TRUNCATE TABLE #sGenSCMv3TelebetPitTran_ShiftCutPitDate
				SET @sTempShiftCutDate = @sCheckInPitDate
				SET @sPitTranRollPitDate = IIF(@sPitTranRecStatus ='T',@sCheckOutPitDate,@sCurDate)

				WHILE @sTempShiftCutDate < @sPitTranRollPitDate
				BEGIN
					--獲取所有截更日期
					INSERT INTO #sGenSCMv3TelebetPitTran_ShiftCutPitDate
					(
						PitDate
					)
					VALUES
					(@sTempShiftCutDate
						)

					SET @sTempShiftCutDate = DATEADD(DAY,1,@sTempShiftCutDate)
				END

				--清空補回每日截更上下數的temp table
				TRUNCATE TABLE #sGenSCMv3TelebetPitTran_ShiftCutPitTranRoll

				--補回截更前的上下數
				SET @sUUID = RollsMary.dbo.fnGetGuid(@sCompNo,'PIT')
				;WITH cteTelebetGameHisWinLoss AS(
					SELECT tgh.PitDate,ISNULL(SUM(tgh.WinlossAmt),0) AS WinlossAmt
					FROM #sGenSCMv3TelebetPitTran_TelebetGameHist tgh
					WHERE tgh.AdmissionID = @sAdmissionID AND
							tgh.SwitchZoneCount = @sSwitchZoneCount AND
							tgh.PitDate < @sPitTranRollPitDate AND 
							tgh.RecStatus = 'A' AND
							tgh.TranTypeCd IN ('BH') 
					GROUP BY tgh.PitDate
				),cteLastShiftCutPitDate AS( --因為最後一次截更的RecStatus = 'A'
					SELECT MAX(scpd.PitDate) AS PitDate
					FROM #sGenSCMv3TelebetPitTran_ShiftCutPitDate scpd
				)
				INSERT INTO #sGenSCMv3TelebetPitTran_ShiftCutPitTranRoll
				(
					RowID,
					PitTranRID,
					PitDate,
					Rolling,
					WinLoss,
					TableAmt,
					UUID,
					RecStatus,
					IsShiftSum,
					UpdBy,
					UpdDT,
					RecordState
				)
				SELECT 0,
						@sPitTranRid,
						scpd.PitDate,
						0,
						ISNULL(ctghw.WinlossAmt,0),
						0,
						@sUUID,
						IIF(scpd.PitDate = clscpd.PitDate,'A','T'),
						'Y',
						@sUpdBy,
						@sNow,
						'I'
				FROM #sGenSCMv3TelebetPitTran_ShiftCutPitDate scpd
				LEFT JOIN cteTelebetGameHisWinLoss ctghw ON ctghw.PitDate = scpd.PitDate
				INNER JOIN cteLastShiftCutPitDate clscpd ON 1 = 1
				ORDER BY scpd.PitDate

				SELECT @sXMLPitTranRollStr = (
					SELECT  scptr.RowID,
							scptr.PitTranRID,
							scptr.PitDate,
							scptr.Rolling,
							scptr.WinLoss,
							scptr.TableAmt,
							scptr.UUID,
							scptr.RecStatus,
							scptr.IsShiftSum,
							scptr.UpdBy,
							scptr.UpdDT,
							scptr.RecordState
					FROM #sGenSCMv3TelebetPitTran_ShiftCutPitTranRoll scptr
					FOR XML RAW('Record'),
					ROOT('DataSet')
				);

				IF EXISTS(SELECT 1 from #sGenSCMv3TelebetPitTran_ShiftCutPitTranRoll)
				BEGIN
					EXEC spa.SetPitTranRoll @pXML = @sXMLPitTranRollStr,                 -- xml
											@pMainCompNo = @sMainCompNo,             -- int
											@pTestMode = @pTestMode,               -- int
											@pNonceToken = '',            -- varchar(64)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END

				--記錄下已經新增的PitTranRID，下次就不會刪除了
				INSERT INTO #sGenSCMv3TelebetPitTran_GenPitTran
				(
					RollTranNo,
					PitTranRID
				)
				SELECT @sRollTranNo, @sPitTranRid


				SET @sChangeZone_RuningIndex = @sChangeZone_RuningIndex + 1;

			END
		
			SET @sRuningIndex = @sRuningIndex + 1;
		END
		
		SELECT 'PitTran',pt.*
		FROM #sGenSCMv3TelebetPitTran_GenPitTran gpt
		INNER JOIN dbo.PitTran pt ON pt.RowID = gpt.PitTranRID
		    
		SELECT 'PitTranCapital',ptc.*
		FROM #sGenSCMv3TelebetPitTran_GenPitTran gpt
		INNER JOIN dbo.PitTranCapital ptc ON ptc.PitTranRID = gpt.PitTranRID

		SELECT 'PitTranRoll',ptr.*
		FROM #sGenSCMv3TelebetPitTran_GenPitTran gpt
		INNER JOIN dbo.PitTranRoll ptr ON ptr.PitTranRID = gpt.PitTranRID

		SELECT 'DeletePitTran',adpt.*
		FROM #sGenSCMv3TelebetPitTran_AllDeletePitTran adpt

		IF EXISTS(SELECT 1 FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID WHERE IsChangeZoneFail = 'Y')
		BEGIN
			SELECT 'CheckOut_IsChangeZoneFail' AS HasError,coea.AdmissionID
			FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
			WHERE coea.IsChangeZoneFail = 'Y'
		END

		IF EXISTS(SELECT 1 FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID WHERE IsErrTelebetGameHisSwithZoneCount = 'Y')
		BEGIN
			SELECT 'CheckOut_IsErrTelebetGameHisSwithZoneCount' AS HasError,coea.AdmissionID
			FROM #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID coea
			WHERE coea.IsErrTelebetGameHisSwithZoneCount = 'Y'
		END

		IF EXISTS(SELECT 1 FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID WHERE IsChangeZoneFail = 'Y')
		BEGIN
			SELECT 'CheckIn_IsChangeZoneFail' AS HasError,ciea.AdmissionID
			FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			WHERE ciea.IsChangeZoneFail = 'Y'
		END

		IF EXISTS(SELECT 1 FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID WHERE IsErrTelebetGameHisSwithZoneCount = 'Y')
		BEGIN
			SELECT 'CheckIn_IsErrTelebetGameHisSwithZoneCount' AS HasError,ciea.AdmissionID
			FROM #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID ciea
			WHERE ciea.IsErrTelebetGameHisSwithZoneCount = 'Y'
		END

		SELECT 'ChangeZoneNotMappingTelebetGameHis' AS HasError,nmtgh.AdmissionID
		FROM #sGenSCMv3TelebetPitTran_ChangeZoneNotMappingTelebetGameHis nmtgh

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
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckOutErrorAdmissionID
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranAmtAdmissionID
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckOutErrorDiffTranCountAdmissionID
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_CheckInAdmissionID') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_CheckInAdmissionID
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckInErrorAdmissionID
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranAmtAdmissionID
	IF OBJECT_ID('tempdb..#sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID') IS NOT NULL
		DROP TABLE #sRecalSCMv3TelebetPitTran_CheckInErrorDiffTranCountAdmissionID
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_NeedGenAdmissionID') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_NeedGenAdmissionID
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_MappingChangeZoneCountAndPitTran
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_ChangeZoneCount') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_ChangeZoneCount
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_LastTelebetGameHisAmt
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_CutCurTelebetGameHisAmt
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TmpCardCodeLst') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TmpCardCodeLst
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_GenPitTran') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_GenPitTran
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_DeletePitTran') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_DeletePitTran
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_AllDeletePitTran') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_AllDeletePitTran
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_PitTranCapital') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_PitTranCapital
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_PitTranCapitalLeave') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_PitTranCapitalLeave
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_ShiftCutPitTranRoll') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_ShiftCutPitTranRoll
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_ShiftCutPitDate') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_ShiftCutPitDate
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_ChangeZoneNotMappingTelebetGameHis') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_ChangeZoneNotMappingTelebetGameHis
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TelebetTran') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TelebetTran
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TelebetTranDtl') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TelebetTranDtl
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TelebetGameHist') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TelebetGameHist
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TelebetChangeZone') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TelebetChangeZone
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_TelebetTranDailySettlement') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_TelebetTranDailySettlement
	IF OBJECT_ID('tempdb..#sGenSCMv3TelebetPitTran_eRollTran') IS NOT NULL
		DROP TABLE #sGenSCMv3TelebetPitTran_eRollTran

		
END
GO
