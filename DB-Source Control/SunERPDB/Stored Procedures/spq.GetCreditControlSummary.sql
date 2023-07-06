SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlSummary]


/*
	Description:
	************
	This SP gets records from dbo.CreditControlAsset
	信貸V4 - 信貸老闆開會用版面 --> 信貸概況

	Remarks: 
	********
	
	Example Execution:
	******************

	exec [spq].[GetCreditControlSummary] '1000010189' 

	*/
	@pAgentCodeIn VARCHAR(14)
    
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		AgentCodeIn								VARCHAR(14),
		ToTalCreditAmt							NUMERIC(22,4),		-- 總信貸額
		AmountHKD								NUMERIC(22,4),		-- 總借貸 	
		OverdueHKD								NUMERIC(22,4),		-- 總過期欠款 
		PenaltyHKD								NUMERIC(22,4),		-- 罰息 
		DayPassed								INT,				-- 最長天期
		DirectCreditAccAmountHKD				NUMERIC(22,4),		-- 總借貸 (直接授信) 	
		DirectCreditAccOverdueHKD				NUMERIC(22,4),		-- 總過期欠款 (直接授信) 	
		DirectCreditAccPenaltyHKD				NUMERIC(22,4),		-- 罰息 (直接授信) 	
		DirectCreditAccDayPassed				INT,				-- 最長天期(直接授信) 	
		IsMarkerPause							CHAR(1)	,			-- 停M
		CapitalAmt								NUMERIC(18,4),		-- 股本 
		MthInterestAmt							NUMERIC(18,4),		-- 月息 
		MasterCasinoCreditAmt					NUMERIC(18,4),		-- 娛樂埸額 
		CreditAmt								NUMERIC(18,4),		-- 信貸額 
		CreditCapitalAmt						NUMERIC(18,4),		-- U可簽額 	
		IsDirectCreditAcc						CHAR(1)				-- 是否直接授信
	)
	--*/

	--1.1 Get Agent grouping
	--1.2 IOU
	--1.3 Penalty
	--1.4 CreditAmt

	CREATE TABLE #sRtn (
		AgentCodeIn								VARCHAR(14),
		ToTalCreditAmt							NUMERIC(22,4),		-- 總信貸額
		AmountHKD								NUMERIC(22,4),		-- 總借貸 	
		OverdueHKD								NUMERIC(22,4),		-- 總過期欠款 
		PenaltyHKD								NUMERIC(22,4),		-- 罰息 
		DayPassed								INT,				-- 最長天期
		DirectCreditAccAmountHKD				NUMERIC(22,4),		-- 總借貸 (直接授信) 	
		DirectCreditAccOverdueHKD				NUMERIC(22,4),		-- 總過期欠款 (直接授信) 	
		DirectCreditAccPenaltyHKD				NUMERIC(22,4),		-- 罰息 (直接授信) 	
		DirectCreditAccDayPassed				INT,				-- 最長天期(直接授信) 	
		IsMarkerPause							CHAR(1)	,			-- 停M
		CapitalAmt								NUMERIC(18,4),		-- 股本 
		MthInterestAmt							NUMERIC(18,4),		-- 月息 
		MasterCasinoCreditAmt					NUMERIC(18,4),		-- 娛樂埸額 
		CreditAmt								NUMERIC(18,4),		-- 信貸額 
		CreditCapitalAmt						NUMERIC(18,4),		-- U可簽額 	
		IsDirectCreditAcc						CHAR(1)				-- 是否直接授信
	)
	-- For Agent Grouping & Agent Scope
	CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL,
        wAgentLevel			INT
    )

	CREATE TABLE #sDistinctAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL
    )
	
	CREATE TABLE #sCurrRate_CreditAmt
	(
		CurrCode VARCHAR(3),
		FxRate DECIMAL(18,6),
		ToCurrCode VARCHAR(3)
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	
	CREATE TABLE #IOUResult (
		wType		VARCHAR(1),
		wAgentCodeIn VARCHAR(14),
		wAmountHKD numeric(18,4),
		wOverdueHKD	numeric(18,4),
		wAlmostDueHKD numeric(18,4),
		wFreezeAmtHKD numeric(18,4),
        wActualOverdueAmtHKD NUMERIC(18, 4) DEFAULT 0, -- remove
		wDayPassed INT
    )

   -- CREATE CLUSTERED INDEX idx_tmp_sResult_IOU ON #sResult_IOU(wAgentCodeIn)
	CREATE TABLE #sExcludeLineGrp (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )

	CREATE TABLE #sResult_Penalty (
		wType		VARCHAR(1),
		wAgentCodeIn VARCHAR(14),
		wIOUPenalty	numeric(22,4),	
		wIOUPenaltyHKD numeric(22,4)      
    )

	CREATE TABLE #sAgentDayPassWithFreeze (
		wType		VARCHAR(1),
		AgentCodeIn				VARCHAR(14),
		DayPassed				INT
	)

	DECLARE
		@sAgentCodeIn  VARCHAR(14) = @pAgentCodeIn



	DECLARE 
		@sIsMarkerPause					CHAR(1) = 'N',
		@sNow							DATETIME2(7) = dbo.fnUTC8Now(),
		@sToTalCreditAmt				NUMERIC(22,4),		-- 總信貸額
		@sAmountHKD						NUMERIC(22,4),		-- 總借貸 	
		@sOverdueHKD					NUMERIC(22,4),		-- 總過期欠款 
		@sPenaltyHKD					NUMERIC(22,4),		-- 罰息 
		@sDayPassed						INT,				-- 最長天期
		@sDirectCreditAccAmountHKD		NUMERIC(22,4),		-- 總借貸 (直接授信) 	
		@sDirectCreditAccOverdueHKD		NUMERIC(22,4),		-- 總過期欠款 (直接授信) 	
		@sDirectCreditAccPenaltyHKD		NUMERIC(22,4),		-- 罰息 (直接授信) 	
		@sDirectCreditAccDayPassed		INT,				-- 最長天期(直接授信) 	
		@sIsDirectCreditAcc				CHAR(1) = 'N'

	SELECT @sIsDirectCreditAcc = ISNULL(ma2.wIsDirectCreditAcc, 'N')
	FROM RollsMary.dbo.mAgent AS ma2
	WHERE ma2.wAgentCodeIn = @sAgentCodeIn

	SELECT  @sIsMarkerPause = ISNULL(mae.wStopM, 'N')
	FROM  RollsMary.dbo.mAgent ma 
	INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn 
	AND  ISNULL(mae.wStopM,'') = 'Y'   
	WHERE ma.wAgentCodeIn = @sAgentCodeIn

	--1.1 Get Agent grouping --------------------------------------------------------------------------------------------------
	INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
	SELECT 
		f.wAgentCodeIn,
        f.wLvlAgentCodeIn,
        f.wAgentLevel 
	FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList(@sAgentCodeIn, 'Y') f WHERE f.wLvlAgentCodeIn = @sAgentCodeIn

	
	-- CreditAmt 相關用既CurrList
	INSERT INTO #sCurrRate_CreditAmt
	(
	    CurrCode,
	    FxRate,
	    ToCurrCode
	)
	SELECT 
		wCurrCode AS CurrCode,
		wFxRate AS FxRate,
		wToCurrCode AS ToCurrCode
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')

	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())


	-- 要包括: Q線16年7月份開始的M單, R線除銀2場館的M單
	INSERT INTO #sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM [dbo].[fnAgentCreditControlUpDownOtherLineList]()

	-- directCredit 
	INSERT INTO #sDistinctAgentGrouping ---此處過濾重複的股東單號	
	(
	    wAgentCodeIn,
	    wLvlAgentCodeIn
	)
	SELECT 
		DISTINCT 
		wAgentCodeIn,
		wLvlAgentCodeIn 
	FROM #sAgentGrouping AS fil	


	--1.2 IOU---------------------------------------------------------------------------------------------------------------------
	;WITH cteIOUList AS (
		SELECT 
			'D' AS wType,
			wAgentCodeIn = fil.wLvlAgentCodeIn 
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, miou.wCreditDay, CAST(ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime) AS DATE))), @sNow) BETWEEN -2 AND 0  THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wFreezeAmtHKD = ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wDayPassed =CASE WHEN miou.wMType IN ('Y','F')
						  THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  END
		FROM 
			RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn		
		INNER JOIN #sDistinctAgentGrouping fil -- updated on 26/09/2019
			ON ma.wAgentCodeIn = fil.wAgentCodeIn 
		LEFT JOIN #sCurrRate_IOU scr 
			ON miou.wCurrCode = scr.CurrCode
		LEFT JOIN #sExcludeLineGrp filLineGrp 
			ON ma.wLineGrp = filLineGrp.wLineGrp
		WHERE 
			@sIsDirectCreditAcc = 'Y'
			AND miou.wCheckOutDateTime IS NOT NULL
			AND
				(
					(
					ma.wLineGrp = 'Q'
					AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
				OR (
					ma.wLineGrp = 'R'
					AND miou.wCompNo != 29)
				OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R')))
			AND miou.wMType <> 'CH'

		UNION ALL

		SELECT 
			'N' AS wType,
			wAgentCodeIn = @sAgentCodeIn
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, miou.wCreditDay, CAST(ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime) AS DATE))), @sNow) BETWEEN -2 AND 0  THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wFreezeAmtHKD = ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wDayPassed =CASE WHEN miou.wMType IN ('Y','F')
							THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							END
		FROM 
			RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn				
		LEFT JOIN #sCurrRate_IOU scr 
			ON miou.wCurrCode = scr.CurrCode
		LEFT JOIN #sExcludeLineGrp filLineGrp 
			ON ma.wLineGrp = filLineGrp.wLineGrp
		WHERE 
			ma.wAgentCodeIn = @sAgentCodeIn
			AND	miou.wCheckOutDateTime IS NOT NULL
			AND
				(
					(
					ma.wLineGrp = 'Q'
					AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
				OR (
					ma.wLineGrp = 'R'
					AND miou.wCompNo != 29)
				OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R')))
			AND miou.wMType <> 'CH'			
	)
	,cteIOUALL AS (
		SELECT 
			cil.wType
			,cil.wAgentCodeIn
			,wAmountHKD = SUM(cil.wAmountHKD)
			,wOverdueHKD = SUM(cil.wOverdueHKD)
			,wAlmostDueHKD = SUM(cil.wAlmostDueHKD)
			,wFreezeAmtHKD = SUM(cil.wFreezeAmtHKD)
			,wDayPassed = MAX(cil.wDayPassed)
		FROM 
			cteIOUList cil		
		GROUP BY 
			cil.wAgentCodeIn, cil.wType
	)
	INSERT INTO #IOUResult
	( 
		wType,
		wAgentCodeIn ,
	    wAmountHKD ,
	    wOverdueHKD ,
	    wAlmostDueHKD ,
		wFreezeAmtHKD ,
        wActualOverdueAmtHKD, 
	    wDayPassed 
	)
	SELECT  
		iou.wType, 
		iou.wAgentCodeIn,
		wAmountHKD				= SUM(wAmountHKD),
		wOverdueHKD				= SUM(wOverdueHKD),
		wAlmostDueHKD			= SUM(wAlmostDueHKD),
		wFreezeAmtHKD			= SUM(wFreezeAmtHKD),
        wActualOverdueAmtHKD	= SUM(wOverdueHKD - wFreezeAmtHKD),
		wDayPassed				= MAX(wDayPassed)
	FROM 
    	cteIOUALL iou
	GROUP BY iou.wAgentCodeIn, iou.wType
	ORDER BY iou.wAgentCodeIn


	;WITH cteCapitalTranFreezeDtl AS (
		SELECT 
		'D' AS wType, ectfd.wIOUAgentCodeIn, ectfd.wIOURefNo, SUM(ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) AS wFreezeAmt
		FROM Rollsmary.dbo.eCapitalTranFreezeDtl ectfd
		INNER JOIN #sDistinctAgentGrouping stgll
			ON stgll.wAgentCodeIn = ectfd.wIOUAgentCodeIn
		WHERE
			ectfd.wEndDate IS NULL
		GROUP BY
			ectfd.wIOUAgentCodeIn, ectfd.wIOURefNo
		UNION ALL
		SELECT 
		'N' AS wType, ectfd.wIOUAgentCodeIn, ectfd.wIOURefNo, SUM(ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) AS wFreezeAmt
		FROM Rollsmary.dbo.eCapitalTranFreezeDtl ectfd
		WHERE
			ectfd.wEndDate IS NULL
			AND
            ectfd.wAgentCodeIn = @sAgentCodeIn
		GROUP BY
			ectfd.wIOUAgentCodeIn, ectfd.wIOURefNo
	),
	cteDayPassed AS (
		SELECT 
			'D' AS wType, -- 分直接授信
			stgll.wLvlAgentCodeIn AS wAgentCodeIn,
			ROW_NUMBER() OVER (
				PARTITION BY stgll.wLvlAgentCodeIn ORDER BY (
						CASE 
							WHEN miou.wMType IN (
									'Y'
									,'F'
									)
								THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							END
						) DESC
				) AS wSeq,
			CASE WHEN miou.wMType IN ('Y','F')
			THEN  
				DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			ELSE
				DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			END AS wDayPassed
		FROM Rollsmary.dbo.mAgentIOU miou
		LEFT JOIN cteCapitalTranFreezeDtl ectfd
			ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn
			AND miou.wRefNo = ectfd.wIOURefNo	
			AND ectfd.wType = 'D'
		INNER JOIN #sDistinctAgentGrouping stgll
			ON stgll.wAgentCodeIn = miou.wAgentCodeIn
		WHERE 
			stgll.wLvlAgentCodeIn = @sAgentCodeIn
			AND (miou.wOutstanding - ISNULL(ectfd.wFreezeAmt, 0)) > 0
			AND (ISNULL(ectfd.wFreezeAmt, 0) > 0 OR ectfd.wFreezeAmt IS NULL)
			AND miou.wMType <> 'CH'
		UNION ALL
		-- added on 11/11/2021
		SELECT 
			'N' AS wType, -- 分單一 
			miou.wAgentCodeIn AS wAgentCodeIn,
			ROW_NUMBER() OVER (
				PARTITION BY miou.wAgentCodeIn ORDER BY (
						CASE 
							WHEN miou.wMType IN (
									'Y'
									,'F'
									)
								THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							END
						) DESC
				) AS wSeq,
			CASE WHEN miou.wMType IN ('Y','F')
			THEN  
				DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			ELSE
				DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			END AS wDayPassed
		FROM Rollsmary.dbo.mAgentIOU miou
		LEFT JOIN cteCapitalTranFreezeDtl ectfd
			ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn
			AND miou.wRefNo = ectfd.wIOURefNo	
			AND ectfd.wType = 'N'
		WHERE 
			miou.wAgentCodeIn = @sAgentCodeIn
			AND (miou.wOutstanding - ISNULL(ectfd.wFreezeAmt, 0)) > 0
			AND (ISNULL(ectfd.wFreezeAmt, 0) > 0 OR ectfd.wFreezeAmt IS NULL)
			AND miou.wMType <> 'CH'

	)
	-- 扣除凍結數後的最長天期
	INSERT INTO #sAgentDayPassWithFreeze
	(
		wType,
		AgentCodeIn,
		DayPassed
	)
	SELECT 
		DISTINCT 
		cdp.wType,
		cdp.wAgentCodeIn,
		cdp.wDayPassed 
	FROM cteDayPassed cdp
	WHERE wSeq = 1


	-- 
	;WITH cteAgentIsFreezed AS (	
		-- 被上線凍M 之金額
		SELECT
			wAgentCodeIn = al.wLvlAgentCodeIn,
            wIsFreezedAmtLineHKD = SUM((ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END)
		FROM RollsMary.dbo.eCapitalTranFreezeDtl ectd WITH (NOLOCK)
        INNER JOIN RollsMary.dbo.mAgentLevel al 
			ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eIOUTran iou WITH (NOLOCK)
			ON ectd.wIOURefNo = iou.wRefNo 
			AND ectd.wIOURid = iou.RowID 
		LEFT JOIN RollsMary.dbo.eSpecialIOUTran spiou  WITH (NOLOCK)
			ON ectd.wIOURefNo = spiou.wRefNo 
			AND ectd.wIOURid = spiou.RowID 
		LEFT JOIN #sCurrRate_IOU curr 
			ON curr.CurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate_IOU spcurr 
			ON spcurr.CurrCode = spiou.wCurrCode 
		LEFT JOIN #sCurrRate_IOU currSrc 
			ON currSrc.CurrCode = iou.wSourceCurrCode
	    LEFT JOIN #sCurrRate_IOU spcurrSrc 
			ON spcurrSrc.CurrCode = spiou.wSourceCurrCode 
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 
	)
	SELECT 
		@sDirectCreditAccAmountHKD = ir.wAmountHKD - ISNULL(aif.wIsFreezedAmtLineHKD,0) ,
		@sDirectCreditAccOverdueHKD = ir.wActualOverdueAmtHKD,
		@sDirectCreditAccDayPassed = ISNULL(sadpwf.DayPassed, 0) 
	FROM #IOUResult AS ir
	LEFT JOIN #sAgentDayPassWithFreeze sadpwf
		ON ir.wAgentCodeIn = sadpwf.AgentCodeIn
		AND sadpwf.wType = 'D'
	LEFT JOIN cteAgentIsFreezed aif 
		ON ir.wAgentCodeIn = aif.wAgentCodeIn
	WHERE 
		ir.wType = 'D' 
		AND @sIsDirectCreditAcc = 'Y'

	;WITH cteAgentIsFreezedNonDirectCredit AS (
		SELECT
			wAgentCodeIn = al.wLvlAgentCodeIn,
            wIsFreezedAmtHKD = SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN ISNULL(curr.FxRate,spcurr.FxRate) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (ISNULL(currSrc.FxRate,spcurrSrc.FxRate))) END ELSE 0 END)
			--OP#33487查數易 - 信貸額概況V2 凍結金額總數與系統滙出的報表總數不一致,參考是[RollsMary].[spq].[GetAgentSummaryCredit_FreezeDtl]和[RollsMary].[spq].[GetAgentSummaryCredit_UpLvl_V3],區別是:這裡是被上線凍結的數，GetAgentSummaryCredit_FreezeDtl裡面是凍結下線的數
            
		FROM RollsMary.dbo.eCapitalTranFreezeDtl ectd WITH (NOLOCK)
        INNER JOIN RollsMary.dbo.mAgentLevel al 
			ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eIOUTran iou WITH (NOLOCK)
			ON ectd.wIOURefNo = iou.wRefNo 
			AND ectd.wIOURid = iou.RowID 
		LEFT JOIN RollsMary.dbo.eSpecialIOUTran spiou  WITH (NOLOCK)
			ON ectd.wIOURefNo = spiou.wRefNo 
			AND ectd.wIOURid = spiou.RowID 
		LEFT JOIN #sCurrRate_IOU curr 
			ON curr.CurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate_IOU spcurr 
			ON spcurr.CurrCode = spiou.wCurrCode 
		LEFT JOIN #sCurrRate_IOU currSrc 
			ON currSrc.CurrCode = iou.wSourceCurrCode
	    LEFT JOIN #sCurrRate_IOU spcurrSrc 
			ON spcurrSrc.CurrCode = spiou.wSourceCurrCode 
        WHERE
        	al.wLvlAgentCodeIn = @sAgentCodeIn
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 
	)
	SELECT 
		@sAmountHKD = ir.wAmountHKD - ISNULL(aifndc.wIsFreezedAmtHKD, 0),
		@sOverdueHKD = ir.wActualOverdueAmtHKD,
		@sDayPassed = ISNULL(sadpwf.DayPassed, 0) 
	FROM #IOUResult AS ir
	LEFT JOIN #sAgentDayPassWithFreeze sadpwf
		ON ir.wAgentCodeIn = sadpwf.AgentCodeIn
		AND sadpwf.wType = 'N'
	LEFT JOIN cteAgentIsFreezedNonDirectCredit aifndc 
		ON ir.wAgentCodeIn = aifndc.wAgentCodeIn
	WHERE 
		ir.wType = 'N'

	--1.3 Penalty---------------------------------------------------------------------------------------------------------------------
	
	;WITH cteiou AS (
		SELECT
		'D' AS wType,
        iou.wRefNo, 
		iou.wRateType,
		iou.wSourceFxRate,
		iou.wCurrCode,
		iou.wSourceCurrCode
		FROM  RollsMary.dbo.eIOUTran iou
		INNER JOIN #sDistinctAgentGrouping fil 
			ON iou.wAgentCodeIn = fil.wAgentCodeIn
		WHERE 
		RIGHT(iou.wTranType, 1) = 'O'
		UNION ALL
		SELECT
		'D' AS wType, 
        esit.wRefNo,
		esit.wRateType,
		esit.wSourceFxRate,
		esit.wCurrCode,
		esit.wSourceCurrCode
		FROM  RollsMary.dbo.eSpecialIOUTran AS esit
		INNER JOIN #sDistinctAgentGrouping fil 
			ON esit.wAgentCodeIn = fil.wAgentCodeIn
		WHERE 
		RIGHT(esit.wTranType, 1) = 'O'
		UNION ALL
		SELECT
		'N' AS wType,
        iou.wRefNo, 
		iou.wRateType,
		iou.wSourceFxRate,
		iou.wCurrCode,
		iou.wSourceCurrCode
		FROM  RollsMary.dbo.eIOUTran iou
		WHERE 
		RIGHT(iou.wTranType, 1) = 'O'
		AND iou.wAgentCodeIn = @sAgentCodeIn
		UNION ALL
		SELECT
		'N' AS wType, 
        esit.wRefNo,
		esit.wRateType,
		esit.wSourceFxRate,
		esit.wCurrCode,
		esit.wSourceCurrCode
		FROM  RollsMary.dbo.eSpecialIOUTran AS esit
		WHERE 
		RIGHT(esit.wTranType, 1) = 'O'
		AND esit.wAgentCodeIn = @sAgentCodeIn
	),
	cteDirectAccIOUPenaltyALL AS (
		SELECT 
			'D' AS wType,
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(eip.wCurPenalty,0)- ISNULL(eip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM((ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.FxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.FxRate)) END) -- updated on 08/09/2020 (reference [spq].[GetAgentSummary_AmountByCurrCode])
		FROM RollsMary.dbo.eIOUPenalty AS eip WITH (NOLOCK)
		INNER JOIN #sDistinctAgentGrouping fil 
			ON eip.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN cteiou iou -- add on 08/09/2020
			ON	iou.wRefNo = eip.wRefNo
				AND 
				iou.wType = 'D'
		LEFT JOIN #sCurrRate_CreditAmt curr -- can use #sCurrRate_CreditAmt as currency table 
			ON curr.CurrCode = 'HKD'
			AND curr.ToCurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate_CreditAmt currSrc
			ON currSrc.CurrCode = 'HKD'
			AND currSrc.ToCurrCode = iou.wSourceCurrCode
        WHERE 
			@sIsDirectCreditAcc = 'Y'		 
        	AND eip.wActionType = '' 
			AND eip.wDisable_Current != 1 
			AND eip.wDisable_Permanent != 1 
			AND eip.wStatus = 'O'
			AND 
			(
				(ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) > 1
				OR ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0) < 0)
        GROUP BY
        	fil.wLvlAgentCodeIn

		UNION ALL

		SELECT 
			'N' AS wType,
			wAgentCodeIn = @sAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(eip.wCurPenalty,0)- ISNULL(eip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM((ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.FxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.FxRate)) END) -- updated on 08/09/2020 (reference [spq].[GetAgentSummary_AmountByCurrCode])
		FROM RollsMary.dbo.eIOUPenalty AS eip WITH (NOLOCK)
		LEFT JOIN cteiou iou -- add on 08/09/2020
			ON	iou.wRefNo = eip.wRefNo
				AND 
				iou.wType = 'N'
		LEFT JOIN #sCurrRate_CreditAmt curr -- can use #sCurrRate_CreditAmt as currency table 
			ON curr.CurrCode = 'HKD'
			AND curr.ToCurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate_CreditAmt currSrc
			ON currSrc.CurrCode = 'HKD'
			AND currSrc.ToCurrCode = iou.wSourceCurrCode
		WHERE 
			eip.wAgentCodeIn = @sAgentCodeIn
			AND eip.wActionType = '' 
			AND eip.wDisable_Current != 1 
			AND eip.wDisable_Permanent != 1 
			AND eip.wStatus = 'O'
			AND 
			(
				(ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) > 1
				OR ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0) < 0)
    )
	INSERT INTO #sResult_Penalty
	(	wType,
		wAgentCodeIn,
	    wIOUPenalty,
	    wIOUPenaltyHKD
	)
	SELECT
		cda.wType,
		cda.wAgentCodeIn,
		wIOUPenalty		= SUM(cda.wIOUPenalty),
		wIOUPenaltyHKD	= SUM(cda.wIOUPenaltyHKD)
	FROM 
		cteDirectAccIOUPenaltyALL cda
	GROUP BY 
		cda.wAgentCodeIn, cda.wType	
	
		

	SELECT @sDirectCreditAccPenaltyHKD = wIOUPenaltyHKD FROM #sResult_Penalty
	WHERE wType = 'D' AND @sIsDirectCreditAcc = 'Y'
	SELECT @sPenaltyHKD = wIOUPenaltyHKD FROM #sResult_Penalty
	WHERE wType = 'N'


	INSERT INTO #sRtn
	(
	    AgentCodeIn,
	    ToTalCreditAmt,
	    AmountHKD,
	    OverdueHKD,
	    PenaltyHKD,
	    DayPassed,
	    DirectCreditAccAmountHKD,
	    DirectCreditAccOverdueHKD,
	    DirectCreditAccPenaltyHKD,
	    DirectCreditAccDayPassed,
	    IsMarkerPause,
	    CapitalAmt,
	    MthInterestAmt,
	    MasterCasinoCreditAmt,
	    CreditAmt,
	    CreditCapitalAmt,
		IsDirectCreditAcc
	)
	SELECT 
		@sAgentCodeIn,
		0,
		@sAmountHKD,
		@sOverdueHKD,
		@sPenaltyHKD,
		@sDayPassed,
		@sDirectCreditAccAmountHKD,
		@sDirectCreditAccOverdueHKD,
		@sDirectCreditAccPenaltyHKD,
		@sDirectCreditAccDayPassed,
		@sIsMarkerPause,
		0,
		0,
		0,
		0,
		0,
		@sIsDirectCreditAcc
	--FROM cteCreditAmt cca

	
	--1.4 CreditAmt---------------------------------------------------------------------------------------------------------------------
	;WITH cteCreditAmt AS (
		--  change to use #CurrRate_CreditAmt 30/10/2019
		SELECT
			ect.wAgentCodeIn AS wAgentCodeIn,
			SUM(ect.wCreditAmt * 1/scrca.FxRate) AS CreditAmt,
			SUM(ect.wCreditCapitalAmt * 1/scrca.FxRate) AS CreditCapitalAmt,
			SUM(ect.wCapitalAmt * 1/scrca.FxRate) AS CapitalAmt,
			SUM(ect.wMthInterestAmt * 1/scrca.FxRate) AS MthInterestAmt,
			SUM(ect.wMasterCasinoCreditAmt * 1/scrca.FxRate) AS MasterCasinoCreditAmt,
			SUM((ect.wCreditAmt + ect.wCreditCapitalAmt + ect.wCapitalAmt + ect.wMthInterestAmt + ect.wMasterCasinoCreditAmt) * 1/scrca.FxRate) AS TotalCreditAmt
		FROM  
		RollsMary.dbo.eCreditTran ect
		INNER JOIN #sCurrRate_CreditAmt scrca 
			ON scrca.CurrCode = 'HKD'
			AND ect.wCurrCode = scrca.ToCurrCode
		WHERE ect.wAgentCodeIn = @sAgentCodeIn AND ect.wStatus = 'O'
		GROUP BY ect.wAgentCodeIn
	)

	UPDATE  sr
	SET 
		sr.ToTalCreditAmt = cca.TotalCreditAmt,
		sr.CapitalAmt = cca.CapitalAmt,
		sr.MthInterestAmt = cca.MthInterestAmt,
		sr.MasterCasinoCreditAmt = cca.MasterCasinoCreditAmt,
		sr.CreditAmt = cca.CreditAmt,
		sr.CreditCapitalAmt = cca.CreditCapitalAmt
	FROM #sRtn sr
	INNER JOIN cteCreditAmt cca
		ON sr.AgentCodeIn = cca.wAgentCodeIn



	SELECT 
		sr.AgentCodeIn,
        ISNULL(sr.ToTalCreditAmt, 0 ) AS ToTalCreditAmt,
        ISNULL(sr.AmountHKD, 0) AS AmountHKD,
        ISNULL(sr.OverdueHKD, 0 ) AS OverdueHKD,
        ISNULL(sr.PenaltyHKD, 0 ) AS PenaltyHKD,
        ISNULL(sr.DayPassed, 0) AS DayPassed,
        ISNULL(sr.DirectCreditAccAmountHKD, 0 ) AS DirectCreditAccAmountHKD,
        ISNULL(sr.DirectCreditAccOverdueHKD, 0 ) AS DirectCreditAccOverdueHKD,
        ISNULL(sr.DirectCreditAccPenaltyHKD, 0 ) AS DirectCreditAccPenaltyHKD,
        ISNULL(sr.DirectCreditAccDayPassed, 0 ) AS DirectCreditAccDayPassed,
        sr.IsMarkerPause,
        ISNULL(sr.CapitalAmt, 0) AS CapitalAmt,
        ISNULL(sr.MthInterestAmt,0) AS MthInterestAmt,
        ISNULL(sr.MasterCasinoCreditAmt, 0) AS MasterCasinoCreditAmt,
        ISNULL(sr.CreditAmt,0) AS CreditAmt,
        ISNULL(sr.CreditCapitalAmt, 0) AS CreditCapitalAmt,
		IsDirectCreditAcc
	FROM #sRtn AS sr


	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping

	IF OBJECT_ID('tempdb..#sCurrRate_CreditAmt') IS NOT NULL
		DROP TABLE #sCurrRate_CreditAmt

	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL
		DROP TABLE #sExcludeLineGrp

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
		
	IF OBJECT_ID('tempdb..#IOUResult') IS NOT NULL
		DROP TABLE #IOUResult
		
	IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
		DROP TABLE #sResult_Penalty

	IF OBJECT_ID('tempdb..#sDistinctAgentGrouping') IS NOT NULL
		DROP TABLE #sDistinctAgentGrouping
		
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn

	IF OBJECT_ID('tempdb..#sAgentDayPassWithFreeze') IS NOT NULL
		DROP TABLE #sAgentDayPassWithFreeze
END
GO
