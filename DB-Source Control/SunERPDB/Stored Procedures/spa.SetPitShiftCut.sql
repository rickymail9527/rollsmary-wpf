SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitShiftCut]
/*
版面：場面截更
Remark:2019-03-28 增加電投&好E投場面截更的Queue(SCMV3_ACTIONSHIFTCUT_PROCESS)處理，生成轉碼卡，場面數等
(要電投的場館 SELECT tcs.CompNo FROM SUNERP.dbo.TelebetCompSet tcs )

2019-03-31 更新  
Call SCM截更的Queue PitDate日期要減1(telb.SCMv3_ActionShiftCutProcess ) 因爲是TelebetTran是截前一天的場面數 e.g.4月1日

pYearMth先不傳, 下個月才處理

2019-05-30  因爲到了月底,用截更的@pPitDate跟前一日的月份對比,如果不同傳上一個月的月份 
(好E投 如果跳了帳房月份的話, 需要做TelebetTranSettle, eg. 201904 跳 201905)


DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetPitShiftCut @pCompNo = 34,                    -- int
                        @pCageCodeIn = '1000000001',               -- varchar(14)
                        @pPitDate = '2019-04-29',        -- date
                        @pUpdBy = 0,                     -- bigint
                        @pEndDT = '2019-04-29 10:07:44', -- datetime2(7)
                        @pTestMode = 0,                  -- int
                        @pErrCode = @pErrCode OUTPUT,    -- int
                        @pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)
	SELECT @pErrMsg AS errorMsg
*/
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pPitDate		DATE,
	@pUpdBy			BIGINT,
	@pEndDT			DATETIME2(7) = NULL,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	CREATE TABLE #sTmpShiftList (
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		PitDate				DATE,
		StartDT				DATETIME2(7), 
		EndDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
	)

	CREATE TABLE #sShiftList (
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		PitDate				DATE,
		StartDT				DATETIME2(7), 
		EndDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	)

	CREATE TABLE #sNonShiftCutTableList (
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		TableRID			BIGINT
	)
		
	CREATE TABLE #sPitTranRoll (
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

	CREATE TABLE #sCurrPitTran (		
		PitTranRID		BIGINT
	)

	CREATE TABLE #sNextShiftPitTran (		
		PitTranRID		BIGINT
	)

	CREATE TABLE #sSetPitShiftCut_TelebetUpdatePitTranRollWinLoss(
		PitTranRID		BIGINT, 
		PitDate			DATE, 
		AdmissionID     BIGINT
	)

	CREATE TABLE #sSetPitShiftCut_SCMv3ActionShiftCutProcess (		
		AdmissionID		BIGINT
	)

	DECLARE	
		@sShift					XML,
		@sRoll					XML,
		@sNow					DATETIME2(7),
		@sCurEndDate			DATETIME2(7) = dbo.fnShiftCurrEndDT(),
		@sCurrPitDate			DATE,
		@sLastDiffYearMth		VARCHAR(6) = '',--2019-05-30  因爲到了月底,用截更的@pPitDate跟前一日的月份對比,如果不同傳上一個月的月份 
		@sBeginTranCount		INT = 0,
		@sLoopStart				INT = 1,
		@sTableRID				BIGINT,
		@sUUID					VARCHAR(30)	,
		@sOrgCount				INT = 0,
		@sCount					INT = 0

	DECLARE @sSCMv3ShiftCutPitDate DATE; --2019-03-31 截前一日的好E投或電投數，所以要拿@pPitDate減1

	SET @sSCMv3ShiftCutPitDate = DATEADD(DAY,-1, @pPitDate);--前一日

	--2019-05-30 用截更的@pPitDate跟前一日的月份對比,如果不同傳上一個月的月份
	IF  CONVERT(VARCHAR(6),@pPitDate,112) <> CONVERT(VARCHAR(6),@sSCMv3ShiftCutPitDate,112)
	BEGIN
		SET @sLastDiffYearMth = CONVERT(VARCHAR(6),@sSCMv3ShiftCutPitDate,112);
	END

	SET @sUUID = RollsMary.dbo.fnGetGuid(@pCompNo,'PIT')
    
	SET @sBeginTranCount = @@trancount;	
	SELECT @sCurrPitDate = ps.PitDate FROM dbo.PitShift ps WHERE ps.EndDT = @sCurEndDate AND ps.CompNo = @pCompNo AND ps.CageCodeIn = @pCageCodeIn

	-- 唔用Client DateTime
	--IF @pEndDT IS NULL BEGIN
	--	SET @pEndDT = @sNow
	--END

	
	IF (SELECT COUNT(ps.PitDate) FROM dbo.PitShift ps WHERE ps.EndDT = @sCurEndDate AND ps.CompNo = @pCompNo AND ps.CageCodeIn = @pCageCodeIn AND ps.PitDate = @pPitDate) > 0
	BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = N'不能重覆截更'
		RAISERROR (@pErrMsg, 16, 1);
	END

	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		INSERT INTO #sTmpShiftList
		(
			CompNo,
			CageCodeIn,
			PitDate,
			StartDT,
			EndDT,
			UpdBy,
			UpdDT
		)
		SELECT 
			ps.CompNo,
			ps.CageCodeIn,
			ps.PitDate,
			ps.StartDT,
			ps.EndDT,
			ps.UpdBy,
			ps.UpdDT 
		FROM dbo.PitShift ps
		WHERE 
			ps.CompNo = @pCompNo
			AND ps.CageCodeIn = @pCageCodeIn
			AND ps.EndDT = @sCurEndDate

		-- 用DB時間
		SET @sNow = dbo.fnUTC8Now()
		SET @pEndDT = @sNow
		SET @sNow = DATEADD(MICROSECOND, 1, @pEndDT)

		-- End Shift
		INSERT INTO #sShiftList
		(
			CompNo,
			CageCodeIn,
			PitDate,			
			StartDT,
			EndDT,
			UpdBy,
			UpdDT,
			RecordState
		)
		SELECT 
			stsl.CompNo,
			stsl.CageCodeIn,
			stsl.PitDate,
			stsl.StartDT,
			@pEndDT AS EndDT,
			@pUpdBy AS UpdBy,
			@sNow AS UpdDT,
			'U' AS RecordState
		FROM #sTmpShiftList stsl


		-- New Shift
		INSERT INTO #sShiftList
		(
			CompNo,
			CageCodeIn,
			PitDate,			
			StartDT,
			EndDT,
			UpdBy,
			UpdDT,
			RecordState
		)
		SELECT 
			stsl.CompNo,
			stsl.CageCodeIn,
			@pPitDate,
			@sNow AS StartDT,
			@sCurEndDate AS EndDT,
			@pUpdBy AS UpdBy,
			@sNow AS UpdDT,
			'I' AS RecordState
		FROM #sTmpShiftList stsl
				
		SET @sShift = ''
		SELECT @sShift = (
			SELECT 
				sl.CompNo,
				sl.CageCodeIn,
				sl.PitDate,
				sl.StartDT,
				sl.EndDT,
				sl.UpdBy,
				sl.UpdDT,
				'N' AS IsShiftSumPeriod,
				sl.RecordState
			FROM #sShiftList sl
			FOR XML RAW('Record'),
			ROOT('DataSet')
			);


		EXEC spa.SetPitShift @sShift, @pCompNo, @pTestMode, '', @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END
		-- Get CurrPittran
		INSERT INTO #sCurrPitTran
		(		    
		    PitTranRID
		)
		SELECT 
			pt.RowID
		FROM dbo.PitTran pt
		WHERE 
			pt.RecStatus = 'A'	-- 在場			
			AND pt.PitDate <= @pPitDate
			AND pt.CompNo = @pCompNo
			AND pt.CageCodeIn = @pCageCodeIn

		-- 下更離場
		INSERT INTO #sNextShiftPitTran
		(
		    PitTranRID
		)
		SELECT 
			pt.RowID
		FROM dbo.PitTran pt
		WHERE 
			pt.RecStatus = 'T'
			AND pt.IsNextShiftCheckOut = 'Y'
			AND pt.CheckOutPitDate = @pPitDate
			AND pt.CompNo = @pCompNo
			AND pt.CageCodeIn = @pCageCodeIn
			

		-- Add PitTranRoll IsShuftSum = 'Y'
		INSERT INTO #sPitTranRoll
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
		SELECT 
			ptr.RowID,
            scpt.PitTranRID,
            ptr.PitDate,
            ptr.Rolling,
            ptr.WinLoss,
            ptr.TableAmt,
            ptr.UUID,
            'T' AS RecStatus,
            ptr.IsShiftSum,
            ptr.UpdBy,
            ptr.UpdDT,
			'U' 
		FROM #sCurrPitTran scpt
		INNER JOIN dbo.PitTranRoll ptr
			ON ptr.PitTranRID = scpt.PitTranRID
		WHERE 
			ptr.IsShiftSum = 'Y'
			AND ptr.RecStatus = 'A'

		-- 本更
		;WITH ctePitRoll AS (
			SELECT 
				ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID ORDER BY ptr.CrtTimestamp DESC) AS RowNum,
				ptr.RowID,
				ptr.PitTranRID
			FROM dbo.PitTranRoll ptr
			INNER JOIN #sCurrPitTran scpt
				ON scpt.PitTranRID = ptr.PitTranRID
			WHERE
				ptr.RecStatus = 'A'
				AND ptr.PitDate <= @sCurrPitDate
		),
		cteWinLoss AS (
			SELECT 
				ptr.PitTranRID,
				ptr.Rolling,
				ptr.WinLoss,
				ptr.TableAmt
			FROM dbo.PitTranRoll ptr
			INNER JOIN ctePitRoll cpr
				ON cpr.PitTranRID = ptr.PitTranRID
				AND cpr.RowID = ptr.RowID
			WHERE 
				cpr.RowNum = 1
		)
		INSERT INTO #sPitTranRoll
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
		SELECT 
			0 AS RowID,
            scpt.PitTranRID,
            @sCurrPitDate,
            ISNULL(cwl.Rolling, 0),
            ISNULL(cwl.WinLoss, 0),
            ISNULL(cwl.TableAmt, 0),
            @sUUID AS UUID,
            'A' AS RecStatus,
            'Y' AS IsShiftSum,
            @pUpdBy AS UpdBy,
			@sNow AS UpdDT,
			'I'
		FROM #sCurrPitTran scpt
		LEFT JOIN cteWinLoss cwl
			ON cwl.PitTranRID = scpt.PitTranRID
			
		-- Update 新數 winloss
		INSERT INTO #sPitTranRoll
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
		SELECT 
			ptr.RowID,
            ptr.PitTranRID,
            ptr.PitDate,
            ptr.Rolling,            
			sptr.WinLoss,
            ptr.TableAmt,
            ptr.UUID,
            ptr.RecStatus,
            ptr.IsShiftSum,
            ptr.UpdBy,
            ptr.UpdDT,
            'U'
		FROM #sPitTranRoll sptr
		INNER JOIN dbo.PitTranRoll ptr
			ON ptr.PitTranRID = sptr.PitTranRID
			AND ptr.RecStatus = sptr.RecStatus
			AND ptr.PitDate > sptr.PitDate

		-- Gen返條每日數出黎
		INSERT INTO #sPitTranRoll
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
		SELECT 
			sptr.RowID,
			sptr.PitTranRID,
			@pPitDate AS PitDate,
			sptr.Rolling,
			0 AS WinLoss,
			0 AS TableAmt,
			sptr.UUID,
			sptr.RecStatus,
			'N' AS IsShiftSum,
			1000000000 AS UpdBy,
			sptr.UpdDT,
			sptr.RecordState 
		FROM #sPitTranRoll sptr
		LEFT JOIN dbo.PitTranRoll ptr
			ON ptr.PitTranRID = sptr.PitTranRID
			AND ptr.RecStatus = sptr.RecStatus
			AND ptr.PitDate > sptr.PitDate
		WHERE 
			ptr.RowID IS NULL
			AND sptr.RecordState = 'I'

		INSERT INTO #sPitTranRoll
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
		SELECT
			DISTINCT 
			ptr.RowID,
            ptr.PitTranRID,
            ptr.PitDate,
            ptr.Rolling,
            ptr.WinLoss,
            ptr.TableAmt,
            ptr.UUID,
            'T' AS RecStatus,
            ptr.IsShiftSum,
            ptr.UpdBy,
            @sNow AS UpdDT,
            'U'
		FROM #sPitTranRoll sptr
		INNER JOIN dbo.PitTranRoll ptr
			ON ptr.PitTranRID = sptr.PitTranRID
		WHERE 
			sptr.IsShiftSum = 'N'
			AND sptr.PitDate = @pPitDate
			AND ptr.IsShiftSum = 'N'
			AND ptr.RecStatus = 'A'

		-- 下更離場
		;WITH ctePitRoll AS (
			SELECT 
				ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID ORDER BY ptr.CrtTimestamp DESC) AS RowNum,
				ptr.RowID,
				ptr.PitTranRID
			FROM dbo.PitTranRoll ptr
			INNER JOIN #sNextShiftPitTran scpt
				ON scpt.PitTranRID = ptr.PitTranRID
			WHERE
				ptr.RecStatus = 'T'
				AND ptr.PitDate <= @sCurrPitDate
		),
		cteWinLoss AS (
			SELECT 
				ptr.PitTranRID,
				ptr.Rolling,
				ptr.WinLoss,
				ptr.TableAmt
			FROM dbo.PitTranRoll ptr
			INNER JOIN ctePitRoll cpr
				ON cpr.PitTranRID = ptr.PitTranRID
				AND cpr.RowID = ptr.RowID
			WHERE 
				cpr.RowNum = 1
		)
		INSERT INTO #sPitTranRoll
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
		SELECT 
			0 AS RowID,
            scpt.PitTranRID,
            @sCurrPitDate,
            ISNULL(cwl.Rolling, 0),
            ISNULL(cwl.WinLoss, 0),
            ISNULL(cwl.TableAmt, 0),
            @sUUID AS UUID,
            'A' AS RecStatus,
            'Y' AS IsShiftSum,
            @pUpdBy AS UpdBy,
			@sNow AS UpdDT,
			'I'
		FROM #sNextShiftPitTran scpt
		LEFT JOIN cteWinLoss cwl
			ON cwl.PitTranRID = scpt.PitTranRID

		SET @sRoll = ''
		SELECT @sRoll = (
			SELECT 
				sptr.RowID,
                sptr.PitTranRID,
                sptr.PitDate,
                sptr.Rolling,
                sptr.WinLoss,
                sptr.TableAmt,
                sptr.UUID,
                sptr.RecStatus,
                sptr.IsShiftSum,
                sptr.UpdBy,
                sptr.UpdDT,
                sptr.RecordState
			FROM #sPitTranRoll sptr
			FOR XML RAW('Record'),
			ROOT('DataSet')
			);

		EXEC spa.SetPitTranRoll @sRoll, @pCompNo, @pTestMode, '', @pErrCode OUTPUT, @pErrMsg OUTPUT

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		--找到E城電投部分截更時還沒離場的場面記錄
		--INSERT INTO #sSetPitShiftCut_TelebetUpdatePitTranRollWinLoss
		--(
		--    PitTranRID,
		--    PitDate,
		--    AdmissionID
		--)
		--SELECT ptr.PitTranRID,
		--	   ptr.PitDate,
		--	   tt.AdmissionID
		--FROM #sPitTranRoll ptr
		--INNER JOIN dbo.PitTran pt ON pt.RowID = ptr.PitTranRID
		--INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = pt.RollTranNo
		--INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID = ert.wTelbSessionID
		--WHERE ptr.RecStatus = 'A' AND
		--	ptr.IsShiftSum = 'Y' AND
		--	ptr.RecordState = 'I' AND
		--	tt.TelbTranVer = 1

		--IF EXISTS(SELECT 1 FROM #sSetPitShiftCut_TelebetUpdatePitTranRollWinLoss)
		--BEGIN
		--	--Update E城電投部分截更時每日的上下數,因為PitTran的上下數是分日計算的
		--	;WITH cteMaxSwitchZoneCount AS(
		--		SELECT tuptrw.PitTranRID, tuptrw.PitDate, tuptrw.AdmissionID, COUNT(tcz.RowID) AS MaxSwitchZoneCount --獲取每個入場編號此刻最後的場館
		--		FROM #sSetPitShiftCut_TelebetUpdatePitTranRollWinLoss tuptrw
		--		LEFT JOIN dbo.TelebetChangeZone tcz ON tcz.AdmissionID = tuptrw.AdmissionID
		--		GROUP BY tuptrw.PitTranRID, tuptrw.PitDate, tuptrw.AdmissionID
		--	),cteTelebetGameHisWinLoss AS(
		--		SELECT cmszc.PitTranRID, cmszc.PitDate, cmszc.AdmissionID, ISNULL(SUM(tgh.WinlossAmt),0) AS WinLoss --獲取最後一個場館當天的上下數
		--		FROM cteMaxSwitchZoneCount cmszc
		--		LEFT JOIN dbo.TelebetGameHist tgh ON tgh.AdmissionID = cmszc.AdmissionID AND tgh.SwitchZoneCount = cmszc.MaxSwitchZoneCount AND tgh.PitDate = cmszc.PitDate
		--		WHERE tgh.RecStatus = 'A' AND
		--			  tgh.TranTypeCd = 'BH'
		--		GROUP BY cmszc.PitTranRID, cmszc.PitDate, cmszc.AdmissionID
		--		HAVING ISNULL(SUM(tgh.WinlossAmt),0) <> 0 --不為0的才update
		--	)
		--	UPDATE ptr
		--	SET ptr.WinLoss = ctghw.WinLoss
		--	FROM dbo.PitTranRoll ptr
		--	INNER JOIN cteTelebetGameHisWinLoss ctghw ON ctghw.PitTranRID = ptr.PitTranRID AND ctghw.PitDate = ptr.PitDate AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'Y'
		--END

		--IF EXISTS(SELECT 1 
		--		  FROM #sShiftList sl
		--		  INNER JOIN dbo.TelebetCompSet tcs ON tcs.CompNo = sl.CompNo AND tcs.CageCodeIn = sl.CageCodeIn --因為TelebetGameHis也是用TelebetCompSet的CageCodeIn
		--		  WHERE sl.RecordState = 'I') AND--R#56862,OP#26103,PitShift場面截更要call api:api/v3/common/zoneDayCutOff,通知SCM
		--	EXISTS(SELECT 1 FROM Rollsmary.dbo.mSysTable WHERE wItemCode = 'ON_TELB' AND wValue = 'Y') --UE才需要
		--BEGIN
		--	DECLARE @sXMLZoneDayCutOff XML	

		--	SET @sXMLZoneDayCutOff = (
		--		SELECT tcs.ZoneCD AS ZoneCd,
		--			   (CAST(YEAR(DATEADD(DAY, 1, sl.PitDate)) AS VARCHAR(4)) + RIGHT('00' + CAST(MONTH(DATEADD(DAY, 1, sl.PitDate)) AS VARCHAR(2)), 2)) AS SettleMonth, --參考SetPitShift的sp,要用截更月份，例如：20190630要傳201907
		--			   CONVERT(VARCHAR(8),sl.PitDate,112) AS SettleDay,
		--			   CONVERT(VARCHAR(50),sl.StartDT) AS CageStartTime
		--		FROM #sShiftList sl
		--		INNER JOIN dbo.TelebetCompSet tcs ON tcs.CompNo = sl.CompNo AND tcs.CageCodeIn = sl.CageCodeIn --因為TelebetGameHis也是用TelebetCompSet的CageCodeIn
		--		WHERE sl.RecordState = 'I'
		--		GROUP BY tcs.ZoneCD,sl.PitDate,sl.StartDT
		--		FOR XML RAW ('Record'), ROOT ('DataSet')
		--	);

		--	EXEC RollsMary.spa.SetQueProcs @pProcsType = 'ZONEDAYCUTOFF',             -- varchar(50)
		--	                               @pSpParamXML = @sXMLZoneDayCutOff,          -- xml
		--	                               @pErrCode = @pErrCode OUTPUT, -- int
		--	                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		--	IF @pErrCode > 0 BEGIN
		--		RAISERROR (@pErrMsg, 16, 1);
		--	END
		--END

		----2019-03-28 電投的場館 加上場面截更
		----2019-04-01 因為加注改注減注 影響轉碼數 暫時唔做
		----2019-04-30 9:00上Live 重新加上
		----2019-06-16 E城好E投部分離場的時候由於還沒生成轉碼卡，所以改為在截更的時候生成昨天離場的場面記錄
		--IF EXISTS(SELECT 1
		--		FROM dbo.TelebetCompSet tcs WHERE tcs.CompNo = @pCompNo
		--)
		BEGIN
			DECLARE @sXMLSCMv3ActionShiftCut XML;

			;WITH cteTelebetTran AS(
				SELECT tt.AdmissionID
				FROM dbo.TelebetTran tt 
				WHERE tt.SysStatus = 'O'

				--UNION

				----2019-06-16E城好E投部分離場的時候由於還沒生成轉碼卡，所以改為在截更的時候生成昨天離場的場面記錄
				--SELECT tt.AdmissionID
				--FROM dbo.TelebetTran tt
				--INNER JOIN dbo.TelebetGameHist tgh ON tgh.AdmissionID = tt.AdmissionID
				--WHERE tt.TelbTranVer = 2 AND
				--	  tt.SysStatus = 'C' AND
				--	  tgh.PitDate = @sSCMv3ShiftCutPitDate AND
				--	  tgh.TranTypeCd = 'MEX'

			)
			INSERT INTO #sSetPitShiftCut_SCMv3ActionShiftCutProcess
			(
			    AdmissionID
			)
			SELECT ctt.AdmissionID
			FROM cteTelebetTran  ctt

			IF EXISTS(SELECT 1 FROM #sSetPitShiftCut_SCMv3ActionShiftCutProcess)
			BEGIN
				SELECT @sXMLSCMv3ActionShiftCut = (
					SELECT sascp.AdmissionID, @pCompNo AS MainCompNo,@pCageCodeIn AS CageCodeIn,
							@sSCMv3ShiftCutPitDate AS PitDate, 
							@sLastDiffYearMth AS YearMth --2019-05-30  因爲到了月底,用截更的@pPitDate跟前一日的月份對比,如果不同傳上一個月的月份
							--CONVERT(VARCHAR(6),@pPitDate,112) AS YearMth
					FROM #sSetPitShiftCut_SCMv3ActionShiftCutProcess sascp
					FOR XML RAW ('Record'), ROOT ('DataSet')
				);
								
				EXEC RollsMary.spa.SetQueProcs @pProcsType = 'SCMV3_ACTIONSHIFTCUT_PROCESS',             -- varchar(50)
											   @pSpParamXML = @sXMLSCMv3ActionShiftCut,          -- xml
											   @pErrCode = @pErrCode OUTPUT, -- int
											   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END	
		END


		--- Poker Shift Cut
		
		--IF (SELECT COUNT(1) FROM dbo.PokerTran pt  WHERE pt.CompNo = @pCompNo	AND pt.GameType='open_area' AND pt.RecStatus='A') > 0	
		--BEGIN
		--		DECLARE @sXMLPokerActionShiftCut XML;
				

		--		SELECT @sXMLPokerActionShiftCut = (
		--			SELECT @sCurrPitDate AS  PokerShiftDate, @pCompNo AS MainCompNo, @pCageCodeIn AS CageCodeIn		
		--			FOR XML RAW ('Record'), ROOT ('DataSet'));
								
		--		EXEC RollsMary.spa.SetQueProcs @pProcsType = 'POKER_ACTIONSHIFTCUT_PROCESS',     -- varchar(50)
		--									   @pSpParamXML = @sXMLPokerActionShiftCut,          -- xml
		--									   @pErrCode = @pErrCode OUTPUT, -- int
		--									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		--		IF @pErrCode > 0 BEGIN
		--			RAISERROR (@pErrMsg, 16, 1);
		--		END
		
		--END






		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        	IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
        END

	END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
		SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pCompNo, @pCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sTmpShiftList') IS NOT NULL 
		DROP TABLE #sTmpShiftList

	IF OBJECT_ID('tempdb..#sShiftList') IS NOT NULL 
		DROP TABLE #sShiftList

	IF OBJECT_ID('tempdb..#sNonShiftCutTableList') IS NOT NULL 
		DROP TABLE #sNonShiftCutTableList
	
	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
		DROP TABLE #sPitTranRoll

	IF OBJECT_ID('tempdb..#sCurrPitTran') IS NOT NULL 
		DROP TABLE #sCurrPitTran

	IF OBJECT_ID('tempdb..#sNextShiftPitTran') IS NOT NULL 
		DROP TABLE #sNextShiftPitTran

	IF OBJECT_ID('tempdb..#sSetPitShiftCut_TelebetUpdatePitTranRollWinLoss') IS NOT NULL 
		DROP TABLE #sSetPitShiftCut_TelebetUpdatePitTranRollWinLoss

	IF OBJECT_ID('tempdb..#sSetPitShiftCut_SCMv3ActionShiftCutProcess') IS NOT NULL 
		DROP TABLE #sSetPitShiftCut_SCMv3ActionShiftCutProcess

		
END










GO
