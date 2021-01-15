CREATE PROCEDURE [dbo].[spaCalcChipTranInterest_Dtl]
(	/*
		-- *** USING for audit, backday chip tran interest detail *** 

		DECLARE	@return_value int,
				@pRtnCode int,
				@pErrMessage nvarchar(2000),
				@vNow datetime = getdate()

		EXEC	@return_value = dbo.[spaCalcChipTranInterest_Dtl]
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT,
				@pYear = N'2014',
				@pMonth = N'02',
				@pRowCompNo = 10,
				@pUpdBy = 1,
				@pUpdDt = @vNow,
				@pAgentCodeIn = '1000010180'

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value

		GO
		---
		exec [dbo].[spaCalcChipTranInterest_Dtl] null, null, '2013', '01', 10, 0, '01/30/2013', '', 'N',''
		exec [dbo].[spaCalcChipTranInterest_Dtl] null, null, '2013', '01', 10, 0, '01/30/2013', '1000010180', 'Y',''
		exec [dbo].[spaCalcChipTranInterest_Dtl] null, null, '2013', '01', 10, 0, '01/30/2013', '1000010186', 'N',''
		exec [dbo].[spaCalcChipTranInterest_Dtl] null, null, '2013', '01', 10, 0, '01/30/2013', '1000010181', 'N',''
		---
		exec [dbo].[spaCalcChipTranInterest_Dtl] null, null, '2013', '02', 10, 0, '01/24/2014', '', 'Y', 'Q'
	*/	
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pYear varchar(4) = null,
	@pMonth varchar(2) = null,
	@pRowCompNo int,
	@pUpdBy bigint,
	@pUpdDt datetime2,
    @pAgentCodeIn		varchar(14) = '',
	@pOverwrite nvarchar(2)	= '',			-- Y/N
	@pUserLineGrp		NVARCHAR(10) = ''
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
		
	declare @vProc nvarchar(50) = 'dbo.spaCalcChipTranInterest_Dtl'
	
	declare @wAgentCodeIn varchar(14), @wCurrCode varchar(3), @wAmtBF NUMERIC(18, 4), @wStartDate datetime, @wEndDate datetime, @sNow datetime2, @sUpdateDate datetime
	declare @wDate datetime, @wShift varchar(1), @wAmt NUMERIC(18, 4)
	declare @sIntAmt NUMERIC(18, 4), @sIntRatePerShift FLOAT, @sShiftNum int, @sNormIntAmt NUMERIC(18, 4)
	declare @sIntRate NUMERIC(18, 4), @sCanModify varchar(1), @sLastCalcDt datetime
	declare @sBeginDate datetime, @sEndDate datetime, @sDaysNum int, @sChipPeriod nvarchar(20)
	declare @sLastAmt NUMERIC(18, 4), @sLastDate datetime, @sLastShift int, @sNewAmt NUMERIC(18, 4)
	declare @sCTRowNo bigint, @sDefaltMainCompNo int, @sCTCageCodeIn varchar(14), @sCTDate datetime, @sCTShift nvarchar(1),
		@sCTRemark nvarchar(500), @sCTPeriodCodeIn varchar(20), @sCTGuid varchar(30), @sCTGrpTotAmt_Cash NUMERIC(18, 4)
	declare @sUpdateCount int, @sContext_info varbinary(128)
	declare @sBeginChipShift int, @sBeginChipDate datetime, @sEndChipShift int, @sEndChipDate datetime, @sIOUOverDueShiftNum int
	declare @sLastOverDueIOU int, @sIsIncludeSpecialIOUOverDue varchar(1)
	declare @sLineGrp nvarchar(10)

	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info

	create table #taAgent (
		wAgentCodeIn varchar(14),
		wAmtBF NUMERIC(18, 4),
		wStartDate datetime,
		wEndDate datetime,
		wCurrCode varchar(3)
	);

	create table #taInterest_Shift (
		wAgentCodeIn varchar(14),		
		wChipDate datetime,	
		wChipShift int,
		wChipOpen NUMERIC(18, 4) default 0,
		wChipClose NUMERIC(18, 4) default 0,		
		wOverDueIOUAmt NUMERIC(18, 4) default 0,		
		wIOUAmt NUMERIC(18, 4) default 0,
		wInterest NUMERIC(18, 4) default 0,
		wInterestOverDueDeduct NUMERIC(18, 4) default 0,
		wCurrCode varchar(3),
		);

	create table #taInterest (
		wAgentCodeIn varchar(14),		
		wDate datetime,		
		-------------------------------
		wShift1_Open NUMERIC(18, 4) default 0,
		wShift1_Close NUMERIC(18, 4) default 0,
		wShift2_Open NUMERIC(18, 4) default 0,
		wShift2_Close NUMERIC(18, 4) default 0,
		wShift3_Open NUMERIC(18, 4) default 0,
		wShift3_Close NUMERIC(18, 4) default 0,
		-------------------------------
		wShift1_Interest NUMERIC(18, 4) default 0,
		wShift2_Interest NUMERIC(18, 4) default 0,
		wShift3_Interest NUMERIC(18, 4) default 0,
		wShift1_OverDueIOUAmt NUMERIC(18, 4) default 0,
		wShift2_OverDueIOUAmt NUMERIC(18, 4) default 0,
		wShift3_OverDueIOUAmt NUMERIC(18, 4) default 0,
		wShift1_IOUAmt NUMERIC(18, 4) default 0,
		wShift2_IOUAmt NUMERIC(18, 4) default 0,
		wShift3_IOUAmt NUMERIC(18, 4) default 0,
		-------------------------------
		wTotalInterest NUMERIC(18, 4) default 0,
		wTotalInterestOverDueDeduct NUMERIC(18, 4) default 0,
		wCurrCode varchar(3),
		wFxRate NUMERIC(12,6),
		);

	create table #taAgentOverDue (
		wAgentCodeIn varchar(14),
		wOverDueDate datetime,
		wOverDueIOU numeric(18,4) default 0,
		wIOU numeric(18,4) default 0,
		wOverDueSpecialY numeric(18,4) default 0,
		wSpecialY numeric(18,4) default 0,
		wOverDueSpecialF numeric(18,4) default 0,
		wSpecialF numeric(18,4) default 0,
		wCurrCode varchar(3)
	);

	create table #taPeriodNum (
		wDay int,
		wCutOffDate datetime
	);

	create table #taAgentOverDueExclude (
		wAgentCodeIn varchar(14));

	Create table #sLineGrpLst
	(
		wLineGrp nvarchar(10)
	);

	set @sLineGrp = @pUserLineGrp;

	-- 2013-07-31 暫時改用中央帳房, 遲下改番			
	IF dbo.fnIsOverseaLocation(@pRowCompNo, '') ='N' BEGIN
		SET @sDefaltMainCompNo = 95; --(Select wCompNo From mCompany Where wMain=1)
	END	
	ELSE BEGIN
		SET @sDefaltMainCompNo = dbo.fnGetMainCompNo(@pRowCompNo, '');
	END
	-- For all 外線
	IF (@pUserLineGrp != '') BEGIN		
		SET @sDefaltMainCompNo = @pRowCompNo;
		--SET @sDefaltMainCompNo= (select top 1 wCompNo From mCompanyLineGrp 
		--							where (wEffectYearMth <= @pYear+@pMonth And (wExpireYearMth='' or wExpireYearMth>=@pYear+@pMonth) )
		--								 And wLineGrp = @sLineGrp
		--							Order by wEffectYearMth)
	END

	select @sBeginDate = wStartDate, @sEndDate = wEndDate 
		from mSettlePeriod where wCompNo = @sDefaltMainCompNo and wYear + wMonth = @pYear + @pMonth 
	set @sDaysNum = datediff(dd, @sBeginDate, @sEndDate) + 1
	set @sNow = GETDATE() 
	set @sUpdateDate = null

	-------------------------------------------------------------------------------	
	--- Get LineGrp List
	Declare @sInclude smallint
	IF (@sLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO #sLineGrpLst
			select wLineGrp 
			from mCompanyLineGrp 
			where (wEffectYearMth <= @pYear+@pMonth And (wExpireYearMth='' or wExpireYearMth>=@pYear+@pMonth) )
			       and wLineGrp != '' 
			group by wLineGrp
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @sLineGrp
	END

	-------------------------------------------------------------------------------
	DECLARE @sChkFullInterestRate INT=0
	;with 
		ChipCurrCode as (
			Select mc.wCurrCode
			from eChipTran ec
				left join mCompany mc on ec.wCompNo  = mc.wCompNo
				LEFT JOIN mAgent a ON a.wAgentCodeIn = ec.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp in (a.wLineGrp, a.wViewGrp)
			where ec.wType = 'B' and ec.wDate < @sBeginDate 			
					AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))			
			group by mc.wCurrCode )
	SELECT @sChkFullInterestRate = COUNT(*) FROM ChipCurrCode 
		WHERE wCurrCode NOT IN (SELECT wCurrCode FROM mInterestRate WHERE wYear=@pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp)

	-------------------------------------------------------------------------------
	if @sChkFullInterestRate > 0 begin
		set @pRtnCode = 1
		set @pErrMessage = N'這個月份利率不齊全: ' + @pYear + @pMonth
		raiserror (@pErrMessage, 11, 1)
	end;

	-------------------------------------------------------------------------------	
	--- Include the Special IOU Over Due start at 201403
	set @sIsIncludeSpecialIOUOverDue = (CASE WHEN @pYear + @pMonth < '201403' THEN 'N' ELSE 'Y' END)

	set @sIntRate = null
	select @sIntRate = wInterestRate, @sCanModify = wCanModify, @sLastCalcDt = wLastCalcDt 
		from mInterestRate where wYear=@pYear and wMonth=@pMonth And wUserLineGrp = @sLineGrp

	if @sIntRate is null begin
		set @pRtnCode = 1
		set @pErrMessage = N'這個月份找不到利率: ' + @pYear + @pMonth
		raiserror (@pErrMessage, 11, 1)
	end;
	
	------------------------------------------------------------------------------------------------------------------
	--- Get Existing Record
	IF (@pOverwrite = 'N') begin
		if (select count(*) From eChipIntTmp_Dtl Where wPeriod = @pYear + @pMonth And wUserLineGrp = @sLineGrp And (@pAgentCodeIn = '' Or wAgentCodeIn = @pAgentCodeIn)) > 0 begin
			Select a.wAgentCode, a.wAgentCode_Display, a.wAgentCodeIn, a.wCName as wAgentName, m.* 
				from eChipIntTmp_Dtl m inner join mAgent a on m.wAgentCodeIn = a.wAgentCodeIn
				Where wPeriod = @pYear + @pMonth And wUserLineGrp = @sLineGrp 
					And (@pAgentCodeIn = '' Or m.wAgentCodeIn = @pAgentCodeIn)
				Order by a.wSort1, a.wSort2, a.wSort3;
			return; 	
		end		
	END	
	------------------------------------------------------------------------------------------------------------------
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
			
	-- have store transaction before begin date
	;with 
		ChipSum as (
			select wAgentCodeIn, wCurrCode, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt  
				from eChipTran 
				where wType = 'B' 
				and wdate < @sBeginDate 
				group by wAgentCodeIn, wCurrCode)
	insert into #taAgent (wAgentCodeIn, wAmtBF, wStartDate, wEndDate, wCurrCode)
	select cs.wAgentCodeIn, wAmt, null, null, wCurrCode
		from ChipSum cs 
			inner join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp in (a.wLineGrp, a.wViewGrp)
		where a.wType ='agent' and a.wStatus='A' and a.wStoreNoInt <> 'Y' and cs.wAmt <> 0  
			and (@pAgentCodeIn = '' Or cs.wAgentCodeIn = @pAgentCodeIn)
			AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))

	-- find those Agents had deposit in this period but not before and set the BF balance to 0 and store to temp table #taAgent
	;with 
		ChipTran as (
			select wAgentCodeIn, wCurrCode, min(wDate) as wStartDate, max(wDate) as wEndDate
			from eChipTran 
			where wType = 'B' 
			and wdate between @sBeginDate and @sEndDate 
			Group by wagentCodeIn, wCurrCode
			)
	insert into #taAgent (wAgentCodeIn, wAmtBF, wStartDate, wEndDate, wCurrCode)
	select ct.wAgentCodeIn, 0, wStartDate, wEndDate, wCurrCode
		from ChipTran ct 
			inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp in (a.wLineGrp, a.wViewGrp)
		where a.wType='agent' and a.wStatus ='A' and a.wStoreNoInt <> 'Y'
			and ct.wAgentCodeIn not in (select wAgentCodeIn from #taAgent)
			and (@pAgentCodeIn = '' Or ct.wAgentCodeIn = @pAgentCodeIn)
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))

	-----------------------------------------------------------------------------------------------------------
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
	Insert into #taPeriodNum
		Select wDay, wCutOffDate From PeriodNum
	----
	;With cteNormalIOU as (		-- IOU
		Select iou.wRefNo, iou.wAgentCodeIn, iou.wCurrCode, p.wCutOffDate, sum(iou.wAmount) as wAmount,		
				(CASE WHEN (datediff(day, CONVERT(date, max(ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))), p.wCutOffDate )+1-max(iou.wCreditDay)) > 0 THEN 'Y' ELSE 'N' END) as wIsOverDue
		FROM 
			(eIOUTran iou inner join #taAgent ag on iou.wAgentCodeIn=ag.wAgentCodeIn) cross join #taPeriodNum p 
		WHERE
			iou.wTranType IN ('SO','IO','CIO') 
			And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > p.wCutOffDate )
			And Convert(date, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) <= p.wCutOffDate 
			And (iou.wAgentCodeInRoll='' or iou.wAgentCodeInRoll is null or iou.wAgentCodeIn = iou.wAgentCodeInRoll)	-- now no record which is iou.wAgentCodeIn <> iou.wAgentCodeInRoll at LineGrp=''
		Group by iou.wRefNo, iou.wAgentCodeIn, iou.wCurrCode, p.wCutOffDate
	)
	,cteNormalIOU_Set as (		-- Get 營運 & 海外單 (暫存, 害人未取 要當Overdue 來抵銷)
		Select iou.wRefNo, iou.wAgentCodeIn, iou.wCurrCode, iou.wCutOffDate, iou.wAmount, 
			isnull(SUM(ious.wAmount),0) as wSettleAmount, iou.wIsOverDue			
		from 
			cteNormalIOU iou
			Left Join eIOUTran ious on iou.wRefNo = ious.wRefNo And ious.wTranType IN ('SR','IR','CIR') And Convert(date, ISNULL(ious.wCheckOutDateTime,ious.wCurDateTime)) <= iou.wCutOffDate 
		Group by iou.wRefNo, iou.wAgentCodeIn, iou.wCurrCode, iou.wCutOffDate, iou.wAmount, iou.wIsOverDue
	)
	,cteSpecialIOU as (
		Select iou.wType, iou.wRefNo, iou.wAgentCodeIn, iou.wCurrCode, p.wCutOffDate, Sum(iou.wAmount) as wAmount,
				(CASE WHEN (datediff(day, CONVERT(date, max(iou.wCurDateTime)), p.wCutOffDate)+1-max(iou.wCreditDay)) > 0 or max(iou.wTranType) IN ('TSO','CWO')  
				      THEN 'Y' ELSE 'N' END) as wIsOverDue
		from 
			(eSpecialIOUTran iou inner join #taAgent ag on iou.wAgentCodeIn=ag.wAgentCodeIn) cross join #taPeriodNum p
		Where 
			@sIsIncludeSpecialIOUOverDue = 'Y'
			And iou.wTranType IN ('SO','IO','CIO','TSO','CWO') 
			And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > p.wCutOffDate)
			And Convert(date, iou.wCurDateTime) <= p.wCutOffDate
		Group by iou.wType, iou.wRefNo, iou.wAgentCodeIn, iou.wCurrCode, p.wCutOffDate
	)
	,cteSpecialIOU_Set as (
		Select iou.wType, iou.wRefNo, iou.wAgentCodeIn, iou.wCurrCode, iou.wCutOffDate, iou.wAmount, 
			isnull(SUM(ious.wAmount),0) as wSettleAmount, iou.wIsOverDue
		from 
			cteSpecialIOU iou
			Left Join eSpecialIOUTran ious on iou.wRefNo = ious.wRefNo And ious.wTranType IN ('SR','IR','CIR','TSR','CWR') And Convert(date, ious.wCurDateTime) <= iou.wCutOffDate
		Group by iou.wType, iou.wRefNo, iou.wAgentCodeIn, iou.wCurrCode, iou.wCutOffDate, iou.wAmount, iou.wIsOverDue 
	)
	,cteAgentOverDue as (
		Select wAgentCodeIn, wCurrCode, wCutOffDate, 
				sum((CASE WHEN wIsOverDue='Y' THEN wAmount-wSettleAmount ELSE 0 END)) as wOverDueIOU, sum(wAmount-wSettleAmount) as wIOU, 
				0 as wOverDueSpecialY, 0 as wSpecialY, 0 as wOverDueSpecialF, 0 as wSpecialF
			From cteNormalIOU_Set
		Group by wAgentCodeIn, wCurrCode, wCutOffDate Having sum(wAmount-wSettleAmount) > 0		
		union all 
		Select wAgentCodeIn, wCurrCode, wCutOffDate, 
			0 as wOverDueIOU, 0 as wIOU,			
			Sum((CASE WHEN wType = 'Y' And wIsOverDue='Y' THEN wAmount-wSettleAmount ELSE 0 END)) as wOverDueSpecialY,
			Sum((CASE WHEN wType = 'Y' THEN wAmount-wSettleAmount ELSE 0 END)) as wSpecialY,
			Sum((CASE WHEN wType = 'F' And wIsOverDue='Y' THEN wAmount-wSettleAmount ELSE 0 END)) as wOverDueSpecialF,
			Sum((CASE WHEN wType = 'F' THEN wAmount-wSettleAmount ELSE 0 END)) as wSpecialF					
			From cteSpecialIOU_Set
		Group by wAgentCodeIn, wCurrCode, wCutOffDate Having 
				sum((CASE WHEN wType = 'Y' THEN wAmount-wSettleAmount ELSE 0 END)) > 0  Or
				sum((CASE WHEN wType = 'F' THEN wAmount-wSettleAmount ELSE 0 END)) > 0
	)
	Insert into #taAgentOverDue (wAgentCodeIn, wOverDueDate, wOverDueIOU, wIOU, wOverDueSpecialY, wSpecialY, wOverDueSpecialF, wSpecialF, wCurrCode)	
	Select wAgentCodeIn, wCutOffDate, 
			Sum(isnull(wOverDueIOU,0)) as wOverDueIOU, Sum(isnull(wIOU,0)) as wIOU, 
			(CASE WHEN Sum(isnull(wOverDueSpecialY,0)) <0 THEN 0 ELSE Sum(isnull(wOverDueSpecialY,0)) END) as wOverDueSpecialY, 
			Sum(isnull(wSpecialY,0)) as wSpecialY, 
			(CASE WHEN Sum(isnull(wOverDueSpecialF,0)) <0 THEN 0 ELSE Sum(isnull(wOverDueSpecialF,0)) END) as wOverDueSpecialF, 
			Sum(isnull(wSpecialF,0)) as wSpecialF, wCurrCode
		From cteAgentOverDue
		Group by wAgentCodeIn, wCutOffDate, wCurrCode
