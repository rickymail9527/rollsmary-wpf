SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[RS_APP_GetSubAgentCredit]
(	
	/*
		Finance App
		4.6 Get Sub Agent Credit 下線管理-下線戶口資料-批額資料

		exec apiGet.Finance_GetSubAgentCredit '1000031235', '', ''
	*/
	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3) = ''
	--@pLocationGrp	VARCHAR(15) = '',
	--@pAppType VARCHAR(20)=''
)
AS
BEGIN
	SET NOCOUNT ON;
    
	Declare @result TABLE(
		wAgentCode	nvarchar(40),
		wAgentCodeIn	varchar(14),
		wAgentCName	nvarchar(60),
		wAgentCode_Display nvarchar(30),
		wCredit	numeric(18,4),
		wCapital	numeric(18,4),
		wMthInterest	numeric(18,4),
		wCredit_Y	numeric(18,4),
		wCredit_F	numeric(18,4),
		wCashLoan	numeric(18,4),
		wMasterCasino	numeric(18,4),
		wCurrCode_TT	varchar(14),
		wCurrCode	varchar(3),
		wIOU numeric(18,4)
	)

	--select * from @result
	--return

	DECLARE @sAgentCode	NVARCHAR(20) ,
			@sType		VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	DECLARE 
    	@sYearMth	VARCHAR(6),
        @sYear		VARCHAR(4),
        @sMonth		VARCHAR(2)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM RollsMary.dbo.mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime
	SET @sYearMth = @sYear + @sMonth;


	Select * into #sAgentLst from RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') 

    -- Result
	--;With cteAgentLst AS
	--( 
	--	Select * from dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') 
	--),
	;with cteIOUDtl AS
	(
		SELECT @pAgentCodeIn as wAgentCodeIn, wCurrCode, SUM(wIOU) AS wIOU
			FROM
	        (SELECT 
            	--iou.wAgentCodeIn,
				iou.wCurrCode,
				iou.wAmount - ISNULL(iou.wTotSetAmt, 0) AS wIOU 
            FROM 
            	RollsMary.dbo.eIOUTran iou  WITH (index (PI_IOUTran03) NOLOCK)
			INNER JOIN
				#sAgentLst a on a.wAgentCodeIn=iou.wAgentCodeIn
            WHERE 
            	--RIGHT(wTranType, 1) = 'O' 
				wTranType in ('CIO','IO','SIO','SO','PO')
				AND wStatus = 'O'
			--AND
			--	iou.wAgentCodeIn = @pAgentCodeIn
			AND
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
			UNION ALL
	        SELECT 
            	--iou.wAgentCodeIn,
				iou.wCurrCode,
				iou.wAmount - ISNULL(iou.wTotSetAmt, 0) AS wIOU 
            FROM 
            	RollsMary.dbo.eSpecialIOUTran iou with (index (PI_eSpeacialIOUTran_01) nolock)
			INNER JOIN
				#sAgentLst a on a.wAgentCodeIn=iou.wAgentCodeIn
            WHERE 
            	--RIGHT(wTranType, 1) = 'O' 
				wTranType in ('CIO','CWO','IO','SO','TSO')
				AND wStatus = 'O'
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
            	--r.wAgentCodeIn, 
				r.wCurrCode
	)
	--,
	--cteIOU as (
	--	Select @pAgentCodeIn as wAgentCodeIn,
	--			wCurrCode, SUM(wIOU) AS wIOU
	--	from cteIOUDtl 
	--	group by wCurrCode
	--)
	SELECT
    	--DISTINCT
    	a.wAgentCode, a.wAgentCodeIn, a.wCName AS wAgentCName, a.wAgentCode_Display,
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
    	RollsMary.dbo.mAgent a with (nolock)
    --INNER JOIN
	--	cteAgentLst  al ON a.wAgentCodeIn = al.wAgentCodeIn
    	--dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') al ON a.wAgentCodeIn = al.wAgentCodeIn
		--dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', @pAgentCodeIn, @pAgentCodeIn, 0, 'N') al ON a.wAgentCodeIn = al.wAgentCodeIn
    LEFT JOIN
    	RollsMary.dbo.eCreditTran ct with ( nolock) ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus = 'O' 
	LEFT JOIN
		cteIOUDtl iou ON a.wAgentCodeIn = iou.wAgentCodeIn --AND ct.wCurrCode = iou.wCurrCode
    WHERE
    	--al.wAgentCodeIn != @pAgentCodeIn
		--al.wAgentCodeIn = @pAgentCodeIn
		a.wAgentCodeIn=@pAgentCodeIn
    --AND
    --	al.wLevel > 0
	AND
		a.wStatus = 'A' 
  --  AND
   -- 	ISNULL(a.wSort3,'') = ''
	--AND
	--	(ct.wCreditAmt + ct.wCreditCapitalAmt) > 0
	AND
		(@pCurrCode = '' OR ct.wCurrCode = @pCurrCode)
	ORDER BY
		(ct.wCreditAmt + ct.wCreditCapitalAmt) DESC

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst


END

GO
