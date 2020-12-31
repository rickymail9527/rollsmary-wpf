SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentHSCheckIn]
(	

	-- CRM Dashboard
	-- 4. Get Check In
	-- exec apiGet.CRMDB_GetAgentHSCheckIn '1000010180', '201510', 10, 95
	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pYearMth		VARCHAR(6)='',	
	@pMthInterval	INT=1,
	@pCompNo		int =95
)
AS
BEGIN
	SET NOCOUNT ON
	set @pCompNo =isnull(@pCompNo, 95)

	declare @sRtnLst as TABLE
	(		
		wStatusDescription		NVARCHAR(200)	NOT NULL,			-- 入場資訊
		wYearMth				VARCHAR(6)		NOT NULL,			-- 週期
		wCheckinTimes			NUMERIC(18,4)	NOT NULL default(0)	-- 入場次數		
	);
	
	
	-- dhml
	--select * from @sRtnLst
	--return	
	
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchCustWinLossTran VARCHAR(1),
			@sUseArchRollTran VARCHAR(1);

	--DECLARE @sUseArch VARCHAR(1) = 'N'
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth+'01')

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sFrYearMth VARCHAR(6)	

	SET @sFrYearMth = convert(varchar(6), DATEADD(MONTH,  (@pMthInterval-1) * -1, convert(datetime, @pYearMth+'01')), 112)
	
	declare
		@sYearMth varchar(6),			
		@sTemplate_CurMth nvarchar(200)=N'本月入場第<wRollCount>場',
		@sTemplate_Latest nvarchar(200)=N'上之入場<NofDay>天前到訪',	   
		@sYear int, @sMonth int,
		@sIsCageFirst varchar(1),
		@sIsGrpFirst varchar(1),
		@sGrpCount int, @sCageCount int,
		@sLastCageInDateTime datetime2(7),
		@sLastGrpInDateTime datetime2(7),
		@sLastInDateTime datetime2(7),
		@sNoOfDay_Cage_NoShow  int= 0,
		@sNoOfDay_Grp_NoShow  int= 0

	

	SELECT @sYear = MAX(sp.wYear), @sMonth = MAX(sp.wMonth) FROM dbo.mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime

	set @sYearMth=cast(@sYear as varchar)+ dbo.fnFillZero(@sMonth,2)

	Select rt.RowID, rt.wAgentCodeIn, rt.wTranNo,rt.wCompNo, rt.wIsCageFirst, rt.wInDateTime, rt.wPeriodCodeIn,rt.wIsGrpFirst INTO #sAllRollTran
	From dbo.eRollTran rt WITH (NOLOCK)
	Where  
		rt.wAgentCodeIn = @pAgentCodeIn
	UNION ALL
	Select art.RowID, art.wAgentCodeIn, art.wTranNo,art.wCompNo, art.wIsCageFirst, art.wInDateTime, art.wPeriodCodeIn,art.wIsGrpFirst
	From arch.vwRollTran art WITH (NOLOCK)
	Where 
		@sUseArchRollTran = 'Y'
		AND art.wAgentCodeIn = @pAgentCodeIn
    
		-- Check 本月 某廳 是否首次
	   select Top 1 		
			@sIsCageFirst=rt.wIsCageFirst,
			@sLastCageInDateTime =rt.wInDateTime
	   from 
			#sAllRollTran rt with (nolock)
	   where 
			rt.wAgentCodeIn=@pAgentCodeIn  
			and rt.wCompNo=@pCompNo
			AND rt.wPeriodCodeIn LIKE '%' + @sYearMth + '%'
	   order by 
			rt.wInDateTime desc

		--SELECT @sIsCageFirst
	
	   -- 本月 指定某廳 沒有交易
	   if isnull(@sIsCageFirst,'')=''
	   begin
		   select Top 1 
				@sIsCageFirst=rt.wIsCageFirst,
				@sLastInDateTime=rt.wInDateTime
		   from 
				#sAllRollTran rt with (nolock)
		   where 
				rt.wAgentCodeIn=@pAgentCodeIn  
				and rt.wCompNo=@pCompNo
				AND substring(rt.wPeriodCodeIn, 4,6)< @sYearMth
		   order by 
				rt.wInDateTime desc
	   
		   if isnull(@sIsCageFirst,'')!=''
		   begin
				set @sNoOfDay_Cage_NoShow= DATEDIFF(DAY, @sLastInDateTime, SYSDATETIME())
		   end

	   end
	   else -- 本月 指定某廳 有交易
		begin
		
		   select 
				@sCageCount=count(*)
		   from 
				#sAllRollTran rt with (nolock)
		   where 
				rt.wAgentCodeIn=@pAgentCodeIn  
				and rt.wCompNo=@pCompNo
				and rt.wPeriodCodeIn LIKE '%' + @sYearMth + '%' 
		
		
		   select Top 1 
				@sLastInDateTime=rt.wInDateTime
		   from 
				#sAllRollTran rt 
		   where 
				rt.wAgentCodeIn=@pAgentCodeIn  
				and rt.wCompNo=@pCompNo
				and rt.wInDateTime< @sLastCageInDateTime  
				AND substring(rt.wPeriodCodeIn, 4,6)<= @sYearMth
		   order by 
				rt.wInDateTime desc
	   
		   if isnull(@sIsCageFirst,'')!=''
		   begin
				set @sNoOfDay_Cage_NoShow= DATEDIFF(DAY, @sLastInDateTime, SYSDATETIME())
		   end

		
		
		 
	   end

	   -- Check 本月 集團 沒有交易
	   select Top 1 		
			@sIsGrpFirst=rt.wIsGrpFirst,
			@sLastGrpInDateTime=rt.wInDateTime		
	   from 
			#sAllRollTran rt with (nolock)
	   where 
			rt.wAgentCodeIn=@pAgentCodeIn  		
			AND rt.wPeriodCodeIn LIKE '%' + @sYearMth + '%'
	   order by 
			rt.wInDateTime desc

	   ----------------------------------------------------------
	   --本月 集團 冇交易
	   ----------------------------------------------------------
	   if isnull(@sIsGrpFirst,'')=''
	   begin
		   select Top 1 
				@sIsGrpFirst=rt.wIsGrpFirst,
				@sLastInDateTime=rt.wInDateTime
		   from 
				#sAllRollTran rt with (nolock)
		   where 
				rt.wAgentCodeIn=@pAgentCodeIn  			
				AND substring(rt.wPeriodCodeIn, 4, 6)< @sYearMth
		   order by 
				rt.wInDateTime desc
	   
		   if isnull(@sIsGrpFirst,'')!=''
		   begin
				set @sNoOfDay_Grp_NoShow= DATEDIFF(DAY, @sLastInDateTime, SYSDATETIME())
		   end
		   --print @sLastInDateTime
	   end
	   else -- 本月 集團 有交易
		begin
		
		   select 
				@sGrpCount=count(*)
		   from 
				#sAllRollTran rt with (nolock)
		   where 
				rt.wAgentCodeIn=@pAgentCodeIn  			
				and rt.wPeriodCodeIn LIKE '%' + @sYearMth + '%' 
		
		   select Top 1 			
				@sLastInDateTime=rt.wInDateTime
		   from 
				#sAllRollTran rt 
		   where 
				rt.wAgentCodeIn=@pAgentCodeIn  			
				and rt.wInDateTime< @sLastGrpInDateTime 
				AND substring(rt.wPeriodCodeIn, 4,6)<= @sYearMth
		   order by 
				rt.wInDateTime desc
		   -- print @sLastInDateTime
		   if isnull(@sIsGrpFirst,'')!=''
		   begin
				set @sNoOfDay_Grp_NoShow= DATEDIFF(DAY, @sLastInDateTime, SYSDATETIME())
		   end
		   --print @sNoOfDay_Grp_NoShow
	   end
	   -------------------------------------------------------------------------------------------
		declare @sStatusDesc nvarchar(200), @sStatusDesc_Grp nvarchar(200), @sStatusDesc_Cage nvarchar(200)
		--Select @sIsCageFirst , @sCageCount, @sNoOfDay_Cage_NoShow, 
		--		@sIsGrpFirst, @sGrpCount, @sNoOfDay_Grp_NoShow

		set @sStatusDesc_Cage=''
		set @sStatusDesc_Grp=''

		if (@sIsCageFirst='Y' or isnull(@sCageCount,0)> 0 or  isnull(@sNoOfDay_Cage_NoShow,0) >30)
		begin
			set @sStatusDesc_Cage=N'本廳' 
			if @sIsCageFirst='Y'
			begin
				set @sStatusDesc_Cage = +N'首次' +@sStatusDesc_Cage
			end
			set @sStatusDesc_Cage=@sStatusDesc_Cage+':'
			if isnull(@sCageCount,0)>0
			begin			
				set @sStatusDesc_Cage =@sStatusDesc_Cage + ' '+ replace(@sTemplate_CurMth, '<wRollCount>', @sCageCount)
			end
			if isnull(@sNoOfDay_Cage_NoShow,0)>30
			begin			
				set @sStatusDesc_Cage =@sStatusDesc_Cage + ' '+  replace(@sTemplate_Latest, '<NofDay>', @sNoOfDay_Cage_NoShow)
			end

		end
		if (@sIsGrpFirst='Y' or isnull(@sGrpCount,0)> 0 or  isnull(@sNoOfDay_Grp_NoShow,0) >30)
		begin
			set @sStatusDesc_Grp=N'集團' 
			if @sIsCageFirst='Y'
			begin
				set @sStatusDesc_Grp = +N'首次' +@sStatusDesc_Grp
			end
			set @sStatusDesc_Grp=@sStatusDesc_Grp+':'
			if isnull(@sGrpCount,0)>0
			begin			
				set @sStatusDesc_Grp =@sStatusDesc_Grp + ' '+ replace(@sTemplate_CurMth, '<wRollCount>', @sGrpCount)
			end
			if isnull(@sNoOfDay_Grp_NoShow,0)>30
			begin			
				set @sStatusDesc_Grp =@sStatusDesc_Grp + ' '+  replace(@sTemplate_Latest, '<NofDay>', @sNoOfDay_Grp_NoShow)
			end

		end
		set @sStatusDesc = @sStatusDesc_Cage +' '+ @sStatusDesc_Grp

	--------------------------------------------
	
	;with cteAllCustWinLossTran AS (
	   SELECT wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt with (nolock)
	   UNION ALL
	   SELECT wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt with (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	),
	cteTran as (
		SELECT 
			--wStatusDescription=cast('' as nvarchar(200))
			(p.wYear+ p.wMonth) as wYearMth
			--,cast(count(*) as numeric(18,4)) as wCheckinTimes
			,e.wRollTranNo	
		FROM 
			cteAllCustWinLossTran e
		inner join
			#sAllRollTran rt with (nolock) on e.wRollTranNo=rt.wTranNo
		inner join 
			dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn=rt.wPeriodCodeIn
		WHERE 
			rt.wAgentCodeIn = @sAgentCodeIn
			and p.wYear+p.wMonth between @sFrYearMth and @pYearMth
		group by
			p.wYear, p.wMonth, e.wRollTranNo
	),
	cteCheckInTran as (
		Select 
		
			cteTran.wYearMth
			,cast(count(*) as numeric(18,4)) as wCheckinTimes
		from 
			cteTran	
		group by 
			cteTran.wYearMth
	)
	Select 
		wStatusDescription=cast(@sStatusDesc as nvarchar(200))
		,m.wYear+m.wMonth as wYearMth
		,isnull(t.wCheckinTimes,0) as wCheckinTimes
	from 
		dbo.mSettlePeriod m
	left join 
		cteCheckInTran t on t.wYearMth=m.wYear+m.wMonth
	where
		m.wCompNo=10
		and m.wYear+m.wMonth between @sFrYearMth and @pYearMth
	order by
		 m.wYear+m.wMonth

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
END

GO
