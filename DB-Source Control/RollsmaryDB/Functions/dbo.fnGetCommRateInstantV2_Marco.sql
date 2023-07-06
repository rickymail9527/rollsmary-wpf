SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE function [dbo].[fnGetCommRateInstantV2_Marco]
(
	 /*
		Select * from dbo.fnGetCommRateInstantV2('1000011081','201101')      -- Korea Line Agent
		Select * from dbo.fnGetCommRateInstantV2('1000026517','201704', 'I')		 -- A Line Agent
		Select * from dbo.fnGetCommRateInstantV2('1000017673','201101')		 -- G Line Agent
	*/
	/*
		@pSettleType :
			** 卡卡灣, 馬尼拉, 越南 己轉獨立Setting
			I  - 即出設定 
			MI - 月結即出設定
			---
			CG - 即出設定 (卡卡灣)
			MA - 即出設定 (馬尼拉)
			VN - 即出設定 (越南)
			---
			C - Elite會員卡, 即出設定

		---------------------
		mSettleInstantSet - wItemCode :
			'SYS' > 'D' > 'I'	(System Default, User Default, Individual Set)
	*/
	-- 
	@pAgentCodeIn varchar(14),
	@pEffectYearMth varchar(6),
	@pSettleType varchar(2) = 'I'
)
RETURNS
@sList Table
(
	wCompNo			INT, 
	wCName			NVARCHAR(30), 
	wCommRate		NUMERIC(18,6) default 0,
	wDrinkRate		NUMERIC(18,6) default 0,
	wCommRate_MI	NUMERIC(18,6) default 0,
	wItemCode		VARCHAR(15)	
)
AS
BEGIN
     DECLARE @sCompList  TABLE 
    (
    	wCompNo			INT,
		wCommRate		NUMERIC(18,6) default 0,
		wDrinkRate		NUMERIC(18,6) default 0,
		wCommRate_MI	NUMERIC(18,6) default 0,
		wItemCode		VARCHAR(15)
    );
    declare @sCommRate NUMERIC(18,6)
	declare @sCount int
	declare @sItemCode varchar(40)
	declare @sLineGrp nvarchar(10)
	declare @sDrinkRate NUMERIC(18,6)
	declare @sCommRate_MI NUMERIC(18,6)

	Select @sLineGrp=wLineGrp from mAgent where wAgentCodeIn=@pAgentCodeIn and wType='AGENT'


	-- Set For Default Value
	Select @sCommRate = wValue, @sCommRate_MI=wOtherValue from mSettleInstantSet where wCompNo=0 and wType='CommRate' and wItemCode='SYS' and wSettleType = @pSettleType
	Select @sDrinkRate = wValue from mSettleInstantSet where wCompNo=0 and wType='DrinkRate' and wItemCode='SYS' and wSettleType = @pSettleType
	
	insert into @sCompList (wCompNo, wCommRate, wDrinkRate, wCommRate_MI, wItemCode)
		Select wCompNo, @sCommRate, @sDrinkRate, @sCommRate_MI, 'SYS' from mCompany where wStatus='A' and wCompNo<>95 order by wSortSeq

	---------------------------------------
	-- Special for Korea with Line A
	
	select @sCount=count(*) from mAgentLevel 
		where wAgentCodeIn=@pAgentCodeIn and wLvlAgentCodein=(SELECT wValue FROM mSysTable WHERE wItemCode = 'SETTLE_INSTANT_SPECIAL_CHECK') and wEffectYearMth <=@pEffectYearMth 
								and (wExpireYearMth='' or wExpireYearMth>= @pEffectYearMth)
	if isnull(@sCount,0)>0	
		set @sItemCode='I'
	else
		set @sItemCode='D'

	update c set wCommRate=cast(m.wValue as NUMERIC(18,6)),
				 wCommRate_MI =cast(m.wOtherValue as NUMERIC(18,6)),
				 wItemCode = @sItemCode
	from 
		@sCompList c 
	inner join 
		mSettleInstantSet m on m.wCompNo=c.wCompNo
	where 
		m.wType='CommRate' 
		and m.wItemCode=@sItemCode 
		and CHARINDEX(@sLineGrp, m.wOption ,1)>0 
		AND m.wSettleType = @pSettleType

	
	-- CommRate, I, in Normal  個別
	if @sItemCode='D'
	begin
		update c set wCommRate=cast(m.wValue as NUMERIC(18,6)),
				 wCommRate_MI =cast(m.wOtherValue as NUMERIC(18,6)),
				 wItemCode = @sItemCode
		from 
			@sCompList c 
		inner join 
			mSettleInstantSet m on m.wCompNo=c.wCompNo
		where 
			m.wType='CommRate' 
			and m.wItemCode='I'			
			AND wLvlAgentCodeIn=@pAgentCodeIn
			AND m.wSettleType = @pSettleType
	end

	--update c set wDrinkRate=cast(m.wValue as NUMERIC(18,6))
	--from @sCompList c 
	--	left join mSettleInstantSet m on m.wCompNo=c.wCompNo
	--		where wType='DrinkRate' and m.wItemCode=@sItemCode and CHARINDEX(@sLineGrp, m.wOption ,1)>0 AND m.wSettleType = @pSettleType

	insert into @sList (wCompNo, wCName, wCommRate, wDrinkRate, wCommRate_MI, wItemCode)
		Select c.wCompNo, m.wCName, (wCommRate/10) as wCommRate, (wDrinkRate/10) as wDrinkRate,	(wCommRate_MI/10) as wCommRate_MI, c.wItemCode
		from 
			@sCompList c 
		left join 
			mCompany m on m.wCompNo=c.wCompNo
		WHERE m.wCompNo NOT IN (SELECT wCompNo FROM dbo.mCompany m WHERE m.wLocationGrp IN ('philip01', 'philip02', 'viet01'))
		ORDER by m.wSortSeq 
	return
END
GO
