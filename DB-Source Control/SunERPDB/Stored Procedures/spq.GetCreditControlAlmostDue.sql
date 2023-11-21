SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlAlmostDue] (
	/*
	exec  [spq].[GetCreditControlAlmostDue] '1000039882',1,-1
	版面 : 信貸v4  即將到期popup,  到期日-2至0的record
	2020-06-28 OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wPlayType

	2021-08-05 OP#43347 場面實名客人: 此欄名稱改為場面實名
	*/

	@pAgentCodeIn			VARCHAR(14),
	@pPageNum				INT = 1,
    @pPageSize				INT = 20

)
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE
	@sAgentCodeIn			VARCHAR(14)	 = @pAgentCodeIn,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END
	/*
	DECLARE @sResult TABLE (
		RowID					BIGINT,
        AgentCodeIn				VARCHAR(14),
		AgentCode_Display		NVARCHAR(50),
        AgentCName				NVARCHAR(50),
		CageCName				NVARCHAR(10),
    	CurDateTime				DATETIME2, 
		CheckOutDateTime		DATETIME2, -- added on 07/01/2020
        RefNo 					VARCHAR(20), 
        CurrCode				CHAR(3), 
        MType					VARCHAR(10), --種類
		TranType				VARCHAR(10), --交易類型
        Amount					NUMERIC(18, 4) DEFAULT 0, --金額
        AmountHKD				NUMERIC(18, 4) DEFAULT 0, 
        Outstanding				NUMERIC(18, 4) DEFAULT 0, -- 尚欠
        OutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
		FreezeAmt			NUMERIC(18, 4) DEFAULT 0, --凍結數
		Overdue					NUMERIC(18, 4) DEFAULT 0, 
        OverdueHKD				NUMERIC(18, 4) DEFAULT 0,
        BorrowerName			NVARCHAR(50) DEFAULT '',
		BorrowerCustName		NVARCHAR(50) DEFAULT '', --實名
        Penalty					NUMERIC(18, 4) DEFAULT 0,
        PenaltyHKD				NUMERIC(18, 4) DEFAULT 0,
        CreditDay				INT	DEFAULT 0, --寬限天數
        DayPassed				INT DEFAULT 0, --已簽天數
        LastSettleDate			DATE, -- 最後還款日期
		BadDebt					CHAR(1) DEFAULT 'N',
        UpdByCName				NVARCHAR(20) DEFAULT '',
		Status					CHAR(1) DEFAULT 'O',
		TotIOURateDiffAmount   NUMERIC(18, 4) DEFAULT 0,   --2018-08-29  OP#21412 UI加上佣差
		PitTranRealCustCName	NVARCHAR(1000) -- add on 05/08/2021 OP#43347 場面實名客人: 此欄名稱改為場面實名
	)
	--*/

    
    CREATE TABLE #sRtn (
    	RowID					BIGINT,
        AgentCodeIn				VARCHAR(14),
        AgentCode				NVARCHAR(20),
		AgentCode_Display		NVARCHAR(50),
        AgentCName				NVARCHAR(50),
		CageCName				NVARCHAR(10),
    	CurDateTime				DATETIME2, 
		CheckOutDateTime		DATETIME2, -- added on 07/01/2020
        RefNo 					VARCHAR(20), 
        CustomerRid				BIGINT DEFAULT 0, 
        CurrCode				CHAR(3), 
        MType					VARCHAR(10),
		TranType				VARCHAR(10),
        Amount					NUMERIC(18, 4) DEFAULT 0,
        AmountHKD				NUMERIC(18, 4) DEFAULT 0, 
        Outstanding				NUMERIC(18, 4) DEFAULT 0, 
        OutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
		FreezeAmt				NUMERIC(18, 4) DEFAULT 0, 
		Overdue					NUMERIC(18, 4) DEFAULT 0, 
        OverdueHKD				NUMERIC(18, 4) DEFAULT 0,
        BorrowerName			NVARCHAR(50) DEFAULT '',
        Penalty					NUMERIC(18, 4) DEFAULT 0,
        PenaltyHKD				NUMERIC(18, 4) DEFAULT 0,
        CreditDay				INT	DEFAULT 0, 
        DayPassed				INT DEFAULT 0, 
        LastSettleDate			DATE, 
        IsAlmostDue				CHAR(1) DEFAULT 'N',
        IsOverdue				CHAR(1) DEFAULT 'N',
		BadDebt					CHAR(1) DEFAULT 'N',
        UpdByCName				NVARCHAR(20) DEFAULT '',
		RecStatus				CHAR(1) DEFAULT 'O',
		TotIOURateDiffAmount   NUMERIC(18, 4) DEFAULT 0  
        --PRIMARY KEY(wMType, RowID)
    )

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	CREATE TABLE #sCurrRate
	(
		CurrCode	VARCHAR(3),
		FxRate		DECIMAL(18,6),
		ToCurrCode	VARCHAR(3)
	);

	CREATE TABLE #sTempIOU (
		wRefNo VARCHAR(15),
		wRateType CHAR(1),
		wSourceFxRate NUMERIC(12,6),
		wCurrCode VARCHAR(3),
		wSourceCurrCode VARCHAR(3)
	)


	-- add on 05/08/2021 OP#43347
	CREATE TABLE #sPitTranRealCustCNames (
		IOURefNo		VARCHAR(20), 
		PitTranRealCustCName	NVARCHAR(1000)
	)


	DECLARE @sTotIOURateDiffAmount NUMERIC(18,4) = 0, --2018-08-29  OP#21412  UI上要加上佣差金額 (1.只有8月31 第1更 之後開的marker 單才需要算.2.如果Marker 單過期了 佣差直接show 0 就可以了)
	        @sShiftStartDateTime DATETIME2(7),--8月31 第1更 開始時間
		    @sBase INT = 10000,
	        @sIsDisableCheckStartDate VARCHAR(1), --  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
			@sCutOffDate DATETIME, --用于計算Marker 單是否過期
			@sCurDate DATE = CONVERT(date, GETDATE()) --2018-09-05 加上Rolling過濾,只顯示本月的

	DECLARE @sAgentFilter TABLE (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
    )
    
    DECLARE @sNow AS DATETIME2
    SET @sNow = dbo.fnUTC8Now();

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
		1/ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @sNow)


	INSERT INTO #sCurrRate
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


	SELECT 
		miou.wAgentCodeIn, a.wLineGrp
	INTO
		#sAgent  
	FROM 
		RollsMary.dbo.mAgentIOU miou
	LEFT JOIN
		RollsMary.dbo.mAgent a ON a.wAgentCodeIn = miou.wAgentCodeIn
	WHERE 
		(miou.wCheckOutDateTime IS NOT NULL)
		AND miou.wAgentCodeIn = @sAgentCodeIn
	--AND
	--	(miou.wOverdue = 'Y' OR (DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
	--				AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(miou.wCreditDay, 0)))
	GROUP BY miou.wAgentCodeIn, a.wLineGrp

	
	--------------------
    ;WITH cteAllIOUTran AS (
		
		SELECT
		miou.wAgentCodeIn,
        wRefNo,
        wCurDateTime,
        wCheckOutDateTime, -- added on 07/01/2020
        wCurrCode,
        wFxRate,
        wAmount,
        wAmountHKD,
        wTotSetAmt,
        wTotSetAmtHKD,
        wOutstanding,
        wOutstandingHKD,
        wMType, 
        wTranType,
        wOverdue,
        wBadDebt,
        wRefRID,
        wLastSettleDt,
        wCreditDay,
        wPenaltyRate,
        wCompNo,
        wFreezeAmt,
        wFreezeAmtHKD,
        wRollSource,
        wRateType,
        wMaxIOUHoldAmt,
        wCageCodeIn,
        wSourceCurrCode,
        wSourceFxRate FROM Rollsmary.dbo.mAgentIOU miou
		INNER JOIN #sAgent fil ON miou.wAgentCodeIn = fil.wAgentCodeIn
    )

    INSERT INTO
    	#sRtn(
        	RowID, AgentCodeIn, CageCName, MType, TranType, CurDateTime, CheckOutDateTime, -- added on 07/01/2020
			RefNo, CustomerRid, CurrCode, Amount, AmountHKD, Outstanding, 
    	    OutstandingHKD, Overdue, OverdueHKD, CreditDay, DayPassed, 
			LastSettleDate, IsAlmostDue, IsOverdue, BadDebt,RecStatus
        )

    -- eIOU 
   SELECT
    	eiou.RowID, iou.wAgentCodeIn, cg.wCName,
    	wMType = iou.wMType,
		iou.wTranType,
    	iou.wCurDateTime,
		iou.wCheckOutDateTime, -- added on 07/01/2020
		iou.wRefNo, eiou.wCustomerRid, iou.wCurrCode, 
		wAmount = ISNULL(iou.wOutstanding, 0), -- 跟 CreditControl V4 LIST 
		wAmountHKD =  ISNULL(iou.wOutstanding, 0) * ISNULL(CASE WHEN iou.wRateType = 'D' THEN scr.FxRate ELSE iou.wFxRate END , 1),
		 
		wOutstanding = (iou.wAmount - iou.wTotSetAmt), 		
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),
        
		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1 , ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,

        iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, iou.wCurDateTime, @sNow) + 1,
        iou.wLastSettleDt,
		wIsAlmostDue = CASE WHEN DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS DATE))), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		eiou.wStatus
    FROM
    	cteAllIOUTran iou
    INNER JOIN
    	#sAgent fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.eIOUTran eiou
		ON iou.wRefNo = eiou.wRefNo
	LEFT JOIN #sCurrRate_IOU scr 
			ON iou.wCurrCode = scr.CurrCode
	LEFT JOIN
		RollsMary.dbo.mCage cg ON cg.wCageCodeIn = iou.wCageCodeIn
	
    WHERE
		iou.wMType NOT IN ('CH', 'Y', 'F')
	AND (
			(
				fil.wLineGrp = 'Q'
				AND iou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
				)
			OR (
				fil.wLineGrp = 'R'
				AND iou.wCompNo != 29
				)
			OR (fil.wLineGrp Not In ('Q','R'))
		)	
	UNION ALL
	 -- eSpecialIOU 
   SELECT
    	esiou.RowID, iou.wAgentCodeIn, cg.wCName,
    	wMType = iou.wMType,
		iou.wTranType,
    	iou.wCurDateTime,
		iou.wCheckOutDateTime, -- added on 07/01/2020
		iou.wRefNo, esiou.wCustomerRid, iou.wCurrCode, 
		wAmount = ISNULL(iou.wOutstanding, 0), -- 跟 CreditControl V4 LIST 
		wAmountHKD =  ISNULL(iou.wOutstanding, 0) * ISNULL(CASE WHEN iou.wRateType = 'D' THEN scr.FxRate ELSE iou.wFxRate END , 1),
		 
		wOutstanding = (iou.wAmount - iou.wTotSetAmt), 		
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),
        
		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1 , ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,

        iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, ISNULL(esiou.wCheckOutDateTime,esiou.wCurDateTime), @sNow) + 1,
        iou.wLastSettleDt,
		wIsAlmostDue = CASE WHEN DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, iou.wCreditDay, CAST(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime) AS DATE))), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) < @sNow THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		esiou.wStatus
    FROM
    	cteAllIOUTran iou
    INNER JOIN
    	#sAgent fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
	INNER JOIN Rollsmary.dbo.eSpecialIOUTran esiou
		ON iou.wRefNo = esiou.wRefNo
	LEFT JOIN #sCurrRate_IOU scr 
			ON iou.wCurrCode = scr.CurrCode
	LEFT JOIN
		RollsMary.dbo.mCage cg ON cg.wCageCodeIn = iou.wCageCodeIn
	
    WHERE
		iou.wMType IN ('F', 'Y')
	AND esiou.wCheckOutDateTime IS NOT NULL
	AND (
			(
				fil.wLineGrp = 'Q'
				AND iou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
				)
			OR (
				fil.wLineGrp = 'R'
				AND iou.wCompNo != 29
				)
			OR (fil.wLineGrp Not In ('Q','R'))
		)				

	------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------
	-- Special add empty row to join empty refno in eIOUPenalty ---------------------------------
	;WITH cteAllIOUPenalty AS 
	(
	   SELECT
		  wAgentCodeIn, wCurrCode, wRefNo, wCompNo, wCageCodeIn, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current,
		  wDisable_Permanent, wStatus
	   FROM RollsMary.dbo.eIOUPenalty AS eip
	--    UNION ALL
	--    SELECT
	-- 	  wAgentCodeIn, wCurrCode, wRefNo, wCompNo, wCageCodeIn, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current,
	-- 	  wDisable_Permanent, wStatus
	--    FROM arch.vwIOUPenalty AS vip
     ),
	cteEmptyRefNo AS (
		SELECT 
		ip.wAgentCodeIn,ip.wCurrCode,ip.wRefNo,ip.wCompNo, ip.wCageCodeIn,
		wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
		wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0)) 
		FROM cteAllIOUPenalty ip 
		INNER JOIN
			#sAgent fil
		ON
			ip.wAgentCodeIn = fil.wAgentCodeIn
		WHERE ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O' AND ISNULL(ip.wRefNo,'') = ''
		GROUP BY ip.wAgentCodeIn,ip.wCurrCode,ip.wRefNo,ip.wCompNo, ip.wCageCodeIn
	)

