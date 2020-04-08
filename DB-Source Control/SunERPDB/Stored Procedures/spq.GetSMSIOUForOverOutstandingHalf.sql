SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIOUForOverOutstandingHalf]

	-- exec dbo.spqGetSMSIOU 1000106981
	/*
	 exec spq.GetSMSIOUForOverOutstandingHalf 10000000010014,'Y'
	 exec spq.GetSMSIOUForOverOutstandingHalf 10000000010000,''
	 exec spq.GetSMSIOUForOverOutstandingHalf 100000010012,'F'
	*/
	-- exec spq.GetSMSIOUForOverOutstandingHalf 10000000010000,''

(
	@pGuid AS				VARCHAR(30),
	@pIsSpecial				BIT
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE 
    	@sAgentCodeIn		VARCHAR(14),
		@sBorrower			NVARCHAR(100), 
		@sCurrCode			VARCHAR(3), 
		@sUpdDt				DATETIME2, 
		@sEquityOrMonthlyInterestAmt         NUMERIC(18, 4) = 0,
		@sCreditAmt         NUMERIC(18, 4) = 0,
        @sCreditPresetAmt   NUMERIC(18, 4) = 0,
		@sSumTTLOutstanding NUMERIC(18, 4) = 0,
		@sSumTTLIOUFreezeAmt NUMERIC(18, 4) = 0,
		@sSumIOUAmt			NUMERIC(18, 4) = 0,
		@sSumOverdue		NUMERIC(18, 4) = 0,
		@sWholeLineMaxDayPassed INT = 0,
		@sIsUpLvAgent		BIT,
		@sNow                    DATETIME2(7) = dbo.fnUTC8Now()

	IF (@pIsSpecial <> 1) BEGIN
		SELECT 
    		DISTINCT 
				@sAgentCodeIn = iou.wAgentCodeIn, 
				@sBorrower = iou.wBorrower, 
				@sCurrCode = iou.wCurrCode, 
				@sUpdDt = MAX(iou.wUpdDt)
		FROM 
			RollsMary.dbo.eIOUTran iou WITH (NOLOCK)
		WHERE 
    		iou.wGuid = @pGuid
		GROUP BY 
			iou.wAgentCodeIn, 
			iou.wBorrower, 
			iou.wCurrCode
	END 

	ELSE 
	BEGIN
		 SELECT 
    		DISTINCT 
				@sAgentCodeIn		= iou.wAgentCodeIn, 
				@sBorrower = CASE WHEN (ISNULL(mc.wTelbCustomerID ,'') <> '') THEN mc.wTelbCustomerID + ' ' ELSE '' END + isnull(mc.wCustCName,''), 
				@sCurrCode = (CASE WHEN iou.wCurrCode = 'VND' THEN 'DONG' ELSE iou.wCurrCode END), 
				@sUpdDt = MAX(iou.wUpdDt)
		FROM 
			RollsMary.dbo.eSpecialIOUTran iou WITH (NOLOCK)
		LEFT JOIN 
			RollsMary.dbo.mCustomer mc on iou.wCustomerRid = mc.RowID
		WHERE 
    		iou.wGuid = @pGuid
	GROUP BY 
			iou.wAgentCodeIn, 
			CASE WHEN (ISNULL(mc.wTelbCustomerID ,'') <> '') THEN mc.wTelbCustomerID + ' ' ELSE '' END + isnull(mc.wCustCName,''), 
			(CASE WHEN iou.wCurrCode = 'VND' THEN 'DONG' ELSE iou.wCurrCode END)
	END
		
	--DECLARE @tmpRtn TABLE(
	--	Borrower						NVARCHAR(100),
	--	CurrCode						VARCHAR(3),
	--	Amount							NUMERIC(18, 4),
	--	UpdDt							DATETIME2(7),
	--	AgentCodeIn						VARCHAR(14), 
	--	AgentCName						NVARCHAR(50),
	--	AgentCode_Display				NVARCHAR(30),
	--	IsUpLvAgent						BIT,
	--	UpLvAgentCode_Display			NVARCHAR(30),
	--	UpLvAgentCodeIn				VARCHAR(14),
	--	UpLvAgentNickName				NVARCHAR(40),
	--	UpLvAgentCName					NVARCHAR(50),
	--	UpLvAgentIdentity				NVARCHAR(50),
	--	EquityOrMonthlyInterestAmt		NUMERIC(18, 4),
	--	CreditAmt						NUMERIC(18, 4),
 --       CreditPresetAmt				NUMERIC(18, 4),
 --       SumTTLOutstanding				NUMERIC(18, 4),
	--	SumIOUAmt						NUMERIC(18, 4),
	--	SumOverdue						NUMERIC(18, 4),
	--	WholeLineMaxDayPassed			INT,
	--	SumTTLIOUFreezeAmt				NUMERIC(18, 4),
 --       IOUAmtHKD						DECIMAL(38, 4),
 --       OverdueHKD						DECIMAL(38, 4),
 --       FreezeAmtHKD					DECIMAL(38, 4),
 --       DayPassed						INT,
 --       UpLvIOUAmtHKD					DECIMAL(38, 4),
 --       UpLvOverdueHKD					DECIMAL(38, 4),
 --       UpLvFreezeAmtHKD				DECIMAL(38, 4),
 --       UpLvDayPassed					INT
	--)
	--SELECT * FROM @tmpRtn RETURN 

	DECLARE 
		@sUpLvAgentCodeIn				VARCHAR(14), 
		@sUpLvAgentCode_Display			NVARCHAR(30),
		@sUpLvAgentNickName				NVARCHAR(40),
		@sUpLvAgentCName				NVARCHAR(50),
		@sUpLvAgentIdentity				NVARCHAR(50)
	SELECT
		@sUpLvAgentCodeIn = wUpLvlAgentCodeIn		
	FROM 
		RollsMary.dbo.mAgent WITH (NOLOCK)
	WHERE
		wAgentCodeIn = @sAgentCodeIn
	AND
		wAgentLevel > 3 --如果是線頭不用找上線

	IF ISNULL(@sUpLvAgentCodeIn, '') <> ''
    BEGIN
		SET @sIsUpLvAgent = 0
	
		SELECT
			@sUpLvAgentIdentity = ISNULL(lUp.Title, ai.wAgentIdentity)
		FROM	
			RollsMary.dbo.fnGetAgentIdentity(@sUpLvAgentCodeIn) ai
		LEFT JOIN
			dbo.LookUpItem lUp
		ON
			lUp.RecType = 'AGENTIDENTITY'
		AND
			right(ai.wAgentIdentity, charindex('_', reverse(ai.wAgentIdentity) + '_') - 1) = lUp.RecCode

		-- Credit Limit
        SELECT 
			@sEquityOrMonthlyInterestAmt = SUM(ect.wCapitalAmt * currList.wFxRate) + SUM(ect.wMthInterestAmt * currList.wFxRate),
			@sCreditAmt       = SUM(ect.wCreditAmt * currList.wFxRate),
			@sCreditPresetAmt = SUM(ect.wCreditPresetAmt * currList.wFxRate)
        FROM RollsMary.dbo.eCreditTran                                AS ect
        INNER JOIN RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS currList
            ON ect.wCurrCode = currList.wCurrCode
        WHERE ect.wAgentCodeIn = @sUpLvAgentCodeIn
              AND ect.wStatus = 'O';
	END
	ELSE
	BEGIN
		SET @sIsUpLvAgent = 1
		SET @sUpLvAgentCodeIn = @sAgentCodeIn
	END

	SELECT
		@sUpLvAgentCode_Display = wAgentCode_Display,
		@sUpLvAgentNickName = wNickName,
		@sUpLvAgentCName = wCName
	FROM 
		RollsMary.dbo.mAgent WITH (NOLOCK)
	WHERE
		wAgentCodeIn = @sUpLvAgentCodeIn

		DECLARE @GetAgentSummaryCredit_UpLvl_V3_ResultData TABLE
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
			wDnLvlAgentCodeIn          VARCHAR(14)
		)
        INSERT INTO @GetAgentSummaryCredit_UpLvl_V3_ResultData
        EXEC RollsMary.spq.GetAgentSummaryCredit_UpLvl_V3 @sUpLvAgentCodeIn,
                                                          'N',
                                                          'A',
                                                          'HKD';

        SELECT @sSumTTLOutstanding
				= (gasculvrd.wTTLOutstanding_CAP_N + gasculvrd.wTTLOutstanding_MTH_N + gasculvrd.wTTLOutstanding_MASTER_N + gasculvrd.wTTLOutstanding_CREDIT_N + gasculvrd.wTTLOutstanding_IOU_N
				+ gasculvrd.wTTLOutstanding_CIO_N + gasculvrd.wTTLOutstanding_CH_N + gasculvrd.wTTLOutstanding_Y_N + gasculvrd.wTTLOutstanding_F_N
				)
				+ (gasculvrd.wTTLOutstanding_CAP_OD + gasculvrd.wTTLOutstanding_MTH_OD + gasculvrd.wTTLOutstanding_MASTER_OD + gasculvrd.wTTLOutstanding_CREDIT_OD + gasculvrd.wTTLOutstanding_IOU_OD
                 + gasculvrd.wTTLOutstanding_CIO_OD + gasculvrd.wTTLOutstanding_CH_OD + gasculvrd.wTTLOutstanding_Y_OD + gasculvrd.wTTLOutstanding_F_OD
                ),
				@sSumIOUAmt 
				= (wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT)
				+ (wRealOutstanding_IOU + wRealOutstanding_CIO) + wRealOutstanding_F + wRealOutstanding_Y
				+ (wTTLOutstanding_F_NSettle + wTTLOutstanding_Y_NSettle),
				@sSumOverdue = 
				(wRealOutstanding_CAP_OD + wRealOutstanding_MTH_OD + wRealOutstanding_MASTER_OD + wRealOutstanding_CREDIT_OD)
				+ (wRealOutstanding_IOU_OD + wRealOutstanding_CIO_OD)
				+ wRealOutstanding_F_OD + wRealOutstanding_Y_OD + wRealOutstanding_POKER_OD,
				@sSumTTLIOUFreezeAmt = wTTLFreezeAmt
        FROM @GetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd;

		SELECT 
			@sWholeLineMaxDayPassed 
			= MAX(CASE
				WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			END)
		FROM RollsMary.dbo.mAgent            AS ma
		INNER JOIN RollsMary.dbo.mAgentLevel AS mal
			ON mal.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgentIOU AS miou
				ON miou.wAgentCodeIn = ma.wAgentCodeIn
		WHERE 
			mal.wLvlAgentCodeIn = @sUpLvAgentCodeIn
		AND 
			ISNULL(mal.wExpireYearMth, '') = ''
		AND
			(
				miou.wCheckOutDateTime IS NOT NULL
				OR miou.wAgentCodeIn IS NULL
			)
			AND miou.wMType <> 'CH'	

	SELECT 
		wToCurr                AS wCurrCode,
        wCurr                  AS wToCurrCode,
        1 / ISNULL(wFxRate, 1) AS wFxRate,
        'D'                    AS wRateType
    INTO #sCurrRate
    FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', @sNow);
	IF (@pIsSpecial <> 1) BEGIN
		;WITH cteIOUList AS
		(
			SELECT ma.wAgentCodeIn,
				   ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS AmountHKD,
				   CASE
					   WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
					   ELSE 0
				   END                                                                                                             AS OverdueHKD,
				   (ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)) AS FreezeAmtHKD,
				   CASE
					   WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
					   ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				   END                                                                                                             AS DayPassed
			FROM RollsMary.dbo.mAgent         AS ma
			LEFT JOIN RollsMary.dbo.mAgentIOU AS miou
				ON miou.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN #sCurrRate              AS scr
				ON miou.wCurrCode = scr.wCurrCode
			WHERE (
					  miou.wCheckOutDateTime IS NOT NULL
					  OR miou.wAgentCodeIn IS NULL
				  )
				  AND miou.wMType <> 'CH'
				  AND (ma.wAgentCodeIn  = @sAgentCodeIn OR ma.wAgentCodeIn  = @sUpLvAgentCodeIn)
		)
		, cteIOUALL AS
		(
			SELECT cil.wAgentCodeIn,
				   SUM(cil.AmountHKD)    AS AmountHKD,
				   SUM(cil.OverdueHKD)   AS OverdueHKD,
				   SUM(cil.FreezeAmtHKD) AS FreezeAmtHKD,
				   MAX(cil.DayPassed)    AS DayPassed
			FROM cteIOUList AS cil
			GROUP BY cil.wAgentCodeIn
		)
		SELECT 
			@sBorrower AS Borrower,
			@sCurrCode AS CurrCode, 
			SUM(iou.wAmount) AS Amount,
			@sUpdDt AS UpdDt,
			@sAgentCodeIn AS AgentCodeIn, 
			a.wCName AS AgentCName,
			a.wAgentCode_Display AS AgentCode_Display,
			@sIsUpLvAgent AS IsUpLvAgent,
			@sUpLvAgentCode_Display AS UpLvAgentCode_Display,
			@sUpLvAgentCodeIn AS UpLvAgentCodeIn,
			@sUpLvAgentNickName AS UpLvAgentNickName,
			@sUpLvAgentCName AS UpLvAgentCName,
			@sUpLvAgentIdentity AS UpLvAgentIdentity,
			@sEquityOrMonthlyInterestAmt AS EquityOrMonthlyInterestAmt,
			@sCreditAmt AS CreditAmt,
			@sCreditPresetAmt AS CreditPresetAmt,
			@sSumTTLOutstanding AS SumTTLOutstanding,
			@sSumIOUAmt AS SumIOUAmt,
			@sSumOverdue AS SumOverdue,
			@sWholeLineMaxDayPassed AS WholeLineMaxDayPassed,
			@sSumTTLIOUFreezeAmt AS SumTTLIOUFreezeAmt,
			agentIOU.AmountHKD           AS IOUAmtHKD,
            agentIOU.OverdueHKD          AS OverdueHKD,
            agentIOU.FreezeAmtHKD        AS FreezeAmtHKD,
            agentIOU.DayPassed          AS DayPassed,
			upLvAgentIOU.AmountHKD           AS UpLvIOUAmtHKD,
            upLvAgentIOU.OverdueHKD          AS UpLvOverdueHKD,
            upLvAgentIOU.FreezeAmtHKD        AS UpLvFreezeAmtHKD,
            upLvAgentIOU.DayPassed           AS UpLvDayPassed
		FROM
			RollsMary.dbo.eIOUTran AS iou WITH (NOLOCK)
			--select wtelebetrid,* from eIOUTran where wtelebetrid in (select rowid from telb.eTelebetAgentWalletTran)
		LEFT JOIN
			RollsMary.dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS agentIOU ON agentIOU.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS upLvAgentIOU ON upLvAgentIOU.wAgentCodeIn = a.wUpLvlAgentCodeIn
		WHERE
			iou.wGuid = @pGuid
		GROUP BY 
			a.wCName,
			a.wAgentCode_Display,
			agentIOU.AmountHKD,
            agentIOU.OverdueHKD,
            agentIOU.FreezeAmtHKD,
            agentIOU.DayPassed,
			upLvAgentIOU.AmountHKD,
            upLvAgentIOU.OverdueHKD,
            upLvAgentIOU.FreezeAmtHKD,
            upLvAgentIOU.DayPassed	
	END 
	ELSE BEGIN
		;WITH 
		cteIOUList AS
		(
			SELECT ma.wAgentCodeIn,
				   ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS AmountHKD,
				   CASE
					   WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
					   ELSE 0
				   END                                                                                                             AS OverdueHKD,
				   (ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)) AS FreezeAmtHKD,
				   CASE
					   WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
					   ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				   END                                                                                                             AS DayPassed
			FROM RollsMary.dbo.mAgent         AS ma
			LEFT JOIN RollsMary.dbo.mAgentIOU AS miou
				ON miou.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN #sCurrRate              AS scr
				ON miou.wCurrCode = scr.wCurrCode
			WHERE (
					  miou.wCheckOutDateTime IS NOT NULL
					  OR miou.wAgentCodeIn IS NULL
				  )
				  AND miou.wMType <> 'CH'
				  AND (ma.wAgentCodeIn  = @sAgentCodeIn OR ma.wAgentCodeIn  = @sUpLvAgentCodeIn)
		)
		, cteIOUALL AS
		(
			SELECT cil.wAgentCodeIn,
				   SUM(cil.AmountHKD)    AS AmountHKD,
				   SUM(cil.OverdueHKD)   AS OverdueHKD,
				   SUM(cil.FreezeAmtHKD) AS FreezeAmtHKD,
				   MAX(cil.DayPassed)    AS DayPassed
			FROM cteIOUList AS cil
			GROUP BY cil.wAgentCodeIn
		)
		SELECT
			@sBorrower AS Borrower,
			@sCurrCode AS CurrCode, 
			SUM(iou.wAmount) AS Amount, 
			@sUpdDt AS UpdDt,
			@sAgentCodeIn AS AgentCodeIn, 
			a.wCName AS AgentCName,
			a.wAgentCode_Display AS AgentCode_Display,
			@sIsUpLvAgent AS IsUpLvAgent,
			@sUpLvAgentCode_Display AS UpLvAgentCode_Display,
			@sUpLvAgentCodeIn AS UpLvAgentCodeIn,
			@sUpLvAgentNickName AS UpLvAgentNickName,
			@sUpLvAgentCName AS UpLvAgentCName,
			@sUpLvAgentIdentity AS UpLvAgentIdentity,
			@sEquityOrMonthlyInterestAmt AS EquityOrMonthlyInterestAmt,
			@sCreditAmt AS CreditAmt,
			@sCreditPresetAmt AS CreditPresetAmt,
			@sSumTTLOutstanding AS SumTTLOutstanding,
			@sSumIOUAmt AS SumIOUAmt,
			@sSumOverdue AS SumOverdue,
			@sWholeLineMaxDayPassed AS WholeLineMaxDayPassed,
			@sSumTTLIOUFreezeAmt AS SumTTLIOUFreezeAmt,
			agentIOU.AmountHKD           AS IOUAmtHKD,
            agentIOU.OverdueHKD          AS OverdueHKD,
            agentIOU.FreezeAmtHKD        AS FreezeAmtHKD,
            agentIOU.DayPassed          AS DayPassed,
			upLvAgentIOU.AmountHKD           AS UpLvIOUAmtHKD,
            upLvAgentIOU.OverdueHKD          AS UpLvOverdueHKD,
            upLvAgentIOU.FreezeAmtHKD        AS UpLvFreezeAmtHKD,
            upLvAgentIOU.DayPassed           AS UpLvDayPassed
		FROM
			RollsMary.dbo.eSpecialIOUTran AS iou WITH (NOLOCK)
		LEFT JOIN
			RollsMary.dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS agentIOU ON agentIOU.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS upLvAgentIOU ON upLvAgentIOU.wAgentCodeIn = a.wUpLvlAgentCodeIn
		WHERE
			iou.wGuid = @pGuid
		GROUP BY 
			a.wCName,
			a.wAgentCode_Display,
			agentIOU.AmountHKD,
            agentIOU.OverdueHKD,
            agentIOU.FreezeAmtHKD,
            agentIOU.DayPassed,
			upLvAgentIOU.AmountHKD,
            upLvAgentIOU.OverdueHKD,
            upLvAgentIOU.FreezeAmtHKD,
            upLvAgentIOU.DayPassed	
	END 

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
   END



GO
