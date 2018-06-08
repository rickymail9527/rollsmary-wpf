SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCalcChipTranInterest]
(	/* 月結->存款回贈, 月結派息總報表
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
	/*
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','Y',10,1,'01/24/2014 00:00:00','N','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','01','N','Y',10,1,'12/24/2014 00:00:00','N','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','Y',10,1,'04/16/2014 00:00:00','N','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','N',10,1,'01/24/2014 00:00:00','Y','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','N',10,1,'01/24/2014 00:00:00','Y','','','AA1'
		---
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','Y','N',19, 0,'01/24/2014 00:00:00','N','','Q',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','N',19, 0,'01/24/2014 00:00:00','Y','','Q','QS376'
		exec [dbo].[spaCalcChipTranInterest] null,null,'2014','04','N','N',10,1,'01/24/2014 00:00:00','Y','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2014','04','Y','N',10,1,'01/24/2014 00:00:00','N','','',''
		exec [spq].[GetCalcChipTranInterest] '','','2014','06','Y','Y',0,'','20161026','N','','','',''
	*/
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pYear varchar(4) = null,
	@pMonth varchar(2) = null,
	@pConfirmUpdate nvarchar(1) = 'N',			-- Y - Insert eChipIntTmp, eChipTran
	@pGenerateData nvarchar(1) = 'N',			-- Y - Insert eChipIntTmp
	@pRowCompNo int,
	@pRowCageCodeIn varchar(10),
	@pUpdBy bigint,
	@pUpdDt datetime2,
	@pViewOnly char(1) = 'N',					-- Y - View Only not Insert into any table
    @pAgentCodeIn		varchar(14) = '',
	@pUserLineGrp		NVARCHAR(10) = '',
	@pReCalAgentCode	NVARCHAR(20) = '',		-- Utility- Use for re-calculate the Result Only but not update eChipIntTmp, eChipTran 
	@pBatchNo			NVARCHAR(17)= ''
)
AS 

BEGIN

/*
	-- For VS GET EDMX
	select 
    	GETDATE() as wUpdateDate, a.wAgentCode, a.wAgentCodeIn, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
		CAST(0 AS NUMERIC(18, 4)) AS wInterest, CAST(0 AS NUMERIC(18, 4)) AS wNormInterst, CAST('' AS nvarchar(5)) AS wCurrCode, CAST('' AS nvarchar(15)) AS wLocationGrp,@pRowCompNo as wRowId,
		@pReCalAgentCode as wAgentCode_Display
	from 
		mAgent a
	order by a.wSort1, a.wSort2, a.wSort3 
	RETURN	
*/

