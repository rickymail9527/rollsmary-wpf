SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[CalcChipTranInterest]
(	/* 月結->回贈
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

		Remark:2020-03-09 fixed存款回贈報表因為有同事拿wLocaiontGrp去拿wLocaionName,每次都call sp出不到，又因為這份報表沒有分Lang，所直接取
		--2020-03-18 R#100,OP#37247,202003之前是用eChipTran的取wShift的beginning和ending取最低來計算, 202003之後需要改為使用每日最低存款值來計算
		--2020-04-20 OP#37763,戶口停日息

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
@pYear VARCHAR(4) = NULL,
	@pMonth VARCHAR(2) = NULL,
	@pConfirmUpdate VARCHAR(1) = 'N',			-- Y - Insert eChipIntTmp, eChipTran
	@pGenerateData VARCHAR(1) = 'N',			-- Y - Insert eChipIntTmp
	@pRowCompNo INT,
	@pRowCageCodeIn VARCHAR(14),
	@pUpdBy BIGINT,
	@pUpdDt DATETIME2,
	@pViewOnly CHAR(1) = 'N',					-- Y - View Only not Insert into any table
    @pAgentCodeIn		VARCHAR(14) = '',
	@pUserLineGrp		NVARCHAR(10) = '',
	@pReCalAgentCode	VARCHAR(14) = '',		-- Utility- Use for re-calculate the Result Only but not update eChipIntTmp, eChipTran 
	@pBatchNo			VARCHAR(17)= '',
	@pRtnBatchNo         NVARCHAR(30) OUTPUT,
	@pErrCode INT OUTPUT,
	@pErrMsg NVARCHAR(2000) OUTPUT
)
AS 

BEGIN
	SET @pRtnBatchNo = @pBatchNo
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
		wLocationGrp		VARCHAR(10),
		wLocaionName		NVARCHAR(50)
	);
	SELECT * FROM @sRtnLst;return;
--*/

BEGIN TRY
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
		
	declare @vProc nvarchar(50) = 'dbo.spaCalcChipTranInterest'
	
	declare @wAgentCodeIn varchar(14),@wCurrCode varchar(3), @wAmtBF NUMERIC(18, 4), @sNow datetime2, @sUpdateDate datetime,@wIntRate  NUMERIC(18,4),@wIntRatePerDay FLOAT,@wIntRatePerShift FLOAT,@wLocationGrp VARCHAR(15)

	declare @wDate datetime, @wShift varchar(1), @wAmt NUMERIC(18, 4), @wMinAmtBal NUMERIC(18, 4)
	declare @sIntAmt NUMERIC(18, 4), @sTmpDaysNum INT, @sShiftNum int, @sNormIntAmt NUMERIC(18, 4)
	declare @sCanModify varchar(1), @sLastCalcDt datetime
	declare @sBeginDate datetime, @sEndDate datetime, @sDaysNum int, @sChipPeriod varchar(14)
	declare @sLastAmt NUMERIC(18, 4), @sLastDate datetime, @sLastShift int, @sNewAmt NUMERIC(18, 4)
	declare @sCTRowNo bigint, @sDefaltMainCompNo int, @sCTCageCodeIn varchar(14), @sCTDate datetime, @sCTShift varchar(1),
		@sCTRemark nvarchar(500), @sCTPeriodCodeIn varchar(14), @sCTGuid varchar(30), @sCTGrpTotAmt_Cash NUMERIC(18, 4)
	declare @sUpdateCount int, @sContext_info varbinary(128)
	declare @sBeginChipShift int, @sBeginChipDate datetime, @sEndChipShift int, @sEndChipDate datetime, @sIOUOverDueShiftNum int
	declare @sLastOverDueIOU int, @sLineGrp nvarchar(10),@sLocationGrp varchar(15)
	DECLARE @sDebitName nvarchar(50) = 'IR_SYSDEBUCTACC'
	DECLARE @sChipIntNewCalYearMth VARCHAR(6) = '202003' --2020-03-18 R#100,OP#37247,202003之前是用eChipTran的取wShift的beginning和ending取最低來計算, 202003之後需要改為使用每日最低存款值來計算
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
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wLocationGrp VARCHAR(15),
		wDate DATE,
		wAmt NUMERIC(18,4),
		wMinAmtBal NUMERIC(18,4)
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

	--OP#37763,戶口停日息
	CREATE TABLE #tmpExcludeAgentList(
		wAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX index_all ON #tmpExcludeAgentList(wAgentCodeIn) 

	-----------------------------------------------------
	INSERT INTO #tmpExcludeAgentList
	(
	    wAgentCodeIn
	)
	VALUES
	('4000030255'),
	('2100043569'),
	('8500020726'),
	('5000019027'),
	('8000000572'),
	('2800024669'),
	('1000064274'),
	('2900020526'),
	('8500021670'),
	('2600023371'),
	('5000035861'),
	('9000015623'),
	('2900020306'),
	('1600041200'),
	('1000065422'),
	('2100046726'),
	('1000065614'),
	('7000034420'),
	('1000041691'),
	('2700022040'),
	('8500021318'),
	('1000011228'),
	('2100048833'),
	('1600031304'),
	('4000030057'),
	('2100041579'),
	('2900024214'),
	('4000032200'),
	('9000033407'),
	('1000018147'),
	('1000018197'),
	('2500032539'),
	('8500023799'),
	('2100050953'),
	('1000061363'),
	('2100047194'),
	('2100046774'),
	('2700023579'),
	('1000073934'),
	('8500020735'),
	('7000036049'),
	('6100023533'),
	('2500038299'),
	('2800028271'),
	('7000036823'),
	('9500030760'),
	('1000018033'),
	('5200020035'),
	('2300012402'),
	('1000059982'),
	('1000010245'),
	('4000029588'),
	('1000010283'),
	('1000031423'),
	('8600020152'),
	('2900022525'),
	('6100024164'),
	('9500029180'),
	('1600043185'),
	('1000073707'),
	('2900024684'),
	('7000037728'),
	('9500029316'),
	('1600042067'),
	('1000073781'),
	('1600037292'),
	('1000059946'),
	('1600044416'),
	('1000032029'),
	('3100020201'),
	('2900024190'),
	('2400022102'),
	('9500026227'),
	('5400020278'),
	('1000039375'),
	('9000030999'),
	('1000014226'),
	('2900020162'),
	('2100041444'),
	('9500026492'),
	('2100053256'),
	('2700024290'),
	('1000029757'),
	('9500026043'),
	('1000010587'),
	('1000065628'),
	('6100023925'),
	('7000031495'),
	('8500020157'),
	('9500030050'),
	('1600044519'),
	('1000075614'),
	('7000038854')
	-----------------------------------------------------
	--2020-03-18 R#100,OP#37247,202003之前是用eChipTran的取wShift的beginning和ending取最低來計算, 202003之後需要改為使用每日最低存款值來計算
	SELECT @sChipIntNewCalYearMth = wValue
	FROM dbo.mSysTable
	WHERE wItemCode = 'CHIP_INT_NEW_CAL_YEAR_MTH'
	-----------------------------------------------------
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
	select TOP 1  @sCanModify = wCanModify, @sLastCalcDt = wLastCalcDt 
		from mInterestRate where wYear=@pYear and wMonth=@pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

	if @pConfirmUpdate = 'Y' and @pViewOnly <> 'Y' begin

		if @sCanModify = 'N' begin
			set @pErrCode = 2
			set @pErrMsg = N'這個月份利息不可修改: ' + @pYear + @pMonth
			raiserror (@pErrMsg, 11, 1)
		end
		else if @sLastCalcDt is not null begin
			set @pErrCode = 3
			set @pErrMsg = N'這個月份利息已計數: ' + @pYear + @pMonth
			raiserror (@pErrMsg, 11, 1)
		END

	if(@pGenerateData <> 'Y')
		--INSERT INTO #tmpInterestRate
		--SELECT * FROM dbo.mInterestRate mir where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

		--update #tmpInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy
		--			where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

		--set @sInterestRateXML = '<DataSet>'+(SELECT * FROM #tmpInterestRate FOR XML RAW('Record'))+'</DataSet>'

		--EXEC spa.SetInterestRate 	    
		--@pXML		    = @sInterestRateXML,
	 --   @pActionType	= 'U', -- I/U/D
	 --   @pMainCompNo	= @pRowCompNo,
	 --   @pNonceToken	= NULL, 
	 --   @pErrCode		= NULL, 
	 --   @pErrMsg		= NULL, 
		--@pReturnRID		= NULL

		--DELETE #tmpInterestRate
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
			raiserror (@pErrMsg, 11, 1)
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
		raiserror (@pErrMsg, 11, 1)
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
			raiserror (@pErrMsg, 11, 1)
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
		insert into #taInterestRate (wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp)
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
			set @pErrCode = 4
			set @pErrMsg = N'找不到暫存利息資料, 不可列印報表'
			raiserror (@pErrMsg, 11, 1)
		end
		insert into #taInterestRate (wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp)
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
			and wCompNo = @sDefaltMainCompNo 
		if @sCTDate is null begin
			set @pErrCode = 4
			set @pErrMsg = N'No record found in eCompShift for date, ' + convert(nvarchar, @sNow, 112)
			raiserror (@pErrMsg, 11, 1)
		END

		set @sCTPeriodCodeIn = (select sp.wPeriodCodeIn 
								from mSettlePeriod sp
								where sp.wCompNo = @sDefaltMainCompNo 
								and sp.wCageCodeIn = @sDefaultMainCageCodeIn
								and @sCTDate between sp.wStartDate and sp.wEndDate )
		set @sCTRemark = @pYear + N'年' + @pMonth + N'月份回贈'
		
		--Jay Request If 派息時 不會重新 Gen 一次 record
		IF (@pConfirmUpdate != 'Y') BEGIN
		
			-- find those Agents already had deposit before this period and the store the BF balance to temp table #taAgent
			;with 
				ChipSum as (
					select wAgentCodeIn,mc.wLocationGrp,ec.wCurrCode, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt  
						from eChipTran ec					
						INNER JOIN mCompany mc ON mc.wCompNo = ec.wCompNo
						where wType = 'B' 
						and wdate < @sBeginDate 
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
					AND cs.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #tmpExcludeAgentList) --OP#37763,戶口停日息

			INSERT INTO #sChipTran_CurMth
			(
				wAgentCodeIn,
				wCurrCode,
				wLocationGrp,
				wDate,
				wAmt,
				wMinAmtBal
			)
			SELECT ect.wAgentCodeIn,
				   ect.wCurrCode,
				   mc.wLocationGrp,
				   ect.wDate,
				   SUM((CASE WHEN ect.wTranType = 'CS' THEN 1 ELSE -1 END) * ect.wCashChip),
				   MIN(ect.wLocGrpTotAmt_Cash)
			FROM dbo.eChipTran ect
			INNER JOIN dbo.mCompany mc ON mc.wCompNo = ect.wCompNo
			WHERE ect.wType = 'B' AND
				  ect.wDate BETWEEN @sBeginDate AND @sEndDate
			GROUP BY ect.wAgentCodeIn, ect.wCurrCode, mc.wLocationGrp, ect.wDate 

			-- find those Agents had deposit in this period but not before and set the BF balance to 0 and store to temp table #taAgent
			;with ChipTran as (
				select sccm.wAgentCodeIn,sccm.wLocationGrp,sccm.wCurrCode  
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
					AND ct.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #tmpExcludeAgentList) --OP#37763,戶口停日息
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
			/* Remark at 2016/06/07 (OP#2000, 日利息(存款回增)設定更改, 改成MARKER數不影響存款回送贈即就算有過期M都會派發日息)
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
			*/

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
			UPDATE tAgent SET wIntRate = mi.wInterestRate, wIntRatePerDay = (mi.wInterestRate/ 365), wIntRatePerShift = (mi.wInterestRate/ 365 /3)
				FROM 
				#taAgent tAgent
					inner join 
				mInterestRate mi  on tAgent.wCurrCode=mi.wCurrCode and wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp
			
			declare cuAgent cursor FORWARD_ONLY for		
				select wAgentCodeIn,wLocationGrp,wCurrCode, wAmtBF,wIntRate, wIntRatePerDay, wIntRatePerShift from #taAgent 
					-- for test ***
					--where wAgentCodeIn = '1000012667'
					order by wAgentCodeIn 

			open cuAgent
			fetch next from cuAgent into @wAgentCodeIn,@wLocationGrp,@wCurrCode, @wAmtBF,@wIntRate,@wIntRatePerDay,@wIntRatePerShift
			while (@@FETCH_STATUS = 0) begin
				
				--R#100,OP#37247,202003之前是用eChipTran的取wShift的beginning和ending取最低來計算, 202003之後需要改為使用每日最低存款值來計算
				IF(@pYear + @pMonth < @sChipIntNewCalYearMth)
				BEGIN
					-- if no trans in the month, just calc the interest based on the last month balance
					if not exists (
						select ec.RowId 
							from eChipTran ec
							INNER JOIN mCompany mc ON ec.wCompNo = mc.wCompNo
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
					END
                END
				ELSE
				BEGIN
					--R#100,OP#37247,202003之前是用eChipTran的取wShift的beginning和ending取最低來計算, 202003之後需要改為使用每日最低存款值來計算
					--#taAgentOverDue中已經不會有數據，所以不需要處理
					IF NOT EXISTS (
						SELECT 1
						FROM #sChipTran_CurMth sccm
						WHERE sccm.wCurrCode = @wCurrCode AND
							  sccm.wLocationGrp = @wLocationGrp AND
							  sccm.wAgentCodeIn = @wAgentCodeIn) 
					BEGIN
						SET @sIntAmt = (CASE WHEN @wAmtBF < 0 THEN 0 ELSE @wAmtBF END) * @sDaysNum * @wIntRatePerDay 
						SET @sNormIntAmt = (CASE WHEN @wAmtBF < 0 THEN 0 ELSE @wAmtBF END) * @sDaysNum * @wIntRatePerDay
                    END
					ELSE
					BEGIN
						SET @sLastAmt = @wAmtBF;
						SET @sIntAmt = 0;
						SET @sNormIntAmt = 0;

						-- set the last date to end of last month
						SET @sLastDate = DATEADD(dd, -1, @sBeginDate)

						DECLARE cuChipTran CURSOR FORWARD_ONLY FOR
						SELECT sccm.wDate, sccm.wAmt, sccm.wMinAmtBal
						FROM #sChipTran_CurMth sccm
						WHERE sccm.wCurrCode = @wCurrCode AND
							  sccm.wLocationGrp = @wLocationGrp AND
							  sccm.wAgentCodeIn = @wAgentCodeIn
						ORDER BY sccm.wDate

						-- loop the ChipTran recordSet for an agent to calculate the interest of a month
						OPEN cuChipTran
						FETCH NEXT FROM cuChipTran INTO @wDate, @wAmt, @wMinAmtBal
						WHILE (@@FETCH_STATUS = 0) 
						BEGIN
							SET @sTmpDaysNum = DATEDIFF(dd, @sLastDate, @wDate)

							IF @wMinAmtBal > @sLastAmt --開始和當日有動作的最低比較，哪个最低用哪个
							BEGIN
								IF @sLastAmt > 0 -- skip negative balance
								BEGIN  
									SET @sIntAmt += @sLastAmt * @sTmpDaysNum * @wIntRatePerDay
									SET @sNormIntAmt += @sLastAmt * @sTmpDaysNum * @wIntRatePerDay 							
								END
							END
							ELSE
							BEGIN
								IF @sTmpDaysNum = 1 
								BEGIN
									IF @wMinAmtBal > 0 -- skip negative balance
									BEGIN	
										SET @sIntAmt += @wMinAmtBal * @wIntRatePerDay 
										SET @sNormIntAmt += @wMinAmtBal * @wIntRatePerDay
									END
								END
								ELSE 
								BEGIN
									IF @sLastAmt > 0 -- skip negative balance
									BEGIN 
										SET @sIntAmt += @sLastAmt * (@sTmpDaysNum - 1) * @wIntRatePerDay
										SET @sNormIntAmt += @sLastAmt * (@sTmpDaysNum - 1) * @wIntRatePerDay
									END

									IF @wMinAmtBal > 0 -- skip negative balance
									BEGIN 
										SET @sIntAmt += @wMinAmtBal * @wIntRatePerDay 
										SET @sNormIntAmt += @wMinAmtBal * @wIntRatePerDay 
									END
								END
							END


							SET @sLastDate = @wDate 
							SET @sLastAmt = @sLastAmt + @wAmt
							
							FETCH NEXT FROM cuChipTran INTO @wDate, @wAmt, @wMinAmtBal
						END
						CLOSE cuChipTran
						DEALLOCATE cuChipTran

						-- calculate the interest for the remaining days
						SET @sTmpDaysNum = DATEDIFF(dd, @sLastDate, @sEndDate)
						IF @sTmpDaysNum > 0 
						BEGIN
							-- calculate the interest
							SET @sIntAmt += (CASE WHEN @sLastAmt < 0 THEN 0 ELSE @sLastAmt END) * @sTmpDaysNum * @wIntRatePerDay
							SET @sNormIntAmt += (CASE WHEN @sLastAmt < 0 THEN 0 ELSE @sLastAmt END) * @sTmpDaysNum * @wIntRatePerDay
						END
					END
				END

	--select @sIntAmt, @sNormIntAmt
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
				
				end

				fetch next from cuAgent into @wAgentCodeIn,@wLocationGrp,@wCurrCode, @wAmtBF,@wIntRate,@wIntRatePerDay,@wIntRatePerShift
			END
			close cuAgent
			deallocate cuAgent
		END 
		ELSE BEGIN
			--DELETE #taInterestRate
			TRUNCATE TABLE #taInterestRate
			insert into #taInterestRate (wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp)
			select wAgentCodeIn,wCurrCode, wInterest, wNormInterst,wIsDividend,wLocationGrp
			from eChipIntTmp 
			where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp 
		END 
		if @pViewOnly <> 'Y' BEGIN
		DECLARE @sBeginTranCount INT = 0
		SET @sBeginTranCount = @@trancount;
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN chiptran
			END
			DECLARE @sRowID bigint
			-----------------------------
			----UPDATE wFxRate 
			Declare @sYearMth nvarchar(6)
			SET @sYearMth = convert(varchar(6), DATEADD(HOUR, 8, GETUTCDATE()), 112);
	
			;With CurrPeriodSet as (
				Select * from dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '')
			)
			UPDATE tInterest SET wFxRate = cps.wFxRate
			FROM 
			#taInterestRate tInterest
				inner join 
			CurrPeriodSet cps on tInterest.wCurrCode=cps.wCurr

			-----------------------------

			--UPDATE wIsDividend

			UPDATE #taInterestRate SET wIsDividend = CASE WHEN (@sLineGrp != '' AND wLocationGrp = @sLocationGrp) OR @sLineGrp = '' THEN 'Y' ELSE 'N' END
			
			----------------------
			set @sUpdateCount = (select count(*) from #taInterestRate WHERE round(wInterest,0) > 0 AND wIsDividend = 'Y')
			
			if @pGenerateData = 'Y' and @sUpdateCount > 0 begin
				delete eChipIntTmp where wYear=@pYear and wMonth=@pMonth And wUserLineGrp = @sLineGrp

				INSERT INTO #tmpEChipIntTmp
				SELECT  @pYear, @pMonth, @sNow, m.wAgentCodeIn, m.wInterest, m.wNormInterst ,m.wCurrCode, m.wFxRate, @sLineGrp, wIsDividend, wLocationGrp
				FROM #taInterestRate m

				DECLARE @sEChipIntTmpXml xml
				SET @sEChipIntTmpXml = (SELECT * FROM #tmpEChipIntTmp sxt FOR XML RAW('Record'), ROOT('DataSet'))

				EXEC spa.SetChipIntTmp 
					@pXML = @sEChipIntTmpXml,
					@pActionType = 'I',
					@pMainCompNo = @pRowCompNo,
					@pNonceToken = NULL,
					@pErrCode	 = NULL,
					@pErrMsg	 = NULL

				--insert into eChipIntTmp (wYear, wMonth, wAgentCodeIn, wInterest, wNormInterst, wUpdateDate,wCurrCode,wFxRate, wUserLineGrp,wIsDividend,wLocationGrp)
				--select @pYear, @pMonth, m.wAgentCodeIn, m.wInterest, m.wNormInterst, @sNow ,m.wCurrCode, m.wFxRate, @sLineGrp,  wIsDividend, wLocationGrp
				--	from #taInterestRate m
			end
			else if @pConfirmUpdate = 'Y' and @sUpdateCount > 0 begin
				--- Update eChipIntTmp and use to show normal Interest (left join) after data generate to eChipTran
				--Jay Request If 派息時 不會重新 Gen 一次 record

				--delete eChipIntTmp where wYear=@pYear and wMonth=@pMonth And wUserLineGrp = @sLineGrp 

				--insert into eChipIntTmp (wYear, wMonth, wAgentCodeIn, wInterest, wNormInterst, wUpdateDate ,wCurrCode,wFxRate, wUserLineGrp,wIsDividend,wLocationGrp)
				--	select @pYear, @pMonth, m.wAgentCodeIn, m.wInterest, m.wNormInterst, @sNow ,m.wCurrCode, m.wFxRate, @sLineGrp,wIsDividend , wLocationGrp
				--		from #taInterestRate m
				------------------------------------------------------------------
				
				--- Update eChipTran
				--Rollex Insert
				exec [spa].[GetRowID_Mut] @pRowCompNo, 'eChipTran', @sUpdateCount, @sCTRowNo output
				SELECT 'B4Set', @sCTRowNo, @sUpdateCount
				set @sCTRowNo -= @sUpdateCount
				SELECT @sCTRowNo, @sUpdateCount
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
					FROM #taInterestRate ti inner join #tmpComp tcomp on ti.wCurrCode = tcomp.wCurrCode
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

				Update ti SET ti.wCompNo = cc.wCompNo, ti.wCageCodeIn = mc.wCageCodeIn
					From #taInterestRate ti 
					INNER JOIN cteCompany cc ON cc.wLocationGrp = ti.wLocationGrp 
					INNER JOIN dbo.mCage mc ON cc.wCompNo = mc.wCompNo AND mc.wCageCode = '001'

				--UPDATE 等於pRowCompNo 的 wLocationGrp既息 個 wCompNo =  pRowCompNo 
				Update ti SET wCompNo = @pRowCompNo, ti.wCageCodeIn = @pRowCageCodeIn
					From #taInterestRate ti WHERE ti.wLocationGrp = @sLocationGrp
				
				IF (@pRowCompNo = 10 AND @pUserLineGrp = '') BEGIN 
				--Jay Request 如果 LINEGRP 係無野而係星際度做回贈 就把個澳門回贈 由星際轉做中央
					Update ti SET wCompNo = 95, wCageCodeIn = '9500000001'
					From #taInterestRate ti WHERE ti.wLocationGrp = 'mac01'

					-- Nick: 2018-05-01, 因為馬尼拉TWD問題, 由晨麗1轉做菲律賓中央帳房
					Update ti SET wCompNo = 97, wCageCodeIn = '9700000001'
					From #taInterestRate ti WHERE ti.wLocationGrp = 'philip02'
				END 
				DELETE #tmpEChipTran
				--SELECT 'B4SetChipTran',GETDATE();
				--SELECT * FROM #taInterestRate
				--Rollex Insert
				;with IntRec as (
					SELECT (row_number() OVER (ORDER BY wAgentCodeIn)) AS wRowId,
						wAgentCodeIn,
						wCurrCode,
						wFxRate,
						wInterest,
						wCompNo,
						wCageCodeIn,
						wIsDividend
					FROM #taInterestRate
					WHERE round(wInterest, 0) > 0
						AND wIsDividend = 'Y')

				insert into eChipTran (RowId, wCompNo ,wCageCodeIn ,wDate ,wCurDateTime ,wShift
					,wOrgDate ,wCounter ,wTranType ,wAgentCodeIn ,wDepositor ,wRefNo
					,wChipCode ,wCashChip ,wNNChip ,wCashChip_ToNew ,wNNChip_ToNew
					,wStoreType ,wType ,wRemark , wSysRemark ,wStatus ,wLastSettleDate ,wTotSetAmt_Cash ,wTotSetAmt_NN
					,wGrpTotAmt_Cash ,wPeriodCodeIn ,wPrtPage ,wPrtRow ,wLinkRefNo ,wGuid
					,wUpdBy ,wUpdDt ,wIsInternal ,wIsInterest ,wInterestYearMth,wCurrCode,wFxRate)
				select wRowId + @sCTRowNo, m.wCompNo, ecs.wCageCodeIn, @sCTDate, @sNow, ecs.wShift 
						,@sCTDate, 1, 'CS', wAgentCodeIn, '', null
						,'HKD', wInterest, 0, 0, 0
						,'WIN', 'B', N'', @sCTRemark, 'O', null, 0, 0
						,0 ,msp.wPeriodCodeIn, 0, 0, null, @pBatchNo
						,@pUpdBy, @pUpdDt, 'N', 'Y', @pYear+@pMonth,wCurrCode,wFxRate 
					from IntRec m
					INNER JOIN 
					 ( SELECT ec.wCompNo,ec.wCageCodeIn,MAX(ec.wShift) AS wShift 
						FROM eCompShift ec 
						WHERE  wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null) 
						GROUP BY ec.wCompNo,ec.wCageCodeIn) ecs ON ecs.wCompNo = m.wCompNo AND ecs.wCageCodeIn = m.wCageCodeIn
					INNER JOIN (SELECT ms.wCompNo,ms.wCageCodeIn,ms.wPeriodCodeIn 
								FROM  mSettlePeriod ms 
								WHERE @sCTDate between ms.wStartDate and ms.wEndDate) msp ON msp.wCompNo = m.wCompNo AND msp.wCageCodeIn = m.wCageCodeIn
				where 
					  round(wInterest,0) > 0 AND wIsDividend = 'Y'
				----Set ChipTran
				--;with IntRec as (
				--	select (row_number() over (order by wAgentCodeIn)) as wRowId, wAgentCodeIn,wCurrCode,wFxRate, wInterest ,wCompNo,wIsDividend
				--		from #taInterestRate WHERE round(wInterest,0) > 0 AND wIsDividend = 'Y')
				--INSERT INTO #tmpEChipTran
				--(
				--    wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, 
				--	wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, 
				--	wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
				--	wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN,
				--	wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, 
				--	wUpdBy, wUpdDt, wIsInternal, wIsInterest, wInterestYearMth, wCurrCode, wFxRate, wIsTransfer
				--)
				--SELECT m.wCompNo, cast(ecs.wCageCodeIn as varchar(14)), @sCTDate, @sNow, cast(ecs.wShift as char(1)) 
				--		,@sCTDate, '1', 'CS', wAgentCodeIn, '', null
				--		,'HKD', wInterest, 0, 0, 0
				--		,'WIN', 'B', N''+@sCTRemark, 'O', null, 0, 0
				--		,0 ,msp.wPeriodCodeIn, 0, 0, null, @pBatchNo
				--		,@pUpdBy, @pUpdDt, 'N', 'Y', @pYear+@pMonth,wCurrCode,wFxRate , 'N'
				--	from IntRec m
				--	INNER JOIN 
				--	 ( SELECT ec.wCompNo,Max(ec.wCageCodeIn) AS wCageCodeIn,MAX(ec.wShift) AS wShift 
				--		FROM eCompShift ec 
				--		WHERE  wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null) 
				--		GROUP BY ec.wCompNo) ecs ON ecs.wCompNo = m.wCompNo
				--	INNER JOIN (SELECT ms.wCompNo,ms.wPeriodCodeIn 
				--				FROM  mSettlePeriod ms 
				--				WHERE @sCTDate between ms.wStartDate and ms.wEndDate) msp ON msp.wCompNo = m.wCompNo
				--where 
				--	  round(wInterest,0) > 0 AND wIsDividend = 'Y'

				DECLARE @sEChipTranXml XML
				--SET @sEChipTranXml = (SELECT * FROM #tmpEChipTran sxt FOR XML RAW('Record'), ROOT('DataSet'))
				--SELECT @sEChipTranXml
				--EXEC spa.SetChipTran @sEChipTranXml,'I',@pRowCompNo,NULL,'N',@sRowID output,@pErrCode output,@pErrMsg output

				---Update 回二咭  -----------------------------
				--SELECT 'Done 1',GETDATE();
				DECLARE @sDebAgentCodeIn varchar(14) = ''
				SET @sCTRemark = @pYear + N'年' + @pMonth + N'月份扣除回贈'
				IF @pUserLineGrp = '' BEGIN 
					SELECT @sDebAgentCodeIn = wValue FROM mSysTable mst WHERE mst.wItemCode = @sDebitName
				END 
				ELSE BEGIN
					SELECT @sDebAgentCodeIn = wValue FROM mSysTable mst WHERE mst.wItemCode = @sDebitName + '_' + @pUserLineGrp
				END

				SET @sCTRowNo = 0 
				SELECT @sUpdateCount = COUNT(*) FROM  #taInterestRate WHERE round(wInterest,0) > 0 AND wIsDividend = 'Y' GROUP BY wCompNo,wCageCodeIn,wCurrCode,wFxRate
				--Rollex Inset
				--EXEC [spa].[GetRowID_Mut] @pRowCompNo, 'eChipTran', @sUpdateCount, @sCTRowNo OUTPUT
				--SELECT 'B4Set', @sCTRowNo, @sUpdateCount
				--SET @sCTRowNo -= @sUpdateCount
				--SELECT @sCTRowNo, @sUpdateCount
				--End Rollex Insert
				--PRINT 'A'
				--SELECT 'SetChipTran1',GETDATE();
				--Rollex Insert
				--;WITH IntRec AS (
				--	SELECT (row_number() OVER (ORDER BY wCompNo)) AS wRowId, wCompNo,wCurrCode,wFxRate, SUM(wInterest) as wInterest
				--		from #taInterestRate WHERE wIsDividend = 'Y' AND round(wInterest,0) > 0  GROUP BY wCompNo,wCurrCode,wFxRate)
				--insert into eChipTran (RowId, wCompNo ,wCageCodeIn ,wDate ,wCurDateTime ,wShift
				--	,wOrgDate ,wCounter ,wTranType ,wAgentCodeIn ,wDepositor ,wRefNo
				--	,wChipCode ,wCashChip ,wNNChip ,wCashChip_ToNew ,wNNChip_ToNew
				--	,wStoreType ,wType ,wRemark ,wStatus ,wLastSettleDate ,wTotSetAmt_Cash ,wTotSetAmt_NN
				--	,wGrpTotAmt_Cash ,wPeriodCodeIn ,wPrtPage ,wPrtRow ,wLinkRefNo ,wGuid
				--	,wUpdBy ,wUpdDt ,wIsInternal ,wIsInterest ,wInterestYearMth,wCurrCode,wFxRate)
				--select wRowId + @sCTRowNo, m.wCompNo, ecs.wCageCodeIn, @sCTDate, @sNow, ecs.wShift 
				--		,@sCTDate, 1, 'CR', @sDebAgentCodeIn, '', null
				--		,'HKD', wInterest, 0, 0, 0
				--		,null, 'B', @sCTRemark, 'O', null, 0, 0
				--		,0 ,msp.wPeriodCodeIn, 0, 0, null, null
				--		,@pUpdBy, @pUpdDt, 'N', 'N', '',wCurrCode,wFxRate 
				--	from IntRec m
				--	INNER JOIN 
				--	 ( SELECT ec.wCompNo,Max(ec.wCageCodeIn) AS wCageCodeIn,MAX(ec.wShift) AS wShift 
				--		FROM eCompShift ec 
				--		WHERE  wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null) 
				--		GROUP BY ec.wCompNo) ecs ON ecs.wCompNo = m.wCompNo
				--	INNER JOIN (SELECT ms.wCompNo,ms.wPeriodCodeIn 
				--				FROM  mSettlePeriod ms 
				--				WHERE @sCTDate between ms.wStartDate and ms.wEndDate) msp ON msp.wCompNo = m.wCompNo
				--End Rollex Insert
				----Set ChipTran
				DELETE #tmpEChipTran
				;WITH IntRec AS (
					SELECT (row_number() OVER (ORDER BY wCompNo)) AS wRowId, wCompNo, wCageCodeIn, wCurrCode, wFxRate, SUM(wInterest) as wInterest
						from #taInterestRate WHERE wIsDividend = 'Y' AND round(wInterest,0) > 0  GROUP BY wCompNo,wCageCodeIn,wCurrCode,wFxRate)
				INSERT INTO #tmpEChipTran
				(
				    wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, 
					wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, 
					wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
					wStoreType, wType, wRemark, wSysRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN,
					wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, 
					wUpdBy, wUpdDt, wIsInternal, wIsInterest, wInterestYearMth, wCurrCode, wFxRate, wIsTransfer
				)
				SELECT m.wCompNo, cast(ecs.wCageCodeIn as varchar(14)), @sCTDate, @sNow, cast(ecs.wShift as char(1)) 
						,@sCTDate, '1', 'CR', @sDebAgentCodeIn, '', null
						,'HKD', wInterest, 0, 0, 0
						,'WIN', 'B', N'', N''+@sCTRemark, 'O', null, 0, 0
						,0 ,msp.wPeriodCodeIn, 0, 0, null, null
						,@pUpdBy, @pUpdDt, 'N', 'N', '',wCurrCode,wFxRate, 'N'
					from IntRec m
					INNER JOIN 
					 ( SELECT ec.wCompNo, ec.wCageCodeIn, MAX(ec.wShift) AS wShift 
						FROM eCompShift ec 
						WHERE  wStartDateTime < @sNow and (wEndDateTime > @sNow or wEndDateTime is null) 
						GROUP BY ec.wCompNo, ec.wCageCodeIn) ecs ON ecs.wCompNo = m.wCompNo AND ecs.wCageCodeIn = m.wCageCodeIn
					INNER JOIN (SELECT ms.wCompNo,ms.wCageCodeIn,ms.wPeriodCodeIn 
								FROM  mSettlePeriod ms 
								WHERE @sCTDate between ms.wStartDate and ms.wEndDate) msp ON msp.wCompNo = m.wCompNo AND msp.wCageCodeIn = m.wCageCodeIn

				SET @sEChipTranXml = (SELECT * FROM #tmpEChipTran sxt FOR XML RAW('Record'), ROOT('DataSet'))
				SELECT @sEChipTranXml
				EXEC spa.SetChipTran @sEChipTranXml,'I',@pRowCompNo,NULL,'N',@sRowID output,@pErrCode output,@pErrMsg OUTPUT

				UPDATE eChipIntTmp
				SET
				    wBatch = @pBatchNo
				WHERE wYear= @pYear AND wMonth = @pMonth
				-----------------------------------------------

				--INSERT INTO #tmpInterestRate
				--SELECT * FROM dbo.mInterestRate mir where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

				--update #tmpInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy
				--			where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

				--set @sInterestRateXML = (SELECT * FROM #tmpInterestRate FOR XML RAW('Record'), ROOT('DataSet'))

				--EXEC spa.SetInterestRate 	    
				--@pXML		    = @sInterestRateXML,
				--@pActionType	= 'U', -- I/U/D
				--@pMainCompNo	= @pRowCompNo,
				--@pNonceToken	= NULL, 
				--@pErrCode		= NULL, 
				--@pErrMsg		= NULL, 
				--@pReturnRID		= NULL

				--DELETE #tmpInterestRate
				
				--update mInterestRate set wCanModify = 'N', wLastCalcDt = @sNow, wUpdBy = @pUpdBy
				--	where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)
				set @sLastCalcDt = @sNow 
			end

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        		COMMIT TRAN chiptran
				--SELECT 'Commit',GETDATE();
			END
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
        
        DELETE #taInterestRate WHERE wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sAgentCodeIn)
    END
    ----------------------------------------------------------------------------

	;WITH cteLocation AS(
		SELECT mc.wLocation, mc.wLocationGrp
		FROM dbo.mCompany mc
		GROUP BY mc.wLocation, mc.wLocationGrp
	)
	select (row_number() over (order by m.wCurrCode,a.wSort1, a.wSort2, a.wSort3 )) as wRowId,isnull(@sLastCalcDt, '00:00:00') as wUpdateDate, 
			a.wAgentCode, a.wAgentCode_Display, a.wAgentCodeIn,m.wCurrCode, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
			m.wInterest, m.wNormInterst,m.wLocationGrp, mlu.wTitle AS wLocaionName 
		from #taInterestRate m 
		INNER JOIN dbo.mAgent a on m.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN cteLocation cl on cl.wLocationGrp = m.wLocationGrp
		LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'COUNTRY' AND mlu.wActive = 'Y' AND mlu.wCode = cl.wLocation
		order by m.wCurrCode,a.wSort1, a.wSort2, a.wSort3 

    set @pErrCode = 0
    --set @pErrMsg = 'OK'
    set @pErrMsg = ''
   
    RETURN 0
        
end try
begin CATCH
	declare @error int, @message nvarchar(4000), @xstate int;
	select @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
    SELECT @message
    If @@trancount <> 0 rollback tran
    declare @vLogInfo nvarchar(max), @vErrRowNo bigint
    DECLARE @sAPIRtnCode INT, @pAPIErrMessage NVARCHAR(MAX)
    set @vLogInfo = 
        '<Year>: ' + fns.ToString(@pYear) + '>'
        + '<Month:' + fns.ToString(@pMonth) + '>'
		--+ '<wUpdBy:' + fns.ToString(@pUpdBy) + '>'
		--+ '<wUpdDt:' + fns.ToString(@pUpdDt) + '>'
	
	
	if @pConfirmUpdate = 'Y' and @pViewOnly <> 'Y' BEGIN
		IF (@pErrCode != 2 AND @pErrCode != 3) BEGIN
			--INSERT INTO #tmpInterestRate
			--	SELECT * FROM dbo.mInterestRate mir where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

			--	update #tmpInterestRate set wCanModify = 'Y', wLastCalcDt = NULL
			--				where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)

			--	set @sInterestRateXML = '<DataSet>'+(SELECT * FROM #tmpInterestRate FOR XML RAW('Record'))+'</DataSet>'

			--	EXEC spa.SetInterestRate 	    
			--	@pXML		    = @sInterestRateXML,
			--	@pActionType	= 'U', -- I/U/D
			--	@pMainCompNo	= @pRowCompNo,
			--	@pNonceToken	= NULL, 
			--	@pErrCode		= NULL, 
			--	@pErrMsg		= NULL, 
			--	@pReturnRID		= NULL

			--	DELETE #tmpInterestRate

			update mInterestRate set wCanModify = 'Y', wLastCalcDt = NULL
			where wYear = @pYear and wMonth = @pMonth And wUserLineGrp = @sLineGrp AND (@sLineGrp = '' OR wLocationGrp = @sLocationGrp)
		END
	end

	SELECT @pErrCode = CASE WHEN ISNULL(@pErrCode, 0) = 0 THEN -1 ELSE @pErrCode END
	exec spa.WriteErrorLog @sDefaltMainCompNo, @sDefaltMainCompNo, @vProc, @vLogInfo, @sAPIRtnCode output, @pAPIErrMessage output

	;WITH cteLocation AS(
		SELECT mc.wLocation, mc.wLocationGrp
		FROM dbo.mCompany mc
		GROUP BY mc.wLocation, mc.wLocationGrp
	)
	select 0 as wRowID,isnull(@sLastCalcDt, '00:00:00') as wUpdateDate, a.wAgentCode, a.wAgentCode_Display, a.wAgentCodeIn, a.wCName as wAgentName, @pYear+@pMonth as wPeriod, 
			m.wInterest, m.wNormInterst ,'HKD' as wCurrCode,m.wLocationGrp, mlu.wTitle AS wLocaionName 
		from #taInterestRate m 
		INNER JOIN dbo.mAgent a on m.wAgentCodeIn = a.wAgentCodeIn 
		LEFT JOIN cteLocation cl on cl.wLocationGrp = m.wLocationGrp
		LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'COUNTRY' AND mlu.wActive = 'Y' AND mlu.wCode = cl.wLocation 
        where 1=0
		order by a.wSort1, a.wSort2, a.wSort3 

	 --Select @pErrMsg
    RETURN -1

END CATCH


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
	IF OBJECT_ID('tempdb..#tmpExcludeAgentList') IS NOT NULL
		DROP TABLE #tmpExcludeAgentList
	IF OBJECT_ID('tempdb..#tmpEChipIntTmp') IS NOT NULL
		DROP TABLE #tmpEChipIntTmp
	IF OBJECT_ID('tempdb..#tmpEChipTran') IS NOT NULL
		DROP TABLE #tmpEChipTran
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate		

END




GO
