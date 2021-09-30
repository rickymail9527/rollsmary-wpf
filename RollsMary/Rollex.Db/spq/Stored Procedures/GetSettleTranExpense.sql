CREATE PROCEDURE [spq].[GetSettleTranExpense]
(
	--- For 綜合出糧 Preview (Curr Expense, BF Drink, BF Expense)
	/*		
		exec spq.GetSettleTranExpense '201609','1000011737', ''		
	*/
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),	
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
		wCompNo				int,
		wCompCName			nvarchar(60),
		wCageCodeIn			varchar(14),
		wCageCName			nvarchar(60),
		wSortSeq			int,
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
		wLocationName		nvarchar(50),
		wIsAllowSettleExp	varchar(5)
	);
	SELECT * FROM @sRtnLst
	RETURN
	*/
	
	CREATE TABLE #sRtnList 
    (	
		wAgentCodeIn		varchar(14),
		wCompNo				int,
		wCompCName			nvarchar(60),
		wCageCodeIn			varchar(14),
		wCageCName			nvarchar(60),
		wSortSeq			int,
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
	
	
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	

	;with cteTran as (
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCageCodeIn
			,e.wCurrCode       
			,sum(wInAmt-wTotSetAmt) as wBal
			,wExpirePeriod
			,'DRINK' as wItemGrp
			,0 as wExp
			,0 as wExp_Card			
		FROM 
			dbo.eBFTran e with (nolock)
		INNER JOIN
			dbo.mSettlePeriod m with (nolock) on m.wPeriodCodeIn=e.wPeriodCodeIn		
		where 
			wAgentCodeIn =@pAgentCodeIn				
			and wOutAmt=0 and e.wStatus='O'
			and isnull(wExpirePeriod,'') <>''				
			and  wExpirePeriod>= @pYearMth 				
			and wItemGrp='DRINK'
			and m.wYear+m.wMonth<=@pYearMth			
			and (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod)) 				
		group by 
			e.wAgentCodeIn, e.wCompNo, e.wCageCodeIn, e.wCurrCode, e.wExpirePeriod 
		UNION All
		SELECT 
			e.wAgentCodeIn 
			,e.wCompNo
			,e.wCageCodeIn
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
			and (wInAmt-wTotSetAmt)>0
			and wItemGrp ='BFEXP'			
			and m.wYear+m.wMonth<=@pYearMth
			and (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))  				
		group by 
			e.wAgentCodeIn, 
			e.wCompNo, e.wCurrCode, e.wExpirePeriod , e.wCageCodeIn
		UNION all
		SELECT 
			e.wAgentCodeIn
			,e.wCompNo
			,e.wCageCodeIn
			,e.wCurCode as wCurrCode
			,e.wAmount as wBal
			,'' as wExpirePeriod
			,'EXPENSE' as wItemGrp
			,(case when e.wExpGroup !='UO' then e.wAmount else 0 end) as wExp
			,(case when e.wExpGroup='UO' and e.wExpType ='E' then e.wAmount else 0 end) as wExp_Card			
		FROM 
			dbo.eExpTran e with (nolock)
		INNER JOIN 
			dbo.mSettlePeriod m  with (nolock) on m.wPeriodCodeIn =e.wPeriodCodeIn
		WHERE 
			m.wYear +m.wMonth =@pYearMth 
			and e.wAgentCodeIn =@pAgentCodeIn
		UNION ALL
		SELECT 
			e.wAgentCodeIn
			,e.wCompNo
			,e.wCageCodeIn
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
		group by
			e.wAgentCodeIn, e.wCompNo, e.wCurrCode , e.wCageCodeIn
		

	)
	insert into #sRtnList (wAgentCodeIn, wCompNo, wCompCName, wCageCodeIn, wCageCName, wSortSeq,	wCurrCode, wRolling,
							wBFDrink, wBFDrink_Share, wBFDrink_NonShare,
							wBFExp, wBFExp_Share, wBFExp_NonShare,	wBFExpCard_Share, wBFExpCard_NonShare,
							wCurExp, wCurExp_Share,	wCurExp_NonShare, wCurExpCard_Share, wCurExpCard_NonShare, wLocationName)

	SELECT 		
		e.wAgentCodeIn, 
		c.wCompNo, 
		max(c.wCName) as wCompCName, 
		cg.wCageCodeIn,
		cg.wCName as wCageCName,
		max(c.wSortSeq) as wSortSeq, 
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
		ceiling(sum(case when e.wItemGrp='EXPENSE' then wBal else 0 end)) as wCurExp,
		ceiling(sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=0 then wExp else 0 end)) as wCurExp_Share,
		ceiling(sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=1 then wExp else 0 end)) as wCurExp_NonShare,
		ceiling(sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=0 then wExp_Card else 0 end)) as wCurExpCard_Share,
		ceiling(sum(case when e.wItemGrp='EXPENSE' and c.wDrinkGrp=1 then wExp_Card else 0 end)) as wCurExpCard_NonShare,
		isnull(max(l.wTitle),'') as wLocationName
	FROM
		cteTran e
	INNER JOIN
		dbo.mCompany c on c.wCompNo=e.wCompNo
	INNER JOIN
		dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
	LEFT JOIN
		dbo.mLookUp l on l.wCode=c.wLocation and l.wType='COUNTRY'
	GROUP BY
		e.wAgentCodeIn, c.wCompNo, cg.wCageCodeIn, cg.wCName, e.wCurrCode
	
	declare @sIsAllowSettleExp varchar(1)
	
	-- 條件 : 出糧時戶口當時狀態, 必須沒有轉碼或沒有積分
	set @sIsAllowSettleExp ='Y'
	
	if exists(Select 
					wCurrCode
					--, sum(wRolling), sum(wBFDrink)
			   from 
					#sRtnList
			   group by
					wCurrCode
			   having	
					(sum(wRolling)>0 or sum(wBFDrink)>0) )
	begin
		set @sIsAllowSettleExp ='N'
	end
	
	--select * from dbo.mLookUp where wCode='macau'
	--Return
	Select *,  
		cast(@sIsAllowSettleExp as varchar(5)) as wIsAllowSettleExp
	from 
		#sRtnList e
	order by 
		wAgentCodeIn, wSortSeq, wCurrCode

	
	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
END