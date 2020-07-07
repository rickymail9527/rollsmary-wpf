SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDV4CreditControlContact]
(@pAgentCodeIn AS VARCHAR(14))


AS
--DECLARE @pAgentCodeIn VARCHAR(14) = '9500027254'
/*
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
        DROP TABLE #tmpCurrRate;

    IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
        DROP TABLE #sAgentGrouping;

    IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
        DROP TABLE #sAllCreditTran;

    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;

    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;

    IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
        DROP TABLE #sResult_Penalty;

    IF OBJECT_ID('tempdb..#sCreditControlContact') IS NOT NULL
        DROP TABLE #sCreditControlContact;

DECLARE @pAgentCodeIn AS VARCHAR(14) = '1000031235',@pShowSubLevel  VARCHAR(1)='N';
*/
BEGIN

    SET NOCOUNT ON;
	
    
	/*DECLARE @sRtn TABLE
	(
		wAmountHKD                NUMERIC(22, 4),
        wOverdueHKD               NUMERIC(22, 4),
        wFreezeAmtHKD             NUMERIC(22, 4),
		wFreezeAmtHKD_OD          NUMERIC(22, 4),
		wFreezeAmtHKD_N           NUMERIC(22, 4),
		wLvAgentSumFreezeAmtHKD   NUMERIC(22, 4),  
		wUplvAgentSumFreezeAmtHKD NUMERIC(22, 4),
		wAgent_DayPassed          INT,
		wLvlAgent_DayPassed       INT,
		wUpLvlAgent_DayPassed     INT,
        wIOUPenaltyHKD            NUMERIC(22, 4),
        wDayPassed                INT,
        wCreditDate               DATE,
        wCreditExpiryDate         DATE,
        wLatestContactDT          DATETIME2(7),
        wStatus                   VARCHAR(1),
        wCCCRid                   BIGINT,
        wType                     VARCHAR(10),
        wResponse                 NVARCHAR(1000),
        wSolution                 NVARCHAR(1000),
        wRemark                   NVARCHAR(1000),
        wFollowDateTime           DATETIME2(7),
        wAppointmentDate          DATE, 
        wSolutionExpDate          DATE,
        wAppointmentStatus        VARCHAR(10),
        wResponseStatus           VARCHAR(30),
        wCannotContactDate        DATETIME2(7),
        wAppointmentDay           INT,
        wLastNoticeDate           DATE,
		wCapitalAmt               NUMERIC(22, 4),--股本
		wMthInterestAmt           NUMERIC(22, 4),--月息
		wCreditAmt                NUMERIC(22, 4),--信貸額
		wCreditCapitalAmt         NUMERIC(22, 4),--公U額
		wPokerCreditAmt           NUMERIC(22, 4),--Poker額
		wURemark                  VARCHAR(20)	
	);
	SELECT *
	FROM @sRtn AS sr;
	RETURN;
	*/

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now(),
            @sCreditExpiryDay INT,
            @sCreditDate DATE,
            @sCreditExpiryDate DATE,
            @sLatestContactDT DATETIME2(7),
            @sStatus VARCHAR(1);

    CREATE TABLE #sRtn
    (
        wAmountHKD                NUMERIC(22, 4),
        wOverdueHKD               NUMERIC(22, 4),
        wFreezeAmtHKD             NUMERIC(22, 4),
		wFreezeAmtHKD_OD          NUMERIC(22, 4),
		wFreezeAmtHKD_N           NUMERIC(22, 4),
		wLvAgentSumFreezeAmtHKD   NUMERIC(22, 4),  
		wUplvAgentSumFreezeAmtHKD NUMERIC(22, 4),
		wAgent_DayPassed          INT,
		wLvlAgent_DayPassed       INT,
		wUpLvlAgent_DayPassed     INT,
        wIOUPenaltyHKD            NUMERIC(22, 4),
        wDayPassed                INT,
        wCreditDate               DATE,
        wCreditExpiryDate         DATE,
        wLatestContactDT          DATETIME2(7),
        wStatus                   VARCHAR(1),
        wCCCRid                   BIGINT,
        wType                     VARCHAR(10),
        wResponse                 NVARCHAR(1000),
        wSolution                 NVARCHAR(1000),
        wRemark                   NVARCHAR(1000),
        wFollowDateTime           DATETIME2(7),
        wAppointmentDate          DATE, 
        wSolutionExpDate          DATE,
        wAppointmentStatus        VARCHAR(10),
        wResponseStatus           VARCHAR(30),
        wCannotContactDate        DATETIME2(7),
        wAppointmentDay           INT,
        wLastNoticeDate           DATE,
		wCapitalAmt               NUMERIC(22, 4),--股本
		wMthInterestAmt           NUMERIC(22, 4),--月息
		wCreditAmt                NUMERIC(22, 4),--信貸額
		wCreditCapitalAmt         NUMERIC(22, 4),--公U額
		wPokerCreditAmt           NUMERIC(22, 4),--Poker額
		wURemark                  VARCHAR(20)	
    );

    CREATE TABLE #sAgentGrouping
    (
        wAgentCodeIn    VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn VARCHAR(14) NOT NULL UNIQUE (
                                                        wAgentCodeIn,
                                                        wLvlAgentCodeIn
                                                    )
    );
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping
    ON #sAgentGrouping (wAgentCodeIn);

    CREATE TABLE #sResult_Penalty
    (
        wAgentCodeIn   VARCHAR(14),
        wIOUPenalty    NUMERIC(18, 4),
        wIOUPenaltyHKD NUMERIC(18, 4) UNIQUE (wAgentCodeIn)
    );
    CREATE CLUSTERED INDEX idx_tmp_sResult_Penalty
    ON #sResult_Penalty (wAgentCodeIn);

    CREATE TABLE #sCreditControlContact
    (
        RowID              BIGINT,
        wSeq               INT,--VARCHAR(26),
        wCompNo            INT,
        wCageCodeIn        VARCHAR(14),
        wCurDateTime       DATETIME2(7),
        wDate              DATE,
        wAgentCodeIn       VARCHAR(14),
        wContactPersonRID  VARCHAR(14),
        wType              VARCHAR(10),
        wContactDate       DATETIME2(7),
        wResponse          NVARCHAR(1000),
        wSolution          NVARCHAR(1000),
        wRemark            NVARCHAR(1000),
        wFollowDateTime    DATETIME2(7),
        wAppointmentDate   DATE,
        wSolutionExpDate   DATE,
        wStatus            CHAR(1),
        wIOUOutstanding    NUMERIC(18, 4),
        wIOUOutstandingF   NUMERIC(18, 4),
        wIOUOutstandingY   NUMERIC(18, 4),
        wIOUOverdue        NUMERIC(18, 4),
        wPenalty           NUMERIC(18, 4),
        wUpdBy             BIGINT,
        wUpdDt             DATETIME2(7),
        wAppointmentStatus VARCHAR(10),
        wResponseStatus    VARCHAR(30),
        wCannotContactDate DATETIME2(7),
		wIsNotice          CHAR(1),
        wAppointmentDay    INT,
        wIOUOutstadningTTL NUMERIC(20, 4),
        wLastNoticeDate    DATE
    );
	CREATE TABLE  #GetAgentSummaryCredit_UpLvl_V3_ResultData 
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)
	
		,wCreditAmt NUMERIC(18,4)					NOT NULL
		,wCapitalAmt NUMERIC(18,4)					NOT NULL
		,wMthInterestAmt NUMERIC(18,4)				NOT NULL
		,wCreditCapitalAmt NUMERIC(18,4)			NOT NULL
		,wCashLoanAmt NUMERIC(18,4)					NOT NULL
		,wMasterCasinoCreditAmt NUMERIC(18,4)		NOT NULL
		,wEXPCreditAmt NUMERIC(18,4)				NOT NULL
		,wTTLEXPCreditAmt NUMERIC(18,4)				NOT NULL
		,wCreditAmtYellow NUMERIC(18,4)				NOT NULL
		,wCreditAmtForeign NUMERIC(18,4)			NOT NULL
		,wPokerCreditAmt NUMERIC(18,4)				NOT NULL

		,wFreezeAmt NUMERIC(18,4)					NOT NULL
		,wTTLFreezeAmt NUMERIC(18,4)				NOT NULL

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)				NOT NULL
		,wIOUFreezeAmt_OD NUMERIC(18,4)				NOT NULL
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)				NOT NULL
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)				NOT NULL
		,wOutstanding_MTH NUMERIC(18,4)				NOT NULL
		,wOutstanding_MASTER NUMERIC(18,4)			NOT NULL
		,wOutstanding_CREDIT NUMERIC(18,4)			NOT NULL
		,wOutstanding_IOU NUMERIC(18,4)				NOT NULL
		,wOutstanding_CIO NUMERIC(18,4)				NOT NULL
		,wOutstanding_CH NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y_loan NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_Store NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_NSettle NUMERIC(18,4)		NOT NULL
		,wOutstanding_F NUMERIC(18,4)				NOT NULL
		,wOutstanding_F_loan NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_Store NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_NSettle NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_MTH_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
		,wOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
		,wOutstanding_IOU_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_CIO_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_CH_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_N NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_F_N NUMERIC(18,4)				NOT NULL
		,wOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER_N NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_MTH_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_MASTER_OD NUMERIC(18,4)		NOT NULL
		,wOutstanding_CREDIT_OD NUMERIC(18,4)		NOT NULL
		,wOutstanding_IOU_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_CIO_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_CH_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_OD_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_F_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_OD_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	--------------------------------------------	--------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_MTH NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_MASTER NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_IOU NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_CIO NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_CH NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_Store NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_F NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_Store NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CH_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_F_OD NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_MTH NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_MASTER NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_IOU NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_CIO NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_CH NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_Y NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_F NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MASTER_N NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CH_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_Y_N NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_F_N NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_Y_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_F_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_POKER_OD NUMERIC(18,4)	NOT NULL

	--------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)					NOT NULL
		,wIOUPenalty_Y NUMERIC(18,4)				NOT NULL
		,wIOUPenalty_F NUMERIC(18,4)				NOT NULL
													
		,wTTLIOUPenalty NUMERIC(18,4)				NOT NULL
		,wTTLIOUPenalty_Y NUMERIC(18,4)				NOT NULL
		,wTTLIOUPenalty_F NUMERIC(18,4)				NOT NULL

	　　,wIOUPenalty_CH NUMERIC(18,4)
	　　,wTTLIOUPenalty_CH NUMERIC(18,4)
	　　,wIOUPenalty_CH_ExpiryDate DATE

		,wDnLvlAgentCodeIn VARCHAR(14)

	);
	CREATE INDEX ResultData_idx
    ON #GetAgentSummaryCredit_UpLvl_V3_ResultData (
                                                      wAgentCodeIn ASC,
                                                      wAgentLevel ASC
                                                  );

    INSERT INTO #GetAgentSummaryCredit_UpLvl_V3_ResultData
    EXEC spq.GetAgentSummaryCredit_UpLvl_V3 @pAgentCodeIn, 'A', 'A', 'HKD';


	;WITH cteCreditControlNotice AS 
	(
		SELECT eccn.AgentCodeIn,
		MAX(eccn.NoticeDate) AS LastNoticeDate
		FROM SUNERP.dbo.CreditControlNotice AS eccn 
		WHERE eccn.AgentCodeIn = @pAgentCodeIn
		GROUP BY eccn.AgentCodeIn
	)
    INSERT INTO #sCreditControlContact
    (
        RowID,
        wSeq,
        wCompNo,
        wCageCodeIn,
        wCurDateTime,
        wDate,
        wAgentCodeIn,
        wContactPersonRID,
        wType,
        wContactDate,
        wResponse,
        wSolution,
        wRemark,
        wFollowDateTime,
        wAppointmentDate,
        wSolutionExpDate,
        wStatus,
        wIOUOutstanding,
        wIOUOutstandingF,
        wIOUOutstandingY,
        wIOUOverdue,
        wPenalty,
        wUpdBy,
        wUpdDt,
        wAppointmentStatus,
        wResponseStatus,
        wCannotContactDate,
        wIsNotice,
		wAppointmentDay,
        wIOUOutstadningTTL,
        wLastNoticeDate
    )
	SELECT
		TOP 1
		eccc.RowID
		,1 AS wSeq
		,eccc.CompNo AS wCompNo
		,eccc.CageCodeIn AS wCageCodeIn
		,eccc.CrtTimestamp AS wCurDateTime
		,eccc.ContactDate AS wDate
		,eccc.AgentCodeIn AS wAgentCodeIn
		,eccc.AgentCodeIn AS wContactPersonRID
		,eccc.ContactType AS wType
		,eccc.ContactDate AS wContactDate
		,eccc.Response AS wResponse
		,eccc.Solution AS wSolution
		,eccc.Remark AS wRemark
		,eccc.NextFollowDate AS wFollowDateTime
		,eccc.AppointmentDate AS wAppointmentDate
		,eccc.SolutionExpDate AS wSolutionExpDate
		,eccc.RecStatus AS wStatus
		,eccc.IOUOutstanding AS wIOUOutstanding
		,eccc.IOUOutstandingF AS wIOUOutstandingF
		,eccc.IOUOutstandingY AS wIOUOutstandingY
		,eccc.IOUOverdue AS wIOUOverdue
		,eccc.Penalty AS wPenalty
		,eccc.UpdBy AS wUpdBy
		,eccc.UpdDt AS wUpdDt
		,eccc.AppointmentStatus AS wAppointmentStatus
		,(CASE WHEN eccc.ResponseStatus = 'RECEIVECALL' THEN 'ReceiveCall'
			WHEN eccc.ResponseStatus = 'OTHERPPLRECEIVECALL' THEN 'OtherPplReceiveCall'
			WHEN eccc.ResponseStatus = 'TEXTREPLAY' THEN 'TEXTREPLAY'
			WHEN eccc.ResponseStatus = 'NORECEIVECALL' THEN 'NoReceiveCall'
			WHEN eccc.ResponseStatus = 'CANNOTCONNECT' THEN 'CannotConnect'
			WHEN eccc.ResponseStatus = 'SHUTDOWN' THEN 'ShutDown'
			WHEN eccc.ResponseStatus = 'EMPTYNO' THEN 'EmptyNo'
			ELSE 'VoiceMessage' END) AS wResponseStatus
		,CASE WHEN 
			(eccc.ResponseStatus!= 'ReceiveCall' AND eccc.ResponseStatus!= 'OtherPplReceiveCall' AND eccc.ResponseStatus!= 'TEXTREPLAY' ) 
		THEN 
			CASE WHEN eccc.CannotContactDate IS NULL 
			THEN eccc.CrtTimestamp ELSE eccc.CannotContactDate END 
		ELSE 
			NULL		
		END AS wCannotContactDate
		,eccc.IsNotice AS wIsNotice
		,eccc.AppointmentCount AS wAppointmentDay
		,wIOUOutstadningTTL = eccc.IOUOutstanding + eccc.IOUOutstandingF + eccc.IOUOutstandingY
		,cccn.LastNoticeDate AS wLastNoticeDate
	FROM
		SUNERP.dbo.CreditControlContact AS eccc
		LEFT JOIN cteCreditControlNotice AS cccn ON cccn.AgentCodeIn = eccc.AgentCodeIn
	WHERE
    	eccc.AgentCodeIn = @pAgentCodeIn AND eccc.RecStatus = 'A'
    

    SELECT @sCreditExpiryDay = CONVERT(INT, wValue)
    FROM dbo.mSysTable
    WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY';

    INSERT INTO #sAgentGrouping
    (
        wAgentCodeIn,
        wLvlAgentCodeIn
    )
    SELECT al.wAgentCodeIn,
           al.wAgentCodeIn
    FROM dbo.mAgentLevel AS al
    WHERE al.wExpireYearMth = ''
          AND
          (
              @pAgentCodeIn = ''
              OR al.wAgentCodeIn = @pAgentCodeIn
          )
    GROUP BY al.wAgentCodeIn
    ORDER BY al.wAgentCodeIn;

    --2018-05-21 OP#18507, 信貸監控V2匯率問題，Marker和Credit 都要用HKD兌其他貨幣的匯率
    --SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
    SELECT wToCurr AS wCurrCode,
           wCurr AS wToCurrCode,
           1 / ISNULL(wFxRate, 1) AS wFxRate,
           'D' AS wRateType
    INTO #sCurrRate
    FROM dbo.fnGetCurrListByDate('HKD', '', @sNow);

		CREATE TABLE #tmpCurrRate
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
	)

	INSERT INTO #tmpCurrRate
	SELECT * FROM [dbo].[fnGetCurrList_All]('', '', '', '')

		

    ;WITH cteAllIOUPenalty AS
    (
        SELECT eip.RowID,
               eip.wCurPenalty,
               eip.wTotSettleAmt,
               eip.wCurPenaltyHKD,
               eip.wTotSettleAmtHKD,
               eip.wAgentCodeIn,
               eip.wActionType,
               eip.wDisable_Current,
               eip.wDisable_Permanent,
               eip.wStatus
        FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
        UNION ALL
        SELECT vip.RowID,
               vip.wCurPenalty,
               vip.wTotSettleAmt,
               vip.wCurPenaltyHKD,
               vip.wTotSettleAmtHKD,
               vip.wAgentCodeIn,
               vip.wActionType,
               vip.wDisable_Current,
               vip.wDisable_Permanent,
               vip.wStatus
        FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
    ),
          cteAgentGrouping AS
    (     --此處過濾重複的股東單號

        SELECT DISTINCT
               fil.wAgentCodeIn,
               fil.wAgentCodeIn AS wLvlAgentCodeIn
        FROM #sAgentGrouping AS fil
    ),
          cteIOUPenaltyALL AS
    (
        SELECT fil.wLvlAgentCodeIn AS wAgentCodeIn,
               SUM(ISNULL(ip.wCurPenalty, 0) - ISNULL(ip.wTotSettleAmt, 0)) AS wIOUPenalty,
               SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) AS wIOUPenaltyHKD
        FROM cteAllIOUPenalty AS ip
        INNER JOIN cteAgentGrouping AS fil
            ON ip.wAgentCodeIn = fil.wAgentCodeIn
        WHERE ip.wActionType = ''
              AND ip.wDisable_Current != 1
              AND ip.wDisable_Permanent != 1
              AND ip.wStatus = 'O'
        GROUP BY fil.wLvlAgentCodeIn
    )
    INSERT INTO #sResult_Penalty
    (
        wAgentCodeIn,
        wIOUPenalty,
        wIOUPenaltyHKD
    )
    SELECT cteIOUPenaltyALL.wAgentCodeIn,
           SUM(cteIOUPenaltyALL.wIOUPenalty) AS wIOUPenalty,
           SUM(cteIOUPenaltyALL.wIOUPenaltyHKD) AS wIOUPenaltyHKD
    FROM cteIOUPenaltyALL
    GROUP BY cteIOUPenaltyALL.wAgentCodeIn
    ORDER BY cteIOUPenaltyALL.wAgentCodeIn;

    WITH cteAllCreditTran AS
    (
        SELECT ect.RowID,
               ect.wAgentCodeIn,
               ect.wShareDate,
               ect.wCreditExpiryDate,
               ect.wCurDateTime,
               ect.wStatus,
               ect.wCreateDate,
               ect.wUpdDt
        FROM dbo.eCreditTran AS ect WITH (NOLOCK)
        WHERE ect.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT vct.RowID,
               vct.wAgentCodeIn,
               vct.wShareDate,
               vct.wCreditExpiryDate,
               vct.wCurDateTime,
               vct.wStatus,
               vct.wCreateDate,
               vct.wUpdDt
        FROM arch.vwCreditTran AS vct WITH (NOLOCK)
        WHERE vct.wAgentCodeIn = @pAgentCodeIn
    )
    SELECT *
    INTO #sAllCreditTran
    FROM cteAllCreditTran WITH (NOLOCK);


    SELECT TOP 1
           @sCreditExpiryDate = ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, MAX(ec.wCurDateTime))))
    FROM #sAllCreditTran AS ec
    WHERE ec.wStatus = 'O'
    GROUP BY ec.wAgentCodeIn,
             ec.wCreditExpiryDate;


    SELECT TOP 1
           @sCreditDate = ec.wCreateDate
    FROM #sAllCreditTran AS ec
    ORDER BY ec.wUpdDt;

    SELECT TOP 1
           @sLatestContactDT = ccc.ContactDate,
           @sStatus = CASE WHEN DATEDIFF(DAY, @sNow, ccc.NextFollowDate /*wFollowDateTime*/) > 0 THEN 'T' ELSE 'A' END
    FROM SUNERP.dbo.CreditControlContact AS ccc
    WHERE ccc.RecStatus = 'A' AND ccc.AgentCodeIn = @pAgentCodeIn

	  

    ;WITH cteAgentGrouping AS
    ( ---此處過濾重複的股東單號	
        SELECT DISTINCT
               fil.wAgentCodeIn,
               fil.wAgentCodeIn AS wLvlAgentCodeIn
        FROM #sAgentGrouping AS fil
    ),
	 cteAgentFreezeData_OD AS (     
	   SELECT SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wSumFreezeAmtHKD_OD,
			  miou.wAgentCodeIn,
			  MAX(CASE WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1 ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1 END) AS wDayPassed
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   WHERE  ectfd.wAgentCodeIn = @pAgentCodeIn AND ectfd.wIOUAgentCodeIn=@pAgentCodeIn AND  miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y'
	   GROUP BY miou.wAgentCodeIn
	 ),
	 
	 ctelvlAgentFreezeData_OD AS (
		  SELECT  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wLvAgentSumFreezeAmtHKD_OD,
				  tala.wLvlAgentCodeIn  AS wAgentCodeIn,
				  MAX(CASE WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1 ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1 END) AS wDayPassed  
		   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
		   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo AND ectfd.wAgentCodeIn = @pAgentCodeIn
		   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
		   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
		   INNER JOIN cteAgentGrouping AS tala
			ON miou.wAgentCodeIn = tala.wAgentCodeIn
			WHERE  tala.wLvlAgentCodeIn  = @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y'
			GROUP BY   tala.wLvlAgentCodeIn	 
	 ),	
	  cteupLvlAgentFreezeData_OD AS (
		  SELECT  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wUplvAgentSumFreezeAmtHKD_OD,
				  tala.wAgentCodeIn  AS wAgentCodeIn,
				  MAX(CASE WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1 ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1 END) AS wDayPassed 
		   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
		   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo AND ectfd.wIOUAgentCodeIn = @pAgentCodeIn 
		   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
		   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
		   INNER JOIN cteAgentGrouping AS tala
			ON miou.wAgentCodeIn = tala.wAgentCodeIn
			WHERE  tala.wAgentCodeIn  = @pAgentCodeIn AND tala.wLvlAgentCodeIn  <> @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y'
			GROUP BY   tala.wAgentCodeIn	 
	 ),		
	  cteAgentFreezeData_N AS (
	   SELECT SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wSumFreezeAmtHKD_N,
			  miou.wAgentCodeIn,
			  MAX(CASE WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1 ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1 END) AS wDayPassed
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   WHERE ectfd.wAgentCodeIn = @pAgentCodeIn AND ectfd.wIOUAgentCodeIn=@pAgentCodeIn AND  miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'N'
	   GROUP BY miou.wAgentCodeIn
	),
	  ctelvlAgentFreezeData_N AS (
	   SELECT  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wLvAgentSumFreezeAmtHKD_N,
			   tala.wLvlAgentCodeIn  AS wAgentCodeIn,
			   MAX(CASE WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1 ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1 END) AS wDayPassed  
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo AND ectfd.wAgentCodeIn = @pAgentCodeIn
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   INNER JOIN cteAgentGrouping AS tala
       ON miou.wAgentCodeIn = tala.wAgentCodeIn
       WHERE  tala.wLvlAgentCodeIn  = @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'N'
	   GROUP BY  tala.wLvlAgentCodeIn  
	   ),
	  cteupLvlAgentFreezeData_N AS (
	   SELECT  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wUplvAgentSumFreezeAmtHKD_N,
			   tala.wAgentCodeIn  AS wAgentCodeIn,
			   MAX(CASE WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1 ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1 END) AS wDayPassed 
       FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo AND ectfd.wIOUAgentCodeIn = @pAgentCodeIn 
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   INNER JOIN cteAgentGrouping AS tala
       ON miou.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE  tala.wAgentCodeIn  = @pAgentCodeIn AND tala.wLvlAgentCodeIn  <> @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'N'
	   GROUP BY   tala.wAgentCodeIn	 
	 ),

         cteBadDebtAgent AS
    (
        SELECT DISTINCT
               wAgentCodeIn,
               wBadDebt
        FROM dbo.mAgentIOU
        WHERE wBadDebt = 'Y'
    ),cteCapitalTranFreezeDtl AS (
		SELECT ectfd.wAgentCodeIn,
			   ectfd.wIOUAgentCodeIn,
			   ectfd.wIOURefNo,
			   SUM(ISNULL(ectfd.wFreezeAmtHKD - ectfd.wSettleAmtHKD,0) ) wFreezeAmtHKD,
			   SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) ) wFreezeAmt
		FROM eCapitalTranFreezeDtl ectfd
		 GROUP BY ectfd.wAgentCodeIn,ectfd.wIOUAgentCodeIn,ectfd.wIOURefNo

	 ), cteIOUData AS
    (
        SELECT  fil.wAgentCodeIn AS wAgentCodeIn,
			CASE
                WHEN mai.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime), @sNow) - ISNULL(mai.wCreditDay, 0) + 1
                ELSE DATEDIFF(DAY, mai.wCurDateTime, @sNow) - ISNULL(mai.wCreditDay, 0) + 1
            END AS wDayPassed,
               mai.wMType,
               IIF(mai.wTranType = 'SO' AND mai.wRollSource = '', 'CAPITAL', mai.wRollSource) AS wRollSource,
               mai.wTranType
        FROM dbo.mAgentIOU AS mai WITH (NOLOCK)
		  INNER JOIN cteAgentGrouping AS fil
            ON mai.wAgentCodeIn = fil.wAgentCodeIn
     --   INNER JOIN #sLvAgentLst AS tala  ON mai.wAgentCodeIn = tala.wAgentCodeIn		
		left JOIN  cteCapitalTranFreezeDtl AS ectfd ON ectfd.wAgentCodeIn = mai.wAgentCodeIn AND  ectfd.wIOUAgentCodeIn = mai.wAgentCodeIn AND  ectfd.wIOURefNo=mai.wRefNo AND mai.wOutstanding=ectfd.wFreezeAmt
        WHERE mai.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND mai.wOutstandingHKD > 0 AND mai.wOverdue = 'Y'
		AND (ectfd.wIOURefNo IS NULL  )
    ),
	cteIOUList AS
    (
        SELECT
            --wAgentCodeIn = CASE WHEN @pShowSubsidiary in ('A', 'S') THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
            fil.wAgentCodeIn AS wAgentCodeIn,
            ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wAmountHKD,
            CASE
                WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
                ELSE 0
            END AS wOverdueHKD,
            ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wFreezeAmtHKD,
         /*   CASE
                WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
                ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
            END AS wDayPassed,*/
		    ISNULL(miou.wOutstandingHKD,0) AS wOutstandingHKD,
			ISNULL(miou.wOverdue,'N') AS wOverdue
        FROM dbo.mAgent AS ma
        LEFT JOIN dbo.mAgentIOU AS miou  ON miou.wAgentCodeIn = ma.wAgentCodeIn
        INNER JOIN cteAgentGrouping AS fil  ON ma.wAgentCodeIn = fil.wAgentCodeIn
     --  	INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	 	--	INNER JOIN dbo.fnGetCurrList_All('', 'HKD', '','') currList ON miou.wCurrCode=currList.wCurrCode
	   LEFT JOIN #sCurrRate AS scr ON miou.wCurrCode = scr.wCurrCode
        LEFT JOIN cteBadDebtAgent AS bd  ON ma.wAgentCodeIn = bd.wAgentCodeIn
		WHERE miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' )
    ), cteMaxDayPassed AS (
	   SELECT cil.wAgentCodeIn, MAX(cil.wDayPassed) AS wDayPassed
	   FROM cteIOUData cil 
	  -- WHERE cil.wOutstandingHKD > 0 AND cil.wOverdue = 'Y'
	   GROUP BY cil.wAgentCodeIn
	),
    cteIOUALL AS
    (
        SELECT cil.wAgentCodeIn,
               SUM(cil.wAmountHKD) AS wAmountHKD,
               SUM(cil.wOverdueHKD) AS wOverdueHKD,
               SUM(cil.wFreezeAmtHKD) AS wFreezeAmtHKD,
               MAX(cmdp.wDayPassed) AS wDayPassed			  
        FROM cteIOUList AS cil
		LEFT JOIN cteMaxDayPassed cmdp ON cil.wAgentCodeIn = cmdp.wAgentCodeIn
        GROUP BY cil.wAgentCodeIn
    ),
    cteIOUResult AS
    (
        SELECT SUM(iou.wAmountHKD) AS wAmountHKD,
               SUM(iou.wOverdueHKD) AS wOverdueHKD,
               SUM(iou.wFreezeAmtHKD) AS wFreezeAmtHKD,
			   SUM(c1.wSumFreezeAmtHKD_OD) AS wFreezeAmtHKD_OD ,
			   SUM(c2.wLvAgentSumFreezeAmtHKD_OD) AS wLvAgentSumFreezeAmtHKD_OD,
			   SUM(c3.wSumFreezeAmtHKD_N) AS wFreezeAmtHKD_N,
			   SUM(c4.wLvAgentSumFreezeAmtHKD_N) AS wLvAgentSumFreezeAmtHKD_N,	
			   SUM(c5.wUplvAgentSumFreezeAmtHKD_OD) AS wUplvAgentSumFreezeAmtHKD_OD,
			   SUM(c6.wUplvAgentSumFreezeAmtHKD_N) AS wUplvAgentSumFreezeAmtHKD_N,				
               MAX(ISNULL(srp.wIOUPenaltyHKD, 0)) AS wIOUPenaltyHKD,
               MAX(iou.wDayPassed) AS wDayPassed,
			   MAX(c1.wDayPassed) AS wAgent_DayPassed_OD,
			   MAX(c2.wDayPassed) AS wLvlAgent_DayPassed_OD,
			   MAX(c3.wDayPassed) AS wAgent_DayPassed_N,
			   MAX(c4.wDayPassed) AS wLvlAgent_DayPassed_N,
			   MAX(c5.wDayPassed) AS wUpLvlAgent_DayPassed_OD,
			   MAX(c6.wDayPassed) AS wUpLvlAgent_DayPassed_N,
               @sCreditDate AS wCreditDate,
               @sCreditExpiryDate AS wCreditExpiryDate,
               @sLatestContactDT AS wLatestContactDT,
               @sStatus AS wStatus,
			   iou.wAgentCodeIn
        FROM cteIOUALL AS iou
        LEFT JOIN #sResult_Penalty AS srp
            ON srp.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN cteAgentFreezeData_OD AS c1 ON c1.wAgentCodeIn = iou.wAgentCodeIn
	    LEFT JOIN ctelvlAgentFreezeData_OD c2 ON c2.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN cteupLvlAgentFreezeData_OD c5 ON c2.wAgentCodeIn = iou.wAgentCodeIn
     	LEFT JOIN cteAgentFreezeData_N AS c3 ON c1.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN ctelvlAgentFreezeData_N c4 ON c2.wAgentCodeIn = iou.wAgentCodeIn
	    LEFT JOIN cteupLvlAgentFreezeData_N c6 ON c2.wAgentCodeIn = iou.wAgentCodeIn 
        GROUP BY iou.wAgentCodeIn
    )
    INSERT INTO #sRtn
    SELECT ISNULL(cir.wAmountHKD,0) AS wAmountHKD,
           ISNULL(cir.wOverdueHKD,0) AS wOverdueHKD,
           --ISNULL(cir.wFreezeAmtHKD,0) AS wFreezeAmtHKD,
		   ISNULL(cir.wFreezeAmtHKD_OD,0) + ISNULL(cir.wFreezeAmtHKD_N,0) AS wFreezeAmtHKD,--本戶凍結
		   ISNULL(cir.wFreezeAmtHKD_OD,0) AS wFreezeAmtHKD_OD,
		   ISNULL(cir.wFreezeAmtHKD_N,0) AS wFreezeAmtHKD_N,
		   ISNULL(cir.wLvAgentSumFreezeAmtHKD_OD,0) + ISNULL(cir.wLvAgentSumFreezeAmtHKD_N,0) AS wLvAgentSumFreezeAmtHKD,--本戶凍結下線
		   ISNULL(cir.wUplvAgentSumFreezeAmtHKD_OD,0) + ISNULL(cir.wUplvAgentSumFreezeAmtHKD_N,0) AS wUplvAgentSumFreezeAmtHKD,--被上線凍結
		   IIF(cir.wAgent_DayPassed_OD > cir.wAgent_DayPassed_N,cir.wAgent_DayPassed_OD,cir.wAgent_DayPassed_N) AS wAgent_DayPassed,--本戶凍結(天數)
		   IIF(cir.wLvlAgent_DayPassed_OD > cir.wLvlAgent_DayPassed_N,cir.wLvlAgent_DayPassed_OD,cir.wLvlAgent_DayPassed_N) AS wLvlAgent_DayPassed,--本戶凍結下線(天數)
		   IIF(cir.wUpLvlAgent_DayPassed_OD > cir.wUpLvlAgent_DayPassed_N,cir.wUpLvlAgent_DayPassed_OD,cir.wUpLvlAgent_DayPassed_N) AS wUpLvlAgent_DayPassed,--被上線凍結(天數)
           ISNULL(cir.wIOUPenaltyHKD,0) AS wIOUPenaltyHKD,
           ISNULL(cir.wDayPassed,0) AS wDayPassed,
           cir.wCreditDate,
           cir.wCreditExpiryDate,
           cir.wLatestContactDT,
           ISNULL(cir.wStatus,'') AS wStatus,
           sccc.RowID AS wCCCRid,
           sccc.wType,
           sccc.wResponse,
           sccc.wSolution,
           sccc.wRemark,
           sccc.wFollowDateTime,
           sccc.wAppointmentDate,
           sccc.wSolutionExpDate,
           sccc.wAppointmentStatus,
           sccc.wResponseStatus,
           sccc.wCannotContactDate,
           ISNULL(sccc.wAppointmentDay,0) AS wAppointmentDay,
           sccc.wLastNoticeDate,
		   gasculvrd.wCapitalAmt,           
		   gasculvrd.wMthInterestAmt,
		   gasculvrd.wCreditAmt,
		   gasculvrd.wCreditCapitalAmt,
		   gasculvrd.wPokerCreditAmt,
		   gasculvrd.wURemark 
    FROM cteIOUResult AS cir
    INNER JOIN #sCreditControlContact AS sccc ON sccc.wAgentCodeIn = cir.wAgentCodeIn
	INNER JOIN #GetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd ON gasculvrd.wAgentCodeIn = cir.wAgentCodeIn

	

    SELECT *
    FROM #sRtn AS sr;

    IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
        DROP TABLE #sAgentGrouping;

    IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
        DROP TABLE #sAllCreditTran;

    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;

    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;

    IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
        DROP TABLE #sResult_Penalty;

    IF OBJECT_ID('tempdb..#sCreditControlContact') IS NOT NULL
        DROP TABLE #sCreditControlContact;

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
        DROP TABLE #tmpCurrRate;
	
END;

GO
