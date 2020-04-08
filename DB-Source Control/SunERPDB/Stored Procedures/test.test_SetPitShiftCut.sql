SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_SetPitShiftCut]
/*
版面：場面截更
Remark:2019-03-28 增加電投&好E投場面截更的Queue(SCMV3_ACTIONSHIFTCUT_PROCESS)處理，生成轉碼卡，場面數等
(要電投的場館 SELECT tcs.CompNo FROM SUNERP.dbo.TelebetCompSet tcs )

2019-03-31 更新  
Call SCM截更的Queue PitDate日期要減1(telb.SCMv3_ActionShiftCutProcess ) 因爲是TelebetTran是截前一天的場面數 e.g.4月1日

pYearMth先不傳, 下個月才處理


DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetPitShiftCut @pCompNo = 34,                    -- int
                        @pCageCodeIn = '3400000001',               -- varchar(14)
                        @pPitDate = '2018-11-20',        -- date
                        @pUpdBy = 0,                     -- bigint
                        @pEndDT = '2019-03-28 10:07:44', -- datetime2(7)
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

	DECLARE	
		@sShift					XML,
		@sRoll					XML,
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),
		@sCurEndDate			DATETIME2(7) = dbo.fnShiftCurrEndDT(),
		@sCurrPitDate			DATE,
		@sBeginTranCount		INT = 0,
		@sLoopStart				INT = 1,
		@sTableRID				BIGINT,
		@sUUID					VARCHAR(30)	,
		@sOrgCount				INT = 0,
		@sCount					INT = 0

	DECLARE @sSCMv3ShiftCutPitDate DATE; --2019-03-31 截前一日的好E投或電投數，所以要拿@pPitDate減1

	SET @sSCMv3ShiftCutPitDate = DATEADD(DAY,-1, @pPitDate);

	SET @sUUID = RollsMary.dbo.fnGetGuid(@pCompNo,'PIT')
    
	SET @sBeginTranCount = @@trancount;	
	SELECT @sCurrPitDate = ps.PitDate FROM dbo.PitShift ps WHERE ps.EndDT = @sCurEndDate AND ps.CompNo = @pCompNo AND ps.CageCodeIn = @pCageCodeIn

	IF @pEndDT IS NULL BEGIN
		SET @pEndDT = @sNow
	END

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

			SELECT 'TmpShiftList',*  FROM #sTmpShiftList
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

			SELECT @sShift;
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

		;WITH ctePitRoll AS (
			SELECT 
				ptr.PitTranRID,
				MAX(ptr.CrtTimestamp) AS CrtTimestamp
			FROM dbo.PitTranRoll ptr
			INNER JOIN #sCurrPitTran scpt
				ON scpt.PitTranRID = ptr.PitTranRID
			WHERE
				ptr.RecStatus = 'A'
				AND ptr.PitDate <= @sCurrPitDate
			GROUP BY 
				ptr.PitTranRID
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
				AND cpr.CrtTimestamp = ptr.CrtTimestamp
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

		IF EXISTS(SELECT 1 
				  FROM #sShiftList sl
				  INNER JOIN dbo.TelebetCompSet tcs ON tcs.CompNo = sl.CompNo
				  WHERE sl.RecordState = 'I') --R#56862,OP#26103,PitShift場面截更要call api:api/v3/common/zoneDayCutOff,通知SCM
		BEGIN
			DECLARE @sXMLZoneDayCutOff XML	

			SET @sXMLZoneDayCutOff = (
				SELECT tcs.ZoneCD AS ZoneCd,
					   CONVERT(VARCHAR(6),sl.PitDate,112) AS SettleMonth,
					   CONVERT(VARCHAR(8),sl.PitDate,112) AS SettleDay,
					   CONVERT(VARCHAR(50),sl.StartDT) AS CageStartTime
				FROM #sShiftList sl
				INNER JOIN dbo.TelebetCompSet tcs ON tcs.CompNo = sl.CompNo
				WHERE sl.RecordState = 'I'
				GROUP BY tcs.ZoneCD,sl.PitDate,sl.StartDT
				FOR XML RAW ('Record'), ROOT ('DataSet')
			);

			EXEC RollsMary.spa.SetQueProcs @pProcsType = 'ZONEDAYCUTOFF',             -- varchar(50)
			                               @pSpParamXML = @sXMLZoneDayCutOff,          -- xml
			                               @pErrCode = @pErrCode OUTPUT, -- int
			                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
		END

		--2019-03-28 電投的場館 加上場面截更
		IF EXISTS(SELECT 1
				FROM dbo.TelebetCompSet tcs WHERE tcs.CompNo = @pCompNo
		)
		BEGIN
			DECLARE @sCntTelebetTran INT,
					@sXMLSCMv3ActionShiftCut XML;
			SELECT @sCntTelebetTran = COUNT(1) FROM dbo.TelebetTran tt
					WHERE tt.SysStatus = 'O';

			IF @sCntTelebetTran > 0
			BEGIN
				SELECT @sXMLSCMv3ActionShiftCut = (
					SELECT tt.AdmissionID, @pCompNo AS MainCompNo,@pCageCodeIn AS CageCodeIn,
							@sSCMv3ShiftCutPitDate AS PitDate, 
							'' AS YearMth --2019-03-31 月份要跳過一個月才需要傳，現時的日期還沒有跳，所以暫可以先傳''，下個月再處理
							--CONVERT(VARCHAR(6),@pPitDate,112) AS YearMth
						FROM dbo.TelebetTran tt WHERE tt.SysStatus = 'O'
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
            @sErrMessageLog NVARCHAR(4000)
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pCompNo, @pCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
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

END

GO
