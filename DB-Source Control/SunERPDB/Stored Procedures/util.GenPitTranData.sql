SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[GenPitTranData]
	@pRollTranNo		VARCHAR(14),
	@pXML				XML,
	@pXMLCapital		XML,
	@pXMLCust			XML,   
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN


--DECLARE @p6 bigint
--set @p6=0
--declare @p7 nvarchar(max)
--set @p7=N''
--exec util.GenPitTranData @pRollTranNo=N'10000000010078',@pXML=N'<DataSet><Record PitDate="2019-03-26T00:00:00Z" CheckInDT="2019-03-27T10:58:00Z" CheckOutPitDate="2019-03-27T00:00:00Z" CheckOutDT="0001-01-01T00:00:00Z" PitAuthType="BOSS" AgentType="GAMBLERS" OperateType="" TableRID="0" SeatType="" SeatID="0"></Record></DataSet>',@pXMLCapital=N'<DataSet><Record RecType="CAPITAL" LeaveAction="" Amt="100.000000" AmtType="C" SeqNo="1"></Record><Record RecType="CAPITAL" LeaveAction="" Amt="300.000000" AmtType="C" SeqNo="2"></Record></DataSet>',@pXMLCust=N'<DataSet><Record CustType="BOSS" CustName="John Lau" NickName="John"></Record></DataSet>',@pTestMode=0,@pErrCode=@p6 output,@pErrMsg=@p7 output
--select @p6, @p7

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.

	SET NOCOUNT ON;
	DECLARE
	@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
	@sUpdBy				BIGINT = 1000000000,
	@sBeginTranCount	INT   = 0,
	@sXML_Tran			XML,
	@sXML_Roll			XML,
	@sXML_Seat          XML,
	@sXML_Cust          XML,
	@sXML_Capital       XML,
	@sPitTranRID		BIGINT,
	@sPitDate			DATE,
    @sMaxPitdate		DATE,
	@sCurrPitDate		DATE,
	@sUUID              VARCHAR(30),
	@sCompNo			INT,
	@sCageCodeIn        VARCHAR(14),
	@sAgentLineGrp		NVARCHAR(10),
	@sTableName			VARCHAR(30) = 'PitTran'
    
	

    DECLARE @PitTranRowId TABLE
    (
        PitTranRowID BIGINT
    );

	 DECLARE @vDataSet_SetPitTran TABLE
    (
        PitDate			DATE,
        CheckInDT		DATETIME2(7),
		CheckOutPitDate DATE,
		CheckOutDT		DATETIME2(7),
		PitAuthType     VARCHAR(10),
        AgentType       VARCHAR(15),
		OperateType     VARCHAR(5),
		TableRID		BIGINT,
		SeatType		varchar(5),
		SeatID			INT
    );

	 DECLARE @vDataSet_SetPitTranCapital TABLE
    (	
        RecType      VARCHAR(10),
        LeaveAction  VARCHAR(10),
        Amt          NUMERIC(18, 4),
        AmtType      VARCHAR(10),
		SeqNo		 INT
    );

	
	 --DECLARE @vDataSet_SetPitTranSeat TABLE
  --  (
  --      TableRID  BIGINT,
		--SeatType  varchar(5),
		--SeatID   INT
  --  );

	DECLARE @vDataSet_SetPitTranCust TABLE
    (
        CustType    VARCHAR(10),
		CustName    NVARCHAR(50),
    	NickName    NVARCHAR(50),
		IsCust		CHAR(1)
	);


	CREATE TABLE #sPitTran
	(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		PitDate DATE,
		CheckInDT DATETIME2(7),
		CheckOutPitDate DATE,
		CheckOutDT DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		PitAuthType VARCHAR(10),
		AgentType VARCHAR(15),
		MDAgentType VARCHAR(15),
		RollTranNo VARCHAR(14),
		AgentStaffName NVARCHAR(50),
		CurrCode VARCHAR(3),
		ChipCode VARCHAR(10),
		PlayType VARCHAR(10),
		FxRate NUMERIC(12, 6),
		OperateType VARCHAR(5),
		RouteUsrID VARCHAR(50),
		Remark NVARCHAR(500),
		SMSRemark NVARCHAR(500),
		AdmissionID BIGINT,
		RecStatus CHAR(1),
		IsNextShiftCheckIn CHAR(1),
		IsNextShiftCheckOut CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
	);
	
	CREATE TABLE #sPitTranRoll
	(
		RowID BIGINT,
		PitTranRID BIGINT,
		PitDate DATE,
		Rolling NUMERIC(18, 4),
		WinLoss NUMERIC(18, 4),
		TmpTableAmt NUMERIC(18, 4),
		TableAmt NUMERIC(18, 4),
		UUID VARCHAR(30),
		RecStatus CHAR(1),
		IsShiftSum CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
	);

	CREATE TABLE #sPitTranCapital
	(
		RowID BIGINT,
		PitTranRID BIGINT,
		SeqNo INT,
		PitDate DATE,
		RecType varchar(10),
		LeaveAction varchar(10),
		Amt numeric(18, 4),
		AmtType varchar(10),
		IsAddCapital char(1),
		RecStatus char(1),
		UUID varchar(30),
		UpdBy bigint,
		UpdDT datetime2(7),
		VoidUUID varchar(30),
		VoidBy bigint,
		VoidDT datetime2(7)
	)
	
	CREATE TABLE #sPitTranCust
	(
	RowID BIGINT,
	PitTranRID BIGINT,
	CustType varchar(10),
	ReferRID BIGINT,
	CustName nvarchar(50),
	NickName nvarchar(50),
	CustRemark nvarchar(500),
	IsCust		CHAR(1),
	UpdBy bigint,
	UpdDT datetime2(7)
	)


	CREATE TABLE #sERollTran
	(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		AgentCodeIn VARCHAR(14),
		RollTranNo VARCHAR(14),
		AgentStaffName NVARCHAR(50),
		CurrCode VARCHAR(3),
		ChipCode VARCHAR(10),
		PlayType VARCHAR(10),
		FxRate NUMERIC(12, 6),
		Rolling NUMERIC(18, 4),
		WinLoss NUMERIC(18, 4),
		wStatus	CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
	);

	CREATE TABLE #sPitTranSeat (
	RowID BIGINT,
	PitTranRID BIGINT,
	TableRID BIGINT,
	SeatType varchar(5),
	OccupiedTable char(1),
	SeatID INT,
	IsTableUp char(1),
	TableUpAmt numeric(18, 4),
	FollowBy BIGINT,
	RecStatus char(1),
	UUID varchar(30),
	UpdBy BIGINT,
	UpdDT datetime2(7)
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetPitTran
	(
	    PitDate,
	    CheckInDT,
	    CheckOutPitDate,
	    CheckOutDT,
	    PitAuthType,
	    AgentType,
	    OperateType,
	    TableRID,
	    SeatType,
	    SeatID
	)
	    SELECT
        PitDate = T.tmp.value('@PitDate', 'DATE'),
        CheckInDT = T.tmp.value('@CheckInDT', 'DATETIME2(7)'),
        CheckOutPitDate = T.tmp.value('@CheckOutPitDate', 'DATE'),
        CheckOutDT = T.tmp.value('@CheckOutDT', 'DATETIME2(7)'),
        PitAuthType = T.tmp.value('@PitAuthType', 'VARCHAR(10)'),
        AgentType = T.tmp.value('@AgentType', 'VARCHAR(15)'),
	    OperateType = T.tmp.value('@OperateType', 'VARCHAR(5)'),
		TableRID = T.tmp.value('@TableRID', 'bigint'),
		SeatType = T.tmp.value('@SeatType', 'VARCHAR(5)'),
		SeatID = T.tmp.value('@SeatID', 'int')
    FROM @pXML.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@PitDate', 'DATE') IS NOT NULL;

	INSERT INTO @vDataSet_SetPitTranCapital
	(
	    RecType,
	    LeaveAction,
	    Amt,
	    AmtType,
		SeqNo
	)
	SELECT
    RecType = T.tmp.value('@RecType', 'VARCHAR(10)'),
    LeaveAction = T.tmp.value('@LeaveAction', 'VARCHAR(10)'),
    Amt = T.tmp.value('@Amt', 'numeric(18, 4)'),
    AmtType = T.tmp.value('@AmtType', 'VARCHAR(10)'),
	SeqNo = T.tmp.value('@SeqNo', 'INT')
    FROM @pXMLCapital.nodes('/DataSet/Record') T(tmp)
    WHERE
        T.tmp.value('@RecType', 'VARCHAR(10)') IS NOT NULL;

	
	INSERT INTO @vDataSet_SetPitTranCust
	(
	    CustType,
	    CustName,
	    NickName,
		IsCust
	)
	SELECT
    CustType = T.tmp.value('@CustType', 'varchar(10)'),
    CustName = T.tmp.value('@CustName', 'NVARCHAR(50)'),
    NickName = T.tmp.value('@NickName', 'NVARCHAR(50)'),
	IsCust = T.tmp.value('@IsCust', 'CHAR(1)')
    FROM @pXMLCust.nodes('/DataSet/Record') T(tmp)
    WHERE
    T.tmp.value('@CustType', 'varchar(10)') IS NOT NULL;

	INSERT INTO #sERollTran
	(
		RowID,
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		RollTranNo,
		AgentStaffName,
		CurrCode,
		ChipCode,
		PlayType,
		FxRate,
		wStatus,
		UpdBy,
		UpdDT
	)
	SELECT RowID,
		   wCompNo,
		   wCageCodeIn,
		   wAgentCodeIn,
		   wTranNo,
		   wAgentStaffName,
		   wCurrCode,
		   wChipCode,
		   wPlayType,
		   wFxRate,
		   wStatus,
		   wUpdBy,
		   @sUpdDt
	FROM RollsMary.dbo.eRollTran
	WHERE wTranNo = @pRollTranNo;
	


	INSERT INTO #sPitTran
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    CheckInDT,
	    CheckOutPitDate,
	    CheckOutDT,
	    AgentCodeIn,
	    PitAuthType,
	    AgentType,
	    MDAgentType,
	    RollTranNo,
	    AgentStaffName,
	    CurrCode,
	    ChipCode,
	    PlayType,
	    FxRate,
	    OperateType,
	    RouteUsrID,
	    Remark,
	    SMSRemark,
	    AdmissionID,
	    RecStatus,
	    IsNextShiftCheckIn,
	    IsNextShiftCheckOut,
	    UpdBy,
	    UpdDT
	)
	SELECT 0,
		   ert.wCompNo,
		   ert.wCageCodeIn,
		   vdsspt.PitDate,
		   vdsspt.CheckInDT,
		   CASE WHEN ISDATE(CAST(vdsspt.CheckOutPitDate AS VARCHAR(10))) = 0 THEN NULL ELSE vdsspt.CheckOutPitDate END AS CheckOutPitDate,
           CASE WHEN ISDATE(CAST(vdsspt.CheckOutDT AS VARCHAR(10))) = 0 THEN NULL ELSE vdsspt.CheckOutDT END AS CheckOutDT,
		   ert.wAgentCodeIn,
		   vdsspt.PitAuthType,
		   vdsspt.AgentType,
		   '',
		   ert.wTranNo,
		   ISNULL(ert.wAgentStaffName, ''),
		   ISNULL(ert.wCurrCode, ''),
		   ISNULL(ert.wChipCode, ''),
		   ISNULL(ert.wPlayType, ''),
		   ISNULL(ert.wFxRate, 0),
		   CASE WHEN ISNULL(ert.wRefNoOperate, '') <> '' THEN 'OP' ELSE vdsspt.OperateType END,
		   '',
		   '',
		   '',
		   0,
		   CASE WHEN ISDATE(CAST(vdsspt.CheckOutPitDate AS VARCHAR(10))) = 0 THEN 'A' ELSE 'T' END,
		   'N',
		   'N', 
		   @sUpdBy, 
		   @sUpdDt
	FROM RollsMary.dbo.eRollTran ert
	inner JOIN @vDataSet_SetPitTran vdsspt ON 1 = 1
	WHERE ert.wTranNo = @pRollTranNo;

	SELECT @sCompNo = CompNo , @sCageCodeIn = CageCodeIn FROM #sERollTran
	SET @sUUID = Rollsmary.dbo.fnGetGuid(@sCompNo, 'PIT');

	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		 IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		--checking 
		IF (
		SELECT COUNT(1) FROM #sERollTran WHERE wStatus = 'C'
		) = 0
		BEGIN
        SET @pErrCode = 1;
        SET @pErrMsg = N'轉碼卡尚未離場';
        RAISERROR(@pErrMsg, 11, 1);
		END;

		IF (SELECT COUNT(1) FROM #sERollTran 
		) = 0
		BEGIN
        SET @pErrCode = 1;
        SET @pErrMsg = N'此轉碼卡沒有記錄';
        RAISERROR(@pErrMsg, 11, 1);
		END;


		 SET @sXML_Tran = '';
    SELECT @sXML_Tran = (
        SELECT
            spt.RowID,
            spt.CompNo,
            spt.CageCodeIn,
            spt.PitDate,
            spt.CheckInDT,
			spt.CheckOutPitDate,
            spt.CheckOutDT,
            spt.AgentCodeIn,
            spt.PitAuthType,
            spt.AgentType,
            spt.MDAgentType,
            spt.RollTranNo,
            spt.AgentStaffName,
            spt.CurrCode,
            spt.ChipCode,
            spt.PlayType,
            spt.FxRate,
            spt.OperateType,
            spt.RouteUsrID,
            spt.Remark,
            spt.SMSRemark,
            spt.AdmissionID,
            spt.RecStatus,
			spt.IsNextShiftCheckIn,
			spt.IsNextShiftCheckOut,
            spt.UpdBy,
            @sUpdDT AS UpdDT
        FROM #sPitTran AS spt
        FOR XML RAW('Record'), ROOT('DataSet')
    );
			
		INSERT INTO @PitTranRowId ( PitTranRowID )
        EXEC spa.SetPitTran
            @pXML = @sXML_Tran,               -- xml
            @pActionType = 'I', --char
            @pMainCompNo = @sCompNo,      -- int
            @pTestMode = @pTestMode,          --int
            @pNonceToken = '',                -- varchar(64)
            @pErrCode = @pErrCode OUTPUT,     -- int
            @pErrMsg = @pErrMsg OUTPUT;       -- nvarchar(200)
        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

		SELECT @sPitTranRID = PitTranRowID FROM @PitTranRowId


	--PitTranRoll
	--睇返佢玩左幾多日, 一日一條PitTranRoll
	--如果仲在場, 就拎返現更黎睇

	SELECT @sCurrPitDate = PitDate
	FROM dbo.PitShift 
	WHERE EndDT = dbo.fnShiftCurrEndDT() AND CompNo = @sCompNo AND CageCodeIn = @sCageCodeIn

	SELECT @sPitDate = PitDate, @sMaxPitdate = ISNULL(CheckOutPitDate, @sCurrPitDate)
	FROM #sPitTran

	;WITH ctePitDateList AS (
	SELECT  TOP (DATEDIFF(DAY, @sPitDate, @sMaxPitdate) + 1) PitDate = DATEADD(DAY, ROW_NUMBER() OVER(ORDER BY a.object_id) - 1, @sPitDate),
		@sPitTranRID AS PitTranRID
	FROM  sys.all_objects a
	)


	INSERT INTO #sPitTranRoll
	(
		RowID,
		PitTranRID,
		PitDate,
		Rolling,
		WinLoss,
		TmpTableAmt,
		TableAmt,
		UUID,
		RecStatus,
		IsShiftSum,
		UpdBy,
		UpdDT
	)
		SELECT 0,
		@sPitTranRID,
		cpdl.PitDate,
		0,
		0,
		0, 
		0,
		@sUUID,
		CASE WHEN cpdl.PitDate = @sMaxPitdate THEN 'A' ELSE 'T' END,
		CASE WHEN cpdl.PitDate = @sMaxPitdate THEN 'N' ELSE 'Y' END,
		@sUpdBy, 
		@sUpdDt
		FROM ctePitDateList cpdl
		

		 SET @sXML_Roll = '';
            SELECT
                @sXML_Roll = (
                    SELECT
                        sptr.RowID,
                        sptr.PitTranRID,
                        sptr.PitDate,
                        sptr.Rolling,
                        sptr.WinLoss,
                        sptr.TableAmt,
                        sptr.TmpTableAmt,
                        sptr.UUID,
                        sptr.RecStatus,
                        sptr.IsShiftSum,
                        sptr.UpdBy,
                        sptr.UpdDT,
                        'I' AS RecordState
                    FROM #sPitTranRoll sptr
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPitTranRoll
                @pXML = @sXML_Roll,           -- xml
                @pMainCompNo = @sCompNo,  -- int
                @pTestMode = @pTestMode,      --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
		
		--PitTranCapital
		INSERT INTO #sPitTranCapital
		(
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
		    VoidDT
		)
		SELECT 0,
			   @sPitTranRID,
			   vdssptc.SeqNo,
			   @sPitDate,
			   vdssptc.RecType,
			   vdssptc.LeaveAction,
			   vdssptc.Amt,
			   vdssptc.AmtType,
			   CASE WHEN vdssptc.RecType = 'CAPITAL' THEN 'Y' ELSE 'N' END,
			   'A',
			   @sUUID,
			   @sUpdBy,
			   @sUpdDt,
			   '',
			   @sUpdBy,
			   @sUpdDt
		FROM @vDataSet_SetPitTranCapital vdssptc;

		SET @sXML_Capital = '';
            SELECT
                @sXML_Capital = (
                    SELECT
                        sptc2.RowID,
                        sptc2.PitTranRID,
                        sptc2.SeqNo,
                        sptc2.PitDate,
                        sptc2.RecType,
                        sptc2.LeaveAction,
                        sptc2.Amt,
                        sptc2.AmtType,
                        sptc2.IsAddCapital,
                        sptc2.RecStatus,
                        sptc2.UUID,
                        sptc2.UpdBy,
                        sptc2.UpdDT,
                        sptc2.VoidUUID,
                        sptc2.VoidBy,
                        sptc2.VoidDT,
                        'I' AS RecordState
                    FROM #sPitTranCapital AS sptc2
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPitTranCapital
                @pXML = @sXML_Capital,        -- xml
                @pMainCompNo = @sCompNo,  -- int
                @pTestMode = @pTestMode,      --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

			--PitTranSeat

			INSERT INTO #sPitTranSeat
			(
			    RowID,
			    PitTranRID,
			    TableRID,
			    SeatType,
			    OccupiedTable,
			    SeatID,
			    IsTableUp,
			    TableUpAmt,
			    FollowBy,
			    RecStatus,
			    UUID,
			    UpdBy,
			    UpdDT
			)
			SELECT
                0 AS RowID,
                @sPitTranRID,
                vdsspt.TableRID,
                vdsspt.SeatType,
                'N' AS OccupiedTable,
                vdsspt.SeatID,
                'N' AS IsTableUp,
                0 AS TableUpAmt,
                0 As FollowBy,
                'A' AS RecStatus,
                @sUUID AS UUID,
                @sUpdBy As UpdBy,
                @sUpdDt As UpdDT
            FROM @vDataSet_SetPitTran vdsspt
			
			SET @sXML_Seat = '';
            SELECT
                @sXML_Seat = (
                    SELECT
                       RowID,
                       PitTranRID,
                       TableRID,
                       SeatType,
                       OccupiedTable,
                       SeatID,
                       IsTableUp,
                       TableUpAmt,
                       FollowBy,
                       RecStatus,
                       UUID,
                       UpdBy,
                       UpdDT,
					   'I' AS RecordState
					    FROM #sPitTranSeat
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPitTranSeat
                @pXML = @sXML_Seat,           -- xml
                @pMainCompNo = @sCompNo,  -- int
                @pTestMode = @pTestMode,      --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
		
			-- PitTranCust
			INSERT INTO #sPitTranCust
			(
				RowID,
				PitTranRID,
				CustType,
				ReferRID,
				CustName,
				NickName,
				CustRemark,
				IsCust,
				UpdBy,
				UpdDT
			)
			SELECT 0,
				   @sPitTranRID,
				   vdssptc.CustType,
				   0,
				   vdssptc.CustName,
				   vdssptc.NickName,
				   '',
				   vdssptc.IsCust,
				   @sUpdBy,
				   @sUpdDt
			FROM @vDataSet_SetPitTranCust vdssptc;

			 SET @sXML_Cust = '';
            SELECT
                @sXML_Cust = (
                    SELECT
                        sptc.RowID,
                        sptc.PitTranRID,
                        sptc.CustType,
                        sptc.ReferRID,
                        sptc.CustName,
                        sptc.NickName,
						sptc.CustRemark,
						sptc.IsCust,
                        sptc.UpdBy,
                        sptc.UpdDT,
                        'I' AS RecordState
                    FROM #sPitTranCust sptc
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
	


            EXEC spa.SetPitTranCust
                @pXML = @sXML_Cust,           -- xml
                @pMainCompNo = @sCompNo,  -- int
                @pTestMode = @pTestMode,      --int
                @pNonceToken = '',            -- varchar(64)
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode > 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

		 --Syn Record To Other LineGrp , AgentLineGrp = V 先Syn
		 SELECT @sAgentLineGrp = ma.wLineGrp 
		 FROM RollsMary.dbo.mAgent ma
		 INNER JOIN #sPitTran spt ON spt.AgentCodeIn = ma.wAgentCodeIn
		 IF @sAgentLineGrp = 'V' BEGIN
		 EXEC RollsMary.spa.SynRecToOthLineGrp @pCompMainNo = @sCompNo ,             -- int
											   @pTableName = @sTableName ,             -- varchar(100)
											   @pRowId = @sPitTranRID ,                  -- bigint
											   @pActionType = 'I' ,            -- varchar(10)
											   @pAgentLineGrp = @sAgentLineGrp ,         -- nvarchar(10)
											   @pSyncType = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'     -- varchar(10)
											   @pIsPostNow = 0 ,           -- bit
											   @pErrCode = @pErrCode OUTPUT , -- int
											   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			 IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
		END


	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END

		-- return PitTranRID
		SELECT RowID AS PitTranRID, CageCodeIn FROM dbo.pittran WHERE RowID = @sPitTranRID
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
  		EXEC spa.WriteErrorLog @sCompNo, @sCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sERollTran') IS NOT NULL 
		DROP TABLE #sERollTran
	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL 
		DROP TABLE #sPitTran
	IF OBJECT_ID('tempdb..#sPitTranCapital') IS NOT NULL 
		DROP TABLE #sPitTranCapital
	IF OBJECT_ID('tempdb..#sPitTranCust') IS NOT NULL 
		DROP TABLE #sPitTranCust
	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
		DROP TABLE #sPitTranRoll
	IF OBJECT_ID('tempdb..#sPitTranSeat') IS NOT NULL 
		DROP TABLE #sPitTranSeat

END








GO
