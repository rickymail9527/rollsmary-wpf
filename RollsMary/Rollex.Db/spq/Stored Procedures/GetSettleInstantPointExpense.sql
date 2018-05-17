CREATE PROCEDURE [spq].[GetSettleInstantPointExpense]
(
	--- For 即出 Preview (Expense, BF Drink)
	/*		
	select * from mAgent where wagentcode_old='aa9999'	 and wType='AGENT'
		exec spq.GetSettleInstantPointExpense '201608','1000010180', '',''
		exec spq.GetSettleInstantPointExpense '201410','1000011099', 'kor01'		
		exec spq.GetSettleInstantPointExpense '201609','1000031235', '',''		
	*/
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLocationGrp varchar(15) ='',
	@pLineGrp nvarchar(10) =''
)
AS
BEGIN
	SET NOCOUNT ON;	
	declare @sMthEnd_ReadyPeriod varchar(6)
	set @pLineGrp=isnull(@pLineGrp,'')
	SET @sMthEnd_ReadyPeriod = isnull((Select wValue from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND wLocationGrp = 'ALL'), @pYearMth)	
	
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
	*/
	
	CREATE TABLE #sRtnList 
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
		wCurExpCard_NonShare numeric(18, 4)
    );
	
	
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	


	;with cteCompany as (
		Select 
			c.wCompNo,
			(case when wLocation='manila' then 'philippines' else wLocation end) as wLocation,
			wDrinkGrp
		from 
			dbo.mCompany c
		where
			(wLocationGrp=@pLocationGrp or isnull(@pLocationGrp,'')='')

	)
	, cteTran as (
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCurrCode       
			,sum(wInAmt-wTotSetAmt) as wBal
			,wExpirePeriod
			,'DRINK' as wItemGrp
			,0 as wExp
			,0 as wExp_Card			
		FROM 
			dbo.eBFTran e with (nolock)
		INNER JOIN
			dbo.mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
		where 
			wAgentCodeIn =@pAgentCodeIn				
			and wOutAmt=0 and e.wStatus='O'
			and isnull(wExpirePeriod,'') <>''				
			and  wExpirePeriod>= @pYearMth 				
			and wItemGrp='DRINK'
			and m.wYear+m.wMonth<=@pYearMth			
			and (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod)) 				
		group by 
			e.wAgentCodeIn, e.wCompNo, e.wCurrCode, e.wExpirePeriod
		UNION All
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCurrCode       
			,sum(wInAmt-wTotSetAmt) as wBal
			,wExpirePeriod
			,'BFEXP' as wItemGrp
			,sum((case when isnull(e.wExpGroup,'') !='UO' then e.wInAmt-e.wTotSetAmt else 0 end)) as wExp
			,sum((case when isnull(e.wExpGroup,'') ='UO' then e.wInAmt-e.wTotSetAmt else 0 end)) as wExp_Card			
		FROM 
			dbo.eBFTran e with (nolock)
		INNER JOIN
			dbo.mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
		where 
			wAgentCodeIn =@pAgentCodeIn							
			and e.wStatus='O'	
			and (wInAmt-wTotSetAmt)<>0
			and wItemGrp ='BFEXP'			
			and m.wYear+m.wMonth<=@pYearMth
			and (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))  				
		group by 
			e.wAgentCodeIn, 
			e.wCompNo, e.wCurrCode, e.wExpirePeriod
		UNION all
		SELECT 
			e.wAgentCodeIn
			,e.wCompNo
			,e.wCurCode as wCurrCode
			,e.wAmount as wBal
			,'' as wExpirePeriod
			,'EXPENSE' as wItemGrp
			,(case when e.wExpGroup !='UO' then e.wAmount else 0 end) as wExp
			,(case when e.wExpGroup='UO' and e.wExpType ='E' then e.wAmount else 0 end) as wExp_Card			
		FROM 
			dbo.eExpTran e with (nolock)
		INNER JOIN 
			dbo.mSettlePeriod m on m.wPeriodCodeIn =e.wPeriodCodeIn
		WHERE 
			m.wYear +m.wMonth =@pYearMth 
			and e.wAgentCodeIn =@pAgentCodeIn 
		UNION ALL
		SELECT 
			e.wAgentCodeIn
			,e.wCompNo
			,e.wCurrCode
			,sum(r.wRollRatio * e.wFxRateChip) as wBal
			,'' as wExpirePeriod
			,'ROLLING' as wItemGrp
			, 0 as wExp
			, 0 as wExp_Card
		FROM 
			dbo.eRollTranDtl e with (nolock)
		inner join 
			dbo.eRollTranDtlRatio r with (nolock) on r.wReferRID=e.RowID
		WHERE
			e.wYear+e.wMonth=@pYearMth
			and e.wAgentCodeIn =@pAgentCodeIn
			and r.wRollTypeCode in ('C', 'MI')
		group by
			e.wAgentCodeIn, e.wCompNo, e.wCurrCode

	)
	insert into #sRtnList (wAgentCodeIn, wLocation,	wCurrCode, wRolling, 
							wBFDrink, wBFDrink_Share, wBFDrink_NonShare,
							wBFExp, wBFExp_Share, wBFExp_NonShare,	wBFExpCard_Share, wBFExpCard_NonShare,
							wCurExp, wCurExp_Share,	wCurExp_NonShare, wCurExpCard_Share, wCurExpCard_NonShare)

	SELECT 
		e.wAgentCodeIn, 
		c.wLocation, 
		e.wCurrCode, 
		sum(case when e.wItemGrp='ROLLING' then wBal else 0 end) as wRolling,
		sum(case when e.wItemGrp='DRINK' then wBal else 0 end) as wBFDrink,
		sum(case when e.wItemGrp='DRINK' and c.wDrinkGrp =0 then wBal else 0 end) as wBFDrink_Share,
		sum(case when e.wItemGrp='DRINK' and c.wDrinkGrp =1 then wBal else 0 end) as wBFDrink_NonShare,

		sum(case when e.wItemGrp='BFEXP' then wBal else 0 end) as wBFExp,
		sum(case when e.wItemGrp='BFEXP' and c.wDrinkGrp=0 then wExp else 0 end) as wBFExp_Share,
		sum(case when e.wItemGrp='BFEXP' and c.wDrinkGrp=1 then wExp else 0 end) as wBFExp_NonShare,
		sum(case when e.wItemGrp='BFEXP' and c.wDrinkGrp=0 then wExp_Card else 0 end) as wBFExpCard_Share,
		sum(case when e.wItemGrp='BFEXP' and c.wDrinkGrp=1 then wExp_Card else 0 end) as wBFExpCard_NonShare,

		sum(case when e.wItemGrp='EXPENSE' then wBal else 0 end) as wBFExp,
		sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=0 then wExp else 0 end) as wCurExp_Share,
		sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=1 then wExp else 0 end) as wCurExp_NonShare,
		sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=0 then wExp_Card else 0 end) as wCurExpCard_Share,
		sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=1 then wExp_Card else 0 end) as wCurExpCard_NonShare
	FROM
		cteTran e
	INNER JOIN
		cteCompany c on c.wCompNo=e.wCompNo
	GROUP BY
		e.wAgentCodeIn, c.wLocation, e.wCurrCode
	
	Select e.*, l.wTitle as wLocationName
	from 
		#sRtnList e
	left join 
		mLookUp l on l.wDescr=wLocation
	order by 
		wAgentCodeIn, wLocation, wCurrCode

	
	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
END