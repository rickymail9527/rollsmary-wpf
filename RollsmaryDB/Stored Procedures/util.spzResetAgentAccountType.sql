SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzResetAgentAccountType]
AS
BEGIN
    --"NEW"
    --"NORMAL" - 45 Day
    --"GOLDEN" - 12M have 9 M Rolling
    --"VIP" - 3M  >= 100M
    --"VVIP" - 3M  >= 500M
	
	DECLARE @sAgentCodeIn varchar(14)
	DECLARE @sLogDesc			NVARCHAR(MAX)
    DECLARE @sSubject			NVARCHAR(100)
    DECLARE @sbody				NVARCHAR(MAX)
	DECLARE @sSendEmail			NVARCHAR(100)
		
	DECLARE @sCompNo INT    
	DECLARE @sEndDate DATETIME
	declare @sVVipRollLtd NUMERIC(22,4) = 500000000
	declare @sVipRollLtd NUMERIC(22,4) = 100000000
	declare @sNormalDay int = 45
	declare @sGoldenMth int = 9
	declare @sToday datetime = getdate()
	declare @sBatchNo int, @num int 
	
	DECLARE @s45DStartDate		DATETIME
	declare @sDefaultMainCompNo int
	
	declare @AgtSummary table
	(
		rAgentCodeIn varchar(14) primary key,
		rFrAcctTypeNum INT	,
		rToAcctTypeNum INT,
		rCreateDate datetime
	)

	declare @taPeriod table
	(
		rRowNo int, rYearMonth varchar(6) 
	)
	declare @taLast12Roll table
	(
		rRowId int identity(1,1) primary key,
		rRowNo int, rYearMonth varchar(6), rAgentCodeIn varchar(14),
		rRollAmt NUMERIC(22,4)
		UNIQUE Clustered (rAgentCodeIn,rRowNo)
	) 
	declare @taLast12RollTree table
	(
		rRowId int identity(1,1) primary key,
		rRowNo int, rYearMonth varchar(2), rAgentCodeIn varchar(14),
		rTreeRollAmt NUMERIC(22,4)
		UNIQUE Clustered (rAgentCodeIn,rRowNo)
	) 
	--declare @taSum3MthRoll table
	--(
	--	r3MthNo int, rAgentCodeIn varchar(14),
	--	rRollAmtTot NUMERIC(22,4)
	--) 

	SET @sSendEmail = (SELECT wValue FROM mSysTable WHERE wItemCode='GMAIL_ID')
	SET @sCompNo = (SELECT wMapCompNo FROM mCompany WHERE wMain=1)
	SET @sEndDate = CONVERT(DATETIME,CONVERT(VARCHAR,GETDATE(),111))
	SET @s45DStartDate  = DATEADD(d,-45,@sEndDate)	
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	
	
	
	-- Store the last 12 month periods
	insert into @taPeriod (rRowNo, rYearMonth)
	select p.wRowNo, p.wYearMonth from
		(select ROW_NUMBER() over (order by wYear + wMonth desc) as wRowNo , wYear + wMonth as wYearMonth
		from (select distinct wYear, wMonth from mSettlePeriod where wStartDateTime < GETDATE() and wCompNo = @sDefaultMainCompNo) as m) as p
	where p.wRowNo <= 12

	-- Init. AgtSummary (agent account type up/down records)
	INSERT INTO @AgtSummary(rAgentCodeIn, rFrAcctTypeNum, rToAcctTypeNum, rCreateDate)
	SELECT wAgentCodeIn, dbo.fnAcctTypeToNum(wAccountType), 0, wCreateDate 
	from mAgent where wType = 'AGENT'
	order by wAgentCodeIn

	-- calc each agent's rolling amount
		
	Insert into @taLast12Roll (rRowNo, rYearMonth, rAgentCodeIn, rRollAmt)
	select t.rRowNo, t.rYearMonth, m.wAgentCodeIn, SUM(d.wRolling)
	from @taPeriod t 
		inner join mSettlePeriod p on t.rYearMonth = p.wYear + p.wMonth 
		inner join eRollTranDtl d  on d.wPeriodCodeIn = p.wPeriodCodeIn 
		inner join eRollTran m on m.wTranNo = d.wTranNo 
	WHERE ISNULL(m.wShowType,'') in ('','BX','E')
	group by t.rRowNo, t.rYearMonth, m.wAgentCodeIn	

	---- store last 4 month's '3 months total rolling'
	--set @num = 1
	--while @num <= 4 begin
	--	insert into @taSum3MthRoll (r3MthNo, rAgentCodeIn, rRollAmtTot )
	--	select @num, rAgentCodeIn, sum(rRollAmt)
	--	from @taLast12Roll 
	--	where rRowNo between @num and @num + 2
	--	Group by rAgentCodeIn 
	--	having sum(rRollAmt) > @sVipRollLtd 
	--	set @num += 1
	--end	

	-- calc each agent's rolling amount with all sub-agent (下線)

	Insert into @taLast12RollTree (rRowNo, rYearMonth, rAgentCodeIn, rTreeRollAmt)
	select ag.rRowNo, ag.rYearMonth, ag.wAgentCodeIn, tot.rTreeRollAmt
	from
		(select m.rRowNo, m.rYearMonth , d.wAgentCodeIn
			from @taPeriod m cross join mAgent d 
			where d.wType = 'AGENT') ag 
		inner join (
			select m.rYearMonth, d.wLvlAgentCodeIn, sum(m.rRollAmt) as rTreeRollAmt
				from @taLast12Roll m inner join mAgentLevel d on m.rAgentCodeIn = d.wAgentCodeIn  
				group by m.rYearMonth, d.wLvlAgentCodeIn ) tot 
		on ag.rYearMonth = tot.rYearMonth and ag.wAgentCodeIn = tot.wLvlAgentCodeIn 

	--Case 1 : "VVIP" - 3M  >= 500M
	Update @AgtSummary 
		set rToAcctTypeNum = 4
		where rToAcctTypeNum = 0 
		and rAgentCodeIn in	(select rAgentCodeIn from @taLast12RollTree  
			where rRowNo between 1 and 4 
			and rTreeRollAmt > @sVVipRollLtd)

	--Case 2 : "VIP" - 3M  >= 100M
	Update @AgtSummary 
		set rToAcctTypeNum = 3
		where rToAcctTypeNum = 0 
		and rAgentCodeIn in	(select rAgentCodeIn from @taLast12RollTree 
				where rRowNo between 1 and 4 
				and rTreeRollAmt > @sVipRollLtd)
				
	--Case 3 : "GOLDEN" - 12M have 9 M Rolling
	Update @AgtSummary 
		set rToAcctTypeNum = 2
		where rToAcctTypeNum = 0 and rAgentCodeIn in
			(select rAgentCodeIn from @taLast12RollTree 
				group by rAgentCodeIn 
				having COUNT(rRowNo) >= @sGoldenMth )
		--from @AgtSummary s inner join @AgtRoll12MCnt c on s.rAgentCodeIn = c.rAgentCodeIn
		--where s.rToAcctTypeNum <= 2 and c.r12MRollCnt >= 9

	--Case 4 : "NORMAL" - 45 Day
	Update @AgtSummary 
		set rToAcctTypeNum = 1
		where rToAcctTypeNum = 0 and rCreateDate <= @s45DStartDate

	EXEC dbo.spaNextSeq	@pCompNo = 0, @pTableCode = N'eAgentAccountTypeTran', @pSeqNo = @sBatchNo OUTPUT
		
	insert into eAgentAccountTypeTran (wBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeFmNum, wAccountTypeTo, wAccountTypeToNum, wStatus, wUpdBy, wUpdDt)
	select @sBatchNo, @sToday, rAgentCodeIn, dbo.fnAcctTypeNumToText(rFrAcctTypeNum,'EN'), rFrAcctTypeNum, dbo.fnAcctTypeNumToText(rToAcctTypeNum,'EN'), rToAcctTypeNum,
			(CASE WHEN rFrAcctTypeNum > rToAcctTypeNum THEN 'D' ELSE 'U' END), 0, @sToday 
	from @AgtSummary 
	where rFrAcctTypeNum <> rToAcctTypeNum 
	order by rAgentCodeIn  

	/*
	-- update the AccountType of the Agent
	
	update mAgent 
	set wAccountType = t.wAccountTypeTo 
	--select m.wAgentCodeIn, m.wAccountType, t.wAccountTypeFm, t.wAccountTypeTo 
	from mAgent m inner join eAgentAccountTypeTran t on m.wAgentCodeIn = t.wAgentCodeIn 
	where t.wBatchNo = @sBatchNo
	*/	
END







GO