--select * from #taAgentOverDue;return;

	-----------------------------------------------------------------------------------------------------------
	---- Get Chip Amount and Calculate Interest
	declare cuAgent cursor FORWARD_ONLY for		
		select wAgentCodeIn, wCurrCode, wAmtBF, wStartDate, wEndDate from #taAgent
			order by wAgentCodeIn 

	open cuAgent
	fetch next from cuAgent into @wAgentCodeIn, @wCurrCode, @wAmtBF, @wStartDate, @wEndDate
	while (@@FETCH_STATUS = 0) 
	begin

		-- if no trans in the month, just calc the interest based on the last month balance
		if not exists (
			select RowId 
				from eChipTran where wType = 'B' 
				and wDate between @sBeginDate and @sEndDate 			
				and wCurrCode = @wCurrCode	
				and wAgentCodeIn = @wAgentCodeIn ) begin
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
			;with ShiftList as (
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
			Insert into #taInterest (wAgentCodeIn, wDate, wShift1_Open, wShift1_Close, wShift2_Open, wShift2_Close, wShift3_Open, wShift3_Close,
									 wShift1_Interest, wShift2_Interest, wShift3_Interest, wShift1_OverDueIOUAmt, wShift2_OverDueIOUAmt, wShift3_OverDueIOUAmt,
									 wShift1_IOUAmt, wShift2_IOUAmt, wShift3_IOUAmt, wTotalInterest, wTotalInterestOverDueDeduct, wCurrCode)
			Select wAgentCodeIn, wChipDate, 
					sum(wShift1_Open) as wShift1_Open, sum(wShift1_Close) as wShift1_Close, 
					sum(wShift2_Open) as wShift2_Open, sum(wShift2_Close) as wShift2_Close, 
					sum(wShift3_Open) as wShift3_Open, sum(wShift3_Close) as wShift3_Close, 
					sum(wShift1_Interest) as wShift1_Interest, sum(wShift2_Interest) as wShift2_Interest, sum(wShift3_Interest) as wShift3_Interest, 
					sum(wShift1_OverDueIOUAmt) as wShift1_OverDueIOUAmt, sum(wShift2_OverDueIOUAmt) as wShift2_OverDueIOUAmt, sum(wShift3_OverDueIOUAmt) as wShift3_OverDueIOUAmt,
					sum(wShift1_IOUAmt) as wShift1_IOUAmt, sum(wShift2_IOUAmt) as wShift2_IOUAmt, sum(wShift3_IOUAmt) as wShift3_IOUAmt, 
					sum(wShift1_Interest+ wShift2_Interest+ wShift3_Interest) as wTotalInterest,
					sum(wShift1_InterestOverDueDeduct+ wShift2_InterestOverDueDeduct+ wShift3_InterestOverDueDeduct) as wTotalInterestOverDueDeduct,
					wCurrCode
				From (
					Select @wAgentCodeIn as wAgentCodeIn, s.wChipDate, 
						---
						(CASE WHEN s.wChipShift=1 THEN @wAmtBF ELSE 0 END) as wShift1_Open,
						(CASE WHEN s.wChipShift=1 THEN @wAmtBF ELSE 0 END) as wShift1_Close,
						(CASE WHEN s.wChipShift=2 THEN @wAmtBF ELSE 0 END) as wShift2_Open,
						(CASE WHEN s.wChipShift=2 THEN @wAmtBF ELSE 0 END) as wShift2_Close,
						(CASE WHEN s.wChipShift=3 THEN @wAmtBF ELSE 0 END) as wShift3_Open,
						(CASE WHEN s.wChipShift=3 THEN @wAmtBF ELSE 0 END) as wShift3_Close,
						---
						(CASE WHEN s.wChipShift=1 And @wAmtBF>0 THEN (@wAmtBF * @sIntRatePerShift) ELSE 0 END) as wShift1_Interest,
						(CASE WHEN s.wChipShift=2 And @wAmtBF>0 THEN (@wAmtBF * @sIntRatePerShift) ELSE 0 END) as wShift2_Interest,
						(CASE WHEN s.wChipShift=3 And @wAmtBF>0 THEN (@wAmtBF * @sIntRatePerShift) ELSE 0 END) as wShift3_Interest,
						isnull((o.wOverDueIOU + o.wOverDueSpecialY + o.wOverDueSpecialF),0) as wShift1_OverDueIOUAmt,
						isnull((o.wOverDueIOU + o.wOverDueSpecialY + o.wOverDueSpecialF),0) as wShift2_OverDueIOUAmt,
						isnull((o.wOverDueIOU + o.wOverDueSpecialY + o.wOverDueSpecialF),0)  as wShift3_OverDueIOUAmt,
						isnull((o.wIOU + o.wSpecialY + o.wSpecialF),0) as wShift1_IOUAmt,
						isnull((o.wIOU + o.wSpecialY + o.wSpecialF),0) as wShift2_IOUAmt,
						isnull((o.wIOU + o.wSpecialY + o.wSpecialF),0)  as wShift3_IOUAmt,
						---
						(CASE WHEN s.wChipShift=1 And isnull(o.wOverDueIOU + o.wOverDueSpecialY + o.wOverDueSpecialF,0) > 0 And @wAmtBF>0 
								THEN (@wAmtBF * @sIntRatePerShift) ELSE 0 END) as wShift1_InterestOverDueDeduct,
						(CASE WHEN s.wChipShift=2 And isnull(o.wOverDueIOU + o.wOverDueSpecialY + o.wOverDueSpecialF,0) > 0 And @wAmtBF>0 
								THEN (@wAmtBF * @sIntRatePerShift) ELSE 0 END) as wShift2_InterestOverDueDeduct,
						(CASE WHEN s.wChipShift=3 And isnull(o.wOverDueIOU + o.wOverDueSpecialY + o.wOverDueSpecialF,0) > 0  And @wAmtBF>0 
								THEN (@wAmtBF * @sIntRatePerShift) ELSE 0 END) as wShift3_InterestOverDueDeduct,
						@wCurrCode as wCurrCode
					from ShiftList s Left join #taAgentOverDue o on o.wAgentCodeIn = @wAgentCodeIn And o.wCurrCode = @wCurrCode And o.wOverDueDate = s.wIOUDate
				) as p
				Group by p.wAgentCodeIn, p.wChipDate, p.wCurrCode
