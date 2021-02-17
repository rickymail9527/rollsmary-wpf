SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMS10MLoss]
(
    @pRowID AS BIGINT,
    @pUUID AS  VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;
    
  --  DECLARE @sRtn TABLE
  --  (
  --      RowID                    BIGINT,
  --      AgentCode                NVARCHAR(20),
		--AgentCodeIn              VARCHAR(14),
  --      AgentCode_Display        NVARCHAR(30),
  --      AgentName                NVARCHAR(50),
  --      AgentNickName            NVARCHAR(40),
		--AppliedBy                NVARCHAR(50),
		--BPlayAgentPortionStr     NVARCHAR(300),
		--BPlayRefNo               VARCHAR(15),
		--CustName                 NVARCHAR(30),
		--CustRemark               NVARCHAR(200),
		--DaysAfterLastCheckIn     INT,
  --      RollCount                INT,
		--DaysAfterLastCheckInComp NVARCHAR(30),
		--LevelType                NVARCHAR(15),
		--CustAgentType            NVARCHAR(30),
		--ThisMonthGrpCount        INT,
		--AccountType              VARCHAR(15),
		--Country                  NVARCHAR(100),
  --      Province                 NVARCHAR(20),
  --      City                     NVARCHAR(20),
  --      County                   NVARCHAR(20),
		--CRMAgentIdentity         VARCHAR(20),
		--IsCageFirst              VARCHAR(1),
  --      IsGrpFirst               VARCHAR(1),
  --      --WinLoss                  NUMERIC(18, 4),
  --      --Rolling                  NUMERIC(18, 4),
  --		CurrCode				 VARCHAR(3),
	 -- 	AgentCreateDate			 DATETIME2,
  --      DaysAfterAgentCreated    INT,
		--OutstandingIOUSum		 NUMERIC(18, 4),
		--OutstandingIOUDaysPassed INT,
  --      /*AgentWrittenLang         VARCHAR(50),
  --      UpAgentCode_Display      NVARCHAR(30),
  --      UpAgentName              NVARCHAR(50),
  --      AgentStaffName           NVARCHAR(50),
        
        
        
  --      ThisMthRolling           NUMERIC(22, 4),
  --      IsCredit                 VARCHAR(1),
  --      OutStanding              NUMERIC(18, 4),
  --      IsShare                  VARCHAR(1),
  --      IsHighDeposit            VARCHAR(1),
  --      IsShareMth               VARCHAR(1),
        
  --      AgentType                NVARCHAR(50),
        
        
        
  --      ThisMonthCageCount       INT,
        
  --      Capital                  NUMERIC(18, 4),
  --      CapitalRemark            NVARCHAR(1000),
  --      LeaveRemark              NVARCHAR(200),
  --      CurrCode                 VARCHAR(3),
  --      CustWinLoss              NUMERIC(18, 4),
  --      Status                   VARCHAR(5),
  --      OperateType              VARCHAR(5),
  --      UpdDt                    DATETIME2(7),
  --      StartTime                DATETIME2(7),
  --      EndTime                  DATETIME2(7),
  --      RealEndTime              DATETIME2(7),

  --      DailyClientCount         INT,
  --      DailyTtlClientCount      INT,
  --      TtlAgentCount            INT,
  --      VIPCount                 INT,
  --      VVIPCount                INT,
  --      ShareCount               INT,
  --      OtherCount               INT,
        
        
  --      DaysAfterLastCheckInDate DATETIME2(7),
  --      -- ADD 'INTERNAL' For WCF, IF "[INTERNAL]" exist, this is internal sms using Staff API Flow (but now this must be Internal SMS
  --      CompStaffTel             VARCHAR(500),
  --      UpdByCName               NVARCHAR(30),
  --      UsrID                    VARCHAR(15),
  --      CompCName                NVARCHAR(30),
  --      CompEName                NVARCHAR(40),
  --      CageCName                NVARCHAR(30),
  --      CageEName                NVARCHAR(40),
  --      PlayType                 VARCHAR(10),
  --      ShowType                 VARCHAR(10),
  --      CapitalIOU               NUMERIC(18, 4),
  --      BPlayDtlRowID            BIGINT,
  --      IsShareGame              CHAR(1),
  --      IsGambleTableUp          CHAR(1),
  --      GambleTableUpAmt         NUMERIC(18, 4),
  --      SMSRemark                NVARCHAR(200),
  --      ShowSMSRemark            CHAR(1),
        

        
        
  --      Street                   NVARCHAR(20),
        
  --      OnSiteUsrId              VARCHAR(15),
  --      OnSiteUsrCName           NVARCHAR(30),
  --      OnSiteContactDatetime    DATETIME2(7),
  --      FollowUsrId              VARCHAR(15),
  --      FollowUsrCName           NVARCHAR(30),
  --      FollowContactDatetime    DATETIME2(7),
  --      FollowTeam               NVARCHAR(30),
  --      InputType                VARCHAR(10),
  --      CheckInSMS               CHAR(1),        
  --      AddCapitalSMS            CHAR(1),
  --      PotentialSMS             CHAR(1),
  --      FollowSMS                CHAR(1),
  --      ThisCompNo               INT,
  --      ThisCageCodeIn           VARCHAR(14),
  --      Location                 VARCHAR(50),
		--IsHighValued			 VARCHAR(1),*/	
		--CustType				 VARCHAR(10),
		--CheckOutSMS              CHAR(1),
  --      EditSMS                  CHAR(1),
		--ThisMthTotalWinLoss		 NUMERIC(18, 4),
		--ThisMthTotalRolling		 NUMERIC(18, 4),
		--Previous2ndMthTotalWinLoss		 NUMERIC(18, 4),
		--Previous2ndMthTotalRolling		 NUMERIC(18, 4),
		--TotalPlaceCnt			 INT,
		--TotalSelfPlayCnt		 INT,
		--TotalSelfPlayWinLoss	 NUMERIC(18, 4),
		--TotalWinLoss			 NUMERIC(18, 4),
		--TotalRolling			 NUMERIC(18, 4),
		--CreditAmt				 NUMERIC(22, 4),
		--CreditDate			 DATE,
		--AgentMDLatestUpdDt		 DATETIME2,
		--CustIDNo				 VARCHAR(30),
		--InDateTime				DATETIME2,
		--OutDateTime				DATETIME2,
		--PitAuthType            VARCHAR(10)
  --  );
  --  SELECT *
  --  FROM @sRtn AS sr;
  --  RETURN;

    --DECLARE @sPitTranRID BIGINT;
    --DECLARE @sPitTranCapitalResult Table(
    --	SeqNo INT,
    --    RecType VARCHAR(10),
    --    LeaveAction NVARCHAR(50),
    --    Amt NUMERIC(18, 4),
    --    DisplayType NVARCHAR(50),
    --    RecCat VARCHAR(10)
    --)

    DECLARE @sAgentHistoryFromBeginningResult Table(
    	wShowType nvarchar(1),
    	wYearMth nvarchar(6),
    	wValue	DECIMAL(18,4),
    	wAmountType nvarchar(30)
    )

	    DECLARE @sGetAgentSummaryCredit_UpLvl_V3_ResultData TABLE
    (
        wAgentCodeIn               VARCHAR(14),
        wAgentCode                 NVARCHAR(40),
        wAgentCode_Display         NVARCHAR(60),
        wCName                     NVARCHAR(60),
        wAgentLevel                INT,
        wIsDirectCreditAcc         CHAR(1),
        wUpLvlAgentCodeIn          VARCHAR(14),
        wUpLvlAgentCode_Display    NVARCHAR(60),
        wUpLvlCName                NVARCHAR(60),
        wURemark                   VARCHAR(20),
        wCreditAmt                 NUMERIC(18, 4) NOT NULL,
        wCapitalAmt                NUMERIC(18, 4) NOT NULL,
        wMthInterestAmt            NUMERIC(18, 4) NOT NULL,
        wCreditCapitalAmt          NUMERIC(18, 4) NOT NULL,
        wCashLoanAmt               NUMERIC(18, 4) NOT NULL,
        wMasterCasinoCreditAmt     NUMERIC(18, 4) NOT NULL,
        wEXPCreditAmt              NUMERIC(18, 4) NOT NULL,
        wTTLEXPCreditAmt           NUMERIC(18, 4) NOT NULL,
        wCreditAmtYellow           NUMERIC(18, 4) NOT NULL,
        wCreditAmtForeign          NUMERIC(18, 4) NOT NULL,
        wPokerCreditAmt            NUMERIC(18, 4) NOT NULL,
        wFreezeAmt                 NUMERIC(18, 4) NOT NULL,
        wTTLFreezeAmt              NUMERIC(18, 4) NOT NULL,
        --凍M(自己)
        wIOUFreezeAmt              NUMERIC(18, 4) NOT NULL,
        wIOUFreezeAmt_OD           NUMERIC(18, 4) NOT NULL,
        --凍M(下線)
        wTTLIOUFreezeAmt           NUMERIC(18, 4) NOT NULL,
        wTTLIOUFreezeAmt_OD        NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸
        wOutstanding_CAP           NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH           NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT        NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU           NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO           NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH            NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y             NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_loan        NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_Store       NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_NSettle     NUMERIC(18, 4) NOT NULL,
        wOutstanding_F             NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_loan        NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_Store       NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_NSettle     NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER         NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸 -- 未過期
        wOutstanding_CAP_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER_N      NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT_N      NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH_N          NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_N           NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_N_loan      NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_N           NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_N_loan      NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER_N       NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸 -- 已過期
        wOutstanding_CAP_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER_OD     NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT_OD     NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH_OD         NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_OD          NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_OD_loan     NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_OD          NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_OD_loan     NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER_OD      NUMERIC(18, 4) NOT NULL,
        --------------------------------------------	--------------------------

        --連下線 總 借貸
        wTTLOutstanding_CAP        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH         NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y          NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_loan     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_Store    NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_NSettle  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F          NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_loan     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_Store    NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_NSettle  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER      NUMERIC(18, 4) NOT NULL,
        --連下線 總 借貸 -- 未過期
        wTTLOutstanding_CAP_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER_N   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT_N   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH_N       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_N        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_N_loan   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_N        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_N_loan   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER_N    NUMERIC(18, 4) NOT NULL,
        --連下線 總 借貸 -- 已過期
        wTTLOutstanding_CAP_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER_OD  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT_OD  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH_OD      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_OD       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_OD_loan  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_OD       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_OD_loan  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER_OD   NUMERIC(18, 4) NOT NULL,
        ----------------------------------------------------------------------

        --連下線 已扣凍M 借貸
        wRealOutstanding_CAP       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH        NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y         NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F         NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER     NUMERIC(18, 4) NOT NULL,
        --連下線 已扣凍M 借貸 -- 未過期
        wRealOutstanding_CAP_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER_N  NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT_N  NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH_N      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y_N       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F_N       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER_N   NUMERIC(18, 4) NOT NULL,
        --連下線 已扣凍M 借貸 -- 已過期
        wRealOutstanding_CAP_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER_OD NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT_OD NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH_OD     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y_OD      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F_OD      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER_OD  NUMERIC(18, 4) NOT NULL,
        --------------------------------------------------------------------

        --罰息
        wIOUPenalty                NUMERIC(18, 4) NOT NULL,
        wIOUPenalty_Y              NUMERIC(18, 4) NOT NULL,
        wIOUPenalty_F              NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty             NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty_Y           NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty_F           NUMERIC(18, 4) NOT NULL,

	　　wIOUPenalty_CH				NUMERIC(18,4),
	　　wTTLIOUPenalty_CH			NUMERIC(18,4),
	　　wIOUPenalty_CH_ExpiryDate DATE,
        wDnLvlAgentCodeIn          VARCHAR(14)
    );

    DECLARE @sRowID BIGINT,
            @sRollTranNo VARCHAR(14),
            @sRollTranRID BIGINT,
			@sInDateTime DATETIME2,
			@sOutDateTime DATETIME2,
            @sAgentCodeIn VARCHAR(14),
            @sAgentCode NVARCHAR(20),
            @sAgentCode_Display NVARCHAR(30),
            @sAgentName NVARCHAR(50),
            @sAgentNickName NVARCHAR(40),
			@sPrevious2ndMthTotalRolling NUMERIC(18, 4),
			@sPrevious2ndMthTotalWinLoss NUMERIC(18, 4),
			@sThisMthTotalRolling NUMERIC(18, 4),
			@sThisMthTotalWinLoss NUMERIC(18, 4),
			@sTotalRolling NUMERIC(18, 4),
			@sTotalWinLoss NUMERIC(18, 4),
            @sCustName NVARCHAR(30),
            @sRollCount INT,
            @sAccountType VARCHAR(15),
            @sAppliedBy NVARCHAR(50),
            @sLevelType NVARCHAR(15),
            @sIsCageFirst VARCHAR(1) = 'N',
            @sIsGrpFirst VARCHAR(1) = 'N',
			@sStartTime DATETIME2(7),
            @sThisMonthGrpCount INT = 0,
            @sDaysAfterLastCheckIn INT,
            @sDaysAfterLastCheckInComp NVARCHAR(30),
			@sYearMth VARCHAR(6),
			@sCompNo INT,
            @sCageCodeIn VARCHAR(14),
            @sCurrCode VARCHAR(3),
            @sBPlayRefNo VARCHAR(15) = '',
            @sBPlayRowID AS BIGINT,
            @sBPlayDtlRowID AS BIGINT,
            @sAgentPortionStr NVARCHAR(300) = '',
			@sAgentCreateDate DATETIME2,
            @sDaysAfterAgentCreated INT,
			@sCustAgentType NVARCHAR(30),
            @sCustRemark NVARCHAR(200),
            @sCountry NVARCHAR(100),
            @sProvince NVARCHAR(20),
            @sCity NVARCHAR(20),
            @sCounty NVARCHAR(20),
			@sAgentIdentity VARCHAR(20),
			@sCustIDNo VARCHAR(30),
			@sLatestRollingAndWinLossMinDate DATE,
			@sNow	DATETIME2 = dbo.fnUTC8Now(),
			@sLatestRollingAndWinLossMaxDate DATE,
			@sLatestRollingAndWinLossMinYearMth VARCHAR(6),
			@sLatestRollingAndWinLossMaxYearMth VARCHAR(6),
			@sOutstandingIOUSum NUMERIC(18, 4),
			@sOutstandingIOUDaysPassed INT,
			@sTotalPlaceCnt INT,
			@sTotalSelfPlayCnt INT,
			@sTotalSelfPlayWinLoss NUMERIC(18, 4),
			@sCreditDate DATE,
			@sCreditAmt NUMERIC(22, 4),
			@sAgentMDLatestUpdDt DATETIME2,
			@sPitAuthType VARCHAR(10),
			@sCustType	VARCHAR(10);
	SET @sLatestRollingAndWinLossMaxDate = CAST(@sNow AS DATE)
	SET @sLatestRollingAndWinLossMinDate = dateadd(MONTH, -1, DATEFROMPARTS(YEAR(@sLatestRollingAndWinLossMaxDate), MONTH(@sLatestRollingAndWinLossMaxDate), 1))
    SET @sLatestRollingAndWinLossMinYearMth = LEFT(CONVERT(VARCHAR(8), @sLatestRollingAndWinLossMinDate, 112), 6)
	SET @sLatestRollingAndWinLossMaxYearMth = LEFT(CONVERT(VARCHAR(8), @sLatestRollingAndWinLossMaxDate, 112), 6)

    CREATE TABLE #sBPlayShareTelList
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

    SELECT fgcla.wCurrCode,
           fgcla.wCName,
           fgcla.wEName,
           fgcla.wFxRate,
           fgcla.wFxRateDivide,
           fgcla.wFxRate_Mth,
           fgcla.wFxRateDivide_Mth,
           fgcla.wToCurrCode,
           fgcla.wCurrCodeAvailable
    INTO #sAllCurrList
    FROM Rollsmary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    -----------------------------

    -- Get PitTram RowID by PitTranRollRID
    --SELECT @sPitTranRID = ptr.PitTranRID
    --FROM dbo.PitTranRoll AS ptr
    --WHERE ptr.RowID = @pPitTranRollRID;

    WITH ctePitTranRoll AS
    (
        SELECT ROW_NUMBER() OVER (ORDER BY ptr.UUID DESC) AS RN,
               ptr.PitTranRID,
               ptr.Rolling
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
         cteAllCustWinLossTran AS
    (
        SELECT pt.RowID                                                                                                                        AS RowID,
               pt.RollTranNo                                                                                                                   AS wRollTranNo,
               pt.CheckInDT                                                                                                                    AS wRealStartTime,
               pt.CheckOutDT                                                                                                                   AS wRealEndTime,
               pt.RecStatus                                                                                                                    AS wStatus,
               ISNULL(ptr.Rolling, 0)                                                                                                          AS wRollingAmt,
               pt.CompNo                                                                                                                       AS wCompNo,
               ''                                                                                                                              AS wBatchNo,
               pt.OperateType                                                                                                                  AS wOperateType,
               pt.UpdDT                                                                                                                        AS wUpdDT,
               pt.UpdBy                                                                                                                        AS wUpdBy,
               pt.CurrCode                                                                                                                     AS wCurrCode,
               pt.PlayType                                                                                                                     AS wPlayType,
               ''                                                                                                                              AS wCapitalRemark,
               ''                                                                                                                              AS wLeaveRemark,
               0                                                                                                                               AS wRelateCustWLTranRID,
               --ISNULL(pts.PotentialSMS, 'N')                                                AS wPotentialSMS,
               IIF(pt.AgentType = 'GAMBLERS', 'Y', 'N')                                                                                        AS wIsShareGame,
               ISNULL(ptst.IsTableUp, 'N')                                                                                                     AS wIsGambleTableUp,
               ISNULL(ptst.TableUpAmt, 0)                                                                                                      AS wGambleTableUpAmt,
               pt.AgentType                                                                                                                    AS wAgentType,
               IIF(ptc.CustType = 'WALKIN', ptc.CustRemark, c.CustRemark)                                                                      AS wCustRemark,
               'Y'                                                                                                                             AS wShowSMSRemark,
               pt.SMSRemark                                                                                                                    AS wSMSRemark,
               pt.CageCodeIn                                                                                                                   AS wCageCodeIn,
               ISNULL(c.RowID, 0)                                                                                                              AS wCustomerRid,
               IIF(pt.AgentType = 'GAMBLERS', ma.wCName, IIF(ptc.CustType = 'TELBCUST', mc.wTelbCustomerID, ISNULL(c.CustName, ptc.CustName))) AS wCustName,
			   pt.AgentCodeIn																												   AS wAgentCodeIn,
			   ISNULL(ci.IDNo , '')																											   AS wCustIDNo, 
			   pt.RollTranSection																												   AS wSection,
			   ptc.CustType																													   AS wCustType,
			   pt.PitAuthType
        FROM dbo.PitTran                  AS pt WITH (NOLOCK)
        LEFT JOIN ctePitTranRoll          AS ptr
            ON ptr.PitTranRID = pt.RowID
               AND ptr.RN = 1
        LEFT JOIN ctePitTranSeat          AS ptst
            ON ptst.PitTranRID = pt.RowID
               AND ptst.RN = 1
        LEFT JOIN dbo.PitTranCust         AS ptc WITH (NOLOCK)
            ON (
                   ptc.CustType IN ( 'CUST', 'WALKIN' )
                   AND ptc.PitTranRID = pt.RowID
                   AND pt.AgentType <> 'GAMBLERS'
               )
               OR
               (
                   ptc.PitTranRID = pt.RowID
                   AND pt.AgentType = 'GAMBLERS'
				   AND ptc.IsCust = 'Y'
               )
               OR
               (
                   ptc.CustType IN ( 'TELBCUST' )
                   AND ptc.PitTranRID = pt.RowID
                   AND pt.AgentType = 'AGENT'
               )
        LEFT JOIN dbo.Customer            AS c WITH (NOLOCK)
            ON c.RowID = ptc.ReferRID
		LEFT JOIN dbo.CustomerID AS ci
			ON ci.CustomerRID = c.RowID
        LEFT JOIN Rollsmary.dbo.mAgent    AS ma
            ON ma.RowID = ptc.ReferRID
        LEFT JOIN Rollsmary.dbo.mCustomer AS mc WITH (NOLOCK)
            ON mc.RowID = ptc.ReferRID
        WHERE pt.RowID = @pRowID
    )
    SELECT @sRowID               = cwt.RowID,
           @sRollTranNo          = cwt.wRollTranNo,
           @sCustName            = cwt.wCustName,
           @sStartTime           = cwt.wRealStartTime,
		   @sCompNo              = cwt.wCompNo,
		   @sCageCodeIn          = cg.wCageCodeIn,
           @sCurrCode            = cwt.wCurrCode,
		   @sCustAgentType       = cwt.wAgentType,
           @sCustRemark          = cwt.wCustRemark,
           @sAgentCodeIn		 = cwt.wAgentCodeIn,
		   @sCustIDNo		     = cwt.wCustIDNo,
		   @sPitAuthType		 = cwt.PitAuthType,
		   @sCustType			 = cwt.wCustType
    FROM cteAllCustWinLossTran       AS cwt WITH (NOLOCK)
    LEFT JOIN Rollsmary.dbo.mCompany AS c WITH (NOLOCK)
        ON cwt.wCompNo = c.wCompNo
    LEFT JOIN Rollsmary.dbo.mCage    AS cg WITH (NOLOCK)
        ON cwt.wCageCodeIn = cg.wCageCodeIn


    -- GET BPlayRefNo And Get 佔成數
    ;
    WITH cteAllRollTran AS
    (
        SELECT RowID,
               wRefNoBPlay,
               wTranNo,
			   ert.wInDateTime,
			   ert.wOutDateTime
        FROM Rollsmary.arch.vwRollTran ert WITH (NOLOCK)
		WHERE ert.wTranNo = @sRollTranNo
        UNION ALL
        SELECT RowID,
               wRefNoBPlay,
               wTranNo,
			   ert.wInDateTime,
			   ert.wOutDateTime
        FROM Rollsmary.dbo.eRollTran ert WITH (NOLOCK)
		WHERE ert.wTranNo = @sRollTranNo
    )
    SELECT TOP 1
           @sRollTranRID = ert.RowID,
           @sBPlayRefNo  = ISNULL(ert.wRefNoBPlay, ''),
		   @sInDateTime = ert.wInDateTime,
		   @sOutDateTime = ert.wOutDateTime
    FROM cteAllRollTran AS ert;


    WITH cteAllRollTran AS
    (
        SELECT RowID,
               wAgentCodeIn,
               wAgentStaffName,
               wIsCageFirst,
               wIsGrpFirst,
               wRollingKey,
               wRolling,
               wShowType,
               wCurrCode,
               wChipCode
        FROM Rollsmary.arch.vwRollTran WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wAgentCodeIn,
               wAgentStaffName,
               wIsCageFirst,
               wIsGrpFirst,
               wRollingKey,
               wRolling,
               wShowType,
               wCurrCode,
               wChipCode
        FROM Rollsmary.dbo.eRollTran WITH (NOLOCK)
    )
    SELECT /*@sAgentCodeIn    = r.wAgentCodeIn,*/
           @sIsCageFirst    = r.wIsCageFirst,
           @sIsGrpFirst     = r.wIsGrpFirst
           --@sCapital        = r.wRollingKey,
           --@sRolling        = CASE WHEN @sRolling <> 0 THEN @sRolling ELSE @sRollingInDtl * ISNULL(ccp.wFxRate, 1) END,
    FROM cteAllRollTran                         AS r WITH (NOLOCK)
    LEFT JOIN Rollsmary.dbo.mChipCurrencyPeriod AS ccp
        ON r.wCurrCode = ccp.wToCurrCode
           AND r.wChipCode = ccp.wChipCode
    WHERE r.RowID = @sRollTranRID;

    --PRINT @sBPlayRefNo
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

        IF (@sBPlayDtlRowID != -1)
        BEGIN
            INSERT INTO #sBPlayShareTelList
            EXEC Rollsmary.spq.GetSMSBPlayShareTelLst @sBPlayDtlRowID;

            SELECT @sAgentPortionStr = wAgentPortionStr
            FROM #sBPlayShareTelList WITH (NOLOCK)
            WHERE rowID = -1;
        END;
    END;

	INSERT INTO @sGetAgentSummaryCredit_UpLvl_V3_ResultData
        EXEC RollsMary.spq.GetAgentSummaryCredit_UpLvl_V3 @sAgentCodeIn,
                                                          'A',
                                                          'A',
                                                          'HKD';

    SELECT 
		@sOutstandingIOUSum
                = (gasculvrd.wRealOutstanding_CAP + gasculvrd.wRealOutstanding_MTH + gasculvrd.wRealOutstanding_MASTER + gasculvrd.wRealOutstanding_CREDIT + gasculvrd.wRealOutstanding_IOU
                    + gasculvrd.wRealOutstanding_CIO + gasculvrd.wRealOutstanding_F + gasculvrd.wRealOutstanding_Y
                    )
    FROM @sGetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd;

	SELECT @sOutstandingIOUDaysPassed = MAX(   CASE
                                        WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
                                        ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
                                    END
                                )
        FROM RollsMary.dbo.mAgent         AS ma
        LEFT JOIN RollsMary.dbo.mAgentIOU AS miou
            ON miou.wAgentCodeIn = ma.wAgentCodeIn
        WHERE (
                  miou.wCheckOutDateTime IS NOT NULL
                  OR miou.wAgentCodeIn IS NULL
              )
              AND miou.wMType <> 'CH'
              AND ma.wAgentCodeIn = @sAgentCodeIn;

	SELECT 		
		@sCreditAmt = 
		SUM(wMasterCasinoCreditAmt * currList.wFxRate) +	
		SUM(wCreditAmt * currList.wFxRate) +
		(SUM(wCreditCapitalAmt * currList.wFxRate) - SUM(wCreditPresetAmt * currList.wFxRate)) +
		SUM(wCreditPresetAmt * currList.wFxRate) +		
		SUM(wCashLoanAmt * currList.wFxRate) +
		SUM(wCreditAmtForeign * currList.wFxRate) +		
		SUM(wCreditAmtYellow * currList.wFxRate)			
	FROM RollsMary.dbo.eCreditTran ect
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		ect.wCurrCode = currList.wCurrCode
	WHERE 
		wAgentCodeIn = @sAgentCodeIn 
	AND 
		wStatus='O'	

	SELECT  
		@sCreditDate = MIN(ISNULL(ectp.wCreditStartDate, ect.wCreateDate))
	FROM RollsMary.dbo.eCreditTran AS ect
	INNER JOIN 
		RollsMary.dbo.mSettlePeriod AS msp ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
	LEFT JOIN 
		RollsMary.dbo.eCreditTranPreset AS ectp ON ectp.wCreditTranRefRID = ect.RowID
	WHERE 
		ect.wAgentCodeIn = @sAgentCodeIn

	SELECT
		@sTotalSelfPlayCnt = SUM(CASE AgentType WHEN 'GAMBLERS' THEN 1 ELSE 0 END),
		@sTotalPlaceCnt = COUNT(1)
	FROM
		dbo.PitTran WITH (NOLOCK)
	WHERE
		AgentCodeIn = @sAgentCodeIn
	AND
		RecStatus IN ('A', 'T')

	SELECT
		@sTotalSelfPlayWinLoss = SUM(CASE RecType WHEN 'LEAVE' THEN ptc.Amt ELSE -ptc.Amt END)
	FROM
		dbo.PitTran pt WITH (NOLOCK)
	INNER JOIN
		PitTranCapital ptc WITH (NOLOCK)
	ON
		pt.RowID = ptc.PitTranRID      
	WHERE
		AgentCodeIn = @sAgentCodeIn
	AND
		pt.RecStatus IN ('A', 'T')
	AND
		AgentType = 'GAMBLERS'
	AND
		RecType IN ('LEAVE', 'CAPITAL')
	AND
		ptc.RecStatus = 'A'
    
	SELECT
		@sAgentMDLatestUpdDt = UpdDt
	FROM
		dbo.AgentMD WITH (NOLOCK)
	WHERE
		RecStatus = 'C'
	AND
		AgentCodeIn = @sAgentCodeIn
	--INSERT INTO
	--	@sPitTranCapitalResult
 --   EXEC [spq].[GetSMSPitTranCapital] @pRowID, @pUUID

	--SELECT
	--	@sWinLoss = SUM(CASE RecType WHEN 'LEAVE' THEN ptcr.Amt ELSE -ptcr.Amt END) * 10000
	--FROM
	--	@sPitTranCapitalResult ptcr
	--WHERE
	--	RecCat = 'New' 
	--AND 
	--	RecType IN ('LEAVE', 'CAPITAL')

    SELECT @sYearMth = wYear + wMonth
    FROM Rollsmary.dbo.mSettlePeriod WITH (NOLOCK)
    WHERE wCompNo = @sCompNo
          AND wCageCodeIn = @sCageCodeIn
          AND (CONVERT(DATE, @sStartTime)
          BETWEEN wStartDateTime AND wEndDateTime
              );

    -- 集團首次, 本館首次, 本金, 轉碼
    ;
    WITH cteAllRollTran AS
    (
        SELECT RowID,
               wAgentCodeIn,
               wAgentStaffName,
               wIsCageFirst,
               wIsGrpFirst,
               wRollingKey,
               wRolling,
               wShowType,
               wCurrCode,
               wChipCode
        FROM Rollsmary.arch.vwRollTran r WITH (NOLOCK)
		WHERE r.RowID = @sRollTranRID
        UNION ALL
        SELECT RowID,
               wAgentCodeIn,
               wAgentStaffName,
               wIsCageFirst,
               wIsGrpFirst,
               wRollingKey,
               wRolling,
               wShowType,
               wCurrCode,
               wChipCode
        FROM Rollsmary.dbo.eRollTran r WITH (NOLOCK)
		WHERE r.RowID = @sRollTranRID
    )
    SELECT /*@sAgentCodeIn    = r.wAgentCodeIn,*/
           @sIsCageFirst    = r.wIsCageFirst,
           @sIsGrpFirst     = r.wIsGrpFirst
           --@sCapital        = r.wRollingKey,
           --@sRolling        = CASE WHEN @sRolling <> 0 THEN @sRolling ELSE @sRollingInDtl * ISNULL(ccp.wFxRate, 1) END,
    FROM cteAllRollTran                         AS r WITH (NOLOCK)
    LEFT JOIN Rollsmary.dbo.mChipCurrencyPeriod AS ccp
        ON r.wCurrCode = ccp.wToCurrCode
           AND r.wChipCode = ccp.wChipCode;

	WITH cteEasyBetSessionID AS 
	(
		SELECT ett.wSessionID
        FROM RollsMary.dbo.eTelebetTran ett WITH (NOLOCK)
        WHERE ett.wAgentCodeIn = @sAgentCodeIn
	),
    cteAllRollTran AS
    (
        SELECT RowID,
               wAgentCodeIn,
               wInDateTime,
               wRolling,
               wCompNo,
               wCageCodeIn,
               wFxRate,
               wTranNo,
               wPeriodCodeIn
        FROM Rollsmary.arch.vwRollTran rt WITH (NOLOCK)
		--LEFT JOIN 
		--	cteEasyBetSessionID cebs
		--ON 
		--	cebs.wSessionID = rt.wTelbSessionID
		WHERE 
			rt.wAgentCodeIn = @sAgentCodeIn
   --     AND 
			--cebs.wSessionID IS NULL

        UNION ALL

        SELECT RowID,
               wAgentCodeIn,
               wInDateTime,
               wRolling,
               wCompNo,
               wCageCodeIn,
               wFxRate,
               wTranNo,
               wPeriodCodeIn
        FROM 
			Rollsmary.dbo.eRollTran rt WITH (NOLOCK)
		--LEFT JOIN 
		--	cteEasyBetSessionID cebs
		--ON 
		--	cebs.wSessionID = rt.wTelbSessionID
		WHERE 
			rt.wAgentCodeIn = @sAgentCodeIn
   --     AND 
			--cebs.wSessionID IS NULL
			
    )
    SELECT DISTINCT
           rt.RowID,
           rt.wAgentCodeIn,
           rt.wInDateTime,
           rt.wRolling,
           rt.wCompNo,
           rt.wCageCodeIn,
           rt.wFxRate,
           rt.wTranNo,
           rt.wPeriodCodeIn
    INTO #sAllRollTranByAgentCodeIn
    FROM cteAllRollTran AS rt

    SELECT @sRollCount      = COUNT(DISTINCT wTranNo)
    FROM #sAllRollTranByAgentCodeIn WITH (NOLOCK)
    WHERE wAgentCodeIn = @sAgentCodeIn
          AND wPeriodCodeIn LIKE '%' + @sYearMth + '%'


    SELECT @sThisMonthGrpCount  = COUNT(1)
    FROM #sAllRollTranByAgentCodeIn  AS art WITH (NOLOCK)
    INNER JOIN dbo.PitTran AS ecwlt WITH (NOLOCK)
        ON ecwlt.RollTranNo = art.wTranNo
    WHERE art.wAgentCodeIn = @sAgentCodeIn
          AND art.wPeriodCodeIn LIKE '%' + @sYearMth + '%';

    -- 戶口距上次入場天數
    IF @sIsGrpFirst != 'Y'
    BEGIN
        SELECT TOP 1
               @sDaysAfterLastCheckIn     = DATEDIFF(DAY, pt.CheckInDT, @sStartTime),
               @sDaysAfterLastCheckInComp = mc.wCName--,
               --@sDaysAfterLastCheckInDate = pt.CheckInDT
        FROM #sAllRollTranByAgentCodeIn   AS rt WITH (NOLOCK)
        INNER JOIN dbo.PitTran            AS pt WITH (NOLOCK)
            ON pt.RollTranNo = rt.wTranNo
        INNER JOIN Rollsmary.dbo.mCompany AS mc
            ON pt.CompNo = mc.wCompNo
        WHERE pt.CheckInDT < @sStartTime
        ORDER BY pt.CheckInDT DESC;
    END;
    ELSE
    BEGIN
        SET @sDaysAfterLastCheckIn = -1;
    END;

    SELECT @sAgentCode             = ma.wAgentCode,
           @sAgentCode_Display     = ma.wAgentCode_Display,
           @sAgentName             = ma.wCName,
           @sAgentNickName         = ma.wNickName,
           @sAccountType           = ma.wAccountType,
           @sLevelType             = ISNULL(mla.wTitle, ''),
           @sAppliedBy             = ISNULL(mlb.wTitle, ''),
		   @sAgentCreateDate	   = ma.wCreateDate,
           @sDaysAfterAgentCreated = DATEDIFF(DAY, ma.wCreateDate, @sNow),
           @sCountry               = mc.wCName,
           @sProvince              = mcd.wCName + mcd.wCSuffix,
           @sCity                  = mcd2.wCName + mcd2.wCSuffix,
           @sCounty                = mcd3.wCName + mcd3.wCSuffix
    FROM Rollsmary.dbo.mAgent           AS ma WITH (NOLOCK)
    LEFT JOIN Rollsmary.dbo.mAgentExt   AS mae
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

	INSERT INTO
		@sAgentHistoryFromBeginningResult
	EXEC [RollsMary].spq.[GetRptMDV4WinLossMthDtlWithMoreFilters] @sAgentCodeIn, 'N', '', 'A|B|F|Y', @sAgentCreateDate, @sLatestRollingAndWinLossMaxDate, 'Rolling|WinLoss'

	SELECT
		@sTotalRolling = SUM(CASE WHEN wAmountType = 'Rolling' THEN wValue ELSE 0 END),
		@sTotalWinLoss = SUM(CASE WHEN wAmountType = 'WinLoss' THEN wValue ELSE 0 END),
		@sPrevious2ndMthTotalRolling = SUM(CASE WHEN wAmountType = 'Rolling' AND wYearMth = @sLatestRollingAndWinLossMinYearMth THEN wValue ELSE 0 END),
		@sPrevious2ndMthTotalWinLoss = SUM(CASE WHEN wAmountType = 'WinLoss' AND wYearMth = @sLatestRollingAndWinLossMinYearMth THEN wValue ELSE 0 END),
		@sThisMthTotalRolling = SUM(CASE WHEN wAmountType = 'Rolling' AND wYearMth = @sLatestRollingAndWinLossMaxYearMth THEN wValue ELSE 0 END),
		@sThisMthTotalWinLoss = SUM(CASE WHEN wAmountType = 'WinLoss' AND wYearMth = @sLatestRollingAndWinLossMaxYearMth THEN wValue ELSE 0 END)
	FROM
		@sAgentHistoryFromBeginningResult

    SELECT @sAgentIdentity = ai.wAgentIdentity
    FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

    SELECT @sRowID                                                AS RowID,
           @sAgentCode                                            AS AgentCode,
		   @sAgentCodeIn										  AS AgentCodeIn,
           @sAgentCode_Display                                    AS AgentCode_Display,
           @sAgentName                                            AS AgentName,
           ISNULL(@sAgentNickName, '')                            AS AgentNickName,
		   @sAppliedBy											  AS AppliedBy,
		   @sAgentPortionStr                                      AS BPlayAgentPortionStr,
		   @sBPlayRefNo                                           AS BPlayRefNo,
		   pts.EditSMS,
		   pts.CheckOutSMS,
		   @sCustName                                             AS CustName,
		   ISNULL(@sCustRemark, '')                               AS CustRemark,
		   ISNULL(@sDaysAfterLastCheckIn, 0)                      AS DaysAfterLastCheckIn,
		   @sRollCount                                            AS RollCount,
		   ISNULL(@sDaysAfterLastCheckInComp, '')                 AS DaysAfterLastCheckInComp,
		   @sLevelType                                            AS LevelType,
		   ISNULL(@sCustAgentType, '')                            AS CustAgentType,
		   @sThisMonthGrpCount                                    AS ThisMonthGrpCount,
		   @sAccountType                                          AS AccountType,
		   ISNULL(@sCountry, '')                                  AS Country,
           ISNULL(@sProvince, '')                                 AS Province,
           ISNULL(@sCity, '')                                     AS City,
           ISNULL(@sCounty, '')                                   AS County,
		   @sAgentIdentity                                        AS CRMAgentIdentity,
		   @sIsCageFirst                                          AS IsCageFirst,
           @sIsGrpFirst                                           AS IsGrpFirst,
		   --@sWinLoss                                              AS WinLoss,
           --@sRolling                                              AS Rolling,
		   @sCurrCode                                             AS CurrCode,
           /*@sAgentWrittenLang                                     AS AgentWrittenLang,
           @sUpAgentCode_Display                                  AS UpAgentCode_Display,
           @sUpAgentName                                          AS UpAgentName,
           @sAgentStaffName                                       AS AgentStaffName,
           
           
           
           @sAgentType                                            AS AgentType,
           
           @sUpdDT                                                AS UpdDt,
           @sStartTime                                            AS StartTime,
           @sEndTime                                              AS EndTime,
           @sEndTime                                              AS RealEndTime,
           

           
           ISNULL(@sStreet, '')                                   AS Street,
           
           @sOnSiteContactDatetime                                AS OnSiteContactDatetime,
           @sOnSiteUsrCName                                       AS OnSiteUsrCName,
           @sOnSiteUsrId                                          AS OnSiteUsrId,
           @sFollowContactDatetime                                AS FollowContactDatetime,
           @sFollowUsrCName                                       AS FollowUsrCName,
           @sFollowUsrId                                          AS FollowUsrId,
           @sCompNo                                               AS ThisCompNo,
           @sCageCodeIn                                           AS ThisCageCodeIn,
           @sLocation                                             AS Location,
           @sIsHighValued                                         AS IsHighValued,*/
		   
		   ISNULL(@sCustType, '')								 AS CustType,
		   @sAgentCreateDate									  AS AgentCreateDate,
           @sDaysAfterAgentCreated                                AS DaysAfterAgentCreated,
		   @sOutstandingIOUSum									  AS OutstandingIOUSum,
		   @sOutstandingIOUDaysPassed							  AS OutstandingIOUDaysPassed,
		   ISNULL(@sThisMthTotalWinLoss, 0)						AS ThisMthTotalWinLoss,
		   @sThisMthTotalRolling								AS ThisMthTotalRolling,
		   ISNULL(@sPrevious2ndMthTotalWinLoss, 0)							AS Previous2ndMthTotalWinLoss,
		   @sPrevious2ndMthTotalRolling							AS Previous2ndMthTotalRolling,
		   @sTotalPlaceCnt										AS TotalPlaceCnt,
		   @sTotalSelfPlayCnt									AS TotalSelfPlayCnt,
		   ISNULL(@sTotalSelfPlayWinLoss, 0)					AS TotalSelfPlayWinLoss,
		   ISNULL(@sTotalWinLoss, 0)							AS TotalWinLoss,
		   @sTotalRolling										AS TotalRolling,
		   @sCreditAmt											AS CreditAmt,
		   @sCreditDate											AS CreditDate,
		   @sAgentMDLatestUpdDt									AS AgentMDLatestUpdDt,
		   @sCustIDNo											AS CustIDNo,
		   @sInDateTime											AS InDateTime,
		   @sOutDateTime										AS OutDateTime,
		   @sPitAuthType										AS PitAuthType
    FROM dbo.PitTranSMS AS pts
    WHERE 
		pts.UUID = @pUUID
	AND
		pts.PitTranRID = @pRowID;
    --FROM cteAllCustWinLossTran    AS cwt WITH (NOLOCK)
    --INNER JOIN cteOverShiftFilter AS fil
    --    ON cwt.RowID = fil.RowID
    --ORDER BY fil.wDate;

    --IF OBJECT_ID('tempdb..#TempList') IS NOT NULL
    --    DROP TABLE #TempList;
    IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
        DROP TABLE #sAllCurrList;
    IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
        DROP TABLE #sBPlayShareTelList;
    IF OBJECT_ID('tempdb..#sAllRollTranByAgentCodeIn') IS NOT NULL
        DROP TABLE #sAllRollTranByAgentCodeIn;
    --IF OBJECT_ID('tempdb..#sTmpPitTranCapital') IS NOT NULL
    --    DROP TABLE #sTmpPitTranCapital;
END;























GO
