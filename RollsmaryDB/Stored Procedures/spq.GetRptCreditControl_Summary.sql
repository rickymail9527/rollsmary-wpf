SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCreditControl_Summary] 
	@pAgentCodeIn	VARCHAR(14) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	 
	DECLARE @sNow		DATETIME2
    --DECLARE @sAgentFilter TABLE (
    CREATE TABLE #sAgentFilter (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
    )   
        
	SET @sNow = dbo.fnUTC8Now();

	INSERT #sAgentFilter (wAgentCodeIn)
	SELECT wAgentCodeIn FROM mAgentLevel al WHERE al.wLvlAgentCodeIn = @pAgentCodeIn AND al.wExpireYearMth = '' GROUP BY wAgentCodeIn

	----------------------------------------------------------------------------------------------------------------
	    CREATE TABLE #sResult_IOU (
		wAgentCodeIn VARCHAR(14),
		wAmountHKD numeric(18,4),
		wOverdueHKD	numeric(18,4),
		wAlmostDueHKD numeric(18,4),
		wAmountHKD_Sub numeric(18,4),
		wOverdueHKD_Sub numeric(18,4),
		wAlmostDueHKD_Sub numeric(18,4),
		wDayPassed INT,
		wIOUCount INT,
		wOverdueCount INT,
		wDailyPenalty numeric(18,4),
		wDailyPenalty_Sub numeric(18,4),
		wFreezeAmtHKD numeric(18,4)
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_IOU ON #sResult_IOU(wAgentCodeIn)

	CREATE TABLE #sResult_Penalty (
		wAgentCodeIn VARCHAR(14),
		wIOUPenaltyHKD numeric(18,4),
		wIOUPenaltyHKD_Sub numeric(18,4)
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_Penalty ON #sResult_Penalty(wAgentCodeIn)

	 ;WITH cteIOUALL AS (
		SELECT 
			wAgentCodeIn = @pAgentCodeIn,
			wAgentCodeIn_Sub = miou.wAgentCodeIn, 
			wAmountHKD = SUM(miou.wOutstandingHKD),
			wOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' THEN wOutstandingHKD ELSE 0 END),
			wAlmostDueHKD = 
					SUM(CASE WHEN DATEDIFF(DAY, miou.wCurDateTime, CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, miou.wCurDateTime, CAST(@sNow AS DATE)) + 1 < ISNULL(miou.wCreditDay, 0) THEN miou.wAmount - miou.wTotSetAmt ELSE 0 END),
			wDayPassed = MAX(DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1),
			wIOUCount = COUNT(*), 
			wOverdueCount = COUNT(case when miou.wOverdue = 'Y' then 1 else null end),
			wDailyPenalty = SUM(CASE WHEN miou.wOverdue = 'Y' THEN wOutstandingHKD ELSE 0 END * (wPenaltyRate / Day(EOMONTH(@sNow)) / 100))
			,wFreezeAmtHKD = SUM(miou.wFreezeAmtHKD)
		FROM 
			mAgentIOU miou
		INNER JOIN
			#sAgentFilter fil ON miou.wAgentCodeIn = fil.wAgentCodeIn
		WHERE 
			(miou.wCheckOutDateTime IS NOT NULL)
		GROUP BY 
			miou.wAgentCodeIn    	
	)
		INSERT INTO #sResult_IOU(
			wAgentCodeIn,
			wAmountHKD,
			wOverdueHKD,
			wAlmostDueHKD,
			wAmountHKD_Sub,
			wOverdueHKD_Sub,
			wAlmostDueHKD_Sub,
			wDayPassed,
			wIOUCount,
			wOverdueCount,
			wDailyPenalty,
			wDailyPenalty_Sub,
			wFreezeAmtHKD)
		SELECT 
			wAgentCodeIn,
			wAmountHKD = SUM(wAmountHKD),
			wOverdueHKD = SUM(wOverdueHKD),
			wAlmostDueHKD = SUM(wAlmostDueHKD),
			wAmountHKD_Sub = SUM(CASE WHEN wAgentCodeIn != wAgentCodeIn_Sub THEN wAmountHKD ELSE 0 END),
			wOverdueHKD_Sub = SUM(CASE WHEN wAgentCodeIn != wAgentCodeIn_Sub THEN wOverdueHKD ELSE 0 END),
			wAlmostDueHKD_Sub = SUM(CASE WHEN wAgentCodeIn != wAgentCodeIn_Sub THEN wAlmostDueHKD ELSE 0 END),
			wDayPassed = MAX(wDayPassed),
			wIOUCount = SUM(wIOUCount),
			wOverdueCount = SUM(wOverdueCount),
			wDailyPenalty = SUM(wDailyPenalty),
			wDailyPenalty_Sub = SUM(CASE WHEN wAgentCodeIn != wAgentCodeIn_Sub THEN wDailyPenalty ELSE 0 END),
			wFreezeAmtHKD	= SUM(wFreezeAmtHKD)
		FROM cteIOUALL 
		GROUP BY wAgentCodeIn	
	
	;WITH cteAllIOUPenalty AS 
		(
			 SELECT wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current, wDisable_Permanent, wStatus FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			 UNION ALL
			 SELECT wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current, wDisable_Permanent, wStatus FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
		),
		cteIOUPenaltyALL AS (
		SELECT 
			wAgentCodeIn = @pAgentCodeIn,
        	wAgentCodeIn_Sub = ip.wAgentCodeIn,
			wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	cteAllIOUPenalty ip 
		INNER JOIN
			#sAgentFilter fil ON ip.wAgentCodeIn = fil.wAgentCodeIn
        WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
        GROUP BY
        	ip.wAgentCodeIn
    )	INSERT INTO #sResult_Penalty
		(
		wAgentCodeIn,
		wIOUPenaltyHKD,
		wIOUPenaltyHKD_Sub
		)
		SELECT
			wAgentCodeIn,
			wIOUPenaltyHKD = SUM(wIOUPenaltyHKD), 
			wIOUPenaltyHKD_Sub = SUM(CASE WHEN wAgentCodeIn != wAgentCodeIn_Sub THEN wIOUPenaltyHKD ELSE 0 END) 
		FROM 
			cteIOUPenaltyALL 
		GROUP BY 
			wAgentCodeIn	



	;WITH cteAgentBal AS (
    	SELECT 
        	ab.wAgentCodeIn,
			wHoldChipAmtHKD = SUM(ab.wHoldChipAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END),
            wStoreCashChipHKD = SUM(ab.wStoreCashChip * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END),
            wStoreChipHKD = SUM(ab.wStoreChip * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END),
			wMthInterestAmtHKD = SUM(ab.wMthInterestAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END)
        FROM
        	mAgentBal (nolock) ab
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ab.wCurrCode = cur.wCurr
		WHERE
			wAgentCodeIn = @pAgentCodeIn      
        GROUP BY
        	ab.wAgentCodeIn
	), cteAllSettleTran AS (
    	   SELECT wAgentCodeIn, wCommissionCutoff, wCurrCode, wStatus, wCurDateTime FROM dbo.eSettleTran AS est WITH (nolock) 
    	   UNION ALL
    	   SELECT wAgentCodeIn, wCommissionCutoff, wCurrCode, wStatus, wCurDateTime FROM arch.vwSettleTran AS vst WITH (nolock) 
     ), cteComm AS (
		SELECT
			st.wAgentCodeIn,
			wOutStandingCommAmt = SUM(ISNULL(wCommissionCutoff,0) * cur.wFxRate)
		FROM
			cteAllSettleTran st
		LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON st.wCurrCode = cur.wCurr
		WHERE
			wStatus = 'O'
		AND
			wCurDateTime > DATEADD(MONTH ,-6, @sNow)
		AND
			wAgentCodeIn = @pAgentCodeIn           
		GROUP BY
			st.wAgentCodeIn
    ), cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wCreditAmt, wMthInterestAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt,
		wCreditDay, wCreateDate, wCurrCode, wStatus
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wCreditAmt, wMthInterestAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt,
		-- wCreditDay, wCreateDate, wCurrCode, wStatus 
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	), cteCredit AS (
    	SELECT
        	ct.wAgentCodeIn,
            wCapitalAmt = SUM(ISNULL(wCapitalAmt, 0) * cur.wFxRate), 
            wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * cur.wFxRate), 
            wMthInterestAmt = SUM(ISNULL(wMthInterestAmt, 0) * cur.wFxRate), 
            wCreditCapitalAmt = SUM(ISNULL(wCreditCapitalAmt, 0) * cur.wFxRate), 
            wMasterCasinoCreditAmt = SUM(ISNULL(wMasterCasinoCreditAmt, 0) * cur.wFxRate),
			wCreditExpDay = MAX(DATEDIFF(DAY,@sNow,DATEADD(DAY,ct.wCreditDay,ct.wCreateDate)))
        FROM
        	cteAllCreditTran ct
		INNER JOIN
			#sAgentFilter fil ON ct.wAgentCodeIn = fil.wAgentCodeIn
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ct.wCurrCode = cur.wCurr
        WHERE
        	ct.wStatus = 'O'
        GROUP BY
        	ct.wAgentCodeIn
    )	
	
	SELECT 
	iou.wAgentCodeIn,
	iou.wAmountHKD,				--借貸額
	iou.wOverdueHKD,			--過期數
	iou.wAlmostDueHKD,			--到期數
	iou.wAmountHKD_Sub,			--下線借貸額
	iou.wOverdueHKD_Sub,		--下線過期數
	iou.wAlmostDueHKD_Sub,		--下線到期數
	iou.wDayPassed,				--最大過期天數
	iou.wIOUCount,				--借貸單數
	iou.wOverdueCount,			--過期單數
	iou.wDailyPenalty,			--每日增加罰息
	iou.wDailyPenalty_Sub,		--下線每日增加罰息

	ioup.wIOUPenaltyHKD,		--罰息
	ioup.wIOUPenaltyHKD_Sub,	--下線罰息 	

	agb.wHoldChipAmtHKD,		--凍結金額
	agb.wStoreCashChipHKD,		--存卡
	agb.wStoreChipHKD,			--存單
	agb.wMthInterestAmtHKD,		--月息單

	comm.wOutStandingCommAmt,	--未出佣

	ct.wCapitalAmt,
	ct.wCreditAmt,
	ct.wCreditCapitalAmt,
	ct.wMasterCasinoCreditAmt,
	ct.wCreditExpDay,

	wOverdueAmtPc = CASE WHEN iou.wAmountHKD = 0 THEN 0 ELSE (iou.wOverdueHKD / CAST(iou.wAmountHKD AS FLOAT)) * 100 END ,	--過期單比例
	wOverdueOrderPc = CASE WHEN iou.wIOUCount = 0 THEN 0 ELSE (iou.wOverdueCount / CAST(iou.wIOUCount AS FLOAT)) * 100 END	--過期數比例

	FROM #sResult_IOU iou
	LEFT JOIN #sResult_Penalty ioup ON iou.wAgentCodeIn = ioup.wAgentCodeIn
	LEFT JOIN cteAgentBal agb ON iou.wAgentCodeIn = agb.wAgentCodeIn
	LEFT JOIN cteComm comm ON iou.wAgentCodeIn = comm.wAgentCodeIn
	LEFT JOIN cteCredit ct ON iou.wAgentCodeIn = ct.wAgentCodeIn

	DROP TABLE #sAgentFilter

END

GO
