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
	@pRowID AS				BIGINT,
	@pIsSpecial				BIT
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE 
    	@sAgentCodeIn		AS VARCHAR(14),
        @sIOULocationGrp	AS VARCHAR(15),
		@sEquityOrMonthlyInterestAmt         NUMERIC(18, 4) = 0,
		@sCreditAmt         NUMERIC(18, 4) = 0,
        @sCreditPresetAmt   NUMERIC(18, 4) = 0,
		@sSumTTLOutstanding NUMERIC(18, 4) = 0,
		@sFollowUsrCName NVARCHAR(50),
		@sNow                    DATETIME2(7) = dbo.fnUTC8Now()

	IF (@pIsSpecial <> 1) BEGIN
		SELECT 
    		@sAgentCodeIn = iou.wAgentCodeIn, 
			@sIOULocationGrp = c.wLocationGrp
		FROM 
			eIOUTran iou WITH (NOLOCK)
		INNER JOIN 
    		mCompany c ON c.wCompNo = iou.wCompNo 
		WHERE 
    		iou.RowID = @pRowID

	END 

	ELSE 
	BEGIN
		 SELECT 
    		@sAgentCodeIn		= iou.wAgentCodeIn, 
			@sIOULocationGrp	= c.wLocationGrp
		FROM 
			eSpecialIOUTran iou WITH (NOLOCK)
		INNER JOIN 
    		mCompany c ON c.wCompNo = iou.wCompNo 
		WHERE 
    		iou.RowID = @pRowID
	END
		
	DECLARE @tmpRtn TABLE(
		RowID							bigint,
		wBorrower						NVARCHAR(100),
		wCurrCode						VARCHAR(3),
		wAmount							NUMERIC(18, 4),
		wUpdDt							DATETIME2(7),
		wAgentCName						NVARCHAR(50),
		wAgentCode_Display				NVARCHAR(30),
		wUpLvAgentCode					NVARCHAR(20),
		wUpLvAgentCode_Display			NVARCHAR(30),
		wUpLvAgentCodeIn				VARCHAR(14),
		wUpLvAgentNickName				NVARCHAR(40),
		wUpLvAgentCName					NVARCHAR(50),
		wUpLvAgentIdentity				NVARCHAR(50),
		wEquityOrMonthlyInterestAmt		NUMERIC(18, 4),
		wCreditAmt						NUMERIC(18, 4),
        wCreditPresetAmt				NUMERIC(18, 4),
        wSumTTLOutstanding				NUMERIC(18, 4),
		wFollowUsrCName					NVARCHAR(50),
        wIOUAmtHKD						DECIMAL(38, 4),
        wOverdueHKD						DECIMAL(38, 4),
        wFreezeAmtHKD					DECIMAL(38, 4),
        wDayPassed						INT,
        wUpLvIOUAmtHKD					DECIMAL(38, 4),
        wUpLvOverdueHKD					DECIMAL(38, 4),
        wUpLvFreezeAmtHKD				DECIMAL(38, 4),
        wUpLvDayPassed					INT
	)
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
		mAgent WITH (NOLOCK)
	WHERE
		wAgentCodeIn = @sAgentCodeIn
	AND
		wAgentLevel > 3 --如果是線頭不用找上線
		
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
		
	　　wIOUPenalty_CH			   NUMERIC(18,4),
	　　wTTLIOUPenalty_CH          NUMERIC(18,4),
	　　wIOUPenalty_CH_ExpiryDate  DATE,
        wDnLvlAgentCodeIn          VARCHAR(14)
    );

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	IF ISNULL(@sUpLvAgentCodeIn, '') <> ''
    BEGIN
		SELECT
			@sUpLvAgentCode_Display = wAgentCode_Display,
			@sUpLvAgentNickName = wNickName,
			@sUpLvAgentCName = wCName
		FROM 
			dbo.mAgent WITH (NOLOCK)
		WHERE
			wAgentCodeIn = @sUpLvAgentCodeIn
	
		SELECT
			@sUpLvAgentIdentity = ISNULL(lUp.wTitle, ai.wAgentIdentity)
		FROM	
			dbo.fnGetAgentIdentity(@sUpLvAgentCodeIn) ai
		LEFT JOIN
			dbo.mLookUp lUp
		ON
			lUp.wType = 'AGENTIDENTITY'
		AND
			right(ai.wAgentIdentity, charindex('_', reverse(ai.wAgentIdentity) + '_') - 1) = lUp.wCode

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
                )
        FROM @GetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd;
    END;

	--Follower
	SELECT TOP 1
			@sFollowUsrCName = mu.wCName
	FROM dbo.mAgentFollow          AS af
	INNER JOIN dbo.mAgentFollowDtl AS afd
		ON af.RowID = afd.wAgentFollowRid
	INNER JOIN RollsMary.dbo.mUsr AS mu
		ON mu.RowID = afd.wUsrRid
	WHERE 
		af.wYearMth = ''
	AND 
		af.wStatus = 'A'
	AND 
		afd.wYearMth = ''
	AND 
		afd.wStatus = 'A'
	AND 
		af.wAgentCodeIn = @sAgentCodeIn

	IF (@pIsSpecial <> 1) BEGIN
		;WITH cteIOUList AS
		(
			SELECT ma.wAgentCodeIn,
				   ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wAmountHKD,
				   CASE
					   WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
					   ELSE 0
				   END                                                                                                             AS wOverdueHKD,
				   (ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)) AS wFreezeAmtHKD,
				   CASE
					   WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
					   ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				   END                                                                                                             AS wDayPassed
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
				   SUM(cil.wAmountHKD)    AS wAmountHKD,
				   SUM(cil.wOverdueHKD)   AS wOverdueHKD,
				   SUM(cil.wFreezeAmtHKD) AS wFreezeAmtHKD,
				   MAX(cil.wDayPassed)    AS wDayPassed
			FROM cteIOUList AS cil
			GROUP BY cil.wAgentCodeIn
		)
		SELECT 
			iou.RowID, 
			iou.wBorrower,
			iou.wCurrCode, 
			iou.wAmount,
			iou.wUpdDt,
			a.wCName AS wAgentCName,
			a.wAgentCode_Display AS wAgentCode_Display,
			@sUpLvAgentCode_Display AS wUpLvAgentCode_Display,
			@sUpLvAgentCodeIn AS wUpLvAgentCodeIn,
			@sUpLvAgentNickName AS wUpLvAgentNickName,
			@sUpLvAgentCName AS wUpLvAgentCName,
			@sUpLvAgentIdentity AS wUpLvAgentIdentity,
			@sEquityOrMonthlyInterestAmt AS wEquityOrMonthlyInterestAmt,
			@sCreditAmt AS wCreditAmt,
			@sCreditPresetAmt AS wCreditPresetAmt,
			@sSumTTLOutstanding AS wSumTTLOutstanding,
			@sFollowUsrCName AS wFollowUsrCName,
			agentIOU.wAmountHKD           AS wIOUAmtHKD,
            agentIOU.wOverdueHKD          AS wOverdueHKD,
            agentIOU.wFreezeAmtHKD        AS wFreezeAmtHKD,
            agentIOU.wDayPassed          AS wDayPassed,
			upLvAgentIOU.wAmountHKD           AS wUpLvIOUAmtHKD,
            upLvAgentIOU.wOverdueHKD          AS wUpLvOverdueHKD,
            upLvAgentIOU.wFreezeAmtHKD        AS wUpLvFreezeAmtHKD,
            upLvAgentIOU.wDayPassed           AS wUpLvDayPassed
		FROM
			eIOUTran AS iou WITH (NOLOCK)
			--select wtelebetrid,* from eIOUTran where wtelebetrid in (select rowid from telb.eTelebetAgentWalletTran)
		LEFT JOIN
			mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS agentIOU ON agentIOU.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS upLvAgentIOU ON upLvAgentIOU.wAgentCodeIn = a.wUpLvlAgentCodeIn
		WHERE
			iou.RowID = @pRowID
	END 
	ELSE BEGIN
		;WITH 
		cteIOUList AS
		(
			SELECT ma.wAgentCodeIn,
				   ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wAmountHKD,
				   CASE
					   WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
					   ELSE 0
				   END                                                                                                             AS wOverdueHKD,
				   (ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)) AS wFreezeAmtHKD,
				   CASE
					   WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
					   ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				   END                                                                                                             AS wDayPassed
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
				   SUM(cil.wAmountHKD)    AS wAmountHKD,
				   SUM(cil.wOverdueHKD)   AS wOverdueHKD,
				   SUM(cil.wFreezeAmtHKD) AS wFreezeAmtHKD,
				   MAX(cil.wDayPassed)    AS wDayPassed
			FROM cteIOUList AS cil
			GROUP BY cil.wAgentCodeIn
		)
		SELECT
			iou.RowID,
			CASE WHEN (ISNULL(mc.wTelbCustomerID ,'') != '') THEN mc.wTelbCustomerID + ' ' ELSE '' END + isnull(mc.wCustCName,'') as wBorrower, 
			CAST( iou.wRefNo AS VARCHAR(15)) AS wRefNo, (CASE WHEN iou.wCurrCode = 'VND' THEN 'DONG' ELSE iou.wCurrCode END) AS wCurrCode,
			iou.wAmount, 
			iou.wUpdDt,
			a.wCName AS wAgentCName,
			a.wAgentCode_Display AS wAgentCode_Display,
			@sUpLvAgentCode_Display AS wUpLvAgentCode_Display,
			@sUpLvAgentCodeIn AS wUpLvAgentCodeIn,
			@sUpLvAgentNickName AS wUpLvAgentNickName,
			@sUpLvAgentCName AS wUpLvAgentCName,
			@sUpLvAgentIdentity AS wUpLvAgentIdentity,
			@sUpLvAgentIdentity AS wUpLvAgentIdentity,
			@sEquityOrMonthlyInterestAmt AS wEquityOrMonthlyInterestAmt,
			@sCreditAmt AS wCreditAmt,
			@sCreditPresetAmt AS wCreditPresetAmt,
			@sSumTTLOutstanding AS wSumTTLOutstanding,
			@sFollowUsrCName AS wFollowUsrCName,
			agentIOU.wAmountHKD           AS wIOUAmtHKD,
            agentIOU.wOverdueHKD          AS wOverdueHKD,
            agentIOU.wFreezeAmtHKD        AS wFreezeAmtHKD,
            agentIOU.wDayPassed          AS wDayPassed,
			upLvAgentIOU.wAmountHKD           AS wUpLvIOUAmtHKD,
            upLvAgentIOU.wOverdueHKD          AS wUpLvOverdueHKD,
            upLvAgentIOU.wFreezeAmtHKD        AS wUpLvFreezeAmtHKD,
            upLvAgentIOU.wDayPassed           AS wUpLvDayPassed
		FROM
			eSpecialIOUTran AS iou WITH (NOLOCK)
		LEFT JOIN
			mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS agentIOU ON agentIOU.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS upLvAgentIOU ON upLvAgentIOU.wAgentCodeIn = a.wUpLvlAgentCodeIn
		LEFT JOIN 
			mCustomer mc on iou.wCustomerRid=mc.RowID
		WHERE
			iou.RowID = @pRowID
	END 

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
   END



GO
