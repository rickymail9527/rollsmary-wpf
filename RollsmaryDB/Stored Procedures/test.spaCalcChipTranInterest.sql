SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spaCalcChipTranInterest]
(	/*
		DECLARE	@return_value int,
				@pRtnCode int,
				@pErrMessage nvarchar(2000),
				@vNow datetime = getdate()

		EXEC	@return_value = dbo.[spaCalcChipTranInterest]
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT,
				@pYear = N'2014',
				@pMonth = N'02',
				@pConfirmUpdate = 'N	',
				@pGenerateData = 'N',
				@pRowCompNo = 10,
				@pUpdBy = 1,
				@pUpdDt = @vNow,
				@pViewOnly = 'N',
				@pAgentCodeIn = '1000010180'

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value

		GO
		*/
	-- exec [test].[spaCalcChipTranInterest] null,null,'2014','03','N','N',10,1,'01/24/2014 00:00:00','Y','1000031828'
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pYear nvarchar(4) = null,
	@pMonth nvarchar(2) = null,
	@pConfirmUpdate nvarchar(1) = 'N', 
	@pGenerateData nvarchar(1) = 'N',
	@pRowCompNo int,
	@pUpdBy bigint,
	@pUpdDt datetime2,
	@pViewOnly char(1) = 'N',
    @pAgentCodeIn		varchar(18) = ''
)
AS 

