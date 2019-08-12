SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SettleItemSetCreate]
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pRowCompNo int,
	@pPeriodCodeIn nvarchar(20),
	@pAgentCodeIn varchar(18),
	@pUpdBy bigint,
	@pUpdDt datetime 
	/*
		exec [test].[SettleItemSetCreate] 0	,'', 36, '36_201506_00', '3600020012', '1000000000', '2016-09-12 02:41:08.880'
	*/
AS 
--SET NOCOUNT ON 
--SET XACT_ABORT ON  
	
--BEGIN TRAN t1

	declare @vProc nvarchar(50) = 'spa.SettleItemSetCreate'

	declare @vAddNew int, @vSettleItemSetRowID bigint, @vRowID bigint
	declare @vEffectYearMth varchar(6);
	declare @vAgentCodeIn01 varchar(14), @vAgentCodeIn02 varchar(14), @vAgentCodeIn03 varchar(14), @vAgentCodeIn04 varchar(14), 
		@vAgentCodeIn05 varchar(14), @vAgentCodeIn06 varchar(14), @vAgentCodeIn07 varchar(14),@vAgentCodeIn08 varchar(14), @vAgentCodeIn09 varchar(14), @vAgentCodeIn10 varchar(14),
		@vAgentLevel01 int,	@vAgentLevel02 int, @vAgentLevel03 int, @vAgentLevel04 int,
		@vAgentLevel05 int, @vAgentLevel06 int, @vAgentLevel07 int, @vAgentLevel08 int, @vAgentLevel09 int, @vAgentLevel10 int
	declare @vIntroducerCodeIn01 varchar(14)='', @vIntroducerCodeIn02 varchar(14) = '';
	declare @vCompCodeIn varchar(10) = '';
	declare @vAgentRid bigint, @vAgentLineGrp nvarchar(10) = '', @vSetLineGrp nvarchar(10), @vShareGrp NVARCHAR(10), @vAgentCodeIn_ShareGrp VARCHAR(14);
	declare	@wCompCommRate NUMERIC(18,4) , @wCommRate01 NUMERIC(18,4) , @wCommRate02 NUMERIC(18,4) , @wCommRate03 NUMERIC(18,4) , 
		@wCommRate04 NUMERIC(18,4) , @wCommRate05 NUMERIC(18,4) , @wCommRate06 NUMERIC(18,4) , @wCommRate07 NUMERIC(18,4) ,@wCommRate08 NUMERIC(18,4) , @wCommRate09 NUMERIC(18,4) , @wCommRate10 NUMERIC(18,4) ,
		@wIntroCommRate01 NUMERIC(18,4) ,	@wIntroCommRate02 NUMERIC(18,4) , @wCompDrinkRate NUMERIC(18,4) ,
		@wDrinkRate01 NUMERIC(18,4) , @wDrinkRate02 NUMERIC(18,4) , @wDrinkRate03 NUMERIC(18,4) , @wDrinkRate04 NUMERIC(18,4) , @wDrinkRate05 NUMERIC(18,4) ,
		@wDrinkRate06 NUMERIC(18,4) , @wDrinkRate07 NUMERIC(18,4) , @wDrinkRate08 NUMERIC(18,4) , @wDrinkRate09 NUMERIC(18,4) , @wDrinkRate10 NUMERIC(18,4) ,  
		@wIntroDrinkRate01 NUMERIC(18,4) , @wIntroDrinkRate02 NUMERIC(18,4),		
		@wSettleCurrCode varchar(3);		
	declare @sLocationGrp varchar(15)
	DECLARE @sDrinkRate DECIMAL(18,4)
	--------------------------------------------------------------------------------------------------
	--SET @vEffectYearMth = dbo.fnGetPeriodCodeInYearMth(@pPeriodCodeIn, 'N', 'N');
	SET @vEffectYearMth = substring(@pPeriodCodeIn, charindex('_',@pPeriodCodeIn)+1,6);	 
	Declare @sYearMth	VARCHAR(6)
	DECLARE @sFxRate	NUMERIC(12,6)
	DECLARE @sDate		DATETIME
	DECLARE @sCurrCode	VARCHAR(3)

	SET @sDate = convert(date , GETDATE())

	CREATE TABLE #sCompList 
    (
    	wCompNo int,
		wCurrCode varchar(3),
		wLocationGrp varchar(15),
		wSortSeq int
    );

	CREATE TABLE #sCompRollTypeList 
    (
		RowID int,
    	wCompNo int,
		wCurrCode varchar(3),
		wRollTypeCode varchar(5),
		wPeriodCodeIn nvarchar(20),
		wIsUseLocalCurr char(1)
    );
	
	-- check company exist
	if exists(select RowID from mAgent where wAgentCodeIn='1000000000') begin
		set @vCompCodeIn='1000000000';
	end

	-- check Agent exist
	SET @vSetLineGrp = '';
	select @vAgentRid=RowID, @vAgentLineGrp=wLineGrp, @vShareGrp = wShareGrp from mAgent where wAgentCodeIn=@pAgentCodeIn

	--SELECT TOP 1 @vAgentCodeIn_ShareGrp = wAgentCodeIn 
	--FROM dbo.mAgent ma
	--WHERE ma.wAgentCode_Old = @vShareGrp
	SELECT '1'
	if (@vAgentRid = null) 
	BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'AgentCode Not Exists'
		raiserror (@pErrMessage, 11, 1)	
	end
	else begin		
		if exists(select wSettleExcludeLineGrp from mCompanyLineGrp g where g.wLineGrp = '' And
				  (g.wEffectYearMth <= @vEffectYearMth And (g.wExpireYearMth = '' Or g.wExpireYearMth >= @vEffectYearMth)) And
				   g.wSettleExcludeLineGrp like '%'+@vAgentLineGrp+'%') begin
			set @vSetLineGrp = @vAgentLineGrp;
		end		
	end
	
	-- get AgentCodeIn of each level but skip ShareGrp Type
	;with AgentLevel as (
		select wAgentCodeIn, [1], [2], [3], [4], [5], [6], [7], [8], [9], [10]
			from (
					select wAgentCodeIn, wExpireYearMth, wLvlAgentCodeIn, wIsShareGrp, 
						(wAgentLevel-isnull(wShareLevel,0)) as wAgentLevelSet From mAgentLevel
						where wAgentCodeIn = @pAgentCodeIn and wExpireYearMth = '' And isnull(wIsShareGrp,'') != 'Y'
					) as p
			pivot (min(wLvlAgentCodeIn) for wAgentLevelSet in ([1], [2], [3], [4], [5], [6], [7], [8], [9], [10])) as pLevel
			
		)
	, AgentLevel01 as (
		select wAgentCodeIn, [101], [102], [103], [104], [105], [106], [107], [108], [109], [110]
			from (
					select  wAgentCodeIn, wExpireYearMth, wIsShareGrp, 
						wAgentLevel, 100+(wAgentLevel-isnull(wShareLevel,0)) as wAgentLevelSet From mAgentLevel	
						where wAgentCodeIn = @pAgentCodeIn and wExpireYearMth = '' And isnull(wIsShareGrp,'') != 'Y'
					) as p
			pivot (min(wAgentLevel) for wAgentLevelSet in ([101], [102], [103], [104], [105], [106], [107], [108], [109], [110])) as pLevel				
		)
	select @vAgentCodeIn01 = isnull([1],''), @vAgentCodeIn02 = isnull([2],''), @vAgentCodeIn03 = isnull([3],''), @vAgentCodeIn04 = isnull([4],''), 
		   @vAgentCodeIn05 = isnull([5],''), @vAgentCodeIn06 = isnull([6],''), @vAgentCodeIn07 = isnull([7],''), @vAgentCodeIn08 = isnull([8],''),
		   @vAgentCodeIn09 = isnull([9],''),@vAgentCodeIn10 = isnull([10],''),
		   @vAgentLevel01 = [101], @vAgentLevel02 = [102], @vAgentLevel03 = [103], @vAgentLevel04 = [104], @vAgentLevel05 = [105],
		   @vAgentLevel06 = [106], @vAgentLevel07 = [107], @vAgentLevel08 = [108], @vAgentLevel09 = [109], @vAgentLevel10 = [110]
		From Agentlevel a Left Join AgentLevel01 b on a.wAgentCodeIn=b.wAgentCodeIn
		
	-- if agentCodeIn01 is empty, return
	if @vAgentCodeIn01 is null or @vAgentCodeIn01='' begin
		set @pRtnCode = 0
	    set @pErrMessage = 'OK'
		return 0
	end

	-- Switch the current agentCodeIn to location 10
	if @vAgentCodeIn10 = '' begin	
		if @vAgentCodeIn03 = @pAgentCodeIn And (@vAgentLevel03 - @vAgentLevel02)=1 begin			
			-- if same sharelevel
			set @vAgentCodeIn10 = @vAgentCodeIn03
			set @vAgentLevel10 = @vAgentLevel03
			set @vAgentCodeIn03 = ''
			set @vAgentLevel03 = null;
		end		
		if @vAgentCodeIn04 = @pAgentCodeIn begin
			set @vAgentCodeIn10 = @vAgentCodeIn04
			set @vAgentLevel10 = @vAgentLevel04
			set @vAgentCodeIn04 = ''
			set @vAgentLevel04 = null;
		end
		if @vAgentCodeIn05 = @pAgentCodeIn begin
            set @vAgentCodeIn10 = @vAgentCodeIn05
            set @vAgentLevel10 = @vAgentLevel05
			set @vAgentCodeIn05 = ''; 
			set @vAgentLevel05 = null;                   
		end
		if @vAgentCodeIn06 = @pAgentCodeIn begin
            set @vAgentCodeIn10 = @vAgentCodeIn06 
            set @vAgentLevel10 = @vAgentLevel06
			set @vAgentCodeIn06 = '';
			set @vAgentLevel06 = null;
		end
		if @vAgentCodeIn07 = @pAgentCodeIn begin
			set @vAgentCodeIn10 = @vAgentCodeIn07
			set @vAgentLevel10 = @vAgentLevel07
			set @vAgentCodeIn07 = ''
			set @vAgentLevel07 = null;
		end
		if @vAgentCodeIn08 = @pAgentCodeIn begin
            set @vAgentCodeIn10 = @vAgentCodeIn08
            set @vAgentLevel10 = @vAgentLevel08
			set @vAgentCodeIn08 = ''; 
			set @vAgentLevel08 = null;                   
		end
		if @vAgentCodeIn09 = @pAgentCodeIn begin
            set @vAgentCodeIn10 = @vAgentCodeIn09 
            set @vAgentLevel10 = @vAgentLevel09
			set @vAgentCodeIn09 = '';
			set @vAgentLevel09 = null;
		end
	end

	--------------------------------------------------------------------------------------------------
	-- Process Add eSettleItemSet (start the loop to CREATE SettleItemSet Record)
	declare @cCompNo int, @cPeriodCodeIn varchar(14), @cRollTypeCode varchar(5), @cCurrCode varchar(3)
	Declare @sUpperAgentCodeInStr nvarchar(1000), @sIsUseLocalCurr char(1)
	----
	-- Set comp list to insert eSettleItemSet, HKD & CNY
	insert into #sCompList
	select wCompNo, 'HKD', wLocationGrp, wSortSeq from mCompany where wStatus='A' And wCompNo Not In (Select wCompNo FROM  dbo.fnGetManilaCompNo()) order by wSortSeq

	insert into #sCompList
	select wCompNo, 'CNY', wLocationGrp, wSortSeq from mCompany where wStatus='A' And wCompNo Not In (Select wCompNo FROM  dbo.fnGetManilaCompNo()) And wLocationGrp = 'mac01' order by wSortSeq
	----

	--declare cuComp cursor for 
	--	select wCompNo, wCurrCode from #sCompList 			
	--open cuComp
	--fetch next from cuComp into @cCompNo, @cCurrCode 
	--while @@FETCH_STATUS = 0 begin
	--	SET @cPeriodCodeIn = CONCAT(@cCompNo, substring(@pPeriodCodeIn, CHARINDEX('_', @pPeriodCodeIn), @cCompNo));
	--	SET @sLocationGrp = (Select wLocationGrp From mCompany Where wCompNo = @cCompNo)
	--	SET @sUpperAgentCodeInStr = (Select wValue From mSysTable Where wItemCode = 'LINE_SETTLE_USE_LOCALCURR' And wLocationGrp=@sLocationGrp)
	--	SET @sIsUseLocalCurr = 'N';

	--	-- Set to Local Currency if the exlude line
	--	IF (isnull(@sUpperAgentCodeInStr,'') !='' And
	--			(Select count(*) from mAgentLevel Where wAgentCodeIn = @pAgentCodeIn And wLvlAgentCodeIn In 
	--				(SELECT item as wUpperAgentCodeIn FROM dbo.fnSplit(@sUpperAgentCodeInStr,',') Where item!='')) > 0) BEGIN
	--		SET @sIsUseLocalCurr = 'Y';
	--	END
		----
		insert into #sCompRollTypeList
		select 
			ROW_NUMBER() OVER (order by wSortSeq),
			mc.wCompNo, 
			wCurrCode,
			wRollTypeCode,
			CONCAT(mc.wCompNo, substring(@pPeriodCodeIn, CHARINDEX('_', @pPeriodCodeIn), mc.wCompNo)) as wPeriodCodeIn,
			case when 
				(isnull(ms.wValue, '') != '' And
				(Select count(*) from mAgentLevel Where wAgentCodeIn = @pAgentCodeIn And wLvlAgentCodeIn In 
				(SELECT item as wUpperAgentCodeIn FROM dbo.fnSplit(ms.wValue,',') Where item!='')) > 0) then 'Y' else 'N' End as wIsUseLocalCurr
		from #sCompList mc
		inner join mRollType mr
			on mr.wCompNo = mc.wCompNo
		left join mSysTable ms
			on ms.wLocationGrp = mc.wLocationGrp
			and ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR'
		where 
			mr.wStatus = 'A'
		order by wSortSeq