/*
	當存款回贈 的LocationGrp 等於 @pLocationGrp  eChipTran 時 wCompNo 會等於 @pRowCompNo
	例子
	當 星際 Gen 存款回贈時 所有 mac01的存款回贈 於存咭 的wCompNo = 10
	SUN City 會派哂全部 LocationGrp 的存款回贈 
	其他地方如果是 mCompany wMain = 1 
	就會派去 wMain = 1 的公司度 其他的會派最細 wCompNo度
	外線只會派 Gen息的LocationGrp
	例子:  如果F Line 在MGM 派息 只會派 mac01 的存款回贈及 存咭的 wCompNo = 16

*/
BEGIN TRY
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
		
	declare @vProc nvarchar(50) = 'dbo.spaCalcChipTranInterest'
	
	declare @wAgentCodeIn varchar(14),@wCurrCode varchar(3), @wAmtBF NUMERIC(18, 4), @sNow datetime2, @sUpdateDate datetime,@wIntRate  NUMERIC(18,4),@wIntRatePerShift FLOAT,@wLocationGrp VARCHAR(15)

	declare @wDate datetime, @wShift char(1), @wAmt NUMERIC(18, 4)
	declare @sIntAmt NUMERIC(18, 4), @sShiftNum int, @sNormIntAmt NUMERIC(18, 4)
	declare @sCanModify varchar(1), @sLastCalcDt datetime
	declare @sBeginDate datetime, @sEndDate datetime, @sDaysNum int, @sChipPeriod varchar(6)
	declare @sLastAmt NUMERIC(18, 4), @sLastDate datetime, @sLastShift int, @sNewAmt NUMERIC(18, 4)
	declare @sCTRowNo bigint, @sDefaltMainCompNo int, @sDefaltMainCageCodeIn varchar(14), @sCTCageCodeIn varchar(14), @sCTDate datetime, @sCTShift char(1),
		@sCTRemark nvarchar(500), @sCTPeriodCodeIn varchar(14), @sCTGuid varchar(30), @sCTGrpTotAmt_Cash NUMERIC(18, 4)
	declare @sUpdateCount int, @sContext_info varbinary(128)
	declare @sBeginChipShift int, @sBeginChipDate datetime, @sEndChipShift int, @sEndChipDate datetime, @sIOUOverDueShiftNum int
	declare @sLastOverDueIOU int, @sLineGrp nvarchar(10),@sLocationGrp varchar(15)
	DECLARE @sDebitName nvarchar(50) = 'IR_SYSDEBUCTACC'
	--declare @pGenerateData nvarchar(1) = 'N'
	
	set @pViewOnly = Isnull(@pViewOnly, 'N')
	set @sLineGrp = @pUserLineGrp;

	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info

	--
	CREATE table #taAgent (
		wAgentCodeIn varchar(14),
		wLocationGrp varchar(15),
		wCurrCode varchar(3),
		wIntRate NUMERIC(18, 4) ,
		wIntRatePerShift FLOAT,
		wAmtBF NUMERIC(18, 4) );

	CREATE table #taInterest (
		wAgentCodeIn varchar(14),
		wCompNo	int,
		wCageCodeIn varchar(14),
		wCurrCode varchar(3),
		wFxRate NUMERIC(12,6),
		wInterest NUMERIC(18, 4),
		wNormInterst NUMERIC(18, 4),
		wIsDividend char(1),
		wLocationGrp varchar(15)
		);
	
	--CREATE table #taAgentHaveOverDueIOU (
	--	wAgentCodeIn varchar(18),
	--	wNoOfOverDueIOU int);

	CREATE table #taAgentOverDue (
		wAgentCodeIn varchar(14),
		wOverDueDate datetime		
	);

	CREATE table #taAgentOverDueExclude (
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3)
	);

	CREATE table #sLineGrpLst
	(
		wLineGrp nvarchar(10)
	);

	-- 2013-07-31 暫時改用中央帳房, 遲下改番			
	-----------------------------------------------------
	IF dbo.fnIsOverseaLocation(@pRowCompNo, '') ='N' BEGIN
		SET @sDefaltMainCompNo = 95; --(Select wCompNo From mCompany Where wMain=1)
		Select @sDefaltMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaltMainCompNo And wCageCode='001'
	END	
	ELSE BEGIN
		SET @sDefaltMainCompNo = dbo.fnGetMainCompNo(@pRowCompNo, '');
		Select @sDefaltMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaltMainCompNo And wCageCode='001'
	END
	-- For all 外線
	IF (@pUserLineGrp != '') BEGIN		
		SET @sDefaltMainCompNo = @pRowCompNo;	
		Select @sDefaltMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaltMainCompNo And wCageCode='001'
	END

	SELECT  @sLocationGrp = mc.wLocationGrp FROM mCompany mc WHERE mc.wCompNo = @pRowCompNo
	
	-----------------------------------------------------
	select @sBeginDate = wStartDate, @sEndDate = wEndDate 
		from mSettlePeriod where wCompNo = @sDefaltMainCompNo and wCageCodeIn = @sDefaltMainCageCodeIn
					 and wYear + wMonth = @pYear + @pMonth 

	--set @sBeginDate = cast(@pYear + '/' + @pMonth + '/01' as datetime)
	--set @sEndDate = dateadd(dd, -1, dateadd(m , 1, @sBeginDate))
	set @sDaysNum = datediff(dd, @sBeginDate, @sEndDate) + 1
	set @sNow = DATEADD(HOUR, 8, GETUTCDATE()) 
	set @sUpdateDate = null
		
	-------------------------------------------------------------------------------	
	select TOP 1  @sCanModify = wCanModify, @sLastCalcDt = wLastCalcDt 
		from mInterestRate where wYear=@pYear and wMonth=@pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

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
		END

		update mInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy
					where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)
	end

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
	-- Check Agent Code
	declare @sAgentCodeIn varchar(14) = '';
	if (@pReCalAgentCode != '') begin
		set @sAgentCodeIn = (select a.wAgentCodeIn from mAgent a
								Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
								where (a.wAgentCode = @pReCalAgentCode or a.wAgentCode_Src = @pReCalAgentCode or a.wAgentCode_Old = @pReCalAgentCode) 
									  AND wType IN ('AGENT','STORE') 
									  --AND wSTatus='A'
									  -- OP#6367  I/A 都可以有 "存款回贈"
									  AND wStatus in ('A','I')
									  AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null)))
		if @sAgentCodeIn is null begin
			set @pRtnCode = 5
			set @pErrMessage = N'Recalculate Agent not existed'
			raiserror (@pErrMessage, 11, 1)
		end
		SET @pConfirmUpdate = 'N';
		SET @pGenerateData = 'N';
		SET @pViewOnly = 'Y';
	end
	-------------------------------------------------------------------------------
	DECLARE @sChkFullInterestRate INT=0
	;with 
		cteAllChipTran AS (
			SELECT RowID, wCurrCode, wAgentCodeIn, wType, wDate FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wAgentCodeIn, wType, wDate FROM arch.vwChipTran AS vct WITH (nolock) 
		),
		ChipCurrCode as (
			Select ec.wCurrCode
			from cteAllChipTran ec
				LEFT JOIN mAgent a ON a.wAgentCodeIn = ec.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
			where ec.wType = 'B' and ec.wDate < @sBeginDate 			
					AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))			
			group by ec.wCurrCode )
	SELECT @sChkFullInterestRate = COUNT(*) FROM ChipCurrCode 
		WHERE wCurrCode NOT IN (SELECT wCurrCode FROM mInterestRate WHERE wYear=@pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp)

	-------------------------------------------------------------------------------
	if @sChkFullInterestRate > 0 begin
		set @pRtnCode = 1
		set @pErrMessage = N'這個月份利率不齊全: ' + @pYear + @pMonth
		raiserror (@pErrMessage, 11, 1)
	end;

	DECLARE @sCheckDebCard INT=0
		IF @pUserLineGrp = '' BEGIN 
			SELECT @sCheckDebCard = COUNT(*) FROM mSysTable mst WHERE mst.wItemCode = @sDebitName AND ISNULL(mst.wValue,'') != ''
		END 
		ELSE BEGIN
			SELECT @sCheckDebCard = COUNT(*) FROM mSysTable mst WHERE mst.wItemCode = @sdebitName + '_' + @pUserLineGrp AND ISNULL(mst.wValue,'') != ''
		END

		if @sCheckDebCard = 0 begin
			set @pRtnCode = 5
			set @pErrMessage = N'找不到內部派息咭'		 
			raiserror (@pErrMessage, 11, 1)
		END
	-------------------------------------------------------------------------------
	

	-------------------------------------------------------------------------------
	-- if already calc interest, use the existing interest record in eChipTran to generate report (Already Confirm Interest to db)
	if @sLastCalcDt is not null and @pViewOnly <> 'Y' begin

		;With TmpInt as (
				Select wAgentCodeIn,wCurrCode, sum(wNormInterst) as wNormInterest, sum(wInterest) as wInterest,wIsDividend,wLocationGrp
				From eChipIntTmp 
				Where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp
				Group by wAgentCodeIn,wCurrCode,wIsDividend,wLocationGrp
			)
		insert into #taInterest (wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp)
		--select e.wAgentCodeIn, e.wCashChip, isnull(ct.wNormInterest,0) from eChipTran e
		--	Left join TmpInt ct on ct.wAgentCodeIn = e.wAgentCodeIn
		--	where e.wCompNo = @sDefaltMainCompNo and e.wIsInterest='Y' and e.wInterestYearMth=@pYear+@pMonth ;
		select ct.wAgentCodeIn,wCurrCode, ct.wInterest, ct.wNormInterest,wIsDividend,wLocationGrp
			from TmpInt ct
	end
	-- if interest data already generated, preview the data from the temp table (for preview, need to GenerateData first)
	else if @pConfirmUpdate = 'N' and @pGenerateData = 'N' and @pViewOnly <> 'Y' begin

		if (select count(*) from eChipIntTmp where  wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp) AND wIsDividend = 'Y') = 0 begin
			--Print 'AAA'
			set @pRtnCode = 4
			set @pErrMessage = N'找不到暫存利息資料, 不可列印報表'
			raiserror (@pErrMessage, 11, 1)
		end
		insert into #taInterest (wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp)
		select wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp
			from eChipIntTmp 
			where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp 
	end
	-- Start generate interest based on the deposit record from eChipTran (for GenerateData / ConfirmUpdate)
	else begin

		/*******************************
		- for GenerateData = 'Y' (generate data to eChipIntTmp)
		- for ConfirmUpdate = 'Y' (generate data to eChipTran and will not generate or update eChipIntTmp)
		********************************/
		

		select @sCTDate=wDate, @sCTShift=wShift, @sCTCageCodeIn=wCageCodeIn From eCompShift 
			where wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null)
			and wCompNo = @sDefaltMainCompNo and wCageCodeIn = @sDefaltMainCageCodeIn
		if @sCTDate is null begin
			set @pRtnCode = 4
			set @pErrMessage = 'No record found in eCompShift for date, ' + convert(nvarchar, @sNow, 112)
			raiserror (@pErrMessage, 11, 1)
		END

		set @sCTPeriodCodeIn = (select wPeriodCodeIn from mSettlePeriod 
								where wCompNo = @sDefaltMainCompNo and wCageCodeIn = @sDefaltMainCageCodeIn
								and @sCTDate between wStartDate and wEndDate )
		set @sCTRemark = @pYear + N'年' + @pMonth + N'月份存款回贈'
		
		--Jay Request If 派息時 不會重新 Gen 一次 record
		IF (@pConfirmUpdate != 'Y') BEGIN
			-- find those Agents already had deposit before this period and the store the BF balance to temp table #taAgent
			;with 
				cteAllChipTran AS (
					SELECT RowID, wCurrCode, wAgentCodeIn, wType, wDate, wTranType, wCashChip, wCompNo, wCageCodeIn 
					FROM dbo.eChipTran AS ect WITH (nolock)
					UNION ALL
					SELECT RowID, wCurrCode, wAgentCodeIn, wType, wDate, wTranType, wCashChip, wCompNo, wCageCodeIn  
					FROM arch.vwChipTran AS vct WITH (nolock) 
				),
				ChipSum as (
					select wAgentCodeIn,mc.wLocationGrp,ec.wCurrCode, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt  
						from cteAllChipTran ec					
						INNER JOIN mCompany mc ON mc.wCompNo = ec.wCompNo
						INNER JOIN mCage cg ON cg.wCageCodeIn = ec.wCageCodeIn
						where wType = 'B' 
						and wdate < @sBeginDate 
						--and left(convert(nvarchar, wDate, 112),6) < @pYear+@pMonth 
						group by wAgentCodeIn,mc.wLocationGrp,ec.wCurrCode
			)
			insert into #taAgent (wAgentCodeIn,wLocationGrp,wCurrCode, wAmtBF)
			select cs.wAgentCodeIn,cs.wLocationGrp,wCurrCode, wAmt 
				from ChipSum cs 
					inner join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
				where a.wType ='agent' 
					--and a.wStatus='A' 
					-- OP#6367  I/A 都可以有 "存款回贈"
					AND a.wStatus in ('A','I')
					and a.wStoreNoInt <> 'Y' and cs.wAmt <> 0  
					and (@sAgentCodeIn = '' Or cs.wAgentCodeIn = @sAgentCodeIn)
					AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		
			-- find those Agents had deposit in this period but not before and set the BF balance to 0 and store to temp table #taAgent
			;with 
				ChipTran as (
					select  wAgentCodeIn,mc.wLocationGrp,ec.wCurrCode  
						from eChipTran ec
						INNER JOIN mCompany mc ON mc.wCompNo = ec.wCompNo
						INNER JOIN mCage cg ON cg.wCageCodeIn = ec.wCageCodeIn
						where wType = 'B' 
							and wdate between @sBeginDate and @sEndDate 
						Group by wAgentCodeIn,mc.wLocationGrp,ec.wCurrCode  
			)
			insert into #taAgent (wAgentCodeIn,wLocationGrp,wCurrCode, wAmtBF)
			select ct.wAgentCodeIn,wLocationGrp,wCurrCode, 0
				from ChipTran ct 
					inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
				where a.wType='agent' 
					--and a.wStatus ='A' 
					-- OP#6367  I/A 都可以有 "存款回贈"
					AND a.wStatus in ('A','I')
					and a.wStoreNoInt <> 'Y'
					And (@sAgentCodeIn = '' Or ct.wAgentCodeIn = @sAgentCodeIn)
					And ct.wAgentCodeIn not in (select wAgentCodeIn from #taAgent)
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				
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
					left join mCompany mc on iou.wCompNo = mc.wCompNo
					left join mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
				WHERE
					iou.wTranType IN ('SO','IO','CIO') 
					And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > p.wCutOffDate )
					And Convert(date, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) <= p.wCutOffDate 
					And (datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)), p.wCutOffDate )+1-iou.wCreditDay) >  0
					And (iou.wAgentCodeInRoll='' or iou.wAgentCodeInRoll is null or iou.wAgentCodeIn = iou.wAgentCodeInRoll)	-- now no record which is iou.wAgentCodeIn <> iou.wAgentCodeInRoll at LineGrp=''
					And (@sAgentCodeIn = '' Or iou.wAgentCodeIn = @sAgentCodeIn)
					--And iou.wAgentCodeIn Not In (Select wAgentCodeIn From #taAgentOverDueExclude)
			)
			,cteSpecialIOU as (		-- Get 營運 & 海外單 (暫存, 害人未取 要當Overdue 來抵銷)
				Select iou.wType, iou.wRefNo, iou.wAgentCodeIn, p.wCutOffDate, Sum(iou.wAmount) as wAmount 
				from 
					(eSpecialIOUTran iou inner join #taAgent ag on iou.wAgentCodeIn=ag.wAgentCodeIn) cross join PeriodNum p
					left join mCompany mc on iou.wCompNo = mc.wCompNo
					left join mCage cg on iou.wCageCodeIn = cg.wCageCodeIn
				Where 
					iou.wTranType IN ('SO','IO','CIO','TSO','CWO') 
					And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > p.wCutOffDate)
					And Convert(date, iou.wCurDateTime) <= p.wCutOffDate
					And ((datediff(day, CONVERT(date, iou.wCurDateTime), p.wCutOffDate )+1-iou.wCreditDay) > 0 Or
							iou.wTranType IN ('TSO','CWO'))
					And (@sAgentCodeIn = '' Or iou.wAgentCodeIn = @sAgentCodeIn)
				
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
				--WHERE wAgentCodeIn != '1000010180'
				Order by wAgentCodeIn, wCutOffDate

	--select * from #taAgent
	--select * from #taAgentOverDue;return;
			--------------------------------------------------------------------------------------------------------------------------------
			--;with OverDueDay as (
			--	select wAgentCodeIn, count(*) as wDayCount
			--		from #taAgentOverDue 
			--		group by wAgentCodeIn 
			--	)
			--delete from #taAgent 
			--	where wAgentCodeIn in (select wAgentCodeIn from OverDueDay where wDayCount >= @sDaysNum+1)
			--Update Per CurrCode Interest Rate
			UPDATE tAgent SET wIntRate = mi.wInterestRate, wIntRatePerShift = (mi.wInterestRate/ 365 /3)
				FROM 
				#taAgent tAgent
					inner join 
				mInterestRate mi  on tAgent.wCurrCode=mi.wCurrCode and wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp

			declare cuAgent cursor FORWARD_ONLY for		
				select wAgentCodeIn,wLocationGrp,wCurrCode, wAmtBF,wIntRate,wIntRatePerShift from #taAgent 
					-- for test ***
					--where wAgentCodeIn = '1000012667'
					order by wAgentCodeIn 

			open cuAgent
			fetch next from cuAgent into @wAgentCodeIn,@wLocationGrp,@wCurrCode, @wAmtBF,@wIntRate,@wIntRatePerShift
			while (@@FETCH_STATUS = 0) begin

				-- if no trans in the month, just calc the interest based on the last month balance
				if not exists (
					select ec.RowId 
						from eChipTran ec
						INNER JOIN mCompany mc ON ec.wCompNo = mc.wCompNo
						INNEr JOIN mCage cg ON cg.wCageCodeIn = ec.wCageCodeIn
						where wType = 'B' 
						and wDate between @sBeginDate and @sEndDate 
						--and left(convert(nvarchar, wDate, 112),6) = @pYear+@pMonth 
						and ec.wCurrCode = @wCurrCode
						AND mc.wLocationGrp = @wLocationGrp
						and wAgentCodeIn = @wAgentCodeIn ) 
				begin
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
					set @sIntAmt = (CASE WHEN @wAmtBF <0 THEN 0 ELSE @wAmtBF END) * @wIntRatePerShift * (@sDaysNum * 3 - @sIOUOverDueShiftNum)
					set @sNormIntAmt = (CASE WHEN @wAmtBF <0 THEN 0 ELSE @wAmtBF END) * @wIntRatePerShift * (@sDaysNum * 3)
					--print @wAgentCodeIn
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
						select wDate, wShift, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt 
							from eChipTran ec
							INNER JOIN mCompany mc ON ec.wCompNo = mc.wCompNo
							INNER JOIN mCage cg ON cg.wCageCodeIn = ec.wCageCodeIn
							where wType = 'B' 
								and wDate between @sBeginDate and @sEndDate 
								--and left(convert(nvarchar, wDate, 112),6) = @pYear+@pMonth 
								and wAgentCodeIn = @wAgentCodeIn 
								and ec.wCurrCode =@wCurrCode
								AND mc.wLocationGrp = @wLocationGrp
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
						if @wAmt > 0 begin
							if @sLastAmt > 0 begin  -- skip negative balance
								set @sIntAmt += @sLastAmt * (@sShiftNum - @sIOUOverDueShiftNum) * @wIntRatePerShift 
								set @sNormIntAmt += @sLastAmt * @sShiftNum * @wIntRatePerShift 							
							end
						end 
						else begin
							if @sShiftNum = 1 begin
								if @sNewAmt >0 begin	-- skip negative balance
									if @sIOUOverDueShiftNum = 0  begin
										set @sIntAmt += @sNewAmt * @wIntRatePerShift 
									end
									set @sNormIntAmt += @sNewAmt * @wIntRatePerShift 
								end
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

								if @sLastAmt > 0 begin -- skip negative balance
									set @sIntAmt += @sLastAmt * (@sShiftNum - 1 - @sIOUOverDueShiftNum + @sLastOverDueIOU) * @wIntRatePerShift
									set @sNormIntAmt += @sLastAmt * (@sShiftNum - 1) * @wIntRatePerShift
								end
								if @sNewAmt > 0 begin -- skip if negative balance
									if @sLastOverDueIOU = 0 begin -- skip if last shift have over due IOU
										set @sIntAmt += @sNewAmt * @wIntRatePerShift 
									end
									set @sNormIntAmt += @sNewAmt * @wIntRatePerShift 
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
						set @sIntAmt += (CASE WHEN @sLastAmt <0 THEN 0 ELSE @sLastAmt END) * (@sShiftNum - @sIOUOverDueShiftNum) * @wIntRatePerShift
						set @sNormIntAmt += (CASE WHEN @sLastAmt <0 THEN 0 ELSE @sLastAmt END) * @sShiftNum * @wIntRatePerShift
						-- for test ***
						--select @wAgentCodeIn, @wDate, @wShift, @wAmt as Amt, @sNewAmt as NewAmt, @sIntAmt as IntAmt, @sShiftNum as ShiftNum, 
						--	@sIOUOverDueShiftNum as OverDueNum, @sIntRatePerShift as ShiftIntRate

					end
				end

	--select @sIntAmt, @sNormIntAmt
				set @sIntAmt = round(@sIntAmt, -1, 1)
				set @sNormIntAmt = round(@sNormIntAmt, -1, 1)

				if round(@sIntAmt,0) > 0 or round(@sNormIntAmt,0) > 0 begin
					--set @sCTGrpTotAmt_Cash = (
					--	select sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip )
					--	from eChipTran where wAgentCodeIn = @wAgentCodeIn and wType = 'B' and wCurDateTime <= @sNow )

					Insert into #taInterest (wAgentCodeIn,wLocationGrp,wCurrCode, wInterest, wNormInterst )
						values (@wAgentCodeIn,@wLocationGrp,@wCurrCode, round(@sIntAmt,0), round(@sNormIntAmt,0))
				
				end

				fetch next from cuAgent into @wAgentCodeIn,@wLocationGrp,@wCurrCode, @wAmtBF,@wIntRate,@wIntRatePerShift
			END
			close cuAgent
			deallocate cuAgent
		END 
		ELSE BEGIN
			DELETE FROM #taInterest
			insert into #taInterest (wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp)
			select wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp
			from eChipIntTmp 
			where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp 
		END 
		if @pViewOnly <> 'Y' begin
		begin tran
			
			-----------------------------
			----UPDATE wFxRate 
			Declare @sYearMth varchar(6)
			SET @sYearMth = convert(varchar(6), DATEADD(HOUR, 8, GETUTCDATE()), 112);
	
			;With CurrPeriodSet as (
				Select * from dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '')
			)
			UPDATE tInterest SET wFxRate = cps.wFxRate
			FROM 
			#taInterest tInterest
				inner join 
			CurrPeriodSet cps on tInterest.wCurrCode=cps.wCurr

			-----------------------------

			--UPDATE wIsDividend

				UPDATE #taInterest SET wIsDividend = CASE WHEN (@sLineGrp != '' AND wLocationGrp = @sLocationGrp) OR @sLineGrp = '' THEN 'Y' ELSE 'N' END
			
			----------------------
			set @sUpdateCount = (select count(*) from #taInterest WHERE round(wInterest,0) > 0 AND wIsDividend = 'Y')
			
			if @pGenerateData = 'Y' and @sUpdateCount > 0 begin
				delete eChipIntTmp where wYear=@pYear and wMonth=@pMonth And wUserLineGrp = @sLineGrp

				insert into eChipIntTmp (wYear, wMonth, wAgentCodeIn, wInterest, wNormInterst, wUpdateDate,wCurrCode,wFxRate, wUserLineGrp,wIsDividend,wLocationGrp)
				select @pYear, @pMonth, m.wAgentCodeIn, m.wInterest, m.wNormInterst, @sNow ,m.wCurrCode, m.wFxRate, @sLineGrp,  wIsDividend, wLocationGrp
					from #taInterest m
			end
			else if @pConfirmUpdate = 'Y' and @sUpdateCount > 0 begin
				--- Update eChipIntTmp and use to show normal Interest (left join) after data generate to eChipTran
				--Jay Request If 派息時 不會重新 Gen 一次 record

				--delete eChipIntTmp where wYear=@pYear and wMonth=@pMonth And wUserLineGrp = @sLineGrp 

				--insert into eChipIntTmp (wYear, wMonth, wAgentCodeIn, wInterest, wNormInterst, wUpdateDate ,wCurrCode,wFxRate, wUserLineGrp,wIsDividend,wLocationGrp)
				--	select @pYear, @pMonth, m.wAgentCodeIn, m.wInterest, m.wNormInterst, @sNow ,m.wCurrCode, m.wFxRate, @sLineGrp,wIsDividend , wLocationGrp
				--		from #taInterest m
				------------------------------------------------------------------
				
				--- Update eChipTran
				exec dbo.spaGetRowID @pRowCompNo, 'eChipTran', @sUpdateCount, @sCTRowNo output
				set @sCTRowNo -= @sUpdateCount 

				--Get every CurrCode default CompNo (Use Min CompNo ,if wMain = 1 Then use this Company)
				/*
				SELECT  
					MIN(wCompNo) as wCompNo,wCurrCode  
				INTO #tmpComp
				FROM mCompany WHERE wStatus ='A' GROUP BY wCurrCode
				--
				UPDATE tcomp SET wCompNo =mc.wCompNo
					FROM #tmpComp tcomp inner join mCompany mc on mc.wCurrCode = tcomp.wCurrCode and mc.wMain=1
				--
				UPDATE ti SET wCompNo = tcomp.wCompNo
					FROM #taInterest ti inner join #tmpComp tcomp on ti.wCurrCode = tcomp.wCurrCode
				*/
				;WITH cteMain
				AS (
					SELECT mc.wLocationGrp,
						mc.wCompNo
					FROM mCompany mc
					WHERE mc.wMain = 1
						AND mc.wStatus = 'A'
					),
				cteNotMain
				AS (
					SELECT mc.wLocationGrp,
						mc.wCompNo
					FROM mCompany mc
					WHERE mc.wMain != 1
						AND mc.wStatus = 'A'
						AND mc.wSortSeq IN (
							SELECT MIN(mc2.wSortSeq)
							FROM dbo.mCompany mc2
							WHERE mc2.wMain != 1
								AND mc2.wStatus = 'A'
							GROUP BY mc2.wLocationGrp
							)
					GROUP BY mc.wLocationGrp,
						mc.wCompNo
					),
				cteCompany
				AS (
					SELECT *
					FROM cteNotMain
					WHERE wLocationGrp NOT IN (
							SELECT cm.wLocationGrp
							FROM cteMain cm
							)
	
					UNION
	
					SELECT *
					FROM cteMain cm
					)

				Update ti SET wCompNo = cc.wCompNo
					From #taInterest ti INNER JOIN cteCompany cc ON cc.wLocationGrp = ti.wLocationGrp 

				--UPDATE 等於pRowCompNo 的 wLocationGrp既息 個 wCompNo =  pRowCompNo 
				Update ti SET wCompNo = @pRowCompNo
					From #taInterest ti WHERE ti.wLocationGrp = @sLocationGrp
				
				IF (@pRowCompNo = 10 AND @pUserLineGrp = '') BEGIN 
				--Jay Request 如果 LINEGRP 係無野而係星際度做存款回贈 就把個澳門存款回贈 由星際轉做中央
					Update ti SET wCompNo = 95
					From #taInterest ti WHERE ti.wLocationGrp = 'mac01'
				END 
				SELECT * FROM #taInterest
				;with IntRec as (
					select (row_number() over (order by wAgentCodeIn)) as wRowId, wAgentCodeIn,wCurrCode,wFxRate, wInterest ,wCompNo,wIsDividend
						from #taInterest WHERE round(wInterest,0) > 0 AND wIsDividend = 'Y')
				insert into eChipTran (RowId, wCompNo ,wCageCodeIn ,wDate ,wCurDateTime ,wShift
					,wOrgDate ,wCounter ,wTranType ,wAgentCodeIn ,wDepositor ,wRefNo
					,wChipCode ,wCashChip ,wNNChip ,wCashChip_ToNew ,wNNChip_ToNew
					,wStoreType ,wType ,wRemark ,wStatus ,wLastSettleDate ,wTotSetAmt_Cash ,wTotSetAmt_NN
					,wGrpTotAmt_Cash ,wPeriodCodeIn ,wPrtPage ,wPrtRow ,wLinkRefNo ,wGuid
					,wUpdBy ,wUpdDt ,wIsInternal ,wIsInterest ,wInterestYearMth,wCurrCode,wFxRate)
				select wRowId + @sCTRowNo, m.wCompNo, ecs.wCageCodeIn, @sCTDate, @sNow, ecs.wShift 
						,@sCTDate, 1, 'CS', wAgentCodeIn, '', null
						,'HK', wInterest, 0, 0, 0
						,null, 'B', @sCTRemark, 'O', null, 0, 0
						,0 ,msp.wPeriodCodeIn, 0, 0, null, @pBatchNo
						,@pUpdBy, @pUpdDt, 'N', 'Y', @pYear+@pMonth,wCurrCode,wFxRate 
					from IntRec m
					INNER JOIN 
					 ( SELECT ec.wCompNo,Max(ec.wCageCodeIn) AS wCageCodeIn,MAX(ec.wShift) AS wShift 
						FROM eCompShift ec 
						WHERE  wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null) 
						GROUP BY ec.wCompNo) ecs ON ecs.wCompNo = m.wCompNo
					INNER JOIN (SELECT ms.wCompNo,ms.wCageCodeIn,ms.wPeriodCodeIn 
								FROM  mSettlePeriod ms 
								WHERE @sCTDate between ms.wStartDate and ms.wEndDate) msp ON msp.wCompNo = m.wCompNo AND msp.wCageCodeIn = ecs.wCageCodeIn
				where 
					  round(wInterest,0) > 0 AND wIsDividend = 'Y'

				---Update 回二咭  -----------------------------
				DECLARE @sDebAgentCodeIn varchar(14) = ''
				SET @sCTRemark = @pYear + N'年' + @pMonth + N'月份扣除存款回贈'
				IF @pUserLineGrp = '' BEGIN 
					SELECT @sDebAgentCodeIn = wValue FROM mSysTable mst WHERE mst.wItemCode = @sDebitName
				END 
				ELSE BEGIN
					SELECT @sDebAgentCodeIn = wValue FROM mSysTable mst WHERE mst.wItemCode = @sDebitName + '_' + @pUserLineGrp
				END

				SET @sCTRowNo = 0 
				SELECT @sUpdateCount = COUNT(*) FROM  #taInterest WHERE round(wInterest,0) > 0 AND wIsDividend = 'Y' GROUP BY wCompNo,wCurrCode,wFxRate
				EXEC dbo.spaGetRowID @pRowCompNo, 'eChipTran', @sUpdateCount, @sCTRowNo output
				SET @sCTRowNo -= @sUpdateCount 
				PRINT 'A'
				;WITH IntRec AS (
					SELECT (row_number() OVER (ORDER BY wCompNo)) AS wRowId, wCompNo,wCurrCode,wFxRate, SUM(wInterest) as wInterest
						from #taInterest WHERE wIsDividend = 'Y' AND round(wInterest,0) > 0  GROUP BY wCompNo,wCurrCode,wFxRate)
				insert into eChipTran (RowId, wCompNo ,wCageCodeIn ,wDate ,wCurDateTime ,wShift
					,wOrgDate ,wCounter ,wTranType ,wAgentCodeIn ,wDepositor ,wRefNo
					,wChipCode ,wCashChip ,wNNChip ,wCashChip_ToNew ,wNNChip_ToNew
					,wStoreType ,wType ,wRemark ,wStatus ,wLastSettleDate ,wTotSetAmt_Cash ,wTotSetAmt_NN
					,wGrpTotAmt_Cash ,wPeriodCodeIn ,wPrtPage ,wPrtRow ,wLinkRefNo ,wGuid
					,wUpdBy ,wUpdDt ,wIsInternal ,wIsInterest ,wInterestYearMth,wCurrCode,wFxRate)
				select wRowId + @sCTRowNo, m.wCompNo, ecs.wCageCodeIn, @sCTDate, @sNow, ecs.wShift 
						,@sCTDate, 1, 'CR', @sDebAgentCodeIn, '', null
						,'HK', wInterest, 0, 0, 0
						,null, 'B', @sCTRemark, 'O', null, 0, 0
						,0 ,msp.wPeriodCodeIn, 0, 0, null, null
						,@pUpdBy, @pUpdDt, 'N', 'N', '',wCurrCode,wFxRate 
					from IntRec m
					INNER JOIN 
					 ( SELECT ec.wCompNo,Max(ec.wCageCodeIn) AS wCageCodeIn,MAX(ec.wShift) AS wShift 
						FROM eCompShift ec 
						WHERE  wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null) 
						GROUP BY ec.wCompNo) ecs ON ecs.wCompNo = m.wCompNo
					INNER JOIN (SELECT ms.wCompNo, ms.wCageCodeIn, ms.wPeriodCodeIn 
								FROM  mSettlePeriod ms 
								WHERE @sCTDate between ms.wStartDate and ms.wEndDate) msp ON msp.wCompNo = m.wCompNo AND msp.wCageCodeIn = ecs.wCageCodeIn
				-----------------------------------------------
				update mInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy
					where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)
				set @sLastCalcDt = @sNow 
				PRINT 'B'
			end

		commit
		end

		

	end -- end of interest generation process
	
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

	select (row_number() over (order by m.wCurrCode,a.wSort1, a.wSort2, a.wSort3 )) as wRowId,isnull(@sLastCalcDt, '00:00:00') as wUpdateDate, 
			a.wAgentCode, a.wAgentCode_Display, a.wAgentCodeIn,m.wCurrCode, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
			m.wInterest, m.wNormInterst,m.wLocationGrp 
		from #taInterest m inner join mAgent a on m.wAgentCodeIn = a.wAgentCodeIn 
		order by m.wCurrCode,a.wSort1, a.wSort2, a.wSort3 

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
	
	
	if @pConfirmUpdate = 'Y' and @pViewOnly <> 'Y' BEGIN
		IF (@pRtnCode != 2 AND @pRtnCode != 3) BEGIN
			update mInterestRate set wCanModify = 'Y', wLastCalcDt = NULL
			where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)
		END
	end

	SELECT @pRtnCode = CASE WHEN ISNULL(@pRtnCode, 0) = 0 THEN -1 ELSE @pRtnCode END
	exec spa.WriteErrorLog @sDefaltMainCompNo, @sDefaltMainCompNo, @vProc, @vLogInfo, @sAPIRtnCode output, @pAPIErrMessage output

	select 0 as wRowID,isnull(@sLastCalcDt, '00:00:00') as wUpdateDate, a.wAgentCode, a.wAgentCode_Display, a.wAgentCodeIn, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
			m.wInterest, m.wNormInterst ,'HKD' as wCurrCode,m.wLocationGrp
		from #taInterest m inner join mAgent a on m.wAgentCodeIn = a.wAgentCodeIn 
        where 1=0
		order by a.wSort1, a.wSort2, a.wSort3 

	-- Select @pErrMessage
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
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst

END




GO