BEGIN
/*
	-- For VS GET EDMX
	select 
    	GETDATE() as wUpdateDate, a.wAgentCode, a.wAgentCodeIn, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
		CAST(0 AS NUMERIC(18, 4)) AS wInterest, CAST(0 AS NUMERIC(18, 4)) AS wNormInterst 
	from 
		mAgent a
	order by a.wSort1, a.wSort2, a.wSort3 
	RETURN	
*/
BEGIN TRY
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
		
	declare @vProc nvarchar(50) = 'dbo.spaCalcChipTranInterest'
	
	declare @wAgentCodeIn varchar(18), @wAmtBF NUMERIC(18, 4), @sNow datetime2, @sUpdateDate datetime
	declare @wDate datetime, @wShift nvarchar(1), @wAmt NUMERIC(18, 4)
	declare @sIntAmt NUMERIC(18, 4), @sIntRatePerShift FLOAT, @sShiftNum int, @sNormIntAmt NUMERIC(18, 4)
	declare @sIntRate NUMERIC(18, 4), @sCanModify varchar(1), @sLastCalcDt datetime
	declare @sBeginDate datetime, @sEndDate datetime, @sDaysNum int, @sChipPeriod nvarchar(20)
	declare @sLastAmt NUMERIC(18, 4), @sLastDate datetime, @sLastShift int, @sNewAmt NUMERIC(18, 4)
	declare @sCTRowNo bigint, @sDefaltMainCompNo int, @sCTCageCodeIn nvarchar(10), @sCTDate datetime, @sCTShift nvarchar(1),
		@sCTRemark nvarchar(500), @sCTPeriodCodeIn nvarchar(20), @sCTGuid varchar(17), @sCTGrpTotAmt_Cash NUMERIC(18, 4)
	declare @sUpdateCount int, @sContext_info varbinary(128)
	declare @sBeginChipShift int, @sBeginChipDate datetime, @sEndChipShift int, @sEndChipDate datetime, @sIOUOverDueShiftNum int
	declare @sLastOverDueIOU int
	--declare @pGenerateData nvarchar(1) = 'N'
	
	set @pViewOnly = Isnull(@pViewOnly, 'N')

	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info

	create table #taAgent (
		wAgentCodeIn varchar(18),
		wAmtBF NUMERIC(18, 4) );

	create table #taInterest (
		wAgentCodeIn varchar(18),
		wInterest NUMERIC(18, 4),
		wNormInterst NUMERIC(18, 4));
	
	--create table #taAgentHaveOverDueIOU (
	--	wAgentCodeIn varchar(18),
	--	wNoOfOverDueIOU int);

	create table #taAgentOverDue (
		wAgentCodeIn varchar(18),
		wOverDueDate datetime );

	create table #taAgentOverDueExclude (
		wAgentCodeIn varchar(18));

	-- 2013-07-31 暫時改用中央帳房, 遲下改番			
	SET @sDefaltMainCompNo = 95;--(Select wCompNo From mCompany Where wMain=1)

	--select @sBeginDate = wStartDate, @sEndDate = wEndDate 
	--	from mSettlePeriod where wCompNo = @sDefaltMainCompNo and wYear + wMonth = @pYear + @pMonth 
	set @sBeginDate = '2014-02-28'
	set @sEndDate = '2014-02-28'

	--set @sBeginDate = cast(@pYear + '/' + @pMonth + '/01' as datetime)
	--set @sEndDate = dateadd(dd, -1, dateadd(m , 1, @sBeginDate))
	set @sDaysNum = datediff(dd, @sBeginDate, @sEndDate) + 1
	set @sNow = GETDATE() 
	set @sUpdateDate = null

	set @sIntRate = null
	select @sIntRate = wInterestRate, @sCanModify = wCanModify, @sLastCalcDt = wLastCalcDt 
		from mInterestRate where wYear=@pYear and wMonth=@pMonth
	if @sIntRate is null begin

		set @pRtnCode = 1
		set @pErrMessage = N'這個月份找不到利率: ' + @pYear + @pMonth
		raiserror (@pErrMessage, 11, 1)
	end;
	if @pConfirmUpdate = 'Y' and @pViewOnly <> 'Y' begin

		if @sCanModify = 'N' begin
			set @pRtnCode = 2
			set @pErrMessage = N'這個月份利息不可修改: ' + @pYear + @pMonth
			raiserror (@pErrMessage, 11, 1)
		end
		else if @sLastCalcDt is not null begin
			set @pRtnCode = 3
			set @pErrMessage = N'這個月份利息已計數: ' + @pYear + @pMonth
			raiserror (@pErrMessage, 11, 1)
		end
	end
	-- if already calc interest, use the existing interest record in eChipTran to generate report (Already Confirm Interest to db)
	if @sLastCalcDt is not null and @pViewOnly <> 'Y' begin

		;With TmpInt as (
				Select wAgentCodeIn, sum(wNormInterst) as wNormInterest, sum(wInterest) as wInterest
				From eChipIntTmp 
				Where wYear = @pYear and wMonth = @pMonth 
				Group by wAgentCodeIn
			)
		insert into #taInterest (wAgentCodeIn, wInterest, wNormInterst)
		--select e.wAgentCodeIn, e.wCashChip, isnull(ct.wNormInterest,0) from eChipTran e
		--	Left join TmpInt ct on ct.wAgentCodeIn = e.wAgentCodeIn
		--	where e.wCompNo = @sDefaltMainCompNo and e.wIsInterest='Y' and e.wInterestYearMth=@pYear+@pMonth ;
		select ct.wAgentCodeIn, ct.wInterest, ct.wNormInterest 
			from TmpInt ct
	end
	-- if interest data already generated, preview the data from the temp table (for preview, need to GenerateData first)
	else if @pConfirmUpdate = 'N' and @pGenerateData = 'N' and @pViewOnly <> 'Y' begin
		if (select count(*) from eChipIntTmp where  wYear = @pYear and wMonth = @pMonth) = 0 begin
			--Print 'AAA'
			set @pRtnCode = 4
			set @pErrMessage = N'找不到暫存利息資料, 不可列印報表'
			raiserror (@pErrMessage, 11, 1)
		end
		insert into #taInterest (wAgentCodeIn, wInterest, wNormInterst )
		select wAgentCodeIn, wInterest, wNormInterst
			from eChipIntTmp 
			where wYear = @pYear and wMonth = @pMonth 
	end
	-- Start generate interest based on the deposit record from eChipTran (for GenerateData / ConfirmUpdate)
	else begin
		/*******************************
		- for GenerateData = 'Y' (generate data to eChipIntTmp)
		- for ConfirmUpdate = 'Y' (generate data to eChipTran and will not generate or update eChipIntTmp)
		********************************/
		select @sCTDate=wDate, @sCTShift=wShift, @sCTCageCodeIn=wCageCodeIn from eCompShift 
			where wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null)
			and wCompNo = @sDefaltMainCompNo 
		if @sCTDate is null begin
			set @pRtnCode = 4
			set @pErrMessage = 'No record found in eCompShift for date, ' + convert(nvarchar, @sNow, 112)
			raiserror (@pErrMessage, 11, 1)
		end
		set @sCTPeriodCodeIn = (select wPeriodCodeIn from mSettlePeriod 
								where wCompNo = @sDefaltMainCompNo and @sCTDate between wStartDate and wEndDate )
		set @sCTRemark = @pYear + N'年' + @pMonth + N'月份存款回贈'
		set @sIntRatePerShift = @sIntRate / 365 /3;

	
		
		--Declare @sCutOffDate datetime
		--Set @sCutOffDate = (Select DATEADD(day, 1, wEndDate) from mSettlePeriod Where wCompNo=@sDefaltMainCompNo 
		--					And wYear=@pYear And wMonth=@pMonth)
		--	--;With TmpAfterRtnList as (
		--	--	Select replace(e.wTranType, 'R', 'O') as wTranType, e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) as wAfterSettleAmt
		--	--		From eIOUTran e
		--	--		Where Convert(date, e.wCurDateTime) > @sCutOffDate And e.wTranType IN ('SR','IR','CIR') 
		--	--		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
		--	--)
		--Insert into #taAgentHaveOverDueIOU 
		--	Select iou.wAgentCodeIn, COUNT(*) as wNoOfOverDueIOU
		--		FROM eIOUTran iou
		--			--LEFT JOIN TmpAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
		--		WHERE
		--			iou.wTranType IN ('SO','IO','CIO') 
		--			And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @sCutOffDate)
		--			And Convert(date, iou.wCurDateTime) <= @sCutOffDate
		--			And (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) >  0
		--			And (iou.wAgentCodeInRoll='' or iou.wAgentCodeInRoll is null or iou.wAgentCodeIn = iou.wAgentCodeInRoll)
		--		Group by iou.wAgentCodeIn Having COUNT(*)>0
			
		-- find those Agents already had deposit before this period and the store the BF balance to temp table #taAgent
		;with 
			ChipSum as (
				select wAgentCodeIn, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt  
					from eChipTran 
					where wType = 'B' 
					and wdate < @sBeginDate 
					and wAgentCodeIn=@pAgentCodeIn
					--and left(convert(nvarchar, wDate, 112),6) < @pYear+@pMonth 
					group by wAgentCodeIn ),
			ExtLineGrp as (
				select wLineGrp 
					from mCompanyLineGrp 
					where (wEffectYearMth <= @pYear+@pMonth And (wExpireYearMth='' or wExpireYearMth>=@pYear+@pMonth) )
						and wlinegrp!='' group by wLineGrp )
		insert into #taAgent (wAgentCodeIn, wAmtBF)
		select cs.wAgentCodeIn, wAmt 
			from ChipSum cs inner join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
			where a.wType ='agent' and a.wStatus='A' and a.wStoreNoInt <> 'Y' and cs.wAmt <> 0  
				and a.wLineGrp not in (select wLineGrp from ExtLineGrp)