--select 'A', * from #sCompRollTypeList; goto spreturn;
		--declare cuRollType cursor for
		--	select wCompNo, wCurrCode, wRollTypeCode, wPeriodCodeIn, wIsUseLocalCurr from #sCompRollTypeList
		--open cuRollType
		--fetch next from cuRollType into @cCompNo, @cCurrCode, @cRollTypeCode, @cPeriodCodeIn, @sIsUseLocalCurr
		--while @@FETCH_STATUS = 0 begin
		--select * from #sCompRollTypeList return;

		declare @sLoopStart int = 0,
				@sLoopCount INT = (
				SELECT COUNT(*)
				FROM #sCompRollTypeList
				)
		WHILE (@sLoopStart < @sLoopCount)
		BEGIN

			select 
				@cCompNo = wCompNo,
				@cCurrCode = wCurrCode,
				@cRollTypeCode = wRollTypeCode,
				@cPeriodCodeIn = wPeriodCodeIn,
				@sIsUseLocalCurr = wIsUseLocalCurr
			from #sCompRollTypeList where RowID = @sLoopStart+1;
			
			---Start find out the default setting from eSettleItemDrinkSet----------------------
			SET @sDrinkRate = NULL

			SELECT TOP 1 @sDrinkRate = esids.wDefaultPoint 
			FROM dbo.eSettleItemDrinkSet esids
			WHERE --esids.wAgentCodeIn = @vAgentCodeIn_ShareGrp
				--AND 
				wShareGrp = @vShareGrp
				AND esids.wCompNo = @cCompNo
				
			---End ----------------------
			
			set @vAddNew = 0; 
			-- Find Current Period of Agent Setting, if Exist, set to Edit Mode, otherwise, AddNew Mode
			set @vSettleItemSetRowID = NULL
			set @vSettleItemSetRowID = (
				select RowID from eSettleItemSet 
					where wCompNo=@cCompNo and wSettleType = 'M' and wType= 'I'
					and wRollTypeCode = @cRollTypeCode and wPeriodCodeIn = @cPeriodCodeIn 
					and wAgentCodeIn = @pAgentCodeIn and wCurrCode = @cCurrCode )
				
			-- Find the Previous Period of Agent Setting for default value
			if @vSettleItemSetRowID is null begin
				set @vAddNew = 1
				set @vRowID = null
			--	select top 1 @vRowID = RowID, @wCompCommRate = wCompCommRate, @wCommRate01 = wCommRate01, @wCommRate02 = wCommRate02, @wCommRate03 = wCommRate03,
			--		  @wCommRate04 = wCommRate04, @wCommRate05 = wCommRate05, @wCommRate06 = wCommRate06, @wCommRate07 = wCommRate07, 
			--		  @wCommRate08 = wCommRate08, @wCommRate09 = wCommRate09, @wCommRate10 = wCommRate10, 
			--		  @wIntroCommRate01 = wIntroCommRate01, @wIntroCommRate02 = wIntroCommRate02,
			--		  @wCompDrinkRate = wCompDrinkRate, @wDrinkRate01 = wDrinkRate01, @wDrinkRate02 = wDrinkRate02, @wDrinkRate03 = wDrinkRate03,
			--		  @wDrinkRate04 = wDrinkRate04, @wDrinkRate05 = wDrinkRate05,  @wDrinkRate06 = wDrinkRate06, @wDrinkRate07 = wDrinkRate07,
			--		  @wDrinkRate08 = wDrinkRate08, @wDrinkRate09 = wDrinkRate09, @wDrinkRate10 = wDrinkRate10,
			--		  @wIntroDrinkRate01 = wIntroDrinkRate01, @wIntroDrinkRate02 = wIntroDrinkRate02,
			--		  @wSettleCurrCode = wSettleCurrCode
			--	from eSettleItemSet 
			--	where wCompNo=@cCompNo and wSettleType = 'M' and wType= 'I' 
			--		and wRollTypeCode = @cRollTypeCode and wPeriodCodeIn < @cPeriodCodeIn And wAgentCodeIn = @pAgentCodeIn
			--		and wCurrCode = @cCurrCode
			--	order by wPeriodCodeIn desc
				
				-- Find Default Setting if not found
				--if @vRowID is null begin		
				
					
					SELECT TOP 1 @wDrinkRate01, @wDrinkRate02,@wDrinkRate03, @wDrinkRate04, @wDrinkRate05,@wDrinkRate06, @wDrinkRate07, @wDrinkRate08,@wDrinkRate09, @wDrinkRate10, @sDrinkRate,
						wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05,wDrinkRate06, wDrinkRate07, wDrinkRate08,wDrinkRate09, wDrinkRate10
					from eSettleItemSet WITH(INDEX(PK_TypeComp))
					where wType= 'D' And wCompNo=@cCompNo And wSettleType = 'M' 
						and wRollTypeCode = @cRollTypeCode and wLineGrp = @vSetLineGrp						
						and (wEffectYearMth <= @vEffectYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @vEffectYearMth))
						and wCurrCode = @cCurrCode
					order by wPeriodCodeIn desc
					
					select top 1 
						  @vRowID = RowID, @wCompCommRate = wCompCommRate, @wCommRate01 = wCommRate01, 
						  @wCommRate02 = (CASE WHEN @vAgentCodeIn02 != ''
											THEN wCommRate02+ (CASE WHEN @vAgentCodeIn10 = '' THEN wCommRate03+ 
												 wCommRate04+ wCommRate05+ wCommRate06+ wCommRate07+ 
												 isnull(wCommRate08, 0)+ isnull(wCommRate09, 0)+ isnull(wCommRate10, 0) ELSE 0 END)
										  ELSE 0 END),
						  @wCommRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wCommRate03 ELSE 0 END),
						  @wCommRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wCommRate04 ELSE 0 END), 
						  @wCommRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wCommRate05 ELSE 0 END), 
						  @wCommRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wCommRate06 ELSE 0 END), 
						  @wCommRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wCommRate07, 0) ELSE 0 END), 
						  @wCommRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wCommRate08, 0)ELSE 0 END), 
						  @wCommRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wCommRate09, 0) ELSE 0 END), 
						  @wCommRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 
											 (CASE WHEN @vAgentCodeIn02 = '' THEN wCommRate02 ELSE 0 END) +
											 (CASE WHEN @vAgentCodeIn03 = '' THEN wCommRate03 ELSE 0 END) +
											 (CASE WHEN @vAgentCodeIn04 = '' THEN wCommRate04 ELSE 0 END) +
											 (CASE WHEN @vAgentCodeIn05 = '' THEN wCommRate05 ELSE 0 END) +
											 (CASE WHEN @vAgentCodeIn06 = '' THEN wCommRate06 ELSE 0 END) +
											 (CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wCommRate07, 0) ELSE 0 END) +
											 (CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wCommRate08, 0) ELSE 0 END) +
											 (CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wCommRate09, 0) ELSE 0 END) +
											 wCommRate10
										  ELSE 0 END),
						  @wIntroCommRate01 = wIntroCommRate01, @wIntroCommRate02 = wIntroCommRate02,
						  @wCompDrinkRate = wCompDrinkRate, @wDrinkRate01 = wDrinkRate01, 
						  @wDrinkRate02 = (CASE WHEN @vAgentCodeIn02 != ''
											THEN wDrinkRate02
												+ (CASE WHEN @vAgentCodeIn10 = '' THEN wDrinkRate03
												+ wDrinkRate04+ wDrinkRate05+ wDrinkRate06+ wDrinkRate07 
												+ wDrinkRate08+ wDrinkRate09+ (CASE WHEN (@sDrinkRate IS NOT NULL) THEN @sDrinkRate ELSE wDrinkRate10 END ) 
												ELSE 0 END)
										   ELSE 0 END),	
						  @wDrinkRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wDrinkRate03 ELSE 0 END),
						  @wDrinkRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wDrinkRate04 ELSE 0 END),
						  @wDrinkRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wDrinkRate05 ELSE 0 END),
						  @wDrinkRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wDrinkRate06 ELSE 0 END),
						  @wDrinkRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wDrinkRate07, 0) ELSE 0 END),
						  @wDrinkRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wDrinkRate08, 0) ELSE 0 END),
						  @wDrinkRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wDrinkRate09, 0) ELSE 0 END),
						  @wDrinkRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 		  
											  (CASE WHEN @vAgentCodeIn02 = '' THEN wDrinkRate02 ELSE 0 END) +
											  (CASE WHEN @vAgentCodeIn03 = '' THEN wDrinkRate03 ELSE 0 END) +
											  (CASE WHEN @vAgentCodeIn04 = '' THEN wDrinkRate04 ELSE 0 END) +
											  (CASE WHEN @vAgentCodeIn05 = '' THEN wDrinkRate05 ELSE 0 END) +
											  (CASE WHEN @vAgentCodeIn06 = '' THEN wDrinkRate06 ELSE 0 END) +
											  (CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wDrinkRate07, 0) ELSE 0 END) +
											  (CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wDrinkRate08, 0) ELSE 0 END) +
											  (CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wDrinkRate09, 0) ELSE 0 END) +
											  (CASE WHEN (@sDrinkRate IS NOT NULL) THEN @sDrinkRate ELSE wDrinkRate10 END )
										   ELSE 0 END),
						  @wIntroDrinkRate01 = wIntroDrinkRate01, @wIntroDrinkRate02 = wIntroDrinkRate02,
						  @wSettleCurrCode = (CASE WHEN @sIsUseLocalCurr = 'Y' THEN null ELSE wSettleCurrCode END)  -- Set to Local Currency if the exlude line
					from eSettleItemSet WITH(INDEX(PK_TypeComp))
					where wType= 'D' And wCompNo=@cCompNo And wSettleType = 'M' 
						and wRollTypeCode = @cRollTypeCode and wLineGrp = @vSetLineGrp						
						and (wEffectYearMth <= @vEffectYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @vEffectYearMth))
						and wCurrCode = @cCurrCode
					order by wPeriodCodeIn desc
								
					-- CREATE Default record
					if @vRowID is null BEGIN
						SELECT '3'
						set @wCompCommRate = 0
						set @wCommRate01= 0
						set @wCommRate02 = 0
						set @wCommRate03 = 0
						set @wCommRate04 = 0
						set @wCommRate05 = 0
						set @wCommRate06 = 0
						set @wCommRate07 = 0
						set @wCommRate08 = 0
						set @wCommRate09 = 0
						set @wCommRate10 = 0
						set @wIntroCommRate01 = 0
						set @wIntroCommRate02 = 0
						set @wCompDrinkRate = 0
						set @wDrinkRate01 = 0
						set @wDrinkRate02 = 0
						set @wDrinkRate03 = 0
						set @wDrinkRate04 = 0
						set @wDrinkRate05 = 0
						set @wDrinkRate06 = 0
						set @wDrinkRate07 = 0
						set @wDrinkRate08 = 0
						set @wDrinkRate09 = 0
						set @wDrinkRate10 = 0
						set @wIntroDrinkRate01 = 0
						set @wIntroDrinkRate02 = 0
						set @wSettleCurrCode = null
					end
			--	end	
			end -- end of finding default values for Settlement ItemSet
	
			-- add new record
			if @vAddNew = 1 begin
			
				SELECT @sCurrCode = wCurrCode FROM mCompany WHERE wCompNo=@cCompNo
				SELECT @sYearMth = wYear + wMonth FROM mSettlePeriod 
				WHERE wCompNo =@cCompNo AND @sDate BETWEEN wStartDate AND wEndDate
				
				-- no need FxRate, set as 1
				--SELECT @sFxRate = wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '') --WHERE wCurr = @sCurrCode

				--exec dbo.spaGetRowID @pRowCompNo, 'eSettleItemSet', 1, @vRowID output
				Select 
					@vRowID,'' ,@cCompNo, @cPeriodCodeIn, @cCurrCode, 1,  'HKD', 'M', 'I', @pAgentCodeIn, @vCompCodeIn 
					,@vAgentCodeIn01, @vAgentCodeIn02, @vAgentCodeIn03, @vAgentCodeIn04, @vAgentCodeIn05, @vAgentCodeIn06, @vAgentCodeIn07 
					,@vAgentCodeIn08, @vAgentCodeIn09, @vAgentCodeIn10 
					,@vIntroducerCodeIn01, @vIntroducerCodeIn02, @cRollTypeCode, @wCompCommRate 
					,@wCommRate01, @wCommRate02, @wCommRate03, @wCommRate04, @wCommRate05, @wCommRate06, @wCommRate07, @wCommRate08, @wCommRate09, @wCommRate10  
					,@wIntroCommRate01, @wIntroCommRate02, @wCompDrinkRate 
					,@wDrinkRate01, @wDrinkRate02, @wDrinkRate03, @wDrinkRate04, @wDrinkRate05, @wDrinkRate06, @wDrinkRate07, @wDrinkRate08, @wDrinkRate09, @wDrinkRate10 
					,@wIntroDrinkRate01, @wIntroDrinkRate02, 'O', @pUpdBy, @pUpdDt 
					,0, 0, 'O', @pUpdBy, @pUpdDt 
					,@vEffectYearMth, '', 0, '', @vAgentLevel01, @vAgentLevel02, @vAgentLevel03, @vAgentLevel04
					,@vAgentLevel05, @vAgentLevel06, @vAgentLevel07,@vAgentLevel08, @vAgentLevel09, @vAgentLevel10, @wSettleCurrCode

				exec spa.GetRowID @pRowCompNo, 'eSettleItemSet', @vRowID output
				
				INSERT INTO [dbo].[eSettleItemSet]
					([RowID],[wItemSetCodeIn],[wCompNo],[wPeriodCodeIn],[wCurrCode],[wFxRate],[wChipCode],[wSettleType],[wType],[wAgentCodeIn],[wCompCodeIn]
					,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07]
					,[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					,[wIntroDrinkRate01],[wIntroDrinkRate02],[wStatus],[wUpdBy],[wUpdDt]
					,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],[wUpdBy_Drink],[wUpdDt_Drink]
					,[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp], [wAgentLevel01], [wAgentLevel02]
					,[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					,[wSettleCurrCode])
				Select 
					@vRowID,'' ,@cCompNo, @cPeriodCodeIn, @cCurrCode, 1,  'HKD', 'M', 'I', @pAgentCodeIn, @vCompCodeIn 
					,@vAgentCodeIn01, @vAgentCodeIn02, @vAgentCodeIn03, @vAgentCodeIn04, @vAgentCodeIn05, @vAgentCodeIn06, @vAgentCodeIn07 
					,@vAgentCodeIn08, @vAgentCodeIn09, @vAgentCodeIn10 
					,@vIntroducerCodeIn01, @vIntroducerCodeIn02, @cRollTypeCode, @wCompCommRate 
					,@wCommRate01, @wCommRate02, @wCommRate03, @wCommRate04, @wCommRate05, @wCommRate06, @wCommRate07, @wCommRate08, @wCommRate09, @wCommRate10  
					,@wIntroCommRate01, @wIntroCommRate02, @wCompDrinkRate 
					,@wDrinkRate01, @wDrinkRate02, @wDrinkRate03, @wDrinkRate04, @wDrinkRate05, @wDrinkRate06, @wDrinkRate07, @wDrinkRate08, @wDrinkRate09, @wDrinkRate10 
					,@wIntroDrinkRate01, @wIntroDrinkRate02, 'O', @pUpdBy, @pUpdDt 
					,0, 0, 'O', @pUpdBy, @pUpdDt 
					,@vEffectYearMth, '', 0, '', @vAgentLevel01, @vAgentLevel02, @vAgentLevel03, @vAgentLevel04
					,@vAgentLevel05, @vAgentLevel06, @vAgentLevel07,@vAgentLevel08, @vAgentLevel09, @vAgentLevel10, @wSettleCurrCode
				
			end
			-- update the record if already exists
			else begin
				update eSettleItemSet 
					set wAgentCodeIn01 = @vAgentCodeIn01, 
						wAgentCodeIn02 = @vAgentCodeIn02,
						wAgentCodeIn03 = @vAgentCodeIn03,
						wAgentCodeIn04 = @vAgentCodeIn04,
						wAgentCodeIn05 = @vAgentCodeIn05,
						wAgentCodeIn06 = @vAgentCodeIn06,
						wAgentCodeIn07 = @vAgentCodeIn07,
						wAgentCodeIn08 = @vAgentCodeIn08,
						wAgentCodeIn09 = @vAgentCodeIn09,
						wAgentCodeIn10 = @vAgentCodeIn10,
						wIntroducerCodeIn01 = @vIntroducerCodeIn01,
						wIntroducerCodeIn02 = @vIntroducerCodeIn02,
						wStatus = 'O',
						wUpdBy = @pUpdBy,
						wUpdDt = @pUpdDt 
					where RowID = @vSettleItemSetRowID 
			end
		
			SET @sLoopStart = @sLoopStart + 1
			--fetch next from cuRollType into @cCompNo, @cCurrCode, @cRollTypeCode, @cPeriodCodeIn, @sIsUseLocalCurr
		end
		--close cuRollType
		--deallocate cuRollType
		----
	--	fetch next from cuComp into @cCompNo, @cCurrCode 
	--end
	--close cuComp
	--deallocate cuComp
--ROLLBACK TRAN t1
	--------------------------------------------------------------------------------------------------
    set @pRtnCode = 0
    set @pErrMessage = 'OK'
spreturn:    
	IF OBJECT_ID('tempdb..#sCompList_Fn') IS NOT NULL
		DROP TABLE #sCompList_Fn

	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList

	IF OBJECT_ID('tempdb..#sCompRollTypeList') IS NOT NULL
		DROP TABLE #sCompRollTypeList

--ROLLBACK TRAN t1
    return 0
        
--end try

--begin catch

--    declare @vLogInfo nvarchar(max)
--    set @vLogInfo = 
--		'<PeriodCodeIn: ' + fns.ToString(@pPeriodCodeIn) + '>' +
--		'<AgentCodeIn: ' + fns.ToString(@pAgentCodeIn) + '>'

--    set @pRtnCode = -1
--	exec spa.WriteErrorLog @pRowCompNo, @pRowCompNo, @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output

--    return -1

--end catch
GO
