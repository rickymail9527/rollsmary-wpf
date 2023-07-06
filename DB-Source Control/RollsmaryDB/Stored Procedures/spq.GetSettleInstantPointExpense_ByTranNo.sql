SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantPointExpense_ByTranNo]
(
    --- For 即出 Preview (Expense, BF Drink)
    /*		
		exec spq.GetSettleInstantPointExpense_ByTranNo '202106','1000031235', '',''		
	*/
    @pYearMth VARCHAR(6),
    @pAgentCodeIn VARCHAR(14),
    @pRollTranNo VARCHAR(14) = '',
    @pLineGrp NVARCHAR(10) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sMthEnd_ReadyPeriod VARCHAR(6);
    SET @pLineGrp = ISNULL(@pLineGrp, '');
    SET @sMthEnd_ReadyPeriod = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'MTHEND_READYPERIOD' + (CASE WHEN @pLineGrp = '' THEN '' ELSE '_' + @pLineGrp END) AND wLocationGrp = 'ALL'), @pYearMth);

    /*
	 DECLARE @sRtnLst TABLE
    (    	
		wAgentCodeIn		varchar(14),
		wLocation			varchar(50),
		wCurrCode			varchar(3),
		wRolling			numeric(18, 4),
		wBFDrink			numeric(18, 4),
		wBFDrink_Share		numeric(18, 4),
		wBFDrink_NonShare	numeric(18, 4),
		wBFExp				numeric(18, 4),
		wBFExp_Share		numeric(18, 4),
		wBFExp_NonShare		numeric(18, 4),
		wBFExpCard_Share	numeric(18, 4),
		wBFExpCard_NonShare	numeric(18, 4),
		wCurExp				numeric(18, 4),	
		wCurExp_Share		numeric(18, 4),	
		wCurExp_NonShare	numeric(18, 4),
		wCurExpCard_Share	numeric(18, 4),
		wCurExpCard_NonShare numeric(18, 4),
		wLocationName		nvarchar(50)
	);
	SELECT * FROM @sRtnLst
	RETURN
	--*/

    CREATE TABLE #sRtnList
    (
        wAgentCodeIn VARCHAR(14),
        wLocation VARCHAR(50),
        wCurrCode VARCHAR(3),
        wRolling NUMERIC(18, 4),
        wBFDrink NUMERIC(18, 4),
        wBFDrink_Share NUMERIC(18, 4),
        wBFDrink_NonShare NUMERIC(18, 4),
        wBFExp NUMERIC(18, 4),
        wBFExp_Share NUMERIC(18, 4),
        wBFExp_NonShare NUMERIC(18, 4),
        wBFExpCard_Share NUMERIC(18, 4),
        wBFExpCard_NonShare NUMERIC(18, 4),
        wCurExp NUMERIC(18, 4),
        wCurExp_Share NUMERIC(18, 4),
        wCurExp_NonShare NUMERIC(18, 4),
        wCurExpCard_Share NUMERIC(18, 4),
        wCurExpCard_NonShare NUMERIC(18, 4)
    );


    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @sYear VARCHAR(4);
    DECLARE @sMonth VARCHAR(2);

    SELECT @sYear = LEFT(@pYearMth, 4);
    SELECT @sMonth = RIGHT(@pYearMth, 2);

    --DECLARE @sUseArch VARCHAR(1)
    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

    DECLARE @sTable VARCHAR(50),
            @sDateTime VARCHAR(20),
            @sUseArchRollTran VARCHAR(1);

    SET @sTable = 'eRollTran';
    SET @sDateTime = CONCAT(@pYearMth, '01');
    EXEC spq.GetUseArch @pTable = @sTable,                    -- varchar(50)
                        @pDateTime = @sDateTime,              -- varchar(20)
                        @pUseArch = @sUseArchRollTran OUTPUT; --varchar(1)

    ;WITH cteTran AS 
	(
		SELECT 
			e.wAgentCodeIn,
            e.wCompNo,
            e.wCurrCode,
            SUM(e.wInAmt - e.wTotSetAmt) AS wBal,
            e.wExpirePeriod,
            'DRINK' AS wItemGrp,
            0 AS wExp,
            0 AS wExp_Card
        FROM dbo.eBFTran e WITH (NOLOCK)
        INNER JOIN dbo.mSettlePeriod m
			ON m.wPeriodCodeIn = e.wPeriodCodeIn
        WHERE 
			e.wAgentCodeIn = @pAgentCodeIn
            AND e.wOutAmt = 0
            AND e.wStatus = 'O'
            AND ISNULL(e.wExpirePeriod, '') <> ''
            AND e.wExpirePeriod >= @pYearMth
            AND wItemGrp = 'DRINK'
            AND (
                  m.wYear < @sYear
                  OR (m.wYear = @sYear AND m.wMonth <= @sMonth))
            AND (
                  ISNULL(e.wSettleTranNo, '') = ''
                  OR (ISNULL(e.wSettleTranNo, '') != '' AND m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
        GROUP BY 
			e.wAgentCodeIn,
            e.wCompNo,
            e.wCurrCode,
            e.wExpirePeriod

        UNION ALL

        SELECT 
			e.wAgentCodeIn,
            e.wCompNo,
            e.wCurrCode,
            SUM(e.wInAmt - e.wTotSetAmt) AS wBal,
            e.wExpirePeriod,
            'BFEXP' AS wItemGrp,
            SUM((CASE WHEN ISNULL(e.wExpGroup, '') != 'UO' THEN e.wInAmt - e.wTotSetAmt ELSE 0 END)) AS wExp,
            SUM((CASE WHEN ISNULL(e.wExpGroup, '') = 'UO' THEN e.wInAmt - e.wTotSetAmt ELSE 0 END)) AS wExp_Card
        FROM dbo.eBFTran e WITH (NOLOCK)
        INNER JOIN dbo.mSettlePeriod m
            ON m.wPeriodCodeIn = e.wPeriodCodeIn
        WHERE 
			e.wAgentCodeIn = @pAgentCodeIn
            AND e.wStatus = 'O'
            AND (e.wInAmt - e.wTotSetAmt) <> 0
            AND wItemGrp = 'BFEXP'
            AND (
                m.wYear < @sYear
                OR (m.wYear = @sYear AND m.wMonth <= @sMonth))
            AND (
                ISNULL(e.wSettleTranNo, '') = ''
                OR (ISNULL(e.wSettleTranNo, '') != '' AND m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
        GROUP BY 
			e.wAgentCodeIn,
            e.wCompNo,
            e.wCurrCode,
            e.wExpirePeriod

        UNION ALL

        SELECT 
			e.wAgentCodeIn,
            e.wCompNo,
            e.wCurCode AS wCurrCode,
            e.wAmount AS wBal,
            '' AS wExpirePeriod,
            'EXPENSE' AS wItemGrp,
            (CASE WHEN e.wExpGroup != 'UO' THEN e.wAmount ELSE 0 END) AS wExp,
            (CASE WHEN e.wExpGroup = 'UO' AND e.wExpType = 'E' THEN e.wAmount ELSE 0 END) AS wExp_Card
        FROM dbo.eExpTran e WITH (NOLOCK)
        INNER JOIN dbo.mSettlePeriod m
            ON m.wPeriodCodeIn = e.wPeriodCodeIn
        WHERE 
			m.wYear = @sYear
            AND m.wMonth = @sMonth
            AND e.wAgentCodeIn = @pAgentCodeIn

        UNION ALL

        SELECT 
			e.wAgentCodeIn,
            e.wCompNo,
            e.wCurrCode,
            SUM(r.wRollRatio * e.wFxRateChip) AS wBal,
            '' AS wExpirePeriod,
            'ROLLING' AS wItemGrp,
            0 AS wExp,
            0 AS wExp_Card
        FROM dbo.eRollTranDtl e WITH (NOLOCK)
		INNER JOIN dbo.eRollTran ert
			ON ert.wTranNo = e.wTranNo
        INNER JOIN dbo.eRollTranDtlRatio r WITH (NOLOCK)
            ON r.wReferRID = e.RowID
        WHERE 
			e.wAgentCodeIn = @pAgentCodeIn
            AND e.wTranNo = @pRollTranNo
            AND ert.wIsCheckOutSettle = 'Y'
			AND ert.wStatus = 'C'
			AND ISNULL(ert.wProgramCentreRID, 0) = 0
        GROUP BY 
			e.wAgentCodeIn,
            e.wCompNo,
            e.wCurrCode)
    INSERT INTO #sRtnList
    (
        wAgentCodeIn,
        wLocation,
        wCurrCode,
        wRolling,
        wBFDrink,
        wBFDrink_Share,
        wBFDrink_NonShare,
        wBFExp,
        wBFExp_Share,
        wBFExp_NonShare,
        wBFExpCard_Share,
        wBFExpCard_NonShare,
        wCurExp,
        wCurExp_Share,
        wCurExp_NonShare,
        wCurExpCard_Share,
        wCurExpCard_NonShare
    )
    SELECT 
		e.wAgentCodeIn,
        (CASE WHEN c.wLocation = 'manila' THEN 'philippines' ELSE c.wLocation END) AS wLocation,
        e.wCurrCode,
        SUM(CASE WHEN e.wItemGrp = 'ROLLING' THEN e.wBal ELSE 0 END) AS wRolling,
        SUM(CASE WHEN e.wItemGrp = 'DRINK' THEN e.wBal ELSE 0 END) AS wBFDrink,
        SUM(CASE WHEN e.wItemGrp = 'DRINK' AND c.wDrinkGrp = 0 THEN e.wBal ELSE 0 END) AS wBFDrink_Share,
        SUM(CASE WHEN e.wItemGrp = 'DRINK' AND c.wDrinkGrp = 1 THEN e.wBal ELSE 0 END) AS wBFDrink_NonShare,
        SUM(CASE WHEN e.wItemGrp = 'BFEXP' THEN e.wBal ELSE 0 END) AS wBFExp,
        SUM(CASE WHEN e.wItemGrp = 'BFEXP' AND c.wDrinkGrp = 0 THEN e.wExp ELSE 0 END ) AS wBFExp_Share,
        SUM(CASE WHEN e.wItemGrp = 'BFEXP' AND c.wDrinkGrp = 1 THEN e.wExp ELSE 0 END) AS wBFExp_NonShare,
        SUM(CASE WHEN e.wItemGrp = 'BFEXP' AND c.wDrinkGrp = 0 THEN e.wExp_Card ELSE 0 END) AS wBFExpCard_Share,
        SUM(CASE WHEN e.wItemGrp = 'BFEXP' AND c.wDrinkGrp = 1 THEN e.wExp_Card ELSE 0 END) AS wBFExpCard_NonShare,
        SUM(CASE WHEN e.wItemGrp = 'EXPENSE' THEN e.wBal ELSE 0 END) AS wBFExp,
        SUM(CASE WHEN e.wItemGrp = 'EXPENSE' AND c.wDrinkGrp = 0 THEN e.wExp ELSE 0 END) AS wCurExp_Share,
        SUM(CASE WHEN e.wItemGrp = 'EXPENSE' AND c.wDrinkGrp = 1 THEN e.wExp ELSE 0 END) AS wCurExp_NonShare,
        SUM(CASE WHEN e.wItemGrp = 'EXPENSE' AND c.wDrinkGrp = 0 THEN e.wExp_Card ELSE 0 END) AS wCurExpCard_Share,
        SUM(CASE WHEN e.wItemGrp = 'EXPENSE' AND c.wDrinkGrp = 1 THEN e.wExp_Card ELSE 0 END) AS wCurExpCard_NonShare
    FROM cteTran e
    INNER JOIN dbo.mCompany c
        ON c.wCompNo = e.wCompNo
    GROUP BY 
		e.wAgentCodeIn,
        (CASE WHEN c.wLocation = 'manila' THEN 'philippines' ELSE c.wLocation END),
        e.wCurrCode;

    SELECT 
		e.*,
        l.wTitle AS wLocationName
    FROM #sRtnList e
    LEFT JOIN dbo.mLookUp l
        ON l.wCode = e.wLocation
        AND l.wType = 'COUNTRY'
    ORDER BY 
		e.wAgentCodeIn,
        e.wLocation,
        e.wCurrCode;


    IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
        DROP TABLE #RtnList;
END;
GO
