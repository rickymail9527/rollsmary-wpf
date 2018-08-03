SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleInstantRollingV3]
(
	/*
		----------------------------------------------------------
		-- RollsMary 即出佣金V3
		版面:即出V3 - 轉碼數List
		--------------------------------------------------------
		Sample:	
		
		exec [spq].[GetSettleInstantRollingV3] 10,'','2015-10-02', 1, '201510', '1000010233', '', 1000000000, '', 'I'
	*/
	@pCompNo int,
	@pCageCodeIn varchar(14),
 	@pDate datetime,
	@pShift char(1),
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pUpdBy bigint,
	@pLocationGrp varchar(15) = '',
	@pSettleType varchar(2)	='I'				-- I 即出 MI 月結即出 佣金不同

)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	
	DECLARE @sRtnStatus nvarchar(MAX), @sYear varchar(4), @sMonth varchar(2), @sCommRateXML XML, @sLogXML XML, @sHavePoint VARCHAR(1)

	declare @sCurrCode nvarchar(5)
	declare @sIsOversea varchar(1)

	declare @sGuid varchar(30)

	declare @sLocationGrpSet varchar(100), @sIsMergeLocGrpMthEndChk varchar(5)
	declare @sGlobalPointFxRate numeric(12,6)
	declare @sTestMode varchar(1)
	Select @sLocationGrpSet=wOptType from dbo.mSettleInstantSet where wType='LocationRollGrp'
	set @sIsMergeLocGrpMthEndChk='Y'

	-- Get Currency Code and Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	Select @sCurrCode =wCurrCode from dbo.mCompany where wCompNo= @pCompNo

	if @@SERVERNAME = 'V2-DB01'
		set @sTestMode='Y'
	else
		set @sTestMode='N'
	
	
	--for dbml
	/*
	DECLARE @sReturnRowID TABLE (
		wYearMth					NVARCHAR(6),
		wCompCName					NVARCHAR(30),
		wCompNo						INT,
		wAgentCodeIn				VARCHAR(14),
		wCurrCode					VARCHAR(3),
		wSettleCurrCode				varchar(3),
		w_TotalRoll					NUMERIC(18,4),
		wC_Roll						NUMERIC(18,4),
		wCommRate_C					NUMERIC(12,6),
		wDrinkRate_C				NUMERIC(12,6),
		wCI_Roll					NUMERIC(18,4),
		wCommRate_CI				NUMERIC(12,6),
		wDrinkRate_CI				NUMERIC(12,6),
		wMI_Roll					NUMERIC(18,4),
		wCommRate_MI				NUMERIC(12,6),
		wDrinkRate_MI				NUMERIC(12,6),
		wI_Roll						NUMERIC(18,4),
		wCommRate_I					NUMERIC(12,6),
		wDrinkRate_I				NUMERIC(12,6),
		wS_Roll						NUMERIC(18,4),
		wCommRate_S					NUMERIC(12,6),
		wDrinkRate_S				NUMERIC(12,6),
		wRtnStatus					NVARCHAR(100),
		wRtnSettleTran				NVARCHAR(100),
		wCurDateTime				DATETIME,
		wMinRolling					NUMERIC(18,4),
		wGlobalPointFxRateToLocal	NUMERIC(12,6),
		wLocationGrp				NVARCHAR(15),
		wShowType_Display			varchar(10),
		wChipCode					VARCHAR(10),
		wPlayType					VARCHAR(10),
		wPlayTypeDesc				NVARCHAR(20),
		wHaveMthInstant				VARCHAR(1),
		wHavePoint					VARCHAR(1),
		wSortSeq					INT,
		wGuid						VARCHAR(30)
    )
	SELECT * FROM @sReturnRowID; RETURN
	--*/
	---------------------------------------------------------------------------------------

	set @sRtnStatus=''
	set @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);	-- if oversea, Rolling and expense need not filter the yearMth

	------------------------------------------------------------------------------------------------
    CREATE TABLE #sLocCompList
	(
		wCompNo int,
		wCageCodeIn varchar(14),
		wCName nvarchar(30),
		wCurr nvarchar(10),
		wDrinkGrp int,
		wSortSeq int,
		wStatus char(1),
		wMain smallint,
		wNotForRolling smallint,
		wLocationGrp varchar(15)
	);

	------------------------------------------------------------------------------------------------
	CREATE TABLE #sResult
	(
		wRowId						INT identity(1,1) primary key,
		wYearMth					NVARCHAR(6),
		wCompCName					NVARCHAR(30),
		wCompNo						INT,
		wAgentCodeIn				VARCHAR(14),
		wCurrCode					VARCHAR(3),
		wSettleCurrCode				varchar(3),
		w_TotalRoll					NUMERIC(18,4),
		wC_Roll						NUMERIC(18,4),
		wCommRate_C					NUMERIC(12,6),
		wDrinkRate_C				NUMERIC(12,6),
		wCI_Roll					NUMERIC(18,4),
		wCommRate_CI				NUMERIC(12,6),
		wDrinkRate_CI				NUMERIC(12,6),
		wMI_Roll					NUMERIC(18,4),
		wCommRate_MI				NUMERIC(12,6),
		wDrinkRate_MI				NUMERIC(12,6),
		wI_Roll						NUMERIC(18,4),
		wCommRate_I					NUMERIC(12,6),
		wDrinkRate_I				NUMERIC(12,6),
		wS_Roll						NUMERIC(18,4),
		wCommRate_S					NUMERIC(12,6),
		wDrinkRate_S				NUMERIC(12,6),
		wRtnStatus					NVARCHAR(100),
		wRtnSettleTran				NVARCHAR(100),
		wCurDateTime				DATETIME,
		wMinRolling					NUMERIC(18,4),
		wGlobalPointFxRateToLocal	NUMERIC(12,6),
		wLocationGrp				NVARCHAR(15),
		wShowType_Display			varchar(10),
		wChipCode					VARCHAR(10),
		wPlayType					VARCHAR(10),
		wPlayTypeDesc				NVARCHAR(20),
		wHaveMthInstant				VARCHAR(1),
		wHavePoint					VARCHAR(1),
		wSortSeq					INT
	)

    Create table #sCurrListTmp
    (
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr nvarchar(10)
    );

	CREATE TABLE #sTmpRateList
    (
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wPlayType varchar(5) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0
    );

	CREATE TABLE #sRateList
    (
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		wPlayType varchar(5) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0
    );

	Create table #sRollList
    (
        wCompNo int,
        wAgentCodeIn varchar(14),
        wRollTypeCode nvarchar(10),
		wTableType nvarchar(10),
		wChipCode nvarchar(10),
        wCurr varchar(4),
		wSettleCurrCode VARCHAR(3),
		wCardCode nvarchar(5),
        wRolling NUMERIC(22,4) default 0,
		wDrinkGrp int,
		wCommRate NUMERIC(18,6) default 0,	-- for BPlay
    	wComm NUMERIC(18,4) default 0,		-- for BPlay
		wShowType varchar(3),
		wPlayType varchar(10),
		wFxRateChip NUMERIC(12, 6) default (1)
    );

	Create table #sEasyBetBPlayLst
	(
		RowID BIGINT,
		wCompNo INT,
		wRefNo VARCHAR(20),
		wSessionID BIGINT,
		wCommRate NUMERIC(18,6) default 0,
		wSettleCommission NUMERIC(18,4) default 0
	);

	CREATE TABLE #sDefSettleInstantCommSet
	(
		wLevel				INT,
		wCompNo				INT, 
		wCageCodeIn			VARCHAR(14), 
		wAgentCodeIn		VARCHAR(14),
		wChipCode			VARCHAR(10), 
		wPlayType			VARCHAR(10), 
		wCurrCode			VARCHAR(3), 
		wCommRate_C			NUMERIC(12,6), 
		wCommRate_S			NUMERIC(12,6), 
		wCommRate_I			NUMERIC(12,6), 
		wCommRate_CI		NUMERIC(12,6), 
		wCommRate_MI		NUMERIC(12,6),
		wDrinkRate_C		NUMERIC(12,6), 
		wDrinkRate_S		NUMERIC(12,6), 
		wDrinkRate_I		NUMERIC(12,6), 
		wDrinkRate_CI		NUMERIC(12,6), 
		wDrinkRate_MI		NUMERIC(12,6), 
		wHaveMthInstant		CHAR(1), 
		wHavePoint			CHAR(1)
	)

	CREATE TABLE #sSettleInstantCommSet
	(
		wLevel				INT,
		wCompNo				INT, 
		wCageCodeIn			VARCHAR(14), 
		wAgentCodeIn		VARCHAR(14),
		wChipCode			VARCHAR(10), 
		wPlayType			VARCHAR(10), 
		wCurrCode			VARCHAR(3), 
		wCommRate_C			NUMERIC(12,6), 
		wCommRate_S			NUMERIC(12,6), 
		wCommRate_I			NUMERIC(12,6), 
		wCommRate_CI		NUMERIC(12,6), 
		wCommRate_MI		NUMERIC(12,6),
		wDrinkRate_C		NUMERIC(12,6), 
		wDrinkRate_S		NUMERIC(12,6), 
		wDrinkRate_I		NUMERIC(12,6), 
		wDrinkRate_CI		NUMERIC(12,6), 
		wDrinkRate_MI		NUMERIC(12,6), 
		wHaveMthInstant		CHAR(1), 
		wHavePoint			CHAR(1)
	)
	
	CREATE TABLE #sBPlaySet (
		wCompNo			INT,
		wAgentRatio		NUMERIC(12,6),
		wCommRate		NUMERIC(12,6),
		wCustType		CHAR(1),
		wChipCode		VARCHAR(10),
		wCurrCode		VARCHAR(3),
		wPlayType		VARCHAR(10)
	)

	------------------------------------------------------------------------------------------------
	declare @sLineGrp nvarchar(10)
	declare @sAgentCodeIn VARCHAR(14), @sCustCodeIn varchar(14)
	declare @sMinRolling NUMERIC(18,4)
	declare @sCurYearMth nvarchar(6)
	declare @sHasLastMthEnd int
	declare @sProcessType nvarchar(20)
	declare @sErrMsg nvarchar(200), @sErrCode INT

	---
	set @sHasLastMthEnd=0
	set @sMinRolling = 0

	------------------------------------------------------------------------------------------------
	-- Get Comp List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
	Select m.wCompNo, cg.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, m.wLocationGrp
		from dbo.mCompany m
		Left Join (Select wCompNo, MIN(wCageCodeIn) AS wCageCodeIn from dbo.mCage Group by wCompNo) as cg on m.wCompNo = cg.wCompNo
	Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp or
					(@sLocationGrpSet like '%'+wLocationGrp+'%' and @sLocationGrpSet like '%'+@pLocationGrp+'%'))
		AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王
		AND m.wStatus = 'A'
	--------------------------------------------------------------------------------------
	/***************************************************
	Step 00 load Different type of Cards Setting from Table mSettleInstantSet
	****************************************************/
	select Top 1 @sCurYearMth =wYear+wMonth FROM vwCompShift
			where wCompNo=@pCompNo and wComplete=0 order by wDate desc, wShift desc
	if @sIsMergeLocGrpMthEndChk='Y'
	begin
		Select @sHasLastMthEnd=count(*) from dbo.eSettleTran s  with (nolock)
			inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
			where s.wYearMth =@pYearMth And s.wSettleLineGrp = @pLineGrp
	end
	else
	begin
		Select @sHasLastMthEnd=count(*) from dbo.eSettleTran s with (nolock)
			inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
			where s.wYearMth =@pYearMth And s.wSettleLineGrp = @pLineGrp and s.wLocationGrp=@pLocationGrp
	end
	--- Set Process Type
	if @sHasLastMthEnd >0 and @sTestMode ='N'
	begin
		set @sProcessType ='MONTH END DONE'			-- 已月結
		set @sRtnStatus =@sProcessType
	end
	else if (@pYearMth <@sCurYearMth)
		set @sProcessType ='EARLY PAID'				-- 即出上月, 又未月結
	else
		set @sProcessType ='CURRENT INSTANT PAID'	-- 本月即出
	-------------------------------------------------------------------------------------------------
	-- Get Agent Info
	Select @sLineGrp=wLineGrp from dbo.mAgent where wAgentCodeIn=@pAgentCodeIn and wType='AGENT'

	-- Get Currency Code and Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	Select @sCurrCode =wCurrCode from dbo.mCompany where wCompNo= @pCompNo

	--Get Min Rolling
	SELECT @sMinRolling = wValue from dbo.mSettleInstantCardSet where wType = 'MIN_ROLL'
	-------------------------------------
	insert into #sCurrListTmp
	EXEC dbo.spqGetCurrList 'HKD', @sCurrCode, @pYearMth, ''

	Select Top 1 @sGlobalPointFxRate=wFxRate from #sCurrListTmp
	------------------------------------------------------------------------------------------------------------------------------------------

	Declare @sCurDateTime datetime2, @sYearMth as nvarchar(6)
	Declare @sSettleYearMth varchar(6)
	---
	SET @sCurDateTime =SYSDATETIME()
	-- Adjust Actual transaction by YearMth
	Select Top 1 @sSettleYearMth=wYear+wMonth from dbo.mSettlePeriod where wCompNo=@pCompNo And @pDate between wStartDate and wEndDate

	if ISNULL(@sSettleYearMth,'')=''
	begin
		set @sRtnStatus ='Missing Settle Period Record for transaction Date: ' +convert(varchar(10), @pDate, 105) + ', CompNo=' + cast(@pCompNo as varchar)
	end
	else if @sSettleYearMth<>@pYearMth
	begin
		Select Top 1 @pDate=wEndDate from dbo.mSettlePeriod where wCompNo=@pCompNo And wYear+wMonth =@pYearMth
		set @pShift =3
	end

	-----------------------------------------
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);
	SET @sYearMth =@pYearMth	
	--------------------------------------------------------------------------------------
	-- 拎佣金率
	-- 拎即出佣金設定 (公司設定)
	INSERT INTO #sDefSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 0, sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
			   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
	from dbo.eSettleInstantCommSet sics
	where 
		sics.wSettleType = @pSettleType
		AND sics.wStatus = 'O'
		AND sics.wType = 'D'
		AND sics.wAgentCodeIn = ''

	-- 拎連下線即出佣金設定
	;WITH cteAgentLevel AS (
		SELECT 
			ROW_NUMBER() OVER (ORDER by mal.wAgentLevel DESC) AS wSeq, 
			mal.wLvlAgentCodeIn AS wAgentCodeIn 
		FROM dbo.mAgentLevel mal
		WHERE 
			mal.wAgentCodeIn = @pAgentCodeIn
			AND mal.wLvlAgentCodeIn <> mal.wAgentCodeIn
			AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @pYearMth)
			AND mal.wEffectYearMth <= @pYearMth		
	)
	INSERT INTO #sDefSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 99-cal.wSeq, sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
			   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
	from dbo.eSettleInstantCommSet sics
	INNER JOIN cteAgentLevel cal
		ON cal.wAgentCodeIn = sics.wAgentCodeIn
	where 
		sics.wSettleType = @pSettleType
		AND sics.wStatus = 'O'
		AND sics.wType = 'D'
		AND sics.wAgentCodeIn <> ''

	-- 拎個人即出設定
	INSERT INTO #sDefSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 99, sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
			   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
	from dbo.eSettleInstantCommSet sics	
	where 
		sics.wSettleType = @pSettleType
		AND sics.wStatus = 'O'
		AND sics.wType = 'I'
		AND sics.wAgentCodeIn = @pAgentCodeIn


	-----------------------------------------
	/* 當使用月結佣金設定, Get 月結佣金率 (eg. BX)  */
	
	-- Get 月結佣金率 from eSettleItemSet Table (temp List)
	INSERT INTO #sTmpRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate )
	EXEC [spq].[GetCommRate_Instant] 0, '', @pYearMth, @pAgentCodeIn, @pAgentCodeIn, '', 'Y', 'Y', 'Y'

	-- insert into RateList base on @pLocationGrp (只 insert 相關 CompNo 的月結佣金率) (eg. wCommRate 200, wDrinkRate 5)
	-- 2017-11-16 OP#14310 馬尼拉地區即出不用給食津部分
	INSERT INTO #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate )
	SELECT strl.wCompNo, strl.wCageCodeIn, strl.wRollTypeCode, strl.wPlayType, strl.wChipCode, strl.wCurrCode,
			strl.wAgentCodeIn, strl.wLvlAgentCodeIn, strl.wCommRate, CASE WHEN slcl.wLocationGrp IN ('philip01', 'philip02') THEN 0 ELSE strl.wDrinkRate END AS wDrinkRate
	FROM #sTmpRateList strl
	INNER JOIN #sLocCompList slcl
		ON slcl.wCompNo = strl.wCompNo
		AND slcl.wCageCodeIn = strl.wCageCodeIn

	-- 正常A數如果唔比積分, 要比gei wCommRate = 月結 CommRate + 月結 DrinkRate (205 = 200 + 5) [5積分轉為佣金]
	INSERT INTO #sDefSettleInstantCommSet
				( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
					wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
					wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 1, 
		srl.wCompNo, 
		srl.wCageCodeIn, 	
		srl.wAgentCodeIn,
		mrc.wChipCode, 
		mrc.wPlayType, 	
		mrc.wCurrCode,
		SUM(CASE WHEN srl.wRollTypeCode = 'C' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000, 
		SUM(CASE WHEN srl.wRollTypeCode = 'S' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000,
		SUM(CASE WHEN srl.wRollTypeCode = 'I' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000,
		SUM(CASE WHEN srl.wRollTypeCode = 'CI' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000,
		SUM(CASE WHEN srl.wRollTypeCode = 'MI' THEN srl.wCommRate + srl.wDrinkRate ELSE 0 END) * 10000,
		0, 0, 0, 0, 0, 'N', 'N'
	FROM #sRateList srl
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = srl.wCompNo
	INNER JOIN dbo.mRollCombo mrc
		ON 
			mrc.wLocationGrp = mc.wLocationGrp
	WHERE 
		mrc.wShowType IN ('', 'E')
		AND 
			((mc.wLocationGrp NOT IN ('kor01', 'aust01') 
			AND srl.wChipCode = mrc.wChipCode
			AND srl.wCurrCode = mrc.wCurrCode
			AND srl.wPlayType = mrc.wPlayType)
			OR mc.wLocationGrp IN ('kor01', 'aust01'))
	GROUP BY
		srl.wCompNo, 
		srl.wCageCodeIn, 
		srl.wAgentCodeIn,
		mrc.wChipCode, 
		mrc.wPlayType, 	
		mrc.wCurrCode

	-- 因為即出, 所以A數 月結佣金 (上面已將5積分轉為佣金), 必須扣 20 (即 205-20 = 185)
	-- OP#13556 更改馬尼拉地區即出設定 (之前只有 PHP), 馬尼拉地區即出佣金率跟月結佣金一樣 (包括卡卡灣)
	DECLARE @sDeductComm		INT = 20;
	UPDATE sdsics SET		
		sdsics.wCommRate_C = sdsics.wCommRate_C - CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') OR sdsics.wCommRate_C = 0 THEN 0 ELSE @sDeductComm END, 
		sdsics.wCommRate_S = sdsics.wCommRate_S - CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') OR sdsics.wCommRate_S = 0 THEN 0 ELSE @sDeductComm END, 
		sdsics.wCommRate_I = sdsics.wCommRate_I - CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') OR sdsics.wCommRate_I = 0 THEN 0 ELSE @sDeductComm END, 
		sdsics.wCommRate_CI = sdsics.wCommRate_CI - CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') OR sdsics.wCommRate_CI = 0 THEN 0 ELSE @sDeductComm END,
		sdsics.wCommRate_MI = sdsics.wCommRate_MI - CASE WHEN mc.wLocationGrp IN ('philip01', 'philip02') OR sdsics.wCommRate_MI = 0 THEN 0 ELSE @sDeductComm END
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = sdsics.wCompNo
	WHERE sdsics.wLevel = 1

	-- 如果A數設定係扣減後大過公司預設, 就用返公司預設
	;WITH cteCompDef AS (
		SELECT 
			sdsics.wLevel, sdsics.wCompNo, sdsics.wCageCodeIn, sdsics.wAgentCodeIn, sdsics.wChipCode, sdsics.wPlayType,
			sdsics.wCurrCode, sdsics.wCommRate_C, sdsics.wCommRate_S, sdsics.wCommRate_I, sdsics.wCommRate_CI,
			sdsics.wCommRate_MI, sdsics.wDrinkRate_C, sdsics.wDrinkRate_S, sdsics.wDrinkRate_I, sdsics.wDrinkRate_CI,
			sdsics.wDrinkRate_MI, sdsics.wHaveMthInstant, sdsics.wHavePoint 
		FROM #sDefSettleInstantCommSet sdsics
		WHERE sdsics.wLevel = 0
	)
	UPDATE sdsics SET		
		sdsics.wCommRate_C = CASE WHEN sdsics.wCommRate_C > ccd.wCommRate_C THEN ccd.wCommRate_C ELSE sdsics.wCommRate_C END,
		sdsics.wCommRate_S = CASE WHEN sdsics.wCommRate_S > ccd.wCommRate_S THEN ccd.wCommRate_S ELSE sdsics.wCommRate_S END, 
		sdsics.wCommRate_I = CASE WHEN sdsics.wCommRate_I > ccd.wCommRate_I THEN ccd.wCommRate_I ELSE sdsics.wCommRate_I END, 
		sdsics.wCommRate_CI = CASE WHEN sdsics.wCommRate_CI > ccd.wCommRate_CI THEN ccd.wCommRate_CI ELSE sdsics.wCommRate_CI END,
		sdsics.wCommRate_MI = CASE WHEN sdsics.wCommRate_MI > ccd.wCommRate_MI THEN ccd.wCommRate_MI ELSE sdsics.wCommRate_MI END
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN cteCompDef ccd
		ON ccd.wCompNo = sdsics.wCompNo
		AND ccd.wCageCodeIn = sdsics.wCageCodeIn
		AND ccd.wCurrCode = sdsics.wCurrCode
		AND ccd.wCurrCode = sdsics.wCurrCode
		AND ccd.wPlayType = sdsics.wPlayType
	WHERE 
		sdsics.wLevel = 1

	-- 拎最大level既Setting, 99 = 個人, 0 = 公司預訂, 1 = A數佣金設定表, 2 - 98 = 連下線設定 
	;WITH cteMaxLevel AS (
		SELECT 
			MAX(sdsics.wLevel) AS wLevel,
			sdsics.wCompNo,
			sdsics.wCageCodeIn,
			sdsics.wChipCode,
			sdsics.wCurrCode,
			sdsics.wPlayType
		FROM #sDefSettleInstantCommSet sdsics
		GROUP BY
			sdsics.wCompNo,
			sdsics.wCageCodeIn,
			sdsics.wChipCode,
			sdsics.wCurrCode,
			sdsics.wPlayType
	)
	INSERT INTO #sSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 
		sdsics.wLevel, sdsics.wCompNo, sdsics.wCageCodeIn, sdsics.wAgentCodeIn, sdsics.wChipCode, sdsics.wPlayType,
		sdsics.wCurrCode, sdsics.wCommRate_C, sdsics.wCommRate_S, sdsics.wCommRate_I, sdsics.wCommRate_CI,
		sdsics.wCommRate_MI, sdsics.wDrinkRate_C, sdsics.wDrinkRate_S, sdsics.wDrinkRate_I, sdsics.wDrinkRate_CI,
		sdsics.wDrinkRate_MI, sdsics.wHaveMthInstant, sdsics.wHavePoint 
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN cteMaxLevel cml
		ON cml.wCompNo = sdsics.wCompNo
		AND cml.wCageCodeIn = sdsics.wCageCodeIn
		AND cml.wChipCode = sdsics.wChipCode
		AND cml.wCurrCode = sdsics.wCurrCode
		AND cml.wPlayType = sdsics.wPlayType
		AND cml.wLevel = sdsics.wLevel


	-- Check Agent Comm Rate
	-- SELECT * FROM #sSettleInstantCommSet

	--------------------------------------------------------------------------------------
	-- Get 好E投 B Play List (舊Flow, up to ShowType E, BE 出現為止)
	INSERT INTO #sEasyBetBPlayLst ( RowID, wCompNo, wRefNo, wSessionID, wCommRate, wSettleCommission )		
	SELECT
		DISTINCT 
		bps.RowID, bps.wCompNo, bps.wRefNo, ett.wSessionID, bps.wCommRate*100, bps.wSettleCommission
	FROM eBPlayTranSettle bps
	INNER JOIN dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = bps.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd
		ON ebptd.wBPlayTranRID = ebpt.RowID
		AND ebptd.wSeqNo = 1
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wBPlayRefNo = bps.wRefNo
	INNER JOIN dbo.eTelebetTran ett
		ON ettd.wTelebetTranRid = ett.RowID
	Where bps.wRollTranYearMth = @sYear + @sMonth
		And isnull(bps.wSettleInstantTranNo,'') =''
		AND bps.wType = 'MTHCOMM_EB'
		AND (ebpt.wAgentCodeIn = @pAgentCodeIn)
		And (@pSettleType = 'MI' OR isnull(ebptd.wCapitalType,'') In ('C','CM'))

	INSERT INTO #sRollList 
		( wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wSettleCurrCode, wCardCode, 
		wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )
	SELECT 
		ert.wCompNo, ebpts.wBPlayAgentCodeIn, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ebpts.wSettleCurrCode, ert.wCardCode, 
		SUM(isnull(ertr.wRollRatio,0)), lc.wDrinkGrp, sebbpl.wCommRate,	sebbpl.wSettleCommission, ert.wShowType, ert.wPlayType, MAX(ertd.wFxRateChip)
	FROM #sEasyBetBPlayLst sebbpl
	INNER JOIN dbo.eBPlayTranSettle ebpts
		ON ebpts.RowID = sebbpl.RowID
	INNER JOIN dbo.eRollTran ert
		ON ert.wTelbSessionID = sebbpl.wSessionID
		AND ert.wCompNo = sebbpl.wCompNo
	INNER JOIN dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertr 
		ON ertd.RowID = ertr.wReferRID
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo= ert.wCompNo
	Where 
		((ISNULL(ert.wShowType,'') IN ('B') And sebbpl.wSettleCommission<>0) Or ISNULL(ert.wShowType,'')='BX')
		AND (@pSettleType = 'MI' OR ertr.wRollTypeCode IN ('C', 'MI'))
	GROUP BY
		ert.wCompNo, ebpts.wBPlayAgentCodeIn, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ebpts.wSettleCurrCode, ert.wCardCode, 
		lc.wDrinkGrp, sebbpl.wCommRate,	sebbpl.wSettleCommission, ert.wShowType, ert.wPlayType
	Having sum(isnull(ertr.wRollRatio,0)) <>0


	-- Get 好E投 B Play List (新Flow)
	;WITH cteEasyBetNewFlowLst AS (
	SELECT e.wCompNo, e.wCageCodeIn, e.wSessionID, e.wYearMth, e.wAgentCodeIn, e.wSettleCurrCode, e.wCommRate, e.wSettleCommission
	FROM eTelebetTranSettle e
	WHERE 
		e.wAgentCodeIn = @pAgentCodeIn
		AND e.wYearMth = @sYear + @sMonth
		AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
		AND ISNULL(e.wSettleInstantTranNo, '') = ''
		AND (@pSettleType = 'MI' OR e.wRollTypeCode IN ('C', 'MI'))
		AND e.wRollingAmt <> 0
	)
	INSERT INTO #sRollList 
		( wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wSettleCurrCode, wCardCode, 
		wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )
	SELECT 
		ert.wCompNo, ceb.wAgentCodeIn, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
		SUM(isnull(ertr.wRollRatio,0)), lc.wDrinkGrp, ceb.wCommRate *10000, ceb.wSettleCommission, ert.wShowType, ert.wPlayType, MAX(ertd.wFxRateChip)
	FROM cteEasyBetNewFlowLst ceb
	INNER JOIN dbo.eRollTran ert
		ON ert.wTelbSessionID = ceb.wSessionID
		AND ert.wCompNo = ceb.wCompNo
		AND ert.wCageCodeIn = ceb.wCageCodeIn
		AND ert.wAgentCodeIn = ceb.wAgentCodeIn
	INNER JOIN dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertr 
		ON ertd.RowID = ertr.wReferRID
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo= ert.wCompNo
	Where 
		(ISNULL(ert.wShowType,'') = 'BE' And ceb.wSettleCommission<>0)
		AND (@pSettleType = 'MI' OR ertr.wRollTypeCode IN ('C', 'MI'))
		AND ertr.wRollRatio <> 0
		AND ertd.wYear + ertd.wMonth = @pYearMth
	GROUP BY
		ert.wCompNo, ceb.wAgentCodeIn, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
		lc.wDrinkGrp, ceb.wCommRate, ceb.wSettleCommission, ert.wShowType, ert.wPlayType

	-- A Play Only
	;WITH cteRolling AS (
		Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,'') as wTableType,
			t.wChipCode,
			t.wCurrCode as wCurr,
			rd.wSettleCurrCode,
			t.wCardCode,
			sum(isnull(rr.wRollRatio,0)) as wRoll, 0 AS wDrinkGrp,
			0 as wCommRate, 0 as wComm, t.wShowType, isnull(t.wPlayType,'') AS wPlayType,
			max(rd.wFxRateChip) AS wFxRateChip
		From dbo.eRollTranDtl rd with (nolock)
		inner join #sLocCompList c on c.wCompNo= rd.wCompNo
		Left Join dbo.eRollTran t with (nolock) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
		Left Join dbo.eRollTranDtlRatio rr with (nolock) on rr.wReferRID = rd.RowID		
		Where rd.wYear = @sYear And rd.wMonth = @sMonth
				And t.wAgentCodeIn = @pAgentCodeIn
				And (@pSettleType = 'MI' OR rr.wRollTypeCode In ('C', 'MI'))
				-- 不包括海外 團 轉碼數
				And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)
				AND ISNULL(t.wShowType,'') in ('', 'E')  -- A Play only
				and rd.wCompNo in (Select wCompNo from #sLocCompList)
		Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''), t.wCurrCode, rd.wSettleCurrCode,
				t.wCardCode, t.wChipCode, t.wPlayType, t.wShowType
			Having sum(isnull(rr.wRollRatio,0)) <>0
	),
	cteSettleTran AS (
		Select 
			wAgentCodeIn 
		FROM dbo.eSettleTran WITH (NOLOCK)
		WHERE wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M'
	)
	Insert into #sRollList (wCompNo, wAgentCodeIn, wRollTypeCode , wTableType , wChipCode, wCurr, wSettleCurrCode, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wFxRateChip)
	Select rd.wCompNo, rd.wAgentCodeIn, rd.wRollTypeCode, rd.wTableType, rd.wChipCode, rd.wCurr, rd.wSettleCurrCode,
			rd.wCardCode, rd.wRoll, rd.wDrinkGrp, rd.wCommRate, rd.wComm, rd.wShowType, wPlayType, rd.wFxRateChip
	From cteRolling rd 
	Left JOIN cteSettleTran st WITH (NOLOCK) ON st.wAgentCodein = rd.wAgentCodeIn
	Where st.wAgentCodeIn is NULL -- Test skip Month End Checking


	INSERT INTO #sBPlaySet
			( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType )
	SELECT 
		mbps.wCompNo,
		mbps.wAgentRatio,
		mbps.wCommRate,
		mbps.wCustType,
		mbps.wChipCode,
		mbps.wCurrCode,
		mbps.wPlayType
	FROM dbo.mBPlaySet mbps
	WHERE mbps.wCompNo = 51
	AND mbps.wExpireDate IS NULL
	AND mbps.wCapitalType = 'I'

	-- B Play / BX 偷食
	;With cteBPlayComm as (
		Select bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn as wAgentCodeIn, 'C' as wRollTypeCode,
			isnull(rt.wTableType,'') as wTableType,
			isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, ebpt.wSourceCurrCode AS wSettleCurrCode, rd.wFxRateChip,
			(ISNULL(sbps.wCommRate, bps.wCommRate)/100) as wCommRate, sum(isnull(bps.wSettleCommission,0)) as wComm, lc.wDrinkGrp,
			isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, isnull(rt.wCardCode,'') as wCardCode,
			rt.wTranNo
		From dbo.eBPlayTranSettle bps
			inner join dbo.eRollTranDtlBPlay rbp on rbp.wBPlayTranRefNo = bps.wRefNo
			inner join dbo.eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID
			INNER JOIN dbo.eBPlayTran ebpt ON ebpt.wRefNo = bps.wRefNo
			INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wAgentCodeIn = bpd.wAgentCodeIn AND ebpta.wBPlayTranRID = bpd.wBPlayTranRID
			inner join dbo.eRollTranDtl rd on rd.wTranNo = rbp.wTranNo
			inner join dbo.eRollTran rt on rt.wTranNo = rd.wTranNo
			inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo AND lc.wCageCodeIn = bpd.wCageCodeIn
			Left Join dbo.mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
			LEFT JOIN #sEasyBetBPlayLst sebbpl ON sebbpl.wRefNo = bps.wRefNo
			LEFT JOIN #sBPlaySet sbps 
				ON sbps.wChipCode = bpd.wChipCode 
				AND sbps.wCompNo = bpd.wCompNo 
				AND sbps.wCurrCode = ebpt.wCurrCode
				AND sbps.wPlayType = bpd.wPlayType
				AND sbps.wCustType = bpd.wCustType
				AND sbps.wAgentRatio = ebpta.wRatio
		Where bps.wRollTranYearMth = @sYear + @sMonth
			And isnull(bps.wSettleInstantTranNo,'') =''
			AND bps.wType='MTHCOMM'
			And ((ISNULL(rt.wShowType,'') IN ('B') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
			And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
			And (@pSettleType = 'MI' OR isnull(bpd.wCapitalType,'') In ('C','CM'))
			AND sebbpl.wRefNo IS NULL
		Group by bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn, ISNULL(rt.wTableType,''),
			rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, ebpt.wSourceCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp,
			isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
			rt.wTranNo, sbps.wCommRate
	)
	Insert into #sRollList (wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wPlayType, wChipCode, wCurr, wSettleCurrCode, wCardCode, wRolling, wDrinkGrp,
							wCommRate, wComm, wShowType, wFxRateChip)

	Select bpc.wCompNo, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wSettleCurrCode, bpc.wCardCode,
		SUM(isnull(ertr.wRollRatio,0)) AS wRollingRollTranDtl,
		bpc.wDrinkGrp,
		(case when bpc.wShowType IN ('B') then bpc.wCommRate*10000 else 0 end) as wCommRate,
		0 as wComm,
		bpc.wShowType,
		max(ertd.wFxRateChip) as wFxRateChip
	from cteBPlayComm bpc
	inner join
		eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
	INNER JOIN
		dbo.eRollTranDtl ertd ON bpc.wTranNo = ertd.wTranNo
	INNER JOIN
		dbo.eRollTranDtlRatio ertr ON ertd.RowID = ertr.wReferRID
	where
		(@pSettleType = 'MI' OR ertr.wRollTypeCode in ('C', 'MI'))
		AND ertr.wRollRatio != 0
	GROUP BY bpc.wCompNo, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wSettleCurrCode, bpc.wCardCode, bpc.wDrinkGrp,
				bpc.wCommRate, bpc.wComm, bpc.wShowType


	update r set wDrinkGrp=c.wDrinkGrp
	from #sRollList r
	inner join #sLocCompList c on c.wCompNo=r.wCompNo

	;WITH cteMinCage AS (
		SELECT 
			mc.wCompNo,
			MIN(mc.wCageCodeIn) AS wCageCodeIn 
		FROM dbo.mCage mc
		GROUP BY
			mc.wCompNo
	)
	DELETE ssics
	FROM #sSettleInstantCommSet ssics
	LEFT JOIN cteMinCage cmc
		ON cmc.wCageCodeIn = ssics.wCageCodeIn
		AND cmc.wCompNo = ssics.wCompNo
	WHERE cmc.wCageCodeIn IS NULL


	--select * from #sRollList
	/********************/
	-----------------------------------
	delete from #sLocCompList where wCageCodeIn NOT in (Select wCageCodeIn from #sRollList where wRolling<>0)

	set @sRtnStatus ='OK'
	;with cteMthEnd as (
		Select
			wShowType,
			wCompNo, wAgentCodeIn, wCurr as wCurrCode, wSettleCurrCode, wChipCode, wPlayType,
			sum((case when wRollTypeCode='C' then wRolling * wFxRateChip else 0 end)) as wC_Roll,
			sum((case when wRollTypeCode='CI' then wRolling * wFxRateChip else 0 end)) as wCI_Roll,
			sum((case when wRollTypeCode='MI' then wRolling * wFxRateChip else 0 end)) as wMI_Roll,
			sum((case when wRollTypeCode='I' then wRolling * wFxRateChip else 0 end)) as wI_Roll,
			sum((case when wRollTypeCode='S' then wRolling * wFxRateChip else 0 end)) as wS_Roll,
			max(wCommRate) as wCommRate
		from
			#sRollList
		group by
			wCompNo, wAgentCodeIn, wCurr, wSettleCurrCode, wChipCode, wPlayType, wShowType
	),
	cteRollCommList as (
		Select
			e.wCompNo,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wSettleCurrCode,
			e.wChipCode,
			e.wPlayType,
			e.wC_Roll as wC_Roll,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then e.wCommRate else ssics.wCommRate_C end), 0) as wCommRate_C,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then 0 else ssics.wDrinkRate_C end), 0) as wDrinkRate_C,
			e.wCI_Roll as wCI_Roll,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then e.wCommRate else ssics.wCommRate_CI end), 0) as wCommRate_CI,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then 0 else ssics.wDrinkRate_CI end), 0) as wDrinkRate_CI,
			e.wMI_Roll as wMI_Roll,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then e.wCommRate else ssics.wCommRate_MI end), 0) as wCommRate_MI,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then 0 else ssics.wDrinkRate_MI end), 0) as wDrinkRate_MI,
			e.wI_Roll as wI_Roll,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then e.wCommRate else ssics.wCommRate_I end), 0) as wCommRate_I,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then 0 else ssics.wDrinkRate_I end), 0) as wDrinkRate_I,
			e.wS_Roll as wS_Roll,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then e.wCommRate else ssics.wCommRate_S end), 0) as wCommRate_S,
			isnull((case when e.wShowType IN ('B', 'BX', 'BE') then 0 else ssics.wDrinkRate_S end), 0) as wDrinkRate_S,
			(case when isnull(e.wShowType,'')='' then 'A' else e.wShowType end) as wShowType_Display,
			ssics.wHaveMthInstant,
			ssics.wHavePoint
		FROM cteMthEnd e
		LEFT JOIN #sSettleInstantCommSet ssics
			ON ssics.wCompNo = e.wCompNo
			AND ssics.wChipCode = e.wChipCode
			AND ssics.wCurrCode = e.wCurrCode
			AND ssics.wPlayType = e.wPlayType
	),
	cteRollCommByPlayA_B as (
		Select
			e.wCompNo,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wSettleCurrCode,
			e.wChipCode,
			e.wPlayType,
			sum(wC_Roll) as wC_Roll,
			max(isnull(e.wCommRate_C, 0)) as wCommRate_C,
			max(ISNULL(e.wDrinkRate_C,0)) as wDrinkRate_C,
			sum(wCI_Roll) as wCI_Roll,
			max(isnull(e.wCommRate_CI, 0)) as wCommRate_CI,
			max(ISNULL(e.wDrinkRate_CI,0)) as wDrinkRate_CI,
			sum(wMI_Roll) as wMI_Roll,
			max(isnull(wCommRate_MI, 0)) as wCommRate_MI,
			max(isnull(wDrinkRate_MI,0)) as wDrinkRate_MI,
			sum(wI_Roll) as wI_Roll,
			max(isnull(wCommRate_I, 0)) as wCommRate_I,
			max(isnull(wDrinkRate_I,0)) as wDrinkRate_I,
			sum(wS_Roll) as wS_Roll,
			max(isnull(wCommRate_S, 0)) as wCommRate_S,
			max(isnull(wDrinkRate_S,0)) as wDrinkRate_S,
			e.wShowType_Display,
			MAX(e.wHaveMthInstant) AS wHaveMthInstant,
			MAX(e.wHavePoint) AS wHavePoint
		from
			cteRollCommList e
		group by
			e.wCompNo,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wSettleCurrCode,
			e.wChipCode,
			e.wPlayType,
			e.wShowType_Display
	)
	insert into #sResult (
				wYearMth, 
				wCompCName,
				wCompNo, 
				wAgentCodeIn, 
				wCurrCode,
				wSettleCurrCode,
				w_TotalRoll,
				wC_Roll,
				wCommRate_C,
				wDrinkRate_C,
				wCI_Roll,
				wCommRate_CI,
				wDrinkRate_CI,
				wMI_Roll,
				wCommRate_MI,
				wDrinkRate_MI,
				wI_Roll,
				wCommRate_I,
				wDrinkRate_I,
				wS_Roll,
				wCommRate_S,
				wDrinkRate_S,
				wRtnStatus, 
				wRtnSettleTran,
				wCurDateTime, 
				wMinRolling,
				wGlobalPointFxRateToLocal,
				wLocationGrp,
				wShowType_Display, 
				wChipCode , 
				wPlayType, 
				wPlayTypeDesc,
				wHaveMthInstant,
				wHavePoint,
				wSortSeq)
	Select
		@pYearMth as wYearMth, 
		c.wCName as wCompCName, 
		c.wCompNo,
		e.wAgentCodeIn, 
		e.wCurrCode,
		e.wSettleCurrCode,
		CASE WHEN @pSettleType = 'I' THEN (e.wC_Roll+e.wMI_Roll) ELSE (e.wC_Roll + e.wCI_Roll + e.wMI_Roll + e.wI_Roll + e.wS_Roll) END as w_TotalRoll,
		e.wC_Roll,
		e.wCommRate_C,
		e.wDrinkRate_C,
		e.wCI_Roll,
		e.wCommRate_CI,
		e.wDrinkRate_CI,
		e.wMI_Roll,
		e.wCommRate_MI,
		e.wDrinkRate_MI,
		e.wI_Roll,
		e.wCommRate_I,
		e.wDrinkRate_I,
		e.wS_Roll,
		e.wCommRate_S,
		e.wDrinkRate_S,
		'OK' as wRtnStatus, 
		cast(@sProcessType as nvarchar(100)) as wRtnSettleTran,
		@sCurDateTime as wCurDateTime, 
		@sMinRolling as wMinRolling,
		@sGlobalPointFxRate,
		c.wLocationGrp,
		e.wShowType_Display,
		e.wChipCode,
		e.wPlayType,
		(case when wPlayType ='LIVE' then N'現場' when wPlayType='TEL' then N'電話' else '' end),
		e.wHaveMthInstant,
		e.wHavePoint,
		c.wSortSeq
	from
		#sLocCompList c
	left join
		cteRollCommByPlayA_B e on c.wCompNo=e.wCompNo	
	Where
		c.wStatus ='A'
		and ((@pSettleType = 'I' AND (e.wC_Roll<>0 or e.wMI_Roll<>0)) 
			OR (@pSettleType = 'MI' AND (e.wC_Roll<>0 or e.wCI_Roll<>0 or e.wMI_Roll<>0 or e.wI_Roll<>0 or e.wS_Roll<>0)))
	Order by
		e.wCompNo, e.wCurrCode, c.wDrinkGrp, c.wSortSeq


	-- Save log at eSettleInstantLog for reference
	IF (@pSettleType = 'MI')
	BEGIN
		SET @sCommRateXML = (
			SELECT
				wChipCode,			
				wCommRate_C, 
				wCommRate_S, 
				wCommRate_I, 
				wCommRate_CI, 
				wCommRate_MI, 
				wDrinkRate_C, 
				wDrinkRate_S, 
				wDrinkRate_I, 
				wDrinkRate_CI, 
				wDrinkRate_MI
				wCompNo, 
				wCurrCode,
				wPlayType, 
				wShowType_Display
			FROM
				#sResult
			FOR XML RAW('CommSet'), ROOT('CommSetLst')
		);
	END
	ELSE IF (@pSettleType = 'I')
	BEGIN
		SET @sCommRateXML = (
			SELECT
				wChipCode,			
				wCommRate_C,  
				wCommRate_MI,
				wCompNo, 
				wCurrCode,
				wPlayType, 
				wShowType_Display
			FROM
				#sResult
			FOR XML RAW('CommSet'), ROOT('CommSetLst')
		);
	END

	SELECT TOP 1 @sHavePoint = ISNULL(wHavePoint,'N')
	FROM #sResult

	--Generate GUID to chase whole transcation from preview to execute
	SET @sGuid = dbo.fnGetGuid(@pCompNo,'INS')

	SET @sLogXML = (
		SELECT
			@pCompNo AS wCompNo, 
			ISNULL(@pCageCodeIn,'') AS wCageCodeIn, 
			'GetSettleInstantRollingV3' AS wPage, 
			@pDate AS wDate, 
			@sCurDateTime AS wCurDateTime, 
			@pShift AS wShift, 
			@pYearMth AS wYearMth, 
			@pAgentCodeIn AS wAgentCodeIn, 
			@pLineGrp AS wLineGrp, 
			'' AS wShowType, 
			'' AS wCreateRec,
			'V' AS wMode, 
			'' AS wSettleTranNo, 
			@pUpdBy AS wUpdBy, 
			'' AS wDeductExpOpt, 
			'' AS wInstantCardCodeIn,
			@pLocationGrp AS wLocationGrp,
			@sGlobalPointFxRate AS wGlobalPointFxRate,
			0 AS wCustomerRid,
			'' AS wRemark,
			1 AS wCounter,
			'' AS wCurrLst,
			CAST(@sCommRateXML AS NVARCHAR(MAX)) AS wCommLst,
			'' AS wTransferCentreDataSet,
			@pSettleType AS wSettleType,
			@sHavePoint AS wHavePoint,
			@sGuid AS wGuid
		FOR XML RAW('Record'), ROOT('DataSet')
	);

	EXEC [spa].[SetSettleInstantLog] @sLogXML, 'I', 0, '',@sErrCode,@sErrMsg

	-- Return Final Records
	Select
		wYearMth, 
		wCompCName,
		wCompNo, 
		wAgentCodeIn, 
		wCurrCode,
		wSettleCurrCode,
		w_TotalRoll,
		wC_Roll,
		wCommRate_C,
		wDrinkRate_C,
		wCI_Roll,
		wCommRate_CI,
		wDrinkRate_CI,
		wMI_Roll,
		wCommRate_MI,
		wDrinkRate_MI,
		wI_Roll,
		wCommRate_I,
		wDrinkRate_I,
		wS_Roll,
		wCommRate_S,
		wDrinkRate_S,
		wRtnStatus, 
		wRtnSettleTran,
		wCurDateTime, 
		wMinRolling,
		wGlobalPointFxRateToLocal,
		wLocationGrp,
		wShowType_Display, 
		wChipCode , 
		wPlayType, 
		ISNULL(wHaveMthInstant,'N') AS wHaveMthInstant,
		ISNULL(wHavePoint,'N') AS wHavePoint,
		wSortSeq,
		@sGuid AS wGuid
	From
		#sResult
	Order by
		wAgentCodeIn, wSortSeq, wShowType_Display, wPlayType, wChipCode, wCurrCode


	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult
	IF OBJECT_ID('tempdb..#sEasyBetBPlayLst') IS NOT NULL
		DROP TABLE #sEasyBetBPlayLst
	IF OBJECT_ID('tempdb..#sCurrListTmp') IS NOT NULL
		DROP TABLE #sCurrListTmp
	IF OBJECT_ID('tempdb..#sDefSettleInstantCommSet') IS NOT NULL
		DROP TABLE #sDefSettleInstantCommSet
	IF OBJECT_ID('tempdb..#sSettleInstantCommSet') IS NOT NULL
		DROP TABLE #sSettleInstantCommSet
	IF OBJECT_ID('tempdb..#sTmpRateList') IS NOT NULL
		DROP TABLE #sTmpRateList
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sBPlaySet') IS NOT NULL
		DROP TABLE #sBPlaySet

END
SET ANSI_NULLS ON
GO