INSERT INTO #sRtn ( RowID ,
                    AgentCodeIn ,
                    AgentCode ,
                    AgentCode_Display ,
                    AgentCName ,     
                    CageCName ,
                    CurDateTime ,
					CheckOutDateTime, -- added on 07/01/2020
                    RefNo ,
                    CustomerRid ,
                    CurrCode ,
                    MType ,
                    TranType ,
                    Amount ,
                    AmountHKD ,
                    Outstanding ,
                    OutstandingHKD ,
					FreezeAmt,
                    Overdue ,
                    OverdueHKD ,
                    BorrowerName ,
                    Penalty ,
                    PenaltyHKD ,
                    CreditDay ,
                    DayPassed ,
                    LastSettleDate ,
                    IsAlmostDue ,
                    IsOverdue ,
                    BadDebt ,
                    UpdByCName ,
                    RecStatus )
            SELECT 0 ,
                   ern.wAgentCodeIn ,
                   ag.wAgentCode ,
                   ag.wAgentCode_Display ,
                   wAgentCName = ag.wCName ,
                   cg.wCName ,
                   NULL ,
				   NULL , -- added on 07/01/2020
                   '' ,
                   '' ,
                   ern.wCurrCode ,
                   '' ,
                   '' ,
                   0 ,
                   0 ,
                   0 ,
				   0 ,
                   0 ,
                   0 ,
                   0 ,
                   '' ,
                   ern.wIOUPenalty ,
                   ern.wIOUPenaltyHKD ,
                   0 ,
                   0 ,
                   NULL ,
                   'N' ,
                   'Y' ,
                   'N' ,
                   NULL ,
                   'O'
            FROM   cteEmptyRefNo ern
                   INNER JOIN RollsMary.dbo.mAgent ag ON ern.wAgentCodeIn = ag.wAgentCodeIn
                   INNER JOIN RollsMary.dbo.mCompany mc ON ern.wCompNo = mc.wCompNo
                   INNER JOIN RollsMary.dbo.mCage cg ON cg.wCageCodeIn = ern.wCageCodeIn

	------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------

	INSERT INTO #sTempIOU
	(
	    wRefNo,
	    wRateType,
	    wSourceFxRate,
	    wCurrCode,
	    wSourceCurrCode
	)
	SELECT
    iou.wRefNo, 
	iou.wRateType,
	iou.wSourceFxRate,
	iou.wCurrCode,
	iou.wSourceCurrCode
	FROM  RollsMary.dbo.eIOUTran iou
	INNER JOIN #sAgent fil 
		ON iou.wAgentCodeIn = fil.wAgentCodeIn
	WHERE 
	RIGHT(iou.wTranType, 1) = 'O'
	UNION ALL
	SELECT
    esit.wRefNo,
	esit.wRateType,
	esit.wSourceFxRate,
	esit.wCurrCode,
	esit.wSourceCurrCode
	FROM  RollsMary.dbo.eSpecialIOUTran AS esit
	INNER JOIN #sAgent fil 
		ON esit.wAgentCodeIn = fil.wAgentCodeIn
	WHERE 
	RIGHT(esit.wTranType, 1) = 'O'

	-- Penalty
    ;WITH cteAllIOUPenalty AS 
	(
	   SELECT
		  wRefNo, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wStatus
	   FROM RollsMary.dbo.eIOUPenalty AS eip
	--    UNION ALL
	--    SELECT
	-- 	  wRefNo, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wStatus
	--    FROM arch.vwIOUPenalty AS vip
     ),
	cteIOUPenalty AS (
		SELECT 
        	ip.wRefNo,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM((ISNULL(ip.wCurPenalty,0) - ISNULL(ip.wTotSettleAmt,0)) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.FxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.FxRate)) END) -- (reference [spq].[GetAgentSummary_AmountByCurrCode])
		FROM 
        	cteAllIOUPenalty ip 
		INNER JOIN
			#sAgent fil
		ON
			ip.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN #sTempIOU iou -- add on 08/09/2020
			ON iou.wRefNo = ip.wRefNo
		LEFT JOIN #sCurrRate curr
			ON curr.CurrCode = 'HKD'
			AND curr.ToCurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate currSrc
			ON currSrc.CurrCode = 'HKD'
			AND currSrc.ToCurrCode = iou.wSourceCurrCode
		WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
        GROUP BY
        	ip.wRefNo
    ),
	 cteCapitalTranFreezeDtl AS (
		SELECT @sAgentCodeIn AS wIOUAgentCodeIn, ectfd.wIOURefNo, SUM(ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) AS wFreezeAmt
		FROM Rollsmary.dbo.eCapitalTranFreezeDtl ectfd
		WHERE
			ectfd.wEndDate IS NULL
			AND ectfd.wIOUAgentCodeIn = @sAgentCodeIn
		GROUP BY
			ectfd.wIOURefNo
	)
	,cteFreezeDtl AS (
		SELECT 
			ectfd.wFreezeAmt, 
			ectfd.wIOUAgentCodeIn,
			ectfd.wIOURefNo,
			CASE WHEN miou.wMType IN ('Y','F')
			THEN  
				DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			ELSE
				DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			END AS wDayPassed
		FROM Rollsmary.dbo.mAgentIOU miou WITH (nolock)
		LEFT JOIN cteCapitalTranFreezeDtl ectfd WITH (nolock)
			ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn
			AND miou.wRefNo = ectfd.wIOURefNo		
		WHERE 
			(ISNULL(ectfd.wFreezeAmt, 0) > 0 OR ectfd.wFreezeAmt IS NULL)
			AND miou.wMType <> 'CH'		
	)

	UPDATE
    	rtn
    SET
    	rtn.BorrowerName = ISNULL(c.wCustCName, ''),
        rtn.Penalty = ISNULL(wIOUPenalty, 0),
        rtn.PenaltyHKD = ISNULL(wIOUPenaltyHKD, 0),
        rtn.AgentCode = a.wAgentCode,
		rtn.AgentCode_Display = a.wAgentCode_Display,
        rtn.AgentCName = a.wCName,
		rtn.FreezeAmt = ISNULL(cfd.wFreezeAmt, 0)
    FROM
    	#sRtn rtn
    LEFT JOIN
    	RollsMary.dbo.mAgent a ON rtn.AgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	RollsMary.dbo.mCustomer c ON rtn.CustomerRid = c.RowID
    LEFT JOIN
    	cteIOUPenalty ioup ON rtn.RefNo = ioup.wRefNo
	LEFT JOIN cteFreezeDtl cfd 
		ON rtn.AgentCodeIn = cfd.wIOUAgentCodeIn
		AND rtn.RefNo = cfd.wIOURefNo 
	WHERE (rtn.RowID IS NULL OR rtn.RowID != 0)




        		   
	DELETE FROM #sRtn
	WHERE RecStatus = 'C' AND PenaltyHKD = 0;

	/*2018-08-29 OP#21412 以下Code為算佣差金額*/
	SET @sCutOffDate = CONVERT(date, GETDATE());
	SELECT @sIsDisableCheckStartDate = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	SET @sIsDisableCheckStartDate = ISNULL(@sIsDisableCheckStartDate,'');
	SELECT @sShiftStartDateTime = MIN(cs.wStartDateTime)  FROM RollsMary.dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';
  
  	--2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
	DECLARE @sEndDateStr VARCHAR(8), @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

	SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
		FROM RollsMary.dbo.mSettlePeriod 
			WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And --wYear + wMonth = @pYearMth
			@sCurDate BETWEEN wStartDate AND wEndDate --2018-10-04 原本月結的Logic用的是@pYearMth的, 現時是某張單的用了時間作Check, 參考了下面的cteCurYearMonth Rolling過濾

		;WITH cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM RollsMary.dbo.eIOUTran WITH(NOLOCK)  
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM RollsMary.arch.vwIOUTran WITH(NOLOCK) 
		),
		cteIOUTran AS(
				SELECT  iou.wAgentCodeIn,iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode, iou.wRefNo,
						iou.wCurDateTime,
						iou.wRollSource,
					    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
				FROM cteAllIOUTran iou 
					INNER JOIN #sRtn rtn ON iou.wRefNo = rtn.RefNo
				WHERE  iou.wTranType IN ('SO', 'IO', 'CIO', 'PO')
		),
		cteCurYearMonth AS( --2018-09-05 加上Rolling過濾,只顯示本月的
				SELECT wPeriodCodeIn,wStartDateTime,wEndDateTime,wCompNo,wCageCodeIn,wYear + wMonth AS wYearMth
					FROM RollsMary.dbo.mSettlePeriod WHERE @sCurDate BETWEEN wStartDate AND wEndDate
		),
		cteAllRollTranDtl AS(
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM RollsMary.dbo.eRollTranDtl WITH(NOLOCK) 
				UNION ALL
				SELECT  RowID, wCompNo, wCageCodeIn,wTranNo, wYear + wMonth AS wYearMth, wPeriodCodeIn FROM RollsMary.arch.vwRollTranDtl WITH(NOLOCK) 
		),
		cteAllRollTran AS(
			SELECT RowID, wTranNo, wPlayType FROM RollsMary.dbo.eRollTran WITH(NOLOCK) 
			UNION ALL
			SELECT RowID, wTranNo, wPlayType FROM RollsMary.arch.vwRollTran WITH(NOLOCK) 
		),
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wAgentCodeIn,iou.wCompNo,iou.wCageCodeIn,iou.wCurrCode,iou.wCurDateTime,iou.wIsIOUOverdue
			FROM RollsMary.dbo.eRollTranDtlIOURatio rtdi INNER JOIN
				 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
				 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				 cteIOUTran AS iou ON rtdi.wIOURefNo = iou.wRefNo INNER JOIN  --2018-09-05 加上Rolling過濾,只顯示本月的
				 cteCurYearMonth AS cym ON rtd.wYearMth = cym.wYearMth AND rtd.wCompNo = cym.wCompNo AND rtd.wCageCodeIn = cym.wCageCodeIn
			WHERE   
					iou.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
				AND 
					rtdi.wRollTypeCode IN ('I','CI')
			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		)

		SELECT * 
		INTO #sRollTranDtlIOURatio
		FROM cteRollTranDtlIOURatio

		;WITH cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
			 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
			   FROM RollsMary.dbo.eCreditTran e
			   INNER JOIN (
					  SELECT wAgentCodeIn,
							 e.wCurrCode,
							 max(wCurDateTime) AS wInputDateTime
					  FROM RollsMary.dbo.eCreditTran e
					  WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
					  GROUP BY wAgentCodeIn,
							 e.wCurrCode
					  ) c
					  ON e.wAgentCodeIn = c.wAgentCodeIn
							 AND e.wCurrCode = c.wCurrCode
							 AND e.wCurDateTime = c.wInputDateTime
			   WHERE (
							 e.wCapitalAmt > 0
							 OR e.wForeignCapitalAmt > 0
							 )
					  AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
			   GROUP BY e.wAgentCodeIn
			),
		cteSettleItemSet 
		AS (
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
				esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,
				esis.wCommRate10
			FROM RollsMary.dbo.eSettleItemSetV2 esis
			WHERE esis.wType = 'D'
				AND esis.wExpireYearMth = ''
				AND esis.wLineGrp = ''
				AND esis.wRollTypeCode <> 'C'
			GROUP BY 	esis.wCompNo,  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wCommRate02+esis.wCommRate10,
				esis.wCommRate10
			),
			cteAllIOURateDiff AS(
				   SELECT 
					esis.wCompNo,
					esis.wCageCodeIn,
					esis.wCurrCode,
					esis.wRollTypeCode,
					--esis.wPlayType,
					esis.wAgentCodeIn,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
					-- dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
					-- dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff
					--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
					--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
				    RollsMary.dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
					RollsMary.dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
				FROM cteSettleItemSet csis
				INNER JOIN RollsMary.dbo.eSettleItemSetV2 esis
					ON esis.wCompNo = csis.wCompNo
						AND esis.wCageCodeIn = csis.wCageCodeIn
						AND esis.wRollTypeCode = csis.wRollTypeCode
						AND esis.wCurrCode = csis.wCurrCode
				LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 用于Check 股東, 算M特批佣金差額
					 ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
				WHERE 
					 esis.wExpireYearMth = ''
					AND esis.wRollTypeCode <> 'C'
					AND esis.wType = 'I'
					AND esis.wStatus = 'C'		
			),
			cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,MAX(aird.wBasicRate) AS wBasicRate,MAX(aird.wIOURateDiff) AS wIOURateDiff
				FROM cteAllIOURateDiff aird
				GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode--,aird.wPlayType				
				),
			cteIOURateDiffList AS(
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wBasicRate,
				esis.wIOURateDiff,
				rtdir.wAmount,
				rtdir.wIOURefNo,
				rtdir.wRatio,
				rtdir.wCurDateTime,
				rtdir.wIsIOUOverdue
			FROM cteAllIOURateDiffGroup esis
			INNER JOIN #sRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					--AND esis.wPlayType = rtdir.wPlayType --2020-06-28 OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wPlayType
			),
		  cteIOURateDiffAmt AS(
			SELECT wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
				 ird.wIOURefNo
				FROM cteIOURateDiffList ird
				GROUP BY 	ird.wIOURefNo	
		 )
		 UPDATE s
			SET s.TotIOURateDiffAmount = irda.wTotIOURateDiffAmount
			 FROM #sRtn s 
				INNER JOIN cteIOURateDiffAmt AS irda ON s.RefNo = irda.wIOURefNo;
	/*End 2018-08-29 OP#21412*/

    --;WITH cteResult AS (
    --	SELECT * FROM #sRtn
    --    WHERE
    --    	(@sOverdueOnly = 'N' OR (wIsOverdue = 'Y' OR wIsAlmostDue = 'Y'))
    --    AND
    --    	(@sPenaltyOnly = 'N' OR wPenaltyHKD > 0)
    --), cteCount AS (
    --	SELECT wRecordCount = COUNT(*) FROM cteResult
    --)


	-- add on 05/08/2021 OP#43347
	;WITH cteRefNo AS (
		SELECT
		sr.RefNo
		FROM #sRtn AS sr 
		WHERE
        IsAlmostDue = 'Y'
	), ctePitTranRealCustNameRaw AS (
		SELECT DISTINCT -- avoid duplicates in RollTranSection
		ertdi.wIOURefNo AS IOURefNo,
		c.CustName AS PitTranRealCustCName
		FROM cteRefNo sr
		INNER JOIN RollsMary.dbo.eRollTranDtlIOU AS ertdi
			ON ertdi.wIOURefNo = sr.RefNo
		INNER JOIN Rollsmary.dbo.eRollTranDtl ertd
			ON ertd.RowID = ertdi.wReferRID
		INNER JOIN dbo.PitTran pt
			ON pt.RollTranNo = ertd.wTranNo AND pt.RollTranSection = ertd.wSection
		INNER JOIN dbo.PitTranCust ptc
			ON ptc.PitTranRID = pt.RowID
		INNER JOIN dbo.Customer AS c
			ON c.RowID = ptc.ReferRID
		WHERE 
		ptc.CustType = 'CUST' 
		AND ptc.IsCust = 'Y'
		AND pt.RecStatus <> 'D'
		
	)
	INSERT INTO #sPitTranRealCustCNames
	(
	    IOURefNo,
	    PitTranRealCustCName
	)
	SELECT
	IOURefNo,
	STRING_AGG(PitTranRealCustCName, N', ') AS PitTranRealCustCName
	FROM ctePitTranRealCustNameRaw AS cptrccnr
	GROUP BY cptrccnr.IOURefNo



	;WITH cteResult AS (
    	SELECT RowID ,
               AgentCodeIn ,
               AgentCode ,
               AgentCode_Display ,
               AgentCName ,
               CageCName ,
               CurDateTime ,
			   CheckOutDateTime , -- added on 07/01/2020
               RefNo ,
               CustomerRid ,
               CurrCode ,
               MType ,
               TranType ,
               Amount ,
               AmountHKD ,
               Outstanding ,
               OutstandingHKD ,
               FreezeAmt ,
               Overdue ,
               OverdueHKD ,
               BorrowerName ,
               Penalty ,
               PenaltyHKD ,
               CreditDay ,
               DayPassed ,
               LastSettleDate ,
               IsAlmostDue ,
               IsOverdue ,
               BadDebt ,
               UpdByCName ,
               RecStatus ,
               TotIOURateDiffAmount,
			   ISNULL(PitTranRealCustCName, N'') AS PitTranRealCustCName -- add on 05/08/2021 OP#43347
		FROM #sRtn sr
		LEFT JOIN #sPitTranRealCustCNames AS sptrccn -- add on 05/08/2021 OP#43347
			ON sptrccn.IOURefNo = sr.RefNo
			
        WHERE
        IsAlmostDue = 'Y'
    ), cteCount AS (
    	SELECT RecordCount = COUNT(*) FROM cteResult
    )
    
    
    SELECT 
		ISNULL(cteResult.RowID , 0) AS RowID,
        cteResult.AgentCodeIn,
        ISNULL(cteResult.AgentCode_Display,N'') AS AgentCode_Display ,
        ISNULL(cteResult.AgentCName,N'') AS AgentCName,
        cteResult.CageCName,
        cteResult.CurDateTime,
		cteResult.CheckOutDateTime, -- added on 07/01/2020
        cteResult.RefNo,
        cteResult.CurrCode,
        CASE WHEN cteResult.MType IN ('F', 'Y') THEN cteResult.MType + 'IOU' ELSE cteResult.MType END AS MType ,--對返lookupItem既CREDIT_IOU_TYPE, eIOUTRAN既wIOUType 係YIOU, FIOU
        cteResult.TranType,
        cteResult.Amount,
        cteResult.AmountHKD,
        cteResult.Outstanding,
        cteResult.OutstandingHKD,
		cteResult.FreezeAmt,
        cteResult.Overdue,
        cteResult.OverdueHKD,
        cteResult.BorrowerName,
		N'' AS BorrowerCustName,
        cteResult.Penalty,
        cteResult.PenaltyHKD,
        cteResult.CreditDay,
        cteResult.DayPassed,
        cteResult.LastSettleDate,
        cteResult.BadDebt,
        cteResult.UpdByCName,
         ISNULL(cteResult.RecStatus,'') AS RecStatus,
        cteResult.TotIOURateDiffAmount,
		cteResult.PitTranRealCustCName, -- add on 05/08/2021 OP#43347
        cteCount.RecordCount
	FROM cteResult, cteCount
    ORDER BY
    	cteResult.CurDateTime DESC
	OFFSET @sPageSize * (@sPageNum - 1) ROWS 
	FETCH NEXT @sPageSize ROWS ONLY


	
	IF OBJECT_ID('tempdb..#sAgent') IS NOT NULL
		DROP TABLE #sAgent
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	IF OBJECT_ID('tempdb..#sRollTranDtlIOURatio') IS NOT NULL
		DROP TABLE #sRollTranDtlIOURatio
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate;
	IF OBJECT_ID('tempdb..#sTempIOU') IS NOT NULL
		DROP TABLE #sTempIOU;
	-- add on 05/08/2021 OP#43347
	IF OBJECT_ID('tempdb..#sPitTranRealCustCNames') IS NOT NULL
		DROP TABLE #sPitTranRealCustCNames;
		
END


GO
