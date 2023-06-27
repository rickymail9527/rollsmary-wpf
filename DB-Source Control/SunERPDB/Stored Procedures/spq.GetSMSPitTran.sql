SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSPitTran]
(
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
    @pRowID AS BIGINT,
    @pUUID AS  VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;
    
    /*
	DECLARE @sRtn TABLE
    (
        RowID                    BIGINT,
        PitDate                  DATE,
        AgentCode                NVARCHAR(20),
        AgentCode_Display        NVARCHAR(30),
        AgentName                NVARCHAR(50),
        AgentNickName            NVARCHAR(40),
        AgentWrittenLang         VARCHAR(50),
        UpAgentCode_Display      NVARCHAR(30),
        UpAgentName              NVARCHAR(50),
        AgentStaffName           NVARCHAR(50),
        CustName                 NVARCHAR(30),
        RollCount                INT,
        BPlayRefNo               VARCHAR(15),
        BPlayAgentPortionStr     NVARCHAR(300),
        ThisMthRolling           NUMERIC(22, 4),
        IsCredit                 VARCHAR(1),
        OutStanding              NUMERIC(18, 4),
        IsShare                  VARCHAR(1),
        IsHighDeposit            VARCHAR(1),
        IsShareMth               VARCHAR(1),
        AccountType              VARCHAR(15),
        AgentType                NVARCHAR(50),
        LevelType                NVARCHAR(15),
        AppliedBy                NVARCHAR(50),
        IsCageFirst              VARCHAR(1),
        IsGrpFirst               VARCHAR(1),
        ThisMonthCageCount       INT,
        ThisMonthGrpCount        INT,
        Capital                  NUMERIC(18, 4),
        CapitalRemark            NVARCHAR(1000),
        LeaveRemark              NVARCHAR(200),
        CurrCode                 VARCHAR(3),
        CustWinLoss              NUMERIC(18, 4),
        Status                   VARCHAR(5),
        OperateType              VARCHAR(5),
        UpdDt                    DATETIME2(7),
        StartTime                DATETIME2(7),
        EndTime                  DATETIME2(7),
        RealEndTime              DATETIME2(7),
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
        -- ADD 'INTERNAL' For WCF, IF "[INTERNAL]" exist, this is internal sms using Staff API Flow (but now this must be Internal SMS
        CompStaffTel             VARCHAR(500),
        UpdByCName               NVARCHAR(30),
        UsrID                    VARCHAR(15),
        CompCName                NVARCHAR(30),
        CompEName                NVARCHAR(40),
        CageCName                NVARCHAR(30),
        CageEName                NVARCHAR(40),
        PlayType                 VARCHAR(10),
        ShowType                 VARCHAR(10),
        CapitalIOU               NUMERIC(18, 4),
        BPlayDtlRowID            BIGINT,
        IsShareGame              CHAR(1),
        IsGambleTableUp          CHAR(1),
        GambleTableUpAmt         NUMERIC(18, 4),
        SMSRemark                NVARCHAR(200),
        ShowSMSRemark            CHAR(1),
        DaysAfterAgentCreated    INT,
        LikeRemark               NVARCHAR(200),
        CustAgentType            NVARCHAR(30),
        CustRemark               NVARCHAR(200),
        Country                  NVARCHAR(100),
        Province                 NVARCHAR(20),
        City                     NVARCHAR(20),
        County                   NVARCHAR(20),
        Street                   NVARCHAR(20),
        CRMAgentIdentity         VARCHAR(20),
        OnSiteUsrId              VARCHAR(15),
        OnSiteUsrCName           NVARCHAR(30),
        OnSiteContactDatetime    DATETIME2(7),
        FollowContactDatetime    DATETIME2(7),
        FollowUsrId              VARCHAR(15),
        FollowUsrCName           NVARCHAR(30),
        FollowTeam               NVARCHAR(30),
		IsAbsent				 CHAR(1),
		AbsentRemark			 NVARCHAR(3800),
        InputType                VARCHAR(10),
        CheckInSMS               CHAR(1),
        CheckOutSMS              CHAR(1),
        EditSMS                  CHAR(1),
        AddCapitalSMS            CHAR(1),
        PotentialSMS             CHAR(1),
        FollowSMS                CHAR(1),
        ThisCompNo               INT,
        ThisCageCodeIn           VARCHAR(14),
        Location                 VARCHAR(50),
		IsHighValued			 VARCHAR(1),
		CustIDNo				 VARCHAR(MAX),
		CustBirthDate			 DATE,
		CustType				 VARCHAR(10),
		PitAuthType				 VARCHAR(10),
		RollTranNo				 VARCHAR(14),
		CustomerRID				 BIGINT,
		InstantCommCutoff		 NUMERIC(18, 4),
		IsHiddenPlay			 CHAR(1),
		PitRemark				 NVARCHAR(500),--OP#43276,場面系統新增場面備註及訊息內容
		IsAllAuthCust			 CHAR(1)
    );
    SELECT *
    FROM @sRtn AS sr;
    RETURN;
	--*/

    --DECLARE @sPitTranRID BIGINT;

    DECLARE @sRowID BIGINT,
            @sCustWinLossBatchNo VARCHAR(14),
            @sRollTranNo VARCHAR(14),
            @sRollTranRID BIGINT,
            @sAgentCodeIn VARCHAR(14),
            @sAgentCode NVARCHAR(20),
            @sAgentCode_Display NVARCHAR(30),
            @sAgentLevel INT,
            @sAgentName NVARCHAR(50),
            @sAgentNickName NVARCHAR(40),
            @sUpAgentCode_Display NVARCHAR(30) = '',
            @sUpAgentName NVARCHAR(50) = '',
            @sAgentStaffName NVARCHAR(50),
            @sCustName NVARCHAR(30),
            @sRollCount INT,
            @sThisMthRolling NUMERIC(22, 4) = 0,
            @sIsCredit VARCHAR(1) = 'N',
            @sOutStanding NUMERIC(18, 4) = 0,
            @sIsShare VARCHAR(1) = 'N',
            @sIsHighDeposit VARCHAR(1) = 'N',
            @sIsShareMth VARCHAR(1) = 'N',
            @sAccountType VARCHAR(15),
            @sAgentType NVARCHAR(50),
            @sAppliedBy NVARCHAR(50),
            @sLevelType NVARCHAR(15),
            @sIsCageFirst VARCHAR(1) = 'N',
            @sIsGrpFirst VARCHAR(1) = 'N',
            @sCapital NUMERIC(18, 4),
            @sStartTime DATETIME2(7),
            @sEndTime DATETIME2(7),
            @sDate DATETIME,
            @sStatus VARCHAR(5),
            @sOperateType VARCHAR(5) = '',
            @sWinLoss NUMERIC(18, 4),
            @sRolling NUMERIC(18, 4),
            @sDailyClientCount INT,
            @sDailyTtlClientCount INT,
            @sVVIPCount INT,
            @sVIPCount INT,
            @sShareCount INT,
            @sOtherCount INT,
            @sThisMonthCageCount INT = 0,
            @sThisMonthGrpCount INT = 0,
            @sCompNo INT,
            @sCageCodeIn VARCHAR(14),
            @sLocationGrp VARCHAR(15),
            @sTtlAgentCount INT,
            @sDaysAfterLastCheckIn INT,
            @sDaysAfterLastCheckInComp NVARCHAR(30),
            @sDaysAfterLastCheckInDate DATETIME2(7),
            @sYearMth VARCHAR(6),
            @sCompStaffTel VARCHAR(500),
            @sAgentLineGrp NVARCHAR(10),
            @sAgentHasOverSea INT,
            @sCashCapital NUMERIC(18, 4),
            @sMarketingTel VARCHAR(4000),
            @sOverseaTeamTel VARCHAR(4000),
            @sDevelopmentTel VARCHAR(4000),
            @sUpdDT DATETIME2,
            @sUpdtBy BIGINT,
            @sUpdCName NVARCHAR(30),
            @sUsrID VARCHAR(15),
            @sCurrCode VARCHAR(3),
            @sBPlayRefNo VARCHAR(15) = '',
            @sBPlayRowID AS BIGINT,
            @sBPlayDtlRowID AS BIGINT,
            @sAgentPortionStr NVARCHAR(300) = '',
            @sAgentWrittenLang VARCHAR(50) = '',
            @sCompCName NVARCHAR(30),
            @sCompEName NVARCHAR(40),
            @sCageCName NVARCHAR(30),
            @sCageEName NVARCHAR(40),
            @sPlayType VARCHAR(10),
            @sCapitalRemark NVARCHAR(200),
            @sLeaveRemark NVARCHAR(200),
            @sShowType VARCHAR(10),
            @sCapitalIOU NUMERIC(18, 4),
            @sRelateCustWLTranRID BIGINT,
            @sPotentialSMS CHAR(1),
            @sIsShareGame CHAR(1),
            @sIsGambleTableUp CHAR(1),
            @sGambleTableUpAmt NUMERIC(18, 4),
            @sSMSRemark NVARCHAR(200),
            @sShowSMSRemark CHAR(1),
            @sDaysAfterAgentCreated INT,
            @sLikeRemark NVARCHAR(200),
            @sCustAgentType NVARCHAR(30),
            @sCustRemark NVARCHAR(200),
			@sCustType	VARCHAR(10),
            @sCountry NVARCHAR(100),
            @sProvince NVARCHAR(20),
            @sCity NVARCHAR(20),
            @sCounty NVARCHAR(20),
            @sStreet NVARCHAR(20),
            @sAgentIdentity VARCHAR(20),
            @sOnSiteUsrId VARCHAR(15),
            @sOnSiteUsrCName NVARCHAR(30),
            @sOnSiteContactDatetime DATETIME2(7),
            @sFollowUsrId VARCHAR(15),
            @sFollowUsrCName NVARCHAR(30),
            @sFollowContactDatetime DATETIME2(7),
			@sFollowTeam NVARCHAR(30),
			@sIsAbsent CHAR(1),
			@sAbsentRemark NVARCHAR(3800),
            @sLocation VARCHAR(50),
            @sIsHighValued VARCHAR(1) = 'N',
			@sCustIDNo VARCHAR(MAX), 
			@sCustBirthDate DATE,
			@sSection INT, 
			@sRollingInDtl NUMERIC(18, 4),
			@sPitAuthType	VARCHAR(10),
			@sCustomerRID BIGINT,
			@sRI_CommissionCutoff NUMERIC(18, 4),
			@sIsHiddenPlay CHAR(1),
			@sPitRemark NVARCHAR(500),--OP#43276,場面系統新增場面備註及訊息內容
			@sIsAllAuthCust CHAR(1) = 'N' --OP#44319,場面授權人自賭推送群組內容優化
    -- 各部門電話
    --SELECT @sMarketingTel = wValue FROM mSysTable WHERE wItemCode='STAFF_CASHROLLSMS';
    -- Temp Use    
    --SET @sMarketingTel = '+853-63007733,+853-62310033,+853-62243222,+853-62801988,+853-62339821,+853-62255222,+853-66368800,+853-66183800';
    --SET @sMarketingTel = '+853-63356338';
    SELECT @sMarketingTel = wValue
    FROM Rollsmary.dbo.mSysTable WITH (NOLOCK)
    WHERE wItemCode = 'MARKETING_STAFF_SMS';

    SELECT @sOverseaTeamTel = wValue
    FROM Rollsmary.dbo.mSysTable WITH (NOLOCK)
    WHERE wItemCode = 'OVERSEA_STAFF_SMS';

    --SET @sOverseaTeamTel = '+853-63002080,+853-63369933,+853-63382200,+853-63182299,+853-63006600,+853-63802266,+853-63383366,+853-66199366,+853-63216600,+853-63982299,+853-66169933,+853-63822266,+853-62528686,+853-62782299,+853-63101199,+853-63837711,+853-66935566,+853-62219922,+853-62271100,+853-66199066';
    SET @sDevelopmentTel = '';

    CREATE TABLE #TempList
    (
        wAgentCode                               NVARCHAR(20),
        wGroupNo                                 NVARCHAR(15),
        wAgentNo                                 NVARCHAR(20),
        wAgentCName                              NVARCHAR(50),
        wAgentEName                              NVARCHAR(40),
        wIsShareGrp                              NVARCHAR(20),
        wSmsSingleRoom                           VARCHAR(1),
        wLineGrp                                 NVARCHAR(10),
        wAgentCodeIn                             VARCHAR(14),
        wGroupType                               VARCHAR(2),
        wAgentLevel                              INT,
        wAgentCode_Display                       NVARCHAR(30),
        wRollSMSUnderAgent                       CHAR(1),
        wWrittenLang                             NVARCHAR(20),
        wCurrCode                                VARCHAR(3),
        wLocationGrp                             VARCHAR(15),
        wLocationCName                           NVARCHAR(30),
        wLocationEName                           NVARCHAR(30),
        wIOUType                                 VARCHAR(10),
        wType                                    VARCHAR(10),
        wIOUPenalty                              NUMERIC(18, 4),
        wIOULocalOutstandingSole                 NUMERIC(18, 4),
        wIOULocalOutstandingSoleLine             NUMERIC(18, 4),
        wIOULocalOutstandingAgent                NUMERIC(18, 4),
        wIOUGlobalOutstandingHKDSole             NUMERIC(18, 4),
        wIOUMacauOutstandingHKDSole              NUMERIC(18, 4),
        wIOUMacauOutstandingHKDSoleLine          NUMERIC(18, 4),
        wIOUMacauOutstandingHKDAgent             NUMERIC(18, 4),
        wIOUForeignOutstandingHKDSole            NUMERIC(18, 4),
        wIOUForeignOutstandingHKDSoleLine        NUMERIC(18, 4),
        wIOUForeignOutstandingHKDAgent           NUMERIC(18, 4),
        wIOULocalOutstanding                     NUMERIC(18, 4),
        wIOUGlobalOutstandingHKD                 NUMERIC(18, 4),
        wIOUMacauOutstandingHKD                  NUMERIC(18, 4),
        wIOUForeignOutstandingHKD                NUMERIC(18, 4),
        wIOULocalOutstandingCashSole             NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKDSole         NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKDSoleLine     NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKDAgent        NUMERIC(18, 4),
        wIOULocalOutstandingCash                 NUMERIC(18, 4),
        wIOUGlobalOutstandingCashHKD             NUMERIC(18, 4),
        wSIOULocalOutstandingYellowSole          NUMERIC(18, 4),
        wSIOUGlobalOutstandingYellowHKDSole      NUMERIC(18, 4),
        wSIOUGlobalOutstandingYellowHKDSoleLine  NUMERIC(18, 4),
        wSIOUGlobalOutstandingYellowHKDAgent     NUMERIC(18, 4),
        wSIOULocalOutstandingYellow              NUMERIC(18, 4),
        wSIOUGlobalOutstandingYellowHKD          NUMERIC(18, 4),
        wSIOULocalOutstandingForeignSole         NUMERIC(18, 4),
        wSIOUGlobalOutstandingForeignHKDSole     NUMERIC(18, 4),
        wSIOUGlobalOutstandingForeignHKDSoleLine NUMERIC(18, 4),
        wSIOUGlobalOutstandingForeignHKDAgent    NUMERIC(18, 4),
        wSIOULocalOutstandingForeign             NUMERIC(18, 4),
        wSIOUGlobalOutstandingForeignHKD         NUMERIC(18, 4),
        wFreezeAmtSole                           NUMERIC(18, 4),
        wFreezeGlobalAmtSole                     NUMERIC(18, 4),
        wFreezeAmtHKDSole                        NUMERIC(18, 4),
        wFreezeGlobalAmtHKDSole                  NUMERIC(18, 4),
        wFreezeAmt                               NUMERIC(18, 4),
        wFreezeGlobalAmt                         NUMERIC(18, 4),
        wFreezeAmtHKD                            NUMERIC(18, 4),
        wFreezeGlobalAmtHKD                      NUMERIC(18, 4),
        wFreezeAmtAgent                          NUMERIC(18, 4),
        wFreezeGlobalAmtAgent                    NUMERIC(18, 4),
        wFreezeAmtHKDAgent                       NUMERIC(18, 4),
        wFreezeGlobalAmtHKDAgent                 NUMERIC(18, 4),
        wFreezeAmtSoleLine                       NUMERIC(18, 4),
        wFreezeGlobalAmtSoleLine                 NUMERIC(18, 4),
        wFreezeAmtHKDSoleLine                    NUMERIC(18, 4),
        wFreezeGlobalAmtHKDSoleLine              NUMERIC(18, 4),
        wIOULocalOutstandingSoleStr              NVARCHAR(500),
        wIOULocalOutstandingAgentStr             NVARCHAR(500),
        wIOULocalOutstandingStr                  NVARCHAR(500),
        wBPlayRefNo                              VARCHAR(15),
        wBPlayAgentPortionStr                    NVARCHAR(300),
        wBPlayCompAgentPortionStr                NVARCHAR(300),
        wBPlayIsSecretPlay                       CHAR(1),
        wRemark                                  NVARCHAR(500),
        wBPlayRatio                              NUMERIC(18, 4),
        wIsSameLineGrp                           VARCHAR(1),
		wCFLabelOrg VARCHAR(30)-- OP#45202[SMS]合資不活躍/合資不達標label of orginal trigger person
    );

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

	CREATE TABLE #sTmpPitTranCapital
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

	DECLARE @sAllRollTranDtl TABLE
	(
		RowID BIGINT PRIMARY KEY,
        wTranNo VARCHAR(14),
        wAgentCodeIn VARCHAR(14),
        wSetType VARCHAR(5), 
		wRolling NUMERIC(22, 4)
	)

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
		 cteCustomerID AS 
	(
		SELECT ci.CustomerRID,
			   STRING_AGG(CAST(ci.IDNo AS VARCHAR(MAX)), '|') AS IDNo
		FROM dbo.CustomerID AS ci
		WHERE ci.RecStatus = 'A'
		GROUP BY ci.CustomerRID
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
               ''                                                                                                                              AS wLikeRemark,
               IIF(ptc.CustType = 'CUST', c.CustRemark, ptc.CustRemark)                                                                        AS wCustRemark,
               'Y'                                                                                                                             AS wShowSMSRemark,
               pt.SMSRemark                                                                                                                    AS wSMSRemark,
               pt.CageCodeIn                                                                                                                   AS wCageCodeIn,
               ISNULL(c.RowID, 0)                                                                                                              AS wCustomerRid,
               IIF(pt.AgentType = 'GAMBLERS', ma.wCName, IIF(ptc.CustType = 'TELBCUST', mc.wTelbCustomerID, ISNULL(c.CustName, ptc.CustName))) AS wCustName,
			   pt.AgentCodeIn																												   AS wAgentCodeIn,
			   IIF(pt.AgentType = 'GAMBLERS', ISNULL(ma.wIDNo, ''), ISNULL(ci.IDNo , ''))													   AS wCustIDNo, 
			   IIF(pt.AgentType = 'GAMBLERS', ISNULL(ma.wBirthDate, ''), ISNULL(c.BirthDate, ''))											   AS wCustBirthDate,
			   pt.RollTranSection																											   AS wSection,
			   ptc.CustType																													   AS wCustType,
			   pt.PitAuthType																												   AS wPitAuthType,
			   rt.wIsHiddenPlay																												   AS wIsHiddenPlay,
			   pt.PitRemark																													   AS PitRemark --OP#43276,場面系統新增場面備註及訊息內容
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
		LEFT JOIN cteCustomerID AS ci
			ON ci.CustomerRID = c.RowID
        LEFT JOIN Rollsmary.dbo.mAgent    AS ma
            ON ma.RowID = ptc.ReferRID
        LEFT JOIN Rollsmary.dbo.mCustomer AS mc WITH (NOLOCK)
            ON mc.RowID = ptc.ReferRID
		LEFT JOIN Rollsmary.dbo.eRollTran AS rt
			ON pt.RollTranNo = rt.wTranNo
        WHERE pt.RowID = @pRowID
    )
    SELECT @sRowID               = cwt.RowID,
           @sRollTranNo          = cwt.wRollTranNo,
           @sCustName            = cwt.wCustName,
           @sStartTime           = cwt.wRealStartTime,
           @sEndTime             = cwt.wRealEndTime,
           @sStatus              = cwt.wStatus,
           @sRolling             = cwt.wRollingAmt,
           @sCompNo              = cwt.wCompNo,
           @sCompCName           = c.wCName,
           @sCompEName           = c.wEName,
           @sCageCodeIn          = cg.wCageCodeIn,
           @sCageCName           = cg.wCName,
           @sCageEName           = cg.wEName,
           @sCustWinLossBatchNo  = cwt.wBatchNo,
           @sOperateType         = ISNULL(cwt.wOperateType, ''),
           @sCompStaffTel        = c.wSmsStaff,
           @sLocationGrp         = c.wLocationGrp,
           @sUpdDT               = cwt.wUpdDT,
           @sUpdtBy              = cwt.wUpdBy,
           @sCurrCode            = cwt.wCurrCode,
           @sPlayType            = cwt.wPlayType,
           @sCapitalRemark       = cwt.wCapitalRemark,
           @sLeaveRemark         = cwt.wLeaveRemark,
           @sRelateCustWLTranRID = (CASE WHEN ISNULL(cwt.wRelateCustWLTranRID, 0) = 0 THEN cwt.RowID ELSE cwt.wRelateCustWLTranRID END),
           --@sPotentialSMS        = cwt.wPotentialSMS,
           @sIsShareGame         = cwt.wIsShareGame,
           @sIsGambleTableUp     = cwt.wIsGambleTableUp,
           @sGambleTableUpAmt    = cwt.wGambleTableUpAmt,
           @sCustAgentType       = cwt.wAgentType,
           @sLikeRemark          = cwt.wLikeRemark,
           @sCustRemark          = cwt.wCustRemark,
           @sSMSRemark           = cwt.wSMSRemark,
           @sShowSMSRemark       = cwt.wShowSMSRemark,
           @sLocation            = c.wLocation,
		   @sAgentCodeIn		 = cwt.wAgentCodeIn,
		   @sCustIDNo		     = cwt.wCustIDNo,
		   @sCustBirthDate		 = cwt.wCustBirthDate,
		   @sSection			 = cwt.wSection,
		   @sCustType			 = cwt.wCustType,
		   @sPitAuthType		 = cwt.wPitAuthType,
		   @sCustomerRID		 = cwt.wCustomerRid,
		   @sIsHiddenPlay		 = cwt.wIsHiddenPlay,
		   @sPitRemark			 = cwt.PitRemark --OP#43276,場面系統新增場面備註及訊息內容
    FROM cteAllCustWinLossTran       AS cwt WITH (NOLOCK)
    LEFT JOIN Rollsmary.dbo.mCompany AS c WITH (NOLOCK)
        ON cwt.wCompNo = c.wCompNo
    LEFT JOIN Rollsmary.dbo.mCage    AS cg WITH (NOLOCK)
        ON cwt.wCageCodeIn = cg.wCageCodeIn
    --LEFT JOIN dbo.Customer    AS mc
    --    ON mc.RowID = cwt.wCustomerRid
    --WHERE cwt.RowID = @sPitTranRID

	--check isAllAuthCust --OP#44319,場面授權人自賭推送群組內容優化
    IF (   SELECT        COUNT( 1 )
           FROM          RollsMary.dbo.mAgentAuthAccess maaa
               LEFT JOIN RollsMary.dbo.mLookUp mlu
                         ON maaa.wAuTypeCode = mlu.wCode
           WHERE         maaa.wAgentCodeIn = (   SELECT CONVERT( VARCHAR(14), ReferRID )
                                                 FROM   dbo.PitTranCust
                                                 WHERE  PitTranRID = @sRowID AND IsCust = 'Y')
                     AND mlu.wType = 'AG_AUTH_ACCESS'
                     AND mlu.wCode IN ( 'AU_COMM', 'AU_IOU', 'AU_STORE' )
					 AND maaa.wValue = 'Y') = 3 --有**取佣,取存碼,簽貸款**權限之授權人為全授權
    BEGIN
        SET @sIsAllAuthCust = 'Y';
    END;

	-- Handle OperateType
	IF (@sOperateType = '')
	BEGIN
	    SELECT @sOperateType = IIF(ISNULL(ert.wRefNoOperate, '') <> '', 'OP', '') 
		FROM Rollsmary.dbo.eRollTran AS ert
		INNER JOIN dbo.PitTran AS pt ON pt.RollTranNo = ert.wTranNo
		WHERE pt.RowID = @pRowID
	END

    -- All RollTranDtl	
    ;
    WITH cteAllRollTranDtl AS
    (
        SELECT RowID,
               wTranNo,
               wAgentCodeIn,
               wSetType, 
			   wRolling
        FROM Rollsmary.arch.vwRollTranDtl WITH (NOLOCK)
		WHERE 
			wTranNo = @sRollTranNo
		AND 
			wSection = @sSection
        UNION ALL
        SELECT RowID,
               wTranNo,
               wAgentCodeIn,
               wSetType, 
			   wRolling
        FROM Rollsmary.dbo.eRollTranDtl WITH (NOLOCK)
		WHERE 
			wTranNo = @sRollTranNo
		AND 
			wSection = @sSection
    )
	INSERT INTO 
		@sAllRollTranDtl
    SELECT rtd.RowID,
           rtd.wTranNo,
           rtd.wAgentCodeIn,
           rtd.wSetType, 
		   rtd.wRolling
    FROM cteAllRollTranDtl AS rtd WITH (NOLOCK)
	
	SELECT 
		@sRollingInDtl = SUM(wRolling) 
	FROM 
		@sAllRollTranDtl;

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

    -- GET BPlayRefNo And Get 佔成數
    ;
    WITH cteAllRollTran AS
    (
        SELECT RowID,
               wRefNoBPlay,
               wTranNo
        FROM Rollsmary.arch.vwRollTran WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wRefNoBPlay,
               wTranNo
        FROM Rollsmary.dbo.eRollTran WITH (NOLOCK)
    )
    SELECT TOP 1
           @sRollTranRID = ert.RowID,
           @sBPlayRefNo  = ISNULL(ert.wRefNoBPlay, '')
    FROM cteAllRollTran AS ert
    WHERE ert.wTranNo = @sRollTranNo;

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

    -- 要加埋轉更前的上下數
    --;
    --WITH cteAllCustWinLossTran AS
    --(
    --    SELECT RowID,
    --           wRollTranNo,
    --           wRelateCustWLTranRID,
    --           wWinLoss
    --    FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
    --    UNION ALL
    --    SELECT RowID,
    --           wRollTranNo,
    --           wRelateCustWLTranRID,
    --           wWinLoss
    --    FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)		
    --)
    --SELECT @sWinLoss = SUM(cwt.wWinLoss)
    --FROM cteAllCustWinLossTran AS cwt WITH (NOLOCK)
    --WHERE cwt.wRollTranNo = @sRollTranNo
    --      AND
    --      (
    --          cwt.RowID = @sRelateCustWLTranRID
    --          OR cwt.wRelateCustWLTranRID = @sRelateCustWLTranRID
    --      );

    SELECT TOP 1
           @sWinLoss = ptr.WinLoss
    FROM dbo.PitTranRoll AS ptr
    WHERE ptr.UUID <= @pUUID
          AND ptr.PitTranRID = @pRowID
    ORDER BY ptr.UUID DESC;

    --SET @sWinLoss = 0;

    -- If need this customer winloss
    -- wBatchNo = @sCustWinLossBatchNo
    SELECT @sDate = ps.PitDate
	FROM dbo.PitTran AS ps 
	WHERE ps.RowID = @pRowID;

    --FROM dbo.PitShift AS ps WITH (NOLOCK)
    --WHERE ps.CompNo = @sCompNo
    --      AND ps.CageCodeIn = @sCageCodeIn
    --      AND ps.EndDT = dbo.fnShiftCurrEndDT();

    SELECT @sYearMth = wYear + wMonth
    FROM Rollsmary.dbo.mSettlePeriod WITH (NOLOCK)
    WHERE wCompNo = @sCompNo
          AND wCageCodeIn = @sCageCodeIn
          AND (CONVERT(DATE, @sStartTime)
          BETWEEN wStartDateTime AND wEndDateTime
              );

    --DECLARE @sUseArch VARCHAR(1)
    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

    --DECLARE @sTable VARCHAR(50),
    --        @sDateTime VARCHAR(20),
    --        @sUseArchCustWinLossTran VARCHAR(1);

    --SET @sTable = 'eCustWinLossTran';
    --SET @sDateTime = CONCAT(@sYearMth, '01');
    --EXEC spq.GetUseArch @pTable = @sTable,                           -- varchar(50)
    --                    @pDateTime = @sDateTime,                     -- varchar(20)
    --                    @pUseArch = @sUseArchCustWinLossTran OUTPUT; --varchar(1)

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
           @sAgentStaffName = r.wAgentStaffName,
           @sIsCageFirst    = r.wIsCageFirst,
           @sIsGrpFirst     = r.wIsGrpFirst,
           --@sCapital        = r.wRollingKey,
           @sRolling        = CASE WHEN @sRolling <> 0 THEN @sRolling ELSE @sRollingInDtl * ISNULL(ccp.wFxRate, 1) END,
           @sShowType       = ISNULL(r.wShowType, '')
    FROM cteAllRollTran                         AS r WITH (NOLOCK)
    LEFT JOIN Rollsmary.dbo.mChipCurrencyPeriod AS ccp
        ON r.wCurrCode = ccp.wToCurrCode
           AND r.wChipCode = ccp.wChipCode
    WHERE r.RowID = @sRollTranRID;

    --本場本金
    BEGIN
        -- PitTran Capital List
        INSERT INTO #sTmpPitTranCapital
        EXEC spq.GetSMSPitTranCapital @pPitTranRID = @pRowID, @pUUID = @pUUID;

        WITH cteCapital AS
        (
            SELECT SUM(stptc.Amt * sacl.wFxRate) AS wCapital
            FROM #sTmpPitTranCapital AS stptc
            INNER JOIN dbo.PitTran   AS pt
                ON pt.RowID = @pRowID -- 只計本場獨立本金	
            INNER JOIN #sAllCurrList AS sacl
                ON sacl.wCurrCode = IIF(ISNULL(pt.CurrCode, '') = '', 'HKD', pt.CurrCode)
            WHERE stptc.RecCat = 'NEW'
                  AND stptc.RecType = 'CAPITAL'
        )
        SELECT @sCapital = c.wCapital * 10000
        FROM cteCapital AS c;
    END;

    WITH cteAllRollTran AS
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
        FROM Rollsmary.arch.vwRollTran WITH (NOLOCK)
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
        FROM Rollsmary.dbo.eRollTran WITH (NOLOCK)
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
    WHERE rt.wAgentCodeIn = @sAgentCodeIn;
    --AND 
    --	ISNULL(wShowType,'') in ('','BX')
    -- 戶口的LineGrp & 現金加彩 (for 巿場部)
    SELECT @sAgentLineGrp = wLineGrp
    FROM Rollsmary.dbo.mAgent WITH (NOLOCK)
    WHERE wAgentCodeIn = @sAgentCodeIn;

    WITH cteAllRollTranDtlRatio AS
    (
        SELECT ertdr.wRollTypeCode,
               ertdr.wReferRID,
               ertdr.wRollRatio
        FROM Rollsmary.dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
        UNION ALL
        SELECT vrtdr.wRollTypeCode,
               vrtdr.wReferRID,
               vrtdr.wRollRatio
        FROM Rollsmary.arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK)
    )
    SELECT @sCashCapital = SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END),
           @sCapitalIOU  = SUM(CASE WHEN rtdr.wRollTypeCode != 'C' THEN rtdr.wRollRatio ELSE 0 END)
    FROM @sAllRollTranDtl             AS rtd
    INNER JOIN cteAllRollTranDtlRatio AS rtdr
        ON rtd.RowID = rtdr.wReferRID
    WHERE rtd.wSetType = 'KEY';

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
        --;WITH cteAllCustWinLossTran AS
        -- (
        --     SELECT RowID,
        --            wRealStartTime,
        --            wRollTranNo,
        --            wRelateCustWLTranRID
        --     FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
        --     UNION ALL
        --     SELECT RowID,
        --            wRealStartTime,
        --            wRollTranNo,
        --            wRelateCustWLTranRID
        --     FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
        -- )
        --SELECT TOP 1
        --       @sDaysAfterLastCheckIn     = DATEDIFF(DAY, ecwlt.wRealStartTime, @sStartTime),
        --       @sDaysAfterLastCheckInComp = mc.wCName,
        --       @sDaysAfterLastCheckInDate = ecwlt.wRealStartTime
        --FROM #sAllRollTranByAgentCodeIn  AS rt WITH (NOLOCK)
        --INNER JOIN cteAllCustWinLossTran AS ecwlt WITH (NOLOCK)
        --    ON ecwlt.wRollTranNo = rt.wTranNo
        --INNER JOIN dbo.mCompany          AS mc
        --    ON rt.wCompNo = mc.wCompNo
        --WHERE rt.wAgentCodeIn = @sAgentCodeIn
        --      AND ecwlt.RowID <> @sPitTranRID
        --      AND ISNULL(ecwlt.wRelateCustWLTranRID, 0) <> @sRelateCustWLTranRID
        --      AND ecwlt.RowID <> @sRelateCustWLTranRID
        --      AND ecwlt.wRealStartTime <= @sStartTime
        --ORDER BY ecwlt.wRealStartTime DESC;
        --SELECT * FROM #sAllRollTranByAgentCodeIn AS sartbaci;

		-- OP#44822 [Sunpople SMS] 客人場面SMS 入場資訊logic更改2
        SELECT TOP 1
               @sDaysAfterLastCheckIn     = DATEDIFF(DAY, pt.CheckInDT, @sStartTime),
               @sDaysAfterLastCheckInComp = mc.wCName,
               @sDaysAfterLastCheckInDate = pt.CheckInDT
        FROM #sAllRollTranByAgentCodeIn   AS rt WITH (NOLOCK)
        INNER JOIN dbo.PitTran            AS pt WITH (NOLOCK)
            ON pt.RollTranNo = rt.wTranNo
        INNER JOIN Rollsmary.dbo.mCompany AS mc
            ON pt.CompNo = mc.wCompNo
        WHERE pt.CheckInDT < @sStartTime
		AND pt.RollTranNo != @sRollTranNo
        ORDER BY pt.CheckInDT DESC;

		

    END;
    ELSE
    BEGIN
        SET @sDaysAfterLastCheckIn = -1;
    END;

    -- 本月轉碼場數, 本月轉碼數
    SELECT @sThisMthRolling = SUM(wRolling * wFxRate)
    FROM #sAllRollTranByAgentCodeIn WITH (NOLOCK)
    WHERE wAgentCodeIn = @sAgentCodeIn
          AND wPeriodCodeIn LIKE '%' + @sYearMth + '%'

	-- 本月轉碼場數
	-- 因為離場要出返同入場一樣數字..要用場面CUT OFF
    SELECT @sRollCount      = COUNT(DISTINCT wTranNo)           
    FROM #sAllRollTranByAgentCodeIn		AS rt WITH (NOLOCK)
	INNER JOIN dbo.PitTran				AS pt WITH (NOLOCK)
        ON pt.RollTranNo = rt.wTranNo
    WHERE rt.wAgentCodeIn = @sAgentCodeIn
          AND rt.wPeriodCodeIn LIKE '%' + @sYearMth + '%'
		  AND pt.CheckInDT <= @sStartTime
		  

    -- 本月轉碼場數, 本月轉碼數
    /* old version > OP#12360
	SELECT @sThisMonthCageCount = SUM(CASE WHEN wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn THEN 1 ELSE 0 END),
		@sThisMonthGrpCount = COUNT(*)
	FROM #sAllRollTranByAgentCodeIn WITH (NOLOCK)
	WHERE wAgentCodeIn = @sAgentCodeIn
		AND wPeriodCodeIn LIKE '%' + @sYearMth + '%'
	*/
    ;
    WITH cteAllCustWinLossTran AS
    (
        SELECT pt.RollTranNo
        FROM dbo.PitTran AS pt WITH (NOLOCK)
    )
    SELECT @sThisMonthCageCount = ISNULL(SUM(CASE WHEN art.wCompNo = @sCompNo AND art.wCageCodeIn = @sCageCodeIn THEN 1 ELSE 0 END), 0),
           @sThisMonthGrpCount  = COUNT(1)
    FROM #sAllRollTranByAgentCodeIn  AS art WITH (NOLOCK)
    INNER JOIN cteAllCustWinLossTran AS ecwlt WITH (NOLOCK)
        ON ecwlt.RollTranNo = art.wTranNo
    WHERE art.wAgentCodeIn = @sAgentCodeIn
          AND art.wPeriodCodeIn LIKE '%' + @sYearMth + '%';
    --AND 
    --	ISNULL(wShowType,'') in ('','BX')

    --SELECT @sUseArch = dbo.fnGetUseArch(@sDate)
    --SET @sDateTime = @sDate;
    --EXEC spq.GetUseArch @pTable = @sTable,                           -- varchar(50)
    --                    @pDateTime = @sDateTime,                     -- varchar(20)
    --                    @pUseArch = @sUseArchCustWinLossTran OUTPUT; --varchar(1)

    ;
    WITH cteAllCustWinLossTran AS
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
    --AND 
    --	ISNULL(rt.wShowType,'') in ('','BX')
    ),
         cteAgentCredit AS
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
    --AND 
    --	ISNULL(rt.wShowType,'') in ('','BX')
    ),
         cteAgentNotCredit AS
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

    SELECT @sAgentCode             = ma.wAgentCode,
           @sAgentCode_Display     = ma.wAgentCode_Display,
           @sAgentName             = ma.wCName,
           @sAgentNickName         = ma.wNickName,
           @sAgentWrittenLang      = ma.wWrittenLang,
           @sAccountType           = ma.wAccountType,
           @sAgentType             = ISNULL(ma.wAgentType, ''), --ISNULL(ml.wTitle, ''),
           @sLevelType             = ISNULL(mla.wTitle, ''),
           @sAppliedBy             = ISNULL(mlb.wTitle, ''),
           @sDaysAfterAgentCreated = DATEDIFF(DAY, ma.wCreateDate, dbo.fnUTC8Now()),
           @sCountry               = mc.wCName,
           @sProvince              = mcd.wCName + mcd.wCSuffix,
           @sCity                  = mcd2.wCName + mcd2.wCSuffix,
           @sCounty                = mcd3.wCName + mcd3.wCSuffix,
           @sStreet                = mae.wStreetCode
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

	--OP#43752 如果有MD幕老. 常駐地區要顯示MD幕老MD幕老的地區資料
	IF	EXISTS (
		SELECT 1 
		FROM RollsMary.dbo.mAgent ma
		WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn
		AND ma.wType = 'AUTH' 
		AND ma.wAuthIdentity = 'MDBOSS'
		AND ma.wStatus = 'A'
	)
	BEGIN
		SELECT 
			@sCountry               = mc.wCName,
			@sProvince              = mcd.wCName + mcd.wCSuffix,
			@sCity                  = mcd2.wCName + mcd2.wCSuffix,
			@sCounty                = mcd3.wCName + mcd3.wCSuffix
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN Rollsmary.dbo.mAgentExt   AS mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN Rollsmary.dbo.mCountry    AS mc
			ON mc.wCountryCode = ma.wNationality
		LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd
			ON mcd.wCountryDtlCode = mae.wProvinceCode
		LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd2
			ON mcd2.wCountryDtlCode = mae.wCityCode
		LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd3
			ON mcd3.wCountryDtlCode = mae.wCountyCode
		WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn
		AND ma.wType = 'AUTH' 
		AND ma.wAuthIdentity = 'MDBOSS'
		AND ma.wStatus = 'A'
	END


    PRINT @sAgentCodeIn;

    --SELECT @sCredit = ISNULL(wCreditAmt, 0) + ISNULL(wCreditCapitalAmt, 0),
    --	@sIsShare = CASE WHEN ISNULL(wCapitalAmt, 0) > 0 THEN 'Y' ELSE 'N' END,
    --	@sIsHighDeposit = CASE WHEN ISNULL(wStoreCashChip, 0) + ISNULL(wMthInterestAmt, 0) >= 10000000 THEN 'Y' ELSE 'N' END,
    --	@sIsShareMth = CASE WHEN ISNULL(wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END
    --FROM vwAgentCredit WITH (NOLOCK)
    --WHERE wAgentCodeIn = @sAgentCodeIn
    --	AND wStatus = 'O'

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
    SELECT @sIsHighValued = ISNULL(mai.wValue, 'N')
    FROM Rollsmary.dbo.mAgentIdentity AS mai
    WHERE mai.wType = 'HIGHLY_VALUED'
          AND mai.wAgentCodeIn = @sAgentCodeIn;

    -- 海外經驗, @sLocationGrp != 'mac01' 澳門入場唔理會
    SELECT @sAgentHasOverSea = COUNT(*)
    FROM #sAllRollTranByAgentCodeIn   AS rt WITH (NOLOCK)
    INNER JOIN Rollsmary.dbo.mCompany AS c
        ON c.wLocationGrp != 'mac01'
    WHERE rt.wAgentCodeIn = @sAgentCodeIn
          AND @sLocationGrp != 'mac01'

    --AND 
    --	ISNULL(rt.wShowType,'') in ('','BX')
    ;
    WITH cteAllForeignTran AS
    (
        SELECT eft.wAgentCodeIn
        FROM Rollsmary.dbo.eForeignTran AS eft WITH (NOLOCK)
        UNION ALL
        SELECT vft.wAgentCodeIn
        FROM Rollsmary.arch.vwForeignTran AS vft WITH (NOLOCK)
    )
    SELECT @sAgentHasOverSea = @sAgentHasOverSea + COUNT(*)
    FROM cteAllForeignTran AS ft
    WHERE ft.wAgentCodeIn = @sAgentCodeIn;

    -- 加巿場部的電話 A,E,X,Z線, 現金轉碼 > 100
    IF (
           @sAgentLineGrp = 'A'
           OR @sAgentLineGrp = 'X'
           OR @sAgentLineGrp = 'Z'
           OR @sAgentLineGrp = 'E'
       )
       AND @sCashCapital >= 1000000
    BEGIN
        SET @sCompStaffTel = CASE
                                 WHEN ISNULL(@sCompStaffTel, '') = '' THEN @sMarketingTel
                                 ELSE @sCompStaffTel + ',' + @sMarketingTel
                             END;
    END;

    -- 加業務發展部電話 VIP / VVIP
    IF @sAccountType IN ( '3', '4', '5', '6', '7' )
       OR @sIsShare = 'Y'
    BEGIN
        SET @sCompStaffTel = CASE
                                 WHEN ISNULL(@sCompStaffTel, '') = '' THEN @sDevelopmentTel
                                 ELSE @sCompStaffTel + ',' + @sDevelopmentTel
                             END;
    END;

    -- 加海外部電話 海外ROlling/ 海外團
    IF @sAgentHasOverSea > 0
    BEGIN
        SET @sCompStaffTel = CASE
                                 WHEN ISNULL(@sCompStaffTel, '') = '' THEN @sOverseaTeamTel
                                 ELSE @sCompStaffTel + ',' + @sOverseaTeamTel
                             END;
    END;

    INSERT INTO #TempList
    EXEC Rollsmary.spq.GetSMSLineIOUOutstanding @sCompNo,
                                                '',
                                                '',
                                                @sAgentCodeIn,
                                                @sCurrCode,
                                                '',
                                                '';

    -- EXEC spqGetAgentCommDrink 0, '201302', '1000010180', '', 'Y', 'Y', 'Y', '', '';
    SELECT @sAgentLevel = ISNULL(wAgentLevel, 1)
    FROM #TempList
    WHERE wAgentCodeIn = @sAgentCodeIn
          AND wGroupType = 'UP';

    IF (@sAgentLevel != 1)
    BEGIN
        SELECT TOP 1
               @sUpAgentCode_Display = wAgentCode_Display,
               @sUpAgentName         = wAgentCName
        FROM #TempList
        WHERE wAgentLevel = @sAgentLevel - 1
              AND wGroupType = 'UP';
    END;



    SELECT @sOutStanding = wIOUGlobalOutstandingHKD + wIOUGlobalOutstandingCashHKD + wSIOUGlobalOutstandingYellowHKD + wSIOUGlobalOutstandingForeignHKD - wFreezeAmtHKD
    FROM #TempList
    WHERE wAgentCodeIn = @sAgentCodeIn
          AND wGroupType = 'UP';

    SELECT @sUpdCName = wCName,
           @sUsrID    = wUsrId
    FROM Rollsmary.dbo.mUsr
    WHERE RowID = @sUpdtBy;

    SELECT @sAgentIdentity = ai.wAgentIdentity,
           @sAgentType     = (CASE WHEN ai.wIsCapital = 'Y' THEN 'AGENT' ELSE @sAgentType END)
    FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

    SELECT @sOnSiteUsrCName        = ISNULL(mu.wCName, ''),
           @sOnSiteContactDatetime = emn.wOnSiteContactDt,
           @sOnSiteUsrId           = ISNULL(mu.wUsrId, ''),
           @sFollowUsrCName        = ISNULL(mu2.wCName, ''),
           @sFollowContactDatetime = emn.wFollowDt,
           @sFollowUsrId           = ISNULL(mu2.wUsrId, ''),
           @sFollowTeam            = ISNULL(mt.wName, ''),
		   @sIsAbsent			   = emn.wIsAbsent,
		   @sAbsentRemark		   = emn.wAbsentRemark
    FROM Rollsmary.dbo.eMDContactNotes   AS emn
    LEFT JOIN Rollsmary.dbo.mUsr         AS mu
        ON emn.wOnSiteContactBy = mu.RowID
    LEFT JOIN Rollsmary.dbo.mUsr         AS mu2
        ON emn.wFollowBy = mu2.RowID
    LEFT JOIN Rollsmary.dbo.eTeamMembers AS etm
        ON etm.wUsrRID = emn.wFollowBy
           AND etm.wStatus = 'A'
           AND etm.wYearMth = ''
    LEFT JOIN Rollsmary.dbo.mTeam        AS mt
        ON mt.RowId = etm.wTeamRID
    WHERE emn.wRollTranNo = @sRollTranNo;

	-- Get RI即出佣金
	SELECT TOP 1 @sRI_CommissionCutoff = esti.wCommissionCutoff 
	FROM RollsMary.dbo.eSettleTranInstant esti
	INNER JOIN RollsMary.dbo.eSettleTranInstantDtlSum estids
		ON esti.wSettleTranNo = estids.wSettleTranNo
	WHERE 
		esti.wSettleType = 'RI'
		AND estids.wTranType = 'D'
		AND CAST(estids.wReferRID AS VARCHAR(14)) = @sRollTranNo
		AND esti.wType = 'NORMAL'

    ---- default value "GAMBLERS" if @sAgentType is empty
    --SELECT @sAgentType = CASE WHEN @sAgentType = '' THEN 'GAMBLERS'
    --						  ELSE @sAgentType
    --					 END
    --FROM dbo.mLookUp AS mlu
    --WHERE mlu.wType = 'ACCT_AGENTTYPE'
    --	  AND mlu.wCode = 'GAMBLERS';

    --;
    --WITH cteAllCustWinLossTran AS
    --(
    --    SELECT RowID,
    --           wRollTranNo,
    --           wRealStartTime,
    --           wRealEndTime,
    --           wStatus,
    --           wRollingAmt,
    --           wCompNo,
    --           wBatchNo,
    --           wOperateType,
    --           wUpdBy,
    --           wCurrCode,
    --           wPlayType,
    --           wCapitalRemark,
    --           wLeaveRemark,
    --           wRelateCustWLTranRID,
    --           wPotentialSMS,
    --           wIsShareGame,
    --           wIsGambleTableUp,
    --           wGambleTableUpAmt,
    --           wAgentType,
    --           wLikeRemark,
    --           wCustRemark,
    --           wShowSMSRemark,
    --           wSMSRemark,
    --           wCageCodeIn,
    --           wCustomerRid,
    --           wDate,
    --           wWinLoss,
    --           wUpdDt
    --    FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
    --    UNION ALL
    --    SELECT RowID,
    --           wRollTranNo,
    --           wRealStartTime,
    --           wRealEndTime,
    --           wStatus,
    --           wRollingAmt,
    --           wCompNo,
    --           wBatchNo,
    --           wOperateType,
    --           wUpdBy,
    --           wCurrCode,
    --           wPlayType,
    --           wCapitalRemark,
    --           wLeaveRemark,
    --           wRelateCustWLTranRID,
    --           wPotentialSMS,
    --           wIsShareGame,
    --           wIsGambleTableUp,
    --           wGambleTableUpAmt,
    --           wAgentType,
    --           wLikeRemark,
    --           wCustRemark,
    --           wShowSMSRemark,
    --           wSMSRemark,
    --           wCageCodeIn,
    --           wCustomerRid,
    --           wDate,
    --           wWinLoss,
    --           wUpdDt
    --    FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)

    --),
    --     cteOverShiftFilter AS
    --(
    --    SELECT RowID,
    --           wDate
    --    FROM cteAllCustWinLossTran
    --    WHERE (
    --              RowID = @sRelateCustWLTranRID
    --              OR wRelateCustWLTranRID = @sRelateCustWLTranRID
    --          )
    --          AND wRollTranNo = @sRollTranNo
    --)
    SELECT @sRowID                                                AS RowID,
           @sDate                                                 AS PitDate,
           @sAgentCode                                            AS AgentCode,
           @sAgentCode_Display                                    AS AgentCode_Display,
           @sAgentName                                            AS AgentName,
           ISNULL(@sAgentNickName, '')                            AS AgentNickName,
           @sAgentWrittenLang                                     AS AgentWrittenLang,
           @sUpAgentCode_Display                                  AS UpAgentCode_Display,
           @sUpAgentName                                          AS UpAgentName,
           @sAgentStaffName                                       AS AgentStaffName,
           @sCustName                                             AS CustName,
           @sRollCount                                            AS RollCount,
           @sBPlayRefNo                                           AS BPlayRefNo,
           @sAgentPortionStr                                      AS BPlayAgentPortionStr,
           @sThisMthRolling                                       AS ThisMthRolling,
           @sIsCredit                                             AS IsCredit,
           @sOutStanding                                          AS OutStanding,
           @sIsShare                                              AS IsShare,
           @sIsHighDeposit                                        AS IsHighDeposit,
           @sIsShareMth                                           AS IsShareMth,
           @sAccountType                                          AS AccountType,
           @sAgentType                                            AS AgentType,
           @sLevelType                                            AS LevelType,
           @sAppliedBy                                            AS AppliedBy,
           @sIsCageFirst                                          AS IsCageFirst,
           @sIsGrpFirst                                           AS IsGrpFirst,
           @sThisMonthCageCount                                   AS ThisMonthCageCount,
           @sThisMonthGrpCount                                    AS ThisMonthGrpCount,
           @sCapital                                              AS Capital,
           @sCapitalRemark                                        AS CapitalRemark,
           @sLeaveRemark                                          AS LeaveRemark,
           @sCurrCode                                             AS CurrCode,
           @sWinLoss                                              AS CustWinLoss,
           @sStatus                                               AS Status,
           @sOperateType                                          AS OperateType,
           @sUpdDT                                                AS UpdDt,
           @sStartTime                                            AS StartTime,
           @sEndTime                                              AS EndTime,
           @sEndTime                                              AS RealEndTime,
           @sWinLoss                                              AS WinLoss,
           @sRolling                                              AS Rolling,
           @sDailyClientCount                                     AS DailyClientCount,
           @sDailyTtlClientCount                                  AS DailyTtlClientCount,
           @sTtlAgentCount                                        AS TtlAgentCount,
           @sVIPCount                                             AS VIPCount,
           @sVVIPCount                                            AS VVIPCount,
           @sShareCount                                           AS ShareCount,
           @sOtherCount                                           AS OtherCount,
           ISNULL(@sDaysAfterLastCheckIn, 0)                      AS DaysAfterLastCheckIn,
           ISNULL(@sDaysAfterLastCheckInComp, '')                 AS DaysAfterLastCheckInComp,
           @sDaysAfterLastCheckInDate                             AS DaysAfterLastCheckInDate,
           -- ADD 'INTERNAL' For WCF, IF "[INTERNAL]" exist, this is internal sms using Staff API Flow (but now this must be Internal SMS
           @sCompStaffTel + '[INTERNAL]'                          AS CompStaffTel,
           ISNULL(@sUsrID, '') + ' ' + ISNULL(@sUpdCName, '')     AS UpdByCName,
           @sUsrID                                                AS UsrID,
           @sCompCName                                            AS CompCName,
           @sCompEName                                            AS CompEName,
           @sCageCName                                            AS CageCName,
           @sCageEName                                            AS CageEName,
           @sPlayType                                             AS PlayType,
           @sShowType                                             AS ShowType,
           ISNULL(@sCapitalIOU, 0)                                AS CapitalIOU,
           ISNULL(@sBPlayDtlRowID, 0)                             AS BPlayDtlRowID,
           --@sPotentialSMS                                     AS PotentialSMS,
           IIF(@sIsShareGame = 'Y' AND @sIsShare = 'Y', 'Y', 'N') AS IsShareGame,
           @sIsGambleTableUp                                      AS IsGambleTableUp,
           @sGambleTableUpAmt                                     AS GambleTableUpAmt,
           @sSMSRemark                                            AS SMSRemark,
           @sShowSMSRemark                                        AS ShowSMSRemark,
           @sDaysAfterAgentCreated                                AS DaysAfterAgentCreated,
           ISNULL(@sCustAgentType, '')                            AS CustAgentType,
           ISNULL(@sLikeRemark, '')                               AS LikeRemark,
           ISNULL(@sCustRemark, '')                               AS CustRemark,
           ISNULL(@sCountry, '')                                  AS Country,
           ISNULL(@sProvince, '')                                 AS Province,
           ISNULL(@sCity, '')                                     AS City,
           ISNULL(@sCounty, '')                                   AS County,
           ISNULL(@sStreet, '')                                   AS Street,
           @sAgentIdentity                                        AS CRMAgentIdentity,
           @sOnSiteContactDatetime                                AS OnSiteContactDatetime,
           @sOnSiteUsrCName                                       AS OnSiteUsrCName,
           @sOnSiteUsrId                                          AS OnSiteUsrId,
           @sFollowContactDatetime                                AS FollowContactDatetime,
           @sFollowUsrCName                                       AS FollowUsrCName,
           @sFollowUsrId                                          AS FollowUsrId,
		   @sFollowTeam											  AS FollowTeam,
		   @sIsAbsent											  AS IsAbsent,
		   @sAbsentRemark										  AS AbsentRemark,
           pts.InputType,
           pts.CheckInSMS,
           pts.CheckOutSMS,
           pts.EditSMS,
           pts.AddCapitalSMS,
           pts.PotentialSMS,
           pts.FollowSMS,
           @sCompNo                                               AS ThisCompNo,
           @sCageCodeIn                                           AS ThisCageCodeIn,
           @sLocation                                             AS Location,
           @sIsHighValued                                         AS IsHighValued,
		   @sCustIDNo											  AS CustIDNo,
		   @sCustBirthDate										  AS CustBirthDate,
		   ISNULL(@sCustType, '')								  AS CustType,
		   ISNULL(@sPitAuthType, '')							  AS PitAuthType,
		   @sRollTranNo											  AS RollTranNo,
		   @sCustomerRID										  AS CustomerRID,
		   @sRI_CommissionCutoff								  AS InstantCommCutoff,
		   @sIsHiddenPlay										  AS IsHiddenPlay,
		   ISNULL(@sPitRemark,'')								  AS PitRemark,--OP#43276,場面系統新增場面備註及訊息內容
		   @sIsAllAuthCust										  AS IsAllAuthCust----OP#44319,場面授權人自賭推送群組內容優化
    FROM dbo.PitTranSMS AS pts
    WHERE pts.UUID = @pUUID AND pts.PitTranRID = @pRowID;
    --FROM cteAllCustWinLossTran    AS cwt WITH (NOLOCK)
    --INNER JOIN cteOverShiftFilter AS fil
    --    ON cwt.RowID = fil.RowID
    --ORDER BY fil.wDate;

    IF OBJECT_ID('tempdb..#TempList') IS NOT NULL
        DROP TABLE #TempList;
    IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
        DROP TABLE #sBPlayShareTelList;
    IF OBJECT_ID('tempdb..#sAllRollTranByAgentCodeIn') IS NOT NULL
        DROP TABLE #sAllRollTranByAgentCodeIn;
    IF OBJECT_ID('tempdb..#sAllRollTranByCompNo') IS NOT NULL
        DROP TABLE #sAllRollTranByCompNo;
    IF OBJECT_ID('tempdb..#sTmpPitTranCapital') IS NOT NULL
        DROP TABLE #sTmpPitTranCapital;
	IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
        DROP TABLE #sAllCurrList;
END;























GO
