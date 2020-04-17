SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetSettleItemSet_Diff]
(   -- 
    /*	

		exec apiGet.SUN_GetSettleItemSet_Diff @pYearMth='201410', @pCompNo=0, @pAgentCodeIn='1000010180', @pRollTypeCode='C', @pCurrCode ='', @pType='DRINK'
		exec apiGet.SUN_GetSettleItemSet_Diff @pYearMth='201410', @pCompNo=0, @pAgentCodeIn='', @pRollTypeCode='', @pCurrCode='', @pType=''
		exec apiGet.SUN_GetSettleItemSet_Diff '201510', 0, '', '', '', ''
		
	
	*/
	@pYearMth varchar(6),			-- 月分, yyyymm =201609
	@pCompNo int=0,					-- 館代號, e.g. 10=星際, 0=所有館
	@pAgentCodeIn varchar(14)='',	-- 代理Code In '1000010180' =AA1
	@pRollTypeCode varchar(10)='',	-- 'C'=現金, 'S'=股本, 'I'=IOU, 'CI'=公司IOU, 'MI'=月息, ''=所有
	@pCurrCode varchar(3)='',		-- 貨幣 HKD.....  , ''=所有
	@pType varchar(10)=''			-- 類別 'COMMISSION'= 佣金, 'DRINK'= 食津, ''=所有

	
)	
AS
BEGIN
	SET NOCOUNT ON;	
CREATE TABLE #sRateList 
(	wCompNo int,
    wRollTypeCode varchar(10) NULL,
	wPlayType varchar(5) NULL,
	wChipCode varchar(10) NULL,
	wCurrCode varchar(3) NULL,			
	wAgentCodeIn varchar(14) NULL,
	wLvlAgentCodeIn varchar(14) NULL,
	wCommRate NUMERIC(18,6) default 0,
	wDrinkRate NUMERIC(18,6) default 0
)
CREATE NONCLUSTERED INDEX IDX_RateList ON #sRateList (wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode)

	if isnull(@pAgentCodeIn,'')=''
		goto ErrorHandle

    Insert into #sRateList (wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)
			exec spq.GetCommRate 0, @pYearMth, @pAgentCodeIn, @pAgentCodeIn, '', 'Y','N'
	
		
	delete from #sRateList where ( (@pRollTypeCode!='' and wRollTypeCode<>@pRollTypeCode)
									or (@pCurrCode!='' and wCurrCode<>@pCurrCode)
									or (@pCompNo>0    and wCompNo<>@pCompNo)
									)
	
	
	update #sRateList  set wCommRate =wCommRate *10000, 
						   wDrinkRate =wDrinkRate *10000,
						   wChipCode=(case when wChipCode='' then 'HKD' else wChipCode end)



	;with cteDefSet as (
		select 
			wCompNo, 
			wRollTypeCode, 
			isnull(wPlayType,'') as wPlayType, 
			isnull(wChipCode,'') as wChipCode,
			wCurrCode, 
			cast(isnull(max(wCommRate10),0) as numeric(12,6)) as wCommRate, 
			cast(isnull(max(wDrinkRate10),0) as numeric(12,6)) as wDrinkRate			
		from 
			dbo.eSettleItemSet with (nolock)
		where
			wType='D' 	
			and wEffectYearMth<=@pYearMth and (isnull(wExpireYearMth,'')='' or wExpireYearMth>=@pYearMth)
			and wLineGrp=''	
		group by 	
			wCompNo, wRollTypeCode, 
			isnull(wPlayType,'') , 
			isnull(wChipCode,''),
			wCurrCode
	)
	
	select i.wAgentCodeIn, i.wCompNo, i.wRollTypeCode, i.wPlayType, i.wChipCode, i.wCurrCode,
		   cast('COMMISION' as varchar(10)) as wType, 
		   d.wCommRate as wDefault_Rate, i.wCommRate as wCustom_Rate, (d.wCommRate - i.wCommRate) as wDiff_Rate
	from #sRateList i
	inner join 
		cteDefSet d on 
			d.wCompNo=i.wCompNo
			and d.wRollTypeCode=i.wRollTypeCode 
			and d.wPlayType=i.wPlayType 
			and d.wChipCode=i.wChipCode 
			and d.wCurrCode=i.wCurrCode
	where (@pType='' or @pType='COMMISSION')
	union all
	select i.wAgentCodeIn, i.wCompNo, i.wRollTypeCode, i.wPlayType, i.wChipCode, i.wCurrCode,
		   cast('DRINK' as varchar(10)) as wType, 
		   d.wDrinkRate as wDefault_Rate,  i.wDrinkRate as wCustom_Rate, (d.wDrinkRate - i.wDrinkRate) as wDiff_Rate
	from 
		#sRateList i
	inner join 
		cteDefSet d on 
			d.wCompNo=i.wCompNo
			and d.wRollTypeCode=i.wRollTypeCode 
			and d.wPlayType=i.wPlayType 
			and d.wChipCode=i.wChipCode 
			and d.wCurrCode=i.wCurrCode
	where (@pType='' or @pType='DRINK')
	
ErrorHandle:

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList

END
GO