--select * from #taInterest;return;
		end
		else begin
			set @sLastAmt = @wAmtBF;
			set @sIntAmt = 0;
			set @sNormIntAmt = 0;

			-- set the last date & shift to end of last month
			set @sLastDate = DATEADD(dd, -1, @sBeginDate)
			set @sLastShift = 3
			-- get ready the recordset for an agent's ChipTran Records
			declare cuChipTran cursor FORWARD_ONLY for
				Select p.wDate, p.wShift, p.wAmt
				From (
					select wDate, wShift, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt 
						from eChipTran 
						where wType = 'B' 							
							and wDate between @sBeginDate and @sEndDate 
							and wAgentCodeIn = @wAgentCodeIn 
							and wCurrCode =@wCurrCode
						group by wDate, wShift 
					union all
					Select @sEndDate, 3, 0
						Where (Select count(*) from eChipTran where wType = 'B' and wDate= @sEndDate And wShift= 3 and wAgentCodeIn = @wAgentCodeIn)= 0
				) as p
				order by p.wDate, p.wShift 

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
				set @sNewAmt = @wAmt + @sLastAmt;
				;with 
					ShiftList as (
						select 
							wChipShift = @sBeginChipShift, 
							wChipDate = @sBeginChipDate,
							wIOUDate = case when @sBeginChipShift <= 2 then @sBeginChipDate else dateadd(day,1,@sBeginChipDate) end,
							wIsLastTran = (CASE WHEN @sBeginChipDate = @sEndChipDate And @sBeginChipShift = @sEndChipShift THEN 'Y' ELSE 'N' END)
						union all
						select 
							wChipShift = case when wChipShift <= 2 then wChipShift+1 else 1 end,
							wChipDate  = case when wChipShift <= 2 then wChipDate else DATEADD(day,1,wChipDate) end,
							wIOUDate = case when wChipShift = 1 then wChipDate else DATEADD(day,1,wChipDate) end,
							wIsLastTran = (CASE WHEN wChipDate = @sEndChipDate And @sBeginChipShift = @sEndChipShift THEN 'Y' ELSE 'N' END)
							from ShiftList 
							where wChipDate < @sEndChipDate or (wChipDate = @sEndChipDate and wChipShift < @sEndChipShift)
				)
				Insert into #taInterest_Shift (wAgentCodeIn, wChipDate, wChipShift, wChipOpen, wChipClose, wOverDueIOUAmt, wIOUAmt, wInterest, wInterestOverDueDeduct, wCurrCode)
					Select @wAgentCodeIn as wAgentCodeIn, s.wChipDate, s.wChipShift, --@sIntRatePerShift, (@sLastAmt * @sIntRatePerShift), (@sNewAmt * @sIntRatePerShift),
						---
						@sLastAmt as wChipOpen,
						(CASE WHEN s.wChipDate= @wDate and s.wChipShift= @wShift THEN @sNewAmt ELSE @sLastAmt END) as wChipClose,
						---
						isnull((o.wOverDueIOU + o.wOverDueSpecialY + o.wOverDueSpecialF),0) as wOverDueIOUAmt,
						isnull((o.wIOU + o.wSpecialY + o.wSpecialF),0) as wIOUAmt,
						(CASE WHEN (s.wChipDate!= @wDate Or s.wChipShift!= @wShift) And @sLastAmt >0 
										THEN (@sLastAmt * @sIntRatePerShift)
							  WHEN s.wChipDate= @wDate And s.wChipShift= @wShift And (@sLastAmt > @sNewAmt) And @sNewAmt > 0 
										THEN (@sNewAmt * @sIntRatePerShift)
							  WHEN s.wChipDate= @wDate And s.wChipShift= @wShift And (@sLastAmt <= @sNewAmt) And @sLastAmt > 0 
										THEN (@sLastAmt * @sIntRatePerShift)
							  ELSE 0 END) as wInterest,
						---
						(CASE WHEN (s.wChipDate!= @wDate Or s.wChipShift!= @wShift) And @sLastAmt >0 
										THEN (@sLastAmt * @sIntRatePerShift)
							  WHEN s.wChipDate= @wDate And s.wChipShift= @wShift And (@sLastAmt > @sNewAmt) And @sNewAmt > 0 
										THEN (@sNewAmt * @sIntRatePerShift)
							  WHEN s.wChipDate= @wDate And s.wChipShift= @wShift And (@sLastAmt <= @sNewAmt) And @sLastAmt > 0 
										THEN (@sLastAmt * @sIntRatePerShift)
							  ELSE 0 END) *
						(CASE WHEN isnull(o.wOverDueIOU + o.wOverDueSpecialY + o.wOverDueSpecialF,0) > 0 THEN 1 ELSE 0 END) as wInterestOverDueDeduct,
						@wCurrCode
					from ShiftList s Left join #taAgentOverDue o on o.wAgentCodeIn = @wAgentCodeIn And o.wCurrCode = @wCurrCode And o.wOverDueDate = s.wIOUDate
	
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
			----			
		end
		fetch next from cuAgent into @wAgentCodeIn, @wCurrCode, @wAmtBF, @wStartDate, @wEndDate
	end

	CLOSE cuAgent
	DEALLOCATE cuAgent;
	-----------------------------------------------------------------------------------------------------------