--select * from #taAgent
		-- find those Agents had deposit in this period but not before and set the BF balance to 0 and store to temp table #taAgent
		;with 
			ChipTran as (
				select distinct wAgentCodeIn 
				from eChipTran 
				where wType = 'B' 
				and wdate between @sBeginDate and @sEndDate 
				and wAgentCodeIn=@pAgentCodeIn
				--and left(convert(nvarchar, wDate, 112),6) = @pYear+@pMonth 
				),
			ExtLineGrp as (
				select wLineGrp 
					from mCompanyLineGrp 
					where (wEffectYearMth <= @pYear+@pMonth And (wExpireYearMth='' or wExpireYearMth>=@pYear+@pMonth) )
						and wlinegrp!='' group by wLineGrp )
		insert into #taAgent (wAgentCodeIn, wAmtBF)
		select ct.wAgentCodeIn, 0
			from ChipTran ct inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
			where a.wType='agent' and a.wStatus ='A' and a.wStoreNoInt <> 'Y'
				and ct.wAgentCodeIn not in (select wAgentCodeIn from #taAgent)
				and a.wLineGrp not in (select wLineGrp from ExtLineGrp)
				
		-- Remove the Agent which have OverDue IOU
		--Delete #taAgent Where wAgentCodeIn In (Select wAgentCodeIn From #taAgentHaveOverDueIOU)
		
		--select d.wAgentCode, m.wAgentCodeIn, wAmtBF/10000 from #taAgent m inner join mAgent d on m.wAgentCodeIn=d.wAgentCodeIn
		--	order by d.wAgentCode   ;

		---- Get Agent OverDue Exclude (3月有凍M)
   --     IF (@pYear = '2013' AND @pMonth = '03')
   --     BEGIN
			--Insert into #taAgentOverDueExclude
			--	Select wAgentCodeIn From mAgent Where wAgentCode In ('BB1','BB2','BB3','BB4','BB9') And wStatus='A' And wType='AGENT'
   --     END

		--------------------------------------------------------------------------------------------------------------------------------
		---- Get Agent OverDue IOU, 營運, 海外
		;with 
			PeriodNum as (
				select 1 as wDay, @sBeginDate as wCutOffDate 
				union all
				select 
					wDay = wDay + 1 ,
					DATEADD(day, wday, @sBeginDate) as wCutOffDate
				from PeriodNum 
				where wDay <= @sDaysNum 
			)
		,cteNormalIOU as (		-- IOU
			Select distinct iou.wAgentCodeIn, p.wCutOffDate		
			FROM 
				(eIOUTran iou inner join #taAgent ag on iou.wAgentCodeIn=ag.wAgentCodeIn) cross join PeriodNum p 
			WHERE
				iou.wTranType IN ('SO','IO','CIO') 
				And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > p.wCutOffDate)
				And Convert(date, iou.wCurDateTime) <= p.wCutOffDate 
				And (datediff(day, CONVERT(date, iou.wCurDateTime), p.wCutOffDate )+1-iou.wCreditDay) >  0
				And (iou.wAgentCodeInRoll='' or iou.wAgentCodeInRoll is null or iou.wAgentCodeIn = iou.wAgentCodeInRoll)	-- now no record which is iou.wAgentCodeIn <> iou.wAgentCodeInRoll at LineGrp=''
				--And iou.wAgentCodeIn Not In (Select wAgentCodeIn From #taAgentOverDueExclude)
		)
		,cteSpecialIOU as (		-- Get 營運 & 海外單 (暫存, 害人未取 要當Overdue 來抵銷)
			Select iou.wType, iou.wRefNo, iou.wAgentCodeIn, p.wCutOffDate, Sum(iou.wAmount) as wAmount 
			from 
				(eSpecialIOUTran iou inner join #taAgent ag on iou.wAgentCodeIn=ag.wAgentCodeIn) cross join PeriodNum p
			Where 
				iou.wTranType IN ('SO','IO','CIO','TSO','CWO') 
				And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > p.wCutOffDate)
				And Convert(date, iou.wCurDateTime) <= p.wCutOffDate
				And ((datediff(day, CONVERT(date, iou.wCurDateTime), p.wCutOffDate )+1-iou.wCreditDay) > 0 Or
						iou.wTranType IN ('TSO','CWO'))
			Group by iou.wType, iou.wRefNo, iou.wAgentCodeIn, p.wCutOffDate
		)
		,cteSpecialIOU_Set as (
			Select iou.wType, iou.wRefNo, iou.wAgentCodeIn, iou.wCutOffDate, iou.wAmount, isnull(SUM(ious.wAmount),0) as wSettleAmount
			from 
				cteSpecialIOU iou
				Left Join eSpecialIOUTran ious on iou.wRefNo = ious.wRefNo And ious.wTranType IN ('SR','IR','CIR','TSR','CWR') And Convert(date, ious.wCurDateTime) <= iou.wCutOffDate
			Group by iou.wType, iou.wRefNo, iou.wAgentCodeIn, iou.wCutOffDate, iou.wAmount 
		)
		,cteAgentOverDue as (
			Select wAgentCodeIn, wCutOffDate
				From cteNormalIOU
			union 
			Select wAgentCodeIn, wCutOffDate
				From cteSpecialIOU_Set
			Group by wAgentCodeIn, wCutOffDate Having 
						sum((CASE WHEN wType = 'Y' THEN wAmount-wSettleAmount ELSE 0 END)) > 0  Or
						sum((CASE WHEN wType = 'F' THEN wAmount-wSettleAmount ELSE 0 END)) > 0
		)
		Insert into #taAgentOverDue (wAgentCodeIn, wOverDueDate)	
		Select wAgentCodeIn, wCutOffDate
			From cteAgentOverDue
			Order by wAgentCodeIn, wCutOffDate
		
		--------------------------------------------------------------------------------------------------------------------------------
		--;with OverDueDay as (
		--	select wAgentCodeIn, count(*) as wDayCount
		--		from #taAgentOverDue 
		--		group by wAgentCodeIn 
		--	)
		--delete from #taAgent 
		--	where wAgentCodeIn in (select wAgentCodeIn from OverDueDay where wDayCount >= @sDaysNum+1)

		declare cuAgent cursor FORWARD_ONLY for		
			select wAgentCodeIn, wAmtBF from #taAgent 
				-- for test ***
				--where wAgentCodeIn = '1000012667'
				order by wAgentCodeIn 

		open cuAgent
		fetch next from cuAgent into @wAgentCodeIn, @wAmtBF
		while (@@FETCH_STATUS = 0) begin

			-- if no trans in the month, just calc the interest based on the last month balance
			if not exists (
				select RowId 
					from eChipTran where wType = 'B' 
					and wDate between @sBeginDate and @sEndDate 
					--and left(convert(nvarchar, wDate, 112),6) = @pYear+@pMonth 
					and wAgentCodeIn = @wAgentCodeIn ) 
			begin
			--select 1
				/*
					calculate total num of shift in this selection have overdue iou
					. ChipTran record is one shift behind the IOU record date 
					. ex	ChipTran (date/shift)	IOU (date)
							2012/9/1 (1)			2012/9/1
							2012/9/1 (2)			2012/9/1
							2012/9/1 (3)			2012/9/2
							2012/9/2 (1)			2012/9/2
							2012/9/2 (2)			2012/9/2
							2012/9/2 (3)			2012/9/3
				*/
				set @sBeginChipShift = 1
				set @sBeginChipDate = @sBeginDate 
				set @sEndChipShift = 3
				set @sEndChipDate = @sEndDate 
				set @sIOUOverDueShiftNum = 0
				;with 
					ShiftList as (
						select 
							wChipShift = @sBeginChipShift, 
							wChipDate = @sBeginChipDate,
							wIOUDate = case when @sBeginChipShift <= 2 then @sBeginChipDate else dateadd(day,1,@sBeginChipDate) end
						union all
						select 
							wChipShift = case when wChipShift <= 2 then wChipShift+1 else 1 end,
							wChipDate  = case when wChipShift <= 2 then wChipDate else DATEADD(day,1,wChipDate) end,
							wIOUDate = case when wChipShift = 1 then wChipDate else DATEADD(day,1,wChipDate) end
							from ShiftList 
							where wChipDate < @sEndChipDate or (wChipDate = @sEndChipDate and wChipShift < @sEndChipShift)
					)
				select @sIOUOverDueShiftNum = count(o.wOverDueDate)
					from ShiftList s inner join #taAgentOverDue o on s.wIOUDate = o.wOverDueDate 
					where o.wAgentCodeIn = @wAgentCodeIn 

				-- calculate the interest
				set @sIntAmt = @wAmtBF * @sIntRatePerShift * (@sDaysNum * 3 - @sIOUOverDueShiftNum)
				set @sNormIntAmt = @wAmtBF * @sIntRatePerShift * (@sDaysNum * 3)
				--print @wAgentCodeIn
			end
			else begin
			--select '2a'
				set @sLastAmt = @wAmtBF;
				set @sIntAmt = 0;
				set @sNormIntAmt = 0;

				-- set the last date & shift to end of last month
				set @sLastDate = DATEADD(dd, -1, @sBeginDate)
				set @sLastShift = 3

				-- get ready the recordset for an agent's ChipTran Records
				declare cuChipTran cursor FORWARD_ONLY for
					select wDate, wShift, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt 
						from eChipTran 
						where wType = 'B' 
							and wDate between @sBeginDate and @sEndDate 
							--and left(convert(nvarchar, wDate, 112),6) = @pYear+@pMonth 
							and wAgentCodeIn = @wAgentCodeIn 
						group by wDate, wShift 
						order by wDate, wShift 

				-- loop the ChipTran recordSet for an agent to calculate the interest of a month
				open cuChipTran
				fetch next from cuChipTran into @wDate, @wShift, @wAmt
				while (@@FETCH_STATUS = 0) begin
					/*
						calculate total num of shift in this selection have overdue iou
						. ChipTran record is one shift behind the IOU record date 
						. ex	ChipTran (date/shift)	IOU (date)
								2012/9/1 (1)			2012/9/1
								2012/9/1 (2)			2012/9/1
								2012/9/1 (3)			2012/9/2
								2012/9/2 (1)			2012/9/2
								2012/9/2 (2)			2012/9/2
								2012/9/2 (3)			2012/9/3
					*/
					set @sIOUOverDueShiftNum = 0
					if @sLastShift <= 2 begin
						set @sBeginChipShift = @sLastShift + 1
						set @sBeginChipDate = @sLastDate 
					end
					else begin
						set @sBeginChipShift = 1
						set @sBeginChipDate = dateadd(day, 1, @sLastDate)
					end
					set @sEndChipDate = @wDate 
					set @sEndChipShift = @wShift 
					--if @wShift >= 2 begin
					--	set @sEndChipShift = @wShift - 1
					--	set @sEndChipDate = @wDate 
					--end
					--else begin
					--	set @sEndChipShift = 3
					--	set @sEndChipDate = dateadd(day,-1,@wDate)
					--end
					;with 
						ShiftList as (
							select 
								wChipShift = @sBeginChipShift, 
								wChipDate = @sBeginChipDate,
								wIOUDate = case when @sBeginChipShift <= 2 then @sBeginChipDate else dateadd(day,1,@sBeginChipDate) end
							union all
							select 
								wChipShift = case when wChipShift <= 2 then wChipShift+1 else 1 end,
								wChipDate  = case when wChipShift <= 2 then wChipDate else DATEADD(day,1,wChipDate) end,
								wIOUDate = case when wChipShift = 1 then wChipDate else DATEADD(day,1,wChipDate) end
								from ShiftList 
								where wChipDate < @sEndChipDate or (wChipDate = @sEndChipDate and wChipShift < @sEndChipShift)
						)
					select @sIOUOverDueShiftNum = count(s.wChipShift) 
						from ShiftList s inner join #taAgentOverDue o on s.wIOUDate = o.wOverDueDate 
						where o.wAgentCodeIn = @wAgentCodeIn

					-- Calculate the num of shift eligible to earn interest			
					set @sShiftNum = DATEDIFF(dd, @sLastDate, @wDate) * 3 + ( cast(@wShift as int) - @sLastShift)
					set @sNewAmt = @wAmt + @sLastAmt 

					/*
						if the last shift is positive balance, all shift in the selected period will use the same amount to
						calculate the interest as we always take the min of (shift begin, shift end) balance
					*/
--select @wamt, @sLastAmt
					if @wAmt > 0 begin
						if @sLastAmt > 0 begin  -- skip negative balance
							set @sIntAmt += @sLastAmt * (@sShiftNum - @sIOUOverDueShiftNum) * @sIntRatePerShift 
							set @sNormIntAmt += @sLastAmt * @sShiftNum * @sIntRatePerShift 							
						end
					end 
					else begin
--select @sShiftNum, '@sIOUOverDueShiftNum', @sIOUOverDueShiftNum
						if @sShiftNum = 1 begin
							if @sIOUOverDueShiftNum = 0 begin
								set @sIntAmt += (CASE WHEN @sNewAmt <0 THEN 0 ELSE @sNewAmt END) * @sIntRatePerShift 
							end
							set @sNormIntAmt += (CASE WHEN @sNewAmt <0 THEN 0 ELSE @sNewAmt END) * @sIntRatePerShift 
						end
						else begin
							-- check to see if the last shift have OverDue IOU
							set @sLastOverDueIOU = 0
							if exists (
								select o.wAgentCodeIn 
									from #taAgentOverDue o
									where o.wAgentCodeIn = @wAgentCodeIn 
									and (
										(@wShift <=2 and wOverDueDate = @wDate) or 
										(@wShift = 3 and wOverDueDate = dateadd(day,1,@wDate))
										)
								)
							begin
								set @sLastOverDueIOU = 1
							end
--select 'LastOverDueIOU',  @sLastOverDueIOU,  @sLastAmt
							if @sLastAmt > 0 begin -- skip negative balance
								set @sIntAmt += @sLastAmt * (@sShiftNum - 1 - @sIOUOverDueShiftNum + @sLastOverDueIOU) * @sIntRatePerShift
								set @sNormIntAmt += @sLastAmt * (@sShiftNum - 1) * @sIntRatePerShift
							end
							if @sNewAmt > 0 begin -- skip if negative balance
								if @sLastOverDueIOU = 0 begin -- skip if last shift have over due IOU
									set @sIntAmt += @sNewAmt * @sIntRatePerShift 
								end
								set @sNormIntAmt += @sNewAmt * @sIntRatePerShift 
							end
						end
					end

					set @sLastDate = @wDate 
					set @sLastShift = @wShift 
					set @sLastAmt = @sNewAmt
					-- for test ***
					--select @wAgentCodeIn, @wDate, @wShift, @wAmt as Amt, @sNewAmt as NewAmt, @sIntAmt as IntAmt, @sShiftNum as ShiftNum, 
					--	@sIOUOverDueShiftNum as OverDueNum, @sIntRatePerShift as ShiftIntRate

					fetch next from cuChipTran into @wDate, @wShift, @wAmt
				end
				close cuChipTran
				deallocate cuChipTran

				-- calculate the interest for the remaining shifts

				set @sShiftNum = DATEDIFF(dd, @sLastDate, @sEndDate) * 3 + (3 - @sLastShift)
--select 'sShiftNum', @sShiftNum, @sIntAmt, @sNormIntAmt

				if @sShiftNum > 0 begin

					-- calculate total num of shift in this selection have overdue iou 
					if @sLastShift <= 2 begin
						set @sBeginChipShift = @sLastShift + 1
						set @sBeginChipDate = @sLastDate 
					end
					else begin
						set @sBeginChipShift = 1
						set @sBeginChipDate = dateadd(day, 1, @sLastDate)
					end
					set @sEndChipShift = 3
					set @sEndChipDate = @sEndDate 
					set @sIOUOverDueShiftNum = 0
					-- for test ***
					--select @sBeginChipDate as BeginDate, @sBeginChipShift as BeginShift, @sEndChipDate as EndDate, @sEndChipShift as EndShift
					;with 
						ShiftList as (
							select 
								wChipShift = @sBeginChipShift, 
								wChipDate = @sBeginChipDate,
								wIOUDate = case when @sBeginChipShift <= 2 then @sBeginChipDate else dateadd(day,1,@sBeginChipDate) end
							union all
							select 
								wChipShift = case when wChipShift <= 2 then wChipShift+1 else 1 end,
								wChipDate  = case when wChipShift <= 2 then wChipDate else DATEADD(day,1,wChipDate) end,
								wIOUDate = case when wChipShift = 1 then wChipDate else DATEADD(day,1,wChipDate) end
								from ShiftList 
								where wChipDate < @sEndChipDate or (wChipDate = @sEndChipDate and wChipShift < @sEndChipShift)
						)
					--select s.wChipDate, s.wChipShift, s.wIOUDate 
					select @sIOUOverDueShiftNum = count(o.wOverDueDate)
						from ShiftList s inner join #taAgentOverDue o on s.wIOUDate = o.wOverDueDate 
						where o.wAgentCodeIn = @wAgentCodeIn 

					-- calculate the interest
					set @sIntAmt += @sLastAmt * (@sShiftNum - @sIOUOverDueShiftNum) * @sIntRatePerShift
					set @sNormIntAmt += @sLastAmt * @sShiftNum * @sIntRatePerShift
					-- for test ***
					--select @wAgentCodeIn, @wDate, @wShift, @wAmt as Amt, @sNewAmt as NewAmt, @sIntAmt as IntAmt, @sShiftNum as ShiftNum, 
					--	@sIOUOverDueShiftNum as OverDueNum, @sIntRatePerShift as ShiftIntRate

				end
			end
--select 'sShiftNum', @sShiftNum, @sIntAmt, @sNormIntAmt
			--set @sIntAmt = round(@sIntAmt, -1, 1)
			--set @sNormIntAmt = round(@sNormIntAmt, -1, 1)
--select 'sShiftNum', @sShiftNum, @sIntAmt, @sNormIntAmt
			--if round(@sIntAmt,0) > 0 or round(@sNormIntAmt,0) > 0 begin
				--set @sCTGrpTotAmt_Cash = (
				--	select sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip )
				--	from eChipTran where wAgentCodeIn = @wAgentCodeIn and wType = 'B' and wCurDateTime <= @sNow )

				Insert into #taInterest (wAgentCodeIn, wInterest, wNormInterst )
					values (@wAgentCodeIn, @sIntAmt, @sNormIntAmt)
					--values (@wAgentCodeIn, round(@sIntAmt,0), round(@sNormIntAmt,0))

			--end

			fetch next from cuAgent into @wAgentCodeIn, @wAmtBF
		end

		if @pViewOnly <> 'Y' begin
		begin tran

			set @sUpdateCount = (select count(*) from #taInterest)

			if @pGenerateData = 'Y' and @sUpdateCount > 0 begin
				delete eChipIntTmp where wYear=@pYear and wMonth=@pMonth 

				insert into eChipIntTmp (wYear, wMonth, wAgentCodeIn, wInterest, wNormInterst, wUpdateDate )
				select @pYear, @pMonth, m.wAgentCodeIn, m.wInterest, m.wNormInterst, @sNow 
					from #taInterest m
			end
			else if @pConfirmUpdate = 'Y' and @sUpdateCount > 0 begin
				--- Update eChipIntTmp and use to show normal Interest (left join) after data generate to eChipTran
				delete eChipIntTmp where wYear=@pYear and wMonth=@pMonth 

				insert into eChipIntTmp (wYear, wMonth, wAgentCodeIn, wInterest, wNormInterst, wUpdateDate )
					select @pYear, @pMonth, m.wAgentCodeIn, m.wInterest, m.wNormInterst, @sNow 
						from #taInterest m

				--- Update eChipTran
				exec dbo.spaGetRowID @pRowCompNo, 'eChipTran', @sUpdateCount, @sCTRowNo output
				set @sCTRowNo -= @sUpdateCount 

				;with IntRec as (
					select (row_number() over (order by wAgentCodeIn)) as wRowId, wAgentCodeIn, wInterest 
						from #taInterest )
				insert into eChipTran (RowId, wCompNo ,wCageCodeIn ,wDate ,wCurDateTime ,wShift
					,wOrgDate ,wCounter ,wTranType ,wAgentCodeIn ,wDepositor ,wRefNo
					,wChipCode ,wCashChip ,wNNChip ,wCashChip_ToNew ,wNNChip_ToNew
					,wStoreType ,wType ,wRemark ,wStatus ,wLastSettleDate ,wTotSetAmt_Cash ,wTotSetAmt_NN
					,wGrpTotAmt_Cash ,wPeriodCodeIn ,wPrtPage ,wPrtRow ,wLinkRefNo ,wGuid
					,wUpdBy ,wUpdDt ,wIsInternal ,wIsInterest ,wInterestYearMth)
				select wRowId + @sCTRowNo, @sDefaltMainCompNo, @sCTCageCodeIn, @sCTDate, @sNow, @sCTShift 
						,@sCTDate, 1, 'CS', wAgentCodeIn, '', null
						,'HK', wInterest, 0, 0, 0
						,null, 'B', @sCTRemark, 'O', null, 0, 0
						,0 , @sCTPeriodCodeIn, 0, 0, null, null
						,@pUpdBy, @pUpdDt, 'N', 'Y', @pYear+@pMonth
					from IntRec m
                    WHERE round(wInterest,0) > 0

				update mInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy
					where wYear = @pYear and wMonth = @pMonth
				set @sLastCalcDt = @sNow 
			end

		commit
		end

		close cuAgent
		deallocate cuAgent

	end -- end of interest generation process
	
	-- SHR_MODE ----------------------------------------------------------------
    CREATE TABLE #sAgentCodeIn (
    	wAgentCodeIn varchar(18)
    )
    
    IF ISNULL(@pAgentCodeIn, '') != '' BEGIN
		IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN	    
    		INSERT INTO #sAgentCodeIn SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @pYear + @pMonth, 'N', 'N','',@pAgentCodeIn, '','Y')
	   	END
    	ELSE BEGIN
    		INSERT INTO #sAgentCodeIn SELECT @pAgentCodeIn
	    END
        
        DELETE #taInterest WHERE wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sAgentCodeIn)
    END
    ----------------------------------------------------------------------------

	select isnull(@sLastCalcDt, '00:00:00') as wUpdateDate, a.wAgentCode, a.wAgentCode_Display, a.wAgentCodeIn, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
			m.wInterest, m.wNormInterst 
		from #taInterest m inner join mAgent a on m.wAgentCodeIn = a.wAgentCodeIn 
		order by a.wSort1, a.wSort2, a.wSort3 

    set @pRtnCode = 0
    --set @pErrMessage = 'OK'
    set @pErrMessage = ''
   
    RETURN 0
        
end try
begin catch
    If @@trancount <> 0 rollback tran
    declare @vLogInfo nvarchar(max), @vErrRowNo bigint
    DECLARE @sAPIRtnCode INT, @pAPIErrMessage NVARCHAR(MAX)
    set @vLogInfo = 
        '<Year>: ' + fns.ToString(@pYear) + '>'
        + '<Month:' + fns.ToString(@pMonth) + '>'
		--+ '<wUpdBy:' + fns.ToString(@pUpdBy) + '>'
		--+ '<wUpdDt:' + fns.ToString(@pUpdDt) + '>'
	
	
	SELECT @pRtnCode = CASE WHEN ISNULL(@pRtnCode, 0) = 0 THEN -1 ELSE @pRtnCode END
	exec spa.WriteErrorLog @sDefaltMainCompNo, @sDefaltMainCompNo, @vProc, @vLogInfo, @sAPIRtnCode output, @pAPIErrMessage output

	select isnull(@sLastCalcDt, '00:00:00') as wUpdateDate, a.wAgentCode, a.wAgentCode_Display, a.wAgentCodeIn, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
			m.wInterest, m.wNormInterst 
		from #taInterest m inner join mAgent a on m.wAgentCodeIn = a.wAgentCodeIn 
        where 1=0
		order by a.wSort1, a.wSort2, a.wSort3 

    RETURN -1


END CATCH

	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn
	IF OBJECT_ID('tempdb..#taAgent') IS NOT NULL
		DROP TABLE #taAgent
	IF OBJECT_ID('tempdb..#taInterest') IS NOT NULL
		DROP TABLE #taInterest
	IF OBJECT_ID('tempdb..#taAgentOverDue') IS NOT NULL
		DROP TABLE #taAgentOverDue
	IF OBJECT_ID('tempdb..#taAgentOverDueExclude') IS NOT NULL
		DROP TABLE #taAgentOverDueExclude


END


GO
