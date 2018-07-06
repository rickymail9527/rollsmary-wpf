SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetTopVIPRollLast6Mth]
(
	-- exec spqGetTopVIPRollLast6Mth 0, '', '', 1, 0, 0
	@pCompNo INT,
	@pLineGrp nvarchar(10) = null,
	@pAgentCode NVARCHAR(20) = null,
	@pVIP int = 0,
	@pVVIP int = 0,
	@pHolder int = 0
)
AS
BEGIN
 	
	declare @sToday datetime = getdate()
	declare @sDefaultMainCompNo int 
	create table #taAgtSummary
	(
		rAgentCodeIn varchar(14),
		rNowMthAmt float,
		rLast1Amt float, rLast2Amt float, rLast3Amt float, rLast4Amt float, rLast5Amt float, rLast6Amt float,
		rVIP int, rVVIP int , rHolder int
	)
	create table #taLast7Roll 
	(
		rRowNo int IDENTITY (1, 1) NOT NULL, 
		rYearMonth varchar(6), 
		rAgentCodeIn varchar(14), 
		rRollAmt float
	) 

	declare @taPeriod table(rRowNo int, rYearMonth varchar(6))
	declare @taVIPList table(rAgentCodeIn varchar(14))
	declare @taVVIPList table(rAgentCodeIn varchar(14))
	declare @taHolderList table(rAgentCodeIn varchar(14))
	declare @taAgtList table(rRowNo int IDENTITY (1, 1) NOT NULL, rAgentCodeIn varchar(14))
	declare @taUserList table(rAgentCodeIn varchar(14))

	declare @rSqlStr nvarchar(max)
	declare @rPeriodText nvarchar(200)
	declare @cuRowNo int, @cuYearMonth varchar(6)
	declare @sRollUnit float

	-- init. Param
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	set @sRollUnit = 10000
	if @pLineGrp = '' or @pLineGrp is null set @pLineGrp = null
	if @pAgentCode = '' or @pAgentCode is null set @pAgentCode = null
	
	If @pVIP = 1 begin
		-- init. VIP User List
		insert into @taVIPList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pCompNo = 0 or wCompNo = @pCompNo)
			and (@pLineGrp is null or wLineGrp = @pLineGrp)
			and (@pAgentCode is null or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
			and (wAccountType IN ('VIP', '3', '4'))
			and wStatus='A'

		insert into @taAgtList(rAgentCodeIn)
		select rAgentCodeIn from @taVIPList
	end 

	If @pVVIP = 1 begin
		-- init. VVIP User List
		insert into @taVVIPList(rAgentCodeIn)
		select wAgentCodeIn from mAgent
		where	(@pCompNo = 0 or wCompNo = @pCompNo)
			and (@pLineGrp is null or wLineGrp = @pLineGrp)
			and (@pAgentCode is null or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
			and (wAccountType IN ('VVIP', '5', '6', '7'))
			and wStatus='A'

		insert into @taAgtList(rAgentCodeIn)
		select rAgentCodeIn from @taVVIPList
	end 
	
	if @pHolder = 1 begin
		insert into @taHolderList(rAgentCodeIn)
		select distinct c.wAgentCodeIn 
		from eCreditTran c inner join mAgent m on c.wAgentCodeIn=m.wAgentCodeIn
		where	c.wCapitalAmt <> 0
			and	(@pCompNo = 0 or m.wCompNo = @pCompNo)
			and (@pLineGrp is null or m.wLineGrp = @pLineGrp)
			and (@pAgentCode is null or m.wAgentCode = @pAgentCode or m.wAgentCode_Old = @pAgentCode)
			and m.wStatus='A'

		insert into @taAgtList(rAgentCodeIn)
		select rAgentCodeIn from @taHolderList
	end

	insert into @taUserList(rAgentCodeIn)
	select distinct rAgentCodeIn from @taAgtList

	-- Store the last 7 month periods
	insert into @taPeriod (rRowNo, rYearMonth)
	select p.wRowNo, p.wYearMonth from
		(select ROW_NUMBER() over (order by wYear + wMonth desc) as wRowNo , wYear + wMonth as wYearMonth
		from (select distinct wYear, wMonth from mSettlePeriod where wCompNo=@sDefaultMainCompNo and wStartDate < @sToday) as m) as p
	where p.wRowNo <= 7

	DECLARE cuPeriod CURSOR local static read_only FOR SELECT rRowNo, rYearMonth from @taPeriod order by rRowNo

	set @rPeriodText = N' '

	OPEN cuPeriod
	FETCH NEXT FROM cuPeriod INTO @cuRowNo, @cuYearMonth
	WHILE (@@FETCH_STATUS = 0)
	BEGIN

		Set @rPeriodText = @rPeriodText + '[' + @cuYearMonth + '],'
		FETCH NEXT FROM cuPeriod INTO @cuRowNo, @cuYearMonth
	END
	CLOSE cuPeriod
	DEALLOCATE cuPeriod

	set @rPeriodText = SUBSTRING(@rPeriodText, 1, len(@rPeriodText)-1)

	Insert into #taLast7Roll (rYearMonth, rAgentCodeIn, rRollAmt)
	select t.rYearMonth, m.wAgentCodeIn, SUM(d.wRolling * d.wFxRate)
	from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
		inner join mSettlePeriod p on p.wPeriodCodeIn = d.wPeriodCodeIn 
		inner join @taPeriod t on t.rYearMonth = p.wYear + p.wMonth 
		inner join @taUserList usr on usr.rAgentCodeIn = m.wAgentCodeIn
	WHERE ISNULL(m.wShowType,'') in ('','BX','E')
	group by t.rRowNo, t.rYearMonth, m.wAgentCodeIn

	set @rSqlStr =	'Insert into #taAgtSummary(rAgentCodeIn, rNowMthAmt, rLast1Amt, rLast2Amt, rLast3Amt, rLast4Amt, rLast5Amt, rLast6Amt) ' +
					'SELECT rAgentCodein, '+ @rPeriodText + ' FROM '+
					'(SELECT rAgentCodeIn,rYearMonth, rRollAmt FROM #taLast7Roll) AS p ' +
					'PIVOT(SUM(rRollAmt) FOR rYearMonth IN (' + @rPeriodText +')) AS pt'
	exec sp_executesql @rSqlStr

	Update #taAgtSummary set rVIP=0, rVVIP=0, rHolder=0
	Update #taAgtSummary set rVIP = 1 where rAgentCodeIn in (select rAgentCodeIn from @taVIPList)
	Update #taAgtSummary set rVVIP = 1 where rAgentCodeIn in (select rAgentCodeIn from @taVVIPList)
	Update #taAgtSummary set rHolder = 1 where rAgentCodeIn in (select rAgentCodeIn from @taHolderList)

	select rAgentCodeIn, isnull(rNowMthAmt,0)/@sRollUnit as rNowMthAmt, 
		isnull(rLast1Amt,0)/@sRollUnit as rLast1Amt, isnull(rLast2Amt,0)/@sRollUnit as rLast2Amt, isnull(rLast3Amt,0)/@sRollUnit as rLast3Amt, 
		isnull(rLast4Amt,0)/@sRollUnit as rLast4Amt, isnull(rLast5Amt,0)/@sRollUnit as rLast5Amt, isnull(rLast6Amt,0)/@sRollUnit as rLast6Amt,
		m.wAgentCode, m.wCName, m.wCompNo, m.wLineGrp, m.wTel, m.wLang1, s.rVIP, s.rVVIP, s.rHolder
	from #taAgtSummary s inner join mAgent m on s.rAgentCodeIn=m.wAgentCodeIn
	Order by rNowMthAmt desc, wAgentCode
	
	IF OBJECT_ID('tempdb..#taAgtSummary') IS NOT NULL
		DROP TABLE #taAgtSummary
	IF OBJECT_ID('tempdb..#taLast7Roll') IS NOT NULL
		DROP TABLE #taLast7Roll

END




GO
