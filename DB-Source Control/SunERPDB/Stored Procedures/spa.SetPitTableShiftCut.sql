SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTableShiftCut]
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pPitDate		DATE,
	@pTableRID		BIGINT,
	@pUpdBy			BIGINT,
	@pEndDT			DATETIME2(7),
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT OUTPUT,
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
		TableRID			BIGINT, 
		StartDT				DATETIME2(7), 
		EndDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
	)

	CREATE TABLE #sShiftList (
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		PitDate				DATE, 
		TableRID			BIGINT,		
		StartDT				DATETIME2(7), 
		EndDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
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
		@sCurrDate				DATE,
		@sBeginTranCount		INT = 0,
		@sUUID					VARCHAR(30) = ''
    
	SET @sBeginTranCount = @@trancount;
	SET @sCurrDate = @sNow
	IF @pEndDT IS NULL BEGIN
		SET @pEndDT = @sNow
	END

	IF (SELECT COUNT(pts.TableRID) FROM dbo.PitTableShift pts WHERE pts.TableRID = @pTableRID AND pts.EndDT = @sCurEndDate	AND pts.PitDate = @pPitDate) > 0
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
			TableRID,
			StartDT,
			EndDT,
			UpdBy,
			UpdDT
		)
		SELECT 
			ps.CompNo,
			ps.CageCodeIn,
			ps.PitDate,
			ps.TableRID,
			ps.StartDT,
			ps.EndDT,
			ps.UpdBy,
			ps.UpdDT 
		FROM dbo.PitTableShift ps
		WHERE 
			ps.CompNo = @pCompNo
			AND ps.CageCodeIn = @pCageCodeIn
			AND (@pTableRID = 0 OR ps.TableRID = @pTableRID)
			AND ps.EndDT = @sCurEndDate

		-- End Shift
		INSERT INTO #sShiftList
		(
			CompNo,
			CageCodeIn,
			PitDate,
			TableRID,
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
			stsl.TableRID,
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
			TableRID,
			StartDT,
			EndDT,
			UpdBy,
			UpdDT,
			RecordState
		)
		SELECT 
			stsl.CompNo,
			stsl.CageCodeIn,
			@sCurrDate,
			stsl.TableRID,
			@sNow AS StartDT,
			@sCurEndDate AS EndDT,
			@pUpdBy AS UpdBy,
			@sNow AS UpdDT,
			'I' AS RecordState
		FROM #sTmpShiftList stsl

		--SELECT * FROM #sShiftList ssl
		SET @sShift = ''
		SELECT @sShift = (
			SELECT 
                sl.CompNo,
                sl.CageCodeIn,
                sl.PitDate,
                sl.TableRID,
                sl.StartDT,
                sl.EndDT,
                sl.UpdBy,
                sl.UpdDT,
                sl.RecordState
			FROM #sShiftList sl
			FOR XML RAW('Record'),
			ROOT('DataSet')
			);
			
		EXEC spa.SetPitTableShift @sShift, @pCompNo, @pTestMode, '', @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		SET @sUUID = RollsMary.dbo.fnGetGuid(@pCompNo,'PIT')

		-- Get CurrPittran
		INSERT INTO #sCurrPitTran
		(
		    PitTranRID
		)
		SELECT 
			pt.RowID
		FROM dbo.PitTran pt
		INNER JOIN dbo.PitTranSeat pts
			ON pts.PitTranRID = pt.RowID
		WHERE 
			pt.RecStatus = 'A'	-- 在場
			AND pts.RecStatus = 'A'
			AND pts.TableRID = @pTableRID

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
            ptr.PitTranRID,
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
            ptr.PitTranRID,
            @sCurrDate,
            ptr.Rolling,
            ptr.WinLoss,
            ptr.TableAmt,
            @sUUID AS UUID,
            'A' AS RecStatus,
            'Y' AS IsShiftSum,
            @pUpdBy AS UpdBy,
			@sNow AS UpdDT,
			'I'
		FROM #sCurrPitTran scpt
		INNER JOIN dbo.PitTranRoll ptr
			ON ptr.PitTranRID = scpt.PitTranRID
		WHERE 
			ptr.IsShiftSum = 'N'
			AND ptr.RecStatus = 'A'

		--SELECT * FROM #sPitTranRoll sptr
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
		PRINT 'AAAAAAA'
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

	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
		DROP TABLE #sPitTranRoll

	IF OBJECT_ID('tempdb..#sCurrPitTran') IS NOT NULL 
		DROP TABLE #sCurrPitTran

END

GO
