SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentHSRolling]
(	
	-- CRM Dashboard
	-- 5. Get Rolling
	-- exec apiGet.CRMDB_GetAgentHSRolling '1000010180', '201504', 1
	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pYearMth		VARCHAR(6)='',
	@pMthInterval	INT=1
)
AS
BEGIN
	SET NOCOUNT ON
	
	declare @sRtnLst as TABLE
	(		
		wAverageMthRollHKD	NUMERIC(18,4)	NOT NULL default(0),	-- 平均月轉碼(HKD)
		wYearMth			VARCHAR(6)		NOT NULL,				-- 週期
		wRollingHKD			NUMERIC(18,4)	NOT NULL default(0)		-- 轉碼(HKD)	
	);	
	
	-- dhml
	--select * from @sRtnLst
	--return	
	
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn
	Declare @sTotalRollHKD numeric(22,4)
	Declare @sAvgRollHKD numeric(18,4)

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sFrYearMth VARCHAR(6)	

	SET @sFrYearMth = convert(varchar(6), DATEADD(MONTH,  (@pMthInterval-1) * -1, convert(datetime, @pYearMth+'01')), 112)
	
	--DECLARE @sUseArch VARCHAR(1) = 'N'
	--SELECT @sUseArch =  dbo.fnGetUseArch(@sFrYearMth+'01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sFrYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
								@pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	create table #sRollTran (
		wYearMth varchar(6),
		wRollingHKD numeric(22, 4)		
	)

	;with cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wRollingHKD, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wRollingHKD, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	),cteTran as (
		SELECT 
			(rd.wYear+rd.wMonth) as wYearMth
			,sum(wRollingHKD) as wRollingHKD
		FROM 
			cteAllRollTranDtl rd 
		WHERE 
			rd.wAgentCodeIn = @sAgentCodeIn
			and wYear+wMonth between @sFrYearMth and @pYearMth
		group by
			wYear, wMonth
	)
	insert into #sRollTran(wYearMth, wRollingHKD)
		Select 
			wYearMth, wRollingHKD
		from 
			cteTran

	Select @sTotalRollHKD=sum(wRollingHKD) from #sRollTran
	
	set @sAvgRollHKD =isnull(@sTotalRollHKD,0)/@pMthInterval

	--Return
	Select 
		wAverageMthRollHKD=@sAvgRollHKD
		,m.wYear+m.wMonth as wYearMth
		,wRollingHKD = isnull(t.wRollingHKD, 0)
	from 
		dbo.mSettlePeriod m
	left join 
		#sRollTran t on t.wYearMth=m.wYear+m.wMonth
	where
		m.wCompNo=10
		and m.wYear+m.wMonth between @sFrYearMth and @pYearMth
	order by
		 wYear, wMonth

	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL 
		DROP TABLE #sRollTran
END

GO
