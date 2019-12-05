SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	VIP 轉碼報表
*/
CREATE PROCEDURE [dbo].[spqGetTopVIPRollTree]
(
	-- exec spqGetTopVIPRollTree 0, '', '', 1, 1, 0, 0, 0
	-- exec spqGetTopVIPRollTree 0, '', 'AA9707', 1, 1, 1, 1, 1

	-- exec spqGetTopVIPRollTree 21, 'ZU', '', 1, 1, 1, 1, 1
	
	@pCompNo INT,
	@pLineGrp nvarchar(10) = null,
	@pAgentCode NVARCHAR(20) = null,
	@pVIP int = 0,
	@pVVIP int = 0,
	@pHolder int = 0,
	@pGolden int = 0,
	@pNormal int = 0
	--@pHolderLine int = 0,
	--@pHolderGroup int = 0
)
AS
BEGIN
 	
	declare @sToday datetime = getdate()
	declare @sDefaultMainCompNo int 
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
	create table #taLast4Roll 
	(
		rRowNo int IDENTITY (1, 1) NOT NULL, 
		rYearMonth varchar(8), 
		rAgentCodeIn varchar(14), 
		rRollAmt NUMERIC(22,4),
		rCurrCode varchar(3) NULL DEFAULT ''
	)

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
	set @sRollUnit = 10000
	if @pLineGrp = '' or @pLineGrp is null set @pLineGrp = null
	if @pAgentCode = '' or @pAgentCode is null set @pAgentCode = null
	
	insert into #taAgtList(rAgentCodeIn)
	select wAgentCodeIn from mAgent
	where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
		and (@pAgentCode is null or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
		and wAgentLevel <= 2 and wType = 'agent' 
		and wStatus = 'A'

	if @pNormal = 1 begin
		insert into #taAgtList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCode is null or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
			and wAgentLevel > 2 and wType = 'agent'
			and wAccountType in ('NORMAL','NEW', '1')
			and wStatus = 'A'
	end

	if @pGolden = 1 begin
		insert into #taAgtList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCode is null or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
			and wAgentLevel > 2 and wType = 'agent'
			and wAccountType IN ('GOLDEN', '2')
			and wStatus = 'A'
	end

	If @pVIP = 1 begin
		-- init. VIP User List
		insert into #taVIPList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pLineGrp is null or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCode is null or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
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
			and (@pAgentCode is null or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
			and wAgentLevel > 2 and wType = 'agent'
			and (wAccountType IN ('VVIP', '5', '6', '7'))
			and wStatus = 'A'

		insert into #taAgtList(rAgentCodeIn)
		select rAgentCodeIn from #taVVIPList
	end 
	
	if @pHolder = 1 begin
		insert into #taHolderList(rAgentCodeIn)
		select distinct c.wAgentCodeIn 
		from eCreditTran c inner join mAgent m on c.wAgentCodeIn=m.wAgentCodeIn
		where	c.wCapitalAmt <> 0 AND c.wStatus = 'O'
			and (@pLineGrp is null or m.wLineGrp = @pLineGrp or m.wViewGrp = @pLineGrp)
			and (@pAgentCode is null or m.wAgentCode = @pAgentCode or m.wAgentCode_Old = @pAgentCode)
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
		from (select distinct wYear, wMonth from mSettlePeriod where wCompNo=@sDefaultMainCompNo and wStartDate < @sToday) as m) as p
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

	--Check Agent RollAmt
	Insert into #taLast4Roll (rYearMonth, rAgentCodeIn, rRollAmt, rCurrCode)
	select 'AG' + d.wYear + d.wMonth, m.wAgentCodeIn, SUM(d.wRolling), m.wCurrCode
		from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
			inner join #taUserList usr on usr.rAgentCodeIn = m.wAgentCodeIn
		where (@pCompNo=0 or d.wCompNo = @pCompNo)
		AND ISNULL(m.wShowType,'') in ('','BX','E')
		group by d.wYear , d.wMonth , m.wAgentCodeIn, m.wCurrCode

	--Check Tree RollAmt
	Insert into #taLast4Roll (rYearMonth, rAgentCodeIn, rRollAmt, rCurrCode)
	select 'TR' + d.wYear+d.wMonth, l.wLvlAgentCodeIn, SUM(d.wRolling), m.wCurrCode
		from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
			inner join mAgentLevel l on m.wAgentCodeIn = l.wAgentCodeIn
				And (l.wEffectYearMth <= d.wYear+d.wMonth  And (l.wExpireYearMth='' or l.wExpireYearMth>= d.wYear+d.wMonth))	
			inner join #taUserList usr on usr.rAgentCodeIn = l.wLvlAgentCodeIn 
		where (@pCompNo=0 or d.wCompNo= @pCompNo)
		AND ISNULL(m.wShowType,'') in ('','BX','E')
		group by d.wYear, d.wMonth, l.wLvlAgentCodeIn, m.wCurrCode
	
	set @rSqlStr =	'Insert into #taAgtSummary(rAgentCodeIn, wCurrCode, rNowMthAgtAmt, rNowMthTreeAmt, rLast1AgtAmt, rLast1TreeAmt, rLast2AgtAmt, rLast2TreeAmt, rLast3AgtAmt, rLast3TreeAmt) ' +
					'SELECT rAgentCodein, rCurrCode, '+ @rPeriodText + ' FROM '+
					'(SELECT rAgentCodeIn, rCurrCode, rYearMonth, rRollAmt FROM #taLast4Roll) AS p ' +
					'PIVOT(SUM(rRollAmt) FOR rYearMonth IN (' + @rPeriodText +')) AS pt'
	exec sp_executesql @rSqlStr
	
	Update #taAgtSummary set rHolder = 1 where rAgentCodeIn in (select rAgentCodeIn from #taHolderList)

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
		round(isnull(rNowMthAgtAmt,0)/@sRollUnit,0) as rNowMthAgtAmt, 
		round(isnull(rLast1AgtAmt,0)/@sRollUnit,0) as rLast1AgtAmt, 
		round(isnull(rLast2AgtAmt,0)/@sRollUnit,0) as rLast2AgtAmt, 
		round(isnull(rLast3AgtAmt,0)/@sRollUnit,0) as rLast3AgtAmt, 
		round(isnull(rNowMthTreeAmt,0)/@sRollUnit,0) as rNowMthTreeAmt, 
		round(isnull(rLast1TreeAmt,0)/@sRollUnit,0) as rLast1TreeAmt, 
		round(isnull(rLast2TreeAmt,0)/@sRollUnit,0) as rLast2TreeAmt, 
		round(isnull(rLast3TreeAmt,0)/@sRollUnit,0) as rLast3TreeAmt, 
		m.wCompNo, m.wTel, m.wLang1,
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
	
END




GO