--select * from #taInterest_Shift;return;
	---- Add taInterest_Shift to taInterest table
	Insert into #taInterest (wAgentCodeIn, wDate, wShift1_Open, wShift1_Close, wShift2_Open, wShift2_Close, wShift3_Open, wShift3_Close,
							 wShift1_Interest, wShift2_Interest, wShift3_Interest, wShift1_OverDueIOUAmt, wShift2_OverDueIOUAmt, wShift3_OverDueIOUAmt,
							 wShift1_IOUAmt, wShift2_IOUAmt, wShift3_IOUAmt, wTotalInterest, wTotalInterestOverDueDeduct, wCurrCode)
		Select wAgentCodeIn, wChipDate, 
				sum((CASE WHEN p.wChipShift=1 THEN p.wChipOpen ELSE 0 END)) as wShift1_Open, 
				sum((CASE WHEN p.wChipShift=1 THEN p.wChipClose ELSE 0 END)) as wShift1_Close, 
				sum((CASE WHEN p.wChipShift=2 THEN p.wChipOpen ELSE 0 END)) as wShift2_Open, 
				sum((CASE WHEN p.wChipShift=2 THEN p.wChipClose ELSE 0 END)) as wShift2_Close, 
				sum((CASE WHEN p.wChipShift=3 THEN p.wChipOpen ELSE 0 END)) as wShift3_Open, 
				sum((CASE WHEN p.wChipShift=3 THEN p.wChipClose ELSE 0 END)) as wShift3_Close, 
				----
				sum((CASE WHEN p.wChipShift=1 THEN p.wInterest ELSE 0 END)) as wShift1_Interest, 
				sum((CASE WHEN p.wChipShift=2 THEN p.wInterest ELSE 0 END)) as wShift2_Interest, 
				sum((CASE WHEN p.wChipShift=3 THEN p.wInterest ELSE 0 END)) as wShift3_Interest, 
				sum((CASE WHEN p.wChipShift=1 THEN p.wOverDueIOUAmt ELSE 0 END)) as wShift1_OverDueIOUAmt, 
				sum((CASE WHEN p.wChipShift=2 THEN p.wOverDueIOUAmt ELSE 0 END)) as wShift2_OverDueIOUAmt, 
				sum((CASE WHEN p.wChipShift=3 THEN p.wOverDueIOUAmt ELSE 0 END)) as wShift3_OverDueIOUAmt, 
				sum((CASE WHEN p.wChipShift=1 THEN p.wIOUAmt ELSE 0 END)) as wShift1_IOUAmt, 
				sum((CASE WHEN p.wChipShift=2 THEN p.wIOUAmt ELSE 0 END)) as wShift2_IOUAmt, 
				sum((CASE WHEN p.wChipShift=3 THEN p.wIOUAmt ELSE 0 END)) as wShift3_IOUAmt, 
				----
				sum(p.wInterest) as wTotalInterest,
				sum(p.wInterestOverDueDeduct) as wTotalInterestOverDueDeduct,
				wCurrCode
			From #taInterest_Shift p
			Group by p.wAgentCodeIn, p.wChipDate, p.wCurrCode
	-----------------------------------------------------------------------------------------------------------
	----UPDATE wFxRate 
	Declare @sYearMth varchar(6)
	SET @sYearMth = convert(varchar(6), getdate(), 112);
	
	;With CurrPeriodSet as (
		Select * from dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '')
	)
	UPDATE t SET wFxRate = cps.wFxRate
		FROM #taInterest t
		inner join CurrPeriodSet cps on t.wCurrCode=cps.wCurr

	-- SHR_MODE ----------------------------------------------------------------
    CREATE TABLE #sAgentCodeIn (
    	wAgentCodeIn varchar(14)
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
	IF (@pOverwrite = 'Y') begin
		Delete From eChipIntTmp_Dtl Where wPeriod = @pYear + @pMonth And wUserLineGrp = @sLineGrp And (@pAgentCodeIn = '' Or wAgentCodeIn = @pAgentCodeIn)
	END
	---
	Insert into eChipIntTmp_Dtl (wPeriod, wAgentCodeIn, wDate, wShift1_Open, wShift1_Close, wShift2_Open, wShift2_Close, wShift3_Open, wShift3_Close, wShift1_Interest, 
                        wShift2_Interest, wShift3_Interest, wShift1_OverDueIOUAmt, wShift2_OverDueIOUAmt, wShift3_OverDueIOUAmt, 
						wShift1_IOUAmt, wShift2_IOUAmt, wShift3_IOUAmt, wTotalInterest, wTotalInterestOverDueDeduct, wCurrCode, wFxRate, wUserLineGrp)
		Select @pYear+@pMonth, wAgentCodeIn, wDate, wShift1_Open, wShift1_Close, wShift2_Open, wShift2_Close, wShift3_Open, wShift3_Close, wShift1_Interest, 
                wShift2_Interest, wShift3_Interest, wShift1_OverDueIOUAmt, wShift2_OverDueIOUAmt, wShift3_OverDueIOUAmt, 
				wShift1_IOUAmt, wShift2_IOUAmt, wShift3_IOUAmt, wTotalInterest, wTotalInterestOverDueDeduct, wCurrCode, wFxRate, @sLineGrp
		From #taInterest m
	---
	Select a.wAgentCode, a.wAgentCode_Display, a.wAgentCodeIn, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, m.*
		from eChipIntTmp_Dtl m inner join mAgent a on m.wAgentCodeIn = a.wAgentCodeIn 
		Where wPeriod = @pYear + @pMonth And wUserLineGrp = @sLineGrp 
				And (@pAgentCodeIn = '' Or m.wAgentCodeIn = @pAgentCodeIn)
		order by a.wSort1, a.wSort2, a.wSort3 
	------------------------------------------------------------------------------
    set @pRtnCode = 0
    set @pErrMessage = ''
   
    RETURN 0   
end try
begin catch
	/*
    If @@trancount <> 0 rollback tran    
	*/
	RETURN -1
END CATCH

	IF OBJECT_ID('tempdb..#taAgent') IS NOT NULL
		DROP TABLE #taAgent
	IF OBJECT_ID('tempdb..#taInterest_Shift') IS NOT NULL
		DROP TABLE #taInterest_Shift
	IF OBJECT_ID('tempdb..#taInterest') IS NOT NULL
		DROP TABLE #taInterest
	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn
	IF OBJECT_ID('tempdb..#taAgentOverDue') IS NOT NULL
		DROP TABLE #taAgentOverDue
	IF OBJECT_ID('tempdb..#taPeriodNum') IS NOT NULL
		DROP TABLE #taPeriodNum
	IF OBJECT_ID('tempdb..#taAgentOverDueExclude') IS NOT NULL
		DROP TABLE #taAgentOverDueExclude
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
END