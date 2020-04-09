SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [uoa].[GetUoAgentSummary]
(	
	/*
	Uo Apps 2015, 
	1.1   Get Agent Summary
	列出戶口概況
	*/

	-- exec uoa.GetUoAgentSummary '1000010180'
	-- exec uoa.GetUoAgentSummary '1000031235'
	@pAgentCodeIn varchar(14)
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
/*
	declare  @sRtnLst as TABLE
	(
    	wAgentCodeIn			VARCHAR(14),						-- 戶口
		wCurrCode				VARCHAR(3),							-- 貨幣
        wIOU					NUMERIC(18,4) default 0,			-- IOU
		wIOUOverdue				NUMERIC(18,4) default 0,			-- 過期IOU
        wIOUPenalty				NUMERIC(18,4) default 0,			-- 罰息
		wChipB					NUMERIC(18,4) default 0,			-- 存卡
		wMthInterestAmt			NUMERIC(18,4) default 0,			-- 月息單
		wComm					NUMERIC(18,4) default 0,			-- 佣金
		wRoll					NUMERIC(22,4) default 0,			-- 轉碼(自己)
		wRollDnLvl				NUMERIC(22,4) default 0,			-- 下線轉碼(不包括自己)
		wDrinkShare				NUMERIC(18,4) default 0,			-- 食津(共用)
		wDrinkNonShare			NUMERIC(18,4) default 0,			-- 食津(不共用)
		wBonusPoint				NUMERIC(18,4) default 0,			-- 積分
		wWinLoss				NUMERIC(22,4) default 0,			-- 上下數(自己)
		wWinLossDnLvl			NUMERIC(22,4) default 0,			-- 下線上下數(不包括自己)
		wExp					NUMERIC(18,4) default 0				-- 消費
	);
	select * from @sRtnLst
	return
*/

    DECLARE
    	@sAgentCodeIn varchar(14)

	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
	)

	CREATE TABLE #CommList 
    (	
		wCompNo int,    	
    	wAgentCode nvarchar(20),
		wAgentCodeIn varchar(14),
    	wComm NUMERIC(18,4) default 0,
    	wBFDrinkShare NUMERIC(18,4) default 0,
    	wBFDrinkNonShare NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,
    	wExpense NUMERIC(18,4) default 0,
    	wExpenseC NUMERIC(18,4) default 0
    );

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sPrvYearMth varchar(6), @sPrvMthEndExist nvarchar(1), @sLineGrp nvarchar(10)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	declare @pCardCodeIn nvarchar(10),@pShowCommDrink VARCHAR(1)
	-- 4/5/2015 update MulitCurrency: 改 LocationGrp replace Location; 加wCurrCode filter
	----Set 不分Location 顯示全部Location 及用港幣顯示
	
	--SET @pLocation = ''
	--SET @pLocationGrp = ''
	set @pCardCodeIn  = ''
    set @pShowCommDrink  = 'N'
	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn
