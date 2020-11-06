SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitChangeSeat]
	@pPitTranRID		BIGINT,
	@pTableRID			BIGINT,
	@pSeatType			VARCHAR(5),
	@pSeatID			INT,
	@pTmpTableAmt		NUMERIC(18,4),
	@pFollowBy			BIGINT,
	@pMacAddress		VARCHAR(100),
	@pIsConfirm			VARCHAR(1),		-- '' - 普通Assign位置, 'C' - 確認新座位, 'R' - 拒絕轉枱, 'B' - 取消轉枱
	@pMainCompNo		INT,
	@pTestMode			INT = 0,		-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	
	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CrtTimestamp	DATETIME2(7), 
		CageCodeIn		VARCHAR(14), 
		TableRID		BIGINT, 
		SeatType		VARCHAR(5), 
		OccupiedTable	CHAR(1), 
		OccupiedRoom	CHAR(1),  -- added on 10/10/2019
		SeatID			INT, 
		IsTableUp		CHAR(1), 
		TableUpAmt		NUMERIC(18,4), 
		FollowBy		BIGINT, 
		RecStatus		CHAR(1), 
		UUID			VARCHAR(30),
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
	)
	--*/
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sXML_Seat				XML,
		@sXML_SMS				XML,
		@sXML_Roll				XML,
        @sCompNo				INT,
		@sCageCodeIn			VARCHAR(14),
		@sUUID					VARCHAR(30),
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
		@sFollowStatus			VARCHAR(1),
		@sLastPotentialSMS		VARCHAR(1),
		@sLastFollowSMS			VARCHAR(1),
		@sCurrWinLoss			NUMERIC(18,4) = 0,
		@sPitDate				DATE,
		@sCurrShiftEndDT		DATETIME2(7) = dbo.fnShiftCurrEndDT(),
		@sOrgXMLStr NVARCHAR(MAX),
        @sLogXMLStr NVARCHAR(MAX),
		@sPitTranRID BIGINT = @pPitTranRID,
		@sEnablePitLog CHAR(1)



	CREATE TABLE #sPitTranSMS (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CrtTimestamp	DATETIME2(7), 
		InputType		VARCHAR(10), 
		CheckInSMS		CHAR(1), 
		CheckOutSMS		CHAR(1), 
		EditSMS			CHAR(1), 
		AddCapitalSMS	CHAR(1), 
		PotentialSMS	CHAR(1), 
		FollowSMS		CHAR(1), 
		RecStatus		CHAR(1), 
		UUID			VARCHAR(30), 
		MacAddress		VARCHAR(100),
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	CREATE TABLE #sPitTranSeat (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CrtTimestamp	DATETIME2(7), 
		TableRID		BIGINT, 
		SeatType		VARCHAR(5), 
		OccupiedTable	CHAR(1), 
		OccupiedRoom	CHAR(1), -- added on 10/10/2019
		SeatID			INT, 
		IsTableUp		CHAR(1), 
		TableUpAmt		NUMERIC(18,4), 
		FollowBy		BIGINT, 
		RecStatus		CHAR(1), 
		UUID			VARCHAR(30), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	CREATE TABLE #sTmpPitTranSeat (		
		PitTranRID		BIGINT,
		OccupiedTable	CHAR(1),
		OccupiedRoom	CHAR(1),
		IsTableUp		CHAR(1), 
		TableUpAmt		NUMERIC(18,4), 
		RecStatus		CHAR(1)
	)

	CREATE TABLE #sPitTranRoll (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		PitDate			DATE, 
		CrtTimestamp	DATETIME2(7), 
		Rolling			NUMERIC(18,4), 
		WinLoss			NUMERIC(18,4), 
		TableAmt		NUMERIC(18,4), 
		TmpTableAmt		NUMERIC(18,4), 
		UUID			VARCHAR(30), 
		RecStatus		CHAR(1), 
		IsShiftSum		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	CREATE TABLE #sWinLoss ( 
		WinLoss			NUMERIC(18,4)
	)

	DECLARE @sOrgPitTranLog AS TABLE (
		RowID  BIGINT,
		PitTranRID  BIGINT,
		CompNo  INT,
		CageCodeIn  varchar(14),
		AgentCodeIn  varchar(14),
		UUID  varchar(30),
		PitAuthType  varchar(10),
		AgentType  varchar(15),
		TableRID  BIGINT,
		SeatType  varchar(5),
		SeatID   INT,
		SeatStatus CHAR(1),
		CapitalRemark   nvarchar(1000),
		LeaveRemark   nvarchar(400),
		CurrCode   varchar(3),
		WinLoss   numeric(18, 4),
		RollingAmt   numeric(18, 4),
		TableAmt   numeric(18, 4),
		TmpTableAmt   numeric(18, 4),
		TableUpAmt   numeric(18, 4),
		AuthName   nvarchar(50),
		CustName   nvarchar(50),
		FromFollowBy BIGINT,
		ToFollowBy BIGINT,
		OperateType   varchar(5),
		Remark		NVARCHAR(500),
		SMSRemark		NVARCHAR(500),
		FollowBy   BIGINT,
		UpdBy   BIGINT,
		UpdDT   datetime2(7),
		StartDT   datetime2(7),
		EndDT   datetime2(7),
		PitStatus CHAR(1),		
		CustNickName NVARCHAR(50), -- added on 10/02/2020
		CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
		ChangeSeatType CHAR(1), -- added on 18/02/2020
		CustBirthDate		DATE, -- added on 29/06/2020
		CustType			VARCHAR(10) -- added on 29/06/2020
		)

		DECLARE @sNewPitTranLog AS TABLE (
		RowID  BIGINT,
		PitTranRID  BIGINT,
		CompNo  INT,
		CageCodeIn  varchar(14),
		AgentCodeIn  varchar(14),
		UUID  varchar(30),
		PitAuthType  varchar(10),
		AgentType  varchar(15),
		TableRID  BIGINT,
		SeatType  varchar(5),
		SeatID   INT,
		SeatStatus CHAR(1),
		CapitalRemark   nvarchar(1000),
		LeaveRemark   nvarchar(400),
		CurrCode   varchar(3),
		WinLoss   numeric(18, 4),
		RollingAmt   numeric(18, 4),
		TableAmt   numeric(18, 4),
		TmpTableAmt   numeric(18, 4),
		TableUpAmt   numeric(18, 4),
		AuthName   nvarchar(50),
		CustName   nvarchar(50),
		FromFollowBy BIGINT,
		ToFollowBy BIGINT,
		OperateType   varchar(5),
		Remark		NVARCHAR(500),
		SMSRemark		NVARCHAR(500),
		FollowBy   BIGINT,
		UpdBy   BIGINT,
		UpdDT   datetime2(7),
		StartDT   datetime2(7),
		EndDT   datetime2(7),
		PitStatus CHAR(1),
		CustNickName NVARCHAR(50), -- added on 10/02/2020
		CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
		ChangeSeatType CHAR(1), -- added on 18/02/2020				
		CustBirthDate		DATE, -- added on 29/06/2020
		CustType			VARCHAR(10) -- added on 29/06/2020
		)

	SELECT 
		@sCompNo = pt.CompNo,
		@sCageCodeIn = pt.CageCodeIn	
	FROM dbo.PitTran pt
	WHERE pt.RowID = @pPitTranRID

	SELECT 
		TOP 1
		@sLastPotentialSMS = pts.PotentialSMS,
		@sLastFollowSMS = pts.FollowSMS 
	FROM dbo.PitTranSMS pts
	WHERE 
		pts.PitTranRID = @pPitTranRID
		AND pts.RecStatus = 'A'

	SELECT 
		TOP 1
		@sFollowStatus = pttf.RecStatus
	FROM dbo.PitTranTableFollow pttf
	WHERE 
		pttf.CompNo = @sCompNo
		AND pttf.CageCodeIn = @sCageCodeIn
		AND pttf.TableRID = @pTableRID
		AND pttf.FollowBy = @pFollowBy
	ORDER BY pttf.CrtTimestamp DESC
    
	SET @sLastPotentialSMS = ISNULL(@sLastPotentialSMS, 'N')
	SET @sLastFollowSMS = ISNULL(@sLastFollowSMS, 'N')
	SET @sFollowStatus = ISNULL(@sFollowStatus, 'T')
	SET @sUUID = RollsMary.dbo.fnGetGuid(@sCompNo,'PIT')

	SELECT @sPitDate = pts.PitDate 
	FROM dbo.PitTableShift pts
	WHERE 
		pts.TableRID = @pTableRID
		AND pts.CompNo = @sCompNo
		AND pts.CageCodeIn = @sCageCodeIn
		AND pts.EndDT = @sCurrShiftEndDT

	IF (@sPitDate IS NULL)
	BEGIN
		SELECT @sPitDate = ps.PitDate 
		FROM dbo.PitShift ps
		WHERE 
			ps.CompNo = @sCompNo
			AND ps.CageCodeIn = @sCageCodeIn
			AND ps.EndDT = @sCurrShiftEndDT
	END

	

	;WITH ctePitTranSMS AS (
		SELECT 
			pts.RowID,
			pts.PitTranRID,
			pts.CrtTimestamp,
			pts.InputType,
			pts.CheckInSMS,
			pts.CheckOutSMS,
			pts.EditSMS,
			pts.AddCapitalSMS,
			pts.PotentialSMS,
			pts.FollowSMS,
			'T' AS RecStatus,
			pts.UUID,
			pts.MacAddress,
			pts.UpdBy,
			pts.UpdDT,
			'U' AS RecordState
		FROM dbo.PitTranSMS pts
		WHERE 
			pts.RecStatus = 'A'
			AND pts.PitTranRID = @pPitTranRID

		UNION ALL
	
		SELECT 
			0 AS RowID,
			@pPitTranRID AS PitTranRID,
			@sUpdDT AS CrtTimestamp,
			'PITPAD' AS InputType,
			'N' AS CheckInSMS,
			'N' AS CheckOutSMS,
			'N' AS EditSMS,
			'N' AS AddCapitalSMS,
			@sLastPotentialSMS AS PotentialSMS,
			@sLastFollowSMS AS FollowSMS,
			'A' AS RecStatus,
			@sUUID AS UUID,
			@pMacAddress AS MacAddress,
			@pFollowBy AS UpdBy,
			@sUpdDT AS UpdDT,
			'I' AS RecordState
		
	)


	INSERT INTO #sPitTranSMS
	(
		RowID,
		PitTranRID,
		CrtTimestamp,
		InputType,
		CheckInSMS,
		CheckOutSMS,
		EditSMS,
		AddCapitalSMS,
		PotentialSMS,
		FollowSMS,
		RecStatus,
		UUID,
		MacAddress,
		UpdBy,
		UpdDT,
		RecordState
	)
	SELECT 
		pr.RowID,
        pr.PitTranRID,
		pr.CrtTimestamp,
        pr.InputType,
        pr.CheckInSMS,
        pr.CheckOutSMS,
        pr.EditSMS,
        pr.AddCapitalSMS,
        pr.PotentialSMS,
        pr.FollowSMS,
        pr.RecStatus,
        pr.UUID,
		pr.MacAddress,
        pr.UpdBy,
        pr.UpdDT,
        pr.RecordState 
	FROM ctePitTranSMS pr
	
	INSERT INTO #sPitTranSeat
	(
	    RowID,
	    PitTranRID,
	    CrtTimestamp,
	    TableRID,
	    SeatType,
	    OccupiedTable,
		OccupiedRoom, -- added on 10/10/2019
	    SeatID,
	    IsTableUp,
	    TableUpAmt,
	    FollowBy,
	    RecStatus,
	    UUID,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		pts.RowID,
        pts.PitTranRID,
        pts.CrtTimestamp,
        pts.TableRID,
        pts.SeatType,
        pts.OccupiedTable,
		pts.OccupiedRoom, -- added on 10/10/2019
        pts.SeatID,
        pts.IsTableUp,
        pts.TableUpAmt,
        pts.FollowBy,
        'T' AS RecStatus,
        pts.UUID,
        pts.UpdBy,
        pts.UpdDT,
		'U' AS RecordState
	FROM dbo.PitTranSeat pts
	WHERE 
		pts.PitTranRID = @pPitTranRID
		AND pts.RecStatus <> 'T'
		--AND 
		--(
		--	(@pIsConfirm IN ('C', 'R', 'B') AND pts.RecStatus = 'P')
		--	OR (@pIsConfirm = '' AND pts.RecStatus IN ('A', 'P')))

		
	-- Assign位置
	IF (@pIsConfirm NOT IN ('R', 'B'))
	BEGIN
		INSERT INTO #sTmpPitTranSeat
		(
			PitTranRID,
			OccupiedTable,
			OccupiedRoom, -- added on 10/10/2019
			IsTableUp,
			TableUpAmt,
			RecStatus
		)
		SELECT
			TOP 1
			pts.PitTranRID,			
			pts.OccupiedTable,
			pts.OccupiedRoom, -- added on 10/10/2019			
			pts.IsTableUp,
			pts.TableUpAmt,			
			CASE WHEN @pIsConfirm = 'C' THEN 
				'A' 
			ELSE 
				CASE WHEN @sFollowStatus = 'A' THEN 'A' ELSE 'P' END END AS RecStatus
		FROM dbo.PitTranSeat pts
		WHERE 
			pts.PitTranRID = @pPitTranRID
			AND pts.RecStatus IN ('A', 'P')					
		ORDER BY 
			pts.CrtTimestamp DESC

		INSERT INTO #sPitTranSeat
		(
			RowID,
			PitTranRID,
			CrtTimestamp,
			TableRID,
			SeatType,
			OccupiedTable,
			OccupiedRoom, -- added on 10/10/2019
			SeatID,
			IsTableUp,
			TableUpAmt,
			FollowBy,
			RecStatus,
			UUID,
			UpdBy,
			UpdDT,
			RecordState
		)
		SELECT 
			0 AS RowID,
			pts.PitTranRID,
			@sUpdDT AS CrtTimestamp,
			@pTableRID AS TableRID,
			@pSeatType AS SeatType,
			pts.OccupiedTable,
			pts.OccupiedRoom, -- added on 10/10/2019
			@pSeatID AS SeatID,
			pts.IsTableUp,
			pts.TableUpAmt,
			@pFollowBy AS FollowBy,
			pts.RecStatus,
			@sUUID AS UUID,
			@pFollowBy AS UpdBy,
			@sUpdDT AS UpdDT,
			'I' AS RecordState
		FROM #sTmpPitTranSeat pts
	END

	

		
	-- Reject 位置
	IF (@pIsConfirm IN ('R', 'B'))
	BEGIN
		;WITH cteLastSeat AS (
			SELECT 
				TOP 1
				pts.RowID
			FROM dbo.PitTranSeat pts
			WHERE 
				pts.PitTranRID = @pPitTranRID
				AND pts.RecStatus = 'T'
			ORDER BY
				pts.CrtTimestamp DESC
		)
		INSERT INTO #sPitTranSeat
		(
			RowID,
			PitTranRID,
			CrtTimestamp,
			TableRID,
			SeatType,
			OccupiedTable,
			OccupiedRoom, -- added on 10/10/2019
			SeatID,
			IsTableUp,
			TableUpAmt,
			FollowBy,
			RecStatus,
			UUID,
			UpdBy,
			UpdDT,
			RecordState
		)
		SELECT 
			0 AS RowID,
			pts.PitTranRID,
			@sUpdDT AS CrtTimestamp,
			pts.TableRID,
			pts.SeatType,
			pts.OccupiedTable,
			pts.OccupiedRoom, -- added on 10/10/2019
			pts.SeatID,
			pts.IsTableUp,
			pts.TableUpAmt,
			@pFollowBy AS FollowBy,
			'A' AS RecStatus,
			@sUUID AS UUID,
			@pFollowBy AS UpdBy,
			pts.UpdDT,
			'I' AS RecordState
		FROM dbo.PitTranSeat pts
		INNER JOIN cteLastSeat ls
			ON ls.RowID = pts.RowID
	END

	-- Update Winloss & TableAmt
	IF ISNULL(@pTmpTableAmt, 0) <> 0 
	BEGIN
		;WITH ctePitTranRoll AS (
			SELECT 
				TOP 1
				ptr.PitTranRID,
				ptr.Rolling,
				ptr.TableAmt,
				ptr.WinLoss
			FROM dbo.PitTranRoll ptr
			WHERE 
				ptr.PitTranRID = @pPitTranRID
				AND ptr.RecStatus = 'A'
			ORDER BY 
				ptr.CrtTimestamp desc
		)
		INSERT INTO #sPitTranRoll
		(
			RowID,
			PitTranRID,
			PitDate,
			CrtTimestamp,
			Rolling,
			WinLoss,
			TableAmt,
			TmpTableAmt,
			UUID,
			RecStatus,
			IsShiftSum,
			UpdBy,
			UpdDT,
			RecordState
		)
		SELECT 
			0 AS RowID,
			pt.RowID AS PitTranRID,
			@sPitDate AS PitDate,
			@sUpdDT AS CrtTimestamp,
			ISNULL(ptr.Rolling, 0) AS Rolling,
			ptr.WinLoss,
			ptr.TableAmt,
			@pTmpTableAmt,
			@sUUID AS UUID,
			'A' AS RecStatus,
			'N' AS IsShiftSum,
			@pFollowBy AS UpdBy,
			@sUpdDT AS UpdDT,
			'I' AS RecordState
		FROM dbo.PitTran pt		
		LEFT JOIN ctePitTranRoll ptr
			ON ptr.PitTranRID = pt.RowID
		WHERE 
			pt.RowID = @pPitTranRID

		INSERT INTO #sPitTranRoll
		(
			RowID,
			PitTranRID,
			PitDate,
			CrtTimestamp,
			Rolling,
			WinLoss,
			TableAmt,
			TmpTableAmt,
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
			ptr.CrtTimestamp,
			ptr.Rolling,
			ptr.WinLoss,
			ptr.TableAmt,
			ISNULL(ptr.TmpTableAmt,0),
			ptr.UUID,
			'T' AS RecStatus,
			ptr.IsShiftSum,
			ptr.UpdBy,
			ptr.UpdDT,
			'U' AS RecordState
		FROM dbo.PitTranRoll ptr
		WHERE 
			ptr.RecStatus = 'A'
			AND ptr.IsShiftSum = 'N'
			AND ptr.PitTranRID = @pPitTranRID
	END 

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		SELECT @sEnablePitLog = ItemValue FROM dbo.SysTable WHERE ItemCode = 'Is_Enable_PitLog'
		IF @sEnablePitLog = 'Y' BEGIN		
		INSERT INTO @sOrgPitTranLog
		(
		    RowID,
		    PitTranRID,
		    CompNo,
		    CageCodeIn,
		    AgentCodeIn,
		    UUID,
		    PitAuthType,
		    AgentType,
		    TableRID,
		    SeatType,
		    SeatID,
		    SeatStatus,
		    CapitalRemark,
		    LeaveRemark,
		    CurrCode,
		    WinLoss,
		    RollingAmt,
		    TableAmt,
		    TmpTableAmt,
		    TableUpAmt,
		    AuthName,
		    CustName,
		    FromFollowBy,
		    ToFollowBy,
		    OperateType,
			Remark,
			SMSRemark,
		    FollowBy,
		    UpdBy,
		    UpdDT,
		    StartDT,
		    EndDT,
			PitStatus,
			CustNickName, -- added on 10/02/2020
			CapitalAmt, -- added on 18/02/2020
			ChangeSeatType, -- added on 18/02/2020
			CustBirthDate, -- added on 29/06/2020
			CustType -- added on 29/06/2020
	
		)
		EXEC spq.GetPitTranForLog @pPitTranRID = @pPitTranRID -- bigint
		END
		IF (@pSeatType = 'SIT') BEGIN
			IF (SELECT COUNT(pts.RowID) FROM dbo.PitTranSeat pts
				INNER JOIN dbo.PitTran pt
					ON pt.RowID = pts.PitTranRID
				WHERE 
					pts.RecStatus IN ('A', 'P')
					AND pt.RecStatus = 'A'
					AND pts.TableRID = @pTableRID
					AND pts.SeatType = 'SIT'
					AND pts.SeatID = @pSeatID
					And pts.PitTranRID != @pPitTranRID) > 0 
			BEGIN 
				SET @pErrCode = 1
				SET @pErrMsg = N'這位置已有客人, 請重新選擇'
				RAISERROR (@pErrMsg, 11, 1)
			END 
		END
	
		IF (SELECT COUNT(*) FROM #sPitTranSeat spts) < 1
		BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = N'System error'
			RAISERROR (@pErrMsg, 11, 1)
		END

		SET @sXML_SMS = '';					
		SELECT @sXML_SMS = (
			SELECT 
				spts.RowID,
                spts.PitTranRID,
                spts.CrtTimestamp,
                spts.InputType,
                spts.CheckInSMS,
                spts.CheckOutSMS,
                spts.EditSMS,
                spts.AddCapitalSMS,
                spts.PotentialSMS,
                spts.FollowSMS,
                spts.RecStatus,
                spts.UUID,
				spts.MacAddress,
                spts.UpdBy,
                spts.UpdDT,
                spts.RecordState
			FROM #sPitTranSMS spts

			FOR XML RAW('Record'),
				ROOT('DataSet')
			);
				
		EXEC spa.SetPitTranSMS  @pXML = @sXML_SMS,                 -- xml
				                @pMainCompNo = @sCompNo,             -- int
								@pTestMode = @pTestMode,               -- int
				                @pNonceToken = '',            -- varchar(64)
				                @pErrCode = @pErrCode OUTPUT, -- int
				                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		SET @sXML_Seat = ''
		SELECT @sXML_Seat = (
			SELECT 
				spts.RowID,
                spts.PitTranRID,
                spts.CrtTimestamp,
                spts.TableRID,
                spts.SeatType,
                spts.OccupiedTable,
				spts.OccupiedRoom, -- added on 10/10/2019
                spts.SeatID,
                spts.IsTableUp,
                spts.TableUpAmt,
                spts.FollowBy,
                spts.RecStatus,
                spts.UUID,
                spts.UpdBy,
                spts.UpdDT,
                spts.RecordState
			FROM #sPitTranSeat spts

			FOR XML RAW('Record'),
				ROOT('DataSet')
			);	

		EXEC spa.SetPitTranSeat @pXML = @sXML_Seat,                 -- xml
		                        @pMainCompNo = @sCompNo,             -- int
		                        @pTestMode = @pTestMode,               -- int
		                        @pNonceToken = '',            -- varchar(64)
		                        @pErrCode = @pErrCode OUTPUT, -- int
		                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END
		

		SET @sXML_Roll = ''
		SELECT @sXML_Roll = (
			SELECT 
				sptr.RowID,
                sptr.PitTranRID,
                sptr.PitDate,
                sptr.CrtTimestamp,
                sptr.Rolling,
                sptr.WinLoss,
				sptr.TableAmt,
                sptr.TmpTableAmt,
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

		EXEC spa.SetPitTranRoll @pXML = @sXML_Roll,                 -- xml
				                @pMainCompNo = @sCompNo,             -- int
								@pTestMode = @pTestMode,               -- int
				                @pNonceToken = '',            -- varchar(64)
				                @pErrCode = @pErrCode OUTPUT, -- int
				                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- Add Msg
		DECLARE 
			@mRecStatus		CHAR(1)
           
		SET @mRecStatus = CASE WHEN @pIsConfirm = '' THEN 'A' ELSE @pIsConfirm END
		           
		EXEC spa.SetPitNotificationMsg @sCompNo, @sCageCodeIn, 'CH_SEAT', 0, @pTmpTableAmt, @mRecStatus, @pPitTranRID, @pTestMode, @pErrCode OUTPUT, @pErrMsg OUTPUT    -- nvarchar(200)


		IF @sEnablePitLog = 'Y' BEGIN		
		INSERT INTO @sNewPitTranLog
		(
		    RowID,
		    PitTranRID,
		    CompNo,
		    CageCodeIn,
		    AgentCodeIn,
		    UUID,
		    PitAuthType,
		    AgentType,
		    TableRID,
		    SeatType,
		    SeatID,
		    SeatStatus,
		    CapitalRemark,
		    LeaveRemark,
		    CurrCode,
		    WinLoss,
		    RollingAmt,
		    TableAmt,
		    TmpTableAmt,
		    TableUpAmt,
		    AuthName,
		    CustName,
		    FromFollowBy,
		    ToFollowBy,
		    OperateType,
			Remark,
			SMSRemark,
		    FollowBy,
		    UpdBy,
		    UpdDT,
		    StartDT,
		    EndDT,
			PitStatus,
			CustNickName, -- added on 10/02/2020
			CapitalAmt, -- added on 18/02/2020
			ChangeSeatType, -- added on 18/02/2020
			CustBirthDate, -- added on 29/06/2020
			CustType -- added on 29/06/2020
		)
		SELECT RowID,
               PitTranRID,
               CompNo,
               CageCodeIn,
               AgentCodeIn,
               UUID,
               PitAuthType,
               AgentType,
               TableRID,
               SeatType,
               SeatID,
               SeatStatus,
               CapitalRemark,
               LeaveRemark,
               CurrCode,
               WinLoss,
               RollingAmt,
               TableAmt,
               TmpTableAmt,
               TableUpAmt,
               AuthName,
               CustName,
               FromFollowBy,
               ToFollowBy,
               OperateType,
			   Remark,
			   SMSRemark,
               FollowBy,
               UpdBy,
               UpdDT,
               StartDT,
               EndDT,
			   PitStatus,
			   CustNickName,
			   CapitalAmt, -- added on 18/02/2020
			   ChangeSeatType, -- added on 18/02/2020
			   CustBirthDate, -- added on 29/06/2020
			   CustType -- added on 29/06/2020
			   FROM @sOrgPitTranLog

		UPDATE swptl 
		SET swptl.TableRID =  spts.TableRID,
		swptl.SeatType = spts.SeatType,
		swptl.SeatID = spts.SeatID,
		swptl.TmpTableAmt = ISNULL(sptr.TmpTableAmt, swptl.TmpTableAmt),
		swptl.FollowBy = spts.FollowBy,
		swptl.UpdBy = spts.UpdBy,
		swptl.UpdDT = spts.UpdDT,
		swptl.ChangeSeatType = CASE WHEN @pIsConfirm = '' THEN 'A' ELSE @pIsConfirm END 
		FROM @sNewPitTranLog swptl
		INNER JOIN #sPitTranSeat spts ON spts.PitTranRID = swptl.PitTranRID
		LEFT JOIN #sPitTranRoll sptr ON sptr.PitTranRID = swptl.PitTranRID AND sptr.RecStatus = 'A'
		WHERE spts.RecStatus = 'A'
                     
		

		SET @sOrgXMLStr = (SELECT tempXML.RowID,
									  tempXML.PitTranRID,
                                      tempXML.CompNo,
                                      tempXML.CageCodeIn,
                                      tempXML.AgentCodeIn,
                                      tempXML.UUID,
                                      tempXML.PitAuthType,
                                      tempXML.AgentType,
                                      tempXML.TableRID,
                                      tempXML.SeatType,
                                      tempXML.SeatID,
									  tempXML.SeatStatus,
                                      tempXML.CapitalRemark,
                                      tempXML.LeaveRemark,
                                      tempXML.CurrCode,
                                      tempXML.WinLoss,
                                      tempXML.RollingAmt,
                                      tempXML.TableAmt,
                                      tempXML.TmpTableAmt,
                                      tempXML.TableUpAmt,
                                      tempXML.AuthName,
                                      tempXML.CustName,
									  tempXML.FromFollowBy,
									  tempXML.ToFollowBy,
                                      tempXML.OperateType,
									  tempXML.Remark,
									  tempXML.SMSRemark,
                                      tempXML.FollowBy,
                                      tempXML.UpdBy,
                                      tempXML.UpdDT,
                                      tempXML.StartDT,
                                      tempXML.EndDT,
									  tempXML.PitStatus,
									  tempXML.CustNickName,
									  tempXML.CapitalAmt, -- added on 18/02/2020
									  tempXML.ChangeSeatType, -- added on 18/02/2020
									  tempXML.CustBirthDate, -- added on 29/06/2020
									  tempXML.CustType -- added on 29/06/2020
									  FROM @sOrgPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			

			SET @sLogXMLStr = (SELECT tempXML.RowID,
									  tempXML.PitTranRID,
                                      tempXML.CompNo,
                                      tempXML.CageCodeIn,
                                      tempXML.AgentCodeIn,
                                      tempXML.UUID,
                                      tempXML.PitAuthType,
                                      tempXML.AgentType,
                                      tempXML.TableRID,
                                      tempXML.SeatType,
                                      tempXML.SeatID,
									  tempXML.SeatStatus,
                                      tempXML.CapitalRemark,
                                      tempXML.LeaveRemark,
                                      tempXML.CurrCode,
                                      tempXML.WinLoss,
                                      tempXML.RollingAmt,
                                      tempXML.TableAmt,
                                      tempXML.TmpTableAmt,
                                      tempXML.TableUpAmt,
                                      tempXML.AuthName,
                                      tempXML.CustName,
									  tempXML.FromFollowBy,
									  tempXML.ToFollowBy,
                                      tempXML.OperateType,
									  tempXML.Remark,
									  tempXML.SMSRemark,
                                      tempXML.FollowBy,
                                      tempXML.UpdBy,
                                      tempXML.UpdDT,
                                      tempXML.StartDT,
                                      tempXML.EndDT,
									  tempXML.PitStatus,
									  tempXML.CustNickName,
									  tempXML.CapitalAmt, -- added on 18/02/2020
									  tempXML.ChangeSeatType, -- added on 18/02/2020
									  tempXML.CustBirthDate, -- added on 29/06/2020
									  tempXML.CustType -- added on 29/06/2020
									  FROM @sNewPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			



			EXEC spa.ProcessPitTranLog @pXML = @sLogXMLStr,      -- xml
			                           @pOldXML = @sOrgXMLStr,   -- xml
			                           @pActionType = 'I', -- char(1)
			                           @pMainCompNo = @pMainCompNo,  -- int
			                           @pNonceToken = NULL, -- varchar(64)
			                           @pRtnRowID = 0,    -- bigint
			                           @pErrCode = @pErrCode OUTPUT , -- int
									   @pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END		
			END
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END

		SELECT 
			pts.RowID,
            pts.PitTranRID,
            pts.CrtTimestamp,
			@sCageCodeIn AS CageCodeIn,
            pts.TableRID,
            pts.SeatType,
            pts.OccupiedTable,
			pts.OccupiedRoom, -- added on 10/10/2019
            pts.SeatID,
            pts.IsTableUp,
            pts.TableUpAmt,
            pts.FollowBy,
            pts.RecStatus,
            pts.UUID,
            pts.UpdBy,
            pts.UpdDT 
		FROM dbo.PitTranSeat pts 
		WHERE 
			pts.PitTranRID = @pPitTranRID
			AND pts.RecStatus IN ('A', 'P')

		
		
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
  		EXEC spa.WriteErrorLog @sCompNo, @sCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sPitTranSeat') IS NOT NULL 
		DROP TABLE #sPitTranSeat

	IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL 
		DROP TABLE #sPitTranSMS

	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
		DROP TABLE #sPitTranRoll

	IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL 
		DROP TABLE #sWinLoss

	IF OBJECT_ID('tempdb..#sTmpPitTranSeat') IS NOT NULL 
		DROP TABLE #sTmpPitTranSeat


END


GO
