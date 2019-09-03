SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantSetManila]
(		
	-- exec test.GetSettleInstantSetManila '','6100021253', '201601', 'philip01, philip02'
	-- exec spq.GetSettleInstantSetManila '','3000013387', '201506', 'philip01, philip02'
	-- exec spq.GetSettleInstantSetManila '','', '201504', ''
	@pPlayType varchar(10)='',
	@pAgentCodeIn varchar(14)='',
	@pYearMth varchar(6)='',
	@pLocationGrpLst varchar(100)=''
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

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
			cast(150 as numeric(18,4)) as wCommRate,
			cast(100 as numeric(18,4)) as wCommRate_MI
		return 	
	*/

	CREATE TABLE #sLocationGrpLst
	(	
		wDesc		 NVARCHAR(30),
		wSettleType  VARCHAR(2)	,
		wType		 VARCHAR(15),
		wLocationGrp varchar(15),
		wComboNo	 VARCHAR(5)
	)

	CREATE TABLE #sRateList
	(	
		RowID bigint	IDENTITY(1,1) NOT NULL PRIMARY KEY,
		wLocationGrp	varchar(15),
		wLocationGrpDesc  NVARCHAR(20),
		wDesc			NVARCHAR(30),
		wPlayType		VARCHAR(10),
		wPlayTypeDesc	NVARCHAR(20),
		wChipCode		varchar(10),
		wCurrCode		varchar(3),
		wCommRate		numeric(18,4) default 0,
		wCommRate_MI	numeric(18,4) default 0
	)
	
	CREATE TABLE #sRateList_Special
	(	
		RowID			bigint  IDENTITY(1,1) NOT NULL PRIMARY KEY,
		wLocationGrp	varchar(15),
		wLocationGrpDesc  NVARCHAR(20),
		wPlayType		VARCHAR(10),
		wPlayTypeDesc	NVARCHAR(20),
		wChipCode		varchar(10),
		wCurrCode		varchar(3),
		wCommRate		numeric(18,4) default 0,
		wCommRate_MI	numeric(18,4) default 0
	)
	Create table #sInstantRoll
    (	
        wLocationGrp varchar(15), 
		wPlayType varchar(10),       
        wChipCode nvarchar(10),
        wCurrCode varchar(4)
    );  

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
		   --@sLocationGrp=wLvlAgentCodeIn, 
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
		insert into #sRatelist (wLocationGrp, wLocationGrpDesc, wPlayType, wPlayTypeDesc, wChipCode, wCurrCode, wCommRate, wCommRate_MI)
			select @sLocationGrp, @sLocationGrpDesc, wValue, 
				(case when wValue='LIVE' then N'現場' else N'電話' end) as wPlayTypeDesc,
				wOption, 
				--wLvlAgentCodeIn, 
				wOptType,
				wOptValue/10,
				wOtherValue/10 
			from 
				mSettleInstantSet 
			where 
				wType =@sType 
				and wItemCode ='SYS' -- and (@pPlayType='' or wValue=@pPlayType)
	 
		-- Check Special Settting
		 Select Top 1 @sLvlAgentCodeIn =ltrim(rtrim(wLvlAgentCodeIn)) from  mSettleInstantSet m where wCompNo=0 and 
							wType=@sType and wItemCode='I' 
							and	m.wLvlAgentCodeIn In (Select wLvlAgentCodeIn from mAgentLevel where wAgentCodeIn=@pAgentCodeIn 
														and wEffectYearMth <= @pYearMth and (wExpireYearMth='' or wExpireYearMth>=  @pYearMth))
	 
		 if @sLvlAgentCodeIn <>''
		 begin
			 insert into #sRatelist_Special (wLocationGrp, wLocationGrpDesc, wPlayType, wPlayTypeDesc, wChipCode, wCurrCode, wCommRate, wCommRate_MI)
				select @sLocationGrp, @sLocationGrpDesc, wValue as wPlayType, 
					(case when wValue='LIVE' then N'現場' else N'電話' end) as wPlayTypeDesc,
					ltrim(rtrim(left(wOption,CHARINDEX(',', wOption ,1)-1))) as wChipCode ,
					ltrim(rtrim(right(wOption,len(wOption)- CHARINDEX(',', wOption ,1)))) as wCurrCode, 
					 wOptValue/10 as wCommRate,
					 wOtherValue/10 as wCommRate_MI
				from 
					mSettleInstantSet 
				where 
					wType =@sType 
					and wItemCode ='I' 
					and wLvlAgentCodeIn=@sLvlAgentCodeIn


			update r set r.wCommRate =s.wCommRate,
						 r.wCommRate_MI =s.wCommRate_MI 
			from 
				#sRatelist r
			inner join 
				#sRateList_Special s on s.wPlayType =r.wPlayType 
						and s.wChipCode =r.wChipCode  and s.wCurrCode =r.wCurrCode 
						and s.wLocationGrp =r.wLocationGrp 
		 end
	 	FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc
	END;
	CLOSE grp_cursor;
	DEALLOCATE grp_cursor;

	-- Rolling
	declare @sLocationGrpSet varchar(100)
	Select @sLocationGrpSet=wOptType from dbo.mSettleInstantSet where wType='LocationGrpSet'
	
	if @pAgentCodeIn<>'' 
	begin
		-- Play A
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wShowType, wPlayType, wChipCode, wCurrCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wShowType, wPlayType, wChipCode, wCurrCode from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wCompNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wCompNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		)
		Insert into #sInstantRoll (wLocationGrp, wPlayType, wChipCode, wCurrCode)
				Select c.wLocationGrp, ISNULL(t.wPlayType,''), t.wChipCode, t.wCurrCode
					From cteAllRollTranDtl rd with (nolock)
						inner join mCompany c on c.wCompNo= rd.wCompNo
						Left Join cteAllRollTran t with (nolock) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo				
						Left Join dbo.eRollTranDtlRatio rr with (nolock) on rr.wReferRID = rd.RowID			
						Left Join
							(Select wAgentCodeIn from dbo.eSettleTran with (nolock) where wAgentCodeIn=@pAgentCodeIn and wYearMth =@pYearMth and wSettleType='M' and @sLocationGrpSet like '%'+wLocationGrp +'%') st 
										on st.wAgentCodein = t.wAgentCodeIn
					Where rd.wYear+rd.wMonth = @pYearMth
						  And t.wAgentCodeIn = @pAgentCodeIn
						  and st.wAgentCodeIn is null							
						  And rr.wRollTypeCode In ('C')
						  -- 不包括海外 團 轉碼數
						  And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)    
						  AND ISNULL(t.wShowType,'') in ('', 'E')  -- A Play only
						  and @sLocationGrpSet like '%' +c.wLocationGrp +'%'
					Group by c.wLocationGrp, t.wPlayType, t.wChipCode, t.wCurrCode						 
						Having sum(isnull(rr.wRollRatio,0)) <>0

		-- Play B
		-- B Play / BX 偷食
		/*
		;With cteRolling as (
			Select roll.wTranNo, sum(roll.wRolling) as wRolling 	
				From dbo.eBPlayTranSettle bps
					inner join dbo.eRollTranDtlBPlay rbp with (nolock) on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
					inner join dbo.eBPlayTranDtl bpd with (nolock) on bpd.RowID = rbp.wBPlayTranDtlRID			
					inner join dbo.eRollTranDtl rd with (nolock) on rd.RowID = bps.wRollTranDtlRID
					inner join dbo.eRollTran rt with (nolock) on rt.wTranNo = rd.wTranNo
					inner join dbo.mCompany lc with (nolock) on lc.wCompNo= rt.wCompNo
					inner join dbo.eRollTranDtl roll on roll.wTranNo = rt.wTranNo			
				Where bps.wRollTranYearMth = @pYearMth 
						And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
						And (rt.wAgentCodeIn = @pAgentCodeIn)
						And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
							 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
						And isnull(bpd.wCapitalType,'') In ('C','CM')		-- CASH Only
						And isnull(bps.wSettleInstantTranNo,'')=''
						And isnull(bps.wCapitalCommission,0)<>0	
				Group by roll.wTranNo
		)	
		, cteBPlayComm as (
			Select bpd.wCompNo, bpd.wAgentCodeIn,  'C' as wRollTypeCode, 
				isnull(rt.wTableType,'') as wTableType, rt.wChipCode, rt.wCardCode, bpd.wCapitalCurrCode as wCurr, sum(roll.wRolling) as wRolling,  rd.wFxRateChip, bps.wCommRate, 
				sum(isnull(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp, 
				isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, rt.wPlayType , lc.wLocationGrp
				From dbo.eBPlayTranSettle bps
					inner join dbo.eRollTranDtlBPlay rbp with (nolock) on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
					inner join dbo.eBPlayTranDtl bpd with (nolock) on bpd.RowID = rbp.wBPlayTranDtlRID			
					inner join dbo.eRollTranDtl rd with (nolock) on rd.RowID = bps.wRollTranDtlRID
					inner join dbo.eRollTran rt with (nolock) on rt.wTranNo = rd.wTranNo			
					inner join dbo.mCompany lc with (nolock) on lc.wCompNo= rt.wCompNo
					inner join cteRolling roll on roll.wTranNo=rt.wTranNo
					Left Join mAgent m with (nolock) on m.wAgentCodeIn = rt.wAgentCodeIn			
				Where bps.wRollTranYearMth = @pYearMth 
						And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
						And (rt.wAgentCodeIn = @pAgentCodeIn)
						And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
							 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
						And isnull(bpd.wCapitalType,'') In ('C','CM')		-- CASH Only
						And isnull(bps.wSettleInstantTranNo,'')=''
						And isnull(bps.wCapitalCommission,0)<>0					
				Group by bpd.wCompNo, bpd.wAgentCodeIn, 
							isnull(rt.wTableType,''), rt.wChipCode,  rt.wCardCode, bpd.wCapitalCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, isnull(rt.wShowType, ''), 
							bpd.wBPlayTranRID, rt.wPlayType, lc.wLocationGrp
		)
		*/
		;With cteAllRollTran AS
		(
			Select RowID, wTranNo, wCompNo, wShowType, wPlayType, wTableType, wChipCode, wCardCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wCompNo, wShowType, wPlayType, wTableType, wChipCode, wCardCode from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wFxRateChip from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wFxRateChip  from dbo.eRollTranDtl WITH (nolock)
		), cteBPlayComm as (
			 Select bpd.wCompNo, bps.wBPlayAgentCodeIn as wAgentCodeIn, 'C' as wRollTypeCode, 
				isnull(rt.wTableType,'') as wTableType,	
				isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, rd.wFxRateChip, 
				(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp, 		
				isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, isnull(rt.wCardCode,'') as wCardCode, lc.wLocationGrp
			   From eBPlayTranSettle bps
				 inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				 inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID   
				 inner join cteAllRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
				 inner join cteAllRollTran rt on rt.wTranNo = rd.wTranNo
				 inner join dbo.mCompany lc on lc.wCompNo= rt.wCompNo
				 Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn		
				Where bps.wRollTranYearMth  = @pYearMth 
				  And isnull(bps.wSettleInstantTranNo,'') =''
				  AND bps.wType='MTHCOMM'
				  And ((ISNULL(rt.wShowType,'') IN ('B','BG', 'BE') And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
				  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)	
				  And isnull(bpd.wCapitalType,'') In ('C','CM')
				Group by bpd.wCompNo, bps.wBPlayAgentCodeIn,
						   isnull(rt.wTableType,''), 
				   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
				   isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''), lc.wLocationGrp
		)
		Insert into #sInstantRoll (wLocationGrp, wPlayType, wChipCode, wCurrCode)
			Select bpc.wLocationGrp, bpc.wPlayType, bpc.wChipCode, bpc.wCurr
			from 
				cteBPlayComm bpc
			inner join 
				eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
			group by 
				bpc.wLocationGrp, bpc.wPlayType, bpc.wChipCode, bpc.wCurr
	

	
		Select r.RowID, r.wLocationGrp, r.wLocationGrpDesc, r.wPlayType, r.wPlayTypeDesc, r.wChipCode, r.wCurrCode, r.wCommRate, r.wCommRate_MI
		from #sRateList r
		inner join #sInstantRoll roll on roll.wLocationGrp=r.wLocationGrp and roll.wPlayType=r.wPlayType and roll.wChipCode=r.wChipCode and roll.wCurrCode=r.wCurrCode
		order by r.wLocationGrp, r.wPlayType, r.wChipCode, r.wCurrCode
     end
	 else
	 begin
		Select RowID, wLocationGrp, wLocationGrpDesc, wPlayType, wPlayTypeDesc, wChipCode, wCurrCode, wCommRate, wCommRate_MI
		from #sRateList 		
		order by wLocationGrp, wPlayType, wChipCode, wCurrCode
	 end

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
			DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sRateList_Special') IS NOT NULL
			DROP TABLE #sRateList_Special 
	IF OBJECT_ID('tempdb..#sLocationGrpLst')  IS NOT NULL
			DROP TABLE #sLocationGrpLst
	IF OBJECT_ID('tempdb..#sInstantRoll')  IS NOT NULL
			DROP TABLE #sInstantRoll
END
SET ANSI_NULLS ON
GO
