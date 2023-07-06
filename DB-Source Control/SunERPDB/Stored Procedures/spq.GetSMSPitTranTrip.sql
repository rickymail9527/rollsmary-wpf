SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSPitTranTrip]
(
    /*場面開場, 離場SMS*/
    /*
		exec spq.GetSMSPitTranTrip 10000000045736, '20190610171820110_1000_PIT', 0

		*/
    @pRowID AS   BIGINT = 0,
    @pUUID AS    VARCHAR(30) = '',
    @pTripRid AS BIGINT OUTPUT,
	@pSkipSPCall BIT = 0 --avoid the sql server error when a sp calls this call and then calls other sp
)
AS

--DECLARE @pRowID AS BIGINT = 27000000075627,
--        @pUUID AS VARCHAR(30) = '20200413135011750_2700_PIT',
--        @pTripRid AS BIGINT,
--		@pSkipSPCall BIT = 0;

BEGIN
    SET NOCOUNT ON;

    -- Jay: Gonna check back to use main db to ensure data exists, remove following block in next update
    --IF EXISTS
    --(
    --    SELECT *
    --    FROM sys.servers
    --    WHERE name = N'RMDB-RLM-DB01'
    --          AND catalog = 'Rollsmary'
    --)
    --BEGIN
    --    EXEC [RMDB-RLM-DB01].SUNERP.spq.GetSMSPitTranTrip @pRowID,
    --                                                       @pUUID,
    --                                                       @pTripRid OUTPUT;
    --    RETURN;
    --END;
    
    --PRINT dbo.fnUTC8Now();

	DECLARE @sRtn TABLE
	(
		RowID                    BIGINT,
		TripRid                  BIGINT,
		TripTitle                NVARCHAR(30),
		TripStartDateTime        DATETIME2(7),
		TripEndDateTime          DATETIME2(7),
		TripPlayType             NVARCHAR(10),
		TripType                 VARCHAR(10),
		TripRemark               NVARCHAR(200),
		TripStatus               CHAR(1),
		LastTripRid              BIGINT,
		AgentCodeIn              VARCHAR(14),
		AgentCode                NVARCHAR(20),
		AgentCode_Display        NVARCHAR(30),
		AgentName                NVARCHAR(50),
		AgentNickName            NVARCHAR(40),
		AgentWrittenLang         VARCHAR(50),
		CustName                 NVARCHAR(50),
		RollCount                INT,
		IsCageFirst              VARCHAR(1),
		IsGrpFirst               VARCHAR(1),
		Capital                  NUMERIC(18, 4),
		CurrCode                 VARCHAR(3),
		CustWinLoss              NUMERIC(18, 4),
		CustWinLossHKD           NUMERIC(18, 4),
		RecStatus                VARCHAR(1),
		StartTime                DATETIME2(7),
		EndTime                  DATETIME2(7),
		RealStartTime            DATETIME2(7),
		RealEndTime              DATETIME2(7),
		ThisWinLoss              NUMERIC(18, 4),
		WinLoss                  NUMERIC(18, 4),
		Rolling                  NUMERIC(18, 4),
		DailyClientCount         INT,
        DailyTtlClientCount      INT,
        TtlAgentCount            INT,
        VIPCount                 INT,
        VVIPCount                INT,
        ShareCount               INT,
        OtherCount               INT,
		DaysAfterLastCheckIn     INT,
		DaysAfterLastCheckInComp NVARCHAR(30),
		DaysAfterLastCheckInDate DATETIME2(7),
		PlayType                 VARCHAR(10),
		DaysAfterAgentCreated    INT,
		Country                  NVARCHAR(100),
		Province                 NVARCHAR(20),
		City                     NVARCHAR(20),
		County                   NVARCHAR(20),
		Street                   NVARCHAR(20),
		CRMAgentIdentity         VARCHAR(20),
		FinishAdviceComplaint    INT,
		TotalAdviceComplaint     INT,
		TotalRolling             NUMERIC(18, 4),
		TotalWinLoss             NUMERIC(18, 4),
		MaxRollingKey            NUMERIC(18, 4),
		LastTripStartDateTime    DATETIME2,
		LastTripEndDateTime      DATETIME2,
		LastTripCapital          NUMERIC(18, 4),
		LastTripWinLoss          NUMERIC(18, 4),
		LastTripRolling          NUMERIC(22, 4),
		GiftAmount               NUMERIC(18, 4),
		LastGiftAmount           NUMERIC(18, 4),
		AdviceComplaintType      VARCHAR(30),
		AdviceComplaintRowID     BIGINT,
		GiftRid                  BIGINT,
		LastGiftRid              BIGINT,
		ContactRemark            NVARCHAR(4000),
		OnSiteRemark             NVARCHAR(4000),
		CustRemark               NVARCHAR(500),
		OnSiteContactDatetime    DATETIME2(7),
		OnSiteUsrCName           NVARCHAR(30),
		OnSiteUsrId              VARCHAR(15),
		FollowContactDatetime    DATETIME2(7),
		FollowUsrCName           NVARCHAR(30),
		FollowUsrId              VARCHAR(15),
		FollowTeam               NVARCHAR(30),
		IsAbsent                 CHAR(1),
		AbsentRemark             NVARCHAR(3800),
		BPlayRefNo               VARCHAR(15),
		BPlayAgentPortionStr     NVARCHAR(300),
		ThisRolling              NUMERIC(18, 4),
		OperateType              VARCHAR(5),
		SuggestCompAmt           NUMERIC(18, 4),
		InputType                VARCHAR(10),
		CheckInSMS               CHAR(1),
		CheckOutSMS              CHAR(1),
		EditSMS                  CHAR(1),
		AddCapitalSMS            CHAR(1),
		PotentialSMS             CHAR(1),
		FollowSMS                CHAR(1),
		ThisCompNo               INT,
		ThisCageCodeIn           VARCHAR(14),
		IsHighValued             VARCHAR(1),
		IsStar                   VARCHAR(1),
		IsCredit                 VARCHAR(1),
		SourceType               NVARCHAR(30),
		SourceLocation           NVARCHAR(50),
		AccountType              VARCHAR(15),
		LevelType                NVARCHAR(15),
		CompNo                   INT,
		LineGrpCompCName         NVARCHAR(40),
		CustAgentType            VARCHAR(15),
		PitAuthType              VARCHAR(10),
		CustType                 VARCHAR(10),
		RollTranNo               VARCHAR(14),
		IsHiddenPlay			 CHAR(1)
	);
    --SELECT * FROM @sRtn sr;
    --RETURN;

    DECLARE @sAgentCodeIn VARCHAR(14),
            @sAgentCode NVARCHAR(20),
            @sAgentCode_Display NVARCHAR(30),
            @sAgentName NVARCHAR(50),
            @sAgentNickName NVARCHAR(40),
			@sAgentLineGrp	NVARCHAR(10),
            @sUpAgentCode_Display NVARCHAR(30) = '',
            @sUpAgentName NVARCHAR(50) = '',
            @sRollCount INT,
            @sThisMthRolling NUMERIC(22, 4) = 0,
            @sCredit NUMERIC(18, 4) = 0,
            @sOutStanding NUMERIC(18, 4) = 0,
            @sIsShare VARCHAR(1) = 'N',
            @sIsHighDeposit VARCHAR(1) = 'N',
            @sIsShareMth VARCHAR(1) = 'N',
            @sAccountType VARCHAR(15),
            @sAgentType NVARCHAR(50),
            @sAppliedBy NVARCHAR(50),
            @sLevelType NVARCHAR(15),
			@sIsCageFirst VARCHAR(1),
            @sIsGrpFirst VARCHAR(1),
            @sCapital NUMERIC(18, 4),
            @sOperateType VARCHAR(5) = '',
            @sThisWinLoss NUMERIC(18, 4),
            @sWinLoss NUMERIC(18, 4),
            @sRolling NUMERIC(18, 4),
			@sDailyClientCount INT,
            @sDailyTtlClientCount INT,
			@sTtlAgentCount INT,
            @sVVIPCount INT,
            @sVIPCount INT,
            @sShareCount INT,
            @sOtherCount INT,
            @sTotalWinLoss NUMERIC(18, 4),
            @sTotalRolling NUMERIC(18, 4),
            @sMaxRollingKey NUMERIC(18, 4),
            @sThisMonthCageCount INT = 0,
            @sThisMonthGrpCount INT = 0,
            @sDaysAfterLastCheckIn INT,
            @sDaysAfterLastCheckInComp NVARCHAR(30),
            @sDaysAfterLastCheckInDate DATETIME2(7),
            @sYearMth VARCHAR(6),
            @sAgentPortionStr NVARCHAR(300) = '',
            @sAgentWrittenLang VARCHAR(50) = '',
            @sDaysAfterAgentCreated INT,
            @sCountry NVARCHAR(100),
            @sProvince NVARCHAR(20),
            @sCity NVARCHAR(20),
            @sCounty NVARCHAR(20),
            @sStreet NVARCHAR(20),
            @sAgentIdentity VARCHAR(20),
            @sFinishAdviceComplaint INT,
            @sTotalAdviceComplaint INT,
            @sLastTripWinLoss NUMERIC(18, 4),
            @sLastTripCapital NUMERIC(18, 4),
            @sLastTripRolling NUMERIC(22, 4),
            @sGiftAmount NUMERIC(18, 4),
            @sLastGiftAmount NUMERIC(18, 4),
            @sAdviceComplaintType VARCHAR(30),
            @sAdviceComplaintRowID BIGINT,
            @sGiftRid BIGINT,
            @sLastGiftRid BIGINT,
            @sContactRemark NVARCHAR(3800),
            @sOnSiteRemark NVARCHAR(3800),
            @sOnSiteUsrId VARCHAR(15),
            @sOnSiteUsrCName NVARCHAR(30),
            @sOnSiteContactDatetime DATETIME2(7),
            @sFollowUsrId VARCHAR(15),
            @sFollowUsrCName NVARCHAR(30),
            @sFollowContactDatetime DATETIME2(7),
            @sFollowTeam NVARCHAR(30),
			@sIsAbsent CHAR(1),
			@sAbsentRemark NVARCHAR(3800),
            @sBPlayRefNo VARCHAR(15) = '',
            @sBPlayRowID AS BIGINT,
            @sBPlayDtlRowID AS BIGINT,
            @sThisRolling NUMERIC(18, 4),
            @pCompAmount NUMERIC(18, 4),
            @pThisMthCompAmount NUMERIC(18, 4),
            @sThisCompNo INT,
            @sThisCageCodeIn VARCHAR(14),
            @sIsHighValued VARCHAR(1) = 'N',
            @sIsStar VARCHAR(50) = 'N',
            @sIsCredit VARCHAR(1) = 'N',
			@sSourceType NVARCHAR(30),
			@sSourceLocation NVARCHAR(50), 
			@sStartDateTime DATETIME2(7),
			@sEndDateTime DATETIME2(7),
			@sLastCustWinLossTranBeforeTripRowID BIGINT,
            @sLastCustWinLossTranBeforeTripCheckInDT DATETIME2(7),
            @sLastCustWinLossTranBeforeTripCheckOutDT DATETIME2(7),
            @sLastCustWinLossTranBeforeTripTripRid BIGINT;

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sBPlayShareTelList TABLE
    (
        rowID              BIGINT,
        wBPlayTranRID      BIGINT,
        wAgentCName        NVARCHAR(50),
        wType              VARCHAR(5), -- A-Agent, U-Upper Agent, S is Share (佔成)
        wAgentCodeIn       VARCHAR(14),
        wShareCName        NVARCHAR(50),
        wTelSMS            NVARCHAR(1000),
        wIsSMSShowAllRatio VARCHAR(1),
        wIsSMSShowAgent    VARCHAR(1),
        wIsManagement      VARCHAR(1),
        wAgentPortionStr   NVARCHAR(100),
        wBPlayAgent        NVARCHAR(100),
        wCustomerCName     NVARCHAR(30)
    );

    -- For No Booking Trip
	DECLARE @sTmpCustWinLossTran TABLE
	(
		RowID           BIGINT,
		RollTranNo      VARCHAR(14),
		CheckInDT       DATETIME2(7),
		CheckOutDT      DATETIME2(7),
		RecStatus       CHAR(1),
		RollingAmt      NUMERIC(18, 4),
		CompNo          INT,
		OperateType     VARCHAR(5),
		UpdBy           BIGINT,
		CurrCode        VARCHAR(3),
		PlayType        VARCHAR(10),
		IsShareGame     CHAR(1),
		IsTableUp       CHAR(1),
		TableUpAmt      NUMERIC(18, 4),
		AgentType       VARCHAR(15),
		CustRemark      NVARCHAR(500),
		ShowSMSRemark   NVARCHAR(500),
		SMSRemark       NVARCHAR(500),
		CageCodeIn      VARCHAR(14),
		CustomerRid     BIGINT,
		PitDate         DATE,
		EndTime         DATETIME2(7),
		Winloss         NUMERIC(18, 4),
		RollTranSection INT,
		PitAuthType     VARCHAR(10)
	);

    DECLARE @sTmpPitTranCapital TABLE
    (
		SeqNo           INT,
		RecType         VARCHAR(10),
		LeaveActionCode VARCHAR(10),
		LeaveAction     NVARCHAR(50),
		Amt             NUMERIC(18, 4),
		DisplayTypeCode VARCHAR(10),
		DisplayType     NVARCHAR(50),
		RecCat          VARCHAR(3)
    );

	DECLARE @sAllCurrList TABLE
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	);

	DECLARE @sLastTripCustWinLossTran TABLE
	(
		[RowID] BIGINT,
		[RollTranNo] VARCHAR(14),
		[CheckInDT] DATETIME2(7),
		[CheckOutDT] DATETIME2(7),
		[RecStatus] CHAR(1),
		[Rolling] NUMERIC(18, 4),
		[CompNo] INT,
		[OperateType] VARCHAR(5),
		[UpdBy] BIGINT,
		[CurrCode] VARCHAR(3),
		[PlayType] VARCHAR(10),
		[IsShareGame] CHAR(1),
		[IsTableUp] CHAR(1),
		[TableUpAmt] NUMERIC(18, 4),
		[AgentType] VARCHAR(15),
		[CustRemark] NVARCHAR(500),
		[ShowSMSRemark] CHAR(1),
		[SMSRemark] [nvarchar](500),
		[CageCodeIn] VARCHAR(14),
		[CustomerRid] BIGINT,
		[PitDate] DATE,
		[WinLoss] NUMERIC(18, 4)
	);

	INSERT INTO @sAllCurrList
    SELECT fgcla.wCurrCode,
           fgcla.wCName,
           fgcla.wEName,
           fgcla.wFxRate,
           fgcla.wFxRateDivide,
           fgcla.wFxRate_Mth,
           fgcla.wFxRateDivide_Mth,
           fgcla.wToCurrCode,
           fgcla.wCurrCodeAvailable
    FROM Rollsmary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    DECLARE @sTripRid BIGINT,
			@slTripRid BIGINT,
            @sTripTitle NVARCHAR(30),
            @sTripStartDateTime DATETIME2(7),
            @sTripEndDateTime DATETIME2(7),
            @sTripPlayType VARCHAR(10),
            @sTripType VARCHAR(10),
            @sTripRemark NVARCHAR(200),
            @sTripStatus CHAR(1),
            @sLastTripRid BIGINT = 0;

    SET @sYearMth = Rollsmary.dbo.fnGetNowPeriodYearMonth(95);

    -----------------------------	

    BEGIN

        SELECT @sAgentCodeIn       = et.wAgentCodeIn,
               @pTripRid           = et.RowID,
               @slTripRid           = et.RowID,
               @sTripStartDateTime = et.wStartDateTime,
               @sTripEndDateTime   = et.wEndDateTime,
               @sTripPlayType      = et.wType
        FROM Rollsmary.dbo.eTripDtl    AS etd
        INNER JOIN Rollsmary.dbo.eTrip AS et
            ON et.RowID = etd.wTripRid
        WHERE etd.wTableName = 'PitTran'
              AND etd.wTableRid = @pRowID
              AND et.wType IN ( 'BOOKING', 'WALKIN' )
              AND etd.wStatus <> 'T';

		SET @sTripRid = ISNULL(@slTripRid, 0)
        -- No Booking Trip
        ;WITH ctePitTranRoll AS
        (
            SELECT ROW_NUMBER() OVER (ORDER BY ptr.UUID DESC) AS RN,
                   ptr.PitTranRID,
                   ptr.Rolling,
                   ptr.WinLoss
            FROM dbo.PitTranRoll AS ptr WITH (NOLOCK)
            WHERE ptr.UUID <= @pUUID
                  AND ptr.PitTranRID = @pRowID
        ),
             ctePitTranSeat AS
        (
            SELECT ROW_NUMBER() OVER (ORDER BY pts.UUID DESC) AS RN,
                   pts.IsTableUp,
                   pts.TableUpAmt,
                   pts.PitTranRID
            FROM dbo.PitTranSeat AS pts WITH (NOLOCK)
            WHERE pts.UUID <= @pUUID
                  AND pts.PitTranRID = @pRowID
        ),
             cteData AS
        (
            SELECT ecwlt.RowID,
                   ecwlt.RollTranNo,
                   ecwlt.CheckInDT,
                   ecwlt.CheckOutDT,
                   ecwlt.RecStatus,
                   ptr.Rolling                                 AS RollingAmt,
                   ecwlt.CompNo,
                   ecwlt.OperateType,
                   ecwlt.UpdBy,
                   ecwlt.CurrCode,
                   ecwlt.PlayType,
                   IIF(ecwlt.AgentType = 'GAMBLERS', 'Y', 'N') AS IsShareGame,
                   pts.IsTableUp,
                   pts.TableUpAmt,
                   ecwlt.AgentType,
                   ptc.CustRemark,
                   'Y'                                         AS ShowSMSRemark,
                   ecwlt.SMSRemark,
                   ecwlt.CageCodeIn,
                   ISNULL(c.RowID, 0)                          AS CustomerRid,
                   ecwlt.PitDate,
                   ecwlt.CheckOutDT                            AS EndTime,
                   ptr.WinLoss, 
				   ecwlt.RollTranSection,
				   ecwlt.PitAuthType
            FROM dbo.PitTran          AS ecwlt WITH (NOLOCK)
            LEFT JOIN ctePitTranRoll  AS ptr
                ON ptr.PitTranRID = ecwlt.RowID
                   AND ptr.RN = 1
            LEFT JOIN ctePitTranSeat  AS pts
                ON pts.PitTranRID = ecwlt.RowID
                   AND pts.RN = 1
            LEFT JOIN dbo.PitTranCust AS ptc WITH (NOLOCK)
                ON (
                       ptc.CustType IN ( 'CUST', 'WALKIN' )
                       AND ptc.PitTranRID = ecwlt.RowID
                       AND ecwlt.AgentType <> 'GAMBLERS'
                   )
                   OR
                   (
                       ptc.PitTranRID = ecwlt.RowID
                       AND ecwlt.AgentType = 'GAMBLERS'
					   AND ptc.IsCust = 'Y'
                   )
            LEFT JOIN dbo.Customer    AS c WITH (NOLOCK)
                ON c.RowID = ptc.ReferRID
            WHERE @sTripRid = 0
                  AND ecwlt.RowID = @pRowID
				  AND ecwlt.RecStatus <> 'D'
        )
        INSERT INTO @sTmpCustWinLossTran
        (
            RowID,
            RollTranNo,
            CheckInDT,
            CheckOutDT,
            RecStatus,
            RollingAmt,
            CompNo,
            OperateType,
            UpdBy,
            CurrCode,
            PlayType,
            IsShareGame,
            IsTableUp,
            TableUpAmt,
            AgentType,
            CustRemark,
            ShowSMSRemark,
            SMSRemark,
            CageCodeIn,
            CustomerRid,
            PitDate,
            EndTime,
            Winloss, 
			RollTranSection,
			PitAuthType
        )
        SELECT d.RowID,
               d.RollTranNo,
               d.CheckInDT,
               d.CheckOutDT,
               d.RecStatus,
               d.RollingAmt,
               d.CompNo,
               d.OperateType,
               d.UpdBy,
               d.CurrCode,
               d.PlayType,
               d.IsShareGame,
               d.IsTableUp,
               d.TableUpAmt,
               d.AgentType,
               d.CustRemark,
               d.ShowSMSRemark,
               d.SMSRemark,
               d.CageCodeIn,
               d.CustomerRid,
               d.PitDate,
               d.EndTime,
               d.WinLoss, 
			   d.RollTranSection,
			   d.PitAuthType
        FROM cteData AS d;
        --WHERE @sTripRid = 0

        SELECT @sContactRemark = emcn.wContactRemark,
               @sOnSiteRemark  = emcn.wOnSiteRemark
        FROM Rollsmary.dbo.eMDContactNotes AS emcn WITH (NOLOCK)
        WHERE @sTripRid = 0
              AND emcn.RowID = @pRowID;

        --SELECT * FROM @sTmpCustWinLossTran AS stcwlt;

        --WITH cteData AS
        --(
        --SELECT
        --ert.wAgentCodeIn,
        --ecwlt.wRealStartTime,
        --ecwlt.wRealEndTime
        --FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
        --INNER JOIN dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = ecwlt.wRollTranNo
        --WHERE @sTripRid = 0
        --  AND ecwlt.RowID = @pTableRid
        --  AND @pTableName = 'eCustWinLossTran'
        --UNION
        --SELECT
        --MAX(ert.wAgentCodeIn) AS wAgentCodeIn,
        --MIN(ecwlt.wRealStartTime) AS wRealStartTime,
        --MAX(ecwlt.wRealEndTime) AS wRealEndTime
        --FROM dbo.eMDContactNotes AS emcn WITH (NOLOCK)
        --INNER JOIN dbo.eRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = emcn.wRollTranNo
        --LEFT JOIN dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK) ON ecwlt.wRollTranNo = ert.wTranNo
        --WHERE @sTripRid = 0
        --  AND emcn.RowID = @pTableRid
        --  AND @pTableName = 'eMDContactNotes'
        --)

        --SELECT @sAgentCodeIn, @sTripStartDateTime, @sTripEndDateTime, @sTripPlayType;

        SELECT @sAgentCodeIn  = ISNULL(ert.wAgentCodeIn, @sAgentCodeIn),
               @sTripPlayType = ''
        FROM @sTmpCustWinLossTran          AS d
        INNER JOIN Rollsmary.dbo.eRollTran AS ert
            ON ert.wTranNo = d.RollTranNo
        --WHERE @sTripRid = 0;

        --SELECT * FROM @sTmpCustWinLossTran AS stcwlt;

        --本場本金
        IF @pSkipSPCall = 0 
		BEGIN
            -- PitTran Capital List
            INSERT INTO @sTmpPitTranCapital
            EXEC spq.GetSMSPitTranCapital @pPitTranRID = @pRowID, @pUUID = @pUUID;

            WITH cteCapital AS
            (
                SELECT SUM(stptc.Amt * sacl.wFxRate) AS wCapital
                FROM @sTmpPitTranCapital AS stptc
                INNER JOIN dbo.PitTran   AS pt
                    ON pt.RowID = @pRowID -- 只計本場獨立本金	
                INNER JOIN @sAllCurrList AS sacl
                    ON sacl.wCurrCode = IIF(ISNULL(pt.CurrCode, '') = '', 'HKD', pt.CurrCode)
                WHERE stptc.RecCat = 'NEW'
                      AND stptc.RecType = 'CAPITAL'
					  AND pt.RecStatus <> 'D'
            )
            SELECT @sCapital = c.wCapital * 10000
            FROM cteCapital AS c;
        END;

        SELECT @sAgentIdentity = ai.wAgentIdentity,
               @sAgentType     = ai.wAgentIdentity
        FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

        --Condition Checking
        --IF /*(	 @sTripPlayType NOT IN ('BOOKING', 'WALKIN')
        -- 		 AND @sCapital < 1000000
        -- 	  )
        -- 	  OR*/
        --(
        --    @sAgentType <> 'GAMBLERS'
        --    AND @sAgentType <> 'CREDIT_GAMBLERS'
        --)
        --OR @sCapital < 1000000
        --BEGIN
        --    PRINT @sAgentType;
        --    PRINT @sCapital;

        --    SELECT *
        --    FROM @sRtn AS sr;
        --    RETURN;
        --END;

        -- Get All CustWinLossTran with same DATE and same Location
        -- OP#22253, SunPeople 新玩家TRIP訊息 WALKIN Logic 優化, 2018-10-02
        BEGIN
            --INSERT INTO @sTmpCustWinLossTran
            --SELECT ecwlt.*
            --FROM @sTmpCustWinLossTran AS stcwlt
            --INNER JOIN dbo.eCustWinLossTran AS ecwlt
            --    ON (/*CAST(ISNULL(ecwlt.wRealEndTime, '1900-01-01') AS DATE) = CAST(ISNULL(stcwlt.wRealEndTime, @sNow) AS DATE)
            --                                     	  												OR */
            --           (ecwlt.wRealStartTime
            --       BETWEEN DATEADD(HOUR, -24, @sNow) AND @sNow
            --           )
            --           OR (ISNULL(ecwlt.wRealEndTime, '1900-01-01')
            --       BETWEEN DATEADD(HOUR, -24, @sNow) AND @sNow
            --              )
            --           OR ecwlt.wStatus = 'O'
            --       )
            --       AND stcwlt.RowID <> ecwlt.RowID
            --       AND stcwlt.RowID <> ecwlt.wRelateCustWLTranRID
            --       AND stcwlt.wRelateCustWLTranRID <> ecwlt.RowID
            --INNER JOIN dbo.eRollTran AS ert
            --    ON ert.wTranNo = ecwlt.wRollTranNo
            --LEFT JOIN dbo.mCompany AS mc
            --    ON mc.wCompNo = stcwlt.wCompNo
            --LEFT JOIN dbo.mCompany AS mc2
            --    ON mc2.wCompNo = ecwlt.wCompNo
            --WHERE ert.wAgentCodeIn = @sAgentCodeIn
            --      AND ISNULL(mc.wLocationGrp, '') = ISNULL(mc2.wLocationGrp, '');

            DECLARE @sToCheckDateTime DATETIME2 = dbo.fnUTC8Now(),
                    @sPreCheckDateTime DATETIME2 = '1900-01-01';

      --      WITH ctePitTranRoll AS
      --      (
      --          SELECT ROW_NUMBER() OVER (PARTITION BY ptr.PitTranRID ORDER BY ptr.UUID DESC) AS RN,
      --                 ptr.PitTranRID,
      --                 ptr.Rolling,
      --                 ptr.WinLoss
      --          FROM dbo.PitTranRoll AS ptr WITH (NOLOCK)
      --          WHERE ptr.UUID <= @pUUID
      --      ),
      --           ctePitTranSeat AS
      --      (
      --          SELECT ROW_NUMBER() OVER (PARTITION BY pts.PitTranRID ORDER BY pts.UUID DESC) AS RN,
      --                 pts.IsTableUp,
      --                 pts.TableUpAmt,
      --                 pts.PitTranRID
      --          FROM dbo.PitTranSeat AS pts WITH (NOLOCK)
      --          WHERE pts.UUID <= @pUUID
      --      )
      --      SELECT ecwlt.RowID,
      --             ecwlt.RollTranNo,
      --             ecwlt.CheckInDT,
      --             ecwlt.CheckOutDT,
      --             ecwlt.RecStatus,
      --             ptr.Rolling                                 AS RollingAmt,
      --             ecwlt.CompNo,
      --             ''                                          AS BatchNo,
      --             ecwlt.OperateType,
      --             ecwlt.UpdBy,
      --             ecwlt.CurrCode,
      --             ecwlt.PlayType,
      --             IIF(ecwlt.AgentType = 'GAMBLERS', 'Y', 'N') AS IsShareGame,
      --             pts.IsTableUp,
      --             pts.TableUpAmt,
      --             ecwlt.AgentType,
      --             c.CustRemark,
      --             'Y'                                         AS ShowSMSRemark,
      --             ecwlt.SMSRemark,
      --             ecwlt.CageCodeIn,
      --             ISNULL(c.RowID, 0)                          AS CustomerRid,
      --             ecwlt.PitDate,
      --             ecwlt.CheckOutDT                            AS EndTime,
      --             ptr.WinLoss,
      --             ecwlt.AgentCodeIn
      --      INTO #tmpAgentCustWinLoss
      --      FROM dbo.PitTran          AS ecwlt
      --      LEFT JOIN ctePitTranRoll  AS ptr
      --          ON ptr.PitTranRID = ecwlt.RowID
      --             AND ptr.RN = 1
      --      LEFT JOIN ctePitTranSeat  AS pts
      --          ON pts.PitTranRID = ecwlt.RowID
      --             AND pts.RN = 1
      --      LEFT JOIN dbo.PitTranCust AS ptc WITH (NOLOCK)
      --          ON (
      --                 ptc.CustType IN ( 'CUST', 'WALKIN' )
      --                 AND ptc.PitTranRID = ecwlt.RowID
      --                 AND ecwlt.AgentType <> 'GAMBLERS'
      --             )
      --             OR
      --             (
      --                 ptc.PitTranRID = ecwlt.RowID
      --                 AND ecwlt.AgentType = 'GAMBLERS'
      --             )
      --      LEFT JOIN dbo.Customer    AS c WITH (NOLOCK)
      --          ON c.RowID = ptc.ReferRID
      --      WHERE ecwlt.AgentCodeIn = @sAgentCodeIn
      --            AND ecwlt.CheckInDT <> '0001-01-01 00:00:00.0000000'
				  --AND ecwlt.RecStatus <> 'D';

            IF (@sPreCheckDateTime <> @sToCheckDateTime)
            BEGIN
                --SET @sPreCheckDateTime = @sToCheckDateTime;

                SELECT @sToCheckDateTime = IIF(MIN(stcwlt.CheckInDT) < @sToCheckDateTime, MIN(stcwlt.CheckInDT), @sToCheckDateTime)
                FROM @sTmpCustWinLossTran AS stcwlt;

				WITH ctePitTranRoll AS
				(
					SELECT ROW_NUMBER() OVER (PARTITION BY ptr.PitTranRID ORDER BY ptr.UUID DESC) AS RN,
						   ptr.PitTranRID,
						   ptr.Rolling,
						   ptr.WinLoss
					FROM dbo.PitTranRoll AS ptr WITH (NOLOCK)
					WHERE ptr.UUID <= @pUUID
				),
					 ctePitTranSeat AS
				(
					SELECT ROW_NUMBER() OVER (PARTITION BY pts.PitTranRID ORDER BY pts.UUID DESC) AS RN,
						   pts.IsTableUp,
						   pts.TableUpAmt,
						   pts.PitTranRID
					FROM dbo.PitTranSeat AS pts WITH (NOLOCK)
					WHERE pts.UUID <= @pUUID
				)
                INSERT INTO @sTmpCustWinLossTran
                (
                    RowID,
                    RollTranNo,
                    CheckInDT,
                    CheckOutDT,
                    RecStatus,
                    RollingAmt,
                    CompNo,
                    OperateType,
                    UpdBy,
                    CurrCode,
                    PlayType,
                    IsShareGame,
                    IsTableUp,
                    TableUpAmt,
                    AgentType,
                    CustRemark,
                    ShowSMSRemark,
                    SMSRemark,
                    CageCodeIn,
                    CustomerRid,
                    PitDate,
                    EndTime,
                    Winloss, 
					RollTranSection,
					PitAuthType
                )
                SELECT ecwlt.RowID,
                       ecwlt.RollTranNo,
                       ecwlt.CheckInDT,
                       ecwlt.CheckOutDT,
                       ecwlt.RecStatus,
                       ptr.Rolling,
                       ecwlt.CompNo,
                       ecwlt.OperateType,
                       ecwlt.UpdBy,
                       ecwlt.CurrCode,
                       ecwlt.PlayType,
                       IIF(ecwlt.AgentType = 'GAMBLERS', 'Y', 'N'),
                       pts.IsTableUp,
                       pts.TableUpAmt,
                       ecwlt.AgentType,
                       ptc.CustRemark,
                       'Y',
                       ecwlt.SMSRemark,
                       ecwlt.CageCodeIn,
                       ISNULL(c.RowID, 0),
                       ecwlt.PitDate,
                       ecwlt.CheckOutDT,
                       ptr.WinLoss, 
					   ecwlt.RollTranSection,
					   ecwlt.PitAuthType
                FROM dbo.PitTran          AS ecwlt
				LEFT JOIN ctePitTranRoll  AS ptr
					ON ptr.PitTranRID = ecwlt.RowID
					   AND ptr.RN = 1
				LEFT JOIN ctePitTranSeat  AS pts
					ON pts.PitTranRID = ecwlt.RowID
					   AND pts.RN = 1
				LEFT JOIN dbo.PitTranCust AS ptc WITH (NOLOCK)
					ON (
						   ptc.CustType IN ( 'CUST', 'WALKIN' )
						   AND ptc.PitTranRID = ecwlt.RowID
						   AND ecwlt.AgentType <> 'GAMBLERS'
					   )
					   OR
					   (
						   ptc.PitTranRID = ecwlt.RowID
						   AND ecwlt.AgentType = 'GAMBLERS'
						   AND ptc.IsCust = 'Y'
					   )
				LEFT JOIN dbo.Customer    AS c WITH (NOLOCK)
					ON c.RowID = ptc.ReferRID
				WHERE ecwlt.AgentCodeIn = @sAgentCodeIn
					  AND ecwlt.CheckInDT <> '0001-01-01 00:00:00.0000000'
					  AND ecwlt.RecStatus <> 'D'
					  AND (
                          (ecwlt.CheckInDT
                      BETWEEN DATEADD(HOUR, -24, @sToCheckDateTime) AND @sToCheckDateTime
                          )
                          OR (ISNULL(ecwlt.CheckOutDT, '1900-01-01')
                      BETWEEN DATEADD(HOUR, -24, @sToCheckDateTime) AND @sToCheckDateTime
                             )
                          OR
                          (
                              ecwlt.RecStatus = 'A'
                              AND ecwlt.CheckInDT < @sToCheckDateTime
                          )
                      )
                      AND ecwlt.AgentCodeIn = @sAgentCodeIn;

            END;
        END;

        --SELECT * FROM @sTmpCustWinLossTran AS stcwlt;

        SELECT @sTripStartDateTime = ISNULL(MIN(ISNULL(d.CheckInDT, @sNow)), @sTripStartDateTime),
               @sTripEndDateTime   = ISNULL(MAX(ISNULL(d.CheckOutDT, @sNow)), @sTripEndDateTime)
        FROM @sTmpCustWinLossTran AS d
        WHERE @sTripRid = 0;

        SELECT TOP 1
               @sLastTripRid = ISNULL(RowID, 0),
			   @sStartDateTime = wStartDateTime,
			   @sEndDateTime = wEndDateTime
        FROM Rollsmary.dbo.eTrip AS et
        WHERE et.wAgentCodeIn = @sAgentCodeIn
              AND et.wType IN ( 'BOOKING', 'WALKIN' )
              --AND et.wTripType = 'GAMING'
              AND et.wStartDateTime < @sTripStartDateTime
			  AND et.wStatus <> 'T'
        ORDER BY et.wStartDateTime DESC;

        --SELECT @sLastTripRid = ISNULL(slt.RowID, 0)
        --FROM #sLastTrip AS slt;

        SELECT TOP 1
			   @sLastCustWinLossTranBeforeTripRowID = ecwlt.RowID,
               @sLastTripRid = ISNULL(etd.wTripRid, IIF(ISNULL(ecwlt.RowID, 0) = 0, 0, -1)),
               @sLastCustWinLossTranBeforeTripCheckInDT = ecwlt.CheckInDT,
               @sLastCustWinLossTranBeforeTripCheckOutDT = ecwlt.CheckOutDT,
               @sLastCustWinLossTranBeforeTripTripRid = etd.wTripRid
        FROM dbo.PitTran                   AS ecwlt
        INNER JOIN Rollsmary.dbo.eRollTran AS ert
            ON ert.wTranNo = ecwlt.RollTranNo
        LEFT JOIN Rollsmary.dbo.eTripDtl   AS etd
            ON ecwlt.RowID = etd.wTableRid
               AND etd.wTableName = 'PitTran'
               AND etd.wTripRid = @sLastTripRid
			   AND etd.wStatus <> 'T'
        WHERE ecwlt.CheckInDT < @sTripStartDateTime
              AND ert.wAgentCodeIn = @sAgentCodeIn
			  AND ecwlt.RecStatus <> 'D' 
			  --AND etd.wTripRid IS NOT NULL
        ORDER BY ecwlt.CheckInDT DESC;

        --SELECT @sLastTripRid = ISNULL(slt.wTripRid, IIF(ISNULL(slt.RowID, 0) = 0, 0, -1))
        --FROM #sLastCustWinLossTranBeforeTrip AS slt;

        SET @sLastTripRid = ISNULL(
                            (
                                SELECT ISNULL(@sLastCustWinLossTranBeforeTripTripRid, -1)
                            ),
                            0
                                  );

    --SELECT * FROM #sLastCustWinLossTranBeforeTrip AS slcwltbt;

    --SELECT * FROM #sLastTrip AS slt;
    END;

    -- Agent Info
    SELECT @sAgentCode             = ma.wAgentCode,
           @sAgentCode_Display     = ma.wAgentCode_Display,
           @sAgentName             = ma.wCName,
           @sAgentNickName         = ma.wNickName,
           @sAgentWrittenLang      = ma.wWrittenLang,
           @sAccountType           = ma.wAccountType,
		   @sAgentLineGrp		   = ma.wLineGrp,
           --@sAgentType             = ISNULL(ma.wAgentType, ''), --ISNULL(ml.wTitle, ''),
           @sLevelType             = ISNULL(mla.wTitle, ''),
           @sAppliedBy             = ISNULL(mlb.wTitle, ''),
           @sDaysAfterAgentCreated = DATEDIFF(DAY, ma.wCreateDate, dbo.fnUTC8Now()),
           @sCountry               = mc.wCName,
           @sProvince              = mcd.wCName + mcd.wCSuffix,
           @sCity                  = mcd2.wCName + mcd2.wCSuffix,
           @sCounty                = mcd3.wCName + mcd3.wCSuffix,
           @sStreet                = mae.wStreetCode
    FROM Rollsmary.dbo.mAgent           AS ma WITH (NOLOCK)
    INNER JOIN Rollsmary.dbo.mAgentExt  AS mae
        ON mae.wAgentCodeIn = ma.wAgentCodeIn
    --LEFT JOIN mLookup ml
    --	ON ma.wAgentType = ml.wCode
    --		AND ml.wType = 'ACCT_AGENTTYPE'
    LEFT JOIN Rollsmary.dbo.mLookUp     AS mla
        ON ma.wLevelType = mla.wCode
           AND mla.wType = 'AGENTLEVEL'
    LEFT JOIN Rollsmary.dbo.mLookUp     AS mlb
        ON ma.wAppliedBy = mlb.wCode
           AND mlb.wType = 'ACCT_APPLIEDBY'
    LEFT JOIN Rollsmary.dbo.mCountry    AS mc
        ON mc.wCountryCode = ma.wNationality
    LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd
        ON mcd.wCountryDtlCode = mae.wProvinceCode
    LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd2
        ON mcd2.wCountryDtlCode = mae.wCityCode
    LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd3
        ON mcd3.wCountryDtlCode = mae.wCountyCode
    WHERE ma.wAgentCodeIn = @sAgentCodeIn;

    SELECT @sIsCredit      = (CASE
                                  WHEN SUM(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign) > 0 THEN 'Y'
                                  ELSE 'N'
                              END
                             ),
           @sIsShare       = CASE
                                 WHEN
                                 (
                                     SUM(ISNULL(wCapitalAmt, 0)) > 0
                                     OR SUM(ISNULL(wForeignCapitalAmt, 0)) > 0
                                 ) THEN 'Y'
                                 ELSE 'N'
                             END,
           @sIsHighDeposit = CASE
                                 WHEN SUM(ISNULL(wStoreCashChip, 0)) + SUM(ISNULL(wMthInterestAmt, 0)) >= 10000000 THEN 'Y'
                                 ELSE 'N'
                             END,
           @sIsShareMth    = CASE WHEN SUM(ISNULL(wMthInterestAmt, 0)) > 0 THEN 'Y' ELSE 'N' END
    FROM Rollsmary.dbo.vwAgentCredit WITH (NOLOCK)
    WHERE wAgentCodeIn = @sAgentCodeIn
          AND wStatus = 'O'
    GROUP BY wAgentCodeIn;

    -- 高度重視
    SELECT @sIsHighValued = ISNULL(MAX(IIF(mai.wType = 'HIGHLY_VALUED', mai.wValue, 'N')), 'N'),
           @sIsStar       = ISNULL(MAX(IIF(mai.wType = 'STAR', mai.wValue, 'N')), 'N')
    FROM Rollsmary.dbo.mAgentIdentity AS mai
    WHERE mai.wType IN ( 'HIGHLY_VALUED', 'STAR' )
          AND mai.wAgentCodeIn = @sAgentCodeIn;

	-- Get CustWinLossTran
	WITH ctePitTranRoll AS
	(
		SELECT ROW_NUMBER() OVER (PARTITION BY ptr.PitTranRID ORDER BY ptr.UUID DESC) AS RN,
			   ptr.PitTranRID,
			   ptr.Rolling,
			   ptr.WinLoss
		FROM dbo.PitTranRoll AS ptr WITH (NOLOCK)
		WHERE ptr.UUID <= @pUUID
	),
		 ctePitTranSeat AS
	(
		SELECT ROW_NUMBER() OVER (PARTITION BY pts.PitTranRID ORDER BY pts.UUID DESC) AS RN,
			   pts.IsTableUp,
			   pts.TableUpAmt,
			   pts.PitTranRID
		FROM dbo.PitTranSeat AS pts WITH (NOLOCK)
		WHERE pts.UUID <= @pUUID
	),
		 cteData AS
	(
		SELECT cwt.RowID,
			   cwt.RollTranNo,
			   cwt.CheckInDT,
			   cwt.CheckOutDT,
			   cwt.RecStatus,
			   ptr.Rolling                               AS RollingAmt,
			   cwt.CompNo,
			   cwt.OperateType,
			   cwt.UpdBy,
			   cwt.CurrCode,
			   cwt.PlayType,
			   IIF(cwt.AgentType = 'GAMBLERS', 'Y', 'N') AS IsShareGame,
			   pts.IsTableUp,
			   pts.TableUpAmt,
			   cwt.AgentType,
			   ptc.CustRemark,
			   'Y'                                       AS ShowSMSRemark,
			   cwt.SMSRemark,
			   cwt.CageCodeIn,
			   ISNULL(c.RowID, 0)                        AS CustomerRid,
			   cwt.PitDate,
			   cwt.CheckOutDT                            AS EndTime,
			   ptr.WinLoss,
			   cwt.RollTranSection,
			   cwt.PitAuthType
		FROM dbo.PitTran                  AS cwt
		INNER JOIN RollsMary.dbo.eTripDtl AS etd
			ON etd.wTableName = 'PitTran'
			   AND etd.wTableRid = cwt.RowID
		LEFT JOIN ctePitTranRoll          AS ptr
			ON ptr.PitTranRID = cwt.RowID
			   AND ptr.RN = 1
		LEFT JOIN ctePitTranSeat          AS pts
			ON pts.PitTranRID = cwt.RowID
			   AND pts.RN = 1
		LEFT JOIN dbo.PitTranCust         AS ptc WITH (NOLOCK)
			ON (
				   ptc.CustType IN ( 'CUST', 'WALKIN' )
				   AND ptc.PitTranRID = cwt.RowID
				   AND cwt.AgentType <> 'GAMBLERS'
			   )
			   OR
			   (
				   ptc.PitTranRID = cwt.RowID
				   AND cwt.AgentType = 'GAMBLERS'
				   AND ptc.IsCust = 'Y'
			   )
		LEFT JOIN dbo.Customer            AS c WITH (NOLOCK)
			ON c.RowID = ptc.ReferRID
		--INNER JOIN #sTmpTrip AS stt ON stt.RowID = etd.wTripRid
		WHERE etd.wStatus = 'A'
			  AND etd.wTripRid = @sTripRid
			  AND cwt.RecStatus <> 'D'
		UNION
		SELECT stcwlt.RowID,
			   stcwlt.RollTranNo,
			   stcwlt.CheckInDT,
			   stcwlt.CheckOutDT,
			   stcwlt.RecStatus,
			   stcwlt.RollingAmt,
			   stcwlt.CompNo,
			   stcwlt.OperateType,
			   stcwlt.UpdBy,
			   stcwlt.CurrCode,
			   stcwlt.PlayType,
			   stcwlt.IsShareGame,
			   stcwlt.IsTableUp,
			   stcwlt.TableUpAmt,
			   stcwlt.AgentType,
			   stcwlt.CustRemark,
			   stcwlt.ShowSMSRemark,
			   stcwlt.SMSRemark,
			   stcwlt.CageCodeIn,
			   stcwlt.CustomerRid,
			   stcwlt.PitDate,
			   stcwlt.EndTime,
			   stcwlt.Winloss,
			   stcwlt.RollTranSection,
			   stcwlt.PitAuthType
		FROM @sTmpCustWinLossTran AS stcwlt
		WHERE @sTripRid = 0
	--SELECT cwt.*
	--FROM dbo.eCustWinLossTran AS cwt WITH (NOLOCK)
	--INNER JOIN @sTmpCustWinLossTran AS stcwlt ON stcwlt.RowID = cwt.RowID
	--WHERE @sTripRid = 0
	),
		 cteTmpResult AS
	(
		SELECT ROW_NUMBER() OVER (PARTITION BY cwt.RowID ORDER BY cwt.EndTime DESC) AS RN,
			   cwt.RowID,
			   cwt.RollTranNo,
			   cwt.CheckInDT,
			   cwt.CheckOutDT,
			   cwt.RecStatus,
			   cwt.RollingAmt,
			   cwt.CompNo,
			   cwt.OperateType,
			   cwt.UpdBy,
			   cwt.CurrCode,
			   cwt.PlayType,
			   cwt.IsShareGame,
			   cwt.IsTableUp,
			   cwt.TableUpAmt,
			   cwt.AgentType,
			   cwt.CustRemark,
			   cwt.ShowSMSRemark,
			   cwt.SMSRemark,
			   cwt.CageCodeIn,
			   cwt.CustomerRid,
			   cwt.PitDate,
			   cwt.EndTime,
			   cwt.WinLoss,
			   cwt.WinLoss * sacl.wFxRate                                           AS WinLossHKD,
			   cwt.RollTranSection,
			   cwt.PitAuthType
		FROM cteData            AS cwt WITH (NOLOCK)
		LEFT JOIN @sAllCurrList AS sacl
			ON sacl.wCurrCode = IIF(ISNULL(cwt.CurrCode, '') = '', 'HKD', cwt.CurrCode)
	)
	SELECT ctr.*
	INTO #sCustWinLossTran
	FROM cteTmpResult                  AS ctr
	INNER JOIN RollsMary.dbo.eRollTran AS ert
		ON ert.wTranNo = ctr.RollTranNo
	WHERE ctr.RN = 1
		  AND ISNULL(ert.wTelbSessionID, '') = '';

    --SELECT * FROM #sCustWinLossTran AS scwlt;

    -- GET BPlayRefNo, 本場 CompNo, CageCodeIn And Get 佔成數
    SELECT @sBPlayRefNo     = ert.wRefNoBPlay,
           @sThisCageCodeIn = scwlt.CageCodeIn,
           @sThisCompNo     = scwlt.CompNo
    FROM #sCustWinLossTran             AS scwlt
    INNER JOIN Rollsmary.dbo.eRollTran AS ert
        ON ert.wTranNo = scwlt.RollTranNo
           AND scwlt.RowID = @pRowID;

    IF (@sBPlayRefNo != '')
    BEGIN;
        WITH cteAllBPlayTran AS
        (
            SELECT ebpt.RowID,
                   ebpt.wRefNo
            FROM Rollsmary.dbo.eBPlayTran AS ebpt
            UNION ALL
            SELECT vbpt.RowID,
                   vbpt.wRefNo
            FROM Rollsmary.arch.vwBPlayTran AS vbpt
        )
        SELECT @sBPlayRowID = ebt.RowID
        FROM cteAllBPlayTran AS ebt WITH (NOLOCK)
        WHERE ebt.wRefNo = @sBPlayRefNo;

        WITH cteAllBPlayTranDtl AS
        (
            SELECT ebptd.RowID,
                   ebptd.wBPlayTranRID,
                   ebptd.wStatusPlace,
                   ebptd.wSeqNo
            FROM Rollsmary.dbo.eBPlayTranDtl AS ebptd
            UNION ALL
            SELECT vbptd.RowID,
                   vbptd.wBPlayTranRID,
                   vbptd.wStatusPlace,
                   vbptd.wSeqNo
            FROM Rollsmary.arch.vwBPlayTranDtl AS vbptd
        )
        SELECT TOP 1
               @sBPlayDtlRowID = ISNULL(ebtd.RowID, -1)
        FROM cteAllBPlayTranDtl AS ebtd WITH (NOLOCK)
        WHERE ebtd.wBPlayTranRID = @sBPlayRowID
              AND
              (
                  ebtd.wStatusPlace != '1'
                  AND ebtd.wStatusPlace != '9'
              )
        ORDER BY ebtd.wSeqNo DESC;

        IF (@sBPlayDtlRowID != -1 AND @pSkipSPCall = 0)
        BEGIN
            INSERT INTO @sBPlayShareTelList
            EXEC Rollsmary.spq.GetSMSBPlayShareTelLst @sBPlayDtlRowID;

            SELECT @sAgentPortionStr = wAgentPortionStr
            FROM @sBPlayShareTelList
            WHERE rowID = -1;
        END;
    END;

    -- 上個Trip All CustWinLoss
    WITH cteAllRollTran AS
    (
        SELECT ert.wTranNo
        FROM Rollsmary.dbo.eRollTran AS ert WITH (NOLOCK)
        WHERE ISNULL(ert.wTelbSessionID, '') = ''
        UNION ALL
        SELECT vrt.wTranNo
        FROM Rollsmary.arch.vwRollTran AS vrt WITH (NOLOCK)
        WHERE ISNULL(vrt.wTelbSessionID, '') = ''
    ),
         ctePitTranRoll AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY ptr.PitTranRID ORDER BY ptr.UUID DESC) AS RN,
               ptr.PitTranRID,
               ptr.Rolling,
               ptr.WinLoss
        FROM dbo.PitTranRoll AS ptr WITH (NOLOCK)
    ),
         ctePitTranSeat AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY pts.PitTranRID ORDER BY pts.UUID DESC) AS RN,
               pts.IsTableUp,
               pts.TableUpAmt,
               pts.PitTranRID
        FROM dbo.PitTranSeat AS pts WITH (NOLOCK)
    ),
         cteAllCustWinLossTran AS
    (
        SELECT ecwlt.RowID,
               ecwlt.RollTranNo,
               ecwlt.CheckInDT,
               ecwlt.CheckOutDT,
               ecwlt.RecStatus,
               ptr.Rolling,
               ecwlt.CompNo,
               ecwlt.OperateType,
               ecwlt.UpdBy,
               ecwlt.CurrCode,
               ecwlt.PlayType,
               IIF(ecwlt.AgentType = 'GAMBLERS', 'Y', 'N') AS IsShareGame,
               pts.IsTableUp,
               pts.TableUpAmt,
               ecwlt.AgentType,
               ptc.CustRemark,
               'Y'                                         AS ShowSMSRemark,
               ecwlt.SMSRemark,
               ecwlt.CageCodeIn,
               ISNULL(c.RowID, 0)                          AS CustomerRid,
               ecwlt.PitDate,
               ptr.WinLoss
        FROM dbo.PitTran          AS ecwlt WITH (NOLOCK)
        INNER JOIN cteAllRollTran AS cart
            ON cart.wTranNo = ecwlt.RollTranNo
        LEFT JOIN ctePitTranRoll  AS ptr
            ON ptr.PitTranRID = ecwlt.RowID
               AND ptr.RN = 1
        LEFT JOIN ctePitTranSeat  AS pts
            ON pts.PitTranRID = ecwlt.RowID
               AND pts.RN = 1
        LEFT JOIN dbo.PitTranCust AS ptc WITH (NOLOCK)
            ON (
                   ptc.CustType IN ( 'CUST', 'WALKIN' )
                   AND ptc.PitTranRID = ecwlt.RowID
                   AND ecwlt.AgentType <> 'GAMBLERS'
               )
               OR
               (
                   ptc.PitTranRID = ecwlt.RowID
                   AND ecwlt.AgentType = 'GAMBLERS'
				   AND ptc.IsCust = 'Y'
               )
        LEFT JOIN dbo.Customer    AS c WITH (NOLOCK)
            ON c.RowID = ptc.ReferRID
		WHERE ecwlt.RecStatus <> 'D'
    )
	INSERT INTO @sLastTripCustWinLossTran
    SELECT *
    FROM
    (
        SELECT cwt.RowID,
               cwt.RollTranNo,
               cwt.CheckInDT,
               cwt.CheckOutDT,
               cwt.RecStatus,
               cwt.Rolling,
               cwt.CompNo,
               cwt.OperateType,
               cwt.UpdBy,
               cwt.CurrCode,
               cwt.PlayType,
               cwt.IsShareGame,
               cwt.IsTableUp,
               cwt.TableUpAmt,
               cwt.AgentType,
               cwt.CustRemark,
               cwt.ShowSMSRemark,
               cwt.SMSRemark,
               cwt.CageCodeIn,
               cwt.CustomerRid,
               cwt.PitDate,
               cwt.WinLoss
        FROM cteAllCustWinLossTran                 AS cwt
        INNER JOIN Rollsmary.dbo.eTripDtl          AS etd
            ON etd.wTableName = 'PitTran'
               AND etd.wTableRid = cwt.RowID
        WHERE etd.wStatus = 'A' AND etd.wTripRid = @sLastTripRid AND etd.wTripRid = @sLastCustWinLossTranBeforeTripTripRid -- get last trip record only if last custwinlosstran is within the last trip
        UNION
        SELECT cwt.RowID,
               cwt.RollTranNo,
               cwt.CheckInDT,
               cwt.CheckOutDT,
               cwt.RecStatus,
               cwt.Rolling,
               cwt.CompNo,
               cwt.OperateType,
               cwt.UpdBy,
               cwt.CurrCode,
               cwt.PlayType,
               cwt.IsShareGame,
               cwt.IsTableUp,
               cwt.TableUpAmt,
               cwt.AgentType,
               cwt.CustRemark,
               cwt.ShowSMSRemark,
               cwt.SMSRemark,
               cwt.CageCodeIn,
               cwt.CustomerRid,
               cwt.PitDate,
               cwt.WinLoss
        FROM cteAllCustWinLossTran                 AS cwt
        WHERE cwt.RowID = @sLastCustWinLossTranBeforeTripRowID
    ) AS d;

    --SELECT * FROM @sLastTripCustWinLossTran AS sltcwlt;

    --SELECT * FROM #sCustWinLossTran AS scwlt;

    -- 集團首次, 本館首次, 行程總轉碼
    WITH cteAllRollTran AS
    (
        SELECT DISTINCT
               vwrt.RowID,
               vwrt.wAgentCodeIn,
               vwrt.wAgentStaffName,
               vwrt.wIsCageFirst,
               vwrt.wIsGrpFirst,
               vwrt.wRollingKey,
               vwrt.wRolling,
               vwrt.wShowType,
               vwrt.wCurrCode,
               vwrt.wChipCode,
               vwrt.wTranNo,
               vwrt.wCageCodeIn
			   --scwlt.RowID AS PitTranRID
        FROM #sCustWinLossTran               AS scwlt
        INNER JOIN Rollsmary.arch.vwRollTran AS vwrt WITH (NOLOCK)
            ON scwlt.RollTranNo = vwrt.wTranNo
        UNION ALL
        SELECT DISTINCT
               ert.RowID,
               ert.wAgentCodeIn,
               ert.wAgentStaffName,
               ert.wIsCageFirst,
               ert.wIsGrpFirst,
               ert.wRollingKey,
               ert.wRolling,
               ert.wShowType,
               ert.wCurrCode,
               ert.wChipCode,
               ert.wTranNo,
               ert.wCageCodeIn
			   --scwlt.RowID AS PitTranRID
        FROM #sCustWinLossTran             AS scwlt
        INNER JOIN Rollsmary.dbo.eRollTran AS ert WITH (NOLOCK)
            ON scwlt.RollTranNo = ert.wTranNo
    ),
         cteRollTranDtl AS
    (
        SELECT art.wTranNo,
               ertd.wRolling
        FROM cteAllRollTran                   AS art
        INNER JOIN Rollsmary.dbo.eRollTranDtl AS ertd
            ON art.wTranNo = ertd.wTranNo
        WHERE ISNULL(ertd.wSettleInstantTranNo, '') = ''
        UNION ALL
        SELECT art.wTranNo,
               vwrd.wRolling
        FROM cteAllRollTran                     AS art
        INNER JOIN Rollsmary.arch.vwRollTranDtl AS vwrd
            ON art.wTranNo = vwrd.wTranNo
        WHERE ISNULL(vwrd.wSettleInstantTranNo, '') = ''
    ),
         cteRelatedRollTran AS
    (
        SELECT DISTINCT
               art.*
        FROM cteAllRollTran          AS art
        INNER JOIN #sCustWinLossTran AS scwlt
            ON scwlt.RollTranNo = art.wTranNo
    )
	SELECT @sIsGrpFirst  = MAX(IIF(pt.RowID = @pRowID, r.wIsGrpFirst, 'N')),
		   @sIsCageFirst = MAX(IIF(pt.RowID = @pRowID, r.wIsCageFirst, 'N')),
		   @sRolling     = SUM(   CASE
									  WHEN @sRolling <> 0 THEN @sRolling
									  ELSE crtd.wRolling * ISNULL(ccp.wFxRate, 1) * sacl.wFxRate
								  END
							  )
	FROM cteRelatedRollTran                     AS r WITH (NOLOCK)
	INNER JOIN @sAllCurrList                    AS sacl
		ON sacl.wCurrCode = r.wCurrCode
	LEFT JOIN cteRollTranDtl                    AS crtd
		ON crtd.wTranNo = r.wTranNo
	LEFT JOIN dbo.PitTran AS pt
		ON pt.RollTranNo = r.wTranNo AND pt.RowID = @pRowID
	LEFT JOIN RollsMary.dbo.mChipCurrencyPeriod AS ccp
		ON r.wCurrCode = ccp.wToCurrCode
		   AND r.wChipCode = ccp.wChipCode
		   AND ccp.wCageCodeIn = r.wCageCodeIn;

	--SELECT * FROM @sLastTripCustWinLossTran AS sltcwlt;

    -- 上個Trip 本金, 上下數
    WITH ctePitTranRoll AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY ptr.PitTranRID ORDER BY ptr.UUID DESC) AS RN,
               ptr.PitTranRID,
               ptr.Rolling,
               ptr.WinLoss
        FROM dbo.PitTranRoll AS ptr WITH (NOLOCK)
    ),
         cteAllCustWinLossTran AS
    (
        SELECT ecwlt.RowID,
               ecwlt.RollTranNo,
               ptr.WinLoss,
               ecwlt.CurrCode,
               ptr.Rolling
        FROM dbo.PitTran         AS ecwlt WITH (NOLOCK)
        LEFT JOIN ctePitTranRoll AS ptr
            ON ptr.PitTranRID = ecwlt.RowID
               AND ptr.RN = 1
		WHERE ecwlt.RecStatus <> 'D'
    ),
         cteAllRelatedTran AS
    (
        SELECT cwt.*,
               sacl.wFxRate
        FROM cteAllCustWinLossTran           AS cwt WITH (NOLOCK)
        INNER JOIN @sAllCurrList             AS sacl
            ON cwt.CurrCode = sacl.wCurrCode
        INNER JOIN @sLastTripCustWinLossTran AS scwlt
            ON scwlt.RollTranNo = cwt.RollTranNo
    ),
         cteWinLoss AS
    (
        SELECT SUM(rt.WinLoss * rt.wFxRate) AS wWinLoss,
               SUM(rt.Rolling * rt.wFxRate) AS wRolling
        FROM cteAllRelatedTran AS rt
    ),
         cteCapital AS
    (
        SELECT SUM(ecwlr.Amt * rt.wFxRate) AS wCapital
        FROM dbo.PitTranCapital      AS ecwlr
        INNER JOIN cteAllRelatedTran AS rt
            ON rt.RowID = ecwlr.PitTranRID
        WHERE ecwlr.RecType = 'CAPITAL'
              AND ecwlr.RecStatus = 'A'
              AND ecwlr.IsAddCapital = 'Y'
    )
    SELECT @sLastTripWinLoss = ISNULL(wl.wWinLoss, 0),
           @sLastTripCapital = ISNULL(c.wCapital, 0),
           @sLastTripRolling = ISNULL(wl.wRolling, 0)
    FROM cteWinLoss AS wl,
         cteCapital AS c;

    IF @sLastTripRolling = 0
    BEGIN
        SELECT @sLastTripRolling = SUM(ert.wRolling * ISNULL(ccp.wFxRate, 1))
        FROM @sLastTripCustWinLossTran              AS scwlt
        INNER JOIN Rollsmary.dbo.eRollTran          AS ert
            ON scwlt.RollTranNo = ert.wTranNo
        LEFT JOIN Rollsmary.dbo.mChipCurrencyPeriod AS ccp
            ON ert.wCurrCode = ccp.wToCurrCode
               AND ert.wChipCode = ccp.wChipCode;
    END;

    --SELECT * FROM #sCustWinLossTran AS scwlt;

    --行程總上下數
	BEGIN;
		WITH cteWinLoss AS
		(
			SELECT ptc.PitTranRID,
				   scwlt.CurrCode,
				   SUM(CASE ptc.RecType WHEN 'LEAVE' THEN ptc.Amt ELSE -ptc.Amt END) AS WinLoss
			FROM dbo.PitTranCapital      AS ptc WITH (NOLOCK)
			INNER JOIN #sCustWinLossTran AS scwlt
				ON scwlt.RowID = ptc.PitTranRID
			WHERE (
					  ptc.UUID = @pUUID
					  OR
					  (
						  ptc.UUID < @pUUID
						  AND ptc.RecStatus = 'A'
					  )
					  OR
					  (
						  ptc.VoidUUID > @pUUID
						  AND ptc.RecStatus = 'T'
					  )
				  )
				  AND
				  (
					  ptc.RecType = 'CAPITAL'
					  AND ptc.IsAddCapital = 'Y'
					  OR ptc.RecType = 'LEAVE'
				  )
			GROUP BY ptc.PitTranRID,
					 scwlt.CurrCode
		)
		UPDATE scwlt SET scwlt.WinLoss = cwl.WinLoss, scwlt.WinLossHKD = cwl.WinLoss * sacl.wFxRate
		FROM #sCustWinLossTran AS scwlt 
		LEFT JOIN cteWinLoss AS cwl ON cwl.PitTranRID = scwlt.RowID
		LEFT JOIN @sAllCurrList AS sacl
			ON sacl.wCurrCode = IIF(ISNULL(cwl.CurrCode, '') = '', 'HKD', cwl.CurrCode);

		SELECT @sWinLoss = SUM(scwlt.WinLoss * sacl.wFxRate) 
		FROM #sCustWinLossTran AS scwlt 
		INNER JOIN @sAllCurrList     AS sacl
		ON sacl.wCurrCode = scwlt.CurrCode
		WHERE scwlt.RecStatus = 'T';

		--WITH cteWinLoss AS
		--(
		--	SELECT ptc.RecType,
		--		   SUM(ptc.Amt * sacl.wFxRate) AS Amt
		--	FROM dbo.PitTranCapital      AS ptc WITH (NOLOCK)
		--	INNER JOIN #sCustWinLossTran AS scwlt
		--		ON scwlt.RowID = ptc.PitTranRID
		--	INNER JOIN @sAllCurrList     AS sacl
		--		ON sacl.wCurrCode = scwlt.CurrCode
		--	WHERE (
		--			  ptc.UUID = @pUUID
		--			  OR
		--			  (
		--				  ptc.UUID < @pUUID
		--				  AND ptc.RecStatus = 'A'
		--			  )
		--			  OR
		--			  (
		--				  ptc.VoidUUID > @pUUID
		--				  AND ptc.RecStatus = 'T'
		--			  )
		--		  )
		--		  AND
		--		  (
		--			  ptc.RecType = 'CAPITAL'
		--			  AND ptc.IsAddCapital = 'Y'
		--			  OR ptc.RecType = 'LEAVE'
		--		  )
		--	GROUP BY ptc.RecType
		--)
		----,
		----           cteCapital AS
		----      (
		----          SELECT SUM(stptc.Amt * sacl.wFxRate) AS wCapital
		----          FROM #sCustWinLossTran         AS scwlt
		----          INNER JOIN @sTmpPitTranCapital AS stptc
		----              ON scwlt.RowID = @pRowID -- 只計本場獨立本金
		----          INNER JOIN @sAllCurrList       AS sacl
		----              ON sacl.wCurrCode = scwlt.CurrCode
		----          WHERE stptc.RecCat = 'NEW'
		----                AND stptc.RecType = 'CAPITAL'
		----      )
		--SELECT @sWinLoss = ISNULL(SUM(IIF(wl.RecType = 'LEAVE', wl.Amt, 0)), 0) - ISNULL(SUM(IIF(wl.RecType = 'CAPITAL', wl.Amt, 0)), 0)
		----@sCapital = c.wCapital
		--FROM cteWinLoss AS wl;
	--cteCapital AS c;
	END;

    ----Condition Checking
    --IF /*(	 @sTripPlayType NOT IN ('BOOKING', 'WALKIN')
    --     		 AND @sCapital < 1000000
    --     	  )
    --     	  OR*/
    --(
    --    @sAgentType <> 'GAMBLERS'
    --    AND @sAgentType <> 'CREDIT_GAMBLERS'
    --)
    --OR @sCapital < 1000000
    --BEGIN
    --    PRINT @sAgentType;
    --    PRINT @sCapital;

    --    SELECT *
    --    FROM @sRtn AS sr;
    --    RETURN;
    --END;

    --Trigger SMS 的 WINLOSS 的獨立上下數, ROLLING數

    WITH cteThisWinLossTran AS
    (
        SELECT *
        FROM #sCustWinLossTran AS scwlt
        WHERE scwlt.RowID = @pRowID
    ),
         cteThisRollTran AS
    (
        SELECT DISTINCT
               ertd.RowID,
               ertd.wRolling
        FROM Rollsmary.dbo.eRollTranDtl AS ertd
        INNER JOIN cteThisWinLossTran   AS wl
            ON wl.RollTranNo = ertd.wTranNo
        WHERE 
			ISNULL(ertd.wSettleInstantTranNo, '') = ''
		AND
			(ertd.wSection = wl.RollTranSection)
    ),
         cteAllRelatedTran AS
    (
        SELECT cwt.*,
               sacl.wFxRate
        FROM cteThisWinLossTran  AS cwt WITH (NOLOCK)
        INNER JOIN @sAllCurrList AS sacl
            ON cwt.CurrCode = sacl.wCurrCode
    ),
         cteThisWinLossSum AS
    (
        SELECT SUM(rt.WinLoss) AS wTtlWinLoss
        FROM cteAllRelatedTran AS rt
    ),
         cteThisRollTranSum AS
    (
        SELECT SUM(rt.wRolling) AS wTtlRolling
        FROM cteThisRollTran AS rt
    )
    SELECT @sThisRolling = rt.wTtlRolling,
           @sThisWinLoss = wl.wTtlWinLoss
    FROM cteThisRollTranSum AS rt
    JOIN cteThisWinLossSum  AS wl
        ON 1 = 1;

    --SELECT @sThisWinLoss;

    --SELECT * FROM #sCustWinLossTran AS scwlt WHERE scwlt.RowID = @pTableRid;

    -- 總轉碼, 上下數
    WITH cteRollingData AS
    (
        SELECT ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
               0                                                                           AS wWinLossHKD
        FROM Rollsmary.opt.eOPTranDtlSection AS otds WITH (NOLOCK)
        INNER JOIN @sAllCurrList             AS tcr
            ON tcr.wCurrCode = otds.wSettleCurrCode
        WHERE otds.wStatusOperate NOT IN ( '4', '9' )
              AND otds.wAgentCodeIn = @sAgentCodeIn
        GROUP BY otds.wAgentCodeIn
        UNION ALL
        SELECT ISNULL(SUM(mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
               ISNULL(SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD), 0)                            AS wWinLossHKD
        FROM Rollsmary.dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
        WHERE mabrd.wAgentCodeIn = @sAgentCodeIn
        GROUP BY mabrd.wAgentCodeIn
    )
    SELECT @sTotalRolling = SUM(rd.wRollingHKD),
           @sTotalWinLoss = SUM(rd.wWinLossHKD)
    FROM cteRollingData AS rd;

    WITH cteAllRollTran AS
    (
        SELECT RowID,
               wAgentCodeIn,
               wInDateTime,
               wRolling,
               wRollingKey,
               wCurrCode,
               wCompNo,
               wCageCodeIn,
               wFxRate,
               wTranNo,
               wPeriodCodeIn
        FROM Rollsmary.arch.vwRollTran WITH (NOLOCK)
		WHERE wAgentCodeIn = @sAgentCodeIn
        UNION
        SELECT RowID,
               wAgentCodeIn,
               wInDateTime,
               wRolling,
               wRollingKey,
               wCurrCode,
               wCompNo,
               wCageCodeIn,
               wFxRate,
               wTranNo,
               wPeriodCodeIn
        FROM Rollsmary.dbo.eRollTran WITH (NOLOCK)
		WHERE wAgentCodeIn = @sAgentCodeIn
    )
    SELECT rt.*
    INTO #sAllRollTranByAgentCodeIn
    FROM cteAllRollTran AS rt;

    -- 歷史最高本金
    WITH cteRolltranDtl AS
    (
        SELECT ertd.wRolling,
               ertd.wFxRateChip,
               ertd.wCurrCode,
               ertd.wSetType,
               ertd.wTranNo
        FROM Rollsmary.dbo.eRollTranDtl AS ertd
        WHERE ertd.wAgentCodeIn = @sAgentCodeIn
        UNION ALL
        SELECT vrtd.wRolling,
               vrtd.wFxRateChip,
               vrtd.wCurrCode,
               vrtd.wSetType,
               vrtd.wTranNo
        FROM Rollsmary.arch.vwRollTranDtl AS vrtd
        WHERE vrtd.wAgentCodeIn = @sAgentCodeIn
    )
    SELECT TOP 1
           @sMaxRollingKey = SUM(sartbaci.wRolling * sacl.wFxRate * sartbaci.wFxRateChip)
    FROM cteRolltranDtl     AS sartbaci
    LEFT JOIN @sAllCurrList AS sacl
        ON sacl.wCurrCode = sartbaci.wCurrCode
    WHERE sartbaci.wSetType = 'KEY'
    GROUP BY sartbaci.wTranNo
    ORDER BY SUM(sartbaci.wRolling * sacl.wFxRate * sartbaci.wFxRateChip) DESC;

    -- 戶口距上次入場天數
    IF @sIsGrpFirst != 'Y'
    BEGIN
        /* old version > OP#12360
		SELECT TOP 1 @sDaysAfterLastCheckIn = DATEDIFF(DAY, rt.wInDateTime, @sStartTime)
		FROM #sAllRollTranByAgentCodeIn rt WITH (NOLOCK)
		WHERE rt.wAgentCodeIn = @sAgentCodeIn
			AND rt.RowID != @sRollTranRID
			AND wInDateTime <= @sStartTime
		--AND 
		--	ISNULL(rt.wShowType,'') in ('','BX')
		ORDER BY wInDateTime DESC
	*/
        ;WITH cteAllCustWinLossTran AS
         (
             SELECT ecwlt.RowID,
                    ecwlt.CheckInDT,
                    ecwlt.RollTranNo
             FROM dbo.PitTran AS ecwlt WITH (NOLOCK)
			 WHERE ecwlt.RecStatus <> 'D'
         ),
              cteLastCustWinLossInTrip AS
         (
             SELECT TOP 1
                    *
             FROM #sCustWinLossTran AS scwlt
             ORDER BY scwlt.CheckInDT
         )
        SELECT TOP 1
               @sDaysAfterLastCheckIn     = DATEDIFF(DAY, ecwlt.CheckInDT, lcwl.CheckInDT),
               @sDaysAfterLastCheckInComp = mc.wCName,
               @sDaysAfterLastCheckInDate = ecwlt.CheckInDT
        FROM #sAllRollTranByAgentCodeIn     AS rt WITH (NOLOCK)
        INNER JOIN cteAllCustWinLossTran    AS ecwlt WITH (NOLOCK)
            ON ecwlt.RollTranNo = rt.wTranNo
        INNER JOIN cteLastCustWinLossInTrip AS lcwl
            ON 1 = 1
        INNER JOIN Rollsmary.dbo.mCompany   AS mc
            ON rt.wCompNo = mc.wCompNo
        WHERE rt.wAgentCodeIn = @sAgentCodeIn
              AND ecwlt.CheckInDT < lcwl.CheckInDT
        ORDER BY ecwlt.CheckInDT DESC;
    END;
    ELSE
    BEGIN
        SET @sDaysAfterLastCheckIn = -1;
    END;

    -- 本月轉碼場數, 本月轉碼數
    SELECT /*@sRollCount      = COUNT(DISTINCT wTranNo),*/
           @sThisMthRolling = SUM(wRolling * wFxRate)
    FROM #sAllRollTranByAgentCodeIn WITH (NOLOCK)
    WHERE wAgentCodeIn = @sAgentCodeIn
          AND wPeriodCodeIn LIKE '%' + @sYearMth + '%';

	-- OP#40848, Trip SMS 前行程資訊 - 本月入場第x場 Logic優化, 2020-09-30
	--DECLARE @sThisPitDate DATE;
	--SELECT @sThisPitDate = pt.PitDate FROM dbo.PitTran AS pt
	--WHERE pt.RowID = @pRowID;

	--SELECT @sRollCount = COUNT(DISTINCT pt.RowID)
	--FROM dbo.PitTran        AS pt
	--INNER JOIN dbo.PitShift AS ps
	--	ON pt.CompNo = ps.CompNo
	--	   AND ps.CageCodeIn = pt.CageCodeIn
	--	   AND ps.PitYear = pt.PitYear
	--	   AND ps.PitMonth = pt.PitMonth
	--	   AND ps.PitDate = @sThisPitDate
	--WHERE pt.RecStatus <> 'D'
	--	  AND pt.AgentCodeIn = @sAgentCodeIn;

	SELECT @sRollCount = COUNT(DISTINCT pt2.RowID)
	FROM dbo.PitTran       AS pt
	INNER JOIN dbo.PitTran AS pt2
		ON pt2.PitYear = pt.PitYear
		   AND pt2.PitMonth = pt.PitMonth
		   AND pt2.AgentCodeIn = pt.AgentCodeIn
		   AND pt2.CheckInDT <= pt.CheckInDT
	WHERE pt.RowID = @pRowID
		  AND pt2.RecStatus <> 'D';

    WITH cteAdviceAndComplaint AS
    (
        SELECT a.RowID,
               IIF(a.wAdviceStatus IN ( 'CLOSE', 'CANCEL', 'REJECT' ), 'CLOSE', 'OPEN') AS wOCStatus,
               a.wAgentCodeIn,
               'COMPLAIN,REQUEST'                                                       AS wType,
               a.wAdviceStatus                                                          AS wStatus,
               a.wUpdDt
        FROM CRM.dbo.eAdvice AS a WITH (NOLOCK)
        WHERE (a.wDate
              BETWEEN CAST(@sTripStartDateTime AS DATE) AND CAST(@sTripEndDateTime AS DATE)
              )
              AND a.wStatus = 'A'
              AND a.wAgentCodeIn = @sAgentCodeIn
        UNION ALL
        SELECT c.RowID,
               IIF(c.wComplaintStatus IN ( 'RESOLVED', 'CANCEL' ), 'CLOSE', 'OPEN') AS wOCStatus,
               c.wAgentCodeIn,
               'COMPLAIN,REQUEST'                                                   AS wType,
               c.wComplaintStatus                                                   AS wStatus,
               c.wUpdDt
        FROM CRM.dbo.eComplaint AS c WITH (NOLOCK)
        WHERE (c.wTranDt
              BETWEEN @sTripStartDateTime AND @sTripEndDateTime
              )
              AND c.wStatus = 'A'
              AND c.wAgentCodeIn = @sAgentCodeIn
    ),
         cteLastRecord AS
    (
        SELECT TOP 1
               ac.RowID,
               ac.wType
        FROM cteAdviceAndComplaint AS ac
        ORDER BY ac.wUpdDt DESC
    ),
         cteCount AS
    (
        SELECT COUNT(IIF(ac.wOCStatus = 'CLOSE', 1, NULL)) AS wFinishAdviceComplaint,
               COUNT(1)                                    AS wTotalAdviceComplaint
        FROM cteAdviceAndComplaint AS ac
    )
    SELECT @sFinishAdviceComplaint = c.wFinishAdviceComplaint,
           @sTotalAdviceComplaint  = c.wTotalAdviceComplaint,
           @sAdviceComplaintType   = lr.wType,
           @sAdviceComplaintRowID  = lr.RowID
    FROM cteCount AS c,
         cteLastRecord AS lr;

    WITH cteData AS
    (
        SELECT eg.RowID,
               eg.wAmount,
               eg.wUpdDt,
               sacl.wFxRate
        FROM CRM.dbo.eGift      AS eg
        LEFT JOIN @sAllCurrList AS sacl
            ON sacl.wCurrCode = eg.wCurrCode
        WHERE eg.wCrtDt
              BETWEEN @sTripStartDateTime AND @sTripEndDateTime
              AND eg.wReqAgentCodeIn = @sAgentCodeIn
    ),
         cteLastRecord AS
    (
        SELECT TOP 1
               d.RowID
        FROM cteData AS d
        ORDER BY d.wUpdDt DESC
    ),
         cteGiftAmount AS
    (
        SELECT ISNULL(SUM(d.wAmount * d.wFxRate), 0) AS wGiftAmount
        FROM cteData AS d
    )
    SELECT @sGiftAmount = a.wGiftAmount,
           @sGiftRid    = ISNULL(lr.RowID, 0)
    FROM cteLastRecord AS lr,
         cteGiftAmount AS a;

    WITH cteData AS
    (
        SELECT eg.RowID,
               eg.wAmount,
               eg.wUpdDt,
               sacl.wFxRate
        FROM CRM.dbo.eGift                   AS eg
        LEFT JOIN @sAllCurrList                    AS sacl
            ON sacl.wCurrCode = eg.wCurrCode
        WHERE eg.wReqAgentCodeIn = @sAgentCodeIn AND @sLastCustWinLossTranBeforeTripTripRid = @sLastTripRid -- get last trip record only if last custwinlosstran is within the last trip
			AND eg.wCrtDt
               BETWEEN @sStartDateTime AND @sEndDateTime
		UNION
        SELECT eg.RowID,
               eg.wAmount,
               eg.wUpdDt,
               sacl.wFxRate
        FROM CRM.dbo.eGift             AS eg
        LEFT JOIN @sAllCurrList              AS sacl
            ON sacl.wCurrCode = eg.wCurrCode
        WHERE eg.wReqAgentCodeIn = @sAgentCodeIn 
			AND eg.wCrtDt
               BETWEEN @sLastCustWinLossTranBeforeTripCheckInDT AND @sLastCustWinLossTranBeforeTripCheckOutDT
    ),
         cteLastRecord AS
    (
        SELECT TOP 1
               d.RowID
        FROM cteData AS d
        ORDER BY d.wUpdDt DESC
    ),
         cteGiftAmount AS
    (
        SELECT ISNULL(SUM(d.wAmount * d.wFxRate), 0) AS wGiftAmount
        FROM cteData AS d
    )
    SELECT @sLastGiftAmount = a.wGiftAmount,
           @sLastGiftRid    = ISNULL(lr.RowID, 0)
    FROM cteLastRecord AS lr,
         cteGiftAmount AS a;

	IF @pSkipSPCall = 0 
	BEGIN
		EXEC Rollsmary.spq.GetSuggestCompAmount @pAgentCodeIn = @sAgentCodeIn,                    -- varchar(14)
												@pYearMth = @sYearMth,                            -- varchar(6)
												@pCompAmount = @pCompAmount OUTPUT,               -- numeric(18, 4)
												@pThisMthCompAmount = @pThisMthCompAmount OUTPUT; -- numeric(18, 4)
	END
    --OP#20495 & 20658 Trip 在離場時加要加上MD跟進的接觸資訊
    SELECT @sOnSiteUsrCName        = ISNULL(mu.wCName, ''),
           @sOnSiteContactDatetime = emn.wOnSiteContactDt,
           @sOnSiteUsrId           = ISNULL(mu.wUsrId, ''),
           @sFollowUsrCName        = ISNULL(mu2.wCName, ''),
           @sFollowContactDatetime = emn.wFollowDt,
           @sFollowUsrId           = ISNULL(mu2.wUsrId, ''),
           @sFollowTeam            = ISNULL(mt.wName, ''),
		   @sIsAbsent			   = emn.wIsAbsent,
		   @sAbsentRemark		   = emn.wAbsentRemark
    FROM dbo.PitTran                         AS ecwlt
    INNER JOIN Rollsmary.dbo.eMDContactNotes AS emn
        ON ecwlt.RollTranNo = emn.wRollTranNo
    LEFT JOIN Rollsmary.dbo.mUsr             AS mu
        ON emn.wOnSiteContactBy = mu.RowID
    LEFT JOIN Rollsmary.dbo.mUsr             AS mu2
        ON emn.wFollowBy = mu2.RowID
    LEFT JOIN Rollsmary.dbo.eTeamMembers     AS etm
        ON etm.wUsrRID = emn.wFollowBy
           AND etm.wStatus = 'A'
           AND etm.wYearMth = ''
    LEFT JOIN Rollsmary.dbo.mTeam            AS mt
        ON mt.RowId = etm.wTeamRID
    WHERE ecwlt.RowID = @pRowID AND ecwlt.RecStatus <> 'D';

	-- OP#30489, 玩家TRIP訊息 加入"現金存入" OR "匯款"
	WITH cteBatchGuidLst AS
	(
		SELECT ercd.wBatchGuid,
			   pt.RowID AS PitTranRID,
			   pt.RollTranNo
		FROM dbo.PitTran                           AS pt
		INNER JOIN Rollsmary.dbo.eRollingCentreDtl AS ercd
			ON ercd.wRefNo = pt.RollTranNo
		WHERE pt.RollTranNo <> ''
			  AND ercd.wType = 'ROLLING'
			  AND ercd.wStatus = 'O'
			  AND pt.RowID = @pRowID
			  AND pt.RecStatus <> 'D'
	),
		 cteData AS
	(
		SELECT bgl.RollTranNo,
			   bgl.PitTranRID,
			   ercd.wSourceType,
			   mlu.wTitle AS wCompNo_OrgName
		FROM cteBatchGuidLst                       AS bgl
		INNER JOIN Rollsmary.dbo.eRollingCentreDtl AS ercd
			ON ercd.wBatchGuid = bgl.wBatchGuid
		LEFT JOIN Rollsmary.dbo.eTransferCentre   AS etc
			ON etc.wGuid = ercd.wGuid
		LEFT JOIN RollsMary.dbo.mCompany AS mc
			ON mc.wCompNo = ercd.wCompNo_Org
		LEFT JOIN RollsMary.dbo.mLookUp AS mlu
			ON mlu.wCode = mc.wLocation 
			AND mlu.wType = 'COUNTRY'
		WHERE (
				  (
					  ercd.wType = 'ECHIP_B'
					  AND ercd.wTranType = 'CR'
				  )
				  OR ercd.wType = 'CASH'
					 AND ercd.wTranType = 'CS'
			  )
			  AND ISNULL(etc.wRollBackGuid, '') = ''
	)
	SELECT TOP 1
		   @sSourceType = STUFF(
						  (
							  SELECT DISTINCT
									 ',' + IIF(s.wSourceType = 'WIN_R', N'匯款', N'現金存入')
							  FROM cteData AS s
							  WHERE s.RollTranNo = d.RollTranNo
									AND s.PitTranRID = d.PitTranRID
							  ORDER BY ',' + IIF(s.wSourceType = 'WIN_R', N'匯款', N'現金存入') DESC
							  FOR XML PATH('')
						  ),
						  1,
						  1,
						  ''
							   ),
			@sSourceLocation = STUFF(
						  (
							  SELECT DISTINCT
									 ',' + s.wCompNo_OrgName
							  FROM cteData AS s
							  WHERE s.RollTranNo = d.RollTranNo
									AND s.PitTranRID = d.PitTranRID
							  FOR XML PATH('')
						  ),
						  1,
						  1,
						  ''
							   )
	FROM cteData AS d;

	--OP#43915 [Sunpeople MSG] 在場人數
	BEGIN
		DECLARE @sDate DATE, @sCompNo INT, @sCageCodeIn VARCHAR(14)

		SELECT @sDate = ps.PitDate
		,@sCompNo = ps.CompNo
		,@sCageCodeIn = ps.CageCodeIn
		FROM dbo.PitTran AS ps 
		WHERE ps.RowID = @pRowID;

		WITH cteAllRollTran AS
		(
			SELECT RowID,
				   wTranNo,
				   wAgentCodeIn,
				   wCageCodeIn,
				   wAgentStaffName,
				   wCompNo,
				   wStatus,
				   wStatus_Place,
				   wShowType
			FROM Rollsmary.arch.vwRollTran WITH (NOLOCK)
			UNION ALL
			SELECT RowID,
				   wTranNo,
				   wAgentCodeIn,
				   wCageCodeIn,
				   wAgentStaffName,
				   wCompNo,
				   wStatus,
				   wStatus_Place,
				   wShowType
			FROM Rollsmary.dbo.eRollTran WITH (NOLOCK)
		)
		SELECT DISTINCT
			   rt.RowID,
			   rt.wTranNo,
			   rt.wAgentCodeIn,
			   rt.wCageCodeIn,
			   rt.wAgentStaffName,
			   rt.wCompNo,
			   rt.wStatus,
			   rt.wStatus_Place,
			   rt.wShowType
		INTO #sAllRollTranByCompNo
		FROM cteAllRollTran AS rt
		WHERE (
				  rt.wCompNo = @sCompNo
				  AND rt.wCageCodeIn = @sCageCodeIn
			  )
			  AND NOT (
						  rt.wStatus = 'C'
						  AND rt.wStatus_Place = 'C'
					  )
		
		-- 在場戶口人數
		SELECT @sTtlAgentCount = COUNT(DISTINCT rt.wAgentCodeIn)
		FROM #sAllRollTranByCompNo AS rt WITH (NOLOCK)
		WHERE rt.wCompNo = @sCompNo
			  AND rt.wCageCodeIn = @sCageCodeIn
			  AND NOT (
						  rt.wStatus = 'C'
						  AND rt.wStatus_Place = 'C'
					  )
			  AND ISNULL(rt.wShowType, '') IN ( '', 'BX', 'E' )

		;WITH cteAllCustWinLossTran AS
		(
			SELECT pt.RecStatus,
				   pt.CompNo,
				   pt.CageCodeIn,
				   pt.PitDate
			FROM dbo.PitTran AS pt
		)
		SELECT @sDailyClientCount    = SUM(   CASE
												  WHEN cwt.RecStatus = 'A'
													   AND cwt.CompNo = @sCompNo
													   AND cwt.CageCodeIn = @sCageCodeIn THEN 1
												  ELSE 0
											  END
										  ),
			   @sDailyTtlClientCount = SUM(CASE WHEN cwt.CompNo = @sCompNo AND cwt.CageCodeIn = @sCageCodeIn THEN 1 ELSE 0 END)
		FROM cteAllCustWinLossTran AS cwt WITH (NOLOCK)
		WHERE cwt.PitDate = @sDate

		--VIP,VVIP 股東人數
		;WITH cteAgent AS
		(
			SELECT DISTINCT
				   rt.wAgentCodeIn
			FROM #sAllRollTranByCompNo AS rt WITH (NOLOCK)
			WHERE rt.wCompNo = @sCompNo
				  AND rt.wCageCodeIn = @sCageCodeIn
				  AND NOT (
							  rt.wStatus = 'C'
							  AND rt.wStatus_Place = 'C'
						  )
		),cteAgentCredit AS
		(
			SELECT SUM(CASE WHEN ISNULL(ac.wCapitalAmt, 0) > 0 THEN 1 ELSE 0 END) AS wShareCount
			FROM Rollsmary.dbo.vwAgentCredit AS ac WITH (NOLOCK)
			INNER JOIN cteAgent              AS a
				ON ac.wAgentCodeIn = a.wAgentCodeIn
			WHERE ac.wStatus = 'O'
		)
		SELECT @sVIPCount   = SUM(CASE WHEN ma.wAccountType = 'VIP' THEN 1 ELSE 0 END),
			   @sVVIPCount  = SUM(CASE WHEN ma.wAccountType = 'VVIP' THEN 1 ELSE 0 END),
			   @sShareCount =
			(
				SELECT cteAgentCredit.wShareCount FROM cteAgentCredit
			)
		FROM cteAgent                   AS ca
		INNER JOIN Rollsmary.dbo.mAgent AS ma
			ON ca.wAgentCodeIn = ma.wAgentCodeIn

		--其他人數
		;

		WITH cteAgent AS
		(
			SELECT DISTINCT
				   rt.wAgentCodeIn
			FROM #sAllRollTranByCompNo AS rt WITH (NOLOCK)
			WHERE rt.wCompNo = @sCompNo
				  AND rt.wCageCodeIn = @sCageCodeIn
				  AND NOT (
							  rt.wStatus = 'C'
							  AND rt.wStatus_Place = 'C'
						  )
		),cteAgentNotCredit AS
		(
			SELECT a.wAgentCodeIn
			FROM cteAgent                         AS a
			LEFT JOIN Rollsmary.dbo.vwAgentCredit AS ac WITH (NOLOCK)
				ON ac.wAgentCodeIn = a.wAgentCodeIn
				   AND ac.wStatus = 'O'
				   AND ISNULL(ac.wCapitalAmt, 0) > 0
			WHERE ac.wAgentCodeIn IS NULL
		)
		SELECT @sOtherCount = COUNT(*)
		FROM cteAgentNotCredit         AS ca
		LEFT JOIN Rollsmary.dbo.mAgent AS ma
			ON ca.wAgentCodeIn = ma.wAgentCodeIn
			   AND
			   (
				   ma.wAccountType = 'VIP'
				   OR ma.wAccountType = 'VVIP'
			   )
		WHERE ma.wAgentCodeIn IS NULL;
	END


    ;WITH ctePitTranSMS AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY cwt.RowID ORDER BY pts.UUID DESC) AS RN,
               cwt.RowID,
               ISNULL(pts.InputType, '')                                         AS InputType,
               ISNULL(pts.CheckInSMS, 'N')                                       AS CheckInSMS,
               ISNULL(pts.CheckOutSMS, 'Y')                                      AS CheckOutSMS,
               ISNULL(pts.EditSMS, 'N')                                          AS EditSMS,
               ISNULL(pts.AddCapitalSMS, 'N')                                    AS AddCapitalSMS,
               ISNULL(pts.PotentialSMS, 'N')                                     AS PotentialSMS,
               ISNULL(pts.FollowSMS, 'N')                                        AS FollowSMS
        FROM #sCustWinLossTran   AS cwt
        LEFT JOIN dbo.PitTranSMS AS pts
            ON pts.UUID <= @pUUID
               AND cwt.RowID = pts.PitTranRID
    )
	SELECT cwt.RowID                                                                                                  AS RowID,
		   @slTripRid                                                                                                 AS TripRid,
		   @sTripTitle                                                                                                AS TripTitle,
		   @sTripStartDateTime                                                                                        AS TripStartDateTime, /*(CASE WHEN ISNULL(@sTripPlayType, '') <> '' THEN @sTripStartDateTime ELSE cwt.wRealStartTime END)*/
		   (CASE
				WHEN ISNULL(@sTripPlayType, '') <> '' THEN
					@sTripEndDateTime
				ELSE
					@sNow
			END
		   )                                                                                                          AS TripEndDateTime,
		   IIF(@sTripPlayType = 'BOOKING', N'預約', @sTripPlayType)                                                     AS TripPlayType,
		   @sTripType                                                                                                 AS TripType,
		   @sTripRemark                                                                                               AS TripRemark,
		   @sTripStatus                                                                                               AS TripStatus,
		   ISNULL(@sLastTripRid, 0)                                                                                   AS LastTripRid,
		   @sAgentCodeIn                                                                                              AS AgentCodeIn,
		   @sAgentCode                                                                                                AS AgentCode,
		   @sAgentCode_Display                                                                                        AS AgentCode_Display,
		   @sAgentName                                                                                                AS AgentName,
		   ISNULL(@sAgentNickName, '')                                                                                AS AgentNickName,
		   @sAgentWrittenLang                                                                                         AS AgentWrittenLang,
		   IIF(cwt.AgentType = 'GAMBLERS', ma.wCName, ISNULL(c.CustName, ptc.CustName))                               AS CustName,
		   @sRollCount                                                                                                AS RollCount,
		   @sIsCageFirst                                                                                              AS IsCageFirst,
		   @sIsGrpFirst                                                                                               AS IsGrpFirst,
		   ISNULL(@sCapital, 0)                                                                                       AS Capital,
		   cwt.CurrCode                                                                                               AS CurrCode,
		   cwt.WinLoss                                                                                                AS CustWinLoss,
		   cwt.WinLossHKD                                                                                             AS CustWinLossHKD,
		   CAST(cwt.RecStatus AS VARCHAR(1))                                                                          AS RecStatus,
		   cwt.CheckInDT                                                                                              AS StartTime,
		   ISNULL(cwt.EndTime, @sNow)                                                                                 AS EndTime,
		   cwt.CheckInDT                                                                                              AS RealStartTime,
		   cwt.CheckOutDT                                                                                             AS RealEndTime,
		   ISNULL(@sThisWinLoss, 0)                                                                                   AS ThisWinLoss,
		   ISNULL(@sWinLoss, 0)                                                                                       AS WinLoss,
		   ISNULL(@sRolling, 0)                                                                                       AS Rolling,
		   @sDailyClientCount																						  AS DailyClientCount,
           @sDailyTtlClientCount																					  AS DailyTtlClientCount,
           @sTtlAgentCount																							  AS TtlAgentCount,
           @sVIPCount																								  AS VIPCount,
           @sVVIPCount																								  AS VVIPCount,
           @sShareCount																								  AS ShareCount,
           @sOtherCount																								  AS OtherCount,
		   ISNULL(@sDaysAfterLastCheckIn, 0)                                                                          AS DaysAfterLastCheckIn,
		   ISNULL(@sDaysAfterLastCheckInComp, '')                                                                     AS DaysAfterLastCheckInComp,
		   @sDaysAfterLastCheckInDate                                                                                 AS DaysAfterLastCheckInDate,
		   cwt.PlayType                                                                                               AS PlayType,
		   @sDaysAfterAgentCreated                                                                                    AS DaysAfterAgentCreated,
		   ISNULL(@sCountry, '')                                                                                      AS Country,
		   ISNULL(@sProvince, '')                                                                                     AS Province,
		   ISNULL(@sCity, '')                                                                                         AS City,
		   ISNULL(@sCounty, '')                                                                                       AS County,
		   ISNULL(@sStreet, '')                                                                                       AS Street,
		   @sAgentIdentity                                                                                            AS CRMAgentIdentity,
		   @sFinishAdviceComplaint                                                                                    AS FinishAdviceComplaint,
		   @sTotalAdviceComplaint                                                                                     AS TotalAdviceComplaint,
		   @sTotalRolling                                                                                             AS TotalRolling,
		   @sTotalWinLoss                                                                                             AS TotalWinLoss,
		   @sMaxRollingKey                                                                                            AS MaxRollingKey,
		   @sStartDateTime                                                                                            AS LastTripStartDateTime,
		   @sEndDateTime                                                                                              AS LastTripEndDateTime,
		   @sLastTripCapital                                                                                          AS LastTripCapital,
		   @sLastTripWinLoss                                                                                          AS LastTripWinLoss,
		   @sLastTripRolling                                                                                          AS LastTripRolling,
		   ISNULL(@sGiftAmount, 0)                                                                                    AS GiftAmount,
		   ISNULL(@sLastGiftAmount, 0)                                                                                AS LastGiftAmount,
		   ISNULL(@sAdviceComplaintType, '')                                                                          AS AdviceComplaintType,
		   ISNULL(@sAdviceComplaintRowID, 0)                                                                          AS AdviceComplaintRowID,
		   ISNULL(@sGiftRid, 0)                                                                                       AS GiftRid,
		   ISNULL(@sLastGiftRid, 0)                                                                                   AS LastGiftRid,
		   ISNULL(@sContactRemark, '')                                                                                AS ContactRemark,
		   ISNULL(@sOnSiteRemark, '')                                                                                 AS OnSiteRemark,
		   cwt.CustRemark                                                                                             AS CustRemark,
		   @sOnSiteContactDatetime                                                                                    AS OnSiteContactDatetime,
		   @sOnSiteUsrCName                                                                                           AS OnSiteUsrCName,
		   @sOnSiteUsrId                                                                                              AS OnSiteUsrId,
		   @sFollowContactDatetime                                                                                    AS FollowContactDatetime,
		   @sFollowUsrCName                                                                                           AS FollowUsrCName,
		   @sFollowUsrId                                                                                              AS FollowUsrId,
		   @sFollowTeam																								  AS FollowTeam,
		   @sIsAbsent																								  AS IsAbsent,
		   @sAbsentRemark																							  AS AbsentRemark,
		   @sBPlayRefNo                                                                                               AS BPlayRefNo,
		   @sAgentPortionStr                                                                                          AS BPlayAgentPortionStr,
		   ISNULL(@sThisRolling, 0)                                                                                   AS ThisRolling,
		   IIF(ISNULL(cwt.OperateType, '') = '', IIF(ISNULL(ert.wRefNoOperate, '') <> '', 'OP', ''), cwt.OperateType) AS OperateType,
		   @pThisMthCompAmount                                                                                        AS SuggestCompAmt,
		   pts.InputType                                                                                              AS InputType,
		   pts.CheckInSMS                                                                                             AS CheckInSMS,
		   pts.CheckOutSMS                                                                                            AS CheckOutSMS,
		   pts.EditSMS                                                                                                AS EditSMS,
		   pts.AddCapitalSMS                                                                                          AS AddCapitalSMS,
		   pts.PotentialSMS                                                                                           AS PotentialSMS,
		   pts.FollowSMS                                                                                              AS FollowSMS,
		   @sThisCompNo                                                                                               AS ThisCompNo,
		   @sThisCageCodeIn                                                                                           AS ThisCageCodeIn,
		   @sIsHighValued                                                                                             AS IsHighValued,
		   @sIsStar                                                                                                   AS IsStar,
		   @sIsCredit                                                                                                 AS IsCredit,
		   ISNULL(@sSourceType, '')                                                                                   AS SourceType,
		   ISNULL(@sSourceLocation, '')                                                                               AS SourceLocation,
		   @sAccountType                                                                                              AS AccountType,
		   @sLevelType                                                                                                AS LevelType,
		   cwt.CompNo,
		   mclg.wLineGrpCompCName                                                                                     AS LineGrpCompCName,
		   cwt.AgentType                                                                                              AS CustAgentType,
		   cwt.PitAuthType                                                                                            AS PitAuthType,
		   ptc.CustType																								  AS CustType,
		   cwt.RollTranNo																							  AS RollTranNo,
		   ert.wIsHiddenPlay																						  AS IsHiddenPlay
    FROM #sCustWinLossTran            AS cwt
    INNER JOIN ctePitTranSMS          AS pts
        ON pts.RowID = cwt.RowID
           AND pts.RN = 1
	LEFT JOIN Rollsmary.dbo.eRollTran AS ert
        ON cwt.RollTranNo = ert.wTranNo
    LEFT JOIN dbo.PitTranCust         AS ptc WITH (NOLOCK)
        ON (
               ptc.CustType IN ( 'CUST', 'WALKIN' )
               AND ptc.PitTranRID = cwt.RowID
               AND cwt.AgentType <> 'GAMBLERS'
           )
           OR
           (
               ptc.PitTranRID = cwt.RowID
               AND cwt.AgentType = 'GAMBLERS'
			   AND ptc.IsCust = 'Y'
           )
    LEFT JOIN dbo.Customer            AS c WITH (NOLOCK)
        ON c.RowID = ptc.ReferRID
    LEFT JOIN Rollsmary.dbo.mAgent    AS ma
        ON ma.RowID = ptc.ReferRID
    LEFT JOIN
		RollsMary.dbo.mCompanyLineGrp mclg WITH (NOLOCK)
	ON
		mclg.wExpireYearMth = ''
	AND
		cwt.CompNo = mclg.wCompNo
	AND
		cwt.CageCodeIn = mclg.wCageCodeIn
	AND
		mclg.wLineGrp = CASE @sAgentLineGrp WHEN N'外OW' THEN @sAgentLineGrp ELSE '' END 
    WHERE ISNULL(ert.wTelbSessionID, 0) = 0
    ORDER BY cwt.RecStatus,
		     cwt.CheckOutDT;

    --PRINT dbo.fnUTC8Now();

    IF OBJECT_ID('tempdb..#sAllRollTranByAgentCodeIn') IS NOT NULL
        DROP TABLE #sAllRollTranByAgentCodeIn;
    --IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
    --    DROP TABLE #sAllCurrList;
    IF OBJECT_ID('tempdb..#sCustWinLossTran') IS NOT NULL
        DROP TABLE #sCustWinLossTran;
    --IF OBJECT_ID('tempdb..#sLastTrip') IS NOT NULL
    --    DROP TABLE #sLastTrip;
    --IF OBJECT_ID('tempdb..#sLastTripCustWinLossTran') IS NOT NULL
    --    DROP TABLE #sLastTripCustWinLossTran;
    --IF OBJECT_ID('tempdb..#sTmpCustWinLossTran') IS NOT NULL
    --    DROP TABLE #sTmpCustWinLossTran;
    --IF OBJECT_ID('tempdb..#sLastCustWinLossTranBeforeTrip') IS NOT NULL
    --    DROP TABLE #sLastCustWinLossTranBeforeTrip;
    --IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
    --    DROP TABLE #sBPlayShareTelList;
    --IF OBJECT_ID('tempdb..#sTmpPitTranCapital') IS NOT NULL
    --    DROP TABLE #sTmpPitTranCapital;
    --IF OBJECT_ID('tempdb..#tmpAgentCustWinLoss') IS NOT NULL
    --    DROP TABLE #tmpAgentCustWinLoss;
	IF OBJECT_ID('tempdb..#sAllRollTranByCompNo') IS NOT NULL
        DROP TABLE #sAllRollTranByCompNo;
	
END;


















GO
