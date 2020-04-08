SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[Test_CalcChipTranInterest_mode3](
	/*  月結->回贈
		mode3:綜合mode1和mode2，如果mode2(以shift，day，month的最低balance來計算)得到的balance是0的話，用mode1(以day，month的begining和ending的總數)去計算
		DECLARE	@return_value int,
				@pErrCode int,
				@pErrMsg nvarchar(2000),
				@vNow datetime = getdate()

		EXEC	@return_value = dbo.[spaCalcChipTranInterest]
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT,
				@pYear = N'2014',
				@pMonth = N'02',
				@pConfirmUpdate = 'N	',
				@pGenerateData = 'N',
				@pRowCompNo = 10,
				@pUpdBy = 1,
				@pUpdDt = @vNow,
				@pViewOnly = 'N',
				@pAgentCodeIn = '1000010180'

		SELECT	@pErrCode as N'@pErrCode',
				@pErrMsg as N'@pErrMsg'

		SELECT	'Return Value' = @return_value

		GO
		*/
	/*
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','Y',10,1,'01/24/2014 00:00:00','N','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','01','N','Y',10,1,'12/24/2014 00:00:00','N','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','Y',10,1,'04/16/2014 00:00:00','N','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','N',10,1,'01/24/2014 00:00:00','Y','','',''
		exec [spa].[CalcChipTranInterest] null,null,'2013','02','N','N',10,1,'01/24/2014 00:00:00','Y','','','AA1'
		---
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','Y','N',19, 0,'01/24/2014 00:00:00','N','','Q',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2013','02','N','N',19, 0,'01/24/2014 00:00:00','Y','','Q','QS376'
		exec [dbo].[spaCalcChipTranInterest] null,null,'2014','04','N','N',10,1,'01/24/2014 00:00:00','Y','','',''
		exec [dbo].[spaCalcChipTranInterest] null,null,'2014','04','Y','N',10,1,'01/24/2014 00:00:00','N','','',''

		exec [spa].[CalcChipTranInterest] null,null,'N','N',10,'1000000001',1,'2016-07-05','N','','','','','',0,''
	*/
	@pYear VARCHAR(4) = '2019',
	@pMonth VARCHAR(2) = '08',
	@pConfirmUpdate VARCHAR(1) = 'N',			-- Y - Insert eChipIntTmp, eChipTran
	@pGenerateData VARCHAR(1) = 'N',			-- Y - Insert eChipIntTmp
	@pRowCompNo INT = 10,
	@pRowCageCodeIn VARCHAR(14) = '',
	@pUpdBy BIGINT,
	@pUpdDt DATETIME2,
	@pViewOnly CHAR(1) = 'Y',					-- Y - View Only not Insert into any table
    @pAgentCodeIn		VARCHAR(14) = '',
	@pUserLineGrp		NVARCHAR(10) = '',
	@pReCalAgentCode	VARCHAR(14) = '',		-- Utility- Use for re-calculate the Result Only but not update eChipIntTmp, eChipTran 
	@pBatchNo			VARCHAR(17)= '',
	@pRtnBatchNo         NVARCHAR(30) ,
	@pErrCode INT,
	@pErrMsg NVARCHAR(2000),
	@pCalGroupByType VARCHAR(5) = 'SHIFT'

/*
	-- For VS GET EDMX
	select 
    	GETDATE() as wUpdateDate, a.wAgentCode, a.wAgentCodeIn, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
		CAST(0 AS NUMERIC(18, 4)) AS wInterest, CAST(0 AS NUMERIC(18, 4)) AS wNormInterst, CAST('' AS varchar(3)) AS wCurrCode, CAST('' AS varchar(15)) AS wLocationGrp,CAST(0 as bigint) as wRowId,
		@pReCalAgentCode as wAgentCode_Display
	from 
		mAgent a
	order by a.wSort1, a.wSort2, a.wSort3 
	RETURN	
--*/

/*
	當回贈 的LocationGrp 等於 @pLocationGrp  eChipTran 時 wCompNo 會等於 @pRowCompNo
	例子
	當 星際 Gen 回贈時 所有 mac01的回贈 於存咭 的wCompNo = 10
	SUN City 會派哂全部 LocationGrp 的回贈 
	其他地方如果是 mCompany wMain = 1 
	就會派去 wMain = 1 的公司度 其他的會派最細 wCompNo度
	外線只會派 Gen息的LocationGrp
	例子:  如果F Line 在MGM 派息 只會派 mac01 的回贈及 存咭的 wCompNo = 16

*/

/*
 DECLARE @sRtnLst TABLE
    (
    	wRowID				BIGINT,
		wUpdateDate			Datetime, 
		wAgentCode			VARCHAR(20),	
		wAgentCode_Display	NVARCHAR(20),	
		wAgentCodeIn		VARCHAR(14),	
		wAgentName			NVARCHAR(30),	
		wPeriod				VARCHAR(10),
		wInterest			NUMERIC (18,4) DEFAULT 0,
		wNormInterst		NUMERIC (18,4) DEFAULT 0,
		wCurrCode			VARCHAR(10),
		wLocationGrp		VARCHAR(10)
		
	);
	SELECT * FROM @sRtnLst;return;
--*/
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
		
	declare @vProc nvarchar(50) = 'dbo.spaCalcChipTranInterest'
	
	declare @wAgentCodeIn varchar(14),@wCurrCode varchar(3), @wAmtBF NUMERIC(18, 4), @sNow datetime2, @sUpdateDate datetime,@wIntRate  NUMERIC(18,4),@wIntRatePerDay FLOAT,@wIntRatePerShift FLOAT,@wLocationGrp VARCHAR(15)

	declare @wDate datetime, @wShift varchar(1), @wAmt NUMERIC(18, 4), @wAmtBal NUMERIC(18, 4)
	declare @sIntAmt NUMERIC(18, 4), @sShiftNum int, @sDayNum int, @sNormIntAmt NUMERIC(18, 4)
	declare @sCanModify varchar(1), @sLastCalcDt datetime
	declare @sBeginDate datetime, @sEndDate datetime, @sDaysNum int, @sChipPeriod varchar(14)
	declare @sLastAmt NUMERIC(18, 4), @sLastDate datetime, @sLastShift int, @sNewAmt NUMERIC(18, 4), @sMinAmtBal NUMERIC(18, 4)
	declare @sCTRowNo bigint, @sDefaltMainCompNo int, @sCTCageCodeIn varchar(14), @sCTDate datetime, @sCTShift varchar(1),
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
	create table #taAgent (
		wAgentCodeIn varchar(14),
		wLocationGrp varchar(15),
		wCurrCode VARCHAR(3),
		wIntRate NUMERIC(18, 4) ,
		wIntRatePerDay FLOAT,
		wIntRatePerShift FLOAT,
		wAmtBF NUMERIC(18, 4) );

	CREATE TABLE #sChipTran_CurMth(
		wRowNum BIGINT,
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wLocationGrp VARCHAR(15),
		wDate DATE,
		wShift CHAR(1),
		wAmt NUMERIC(18,4),
		wAmtBal NUMERIC(18,4)
	)
	CREATE INDEX index_all ON #sChipTran_CurMth(wAgentCodeIn,wCurrCode,wLocationGrp)

	create table #taInterestRate (
		wAgentCodeIn varchar(14),
		wCompNo	int,
		wCageCodeIn VARCHAR(14),
		wCurrCode varchar(3),
		wFxRate NUMERIC(12,6),
		wInterest NUMERIC(18, 4),
		wNormInterst NUMERIC(18, 4),
		wIsDividend char(1),
		wLocationGrp varchar(15)
		);
	
	--create table #taAgentHaveOverDueIOU (
	--	wAgentCodeIn varchar(18),
	--	wNoOfOverDueIOU int);

	create table #taAgentOverDue (
		wAgentCodeIn varchar(14),
		wOverDueDate DATETIME
    );
	  CREATE CLUSTERED INDEX idx_tmp_taAgentOverDue ON #taAgentOverDue(wAgentCodeIn)

	create table #taAgentOverDueExclude (
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3)
	);

	Create table #sLineGrpLst
	(
		wLineGrp nvarchar(10)
	);

	CREATE TABLE #tmpEChipIntTmp(
		wYear char(4),
		wMonth char(2),
		wUpdateDate datetime2(7),
		wAgentCodeIn varchar(14),
		wInterest numeric(18, 4),
		wNormInterst numeric(18, 4),
		wCurrCode char(3),
		wFxRate numeric(12, 6),
		wUserLineGrp nvarchar(10),
		wIsDividend char(1),
		wLocationGrp varchar(15)
	)

	CREATE TABLE #tmpEChipTran(
		wCompNo int,
		wCageCodeIn varchar(14),
		wDate date,
		wCurDateTime datetime2(7),
	    wShift char(1),
		wOrgDate datetime2(7),
		wCounter varchar(2),
		wTranType varchar(2),
		wAgentCodeIn varchar(14),
	    wDepositor nvarchar(50),
		wRefNo varchar(15),
		wChipCode varchar(10),
		wCashChip numeric(18, 4),
		wNNChip numeric(18, 4),
	    wCashChip_ToNew numeric(18, 4),
		wNNChip_ToNew numeric(18, 4),
		wStoreType varchar(10),
		wType char(1),
		wRemark nvarchar(1000),
	    wStatus char(1),
		wLastSettleDate date,
		wTotSetAmt_Cash numeric(18, 4),
		wTotSetAmt_NN numeric(18, 4),
		wPeriodCodeIn varchar(14),
	    wPrtPage int,
		wPrtRow int,
		wLinkRefNo varchar(15),
		wGuid varchar(30),
		wUpdBy bigint,
	    wUpdDt datetime2(7),
		wGrpTotAmt_Cash numeric(18, 4),
		wIsInternal char(1),
		wIsInterest char(1),
		wInterestYearMth varchar(6),
	    wAuthBy bigint,
		wIOURefNo varchar(15),
		wGuidType varchar(15),
		wCustomerRid bigint,
		wSettleInstantTranNo varchar(20),
	    wCurrCode varchar(3),
		wFxRate numeric(12, 6),
		wMonthlyRowID bigint,
		wToken varchar(40),
		wIsTransfer char(1),
		wSysRemark nvarchar(1000)
	)

	CREATE TABLE #tmpInterestRate(
		RowId         BIGINT,
		wYear         VARCHAR (4) ,
		wMonth        VARCHAR (2),
		wInterestRate NUMERIC (18, 4),
		wUpdBy        BIGINT,
		wUpdDt        DATETIME2 (7),
		wCanModify    CHAR (1),
		wLastCalcDt   DATETIME2 (7),
		wCurrCode     VARCHAR (3),
		wLocation     VARCHAR (15),
		wUserLineGrp  VARCHAR (10),
		wLocationGrp  VARCHAR (15)
	)
	DECLARE @sInterestRateXML XML
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType 
		INTO #sCurrRate 
		FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now()) 
	DECLARE @sFxRate NUMERIC(12,6), @sDefaultMainCageCodeIn VARCHAR(14)--, @pRowCageCodeIn VARCHAR(14)
	-- 2013-07-31 暫時改用中央帳房, 遲下改番			
	-----------------------------------------------------
	IF dbo.fnIsOverseaLocation(@pRowCompNo, '') ='N' BEGIN
		SET @sDefaltMainCompNo = 95; --(Select wCompNo From mCompany Where wMain=1)
	END	
	ELSE BEGIN
		SET @sDefaltMainCompNo = dbo.fnGetMainCompNo(@pRowCompNo, '');
	END
	-- For all 外線
	IF (@pUserLineGrp != '') BEGIN		
		SET @sDefaltMainCompNo = @pRowCompNo;	
	END

	SELECT  @sLocationGrp = mc.wLocationGrp FROM mCompany mc WHERE mc.wCompNo = @pRowCompNo
	
	--SELECT @pRowCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE wCompNo = @pRowCompNo AND mc.wCageCode = '001'
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE wCompNo = @sDefaltMainCompNo AND mc.wCageCode = '001'

	IF @pRowCageCodeIn != '' BEGIN
		Set @sDefaultMainCageCodeIn = @pRowCageCodeIn
	END

	-----------------------------------------------------
	select @sBeginDate = sp.wStartDate, @sEndDate = sp.wEndDate 
		from mSettlePeriod sp 
		WHERE sp.wCompNo = @sDefaltMainCompNo 
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND sp.wYear + sp.wMonth = @pYear + @pMonth 

	--set @sBeginDate = cast(@pYear + '/' + @pMonth + '/01' as datetime)
	--set @sEndDate = dateadd(dd, -1, dateadd(m , 1, @sBeginDate))
	set @sDaysNum = datediff(dd, @sBeginDate, @sEndDate) + 1
	set @sNow = DATEADD(HOUR, 8, GETUTCDATE()) 
	set @sUpdateDate = null
		
	-------------------------------------------------------------------------------	
	--select TOP 1  @sCanModify = wCanModify, @sLastCalcDt = wLastCalcDt 
	--	from mInterestRate where wYear=@pYear and wMonth=@pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

	--if @pConfirmUpdate = 'Y' and @pViewOnly <> 'Y' begin

	--	if @sCanModify = 'N' begin
	--		set @pErrCode = 2
	--		set @pErrMsg = N'這個月份利息不可修改: ' + @pYear + @pMonth
	--		--raiserror (@pErrMsg, 11, 1)
	--	end
	--	else if @sLastCalcDt is not null begin
	--		set @pErrCode = 3
	--		set @pErrMsg = N'這個月份利息已計數: ' + @pYear + @pMonth
	--		--raiserror (@pErrMsg, 11, 1)
	--	END
	--end

	--- Get LineGrp List
	Declare @sInclude smallint
	IF (@sLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO #sLineGrpLst
			select wLineGrp 
			from mCompanyLineGrp 
			where (wEffectYearMth <= @pYear+@pMonth And (wExpireYearMth='' or wExpireYearMth>=@pYear+@pMonth) )
			       and (wLineGrp != '') --AND wHaveCounter = 1
			group by wLineGrp
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @sLineGrp
	END

	-------------------------------------------------------------------------------	
	-- Check Agent Code
	declare @sAgentCodeIn varchar(18) = '';
	if (@pReCalAgentCode != '') begin
		set @sAgentCodeIn = (select a.wAgentCodeIn from mAgent a
								LEFT Join #sLineGrpLst g on g.wLineGrp in (a.wLineGrp)	-- 不用filter ViewGrp
								where (a.wAgentCode = @pReCalAgentCode or a.wAgentCode_Src = @pReCalAgentCode or a.wAgentCode_Old = @pReCalAgentCode) 
									  AND wType IN ('AGENT','STORE') 
									  -- OP#6367  I/A 都可以有 "回贈"
									  AND wStatus in ('A','I')
									  AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null)))
		if @sAgentCodeIn is null begin
			set @pErrCode = 5
			set @pErrMsg = N'Recalculate Agent not existed'
			--raiserror (@pErrMsg, 11, 1)
		end
		SET @pConfirmUpdate = 'N';
		SET @pGenerateData = 'N';
		SET @pViewOnly = 'Y';
	end
	-------------------------------------------------------------------------------
	DECLARE @sChkFullInterestRate INT=0
	;with 
		ChipCurrCode as (
			Select ec.wCurrCode
			from eChipTran ec (NOLOCK)
				LEFT JOIN mAgent a ON a.wAgentCodeIn = ec.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp IN (a.wLineGrp)		-- 不用filter ViewGrp
			where ec.wType = 'B' and ec.wDate < @sBeginDate 			
					AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))		
					--AND ec.wIsInterest <> 'Y'	
			group by ec.wCurrCode )
	SELECT 
    	@sChkFullInterestRate = COUNT(*) 
    FROM 
    	ChipCurrCode cte
    LEFT JOIN
    	 mInterestRate ir ON ir.wYear=@pYear and ir.wMonth = @pMonth And ir.wUserLineGrp = @sLineGrp AND cte.wCurrCode = ir.wCurrCode
	WHERE
    	ir.wCurrCode IS NULL


	if @sChkFullInterestRate > 0 begin
		set @pErrCode = 1
		set @pErrMsg = N'這個月份利率不齊全: ' + @pYear + @pMonth
		--raiserror (@pErrMsg, 11, 1)
	end;
	-------------------------------------------------------------------------------
	DECLARE @sCheckDebCard INT=0
		IF @pUserLineGrp = '' BEGIN 
			SELECT @sCheckDebCard = COUNT(*) FROM mSysTable mst WHERE mst.wItemCode = @sDebitName AND ISNULL(mst.wValue,'') != ''
		END 
		ELSE BEGIN
			SELECT @sCheckDebCard = COUNT(*) FROM mSysTable mst WHERE mst.wItemCode = @sdebitName + '_' + @pUserLineGrp AND ISNULL(mst.wValue,'') != ''
		END

		if @sCheckDebCard = 0 begin
			set @pErrCode = 5
			set @pErrMsg = N'找不到內部派息咭'		 
			--raiserror (@pErrMsg, 11, 1)
		END
	-------------------------------------------------------------------------------
	
		SELECT @sCTDate=wDate, @sCTShift=wShift, @sCTCageCodeIn=wCageCodeIn From eCompShift 
			where wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null)
			and wCompNo = @sDefaltMainCompNo 
		if @sCTDate is null begin
			set @pErrCode = 4
			set @pErrMsg = N'No record found in eCompShift for date, ' + convert(nvarchar, @sNow, 112)
			--raiserror (@pErrMsg, 11, 1)
		END

		set @sCTPeriodCodeIn = (select sp.wPeriodCodeIn 
								from mSettlePeriod sp
								where sp.wCompNo = @sDefaltMainCompNo 
								and sp.wCageCodeIn = @sDefaultMainCageCodeIn
								and @sCTDate between sp.wStartDate and sp.wEndDate )
		set @sCTRemark = @pYear + N'年' + @pMonth + N'月份回贈'
		
		-- find those Agents already had deposit before this period and the store the BF balance to temp table #taAgent
		;with 
			ChipSum as (
				select wAgentCodeIn,mc.wLocationGrp,ec.wCurrCode, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt  
					from eChipTran ec					
					INNER JOIN mCompany mc ON mc.wCompNo = ec.wCompNo
					where wType = 'B' 
					and wdate < @sBeginDate 
					--AND ec.wIsInterest <> 'Y' 之前的不排除先，只排除本月的
					--and left(convert(nvarchar, wDate, 112),6) < @pYear+@pMonth 
					group by wAgentCodeIn,mc.wLocationGrp,ec.wCurrCode
		)
		insert into #taAgent (wAgentCodeIn,wLocationGrp,wCurrCode, wAmtBF)
		select cs.wAgentCodeIn,cs.wLocationGrp,wCurrCode, wAmt 
			from ChipSum cs 
				inner join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp IN (a.wLineGrp)		-- 不用filter ViewGrp
			where a.wType ='agent' 
				-- OP#6367  I/A 都可以有 "回贈"
				AND a.wStatus in ('A','I')
				and a.wStoreNoInt <> 'Y' and cs.wAmt <> 0  
				and (@sAgentCodeIn = '' Or cs.wAgentCodeIn = @sAgentCodeIn)
				AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ISNULL(A.wViewGrp,'') !='JO'
				AND ISNULL(a.wShareGrp, '') NOT IN ('OJ', 'OIT')

		INSERT INTO #sChipTran_CurMth
		(
			wRowNum,
			RowID,
			wAgentCodeIn,
			wCurrCode,
			wLocationGrp,
			wDate,
			wShift,
			wAmt,
			wAmtBal
		)
		SELECT tctd.wRowNum,
			   tctd.RowID,
			   tctd.wAgentCodeIn,
			   tctd.wCurrCode,
			   tctd.wLocationGrp,
			   tctd.wDate,
			   tctd.wShift,
			   tctd.wAmt,
			   tctd.wAmtBal
		FROM TempCalculation.dbo.Temp_ChipTranDtl tctd
		WHERE tctd.wYearMth = (@pYear + @pMonth)

		PRINT('11111')
		PRINT(GETUTCDATE())

		--;WITH cteAmtBal AS(
		--	SELECT sctcm_l.RowID, SUM(sctcm_r.wAmt) AS wAmtBal
		--	FROM #sChipTran_CurMth sctcm_l
		--	INNER JOIN #sChipTran_CurMth sctcm_r ON sctcm_r.wCurrCode = sctcm_l.wCurrCode AND sctcm_r.wLocationGrp = sctcm_l.wLocationGrp AND sctcm_r.wAgentCodeIn = sctcm_l.wAgentCodeIn AND sctcm_r.wRowNum <= sctcm_l.wRowNum
		--	GROUP BY sctcm_l.RowID
		--)
		--UPDATE sccm
		--SET sccm.wAmtBal = cab.wAmtBal
		--FROM #sChipTran_CurMth sccm
		--INNER JOIN cteAmtBal cab ON cab.RowID = sccm.RowID

		-- find those Agents had deposit in this period but not before and set the BF balance to 0 and store to temp table #taAgent
		;with ChipTran as (
			select  sccm.wAgentCodeIn,sccm.wLocationGrp,sccm.wCurrCode  
			from #sChipTran_CurMth sccm
			Group by sccm.wAgentCodeIn,sccm.wLocationGrp,sccm.wCurrCode  
		)
		insert into #taAgent (wAgentCodeIn,wLocationGrp,wCurrCode, wAmtBF)
		select ct.wAgentCodeIn,ct.wLocationGrp,ct.wCurrCode, 0
			from ChipTran ct 
				inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp IN (a.wLineGrp)		-- 不用filter ViewGrp
				LEFT JOIN #taAgent ma ON ct.wLocationGrp = ma.wLocationGrp AND ct.wAgentCodeIn = ma.wAgentCodeIn AND ct.wCurrCode = ma.wCurrCode
			where a.wType='agent'  
				-- OP#6367  I/A 都可以有 "回贈"
				AND a.wStatus in ('A','I')
				and a.wStoreNoInt <> 'Y'
				And (@sAgentCodeIn = '' Or ct.wAgentCodeIn = @sAgentCodeIn)
				And ma.wAgentCodeIn IS NULL
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ISNULL(A.wViewGrp,'') !='JO'
				AND ISNULL(a.wShareGrp, '') NOT IN ('OJ', 'OIT')

		PRINT('2222')
		PRINT(GETUTCDATE())

		--Update Per CurrCode Interest Rate
		UPDATE tAgent SET wIntRate = mi.wInterestRate, wIntRatePerDay = (mi.wInterestRate/ 365), wIntRatePerShift = (mi.wInterestRate/ 365 /3)
			FROM 
			#taAgent tAgent
				inner join 
			mInterestRate mi  on tAgent.wCurrCode=mi.wCurrCode and wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp
			
		declare cuAgent cursor FORWARD_ONLY for		
			select wAgentCodeIn,wLocationGrp,wCurrCode, wAmtBF,wIntRate,wIntRatePerDay, wIntRatePerShift from #taAgent 
				-- for test ***
				--where wAgentCodeIn = '1000012667'
				order by wAgentCodeIn 

		open cuAgent
		fetch next from cuAgent into @wAgentCodeIn,@wLocationGrp,@wCurrCode, @wAmtBF,@wIntRate,@wIntRatePerDay,@wIntRatePerShift
		while (@@FETCH_STATUS = 0) begin
			IF NOT EXISTS(
				SELECT sccm.RowID
				FROM #sChipTran_CurMth sccm
				WHERE sccm.wCurrCode = @wCurrCode AND
					  sccm.wLocationGrp = @wLocationGrp AND
					  sccm.wAgentCodeIn = @wAgentCodeIn
			)
			BEGIN
				set @sIntAmt= (CASE WHEN @wAmtBF <0 THEN 0 ELSE @wAmtBF END) * @sDaysNum * @wIntRatePerDay 
				set @sNormIntAmt = (CASE WHEN @wAmtBF <0 THEN 0 ELSE @wAmtBF END) * @sDaysNum * @wIntRatePerDay
			END
			ELSE
			BEGIN
				IF @pCalGroupByType = 'SHIFT'
				BEGIN
					set @sLastAmt = @wAmtBF;
					set @sIntAmt = 0;
					set @sNormIntAmt = 0;

					-- set the last date & shift to end of last month
					set @sLastDate = DATEADD(dd, -1, @sBeginDate)
					set @sLastShift = 3

					declare cuChipTran cursor FORWARD_ONLY for
						SELECT sccm.wDate, sccm.wShift, SUM(sccm.wAmt) AS wAmt, MIN(sccm.wAmtBal) AS wBalAmt
						FROM #sChipTran_CurMth sccm
						WHERE sccm.wCurrCode = @wCurrCode AND
							  sccm.wLocationGrp = @wLocationGrp AND
							  sccm.wAgentCodeIn = @wAgentCodeIn
						GROUP BY sccm.wDate, sccm.wShift
						ORDER BY sccm.wDate, sccm.wShift

					-- loop the ChipTran recordSet for an agent to calculate the interest of a month
					open cuChipTran
					fetch next from cuChipTran into @wDate, @wShift, @wAmt, @wAmtBal
					while (@@FETCH_STATUS = 0) BEGIN
                    
						set @sShiftNum = DATEDIFF(dd, @sLastDate, @wDate) * 3 + ( cast(@wShift as int) - @sLastShift)
						SET @sNewAmt = @wAmt + @sLastAmt
						set @sMinAmtBal = @wAmtBal + @wAmtBF 

						IF @sMinAmtBal > @sLastAmt --哪个最低用哪个
						BEGIN
							if @sLastAmt > 0 begin  -- skip negative balance
								set @sIntAmt += @sLastAmt * @sShiftNum * @wIntRatePerShift
								set @sNormIntAmt += @sLastAmt * @sShiftNum * @wIntRatePerShift 							
							end
						END
						ELSE
						BEGIN
							if @sLastAmt > 0 begin -- skip negative balance
								set @sIntAmt += @sLastAmt * (@sShiftNum - 1) * @wIntRatePerShift
								set @sNormIntAmt += @sLastAmt * (@sShiftNum - 1) * @wIntRatePerShift
							END
                                
							if @sMinAmtBal > 0 begin -- skip if negative balance
								set @sIntAmt += @sMinAmtBal * @wIntRatePerShift 
								set @sNormIntAmt += @sMinAmtBal * @wIntRatePerShift 
							END
							ELSE
                            BEGIN --如果出現為0的情況，用之前的
								if @wAmt > 0 
								BEGIN
									if @sLastAmt > 0 
									BEGIN  -- skip negative balance
										set @sIntAmt += @sLastAmt * @wIntRatePerShift
										set @sNormIntAmt += @sLastAmt * @wIntRatePerShift 							
									end
								END
								ELSE
								BEGIN
									IF(@sNewAmt>0)
									BEGIN
										set @sIntAmt += @sNewAmt * @wIntRatePerShift
										SET @sNormIntAmt += @sNewAmt * @wIntRatePerShift 	
									END
								END
							END
						END

						SET @sLastDate = @wDate 
						set @sLastShift = @wShift 
						set @sLastAmt = @sNewAmt

						fetch next from cuChipTran into @wDate, @wShift, @wAmt, @wAmtBal
					end
					close cuChipTran
					deallocate cuChipTran

					-- calculate the interest for the remaining shifts
					set @sShiftNum = DATEDIFF(dd, @sLastDate, @sEndDate) * 3 + (3 - @sLastShift)
					if @sShiftNum > 0 begin
						-- calculate the interest
						set @sIntAmt += (CASE WHEN @sLastAmt <0 THEN 0 ELSE @sLastAmt END) * @sShiftNum * @wIntRatePerShift
						set @sNormIntAmt += (CASE WHEN @sLastAmt <0 THEN 0 ELSE @sLastAmt END) * @sShiftNum * @wIntRatePerShift
					end
				END
				ELSE IF @pCalGroupByType = 'DAY'
				BEGIN
					set @sLastAmt = @wAmtBF;
					set @sIntAmt = 0;
					set @sNormIntAmt = 0;

					-- set the last date & shift to end of last month
					set @sLastDate = DATEADD(dd, -1, @sBeginDate)

					declare cuChipTran cursor FORWARD_ONLY for
						SELECT sccm.wDate, SUM(sccm.wAmt) AS wAmt, MIN(sccm.wAmtBal) AS wBalAmt
						FROM #sChipTran_CurMth sccm
						WHERE sccm.wCurrCode = @wCurrCode AND
							  sccm.wLocationGrp = @wLocationGrp AND
							  sccm.wAgentCodeIn = @wAgentCodeIn
						GROUP BY sccm.wDate
						ORDER BY sccm.wDate

					-- loop the ChipTran recordSet for an agent to calculate the interest of a month
					open cuChipTran
					fetch next from cuChipTran into @wDate, @wAmt, @wAmtBal
					while (@@FETCH_STATUS = 0) BEGIN
                    
						set @sDayNum = DATEDIFF(dd, @sLastDate, @wDate)
						SET @sNewAmt = @wAmt + @sLastAmt
						set @sMinAmtBal = @wAmtBal + @wAmtBF 

						IF @sMinAmtBal > @sLastAmt --哪个最低用哪个
						BEGIN
							if @sLastAmt > 0 begin  -- skip negative balance
								set @sIntAmt += @sLastAmt * @sDayNum * @wIntRatePerDay
								set @sNormIntAmt += @sLastAmt * @sDayNum * @wIntRatePerDay 							
							END
						END
						ELSE
						BEGIN
							if @sLastAmt > 0 begin -- skip negative balance
								set @sIntAmt += @sLastAmt * (@sDayNum - 1) * @wIntRatePerDay
								set @sNormIntAmt += @sLastAmt * (@sDayNum - 1) * @wIntRatePerDay
							END
                                
							if @sMinAmtBal > 0 begin -- skip if negative balance
								set @sIntAmt += @sMinAmtBal * @wIntRatePerDay 
								set @sNormIntAmt += @sMinAmtBal * @wIntRatePerDay 
							END
                            ELSE
                            BEGIN
								if @wAmt > 0 
								BEGIN
									IF @sLastAmt >0 
									BEGIN
										set @sIntAmt += @sLastAmt * @wIntRatePerDay 
										set @sNormIntAmt += @sLastAmt * @wIntRatePerDay
									END
								END
								ELSE
								BEGIN
									IF(@sNewAmt>0)
									BEGIN
										set @sIntAmt += @sNewAmt * @wIntRatePerDay
										SET @sNormIntAmt += @sNewAmt * @wIntRatePerDay 	
									END
								END
							END
                        END


						SET @sLastDate = @wDate 
						set @sLastAmt = @sLastAmt + @wAmt

						fetch next from cuChipTran into @wDate, @wAmt, @wAmtBal
					end
					close cuChipTran
					deallocate cuChipTran

					-- calculate the interest for the remaining shifts
					set @sDayNum = DATEDIFF(dd, @sLastDate, @sEndDate)
					if @sDayNum > 0 begin
						-- calculate the interest
						set @sIntAmt += (CASE WHEN @sLastAmt <0 THEN 0 ELSE @sLastAmt END) * @sDayNum * @wIntRatePerDay
						set @sNormIntAmt += (CASE WHEN @sLastAmt <0 THEN 0 ELSE @sLastAmt END) * @sDayNum * @wIntRatePerDay

					END
				END
				ELSE IF @pCalGroupByType = 'MONTH'
				BEGIN
					set @sLastAmt = @wAmtBF;
					set @sIntAmt = 0;
					set @sNormIntAmt = 0;
					set @sLastDate = DATEADD(dd, -1, @sBeginDate)

					SELECT @wAmt = SUM(sccm.wAmt), @wAmtBal = MIN(sccm.wAmtBal) 
					FROM #sChipTran_CurMth sccm
					WHERE sccm.wCurrCode = @wCurrCode AND
							sccm.wLocationGrp = @wLocationGrp AND
							sccm.wAgentCodeIn = @wAgentCodeIn

					set @sDayNum = DATEDIFF(dd, @sLastDate, @sEndDate)
					set @sNewAmt = @wAmt + @sLastAmt
					set @sMinAmtBal = @wAmtBal + @wAmtBF

					IF @sMinAmtBal > @sLastAmt --哪个最低用哪个
					BEGIN
						if @sLastAmt > 0 begin  -- skip negative balance
							set @sIntAmt += @sLastAmt * @sDayNum * @wIntRatePerDay
							set @sNormIntAmt += @sLastAmt * @sDayNum * @wIntRatePerDay 							
						end
					END
					ELSE
					BEGIN
						if @sMinAmtBal >0 begin	-- skip negative balance
							set @sIntAmt += @sMinAmtBal * @sDayNum * @wIntRatePerDay 
							set @sNormIntAmt += @sMinAmtBal * @sDayNum * @wIntRatePerDay
						END
                        ELSE
						BEGIN
							if @wAmt > 0 
							BEGIN
								IF @sLastAmt >0 
								BEGIN
									set @sIntAmt += @sLastAmt * @sDayNum * @wIntRatePerDay
									set @sNormIntAmt += @sLastAmt * @sDayNum * @wIntRatePerDay 	
								END
							END
							ELSE
							BEGIN
								IF(@sNewAmt>0)
								BEGIN
									set @sIntAmt += @sNewAmt * @sDayNum * @wIntRatePerDay
									SET @sNormIntAmt += @sNewAmt * @sDayNum * @wIntRatePerDay 	
								END
							END
						END
					END

				END
			END

			set @sIntAmt = round(@sIntAmt, -1, 1)
			set @sNormIntAmt = round(@sNormIntAmt, -1, 1)
			SELECT @sFxRate = wFxRate FROM #sCurrRate WHERE wCurrCode = @wCurrCode
			
			IF round(round(@sIntAmt * @sFxRate, -1, 1),0) > 0 or round(round(@sNormIntAmt * @sFxRate, -1, 1),0) > 0 begin
				IF round(round(@sIntAmt * @sFxRate, -1, 1),0) = 0  BEGIN
					set @sIntAmt = 0
				END 
				--set @sCTGrpTotAmt_Cash = (
				--	select sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip )
				--	from eChipTran where wAgentCodeIn = @wAgentCodeIn and wType = 'B' and wCurDateTime <= @sNow )

				Insert into #taInterestRate (wAgentCodeIn,wLocationGrp,wCurrCode, wInterest, wNormInterst )
					values (@wAgentCodeIn,@wLocationGrp,@wCurrCode, round(@sIntAmt,0), round(@sNormIntAmt,0))
				
			END

			fetch next from cuAgent into @wAgentCodeIn,@wLocationGrp,@wCurrCode, @wAmtBF,@wIntRate,@wIntRatePerDay,@wIntRatePerShift
		END
		close cuAgent
		deallocate cuAgent

		PRINT('333333')
		PRINT(GETUTCDATE())

		SELECT (@pYear + @pMonth) as wYearMth,m.wCurrCode, SUM(m.wNormInterst) AS wNormInterst
		from #taInterestRate m
		GROUP BY m.wCurrCode 
		order by m.wCurrCode



	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn
	IF OBJECT_ID('tempdb..#taAgent') IS NOT NULL
		DROP TABLE #taAgent
	IF OBJECT_ID('tempdb..#sChipTran_CurMth') IS NOT NULL
		DROP TABLE #sChipTran_CurMth
	IF OBJECT_ID('tempdb..#taInterestRate') IS NOT NULL
		DROP TABLE #taInterestRate
	IF OBJECT_ID('tempdb..#taAgentOverDue') IS NOT NULL
		DROP TABLE #taAgentOverDue
	IF OBJECT_ID('tempdb..#taAgentOverDueExclude') IS NOT NULL
		DROP TABLE #taAgentOverDueExclude
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
	IF OBJECT_ID('tempdb..#tmpInterestRate') IS NOT NULL
		DROP TABLE #tmpInterestRate
	IF OBJECT_ID('tempdb..#tmpEChipIntTmp') IS NOT NULL
		DROP TABLE #tmpEChipIntTmp
	IF OBJECT_ID('tempdb..#tmpEChipTran') IS NOT NULL
		DROP TABLE #tmpEChipTran
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate		
END

GO
