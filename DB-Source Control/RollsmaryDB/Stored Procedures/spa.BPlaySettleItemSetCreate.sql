SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[BPlaySettleItemSetCreate]
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pAgentCodeIn varchar(14),
	@pPlayType VARCHAR(10),
	@pCapitalType VARCHAR(15),
	@pCurrCode VARCHAR(3),
	@pChipCode VARCHAR(10),
	@pCustType CHAR(1),
	@pRatio NUMERIC(18,4),
	@pCommRate NUMERIC(18,4),
	@pDrinkRate NUMERIC(18,4),
	@pUpdBy BIGINT,
	@pUpdDt DATETIME2,
	@pRtnCode int OUTPUT,
	@pErrMessage nvarchar(2000) OUTPUT
AS
--SET NOCOUNT ON 
--SET XACT_ABORT ON  
	
--BEGIN TRY
	DECLARE @vAddNew				INT, 
			@vSettleItemSetRowID	BIGINT, 
			@vRowID					BIGINT,
			@vAgentCodeIn01			VARCHAR(14), 
			@vAgentCodeIn02			VARCHAR(14), 
			@vAgentCodeIn03			VARCHAR(14), 
			@vAgentCodeIn04			VARCHAR(14), 
			@vAgentCodeIn05			VARCHAR(14), 
			@vAgentCodeIn06			VARCHAR(14), 
			@vAgentCodeIn07			VARCHAR(14),
			@vAgentCodeIn08			VARCHAR(14), 
			@vAgentCodeIn09			VARCHAR(14), 
			@vAgentCodeIn10			VARCHAR(14),
			@vAgentLevel01			INT,	
			@vAgentLevel02			INT, 
			@vAgentLevel03			INT, 
			@vAgentLevel04			INT,
			@vAgentLevel05			INT, 
			@vAgentLevel06			INT, 
			@vAgentLevel07			INT, 
			@vAgentLevel08			INT, 
			@vAgentLevel09			INT, 
			@vAgentLevel10			INT,
			@vIntroducerCodeIn01	VARCHAR(14)='', 
			@vIntroducerCodeIn02	VARCHAR(14) = '',
			@vCompCodeIn			VARCHAR(10) = '',
			@vAgentRid				BIGINT, 
			@vAgentLineGrp			NVARCHAR(10) = '', 
			@vSetLineGrp			NVARCHAR(10),
			@wCompCommRate			NUMERIC(18,4), 
			@wCommRate01			NUMERIC(18,4), 
			@wCommRate02			NUMERIC(18,4), 
			@wCommRate03			NUMERIC(18,4), 
			@wCommRate04			NUMERIC(18,4), 
			@wCommRate05			NUMERIC(18,4), 
			@wCommRate06			NUMERIC(18,4), 
			@wCommRate07			NUMERIC(18,4),
			@wCommRate08			NUMERIC(18,4), 
			@wCommRate09			NUMERIC(18,4), 
			@wCommRate10			NUMERIC(18,4),
			@wIntroCommRate01		NUMERIC(18,4),
			@wIntroCommRate02		NUMERIC(18,4), 
			@wCompDrinkRate			NUMERIC(18,4),
			@wDrinkRate01			NUMERIC(18,4), 
			@wDrinkRate02			NUMERIC(18,4), 
			@wDrinkRate03			NUMERIC(18,4), 
			@wDrinkRate04			NUMERIC(18,4), 
			@wDrinkRate05			NUMERIC(18,4),
			@wDrinkRate06			NUMERIC(18,4), 
			@wDrinkRate07			NUMERIC(18,4), 
			@wDrinkRate08			NUMERIC(18,4), 
			@wDrinkRate09			NUMERIC(18,4), 
			@wDrinkRate10			NUMERIC(18,4),  
			@wIntroDrinkRate01		NUMERIC(18,4), 
			@wIntroDrinkRate02		NUMERIC(18,4),		
			@wSettleCurrCode		VARCHAR(3);
			
	--------------------------------------------------------------------------------------------------		
	DECLARE @sLocationGrp		VARCHAR(15),
			@sYearMth			VARCHAR(6),
			@sDate				DATETIME,
			@cCompNo			INT,
			@cCageCodeIn		VARCHAR(14),
			@sIsUseLocalCurr	CHAR(1)

	SET @sDate = convert(date , GETDATE())
	SELECT 
		@sYearMth = wYear + wMonth 
	FROM mSettlePeriod 
	WHERE 
		wCompNo = @pCompNo 
		AND wCageCodeIn = @pCageCodeIn
		AND @sDate BETWEEN wStartDate AND wEndDate

	IF (@sYearMth IS NULL) BEGIN
		SELECT TOP 1
			@sYearMth = wYear + wMonth 
		FROM mSettlePeriod 
		WHERE 
			wCompNo = @pCompNo 
			AND wCageCodeIn = @pCageCodeIn
		ORDER BY wYear + wMonth desc
	END	

	CREATE TABLE #sCompList 
    (
		RowID int,
    	wCompNo INT,
		wCageCodeIn VARCHAR(14)
    );
	
	-- check company exist
	if exists(select RowID from mAgent where wAgentCodeIn='1000000000') begin
		set @vCompCodeIn='1000000000';
	end

	-- check Agent exist
	SET @vSetLineGrp = '';
	select @vAgentRid=RowID, @vAgentLineGrp=wLineGrp from mAgent where wAgentCodeIn=@pAgentCodeIn
	if (@vAgentRid = null) begin
		set @pRtnCode = 1
		set @pErrMessage = 'AgentCode Not Exists'
		raiserror (@pErrMessage, 11, 1)	
	end
	else begin		
		if exists(select wSettleExcludeLineGrp from mCompanyLineGrp g where g.wLineGrp = '' And
				  (g.wEffectYearMth <= @sYearMth And (g.wExpireYearMth = '' Or g.wExpireYearMth >= @sYearMth)) And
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
		--return 0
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
	SELECT @sLocationGrp = CASE WHEN mc.wLocationGrp = 'philip01' THEN 'philip02' ELSE mc.wLocationGrp END 
	FROM dbo.mCompany mc 
	WHERE 
		mc.wCompNo = @pCompNo

	IF (@sLocationGrp = 'philip02') BEGIN
		;WITH cteBPlaySetCompList AS (
			SELECT 
				mbps.wCompNo 
			FROM dbo.mBPlaySet mbps
			WHERE mbps.wExpireDate IS null
			GROUP BY mbps.wCompNo
		)
		INSERT INTO #sCompList ( RowID, wCompNo, wCageCodeIn )
		SELECT 
			ROW_NUMBER() OVER (order by m.wCompNo), 
			m.wCompNo,
			mc.wCageCodeIn
		FROM dbo.fnGetManilaCompNo() m
		INNER JOIN dbo.mCage mc
			ON mc.wCompNo = m.wCompNo
		INNER JOIN cteBPlaySetCompList mbps
			ON mbps.wCompNo = m.wCompNo
	END
	ELSE
	BEGIN
		;WITH cteBPlaySetCompList AS (
			SELECT 
				mbps.wCompNo 
			FROM dbo.mBPlaySet mbps
			WHERE mbps.wExpireDate IS null
			GROUP BY mbps.wCompNo
		)
		INSERT INTO #sCompList ( RowID, wCompNo, wCageCodeIn )
		SELECT 
			ROW_NUMBER() OVER (order by wSortSeq), 
			c.wCompNo,
			mc.wCageCodeIn
		FROM dbo.mCompany c 
		INNER JOIN dbo.mCage mc
			ON mc.wCompNo = c.wCompNo
		INNER JOIN cteBPlaySetCompList mbps
			ON mbps.wCompNo = c.wCompNo
		WHERE 
			c.wLocationGrp = @sLocationGrp
	END

	SET @sIsUseLocalCurr = (
		SELECT 
			CASE when 
				(isnull(ms.wValue, '') != '' And
				(Select count(*) from mAgentLevel Where wAgentCodeIn = @pAgentCodeIn And wLvlAgentCodeIn In 
				(SELECT item as wUpperAgentCodeIn FROM dbo.fnSplit(ms.wValue,',') Where item!='')) > 0) then 'Y' else 'N' END
		FROM mSysTable ms
		WHERE 
			ms.wLocationGrp = @sLocationGrp
			AND ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR')
	
	declare @sLoopStart int = 0,
			@sLoopCount INT = (	SELECT COUNT(*)	FROM #sCompList	);

	WHILE (@sLoopStart < @sLoopCount)
	BEGIN

		select 
			@cCompNo = wCompNo,
			@cCageCodeIn = wCageCodeIn
		from #sCompList where RowID = @sLoopStart+1;
			
		set @vAddNew = 0; 
		-- Find Current Period of Agent Setting, if Exist, set to Edit Mode, otherwise, AddNew Mode
		set @vSettleItemSetRowID = NULL
		set @vSettleItemSetRowID = (
			select RowID from dbo.eBPlaySettleItemSet ebpsis
				where 
					wCompNo=@cCompNo 
					AND ebpsis.wCageCodeIn = @cCageCodeIn
					AND wType= 'I'					
					AND ebpsis.wAgentCodeIn = @pAgentCodeIn 
					AND ebpsis.wPlayType = @pPlayType
					AND ebpsis.wCapitalType = @pCapitalType					
					AND ebpsis.wCurrCode = @pCurrCode 
					AND ebpsis.wChipCode = @pChipCode
					AND ebpsis.wCustType = @pCustType
					AND ebpsis.wRatio = @pRatio
					)
				
		-- Find the Previous Period of Agent Setting for default value
		if @vSettleItemSetRowID is null BEGIN
			-- CREATE Default record
			SET @vAddNew = 1
			set @vRowID = NULL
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
			set @wCommRate10 = @pCommRate * 100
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
			set @wDrinkRate10 = @pDrinkRate * 100
			set @wIntroDrinkRate01 = 0
			set @wIntroDrinkRate02 = 0
			set @wSettleCurrCode = null
		END -- end of finding default values for Settlement ItemSet
	
		-- add new record
		if @vAddNew = 1 BEGIN
			EXEC spa.GetRowID @pCompNo, 'eBPlaySettleItemSet', @vRowID OUTPUT
			
			INSERT INTO dbo.eBPlaySettleItemSet
				( RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wLineGrp, wRatio, wType, wCurrCode, wChipCode, wPlayType, wCustType,
					wCapitalType, wStatus, wEffectYearMth, wExpireYearMth, wSettleCurrCode, wCompCodeIn, 
					wAgentCodeIn01,	wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07,	wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					wIntroducerCodeIn01, wIntroducerCodeIn02, wCompCommRate,
					wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08,	wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
					wDrinkRate01, wDrinkRate02,	wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					wIntroDrinkRate01, wIntroDrinkRate02, wDrinkToCashRate, wDrinkToCashRate_Share, 
					wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08,	wAgentLevel09, wAgentLevel10, 
					wUpdBy, wUpdDt, wRemark )				
			SELECT 
				@vRowID, @cCompNo, @cCageCodeIn, @pAgentCodeIn, '', @pRatio, 'I', @pCurrCode, @pChipCode, @pPlayType, @pCustType,
				@pCapitalType, 'O', @sYearMth, '', @wSettleCurrCode, @vCompCodeIn, 
				@vAgentCodeIn01, @vAgentCodeIn02, @vAgentCodeIn03, @vAgentCodeIn04, @vAgentCodeIn05, @vAgentCodeIn06, @vAgentCodeIn07, @vAgentCodeIn08, @vAgentCodeIn09, @vAgentCodeIn10,
				@vIntroducerCodeIn01, @vIntroducerCodeIn02, @wCompCommRate,
				@wCommRate01, @wCommRate02, @wCommRate03, @wCommRate04, @wCommRate05, @wCommRate06, @wCommRate07, @wCommRate08, @wCommRate09, @wCommRate10,
				@wIntroCommRate01, @wIntroCommRate02, @wCompDrinkRate,
				@wDrinkRate01, @wDrinkRate02, @wDrinkRate03, @wDrinkRate04, @wDrinkRate05, @wDrinkRate06, @wDrinkRate07, @wDrinkRate08, @wDrinkRate09, @wDrinkRate10,
				@wIntroDrinkRate01, @wIntroDrinkRate02, 0, 0,
				@vAgentLevel01, @vAgentLevel02, @vAgentLevel03, @vAgentLevel04, @vAgentLevel05, @vAgentLevel06, @vAgentLevel07,@vAgentLevel08, @vAgentLevel09, @vAgentLevel10,
				@pUpdBy, @pUpdDt , ''				
				
		END
		-- update the record if already exists
		ELSE BEGIN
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
				wCommRate10 = @wCommRate10,
				wDrinkRate10 = @wDrinkRate10,
				wUpdBy = @pUpdBy,
				wUpdDt = @pUpdDt 
			where 
				RowID = @vSettleItemSetRowID 
				AND wStatus = 'O'
		END
		
		SET @sLoopStart = @sLoopStart + 1
			
	END

	--------------------------------------------------------------------------------------------------
    set @pRtnCode = 0
    set @pErrMessage = 'OK'

spreturn:
	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList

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
