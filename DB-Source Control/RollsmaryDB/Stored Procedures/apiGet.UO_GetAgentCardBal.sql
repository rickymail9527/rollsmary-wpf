SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetAgentCardBal] (
    /*
		API>UO	1.4   Get Agent Card Balance (戶口結餘)		
				-- Global Chip Balance
		
	*/

    --  exec apiGet.UO_GetAgentCardBal '1000010180', '201612'


    @pAgentCodeIn VARCHAR(14), -- AgentCodeIn		
    @pYearMth	   VARCHAR(6) = ''
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sStoreCashChipBal NUMERIC(18, 4);
    DECLARE @sCompShiftDate DATETIME;
    DECLARE @sMainCompNo INT;

    IF ISNULL(@pYearMth, '') = ''
    BEGIN

	   SELECT @sMainCompNo = dbo.fnGetMainCompNo(NULL, '');
	   SELECT TOP 1 @sCompShiftDate = wDate FROM dbo.eCompShift WITH (NOLOCK) WHERE wCompNo = @sMainCompNo ORDER BY wDate DESC;

	   -- Get Related Year + Month
	   SELECT @pYearMth = wYear + wMonth
	   FROM dbo.mSettlePeriod WITH (NOLOCK)
	   WHERE wCompNo = @sMainCompNo
		    AND @sCompShiftDate
		    BETWEEN wStartDate AND wEndDate;
    END;
    --select @pYearMth
    --declare @sHoldChipBal numeric(18,4)

    DECLARE @sRtnList AS TABLE (wStoreCashChipBal NUMERIC(18, 4) NOT NULL DEFAULT (0));
    --dbml

    --Select * from @sRtnList 
    --return 


    IF NOT EXISTS (SELECT wAgentCodeIn FROM mAgentBal WITH (NOLOCK) WHERE wAgentCodeIn = @pAgentCodeIn)
    BEGIN
	   SELECT * FROM @sRtnList;
	   RETURN;
    END;
    /*
	;with cteBalance as (
		SELECT 	wAgentCodeIn, 
        	wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1))
			--, 
            --wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)) 
		FROM 
        	mAgentBal ab WITH (NOLOCK)
        LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ab.wCurrCode = cp.wCurr 
		INNER JOIN 
			dbo.mCompany mc WITH (NOLOCK) ON ab.wCompNo = mc.wCompNo 
        WHERE 
        	wAgentCodeIn = @pAgentCodeIn 
		GROUP BY 
        	wAgentCodeIn
	)
	Select @sStoreCashChipBal =wStoreCashChip
			-- ,
			--@sHoldChipBal =wHoldChipAmt 
	from cteBalance 
	*/

    WITH cteCurrList AS
    (
	   SELECT wCurrCode AS wCurr, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', '', '')
    )
    SELECT @sStoreCashChipBal = SUM(wCashChip * cu.wFxRate * (CASE WHEN e.wTranType = 'CS' THEN 1 ELSE -1 END))
    FROM dbo.eChipTran e WITH (NOLOCK)
    INNER JOIN dbo.mSettlePeriod m ON m.wPeriodCodeIn = e.wPeriodCodeIn
    INNER JOIN cteCurrList cu ON cu.wCurr = e.wCurrCode
    WHERE wAgentCodeIn = @pAgentCodeIn
		AND e.wType IN ('B')
		AND m.wYear + m.wMonth <= @pYearMth;

    SELECT ROUND(ISNULL(@sStoreCashChipBal, 0), 0) AS wStoreCashChipBal;
    --,
    --isnull(@sHoldChipBal,0) as wHoldChipBal



    RETURN;


END;
GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentCardBal] TO [ITUserSU]
GO
