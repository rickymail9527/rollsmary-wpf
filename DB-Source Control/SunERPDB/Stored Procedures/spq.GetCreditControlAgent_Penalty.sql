SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- exec [spq].[GetCreditControlAgent_Penalty] '1000010317', 'N', 1 , -1
CREATE PROCEDURE [spq].[GetCreditControlAgent_Penalty] (
	@pAgentCodeIn			VARCHAR(14),
    @pIncludeDownLine		CHAR(1) = 'N',
	@pPageNum				INT = 1,
    @pPageSize				INT = 20
	/*
	版面 : 信貸V4LIST POPUP

	2021-08-05 OP#43347 場面實名客人: 此欄名稱改為場面實名
	*/
)
AS
BEGIN
		SET NOCOUNT ON;
	
	--DECLARE
	--@pAgentCodeIn			VARCHAR(14) = '1000010317',
 --   @pIncludeDownLine		CHAR(1) = 'N',
	--@pPageNum				INT = 1,
 --   @pPageSize				INT = -1

    DECLARE
	@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
    @sIncludeDownLine		CHAR(1) = @pIncludeDownLine,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
    /*
    -- For VS DBML/EDMX
	SELECT RowID = CAST(0 AS BIGINT) ,
		   AgentCodeIn = CAST('' AS VARCHAR(14)) ,
		   AgentCode = CAST('' AS NVARCHAR(50)) ,
		   AgentCode_Display = CAST('' AS NVARCHAR(50)) ,
		   AgentCName = CAST('' AS NVARCHAR(100)) ,
		   CompCName = CAST('' AS NVARCHAR(10)) ,
		   CageCName = CAST('' AS NVARCHAR(10)) ,
		   CurDateTime = CAST(GETDATE() AS DATETIME2) ,
		   CheckOutDateTime = CAST(GETDATE() AS DATETIME2) , -- added on 07/01/2020
		   RefNo = CAST('' AS NVARCHAR(50)) ,
		   CustomerRid = CAST(0 AS BIGINT) ,
		   CurrCode = CAST('HKD' AS CHAR(3)) ,
		   MType = CAST('' AS VARCHAR(10)) ,
		   TranType = CAST('' AS VARCHAR(10)) ,
		   Amount = CAST(0 AS NUMERIC(18, 4)) ,
		   AmountHKD = CAST(0 AS NUMERIC(18, 4)) ,
		   Outstanding = CAST(0 AS NUMERIC(18, 4)) ,
		   OutstandingHKD = CAST(0 AS NUMERIC(18, 4)) ,
		   Overdue = CAST(0 AS NUMERIC(18, 4)) ,
		   OverdueHKD = CAST(0 AS NUMERIC(18, 4)) ,
		   CustCName = CAST('' AS NVARCHAR(50)) ,
		   Remark = CAST('' AS NVARCHAR(1000)) ,
		   Penalty = CAST(0 AS NUMERIC(18, 4)) ,
		   PenaltyHKD = CAST(0 AS NUMERIC(18, 4)) ,
		   DayPassed = CAST(0 AS INT) ,
		   LastSettleDate = CAST(GETDATE() AS DATE) ,
		   IsAlmostDue = CAST('N' AS CHAR(1)) ,
		   IsOverdue = CAST('N' AS CHAR(1)) ,
		   BadDebt = CAST('N' AS CHAR(1)) ,
		   FreezeAmt = NUMERIC(18, 6) ,
		   UpdByCName = CAST('' AS NVARCHAR(20)) ,
		   PitTranRealCustCName = CAST('' AS NVARCHAR(1000)), -- add on 05/08/2021 OP#43347 場面實名客人: 此欄名稱改為場面實名
		   RecStatus = CAST('O' AS CHAR(1))
    RETURN;
    */
	CREATE TABLE #sAgent
	(
		wAgentCodeIn VARCHAR(14),
		wLineGrp NVARCHAR(10)
	);
    
    CREATE TABLE #sRtn (
    	RowID					BIGINT,
        AgentCodeIn				VARCHAR(14),
        AgentCode				NVARCHAR(50),
		AgentCode_Display		NVARCHAR(50),
        AgentCName				NVARCHAR(100),
    	CompCName				NVARCHAR(10),
		CageCName				NVARCHAR(10),
    	CurDateTime				DATETIME2, 
		CheckOutDateTime		DATETIME2, -- added on 07/01/2020
        RefNo 					NVARCHAR(50), 
        CustomerRid				BIGINT DEFAULT 0, 
        CurrCode				CHAR(3), 
        MType					VARCHAR(10),
		TranType				VARCHAR(10),
        Amount					NUMERIC(18, 4) DEFAULT 0,
        AmountHKD				NUMERIC(18, 4) DEFAULT 0, 
        Outstanding				NUMERIC(18, 4) DEFAULT 0, 
        OutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
		Overdue					NUMERIC(18, 4) DEFAULT 0, 
        OverdueHKD				NUMERIC(18, 4) DEFAULT 0,
        CustCName				NVARCHAR(50) DEFAULT '',
        Remark					NVARCHAR(1000) DEFAULT '',
        Penalty					NUMERIC(18, 4) DEFAULT 0,
        PenaltyHKD				NUMERIC(18, 4) DEFAULT 0,
        CreditDay				INT	DEFAULT 0,
        DayPassed				INT DEFAULT 0,
        LastSettleDate			DATE,
        IsAlmostDue				CHAR(1) DEFAULT 'N',
        IsOverdue				CHAR(1) DEFAULT 'N',
		BadDebt					CHAR(1) DEFAULT 'N',
		FreezeAmt				NUMERIC(18, 6),
        UpdByCName				NVARCHAR(20) DEFAULT '',
		RecStatus				CHAR(1) DEFAULT 'O'
        --PRIMARY KEY(wMType, RowID)
    );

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

	CREATE TABLE #sAgentFilter
	(
		wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
	);


	-- add on 05/08/2021 OP#43347
	CREATE TABLE #sPitTranRealCustCNames (
		IOURefNo		VARCHAR(20), 
		PitTranRealCustCName	NVARCHAR(1000)
	)

    
    DECLARE @sNow AS DATETIME2;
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
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @sNow);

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

    
    IF @sIncludeDownLine = 'Y' BEGIN;
   
		WITH cteDirectCredit AS (
			SELECT wAgentCodeIn, wAgentLevel FROM RollsMary.dbo.mAgent WHERE wIsDirectCreditAcc = 'Y'
		), cteDirectCreditLevel AS (
		    SELECT 
				al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			FROM 
				RollsMary.dbo.mAgentLevel al 
			INNER JOIN
				cteDirectCredit dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			GROUP BY 
				al.wAgentCodeIn
		)

		INSERT #sAgentFilter (wAgentCodeIn)
		SELECT
			dcal.wAgentCodeIn--, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		FROM
			cteDirectCreditLevel dcal
		INNER JOIN
			RollsMary.dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		WHERE
			al.wExpireYearMth = '' AND al.wLvlAgentCodeIn = @sAgentCodeIn;
    END;
    ELSE BEGIN
    	INSERT INTO #sAgentFilter(wAgentCodeIn) SELECT @sAgentCodeIn;
	END;

	--------------------	
	INSERT INTO #sAgent
	(
	    wAgentCodeIn,
	    wLineGrp
	)
	SELECT 
		fil.wAgentCodeIn,
		a.wLineGrp
	FROM 
		RollsMary.dbo.mAgentIOU miou
	INNER JOIN
		#sAgentFilter fil ON miou.wAgentCodeIn = fil.wAgentCodeIn 
	LEFT JOIN
		RollsMary.dbo.mAgent a ON a.wAgentCodeIn = miou.wAgentCodeIn
	WHERE 
		(miou.wCheckOutDateTime IS NOT NULL)
	--AND
	--	(miou.wOverdue = 'Y' OR (DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
	--				AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(miou.wCreditDay, 0)))
	GROUP BY fil.wAgentCodeIn, a.wLineGrp

	--------------------
    ;WITH cteAllIOUTran AS (
		SELECT 
		eit.RowID,
		eit.wAgentCodeIn,
		eit.wIOUType,
		eit.wCageCodeIn,
		eit.wTranType,
		eit.wCurDateTime,
		eit.wRefNo,
		eit.wCustomerRid,
		--mai.wCurrCode,
		--mai.wAmount,
		--mai.wAmountHKD,
		--mai.wTotSetAmt,
		--mai.wTotSetAmtHKD,
		eit.wCurrCode,
		eit.wAmount,
		eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS wAmountHKD, 
		eit.wTotSetAmt,
		eit.wTotSetAmt * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS wTotSetAmtHKD, 
		eit.wCheckOutDateTime,
		eit.wCreditDay,
		eit.wLastSettleDate,
		eit.wRemark,
		eit.wBadDebt,
		eit.wStatus,
		eit.wAgentCodeInRoll,
		eit.wCompNo 
		FROM RollsMary.dbo.eIOUTran AS eit	
		INNER JOIN #sAgent fil 
		ON CASE WHEN ISNULL(eit.wAgentCodeInRoll,eit.wAgentCodeIn) = '' THEN eit.wAgentCodeIn ELSE ISNULL(eit.wAgentCodeInRoll,eit.wAgentCodeIn) END = fil.wAgentCodeIn
		LEFT JOIN #sCurrRate_IOU scr 
		ON eit.wCurrCode = scr.CurrCode
		--INNER JOIN Rollsmary.dbo.mAgentIOU mai ON mai.wRefNo = eit.wRefNo AND mai.wCageCodeIn = eit.wCageCodeIn AND mai.wCompNo = eit.wCompNo AND mai.wAgentCodeIn = eit.wAgentCodeIn 
		where
		(
			(
				fil.wLineGrp = 'Q'
				AND eit.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
				)
			OR (
				fil.wLineGrp = 'R'
				AND eit.wCompNo != 29
				)
			OR (fil.wLineGrp Not In ('Q','R'))
		)
		UNION ALL
		SELECT
		vit.RowID,
		vit.wAgentCodeIn,
		vit.wIOUType,
		vit.wCageCodeIn,
		vit.wTranType,
		vit.wCurDateTime,
		vit.wRefNo,
		vit.wCustomerRid,
		--mai.wCurrCode,
		--mai.wAmount,
		--mai.wAmountHKD,
		--mai.wTotSetAmt,
		--mai.wTotSetAmtHKD,
		vit.wCurrCode,
		vit.wAmount,
		vit.wAmount * ISNULL(CASE WHEN vit.wRateType = 'D' THEN scr.FxRate ELSE vit.wFxRate END, 1) AS wAmountHKD, 
		vit.wTotSetAmt,
		vit.wTotSetAmt * ISNULL(CASE WHEN vit.wRateType = 'D' THEN scr.FxRate ELSE vit.wFxRate END, 1) AS wTotSetAmtHKD, 
		vit.wCheckOutDateTime,
		vit.wCreditDay,
		vit.wLastSettleDate,
		vit.wRemark,
		vit.wBadDebt,
		vit.wStatus,
		vit.wAgentCodeInRoll,
		vit.wCompNo 
		FROM RollsMary.arch.vwIOUTran AS vit
		INNER JOIN #sAgent fil 
		ON CASE WHEN ISNULL(vit.wAgentCodeInRoll,vit.wAgentCodeIn) = '' THEN vit.wAgentCodeIn ELSE ISNULL(vit.wAgentCodeInRoll,vit.wAgentCodeIn) END = fil.wAgentCodeIn
		LEFT JOIN #sCurrRate_IOU scr 
		ON vit.wCurrCode = scr.CurrCode
		--INNER JOIN Rollsmary.dbo.mAgentIOU mai ON mai.wRefNo = vit.wRefNo AND mai.wCageCodeIn = vit.wCageCodeIn AND mai.wCompNo = vit.wCompNo AND mai.wAgentCodeIn = vit.wAgentCodeIn 
		WHERE
		(
			(
				fil.wLineGrp = 'Q'
				AND vit.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
				)
			OR (
				fil.wLineGrp = 'R'
				AND vit.wCompNo != 29
				)
			OR (fil.wLineGrp Not In ('Q','R'))
		)
    )

	, cteAllSpecialIOUTran AS (
		SELECT 
		esit.RowID,
		esit.wAgentCodeIn,
		esit.wType,
		esit.wTranType,
		esit.wCurDateTime,
		esit.wRefNo,
		esit.wCustomerRid,
		--mai.wCurrCode,
		--mai.wAmount,
		--mai.wAmountHKD,
		--mai.wTotSetAmt,
		--mai.wTotSetAmtHKD,
		esit.wCurrCode,
		esit.wAmount,
		esit.wAmount * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1) AS wAmountHKD, 
		esit.wTotSetAmt,
		esit.wTotSetAmt * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1) AS wTotSetAmtHKD, 
		esit.wCheckOutDateTime,
		esit.wCreditDay,
		esit.wLastSettleDate,
		esit.wRemark,
		esit.wBadDebt,
		esit.wStatus,
		esit.wAgentCodeInRoll,
		esit.wCompNo
		FROM RollsMary.dbo.eSpecialIOUTran AS esit	
		INNER JOIN
    	#sAgent fil ON CASE WHEN ISNULL(esit.wAgentCodeInRoll,esit.wAgentCodeIn) = '' THEN esit.wAgentCodeIn ELSE ISNULL(esit.wAgentCodeInRoll,esit.wAgentCodeIn) END  = fil.wAgentCodeIn
		LEFT JOIN #sCurrRate_IOU scr 
		ON esit.wCurrCode = scr.CurrCode
		--INNER JOIN Rollsmary.dbo.mAgentIOU mai ON mai.wRefNo = esit.wRefNo AND mai.wCageCodeIn = esit.wCageCodeIn AND mai.wCompNo = esit.wCompNo AND mai.wAgentCodeIn = esit.wAgentCodeIn 
		WHERE
        (
			(
				fil.wLineGrp = 'Q'
				AND esit.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
				)
			OR (
				fil.wLineGrp = 'R'
				AND esit.wCompNo != 29
				)
			OR (fil.wLineGrp Not In ('Q','R'))
		)	
		UNION ALL
		SELECT
		vsit.RowID,
		vsit.wAgentCodeIn,
		vsit.wType,
		vsit.wTranType,
		vsit.wCurDateTime,
		vsit.wRefNo,
		vsit.wCustomerRid,
		--mai.wCurrCode,
		--mai.wAmount,
		--mai.wAmountHKD,
		--mai.wTotSetAmt,
		--mai.wTotSetAmtHKD,
		vsit.wCurrCode,
		vsit.wAmount,
		vsit.wAmount * ISNULL(CASE WHEN vsit.wRateType = 'D' THEN scr.FxRate ELSE vsit.wFxRate END, 1) AS wAmountHKD, 
		vsit.wTotSetAmt,
		vsit.wTotSetAmt * ISNULL(CASE WHEN vsit.wRateType = 'D' THEN scr.FxRate ELSE vsit.wFxRate END, 1) AS wTotSetAmtHKD, 
		vsit.wCheckOutDateTime,
		vsit.wCreditDay,
		vsit.wLastSettleDate,
		vsit.wRemark,
		vsit.wBadDebt,
		vsit.wStatus,
		vsit.wAgentCodeInRoll,
		vsit.wCompNo
		FROM RollsMary.arch.vwSpecialIOUTran AS vsit
		INNER JOIN
    	#sAgent fil ON CASE WHEN ISNULL(vsit.wAgentCodeInRoll,vsit.wAgentCodeIn) = '' THEN vsit.wAgentCodeIn ELSE ISNULL(vsit.wAgentCodeInRoll,vsit.wAgentCodeIn) END  = fil.wAgentCodeIn
		LEFT JOIN #sCurrRate_IOU scr 
		ON vsit.wCurrCode = scr.CurrCode
		--INNER JOIN Rollsmary.dbo.mAgentIOU mai ON mai.wRefNo = vsit.wRefNo AND mai.wCageCodeIn = vsit.wCageCodeIn AND mai.wCompNo = vsit.wCompNo AND mai.wAgentCodeIn = vsit.wAgentCodeIn 
		WHERE
        (
			(
				fil.wLineGrp = 'Q'
				AND vsit.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
				)
			OR (
				fil.wLineGrp = 'R'
				AND vsit.wCompNo != 29
				)
			OR (fil.wLineGrp Not In ('Q','R'))
		)	
	
	)
    INSERT INTO
    	#sRtn(
        	RowID, AgentCodeIn, CompCName, CageCName, MType, TranType, CurDateTime, CheckOutDateTime, -- added on 07/01/2020
			RefNo, CustomerRid, CurrCode, Amount, AmountHKD, Outstanding, 
    	    OutstandingHKD, Overdue, OverdueHKD, CreditDay, DayPassed, 
			LastSettleDate, Remark, IsAlmostDue, IsOverdue, BadDebt,RecStatus
        )

    -- IOU    
    SELECT
    	iou.RowID, iou.wAgentCodeIn, c.wCName, cg.wCName,
    	wMType = CASE iou.wIOUType WHEN 'CH' THEN 'CH' ELSE 'IOU' END, iou.wTranType,
    	iou.wCurDateTime,
		iou.wCheckOutDateTime, -- added on 07/01/2020
		iou.wRefNo, iou.wCustomerRid, iou.wCurrCode, 
		wAmount = iou.wAmount,
		wAmountHKD = iou.wAmountHKD,
		 
		wOutstanding = (iou.wAmount - iou.wTotSetAmt), 		
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),
        
		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, wCheckOutDateTime) < @sNow THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, wCheckOutDateTime) < @sNow THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,

        iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, iou.wCurDateTime, @sNow) + 1,
        iou.wLastSettleDate, iou.wRemark,
        --wIsAlmostDue = CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(wCreditDay, 0), iou.wCheckOutDateTime), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
		wIsAlmostDue = CASE WHEN (DATEDIFF(DAY, iou.wCheckOutDateTime, CAST(@sNow AS DATE)) + 1 >= ISNULL(iou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, iou.wCheckOutDateTime, CAST(@sNow AS DATE)) + 1 <= ISNULL(iou.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay -1, wCheckOutDateTime) < @sNow THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		iou.wStatus
    FROM
    	cteAllIOUTran iou
    --INNER JOIN
    --	#sAgent fil ON CASE WHEN ISNULL(iou.wAgentCodeInRoll,iou.wAgentCodeIn) = '' THEN iou.wAgentCodeIn ELSE ISNULL(iou.wAgentCodeInRoll,iou.wAgentCodeIn) END = fil.wAgentCodeIn
    LEFT JOIN
    	RollsMary.dbo.mCompany c ON iou.wCompNo = c.wCompNo
	LEFT JOIN 
		RollsMary.dbo.mCage cg ON iou.wCageCodeIn = cg.wCageCodeIn
    WHERE
    	iou.wTranType IN ('SO','IO','CIO','PO') 
	--AND (
	--		(
	--			fil.wLineGrp = 'Q'
	--			AND iou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
	--			)
	--		OR (
	--			fil.wLineGrp = 'R'
	--			AND iou.wCompNo != 29
	--			)
	--		OR (fil.wLineGrp Not In ('Q','R'))
	--	)	
    --AND
    --	iou.wStatus = 'O'
    UNION
    -- Operate / Foreign IOU
    SELECT
    	iou.RowID, iou.wAgentCodeIn, c.wCName, c.wCName AS wCageCName,
    	wMType = CONCAT(iou.wType,'IOU'),iou.wTranType,
    	iou.wCurDateTime, 
		iou.wCheckOutDateTime, -- added on 07/01/2020
		iou.wRefNo, iou.wCustomerRid, iou.wCurrCode, 
		wAmount = iou.wAmount,
		wAmountHKD = iou.wAmountHKD,
		wOutstanding = 
		(iou.wAmount - iou.wTotSetAmt), 
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),


		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(wCheckOutDateTime,wCurDateTime)) < @sNow AND wCheckOutDateTime IS NOT NULL THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(wCheckOutDateTime,wCurDateTime)) < @sNow AND wCheckOutDateTime IS NOT NULL THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,

        iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), @sNow) + 1,
        iou.wLastSettleDate, iou.wRemark,
        --wIsAlmostDue = CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(wCreditDay, 0), iou.wCheckOutDateTime), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
		wIsAlmostDue = CASE WHEN (DATEDIFF(DAY, ISNULL(wCheckOutDateTime,wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(iou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, ISNULL(wCheckOutDateTime,wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(iou.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(wCheckOutDateTime,wCurDateTime)) < @sNow AND wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		iou.wStatus
    FROM
    	cteAllSpecialIOUTran iou
    --INNER JOIN
    --	#sAgent fil ON CASE WHEN ISNULL(iou.wAgentCodeInRoll,iou.wAgentCodeIn) = '' THEN iou.wAgentCodeIn ELSE ISNULL(iou.wAgentCodeInRoll,iou.wAgentCodeIn) END  = fil.wAgentCodeIn
    LEFT JOIN
    	RollsMary.dbo.mCompany c ON iou.wCompNo = c.wCompNo
	LEFT JOIN
		RollsMary.dbo.mCage cg ON cg.wCageCodeIn = cg.wCageCodeIn
    WHERE
    	iou.wTranType IN ('SO','IO','CIO') 
    --AND
    --	iou.wStatus = 'O'
    AND
    	iou.wCheckOutDateTime IS NOT NULL
	--AND (
	--		(
	--			fil.wLineGrp = 'Q'
	--			AND iou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME)
	--			)
	--		OR (
	--			fil.wLineGrp = 'R'
	--			AND iou.wCompNo != 29
	--			)
	--		OR (fil.wLineGrp Not In ('Q','R'))
	--	)	       
	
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
	INNER JOIN #sAgentFilter fil 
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
	INNER JOIN #sAgentFilter fil 
		ON esit.wAgentCodeIn = fil.wAgentCodeIn
	WHERE 
	RIGHT(esit.wTranType, 1) = 'O'


	-- Special add empty row to join empty refno in eIOUPenalty ---------------------------------
	;WITH cteAllIOUPenalty AS 
	(
	   SELECT 
	   eip.RowID,
	   eip.wAgentCodeIn,
	   eip.wCurrCode,
	   eip.wRefNo,
	   eip.wCompNo,
	   eip.wCageCodeIn,
	   eip.wCurPenalty,
	   eip.wTotSettleAmt,
	   eip.wCurPenaltyHKD,
	   eip.wTotSettleAmtHKD,
	   eip.wActionType,
	   eip.wDisable_Current,
	   eip.wDisable_Permanent,
	   eip.wStatus  
	   FROM RollsMary.dbo.eIOUPenalty AS eip WITH (nolock)
	   INNER JOIN
			#sAgentFilter fil
		ON
			eip.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN #sRtn rt
		ON rt.AgentCodeIn = eip.wAgentCodeIn
		AND rt.RefNo = eip.wRefNo
		WHERE eip.wActionType = '' AND eip.wDisable_Current <> 1 AND eip.wDisable_Permanent <> 1 AND eip.wStatus = 'O' 
		-- 兩種情況,1.冇REFNO,2.張單還哂
		AND (ISNULL(eip.wRefNo,'') = '' OR ISNULL(rt.RefNo,'') = '')

     ),
	cteEmptyRefNo AS (
		SELECT 
		ip.wAgentCodeIn,ip.wCurrCode,ip.wRefNo,ip.wCompNo, ip.wCageCodeIn,
		wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
		wIOUPenaltyHKD = CASE WHEN ip.wRefNo IS NULL THEN  SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0)) ELSE SUM((ISNULL(ip.wCurPenalty,0) - ISNULL(ip.wTotSettleAmt,0)) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.FxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.FxRate)) END)  END	
		FROM cteAllIOUPenalty ip
		LEFT JOIN #sTempIOU iou -- add on 08/09/2020
			ON 
			iou.wRefNo = ip.wRefNo
		LEFT JOIN #sCurrRate curr
			ON curr.CurrCode = 'HKD'
			AND curr.ToCurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate currSrc
			ON currSrc.CurrCode = 'HKD'
			AND currSrc.ToCurrCode = iou.wSourceCurrCode
		GROUP BY ip.wAgentCodeIn,ip.wCurrCode,ip.wRefNo,ip.wCompNo, ip.wCageCodeIn
	)

	INSERT INTO #sRtn ( RowID ,
	                    AgentCodeIn ,
	                    AgentCode ,
	                    AgentCode_Display ,
	                    AgentCName ,
	                    CompCName ,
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
	                    Overdue ,
	                    OverdueHKD ,
	                    CustCName ,
	                    Remark ,
	                    Penalty ,
	                    PenaltyHKD ,
	                    CreditDay ,
	                    DayPassed ,
	                    LastSettleDate ,
	                    IsAlmostDue ,
	                    IsOverdue ,
	                    BadDebt ,
						FreezeAmt,
	                    UpdByCName ,
	                    RecStatus )
	SELECT 0,ern.wAgentCodeIn,ag.wAgentCode,ag.wAgentCode_Display
	,wAgentCName = ag.wCName,wCompCName = mc.wCName, wCageCName = cg.wCName, NULL, NULL, -- added on 07/01/2020
	ern.wRefNo, 0, ern.wCurrCode
	,'','',0,0,0,0
	,0,0,'','',ern.wIOUPenalty,ern.wIOUPenaltyHKD,0
	,0,NULL,'N','Y','N',0,NULL,'O'
	FROM cteEmptyRefNo ern 
	INNER JOIN RollsMary.dbo.mAgent ag 
	ON ern.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany mc 
	ON ern.wCompNo = mc.wCompNo
	INNER JOIN RollsMary.dbo.mCage cg
	ON cg.wCageCodeIn = ern.wCageCodeIn 
	------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------

	

	-- Penalty
    ;WITH cteAllIOUPenalty AS 
	(
	   SELECT
	   eip.RowID,
	   eip.wRefNo,
	   eip.wCurPenalty,
	   eip.wTotSettleAmt,
	   eip.wCurPenaltyHKD,
	   eip.wTotSettleAmtHKD,
	   eip.wAgentCodeIn,
	   eip.wActionType,
	   eip.wDisable_Current,
	   eip.wDisable_Permanent,
	   eip.wStatus
	   FROM RollsMary.dbo.eIOUPenalty AS eip WITH (nolock)
	   INNER JOIN
			#sAgentFilter fil
		ON
			eip.wAgentCodeIn = fil.wAgentCodeIn
		WHERE 
        	eip.wActionType = '' AND eip.wDisable_Current <> 1 AND eip.wDisable_Permanent <> 1 AND eip.wStatus = 'O'

     ),
	cteIOUPenalty AS (
		SELECT 
        	ip.wRefNo,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM((ISNULL(ip.wCurPenalty,0) - ISNULL(ip.wTotSettleAmt,0)) * CASE WHEN ISNULL(iou.wRateType,'D') = 'D' THEN (1 / curr.FxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.FxRate)) END) -- updated on 08/09/2020 (reference [spq].[GetAgentSummary_AmountByCurrCode])
		FROM 
        	cteAllIOUPenalty ip
		LEFT JOIN #sTempIOU iou -- add on 08/09/2020
			ON 
			iou.wRefNo = ip.wRefNo
		LEFT JOIN #sCurrRate curr
			ON curr.CurrCode = 'HKD'
			AND curr.ToCurrCode = iou.wCurrCode
		LEFT JOIN #sCurrRate currSrc
			ON currSrc.CurrCode = 'HKD'
			AND currSrc.ToCurrCode = iou.wSourceCurrCode
        GROUP BY
        	ip.wRefNo
    )

	UPDATE
    	rtn
    SET
    	CustCName = ISNULL(c.wCustCName, ''),
        Penalty = ISNULL(wIOUPenalty, 0),
        PenaltyHKD = ISNULL(wIOUPenaltyHKD, 0),
        AgentCode = a.wAgentCode,
		AgentCode_Display = a.wAgentCode_Display,
        AgentCName = a.wCName
    FROM
    	#sRtn rtn
    LEFT JOIN
    	RollsMary.dbo.mAgent a ON rtn.AgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	RollsMary.dbo.mCustomer c ON rtn.CustomerRID = c.RowID
    LEFT JOIN
    	cteIOUPenalty ioup ON rtn.RefNo = ioup.wRefNo
	WHERE rtn.RowID != 0

	;WITH cteCapitalTranFreezeDtl AS (
			SELECT 
				sr.RefNo,
				ectfd.wCurrCode, 
				ectfd.wFreezeAmt, 
				ectfd.wSettleAmt, 
				ectfd.wAgentCodeIn 
			FROM RollsMary.dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			INNER JOIN #sRtn sr ON sr.AgentCodeIn = ectfd.wIOUAgentCodeIn
			AND  sr.RefNo = ectfd.wIOURefNo
			AND ectfd.wCurrCode = sr.CurrCode
			WHERE (ectfd.wFreezeAmt - ectfd.wSettleAmt) > 0
			UNION ALL
			SELECT 
				sr.RefNo,
				vctfd.wCurrCode, 
				vctfd.wFreezeAmt, 
				vctfd.wSettleAmt, 
				vctfd.wAgentCodeIn 
			FROM RollsMary.arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
			INNER JOIN #sRtn sr ON sr.AgentCodeIn = vctfd.wIOUAgentCodeIn
			AND  sr.RefNo = vctfd.wIOURefNo
			AND vctfd.wCurrCode = sr.CurrCode
			WHERE (vctfd.wFreezeAmt - vctfd.wSettleAmt) > 0
		), cteFreeZeData AS (
			SELECT 		
			crf.Refno,
			ISNULL(crf.wCurrCode, '') AS CurrCode,
			ISNULL((crf.wFreezeAmt - crf.wSettleAmt), 0)  AS FreezeAmt
			FROM cteCapitalTranFreezeDtl crf

		)
		--upadte 凍結數
	UPDATE
    	rtn
    SET
    	FreezeAmt = ISNULL(cfd.FreezeAmt, 0)
    FROM
    	#sRtn rtn
    LEFT JOIN
    	cteFreeZeData cfd 
		ON cfd.RefNo = rtn.RefNo
	WHERE rtn.RowID != 0;

	DELETE FROM #sRtn
	WHERE RecStatus = 'C' AND PenaltyHKD = 0


	-- add on 05/08/2021 OP#43347
	;WITH cteRefNo AS (
		SELECT
		sr.RefNo
		FROM #sRtn AS sr 
		WHERE PenaltyHKD > 0  
	), ctePitTranRealCustNameRaw AS (
		SELECT DISTINCT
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
    	SELECT 
		RowID,
        AgentCodeIn,
        AgentCode,
        AgentCode_Display,
        AgentCName,
        CompCName,
        CageCName,
        CurDateTime,
        CheckOutDateTime,
        RefNo,
        CustomerRid,
        CurrCode,
        MType,
        TranType,
        Amount,
        AmountHKD,
        Outstanding,
        OutstandingHKD,
        Overdue,
        OverdueHKD,
        CustCName,
        Remark,
        Penalty,
        PenaltyHKD,
        CreditDay,
        DayPassed,
        LastSettleDate,
        IsAlmostDue,
        IsOverdue,
        BadDebt,
        FreezeAmt,
        UpdByCName,
		ISNULL(PitTranRealCustCName, N'') AS PitTranRealCustCName, -- add on 05/08/2021 OP#43347
        RecStatus		
		FROM #sRtn sr
		LEFT JOIN #sPitTranRealCustCNames AS sptrccn -- add on 05/08/2021 OP#43347
			ON sptrccn.IOURefNo = sr.RefNo
        WHERE
        	PenaltyHKD > 0
    ), cteCount AS (
    	SELECT RecordCount = COUNT(*) FROM cteResult
    )
    
    SELECT cteResult.RowID ,
           cteResult.AgentCodeIn ,
           cteResult.AgentCode ,
           cteResult.AgentCode_Display ,
           cteResult.AgentCName ,
           cteResult.CompCName ,
           cteResult.CageCName ,
           cteResult.CurDateTime ,
		   cteResult.CheckOutDateTime , -- added on 07/01/2020
           cteResult.RefNo ,
           cteResult.CustomerRid ,
           cteResult.CurrCode ,
           cteResult.MType ,
           cteResult.TranType ,
           cteResult.Amount ,
           cteResult.AmountHKD ,
           cteResult.Outstanding ,
           cteResult.OutstandingHKD ,
           cteResult.Overdue ,
           cteResult.OverdueHKD ,
           cteResult.CustCName ,
           ISNULL(cteResult.Remark, N'') AS Remark,
           cteResult.Penalty ,
           cteResult.PenaltyHKD ,
           cteResult.CreditDay ,
           cteResult.DayPassed ,
           cteResult.LastSettleDate ,
           cteResult.IsAlmostDue ,
           cteResult.IsOverdue ,
           ISNULL(cteResult.BadDebt, 'N') AS BadDebt ,
		   cteResult.FreezeAmt,
           cteResult.UpdByCName,
		   cteResult.PitTranRealCustCName, -- add on 05/08/2021 OP#43347
           cteResult.RecStatus,
           cteCount.RecordCount 
	FROM cteResult, cteCount
    ORDER BY
    	CurDateTime DESC
	OFFSET @sPageSize * (@sPageNum - 1) ROWS 
	FETCH NEXT @sPageSize ROWS ONLY;


	
	IF OBJECT_ID('tempdb..#sAgent') IS NOT NULL
		DROP TABLE #sAgent;
	IF OBJECT_ID('tempdb..#sAgentFilter') IS NOT NULL
		DROP TABLE #sAgentFilter;
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn;
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU;
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate;
	IF OBJECT_ID('tempdb..#sTempIOU') IS NOT NULL
		DROP TABLE #sTempIOU;
	-- add on 05/08/2021 OP#43347
	IF OBJECT_ID('tempdb..#sPitTranRealCustCNames') IS NOT NULL
		DROP TABLE #sPitTranRealCustCNames;
END;



GO
