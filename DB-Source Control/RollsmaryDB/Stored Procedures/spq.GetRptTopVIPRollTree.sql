SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	VIP 轉碼報表
*/
CREATE PROCEDURE [spq].[GetRptTopVIPRollTree]
(
	-- exec spq.GetRptTopVIPRollTree 0, '', '', 1, 1, 0, 0, 0
	-- exec spq.GetRptTopVIPRollTree 0, '', 'AA9707', 1, 1, 1, 1, 1

	-- exec spq.GetRptTopVIPRollTree 21, 'ZU', '', 1, 1, 1, 1, 1
	
	@pCompNo INT,
	@pCageCodeIn varchar(14) ='',
	@pLineGrp nvarchar(10) = null,
	@pAgentCodeIn VARCHAR(14) = '',
	@pVIP int = 0,
	@pVVIP int = 0,
	@pHolder int = 0,
	@pGolden int = 0,
	@pNormal int = 0,
	@pWithHiddenPlay AS VARCHAR(1) = 'N' --OP#44929,保密玩

	--@pHolderLine int = 0,
	--@pHolderGroup int = 0
)
AS
BEGIN
	/*
	DECLARE @Result AS TABLE(
		wLineGrp nvarchar(10),
		wAgentCode nvarchar(40),
		wAgentCode_Display nvarchar(60),
		wCName nvarchar(60),
		wAccountTypeName nvarchar(60),
		wAgentLevel int,
		wUpLvlAgentCode nvarchar(40),
		wCapitalAgentCode nvarchar(40),
		rNowMthAgtAmt NUMERIC(18,4),
		rLast1AgtAmt NUMERIC(18,4), 
		rLast2AgtAmt NUMERIC(18,4), 
		rLast3AgtAmt NUMERIC(18,4), 
		rNowMthTreeAmt NUMERIC(18,4),
		rLast1TreeAmt NUMERIC(18,4), 
		rLast2TreeAmt NUMERIC(18,4),
		rLast3TreeAmt NUMERIC(18,4), 
		wCompNo int,
		wCageCodeIn varchar(14),
		wTel nvarchar(300),
		wLang1 varchar(50),
		wBonusPoint NUMERIC(18,4),
		wBonusHotel int,
		wCurrCode varchar(3)
	)
	SELECT * FROM  @Result	RETURN
	--*/

	declare @sToday datetime = getdate()
	declare @sDefaultMainCompNo int , @sDefaultMainCageCodeIn varchar(14)
	--DECLARE @taAgtSummary TABLE
	create table #taAgtSummary
	(
		rAgentCodeIn varchar(14),
		rNowMthAgtAmt NUMERIC(18,4),
		rLast1AgtAmt NUMERIC(18,4), 
		rLast2AgtAmt NUMERIC(18,4), 
		rLast3AgtAmt NUMERIC(18,4), 
		rNowMthTreeAmt NUMERIC(18,4),
		rLast1TreeAmt NUMERIC(18,4), 
		rLast2TreeAmt NUMERIC(18,4),
		 rLast3TreeAmt NUMERIC(18,4), 
		rVIP int, 
		rVVIP int , 
		rHolder int,
		wCurrCode varchar(3) NULL DEFAULT ''
	)
	--DECLARE @taLast4Roll TABLE
	create table #taLast4Roll 
	(
		rRowNo int IDENTITY (1, 1) NOT NULL, 
		rYearMonth varchar(8), 
		rAgentCodeIn varchar(14), 
		rRollAmt NUMERIC(22,4),
		rCurrCode varchar(3) NULL DEFAULT ''
	)
	--DECLARE @taPeriod TABLE(rRowNo int, rYearMonth varchar(6))
	--DECLARE @taVIPList TABLE(rAgentCodeIn varchar(14))
	--DECLARE @taVVIPList TABLE(rAgentCodeIn varchar(14))
	--DECLARE @taHolderList TABLE(rAgentCodeIn varchar(14))
	--DECLARE @taAgtList TABLE(rRowNo int IDENTITY (1, 1) NOT NULL, rAgentCodeIn varchar(14))
	--DECLARE @taUserList TABLE(rAgentCodeIn varchar(14))
	create table #taPeriod (rRowNo int, rYearMonth varchar(6))
	create table #taVIPList (rAgentCodeIn varchar(14))
	create table #taVVIPList (rAgentCodeIn varchar(14))
	create table #taHolderList (rAgentCodeIn varchar(14))
	create table #taAgtList (rRowNo int IDENTITY (1, 1) NOT NULL, rAgentCodeIn varchar(14))
	create table #taUserList (rAgentCodeIn varchar(14))

	declare @rSqlStr nvarchar(max)
	declare @rPeriodText nvarchar(200)
	declare @cuRowNo int, @cuYearMonth varchar(6)
	declare @sRollUnit NUMERIC(18,4)

	-- 額外積分 
	declare @sBonusPointLtd1 NUMERIC(18,4) = 500000000,		@sBonusPoint1 NUMERIC(18,4) = 50000
	declare @sBonusPointLtd2 NUMERIC(18,4) = 1000000000,	@sBonusPoint2 NUMERIC(18,4) = 100000
	declare @sBonusPointLtd3 NUMERIC(18,4) = 3000000000,	@sBonusPoint3 NUMERIC(18,4) = 200000
	declare @sBonusPointLtd4 NUMERIC(18,4) = 5000000000,	@sBonusPoint4 NUMERIC(18,4) = 300000

	-- 酒店長房
	declare @sBonusHotelLtd NUMERIC(18,4)	= 1500000000

	-- init. Param
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo and wCageCode ='001'
	set @sRollUnit = 10000
	if @pLineGrp = '' or @pLineGrp is null set @pLineGrp = null
	
	insert into #taAgtList(rAgentCodeIn)
	select wAgentCodeIn from mAgent
	where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
		and (@pAgentCodeIn = '' or mAgent.wAgentCodeIn = @pAgentCodeIn)
		and wAgentLevel <= 2 and wType = 'agent' 
		and wStatus = 'A'

	if @pNormal = 1 begin
		insert into #taAgtList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCodeIn = '' or mAgent.wAgentCodeIn = @pAgentCodeIn)
			and wAgentLevel > 2 and wType = 'agent'
			and wAccountType in ('NORMAL','NEW', '1')
			and wStatus = 'A'
	end

	if @pGolden = 1 begin
		insert into #taAgtList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCodeIn = '' or mAgent.wAgentCodeIn = @pAgentCodeIn)
			and wAgentLevel > 2 and wType = 'agent'
			and wAccountType IN ('GOLDEN', '2')
			and wStatus = 'A'
	end

	If @pVIP = 1 begin
		-- init. VIP User List
		insert into #taVIPList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCodeIn = '' or mAgent.wAgentCodeIn = @pAgentCodeIn)
			and wAgentLevel > 2 and wType = 'agent'
			and (wAccountType IN ('VIP', '3', '4'))
			and wStatus = 'A'

		insert into #taAgtList(rAgentCodeIn)
		select rAgentCodeIn from #taVIPList
	end 

	If @pVVIP = 1 begin
		-- init. VVIP User List
		insert into #taVVIPList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCodeIn = '' or mAgent.wAgentCodeIn = @pAgentCodeIn)
			and wAgentLevel > 2 and wType = 'agent'
			and (wAccountType IN ('VVIP', '5', '6', '7'))
			and wStatus = 'A'

		insert into #taAgtList(rAgentCodeIn)
		select rAgentCodeIn from #taVVIPList
	end 
	
	if @pHolder = 1 begin
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn,wCapitalAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wAgentCodeIn,wCapitalAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		insert into #taHolderList(rAgentCodeIn)
		select distinct c.wAgentCodeIn 
		from cteAllCreditTran c inner join mAgent m on c.wAgentCodeIn=m.wAgentCodeIn
		where	c.wCapitalAmt <> 0 AND c.wStatus = 'O'
			and (@pLineGrp is null or m.wLineGrp = @pLineGrp or m.wViewGrp = @pLineGrp)
			and (@pAgentCodeIn = '' or m.wAgentCodeIn = @pAgentCodeIn)
			and m.wStatus = 'A'

		insert into #taAgtList(rAgentCodeIn)
		select rAgentCodeIn from #taHolderList
	end

	insert into #taUserList(rAgentCodeIn)
	select distinct rAgentCodeIn from #taAgtList

	-- Store the last 4 month periods
	insert into #taPeriod (rRowNo, rYearMonth)
	select p.wRowNo, p.wYearMonth from
		(select ROW_NUMBER() over (order by wYear + wMonth desc) as wRowNo , wYear + wMonth as wYearMonth
		from (select distinct wYear, wMonth from mSettlePeriod where wCompNo=@sDefaultMainCompNo 
		AND wCageCodeIn = @sDefaultMainCageCodeIn and wStartDate < @sToday) as m) as p
	where p.wRowNo <= 4

	DECLARE cuPeriod CURSOR local static read_only FOR SELECT rRowNo, rYearMonth from #taPeriod order by rRowNo

	set @rPeriodText = ' '

	OPEN cuPeriod
	FETCH NEXT FROM cuPeriod INTO @cuRowNo, @cuYearMonth
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		Set @rPeriodText = @rPeriodText + '[AG' + @cuYearMonth + '], [TR' + @cuYearMonth + '],'
		FETCH NEXT FROM cuPeriod INTO @cuRowNo, @cuYearMonth
	END
	CLOSE cuPeriod
	DEALLOCATE cuPeriod

	set @rPeriodText = SUBSTRING(@rPeriodText, 1, len(@rPeriodText)-1)
	
	--All RollTran
	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wIsHiddenPlay
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wIsHiddenPlay
		from dbo.eRollTran WITH (nolock)
	)
	SELECT DISTINCT rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt WITH (nolock)
	INNER JOIN #taUserList usr on usr.rAgentCodeIn = rt.wAgentCodeIn
	WHERE ISNULL(rt.wShowType,'') in ('','BX','E')
	AND (rt.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y')--OP#44929,保密玩

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, wMonth
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, wMonth
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	INNER JOIN #sAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	where (@pCompNo=0 or rtd.wCompNo = @pCompNo)
	AND (@pCageCodeIn = '' OR rtd.wCageCodeIn = @pCageCodeIn)

	--Check Agent RollAmt
	Insert into #taLast4Roll (rYearMonth, rAgentCodeIn, rRollAmt, rCurrCode)
	select 'AG' + d.wYear + d.wMonth, m.wAgentCodeIn, SUM(d.wRolling *d.wFxRateChip), m.wCurrCode
		from #sAllRollTran m inner join #sAllRollTranDtl d on m.wTranNo = d.wTranNo 
			inner join #taUserList usr on usr.rAgentCodeIn = m.wAgentCodeIn
		where (@pCompNo=0 or d.wCompNo = @pCompNo)
		AND (@pCageCodeIn = '' OR d.wCageCodeIn = @pCageCodeIn)
		AND ISNULL(m.wShowType,'') in ('','BX','E')
		group by d.wYear , d.wMonth , m.wAgentCodeIn, m.wCurrCode

	--Check Tree RollAmt
	Insert into #taLast4Roll (rYearMonth, rAgentCodeIn, rRollAmt, rCurrCode)
	select 'TR' + d.wYear+d.wMonth, l.wLvlAgentCodeIn, SUM(d.wRolling * d.wFxRateChip), m.wCurrCode
		from #sAllRollTran m inner join #sAllRollTranDtl d on m.wTranNo = d.wTranNo 
			inner join mAgentLevel l on m.wAgentCodeIn = l.wAgentCodeIn
				And (l.wEffectYearMth <= d.wYear+d.wMonth  And (l.wExpireYearMth='' or l.wExpireYearMth>= d.wYear+d.wMonth))	
			inner join #taUserList usr on usr.rAgentCodeIn = l.wLvlAgentCodeIn
		where (@pCompNo=0 or d.wCompNo= @pCompNo)
		AND (@pCageCodeIn = '' or d.wCageCodeIn = @pCageCodeIn)
		AND ISNULL(m.wShowType,'') in ('','BX','E')
		group by d.wYear, d.wMonth, l.wLvlAgentCodeIn, m.wCurrCode
	
	set @rSqlStr =	'Insert into #taAgtSummary(rAgentCodeIn, wCurrCode, rNowMthAgtAmt, rNowMthTreeAmt, rLast1AgtAmt, rLast1TreeAmt, rLast2AgtAmt, rLast2TreeAmt, rLast3AgtAmt, rLast3TreeAmt) ' +
					'SELECT rAgentCodein, rCurrCode, '+ @rPeriodText + ' FROM '+
					'(SELECT rAgentCodeIn, rCurrCode, rYearMonth, rRollAmt FROM #taLast4Roll) AS p ' +
					'PIVOT(SUM(rRollAmt) FOR rYearMonth IN (' + @rPeriodText +')) AS pt'
	exec sp_executesql @rSqlStr
	
	Update #taAgtSummary set rHolder = 1 where rAgentCodeIn in (select rAgentCodeIn from #taHolderList)

	;with cteCapitalList as (
		select 
			ml.wAgentCodeIn, Max(ml.wAgentLevel) as wAgentLevel
		from mAgentLevel ml
		inner join mAgentBal mb
			on mb.wAgentCodeIn = ml.wLvlAgentCodeIn
		where 
			wCapitalAmt > 0 and 
			ml.wAgentCodeIn != ml.wLvlAgentCodeIn and
			wExpireYearMth = ''
		group by ml.wAgentCodeIn
	), cteAgentLevelList as (
		select 
			ml.wAgentCodeIn,
			ml.wAgentLevel,
			ml.wLvlAgentCodeIn,
			m.wAgentCode 
		from cteCapitalList ccl
		inner join mAgentLevel ml
			on ml.wAgentCodeIn = ccl.wAgentCodeIn
			and ml.wAgentLevel = ccl.wAgentLevel
		inner join mAgent m
			on m.wAgentCodeIn = ml.wLvlAgentCodeIn
		where
			ml.wExpireYearMth = ''
	)
	select m.wLineGrp, m.wAgentCode, m.wAgentCode_Display, m.wCName, 
		(case when s.rHolder = 1 then N'股東 / ' else '' end) +
/*		(case when m.wAccountType in ('vvip','vip') then m.wAccountType 
			when m.wAccountType = 'golden' then '金卡' 
			when m.wAccountType in ('normal','new') then '基本' 
			else m.wAccountType 
			end )
*/
		ISNULL(lu.wTitle, '')
		as wAccountTypeName,
		m.wAgentLevel,
		ISNULL(m2.wAgentCode, '') as wUpLvlAgentCode,
		ISNULL(cal.wAgentCode, '') as wCapitalAgentCode,
		round(isnull(rNowMthAgtAmt,0)/@sRollUnit,0) as rNowMthAgtAmt, 
		round(isnull(rLast1AgtAmt,0)/@sRollUnit,0) as rLast1AgtAmt, 
		round(isnull(rLast2AgtAmt,0)/@sRollUnit,0) as rLast2AgtAmt, 
		round(isnull(rLast3AgtAmt,0)/@sRollUnit,0) as rLast3AgtAmt, 
		round(isnull(rNowMthTreeAmt,0)/@sRollUnit,0) as rNowMthTreeAmt, 
		round(isnull(rLast1TreeAmt,0)/@sRollUnit,0) as rLast1TreeAmt, 
		round(isnull(rLast2TreeAmt,0)/@sRollUnit,0) as rLast2TreeAmt, 
		round(isnull(rLast3TreeAmt,0)/@sRollUnit,0) as rLast3TreeAmt, 
		m.wCompNo, m.wCageCodeIn, '*' AS wTel --m.wTel OP#35845
		, m.wLang1,
		wBonusPoint = case 
			when rLast1TreeAmt >= @sBonusPointLtd1 and rLast1TreeAmt < @sBonusPointLtd2 then @sBonusPoint1
			when rLast1TreeAmt >= @sBonusPointLtd2 and rLast1TreeAmt < @sBonusPointLtd3 then @sBonusPoint2
			when rLast1TreeAmt >= @sBonusPointLtd3 and rLast1TreeAmt < @sBonusPointLtd4 then @sBonusPoint3
			when rLast1TreeAmt >= @sBonusPointLtd4 then @sBonusPoint4
			else 0 end,
		wBonusHotel = isnull(cast(rLast1TreeAmt / @sBonusHotelLtd as int),0),
		s.wCurrCode
	from #taAgtSummary s 
    inner join mAgent m on s.rAgentCodeIn=m.wAgentCodeIn
	LEFT JOIN
    	mLookUp lu ON m.wAccountType = lu.wCode AND lu.wType = 'AGENT_ACCT_TYPE'
	left join mAgent m2 
		on m.wUpLvlAgentCodeIn=m2.wAgentCodeIn
	left join cteAgentLevelList cal
		on cal.wAgentCodeIn = m.wAgentCodeIn
	Order by rNowMthTreeAmt desc, wAgentCode_Display

	IF OBJECT_ID('tempdb..#taAgtSummary') IS NOT NULL
		DROP TABLE #taAgtSummary
	IF OBJECT_ID('tempdb..#taLast4Roll') IS NOT NULL
		DROP TABLE #taLast4Roll
	IF OBJECT_ID('tempdb..#taPeriod') IS NOT NULL
		DROP TABLE #taPeriod
	IF OBJECT_ID('tempdb..#taVIPList') IS NOT NULL
		DROP TABLE #taVIPList
	IF OBJECT_ID('tempdb..#taVVIPList') IS NOT NULL
		DROP TABLE #taVVIPList
	IF OBJECT_ID('tempdb..#taHolderList') IS NOT NULL
		DROP TABLE #taHolderList
	IF OBJECT_ID('tempdb..#taAgtList') IS NOT NULL
		DROP TABLE #taAgtList
	IF OBJECT_ID('tempdb..#taUserList') IS NOT NULL
		DROP TABLE #taUserList
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END

GO
