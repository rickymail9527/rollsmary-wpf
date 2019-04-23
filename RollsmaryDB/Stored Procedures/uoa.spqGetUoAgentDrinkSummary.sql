SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoAgentDrinkSummary]
(
	-- A15 upper part
	/*
		exec uoa.spqGetUoAgentDrinkSummary '1000010180', '201302', 0
		exec uoa.spqGetUoAgentDrinkSummary '1000010180', '201302', 1
	*/
    @pAgentCodeIn varchar(14),
    @pYearMth varchar(6),
    @sDrinkGrp		SMALLINT = 0, -- [0: Common, 1: Wynn]
	@pCurrCode varchar(3),
	@pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
	CREATE TABLE #sCommDrink
    (	
		wCompNo INT,    	
    	wAgentCode NVARCHAR(20),
		wAgentCodeIn varchar(14),
    	wComm NUMERIC(18,4) DEFAULT 0,
    	wBFDrinkShare NUMERIC(18,4) DEFAULT 0,
    	wBFDrinkNonShare NUMERIC(18,4) DEFAULT 0,
    	wDrinkShare NUMERIC(18,4) DEFAULT 0,
    	wDrinkNonShare NUMERIC(18,4) DEFAULT 0,
    	wExpense NUMERIC(18,4) DEFAULT 0,
    	wExpenseC NUMERIC(18,4) DEFAULT 0
    );
/*    
    -- For EDMX

    SELECT
    	CAST(0 AS NUMERIC(18,4)) AS wBFDrink,
        CAST(0 AS NUMERIC(18,4)) AS wDrink,
        CAST(0 AS NUMERIC(18,4)) AS wExpense,
        CAST(0 AS NUMERIC(18,4)) AS wExpenseC
    RETURN;
    --------------------------------------------------------
*/    
    DECLARE @sAgentCode nvarchar(20) ,
			@sType NVARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	INSERT INTO #sCommDrink EXEC spqGetAgentCommDrink 0, @pYearMth, @pAgentCodeIn, @pAgentCodeIn, 'Y', 'Y', 'Y', '', @pLocationGrp, @pCurrCode;

	;WITH cteBFExp AS (
	    SELECT
			tmp.wCompNo, tmp.wAgentCodeIn, SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
		FROM 
    		mSettlePeriod s 
		INNER JOIN
    		eBFTran tmp on tmp.wPeriodCodeIn_Process=s.wPeriodCodeIn
		WHERE
			wAgentCodeIn = @pAgentCodeIn And wItemGrp = 'BFEXP'
		AND 
    		s.wYear + s.wMonth <= @pYearMth
		AND 
    		NOT (tmp.wActionType = 'ADJ' And tmp.wSettleTranNo <>'' And s.wYear + s.wMonth = @pYearMth) 
		GROUP BY
			tmp.wCompNo, tmp.wAgentCOdeIn
	)
    
----	SELECT * FROM cteBFExp
----    RETURN
--    select * from #sCommDrink a, mcompany c where a.wcompno=c.wcompno and c.wDrinkGrp = 0 and c.wstatus='a'
--    return
    
    SELECT
    	--(SUM(ISNULL(cd.wBFDrinkShare,0) + ISNULL(cd.wBFDrinkNonShare,0)) - SUM(ISNULL(exp.wBFExpAmount,0))) AS wBFDrink,
		SUM(ISNULL(cd.wBFDrinkShare,0) + ISNULL(cd.wBFDrinkNonShare,0)) AS wBFDrink,
        SUM(ISNULL(cd.wDrinkShare,0) + ISNULL(cd.wDrinkNonShare,0)) AS wDrink,
        Round(SUM(ISNULL(cd.wExpense,0)),0) AS wExpense,
        Round(SUM(ISNULL(cd.wExpenseC,0)),0) AS wExpenseC
    FROM
    	#sCommDrink cd
    LEFT JOIN
    	cteBFExp exp ON cd.wCompNo = exp.wCompNo
    INNER JOIN
    	mCompany c ON c.wCompNo = cd.wCompNo
    WHERE
    	c.wDrinkGrp = @sDrinkGrp
    AND
    	c.wStatus = 'A'
	AND
	    c.wNotForRolling = 0
    
	IF OBJECT_ID('tempdb..#sCommDrink') IS NOT NULL
		DROP TABLE #sCommDrink

  
END





GO
