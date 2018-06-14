SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSettleInstantSetManila]
(		
	-- exec dbo.spqGetSettleInstantSetManila '','', '201504', 'philip02'
	-- exec dbo.spqGetSettleInstantSetManila '','', '201504', ''
	@pPlayType varchar(10)='',
	@pAgentCodeIn varchar(14)='',
	@pYearMth varchar(6)='',
	@pLocationGrpLst varchar(100)=''
)	

AS
BEGIN

	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	
	-- edmx
	/*
		Select		 
		cast(999 as bigint) as RowID, 
		cast('' as varchar(15)) as wLocationGrp, 
		cast('' as nvarchar(20)) as wLocationGrpDesc,
		cast('324' as varchar(10)) as wPlayType,
		cast('432' as NVARCHAR(20)) as wPlayTypeDesc, 
		cast('432' as varchar(10)) as wChipCode, 
		cast('343' as varchar(5)) as wCurrCode, 
		cast(150 as numeric(18,4)) as wCommRate
	
		return 	
	*/

	CREATE TABLE #sLocationGrpLst
	(	
		wDesc		 NVARCHAR(30),
		wSettleType  VARCHAR(2)	,
		wType		 VARCHAR(15),
		wLocationGrp varchar(15),
		wComboNo	 VARCHAR(5)	--COLLATE Chinese_Taiwan_Stroke_CI_AS
	)

	CREATE TABLE #sRateList
	(	
		RowID bigint  IDENTITY(1,1) NOT NULL PRIMARY KEY,
		wLocationGrp varchar(15),
		wLocationGrpDesc  NVARCHAR(20),
		wDesc		  NVARCHAR(30),
		wPlayType	  VARCHAR(10),
		wPlayTypeDesc NVARCHAR(20),
		wChipCode varchar(10),
		wCurrCode varchar(3),
		wCommRate     numeric(18,4) default 0
	)
	
	CREATE TABLE #sRateList_Special
	(	
		RowID			bigint  IDENTITY(1,1) NOT NULL PRIMARY KEY,
		wLocationGrp varchar(15),
		wLocationGrpDesc  NVARCHAR(20),
		wPlayType		VARCHAR(10),
		wPlayTypeDesc	NVARCHAR(20),
		wChipCode varchar(10),
		wCurrCode varchar(3),
		wCommRate		numeric(18,4) default 0
	)
	declare @sLvlAgentCodeIn varchar(14)
	set @sLvlAgentCodeIn=''


	declare @sSettleType varchar(200)
	declare @sLocationGrp varchar(200)
	declare @sLocationGrpDesc nvarchar(20)
	declare @sDesc nvarchar(200)
	declare @sType varchar(200)
	declare @sComboNo varchar(200)
	
	
	select @sDesc=wDesc, 
		   @sSettleType=wValue, 
		   @sType=wOption, 
		  -- @sLocationGrp=wLvlAgentCodeIn, 
		   @sLocationGrp=wOptType, 
		   @sComboNo=wOptValue
	from mSettleInstantSet where wType ='LocationGrpSet' 

	insert into  #sLocationGrpLst (wDesc, wSettleType, wType, wLocationGrp, wComboNo )
	 select a.item , b.item, c.item, d.item, e.item from dbo.fnSplitN(@sDesc,',') as a 
		   inner join dbo.fnSplit(@sSettleType, ',') as b on a.RowID=b.RowID
		   inner join dbo.fnSplit(@sType,  ',')  as c on a.RowID=c.RowID
		   inner join dbo.fnSplit(@sLocationGrp,  ',') as d on a.RowID=d.RowID
		   inner join dbo.fnSplit(@sComboNo, ',') as e on a.RowID=e.RowID


	set @sType =''
	set @sLocationGrp =''
	set @sLocationGrpDesc =''
	DECLARE grp_cursor CURSOR FOR
		SELECT wType, wLocationGrp, wDesc From  #sLocationGrpLst where (@pLocationGrpLst='' or @pLocationGrpLst like '%'+wLocationGrp +'%')
	OPEN grp_cursor;
	FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc
	WHILE @@FETCH_STATUS = 0
	BEGIN	
		-- Default
		insert into #sRatelist (wLocationGrp, wLocationGrpDesc, wPlayType, wPlayTypeDesc, wChipCode, wCurrCode, wCommRate)
			select @sLocationGrp, @sLocationGrpDesc, wValue, 
				(case when wValue='LIVE' then N'現場' else N'電話' end) as wPlayTypeDesc,
				wOption, 
				--wLvlAgentCodeIn, 
				wOptType,
				wOptValue/10 
				from mSettleInstantSet 
				where wType =@sType and wItemCode ='SYS' -- and (@pPlayType='' or wValue=@pPlayType)
	 
		-- Check Special Settting
		 Select Top 1 @sLvlAgentCodeIn =ltrim(rtrim(wLvlAgentCodeIn)) from  mSettleInstantSet m where wCompNo=0 and 
							wType=@sType and wItemCode='I' 
							and	m.wLvlAgentCodeIn In (Select wLvlAgentCodeIn from mAgentLevel where wAgentCodeIn=@pAgentCodeIn 
														and wEffectYearMth <= @pYearMth and (wExpireYearMth='' or wExpireYearMth>=  @pYearMth))
	 
		 if @sLvlAgentCodeIn <>''
		 begin
			 insert into #sRatelist_Special (wLocationGrp, wLocationGrpDesc, wPlayType, wPlayTypeDesc, wChipCode, wCurrCode, wCommRate)
				select @sLocationGrp, @sLocationGrpDesc, wValue as wPlayType, 
					(case when wValue='LIVE' then N'現場' else N'電話' end) as wPlayTypeDesc,
					ltrim(rtrim(left(wOption,CHARINDEX(',', wOption ,1)-1))) as wChipCode ,
					ltrim(rtrim(right(wOption,len(wOption)- CHARINDEX(',', wOption ,1)))) as wCurrCode, 
					 wOptValue/10 as wCommRate
					from mSettleInstantSet 
					where wType =@sType and wItemCode ='I' and wLvlAgentCodeIn=@sLvlAgentCodeIn


			update r set r.wCommRate =s.wCommRate 
			from #sRatelist r
			inner join #sRateList_Special s on s.wPlayType =r.wPlayType 
						and s.wChipCode =r.wChipCode  and s.wCurrCode =r.wCurrCode 
						and s.wLocationGrp =r.wLocationGrp 
		 end
	 	FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc
	END;
	CLOSE grp_cursor;
	DEALLOCATE grp_cursor;

	Select RowID, wLocationGrp, wLocationGrpDesc, wPlayType, wPlayTypeDesc, wChipCode, wCurrCode, wCommRate
	from #sRateList order by wLocationGrp, wPlayType, wChipCode, wCurrCode

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
			DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sRateList_Special') IS NOT NULL
			DROP TABLE #sRateList_Special 
	IF OBJECT_ID('tempdb..#sLocationGrpLst')  IS NOT NULL
			DROP TABLE #sLocationGrpLst

END
SET ANSI_NULLS ON



GO
