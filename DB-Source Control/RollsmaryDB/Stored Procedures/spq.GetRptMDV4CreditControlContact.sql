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
	/*
    
	DECLARE @sRtn TABLE
	(
		wAmountHKD         NUMERIC(22, 4),
		wOverdueHKD        NUMERIC(22, 4),
		wFreezeAmtHKD      NUMERIC(22, 4),
		wFreezeAmtHKD_OD   NUMERIC(22, 4),
		wFreezeAmtHKD_N    NUMERIC(22, 4),
		wIOUPenaltyHKD     NUMERIC(22, 4),
		wDayPassed         INT,
		wCreditDate        DATE,
		wCreditExpiryDate  DATE,
		wLatestContactDT   DATETIME2(7),
		wStatus            VARCHAR(1),
		wCCCRid            BIGINT,
		wType              VARCHAR(10),
		wResponse          NVARCHAR(1000),
		wSolution          NVARCHAR(1000),
		wRemark            NVARCHAR(1000),
		wFollowDateTime    DATETIME2(7),
		wAppointmentDate   DATE,
		wSolutionExpDate   DATE,
		wAppointmentStatus VARCHAR(10),
		wResponseStatus    VARCHAR(15),
		wCannotContactDate DATETIME2(7),
		wAppointmentDay    INT,
		wLastNoticeDate    DATE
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
        wAmountHKD         NUMERIC(22, 4),
        wOverdueHKD        NUMERIC(22, 4),
        wFreezeAmtHKD      NUMERIC(22, 4),
		wFreezeAmtHKD_OD   NUMERIC(22, 4),
		wFreezeAmtHKD_N    NUMERIC(22, 4),
        wIOUPenaltyHKD     NUMERIC(22, 4),
        wDayPassed         INT,
        wCreditDate        DATE,
        wCreditExpiryDate  DATE,
        wLatestContactDT   DATETIME2(7),
        wStatus            VARCHAR(1),
        wCCCRid            BIGINT,
        wType              VARCHAR(10),
        wResponse          NVARCHAR(1000),
        wSolution          NVARCHAR(1000),
        wRemark            NVARCHAR(1000),
        wFollowDateTime    DATETIME2(7),
        wAppointmentDate   DATE,
        wSolutionExpDate   DATE,
        wAppointmentStatus VARCHAR(10),
        wResponseStatus    VARCHAR(30),
        wCannotContactDate DATETIME2(7),
        wAppointmentDay    INT,
        wLastNoticeDate    DATE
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
			  miou.wAgentCodeIn
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   WHERE  /*ectfd.wAgentCodeIn = @pAgentCodeIn AND */ectfd.wIOUAgentCodeIn=@pAgentCodeIn AND  miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y'
	   GROUP BY miou.wAgentCodeIn
	 ),ctelvlAgentFreezeData_OD AS (
		  SELECT  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wLvAgentSumFreezeAmtHKD_OD,
				  tala.wLvlAgentCodeIn  AS wAgentCodeIn  
		   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
		   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo AND ectfd.wAgentCodeIn = @pAgentCodeIn
		   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
		   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
		   INNER JOIN cteAgentGrouping AS tala
			ON miou.wAgentCodeIn = tala.wAgentCodeIn
			WHERE  tala.wLvlAgentCodeIn  = @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y'
			GROUP BY   tala.wLvlAgentCodeIn	 
	 ),	
	  cteAgentFreezeData_N AS (
	   SELECT SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wSumFreezeAmtHKD_N,
			  miou.wAgentCodeIn
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   WHERE /*ectfd.wAgentCodeIn = @pAgentCodeIn AND */ectfd.wIOUAgentCodeIn=@pAgentCodeIn AND  miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'N'
	   GROUP BY miou.wAgentCodeIn
	),
	  ctelvlAgentFreezeData_N AS (
	   SELECT  SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) * IIF(miou.wRateType = 'D', 1/currList.wFxRate, miou.wSourceFxRate * (1 / srcurrList.wFxRate))) AS wLvAgentSumFreezeAmtHKD_N,
			   tala.wLvlAgentCodeIn  AS wAgentCodeIn  
	   FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	   INNER JOIN mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo AND ectfd.wAgentCodeIn = @pAgentCodeIn
	   INNER JOIN #tmpCurrRate currList ON miou.wCurrCode = currList.wToCurrCode AND currList.wCurrCode = 'HKD'
	   INNER JOIN #tmpCurrRate srcurrList ON miou.wSourceCurrCode = srcurrList.wToCurrCode AND srcurrList.wCurrCode = 'HKD'
	   INNER JOIN cteAgentGrouping AS tala
        ON miou.wAgentCodeIn = tala.wAgentCodeIn
        WHERE  tala.wLvlAgentCodeIn  = @pAgentCodeIn AND miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' ) AND miou.wOutstandingHKD > 0 AND miou.wOverdue = 'N'
		GROUP BY  tala.wLvlAgentCodeIn  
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
               MAX(ISNULL(srp.wIOUPenaltyHKD, 0)) AS wIOUPenaltyHKD,
               MAX(iou.wDayPassed) AS wDayPassed,
               @sCreditDate AS wCreditDate,
               @sCreditExpiryDate AS wCreditExpiryDate,
               @sLatestContactDT AS wLatestContactDT,
               @sStatus AS wStatus
        FROM cteIOUALL AS iou
        LEFT JOIN #sResult_Penalty AS srp
            ON srp.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN cteAgentFreezeData_OD AS c1 ON c1.wAgentCodeIn = iou.wAgentCodeIn
	    LEFT JOIN ctelvlAgentFreezeData_OD c2 ON c2.wAgentCodeIn = iou.wAgentCodeIn
     	LEFT JOIN cteAgentFreezeData_N AS c3 ON c1.wAgentCodeIn = iou.wAgentCodeIn
	    LEFT JOIN ctelvlAgentFreezeData_N c4 ON c2.wAgentCodeIn = iou.wAgentCodeIn 
        GROUP BY iou.wAgentCodeIn
    )
    INSERT INTO #sRtn
    SELECT ISNULL(cir.wAmountHKD,0) AS wAmountHKD,
           ISNULL(cir.wOverdueHKD,0) AS wOverdueHKD,
           --ISNULL(cir.wFreezeAmtHKD,0) AS wFreezeAmtHKD,
		   ISNULL(cir.wFreezeAmtHKD_OD,0) + ISNULL(cir.wFreezeAmtHKD_N,0) AS wFreezeAmtHKD,
		   ISNULL(cir.wFreezeAmtHKD_OD,0) AS wFreezeAmtHKD_OD,
		   ISNULL(cir.wFreezeAmtHKD_N,0) AS wFreezeAmtHKD_N,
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
           sccc.wLastNoticeDate
    FROM cteIOUResult AS cir,
         #sCreditControlContact AS sccc;	

	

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