--	SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM mAgent WHERE (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode)  
--					AND wStatus='A' AND wType='AGENT'

	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())

	INSERT INTO @sCurrLst VALUES ('HKD'), ('RMB'), ('PHP'), ('AUD'), ('WON')

	--SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	--set @pYear = convert(varchar(4),Year(@sCutOffDate))
	--set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	--######Testing purpose
	SET @sYearMth = '201507';
	set @pYear = '2015'
	set @pMonth = '07'

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	print @sYearMth + ' ' + @pYear + ' ' + @pMonth

	Select @sLineGrp = g.wLineGrp 
		From mAgent m 
		inner join 
			(select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '')) g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where wAgentCodeIn = @sAgentCodeIn
	IF (@sLineGrp is null) begin
		Set @sLineGrp = '';
	end		
	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	Set @sPrvYearMth = Convert(varchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@sYearMth,4)+'/'+Right(@sYearMth,2)+'/01')), 112)
	IF (@sYearMth <='201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN	
		Select @sPrvMthEndExist=(CASE WHEN COUNT(*)>0 THEN 'Y' ELSE 'N' END) From eSettleTran 
			Where wYearMth=@sPrvYearMth And wSettleLineGrp = @sLineGrp
		-- For V Line, because no settlement Tran until now
		IF @sLineGrp = 'V' SET @sPrvMthEndExist = 'Y'
	END
	
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--------------------------------------------------------------------------------------------------------------------------------
	Insert into #CommList
		EXEC dbo.spqGetAgentCommDrink 0, @sYearMth, @sAgentCodeIn, @sAgentCodeIn, 'Y', 'Y', 'Y', '', '';
		--EXEC dbo.spqGetAgentCommDrink 0, '201505', '1000010180', '1000010180', 'Y', 'Y', 'Y', '', '';
	--------------------------------------------------------------------------------------------------------------------------------
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
	--SELECT * INTO #subAgentCodeInIOU FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')
    SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')
    --------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	;With cteIOU AS
	(
    	SELECT wAgentCodeIn, wCurrCode,
				SUM(wIOU) as wIOU, SUM(wIOUOverdue) AS wIOUOverdue FROM
		(
		SELECT 
			e.wAgentCodeIn AS wAgentCodeIn,
        	e.wCurrCode AS wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	eIOUTran e WITH (NOLOCK) 
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			e.wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO')
        AND
        	e.wStatus = 'O'
		-- Special IOU
		UNION ALL
		SELECT 
			e.wAgentCodeIn as wAgentCodeIn,
        	e.wCurrCode as wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO') 
		AND 
			wType IN ('Y','F')
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	e.wStatus = 'O'
		) as rn
		GROUP BY wAgentCodeIn, wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------            
    -- Get IOU Penalty
    cteIOUPenalty AS
	(
		SELECT 
			ioup.wAgentCodeIn,
			ioup.wCurrCode,
			SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty
		FROM
    		eIOUPenalty ioup WITH (NOLOCK)
		LEFT JOIN 
				mCompany mc on ioup.wCompNo = mc.wCompNo
		WHERE
    		wAgentCodeIn = @sAgentCodeIn
		AND
    		iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
		AND
    		ioup.wStatus = 'O'
		AND
    		ioup.wDisable_Current = 0
		AND
    		ioup.wDisable_Permanent = 0
		AND
    		wActionType = ''
		AND 
			wMType = 'IOU'
		GROUP BY
			ioup.wAgentCodeIn, ioup.wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Deposit (B)
	-- GET MONTHLY INTEREST
    cteAgentBal AS (
		SELECT 
        	wAgentCodeIn, 
			mab.wCurrCode,
            SUM(wStoreCashChip) AS wChipB, 
            SUM(wMthInterestAmt) AS wMthInterestAmt
		FROM
        	mAgentBal mab WITH (NOLOCK)
        INNER JOIN 
			mCompany mc ON mab.wCompNo = mc.wCompNo
		LEFt JOIN
			(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp on mab.wCurrCode = cp.wCurr
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
        GROUP BY 
        	wAgentCodeIn, mab.wCurrCode
    ),
	--------------------------------------------------------------------------------------------------------------------------------    
	-- Get Rolling
	cteRolling AS
	(
		SELECT 
			rt.wAgentCodeIn,
			rtd.wCurrCode,
			sum(rtd.wRolling) AS wRoll
    	FROM
        	mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	eRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
		INNER JOIN
        	eRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
		WHERE 
        	rt.wAgentCodeIn = @sAgentCodeIn 
		AND
        	s.wYear = @pYear AND s.wMonth = @pMonth
		AND 
			ISNULL(rt.wShowType,'') in ('','BX') 
		GROUP BY
			rt.wAgentCodeIn, rtd.wCurrCode
	),
	-- Get Rolling down lv
	cteRollDnLvl AS (
    	SELECT 
			rt.wAgentCodeIn,
			rtd.wCurrCode,
			sum(rtd.wRolling) AS wRollDnLvl
    	FROM
        	mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	eRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
		INNER JOIN
        	eRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
        INNER JOIN
        	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn			
		WHERE 
        	s.wYear = @pYear AND s.wMonth = @pMonth
		AND
			rt.wAgentCodeIn = @sAgentCodeIn
		AND 
			ISNULL(rt.wShowType,'') in ('','BX') 
		GROUP BY
			rt.wAgentCodeIn, rtd.wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------    
	-- Get WinLoss
	cteWinLoss as (
		SELECT 		
			cust.wAgentCodeIn As wAgentCodeIn,
			ISNULL(winloss.wCurrCode, 'HKD') AS wCurrCode,
			SUM(winloss.wWinloss) AS wWinLoss
		FROM 
			mCustomer AS cust
		INNER JOIN 
			eCustWinLossTran winloss WITH (NOLOCK)  ON cust.RowID = winloss.wCustomerRid
		INNER JOIN 
			eRollTranDtl AS rd WITH (NOLOCK)  ON winloss.wRollTranNo = rd.wTranNo AND rd.wAgentCodeIn = cust.wAgentCodeIn
		INNER JOIN 
			eRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
		WHERE winloss.wStatus = 'C'
			AND 
				wRealEndTime IS NOT NULL
			AND 
				rd.wAgentCodeIn = @sAgentCodeIn 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX')
			AND 
				rd.wYear + rd.wMonth = @sYearMth
		GROUP BY 
			cust.wAgentCodeIn, winloss.wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------    
	-- Get WinLoss downLv
	cteWinLossDnLvl as (
		SELECT 		
			cust.wAgentCodeIn As wAgentCodeIn,
			ISNULL(winloss.wCurrCode, 'HKD') AS wCurrCode,
			SUM(winloss.wWinloss) AS wWinLossDnLvl
		FROM 
			mCustomer AS cust
		INNER JOIN 
			eCustWinLossTran winloss WITH (NOLOCK)  ON cust.RowID = winloss.wCustomerRid
		INNER JOIN 
			eRollTranDtl AS rd WITH (NOLOCK)  ON winloss.wRollTranNo = rd.wTranNo AND rd.wAgentCodeIn = cust.wAgentCodeIn
		INNER JOIN 
			eRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
        INNER JOIN
        	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn	
		WHERE winloss.wStatus = 'C'
			AND 
				wRealEndTime IS NOT NULL
			AND 
				rd.wAgentCodeIn = @sAgentCodeIn 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX')
			AND 
				rd.wYear + rd.wMonth = @sYearMth
		GROUP BY 
			cust.wAgentCodeIn, winloss.wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------    
	-- Get Expense
	cteExp AS
	(
    	SELECT 
			et.wAgentCodeIn,
			et.wCurCode AS wCurrCode,
    		SUM(CASE WHEN wExpGroup = '' THEN et.wAmount ELSE 0 END) AS wExp,
            SUM(CASE WHEN wExpGroup = 'UO' THEN et.wAmount ELSE 0 END) AS wExpUO
		FROM 
         	mSettlePeriod s 
		INNER JOIN
        	eExpTran et ON et.wPeriodCodeIn=s.wPeriodCodeIn
		WHERE
			wAgentCodeIn = @sAgentCodeIn
		AND
        	s.wYear=@pYear AND s.wMonth=@pMonth
		AND
			(wExpGroup = '' OR wExpGroup = 'UO')
		GROUP BY
			et.wAgentCodeIn, et.wCurCode
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Drink (Share), Drink (Not Share)
	cteDrink AS
	(
		SELECT 
			com.wAgentCodeIn,
			cp.wCurr AS wCurrCode,
        	SUM(CASE WHEN c.wDrinkGrp = 0 THEN isnull(wDrinkShare,0) + isnull(wBFDrinkShare,0) - 
				isnull(wExpense,0) - isnull(wExpenseC,0) ELSE 0 END) AS wDrinkShare,
            SUM(CASE WHEN c.wDrinkGrp = 1 THEN isnull(wDrinkNonShare,0) + isnull(wBFDrinkNonShare,0) - 
				isnull(wExpense,0) - isnull(wExpenseC,0) ELSE 0 END) AS wDrinkNonShare,
            SUM(isnull(wComm,0)) AS wComm
		FROM 
        	#CommList com
        LEFT JOIN
        	mCompany c ON com.wCompNo = c.wCompNo
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr
		GROUP BY com.wAgentCodeIn, cp.wCurr
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Bonus Points
	cteBonusPoint AS
	(
		SELECT bp.wAgentCodeIn, 
			   cp.wCurr AS wCurrCode,
			   SUM(wPoints) AS wBonusPoint
		FROM vwBonusPoints bp
        LEFT JOIN
        	mCompany c ON bp.wCompNo = c.wCompNo
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr
		WHERE wAgentCodeIn = @sAgentCodeIn
			AND wYearMth = @sYearMth - 1
		GROUP BY bp.wAgentCodeIn, cp.wCurr
	)
	--------------------------------------------------------------------------------------------------------------------------------
	-- exec uoa.spqGetUoAgentSummary_V2 '1000010180'
	
	SELECT ISNULL(wAgentCodeIn, @sAgentCodeIn) AS wAgentCodeIn,
			cl.wCurrCode,
			ISNULL(wIOU, 0) AS wIOU,
			ISNULL(wIOUOverdue, 0) AS wIOUOverdue,
			ISNULL(wIOUPenalty, 0) AS wIOUPenalty,
			ISNULL(wChipB, 0) AS wChipB,
			ISNULL(wMthInterestAmt, 0) AS wMthInterestAmt,
			ISNULL(wComm, 0) AS wComm,
			ISNULL(wRoll,0) AS wRoll,
			ISNULL(wRollDnLvl, 0) AS wRollDnLvl,
			ISNULL(wDrinkShare,0) AS wDrinkShare,
			ISNULL(wDrinkNonShare,0) AS wDrinkNonShare,
			ISNULL(wBonusPoint, 0) AS wBonusPoint,
			ISNULL(wWinLoss, 0) AS wWinLoss,
			ISNULL(wWinLossDnLvl, 0) AS wWinLossDnLvl,
			ISNULL(wExp, 0) As wExp
	FROM
	(
	SELECT i.wAgentCodeIn, i.wCurrCode, i.wIOU, i.wIOUOverdue, ip.wIOUPenalty, mab.wChipB, mab.wMthInterestAmt,
			r.wRoll, rdlv.wRollDnLvl, wl.wWinLoss, wldlv.wWinLossDnLvl, e.wExp, d.wDrinkShare, d.wDrinkNonShare, d.wComm, bp.wBonusPoint
	FROM 
		cteIOU AS i 
		LEFT JOIN cteIOUPenalty AS ip ON i.wAgentCodeIn = ip.wAgentCodeIn and i.wCurrCode = ip.wCurrCode
		LEFT JOIN cteAgentBal as mab ON mab.wAgentCodeIn = i.wAgentCodeIn and i.wCurrCode = mab.wCurrCode
		LEFT JOIN cteRolling AS r ON i.wAgentCodeIn = r.wAgentCodeIn and i.wCurrCode = r.wCurrCode
		LEFT JOIN cteRollDnLvl AS rdlv ON i.wAgentCodeIn = rdlv.wAgentCodeIn and i.wCurrCode = rdlv.wCurrCode
		LEFT JOIN cteWinLoss AS wl ON i.wAgentCodeIn = wl.wAgentCodeIn and i.wCurrCode = wl.wCurrCode
		LEFT JOIN cteWinLossDnLvl AS wldlv ON i.wAgentCodeIn = wldlv.wAgentCodeIn and i.wCurrCode = wldlv.wCurrCode
		LEFT JOIN cteExp AS e ON i.wAgentCodeIn = e.wAgentCodeIn and i.wCurrCode = e.wCurrCode
		LEFT JOIN cteDrink AS d ON i.wAgentCodeIn = d.wAgentCodeIn and i.wCurrCode = d.wCurrCode
		LEFT JOIN cteBonusPoint AS bp ON i.wAgentCodeIn = bp.wAgentCodeIn and i.wCurrCode = bp.wCurrCode
	) rn
	RIGHT JOIN
		@sCurrLst cl ON rn.wCurrCode = cl.wCurrCode
	

END
/*
    -- Get IOU Under (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	  	SELECT 
        	--@sSubIOUAmount = SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)) 
			@sSubIOUAmount = 0 --CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0))
							--ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eIOUTran e WITH (NOLOCK)
        INNER JOIN
        	#subAgentCodeInIOU al ON e.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
	        e.wAgentCodein != @sAgentCodeIn 
        AND
        	wTranType IN ('SO','IO','CIO')
        AND
        	e.wStatus = 'O'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)

    -- Get Sub IOU Penalty
    SELECT 
    	--@sSubIOUPenalty = SUM(ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0))
		@sSubIOUPenalty = 0 --CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0))
							--ELSE  SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) END
    FROM
    	eIOUPenalty ioup WITH (NOLOCK)
    INNER JOIN
    	#subAgentCodeInIOU al ON iouP.wAgentCodeIn = al.wAgentCodeIn 
	LEFT JOIN 
			mCompany mc on ioup.wCompNo = mc.wCompNo
    WHERE
		ioup.wAgentCodein != @sAgentCodeIn 
	AND
    	ioup.wStatus = 'O'
    AND
    	wActionType = ''
    AND
    	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0   
	AND 
		wMType = 'IOU'		     
  --  AND 
		--(@pLocation = '' or wLocation = @pLocation)
		--(@pLocationGrp = '' or wLocation = @pLocationGrp) 
	--AND 
	--	(@pCurrCode = '' OR iouP.wCurrCode = @pCurrCode)

	--------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU Y (營運數)
    	SELECT 
        	@sSpIOUAmount_Y = 0 --CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0))
								--ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO') And wType ='Y'
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	e.wStatus = 'O'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)

	-- Get IOU F (海外數)
    	SELECT 
        	@sSpIOUAmount_F = 0 --CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)) 
							--ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	wTranType IN ('SO','IO','CIO') And wType ='F'
        AND
        	e.wStatus = 'O'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)
            
	-- Get Sub SP IOU (下線營運數, 下線海外數)
   		SELECT 
       		@sSpSubIOUAmountY = SUM(CASE WHEN wType = 'Y' THEN (ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0)) * wFxRate END),
       		@sSpSubIOUAmountF = SUM(CASE WHEN wType = 'F' THEN (ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0)) * wFxRate END)
		FROM
			eSpecialIOUTran siou WITH (NOLOCK)
		INNER JOIN
			#subAgentCodeInIOU al ON siou.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN 
			mCompany mc on siou.wCompNo = mc.wCompNo
		WHERE
			siou.wType In ('F','Y')
        AND
        	wCheckOutDateTime IS NOT NULL
		AND
			siou.wAgentCodein != @sAgentCodeIn 
		AND
			RIGHT(wTranType, 1) = 'O'
		AND
			siou.wStatus = 'O'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR siou.wCurrCode = @pCurrCode)

	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Deposit (I)
    	SELECT
            --@sIAmount = SUM(isnull(wCashChip,0) + isnull(wNNChip,0) - isnull(wTotSetAmt_Cash,0) - isnull(wTotSetAmt_NN,0)) 
			@sIAmount = SUM(isnull(wCashChip,0) + isnull(wNNChip,0) - isnull(wTotSetAmt_Cash,0) - isnull(wTotSetAmt_NN,0) *  ISNULL(cp.wFxRate, 1)) 
        FROM
        	eChipTran c WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on c.wCompNo = mc.wCompNo
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr 
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType = 'CS'
        AND
        	c.wStatus = 'O'
		AND
			wType = 'I'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp) 
		--AND 
		--	(@pCurrCode = '' OR cp.wCurr = @pCurrCode)


     
	--------------------------------------------------------------------------------------------------------------------------------       
	-- GET MONTHLY INTEREST
    ;WITH cteAgentBal AS (
		SELECT 
        	wAgentCodeIn, 
            SUM(wStoreCashChip * cp.wFxRate) AS wStoreCashChip, 
            SUM(wMthInterestAmt * cp.wFxRate) AS wMthInterestAmt,
			SUM(wCapitalAmt * cp.wFxRate) AS wCapitalAmt,
            SUM(wYellowAmt * cp.wFxRate) AS wYellowAmt
		FROM
        	mAgentBal mab WITH (NOLOCK)
        INNER JOIN 
			mCompany mc ON mab.wCompNo = mc.wCompNo
		LEFt JOIN
			(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp on mab.wCurrCode = cp.wCurr
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
		--AND
			--wCurrCode = (SELECT TOP 1 wCurrCode FROM mCompany WHERE wLocation = @pLocation)
			--(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)  
		--AND 
		--	(@pCurrCode = '' OR mab.wCurrCode = @pCurrCode)
        GROUP BY 
        	wAgentCodeIn
    )
    
    	SELECT
        	@sMthInterestAmount = wMthInterestAmt
        FROM
        	cteAgentBal ab
		WHERE
        	ab.wAgentCodeIn = @sAgentCodeIn
	
-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process)
    	SELECT
			@sBFExpAmount = SUM(CASE WHEN c.wDrinkGrp = 0 THEN (bft.wInAmt - bft.wOutAmt) * bft.wFxRate ELSE 0 END),
            @sBFExpWynnAmount = SUM(CASE WHEN c.wDrinkGrp = 1 THEN (bft.wInAmt - bft.wOutAmt) * bft.wFxRate ELSE 0 END) 
		FROM 
        	mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	eBFTran bft WITH (NOLOCK) ON bft.wPeriodCodeIn_Process=s.wPeriodCodeIn
        LEFT JOIN
        	mCompany c WITH (NOLOCK) ON bft.wCompNo = c.wCompNo
        WHERE
        	wAgentCodeIn = @sAgentCodeIn 
        AND 
        	wItemGrp = 'BFEXP'
		AND 
        	s.wYear + s.wMonth <= @pYear + @pMonth
		AND 
        	NOT (bft.wActionType = 'ADJ' And bft.wSettleTranNo <>'' And s.wYear + s.wMonth = @pYear + @pMonth) 
		--AND
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR bft.wCurrCode = @pCurrCode)

-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process)
	-- When @sPrvMthEndExist ='Y', 先顯示
   
		Select 
        @sBFDrinkAmount = SUM(e.wInAmt - isnull(bfs.wSettleAmt,0)) 
			From mSettlePeriod s 
			inner join eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process 
			Left join 
				(Select b.wBFRID, e.wAgentCodeIn as wAgentCodeIn, SUM(b.wAmount) as wSettleAmt 
					From eBFTranSettle b 
						inner join eBFTran e on e.RowID=b.wSettleRID
						inner join mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
					Where e.wItemGrp = 'DRINK' And e.wActionType!='' And e.wAgentCodeIn=@sAgentCodeIn 
						AND s.wYear + s.wMonth <= @pYear + @pMonth 
						AND NOT (e.wActionType = 'ADJ' And e.wSettleTranNo <>'' And s.wYear + s.wMonth = @pYear + @pMonth)
					Group by b.wBFRID, e.wAgentCodeIn) as bfs 
				on bfs.wBFRID=e.RowID And bfs.wAgentCodeIn=e.wAgentCodeIn
			Where wItemGrp = 'DRINK' And wActionType='' And e.wAgentCodeIn=@sAgentCodeIn
				And s.wYear + s.wMonth <= @pYear + @pMonth 
				And e.wExpirePeriod >= @pYear + @pMonth
				And @sPrvMthEndExist = 'Y'
*/


    --------------------------------------------------------------------------------------------------------------

  --  SELECT 
  --  	wAgentCode,
  --      wAgentCodeIn,
		--wTotalIouAmount = ISNULL(@sIOUAmount,0) + ISNULL(@sSubIOUAmount,0) + 
  --      				  ISNULL(@sSpIOUAmount_Y,0) + ISNULL(@sSpSubIOUAmountY,0) +
  --                        ISNULL(@sSpIOUAmount_F,0) + ISNULL(@sSpSubIOUAmountF,0),
  --      ISNULL(@sIOUAmount,0) AS wIOUAmount,
		--ISNULL(@sSubIOUAmount,0) AS wSubIOUAmount,
  --      ISNULL(@sIOUPenalty,0) AS wIOUPenalty,
		--ISNULL(@sSubIOUPenalty,0) AS wSubIOUPenalty,
		--ISNULL(@sSpIOUAmount_Y,0) AS wSpIOUAmount_Y,
  --      ISNULL(@sSpSubIOUAmountY,0) AS wSpSubIOUAmountY,
  --      ISNULL(@sSpIOUAmount_F,0) AS wSpIOUAmount_F,
  --      ISNULL(@sSpSubIOUAmountF,0) AS wSpSubIOUAmountF,
  --      ISNULL(@sIAmount,0) AS wIAmount,
  --      ISNULL(@sBAmount,0) AS wBAmount,
  --      ISNULL(@sMthInterestAmount, 0) AS wMthInterestAmount,
  --      ISNULL(@sRollingAmount,0) AS wRollingAmount,
  --      ISNULL(@sRollingAmountLine, 0) AS wRollingAmountLine,
  --      ISNULL(@sExpAmount,0) AS wExpAmount, -- Didn't Cal
  --      ISNULL(@sExpAmountUO,0) AS wExpAmountUO, -- Didn't Cal
		--ISNULL(@sBFExpAmount,0) AS wBFExpAmount,
		--ISNULL(@sBFDrinkAmount,0) AS wBFDrinkAmount, -- Didn't Cal
		--ISNULL(@sDrinkShareAmount,0) - ISNULL(@sBFExpAmount, 0) AS wDrinkShareAmount,
		--ISNULL(@sDrinkNonShareAmount,0) - ISNULL(@sBFExpWynnAmount,0) AS wDrinkNonShareAmount,
		--ISNULL(@sCommAmount,0) AS wCommAmount
  --  FROM
  --  	mAgent WITH (NOLOCK)
  --  WHERE
  --  	wAgentCodeIn = @sAgentCodeIn




GO
