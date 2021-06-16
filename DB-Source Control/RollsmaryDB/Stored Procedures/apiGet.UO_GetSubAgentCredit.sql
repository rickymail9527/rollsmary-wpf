SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetSubAgentCredit]
(	
	/*
	Uo Apps 2015, 
	8.5   Get Sub Agent Credit (下線管理 – 下線戶口資料 – 批額資料)

		exec apiGet.UO_GetSubAgentCredit '3400020772', '', ''
	*/
	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3) = '',
	@pLocationGrp	VARCHAR(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
    
    
    -- FOR DBML

 --   SELECT
	--	wAgentCodeIn	= CAST('' AS VARCHAR(20)), 
 --   	wAgentCode		= CAST('' AS VARCHAR(20)), 
 --       wAgentCName		= CAST('' AS VARCHAR(50)),
 --       wCredit			= CAST(0 AS NUMERIC(18, 4)),     -- 已包UCredit
	--	wCapital		= CAST(0 AS NUMERIC(18, 4)),	 -- 已包海外股本
 --       wMthInterest	= CAST(0 AS NUMERIC(18, 4)),
	--	wCredit_Y		= CAST(0 AS NUMERIC(18, 4)),
	--	wCredit_F		= CAST(0 AS NUMERIC(18, 4)),
	--	wCashLoan		= CAST(0 AS NUMERIC(18, 4)),
	--	wMasterCasino	= CAST(0 AS NUMERIC(18, 4)),
	--	wCurrCode_TT	= CAST('TT_CURRENCY' AS VARCHAR(50)),
	--	wCurrCode		= CAST('' AS VARCHAR(3)),
	--	wIOU			= CAST(0 AS NUMERIC(18, 4))
	--RETURN;

	DECLARE @sAgentCode	NVARCHAR(20) ,
			@sType		VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	DECLARE 
    	@sYearMth	VARCHAR(6),
        @sYear		VARCHAR(4),
        @sMonth		VARCHAR(2)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime
	SET @sYearMth = @sYear + @sMonth;

    -- Result
	;With cteAgentLst AS
	( 
		Select * from dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') 
	),
	cteIOUDtl AS
	(
		SELECT wAgentCodeIn, wCurrCode, SUM(wIOU) AS wIOU
			FROM
	        (SELECT 
            	iou.wAgentCodeIn,
				iou.wCurrCode,
				iou.wAmount - ISNULL(iou.wTotSetAmt, 0) AS wIOU 
            FROM 
            	eIOUTran iou 
			INNER JOIN
				cteAgentLst a on a.wAgentCodeIn=iou.wAgentCodeIn
            WHERE 
            	RIGHT(wTranType, 1) = 'O' AND wStatus = 'O'
			--AND
			--	iou.wAgentCodeIn = @pAgentCodeIn
			AND
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
			UNION ALL
	        SELECT 
            	iou.wAgentCodeIn,
				iou.wCurrCode,
				iou.wAmount - ISNULL(iou.wTotSetAmt, 0) AS wIOU 
            FROM 
            	eSpecialIOUTran iou 
			INNER JOIN
				cteAgentLst a on a.wAgentCodeIn=iou.wAgentCodeIn
            WHERE 
            	RIGHT(wTranType, 1) = 'O' AND wStatus = 'O'
			AND 
				wType IN ('Y','F')
			AND
        		wCheckOutDateTime IS NOT NULL
			--AND
			--	iou.wAgentCodeIn = @pAgentCodeIn
			AND
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
			) r
            GROUP BY
            	r.wAgentCodeIn, r.wCurrCode
	),
	cteIOU as (
		Select @pAgentCodeIn as wAgentCodeIn,
				wCurrCode, SUM(wIOU) AS wIOU
		from cteIOUDtl 
		group by wCurrCode
	)
	SELECT
    	--DISTINCT
    	a.wAgentCode, a.wAgentCodeIn, a.wCName AS wAgentCName,
        wCredit = ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0),
		wCapital = ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wForeignCapitalAmt, 0),
		wMthInterest = ISNULL(ct.wMthInterestAmt, 0),
		wCredit_Y = ISNULL(ct.wCreditAmtYellow, 0),
		wCredit_F = ISNULL(ct.wCreditAmtForeign, 0),
		wCashLoan = ISNULL(ct.wCashLoanAmt, 0),
		wMasterCasino = ISNULL(ct.wMasterCasinoCreditAmt, 0),
		wCurrCode_TT = 'TT_CURRENCY',
		wCurrCode = ISNULL(iou.wCurrCode, 'HKD'),
		wIOU = ISNULL(iou.wIOU, 0)
    FROM
    	mAgent a
    INNER JOIN
		cteAgentLst  al ON a.wAgentCodeIn = al.wAgentCodeIn
    	--dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') al ON a.wAgentCodeIn = al.wAgentCodeIn
		--dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', @pAgentCodeIn, @pAgentCodeIn, 0, 'N') al ON a.wAgentCodeIn = al.wAgentCodeIn
    LEFT JOIN
    	eCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus = 'O' 
	LEFT JOIN
		cteIOU iou ON ct.wAgentCodeIn = iou.wAgentCodeIn AND ct.wCurrCode = iou.wCurrCode
    WHERE
    	--al.wAgentCodeIn != @pAgentCodeIn
		--al.wAgentCodeIn = @pAgentCodeIn
		a.wAgentCodeIn=@pAgentCodeIn
    AND
    	al.wLevel > 0
	AND
		a.wStatus = 'A' 
  --  AND
   -- 	ISNULL(a.wSort3,'') = ''
	AND
		(ct.wCreditAmt + ct.wCreditCapitalAmt) > 0
	AND
		(@pCurrCode = '' OR ct.wCurrCode = @pCurrCode)
	ORDER BY
		(ct.wCreditAmt + ct.wCreditCapitalAmt) DESC

END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetSubAgentCredit] TO [ITUserSU]
GO
