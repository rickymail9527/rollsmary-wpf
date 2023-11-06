SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantRollingV2]
(

	/*
		-- First Time Load default Setting
		Select * from mAGent where wAgentcode_old like '%zu1919%'	and wType
		-- Get Current Outstanding Rolling (A and B) with basic setting
		exec spq.GetSettleInstantRollingV2 33,'2016-09-06', 1, '201609', '9000010227', '', 1000000000, 'philip01', 'I'
		exec test.GetSettleInstantRollingV2 33,'2016-09-06', 1, '201510', '1000011099', '', 1000000000, 'philip01', 'I'
		exec spq.GetSettleInstantRollingV2 10,'2015-10-02', 1, '201510', '1000011099', '', 1000000000, '', 'I'
		exec spq.GetSettleInstantRollingV2 10,'2015-10-02', 1, '201510', '1000010180', '', 1000000000, '', 'MI'
		exec spq.GetSettleInstantRollingV2 10,'2015-10-02', 1, '201510', '1000010180', '', 1000000000, '', 'I'
		exec spq.GetSettleInstantRollingV2 51,'2016-10-02', 1, '201610', '5000011799', '', 1000000000, '', 'I'


		OP#1324 全球B數偷食A數佣之即出率8392		
		@sUseSettleItemSetCommRate <--- On / Off
		
		select * from  #sCommRateInstantList
		SP Step:
		1. 用[spq].[GetCommRate_Instant] get A數佣金設定 -20 (除PHP外)
		2. A數佣金率大過即出佣金率, 就用即出佣金率, 如果有個別設定的話, 用個別設定 (馬尼拉 skip this rule)		

		OP#13556 更改馬尼拉地區即出設定 (之前只有 PHP)	
		2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾
		2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
	/*
		-- [get 馬尼拉, 卡卡灣 system setting]
			-- select * from dbo.fnGetCommRateInstantManila() 
		-- [get all comp system & defaul & Agent個別 setting, exclude 馬尼拉, 卡卡灣, 越南]
			-- select * FROM dbo.fnGetCommRateInstantV2('2100043168', '201711', 'I') s
		-- [get 月結Commission Setting]
			-- EXEC [spq].[GetCommRate_Instant] 0, '', '201711', '2100043168', '2100043168', '', 'N', 'Y', 'Y'
		-- [get 馬尼拉, 卡卡灣, 越南 system setting & Agent 個別 Setting, *個別setting will overwrite system setting]
			-- select * FROM dbo.fnGetCommRateInstantSpecial('2100043168', '201711') fgcris		
	*/
	@pCompNo int,
 	@pDate datetime,
	@pShift char(1),
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pUpdBy bigint,
	@pLocationGrp varchar(15) = '',
	@pSettleType varchar(2)	='I'				-- I 即出 MI 月結即出 佣金不同

	/**
	**/
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

	DECLARE @sCompNoMain int, @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn VARCHAR(14)
	declare @sEliteMember nvarchar(15)
	declare @sExpCard1 varchar(14),@sExpCard2 varchar(14),@sBFExpCard varchar(14)
	declare @sExpCard1Code nvarchar(20), @sExpCard2Code nvarchar(20), @sBFExpCardCode nvarchar(20)
	declare @sExpCard1CName nvarchar(100),@sExpCard2CName nvarchar(100),@sBFExpCardCName nvarchar(100)
	declare @sInstantCardCodeInBPlay varchar(14)
	----
	declare @sInstCard nvarchar(18), @sInstCardCode nvarchar(20), @sInstCardCName nvarchar(100)
	declare @sRtnStatus nvarchar(MAX), @sYear varchar(4), @sMonth varchar(2)

	declare @sCurrCode nvarchar(5)
	declare @sIsOversea varchar(1)

	declare @sLocationGrpSet varchar(100), @sIsMergeLocGrpMthEndChk varchar(5), @sLocationGrpSet_Roll varchar(100)
	declare @sSettleType varchar(2)
	declare @sGlobalPointFxRate numeric(12,6)
	declare @sTestMode varchar(1), @sUseSettleItemSetCommRate VARCHAR(1)
	Select @sLocationGrpSet=wOptType from dbo.mSettleInstantSet where wType='LocationRollGrp'
	set @sIsMergeLocGrpMthEndChk='Y'


	-- Get Currency Code and Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	Select @sCurrCode =wCurrCode from dbo.mCompany where wCompNo= @pCompNo

	if @@SERVERNAME = 'V2-DB01'
		set @sTestMode='Y'
	else
		set @sTestMode='N'
	/*
	--for dbml
	DECLARE @sReturnRowID TABLE (
		wConfirm					int not null,
		wCompNoMain					int not null,
		wYearMth					varchar(6) not null,
		wCompCName					nvarchar(30) not null,
		wAgentCode					nvarchar(18) not null,
		wAgentCName					nvarchar(30) not null,
		wCompNo						int not null,
		wCageCodeIn					VARCHAR(14),
		wCageCName					NVARCHAR(30),
		wAgentCodeIn				varchar(14) not null,
		wCurrCode					varchar(3) not null,
		wSettleCurrCode				varchar(3) not null,
		w_TotalRoll					numeric(18,4)	NOT NULL,
		wC_Roll						numeric(18,4)	NOT NULL,
		wMI_Roll					numeric(18,4)	NOT NULL,
		wCommRate					numeric(18,4)	NOT NULL,
		wDrinkRate					numeric(18,4)	NOT NULL,
		wInstCardCodeIn				varchar(14) not null,
		wInstCardCode				nvarchar(20) not null,
 		wInstCardCName				nvarchar(100) not null,
		wExpCard1CodeIn				varchar(14) not null,
		wExpCard1Code				nvarchar(20) not null,
		wExpCard1CName				nvarchar(100) not null,
		wExpCard2CodeIn				varchar(14) not null,
		wExpCard2Code				nvarchar(20) not null,
		wExpCard2CName				nvarchar(100) not null,
		wBFExpCardCodeIn			varchar(14) not null,
		wBFExpCardCode				nvarchar(20) not null,
		wBFExpCardCName				nvarchar(100) not null,
		wRtnStatus					nvarchar(100) not null,
		wRtnSettleTran				nvarchar(100) not null,
		wCurDateTime				datetime2(7) not null,
		wMinRolling					numeric(18,4)	NOT NULL,
		wLastCompShiftYearMth		varchar(6) not null,
		wGlobalPointFxRateToLocal 	numeric(12,6)	NOT NULL,
		wLocationGrp				varchar(15) NOT NULL,
		wCommRate_MI				numeric(12,6)	NOT NULL,
		wInstantCardCodeInBPlay		varchar(14) not null,
		wShowType_Display			varchar(10),
		wLocationGrpLst				varchar(100),
		wChipCode					varchar(10)not null,
		wPlayType					varchar(10) not null,
		wPlayTypeDesc				nvarchar(20) not null,
		wRefNo						VARCHAR(15) not null,
		wIsEnableCommRate			char(1) not null,		
		wIsEnableDrinkRate			char(1) not null
    )
	SELECT * FROM @sReturnRowID; RETURN
	--*/
	---------------------------------------------------------------------------------------

	SET @sSettleType = @pSettleType
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	SELECT @sDefaultMainCageCodeIn = mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'
	SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END)
	set @sRtnStatus=''
	set @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);	-- if oversea, Rolling and expense need not filter the yearMth

	------------------------------------------------------------------------------------------------
	Create table #sCardList
	(
		wType varchar(15),
		wAgentCodeIn varchar(14)
	);	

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
		wCompNoMain					INT,
		wYearMth					NVARCHAR(6),
		wConfirm					INT,
		wCompCName					NVARCHAR(30),
		wAgentCode					NVARCHAR(18),
	    wAgentCName					NVARCHAR(30),
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wCageCName					NVARCHAR(30),
		wAgentCodeIn				VARCHAR(14),
		wCurrCode					VARCHAR(3),
		wSettleCurrCode				VARCHAR(3),
		w_TotalRoll					NUMERIC(18,4),
		wC_Roll						NUMERIC(18,4),
		wMI_Roll					NUMERIC(18,4),
		wCommRate					NUMERIC(18,6),
		wDrinkRate					NUMERIC(18,6),
		wInstCardCodeIn				VARCHAR(14),
		wInstCardCode				NVARCHAR(20),
		wInstCardCName				NVARCHAR(100),
		wExpCard1CodeIn				VARCHAR(14),
		wExpCard1Code				NVARCHAR(20),
		wExpCard1CName				NVARCHAR(100),
		wExpCard2CodeIn				VARCHAR(14),
		wExpCard2Code				NVARCHAR(20),
		wExpCard2CName				NVARCHAR(100),
		wBFExpCardCodeIn			VARCHAR(14),
		wBFExpCardCode				NVARCHAR(20),
		wBFExpCardCName				NVARCHAR(100),
		wRtnStatus					NVARCHAR(100),
		wRtnSettleTran				NVARCHAR(100),
		wCurDateTime				DATETIME,
		wMinRolling					NUMERIC(18,4),
		wLastCompShiftYearMth		NVARCHAR(6),
		wGlobalPointFxRateToLocal	NUMERIC(12,6),
		wLocationGrp				NVARCHAR(15),
		wCommRate_MI				NUMERIC(12,6),
		wLocationGrpLst				VARCHAR(100),
		wInstantCardCodeInBPlay		VARCHAR(14) default (''),
		wShowType_Display			varchar(10),
		wChipCode					VARCHAR(10),
		wPlayType					VARCHAR(10),
		wPlayTypeDesc				NVARCHAR(20),
		wRefNo						VARCHAR(15),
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

	Create table #sRollList
    (
        wCompNo int,
        wAgentCodeIn varchar(14),
        wRollTypeCode nvarchar(10),
		wTableType nvarchar(10),
		wRefNo	VARCHAR(15),
		wChipCode nvarchar(10),
        wCurr varchar(3),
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

	CREATE TABLE #sRateList
    (
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		--wPlayType varchar(5) NULL,
		--wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0
    );

	CREATE TABLE #sTmpRateList
    (
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wRollTypeCode varchar(10) NULL,
		--wPlayType varchar(5) NULL,
		--wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wStatus VARCHAR(1)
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
		wPlayType		VARCHAR(10),
		wCapitalType	VARCHAR(15),
		wIsOverWrite	CHAR(1)
	)

	CREATE TABLE #sDefAPlayDeductSetting (
		wLocationGrp		VARCHAR(15),
		wDeductComm			INT
	)

	------------------------------------------------------------------------------------------------
	declare @sLineGrp nvarchar(10)
	declare @sAgentCodeIn VARCHAR(14), @sCustCodeIn varchar(14)
	declare @sMinRolling NUMERIC(18,4)
	declare @sCurYearMth nvarchar(6)
	declare @sHasLastMthEnd int
	declare @sProcessType nvarchar(20)
	declare @sLastCompShiftYearMth nvarchar(6)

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
	------------------------------------------------------------------------------------------------

	-- To Find out the YearMth base on Date Shift of all Company
	SET @sLastCompShiftYearMth = '-1' -- 海外即出 need not check the last YearMth Period
	if (@sIsOversea = 'N') begin	-- no need to run when 海外即出 (Y)
		Select @sLastCompShiftYearMth= Max(sp.wYear+sp.wMonth)
			from dbo.eCompShift e
				inner join #sLocCompList lc on lc.wCompNo= e.wCompNo
				inner join mSettlePeriod sp on sp.wCompNo= e.wCompNo And e.wDate between sp.wStartDate and sp.wEndDate
			Where wComplete =0
		Set @sLastCompShiftYearMth =isnull(@sLastCompShiftYearMth,'')
	end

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
		goto ErrorHandle
	end
	else if (@pYearMth <@sCurYearMth)
		set @sProcessType ='EARLY PAID'				-- 即出上月, 又未月結
	else
		set @sProcessType ='CURRENT INSTANT PAID'	-- 本月即出
	-------------------------------------------------------------------------------------------------
	-- Get Agent Info
	Select @sLineGrp=wLineGrp, @sEliteMember=wEliteMember from dbo.mAgent where wAgentCodeIn=@pAgentCodeIn and wType='AGENT'

	-------------------------------------------------------------------------------------------------
	--- Get Card Info
	-- Default Min. Rolling
	Select @sMinRolling = 0;
	if (@sIsOversea = 'N') begin	-- no need to run when 海外即出 (Y)
		Select @sMinRolling = (case when isnull(@sEliteMember,'')<>'' then 10000 else cast(wValue as NUMERIC(18,4)) end)
		from dbo.mSettleInstantSet where wCompNo=0 and wType='MIN_ROLL' and wItemCode='SYS'
	END

	-- Expense Card 1
	insert into #sCardList (wType, wAgentCodeIn)
		Select 'EXP_CARD1', wValue from dbo.mSettleInstantSet where wCompNo=0 and wType='EXP_CARD1' and wItemCode='SYS'

	-- Expense Card 2
	insert into #sCardList (wType, wAgentCodeIn)
		Select 'EXP_CARD2', wValue from dbo.mSettleInstantSet where wCompNo=0 and wType='EXP_CARD2' and wItemCode='SYS'

	-- Expense Card 2 with Customer RID (Table eChipTran)
	insert into #sCardList (wType, wAgentCodeIn)
		Select 'EXP_CUST2', wOptValue from dbo.mSettleInstantSet where wCompNo=0 and wType='EXP_CARD2' and wItemCode='SYS'

	-- BF Expense Card
	insert into #sCardList (wType, wAgentCodeIn)
		Select 'BFEXP_CARD', wValue from dbo.mSettleInstantSet where wCompNo=0 and wType='BFEXP_CARD' and wItemCode='SYS'

	-- BF Expense Card with Customer RID (Table eChipTran)
	insert into #sCardList (wType, wAgentCodeIn)
		Select 'BFEXP_CUST', wOptValue from dbo.mSettleInstantSet where wCompNo=0 and wType='BFEXP_CARD' and wItemCode='SYS'

	-- Set For System Default Value
	insert into #sCardList (wType, wAgentCodeIn)
		Select 'INST_CARD', wValue from dbo.mSettleInstantSet where wCompNo=0 and wType='INST_CARD' and wItemCode='SYS'

	-- Set For System Default Value with Customer RID (Table eChipTran)
	insert into #sCardList (wType, wAgentCodeIn)
		Select 'INST_CUST', wOptValue from dbo.mSettleInstantSet where wCompNo=0 and wType='INST_CARD' and wItemCode='SYS'

	-- Set For Line Default Value
	Select Top 1 @sAgentCodeIn=wValue from  mSettleInstantSet m where wCompNo=0 and
				wType='INST_CARD' and wItemCode='D' and CHARINDEX(@sLineGrp, m.wOption ,1)>0

	-- Set For Line Default Value with special condition such as Korea Line
	Select Top 1 @sAgentCodeIn=wValue,@sCustCodeIn =wOptValue from  mSettleInstantSet m where wCompNo=0 and
		wType='INST_CARD' and wItemCode='I' and CHARINDEX(@sLineGrp, m.wOption ,1)>0 and
		m.wLvlAgentCodeIn In (
								Select wLvlAgentCodeIn from dbo.mAgentLevel where wAgentCodeIn=@pAgentCodeIn
								and wEffectYearMth <= @pYearMth and (wExpireYearMth='' or wExpireYearMth>=  @pYearMth))
		and isnull(m.wOptType,'')=''

	-- Set For Line Default Value with special condition such as Korea Line (2016-02-19: 分開不同地區, 用不同即出咭)
	Select Top 1 @sAgentCodeIn=wValue,@sCustCodeIn =wOptValue from  mSettleInstantSet m where wCompNo=0 and
		wType='INST_CARD' and wItemCode='I' and CHARINDEX(@sLineGrp, m.wOption ,1)>0 and
		m.wLvlAgentCodeIn In (
								Select wLvlAgentCodeIn from dbo.mAgentLevel where wAgentCodeIn=@pAgentCodeIn
								and wEffectYearMth <= @pYearMth and (wExpireYearMth='' or wExpireYearMth>=  @pYearMth))
		and isnull(m.wOptType,'')<>''
		and (m.wOptType like '%'+@pLocationGrp+'%')

	-- Set For System Default Value (B佣咭) - Commission Only and Rolling Tran is followed by
	insert into #sCardList (wType, wAgentCodeIn)
	Select 'BPLAY_CARD', wValue from dbo.mSettleInstantSet where wCompNo=0 and wType='BPLAY_CARD' and wItemCode='SYS'


	select @sInstantCardCodeInBPlay=wAgentCodeIn from #sCardList where wType ='BPLAY_CARD'
	----
	if isnull(@sAgentCodeIn,'')<>''
		update #sCardList set wAgentCodeIn =@sAgentCodeIn  where wType='INST_CARD'
	----
	if isnull(@sCustCodeIn,'')<>''
		update #sCardList set wAgentCodeIn =@sCustCodeIn  where wType='INST_CUST'
	----
	Select @sExpCard1 =wAgentCodeIn from #sCardList where wType='EXP_CARD1'
	Select @sExpCard2 =wAgentCodeIn from #sCardList where wType='EXP_CARD2'
	Select @sBFExpCard=wAgentCodeIn from #sCardList where wType='BFEXP_CARD'
	Select @sInstCard =wAgentCodeIn from #sCardList where wType='INST_CARD'
	----
	Select @sExpCard1Code=wAgentCode, @sExpCard1CName =wCName from dbo.mAgent where wAgentCodeIn =@sExpCard1
	Select @sExpCard2Code=wAgentCode, @sExpCard2CName =wCName from dbo.mAgent where wAgentCodeIn =@sExpCard2
	Select @sBFExpCardCode=wAgentCode, @sBFExpCardCName =wCName from dbo.mAgent where wAgentCodeIn =@sBFExpCard
	----
	Select @sInstCardCode=wAgentCode, @sInstCardCName =wCName FROM dbo.mAgent Where wAgentCodeIn =@sInstCard and wType ='AGENT'
	-------------------------------------

	-- Get Currency Code and Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	Select @sCurrCode =wCurrCode from dbo.mCompany where wCompNo= @pCompNo

	-------------------------------------
	insert into #sCurrListTmp
	EXEC dbo.spqGetCurrList 'HKD', @sCurrCode, @pYearMth, ''

	Select Top 1 @sGlobalPointFxRate=wFxRate from #sCurrListTmp
	SET @sGlobalPointFxRate = ISNULL(@sGlobalPointFxRate, 1)
	------------------------------------------------------------------------------------------------------------------------------------------

	Declare @sCurDateTime datetime2, @sYearMth as nvarchar(6)
	Declare @sSettleYearMth varchar(6)
	---
	SET @sCurDateTime =SYSDATETIME()
	---
	Select @sYear= wYear , @sMonth=wMonth
	FROM dbo.mSettlePeriod
	Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And @sCurDateTime between wStartDateTime and wEndDateTime

	-- Adjust Actual transaction by YearMth
	Select Top 1 @sSettleYearMth=wYear+wMonth from dbo.mSettlePeriod where wCompNo=@pCompNo And @pDate between wStartDate and wEndDate

	if ISNULL(@sSettleYearMth,'')=''
	begin
		set @sRtnStatus ='Missing Settle Period Record for transaction Date: ' +convert(varchar(10), @pDate, 105) + ', CompNo=' + cast(@pCompNo as varchar)
		goto ErrorHandle
	end
	else if @sSettleYearMth<>@pYearMth
	begin
		Select Top 1 @pDate=wEndDate from dbo.mSettlePeriod where wCompNo=@pCompNo And wYear+wMonth =@pYearMth
		set @pShift =3
	end

	-----------------------------------------
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);
	SET @sYearMth = @pYearMth	
	--------------------------------------------------------------------------------------
	
	-- 拎即出佣金設定 (公司設定)
	INSERT INTO #sDefSettleInstantCommSet
			( wLevel, wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wPlayType, wCurrCode, wCommRate_C, wCommRate_S,
				wCommRate_I, wCommRate_CI, wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI,
				wDrinkRate_MI, wHaveMthInstant, wHavePoint )
	SELECT 0, sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
			   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
	from dbo.eSettleInstantCommSet sics
	where 
		sics.wSettleType = 'I'
		AND sics.wStatus = 'O'
		AND sics.wType = 'D'
		AND sics.wAgentCodeIn = ''
		AND sics.wLineGrp = ''

	;WITH cteCompLineSet AS (
		SELECT sics.wCompNo, sics.wCageCodeIn, sics.wAgentCodeIn, sics.wChipCode, sics.wPlayType, sics.wCurrCode, sics.wCommRate_C, sics.wCommRate_S, sics.wCommRate_I, sics.wCommRate_CI, sics.wCommRate_MI,
				   sics.wDrinkRate_C, sics.wDrinkRate_S, sics.wDrinkRate_I, sics.wDrinkRate_CI, sics.wDrinkRate_MI, sics.wHaveMthInstant, sics.wHavePoint
		from dbo.eSettleInstantCommSet sics
		where 
			sics.wSettleType = 'I'
			AND sics.wStatus = 'O'
			AND sics.wType = 'D'
			AND sics.wAgentCodeIn = ''
			AND sics.wLineGrp = @sLineGrp
	)
	UPDATE sdsics
	SET
		sdsics.wCommRate_C = ccls.wCommRate_C,
		sdsics.wCommRate_S = ccls.wCommRate_S,
		sdsics.wCommRate_I = ccls.wCommRate_I,
		sdsics.wCommRate_CI = ccls.wCommRate_CI,
		sdsics.wCommRate_MI = ccls.wCommRate_MI,
		sdsics.wDrinkRate_C = ccls.wDrinkRate_C,
		sdsics.wDrinkRate_S = ccls.wDrinkRate_S,
		sdsics.wDrinkRate_I = ccls.wDrinkRate_I,
		sdsics.wDrinkRate_CI = ccls.wDrinkRate_CI,
		sdsics.wDrinkRate_MI = ccls.wDrinkRate_MI
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN cteCompLineSet ccls
		ON ccls.wCompNo = sdsics.wCompNo
		AND ccls.wCageCodeIn = sdsics.wCageCodeIn
		AND ccls.wChipCode = sdsics.wChipCode
		AND ccls.wCurrCode = sdsics.wCurrCode
		AND ccls.wPlayType = sdsics.wPlayType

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
		sics.wSettleType = 'I'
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
		sics.wSettleType = 'I'
		AND sics.wStatus = 'O'
		AND sics.wType = 'I'
		AND sics.wAgentCodeIn = @pAgentCodeIn


	-----------------------------------------
	/* 當使用月結佣金設定, Get 月結佣金率 (eg. BX)  */
	
	-- Get 月結佣金率 from eSettleItemSet Table (temp List)
	INSERT INTO #sTmpRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wStatus )
	EXEC [spq].[GetCommRate_Instant] 0, '', @pYearMth, @pAgentCodeIn, @pAgentCodeIn, '', 'Y', 'Y'
	
	-- 越南用IOU佣, update IOU佣金率update去另外4種
	-- 2018-09-03 OP#21671, 越南又改 ... 唔用IOU, 用返A數扣20 !!! 
	--;WITH cteCommRate_IOU AS (
	--	SELECT srl.*
	--	FROM #sTmpRateList srl 
	--	INNER JOIN dbo.mCompany mc
	--		ON mc.wCompNo = srl.wCompNo
	--	WHERE 
	--		mc.wLocationGrp = 'viet01'
	--		AND srl.wRollTypeCode = 'I'
	--)	
	--UPDATE srl 
	--SET 
	--	srl.wCommRate = cri.wCommRate,
	--	srl.wDrinkRate = cri.wDrinkRate,
	--	srl.wStatus = cri.wStatus
	--FROM #sTmpRateList srl
	--INNER JOIN cteCommRate_IOU cri
	--	ON cri.wCompNo = srl.wCompNo
	--	AND cri.wCageCodeIn = srl.wCageCodeIn
	--	AND cri.wPlayType = srl.wPlayType
	--	AND cri.wChipCode = srl.wChipCode
	--	AND cri.wCurrCode = srl.wCurrCode
	--	AND cri.wAgentCodeIn = srl.wAgentCodeIn
	--	AND cri.wLvlAgentCodeIn = srl.wLvlAgentCodeIn
	--WHERE 
	--	srl.wRollTypeCode <> 'I'

	-- Clear Setting when status = 'O', 令可以自動拎返公司Setting
	DELETE #sTmpRateList WHERE wStatus = 'O'

	-- insert into RateList base on @pLocationGrp (只 insert 相關 CompNo 的月結佣金率) (eg. wCommRate 200, wDrinkRate 5)
	-- 2017-11-16 OP#14310 馬尼拉地區即出不用給食津部分
	INSERT INTO #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate )
	SELECT strl.wCompNo, strl.wCageCodeIn, strl.wRollTypeCode, strl.wCurrCode,
			strl.wAgentCodeIn, strl.wLvlAgentCodeIn, strl.wCommRate, CASE WHEN slcl.wLocationGrp IN ('philip01', 'philip02') THEN 0 ELSE strl.wDrinkRate END AS wDrinkRate
	FROM #sTmpRateList strl
	INNER JOIN #sLocCompList slcl
		ON slcl.wCompNo = strl.wCompNo
		AND slcl.wCageCodeIn = strl.wCageCodeIn

	-- 正常A數如果唔比積分, 要比gei wCommRate = 月結 CommRate + 月結 DrinkRate (205 = 200 + 5) [5積分轉為佣金]
	;WITH cteRollCombo AS (
		SELECT 
			DISTINCT
			mrc.wLocationGrp, 
			mrc.wChipCode, 
			mrc.wPlayType, 	
			mrc.wCurrCode
		FROM dbo.mRollCombo mrc
		WHERE 
			mrc.wShowType IN ('', 'E', 'BX')
	)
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
	INNER JOIN cteRollCombo mrc
		ON mrc.wLocationGrp = mc.wLocationGrp
	WHERE 
		((mc.wLocationGrp NOT IN ('kor01', 'aust01') 
		--AND srl.wChipCode = mrc.wChipCode
		AND srl.wCurrCode = mrc.wCurrCode
		--AND srl.wPlayType = mrc.wPlayType
		)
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
	-- OP#20118 澳洲更改扣15
	-- 2018-07-11 因越南用IOU佣, 所以唔洗扣
	-- 2018-09-03 OP#21671, 越南又改 ... 唔用IOU, 用返A數扣20 !!! 
	DECLARE @sDeductComm		INT = 20;

	INSERT INTO #sDefAPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'aust01', 15
	--INSERT INTO #sDefAPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'philip01', 0 -- 已合併到philip02
	INSERT INTO #sDefAPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'philip02', 0
	--INSERT INTO #sDefAPlayDeductSetting ( wLocationGrp, wDeductComm )	SELECT 'viet01', 0


	UPDATE sdsics SET		
		sdsics.wCommRate_C = sdsics.wCommRate_C - CASE WHEN sdsics.wCommRate_C = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END, 
		sdsics.wCommRate_S = sdsics.wCommRate_S - CASE WHEN sdsics.wCommRate_S = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END, 
		sdsics.wCommRate_I = sdsics.wCommRate_I - CASE WHEN sdsics.wCommRate_I = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END, 
		sdsics.wCommRate_CI = sdsics.wCommRate_CI - CASE WHEN sdsics.wCommRate_CI = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END,
		sdsics.wCommRate_MI = sdsics.wCommRate_MI - CASE WHEN sdsics.wCommRate_MI = 0 THEN 0 ELSE ISNULL(sdapds.wDeductComm, @sDeductComm) END
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = sdsics.wCompNo
	LEFT JOIN #sDefAPlayDeductSetting sdapds
		ON sdapds.wLocationGrp = mc.wLocationGrp
	WHERE sdsics.wLevel = 1


	-- 如果A數設定係扣減後大過公司預設, 就用返公司預設 (A數設定未確定的話, 會唔拎, 用返公司預設)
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
		sdsics.wCommRate_C = CASE WHEN  (sdsics.wCommRate_C > ccd.wCommRate_C	AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_C ELSE sdsics.wCommRate_C END,
		sdsics.wCommRate_S = CASE WHEN  (sdsics.wCommRate_S > ccd.wCommRate_S	AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_S ELSE sdsics.wCommRate_S END, 
		sdsics.wCommRate_I = CASE WHEN  (sdsics.wCommRate_I > ccd.wCommRate_I	AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_I ELSE sdsics.wCommRate_I END, 
		sdsics.wCommRate_CI = CASE WHEN (sdsics.wCommRate_CI > ccd.wCommRate_CI AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_CI ELSE sdsics.wCommRate_CI END,
		sdsics.wCommRate_MI = CASE WHEN (sdsics.wCommRate_MI > ccd.wCommRate_MI AND mc.wLocationGrp <> 'philip02') THEN ccd.wCommRate_MI ELSE sdsics.wCommRate_MI END
	FROM #sDefSettleInstantCommSet sdsics
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = sdsics.wCompNo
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
	SELECT DISTINCT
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
	--- Get Currency FxRate (default Setting & Period Setting)
	declare @sDefaultCurr varchar(3)
	Set @sDefaultCurr = isnull((Select top 1 wCurrCode from dbo.mCompany Where wCompNo=@sDefaultMainCompNo), '')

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
		And isnull(ebptd.wCapitalType,'') In ('C','CM')	

	INSERT INTO #sRollList
			( wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wRefNo, wChipCode, wCurr, wSettleCurrCode, wCardCode,
				wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )		
	SELECT 
		ert.wCompNo, ebpts.wBPlayAgentCodeIn, ertr.wRollTypeCode, ert.wTableType, '', ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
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
		AND ertr.wRollTypeCode IN ('C', 'MI')
	GROUP BY
		ert.wCompNo, ebpts.wBPlayAgentCodeIn, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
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
		AND e.wRollTypeCode IN ('C', 'MI')
		AND e.wRollingAmt <> 0
	)
	INSERT INTO #sRollList
			( wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wRefNo, wChipCode, wCurr, wSettleCurrCode, wCardCode,
				wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )		
	SELECT 
		ert.wCompNo, ceb.wAgentCodeIn, ertr.wRollTypeCode, ert.wTableType, '', ert.wChipCode, ert.wCurrCode, ertd.wSettleCurrCode, ert.wCardCode, 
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
		AND ertr.wRollTypeCode IN ('C', 'MI')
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
				And rr.wRollTypeCode In ('C', 'MI')
				-- 不包括海外 團 轉碼數
				And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)
				AND ISNULL(t.wShowType,'') in ('', 'E')  -- A Play only
				and rd.wCompNo in (Select wCompNo from #sLocCompList)
		Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''),  t.wCurrCode, rd.wSettleCurrCode,
				t.wCardCode, t.wChipCode, t.wPlayType, t.wShowType
			Having sum(isnull(rr.wRollRatio,0)) <>0
	),
	cteSettleTran AS (
		Select 
			wAgentCodeIn 
		FROM dbo.eSettleTran WITH (NOLOCK)
		WHERE wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M'
	)
	Insert into #sRollList ( wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wRefNo, wChipCode, wCurr, wSettleCurrCode, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wFxRateChip )		
	Select rd.wCompNo, rd.wAgentCodeIn, rd.wRollTypeCode, rd.wTableType, '', rd.wChipCode, rd.wCurr, rd.wSettleCurrCode,
			rd.wCardCode, rd.wRoll, rd.wDrinkGrp, rd.wCommRate, rd.wComm, rd.wShowType, wPlayType, rd.wFxRateChip
	From cteRolling rd 
	Left JOIN cteSettleTran st WITH (NOLOCK) ON st.wAgentCodein = rd.wAgentCodeIn
	Where st.wAgentCodeIn is NULL -- Test skip Month End Checking

	-- OP#17764
	/*
		澳洲 aust01						: 非全佔扣15
		柬埔寨 camb01					: 非全佔扣20
		韓國 kor01						: 非全佔扣20
		澳門 mac01						: 非全佔扣20
		馬尼拉 philip01, philip02		: 唔扣
		X越南 viet01						: 直接用IOU佣 ***
		越南 viet01 (2018-09-03)			: 非全佔扣20 (OP#21671)
	
	*/

	-- 2018-09-03 因OP#21671 ... 唔用了
	--INSERT INTO #sBPlaySet ( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType, wCapitalType, wIsOverWrite )		
	--SELECT 
	--	mbps.wCompNo,
	--	mbps.wAgentRatio,
	--	mbps.wCommRate,
	--	mbps.wCustType,
	--	mbps.wChipCode,
	--	mbps.wCurrCode,
	--	mbps.wPlayType,
	--	'' AS wCapitalType,
	--	'Y' AS wIsOverWrite
	--FROM dbo.mBPlaySet mbps
	--INNER JOIN dbo.mCompany mc
	--	ON mc.wCompNo = mbps.wCompNo
	--WHERE 
	--	mc.wLocationGrp = 'viet01' -- 越南
	--	AND mbps.wExpireDate IS NULL
	--	AND mbps.wCapitalType = 'I'

	INSERT INTO #sBPlaySet ( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType, wCapitalType, wIsOverWrite )		
	SELECT 
		mbps.wCompNo,
		mbps.wAgentRatio,
		-0.20 AS wCommRate,
		mbps.wCustType,
		CASE WHEN mc.wLocationGrp IN ('mac01', 'kor01') THEN '' ELSE mbps.wChipCode END AS wChipCode,
		CASE WHEN mc.wLocationGrp IN ('mac01', 'kor01') THEN '' ELSE mbps.wCurrCode END AS wCurrCode,
		CASE WHEN mc.wLocationGrp IN ('mac01', 'kor01') THEN 'ALL' ELSE mbps.wPlayType END AS wPlayType,
		mbps.wCapitalType,
		'N' AS wIsOverWrite
	FROM dbo.mBPlaySet mbps
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = mbps.wCompNo
	WHERE 
		mc.wLocationGrp IN ('mac01', 'kor01', 'camb01', 'viet01') -- 澳門, 韓國, 柬埔寨
		AND mbps.wExpireDate IS NULL
		AND mbps.wCapitalType IN ('C', 'CM')
		AND mbps.wCommRate > 0
		AND mbps.wYearMth = @pYearMth   --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾

	INSERT INTO #sBPlaySet ( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType, wCapitalType, wIsOverWrite )		
	SELECT 
		mbps.wCompNo,
		mbps.wAgentRatio,
		-0.15 AS wCommRate,
		mbps.wCustType,
		'' AS wChipCode,
		'' AS wCurrCode,
		'ALL' AS wPlayType,
		mbps.wCapitalType,
		'N' AS wIsOverWrite
	FROM dbo.mBPlaySet mbps
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = mbps.wCompNo
	WHERE 
		mc.wLocationGrp = 'aust01' -- 澳洲
		AND mbps.wExpireDate IS NULL
		AND mbps.wCapitalType IN ('C', 'CM')
		AND mbps.wCommRate > 0
		AND mbps.wYearMth = @pYearMth   --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾


	INSERT INTO #sBPlaySet ( wCompNo, wAgentRatio, wCommRate, wCustType, wChipCode, wCurrCode, wPlayType, wCapitalType, wIsOverWrite )		
	SELECT 
		mbps.wCompNo,
		mbps.wAgentRatio,
		0 AS wCommRate,
		mbps.wCustType,
		mbps.wChipCode,
		mbps.wCurrCode,
		mbps.wPlayType,
		mbps.wCapitalType,
		'N' AS wIsOverWrite
	FROM dbo.mBPlaySet mbps
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = mbps.wCompNo
	WHERE 
		mc.wLocationGrp IN ('philip01', 'philip02') -- 澳門, 韓國, 柬埔寨
		AND mbps.wExpireDate IS NULL
		AND mbps.wCapitalType IN ('C', 'CM')
		AND mbps.wCommRate > 0
		AND mbps.wYearMth = @pYearMth   --2020-01-03, OP#35022, mBPlaySet 加wYearMth 過濾
	

	-- B Play / BX 偷食
	;With cteBPlayComm as (
		Select bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn as wAgentCodeIn, 'C' as wRollTypeCode,
			isnull(rt.wTableType,'') as wTableType, bps.wRefNo,
			isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, ebpt.wSourceCurrCode AS wSettleCurrCode, rd.wFxRateChip,			
			CASE WHEN sbps.wIsOverWrite = 'Y' THEN ISNULL(sbps.wCommRate, bps.wCommRate) ELSE bps.wCommRate + ISNULL(sbps.wCommRate, 0) END /100 AS wCommRate, 
			SUM(isnull(bps.wSettleCommission,0)) as wComm, lc.wDrinkGrp,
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
				ON sbps.wCompNo = bpd.wCompNo 
				AND (sbps.wChipCode = bpd.wChipCode OR sbps.wChipCode = '')
				AND (sbps.wCurrCode = ebpt.wCurrCode OR sbps.wCurrCode = '')
				AND (sbps.wPlayType = bpd.wPlayType OR sbps.wPlayType = 'ALL')
				AND sbps.wCustType = bpd.wCustType
				AND sbps.wAgentRatio = ebpta.wRatio
				AND (sbps.wCapitalType = bpd.wCapitalType OR sbps.wCapitalType = '')
		Where bps.wRollTranYearMth = @sYear + @sMonth
			And isnull(bps.wSettleInstantTranNo,'') =''
			AND bps.wType='MTHCOMM'
			And ((ISNULL(rt.wShowType,'') IN ('B') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
			And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
			And isnull(bpd.wCapitalType,'') In ('C','CM')
			AND sebbpl.wRefNo IS NULL
		Group by bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn, ISNULL(rt.wTableType,''), bps.wRefNo,
			rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, ebpt.wSourceCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp,
			isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
			rt.wTranNo, sbps.wCommRate, sbps.wIsOverWrite
	)
	Insert into #sRollList (wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wRefNo, wPlayType, wChipCode, wCurr, wSettleCurrCode, wCardCode, wRolling, wDrinkGrp,	wCommRate, wComm, wShowType, wFxRateChip)
	Select bpc.wCompNo, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wTableType, bpc.wRefNo, wPlayType, wChipCode, bpc.wCurr, bpc.wSettleCurrCode, bpc.wCardCode,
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
		ertr.wRollTypeCode in ('C', 'MI')
		AND ertr.wRollRatio != 0
	GROUP BY bpc.wCompNo, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wTableType, bpc.wRefNo, wPlayType, wChipCode, bpc.wCurr, bpc.wSettleCurrCode, bpc.wCardCode, bpc.wDrinkGrp,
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
			sum((case when wRollTypeCode='MI' then wRolling * wFxRateChip else 0 end)) as wMI_Roll,
			wCommRate,
			wRefNo
		from
			#sRollList
		group by
			wCompNo, wAgentCodeIn, wCurr, wSettleCurrCode, wChipCode, wPlayType, wShowType, wCommRate, wRefNo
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
			isnull((case when e.wShowType IN ('B', 'BE') then e.wCommRate else ssics.wCommRate_C end), 0) as wCommRate,
			wMI_Roll as wMI_Roll,
			isnull((case when e.wShowType IN ('B', 'BE') then e.wCommRate else ssics.wCommRate_MI end), 0) as wCommRate_MI,
			0 as wDrinkRate,
			(case when isnull(e.wShowType,'')='' then 'A' else e.wShowType end) as wShowType_Display,
			e.wRefNo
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
			SUM(e.wC_Roll) as wC_Roll,
			ISNULL(e.wCommRate, 0) as wCommRate,
			SUM(e.wMI_Roll) as wMI_Roll,
			ISNULL(e.wCommRate_MI, 0) as wCommRate_MI,
			MAX(ISNULL(e.wDrinkRate,0)) as wDrinkRate,
			e.wShowType_Display,
			e.wRefNo
		from
			cteRollCommList e
		group by
			e.wCompNo,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wSettleCurrCode,
			e.wChipCode,
			e.wPlayType,
			e.wShowType_Display,
			e.wCommRate,
			e.wCommRate_MI,
			e.wRefNo
	)
	insert into #sResult (wConfirm, wCompNoMain, wYearMth, wCompCName, wAgentCode, wAgentCName,
				wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wCurrCode, wSettleCurrCode,
				w_TotalRoll,
				wC_Roll,
				wMI_Roll,
				wCommRate, wDrinkRate,
				wInstCardCodeIn, wInstCardCode,	wInstCardCName,
				wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName,
				wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
				wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName,
				wRtnStatus, wRtnSettleTran,
				wCurDateTime, wMinRolling,
				wLastCompShiftYearMth,
				wGlobalPointFxRateToLocal,
				wLocationGrp,
				wCommRate_MI,
				wInstantCardCodeInBPlay, wShowType_Display, wChipCode, wPlayType, wPlayTypeDesc, wRefNo, wSortSeq)
	Select
		0 as wConfirm, @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, c.wCName as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
		e.wCompNo, '' AS wCageCodeIn, '' AS wCageCName, e.wAgentCodeIn, e.wCurrCode, e.wSettleCurrCode,
		(e.wC_Roll+e.wMI_Roll) as w_TotalRoll,
		e.wC_Roll,
		e.wMI_Roll,
		isnull(e.wCommRate, 0) as wCommRate, isnull(e.wDrinkRate,0) as wDrinkRate,
		isnull(@sInstCard,'') as wInstCardCodeIn, isnull(@sInstCardCode,'') as wInstCardCode, isnull(@sInstCardCName,'') as wInstCardCName,
		isnull(@sExpCard1,'') as wExpCard1CodeIn, isnull(@sExpCard1Code,'')	as wExpCard1Code, isnull(@sExpCard1CName,'') as wExpCard1CName,
		isnull(@sExpCard2,'') as wExpCard2CodeIn, isnull(@sExpCard2Code,'')	as wExpCard2Code, isnull(@sExpCard2CName,'') as wExpCard2CName,
		isnull(@sBFExpCard,'') as wBFExpCardCodeIn,	isnull(@sBFExpCardCode,'') as wBFExpCardCode, isnull(@sBFExpCardCName,'') as wBFExpCardCName,
		'OK' as wRtnStatus, cast(@sProcessType as nvarchar(100)) as wRtnSettleTran,
		@sCurDateTime as wCurDateTime,  @sMinRolling as wMinRolling,
		@sLastCompShiftYearMth as wLastCompShiftYearMth,
		@sGlobalPointFxRate,
		c.wLocationGrp,
		isnull(e.wCommRate_MI, 0) as wCommRate_MI,
		isnull(@sInstantCardCodeInBPlay,'') as wInstantCardCodeInBPlay,
		e.wShowType_Display,
		e.wChipCode,
		e.wPlayType,
		(case when wPlayType ='LIVE' then N'現場' when wPlayType='TEL' then N'電話' else '' end),
		e.wRefNo,
		c.wSortSeq
	from
		#sLocCompList c
	left join
		cteRollCommByPlayA_B e on c.wCompNo=e.wCompNo
	Left Join
		dbo.mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
	Where
		c.wStatus ='A'
		and (e.wC_Roll<>0 or e.wMI_Roll<>0)
	Order by
		e.wCompNo, e.wCurrCode, m.wSort1, m.wSort2, m.wSort3, c.wDrinkGrp, c.wSortSeq

	--
	set @sLocationGrpSet_Roll=''
	;with cteLocationGrp as(
		Select
			c.wCompNo, c.wCageCodeIn, c.wLocationGrp
		from
			#sResult e
		inner join
			#sLocCompList c on c.wCompNo=e.wCompNo
		group by
			c.wCompNo, c.wCageCodeIn, c.wLocationGrp
	)
	Select @sLocationGrpSet_Roll =COALESCE(@sLocationGrpSet_Roll+ ',', '')+wLocationGrp from cteLocationGrp
	if (@sLocationGrpSet_Roll != '')
		set @sLocationGrpSet_Roll=(case when left(@sLocationGrpSet_Roll,1)=',' then
												right(@sLocationGrpSet_Roll, len(@sLocationGrpSet_Roll)-1)
											else
												@sLocationGrpSet_Roll
											end)

	update e set wLocationGrpLst= @sLocationGrpSet_Roll
	from #sResult e
	goto ResultHandle

ErrorHandle:
	if @sRtnStatus <>'OK'
	begin
		delete from #sResult
		insert into #sResult (wRtnStatus)
			Select @sRtnStatus
	end

ResultHandle:
	-- Return Final Records
	Select
		wConfirm,
		wCompNoMain, wYearMth, wCompCName, wAgentCode, wAgentCName,
		wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wCurrCode,
		wSettleCurrCode,
		w_TotalRoll,
		wC_Roll,
		wMI_Roll,
		wCommRate, wDrinkRate,
		wInstCardCodeIn, wInstCardCode,	wInstCardCName,
		wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName,
		wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
		wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName,
		wRtnStatus, wRtnSettleTran,
		wCurDateTime, wMinRolling,
		wLastCompShiftYearMth,
		wGlobalPointFxRateToLocal,
		wLocationGrp,
		wCommRate_MI,
		wInstantCardCodeInBPlay,
		wLocationGrpLst,
		wShowType_Display,
		wChipCode,
		wPlayType,
		wPlayTypeDesc,
		wRefNo,
		'Y' as wIsEnableCommRate,
		(case when wLocationGrp ='mac01' and isnull(@sEliteMember,'')<>'' then 'Y' else 'N' end) as wIsEnableDrinkRate
	From
		#sResult
	Order by
		wAgentCode, wSortSeq, wShowType_Display, wPlayType, wChipCode, wCurrCode


	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sCardList') IS NOT NULL
		DROP TABLE #sCardList
	IF OBJECT_ID('tempdb..#sCurrListTmp') IS NOT NULL
		DROP TABLE #sCurrListTmp
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sTmpRateList') IS NOT NULL
		DROP TABLE #sTmpRateList
	IF OBJECT_ID('tempdb..#sEasyBetBPlayLst') IS NOT NULL
		DROP TABLE #sEasyBetBPlayLst
	IF OBJECT_ID('tempdb..#sDefSettleInstantCommSet') IS NOT NULL
		DROP TABLE #sDefSettleInstantCommSet
	IF OBJECT_ID('tempdb..#sSettleInstantCommSet') IS NOT NULL
		DROP TABLE #sSettleInstantCommSet
	IF OBJECT_ID('tempdb..#sBPlaySet') IS NOT NULL
		DROP TABLE #sBPlaySet
	IF OBJECT_ID('tempdb..#sDefAPlayDeductSetting') IS NOT NULL
		DROP TABLE #sDefAPlayDeductSetting
END
SET ANSI_NULLS ON



/* Data at mSettleInstantSet

	-- seem No Use, wType: CommRateX, DrinkRate 
	------------------------------------------------
	-- 找欠前消費 (eBFTran), 金額要轉 會1 卡 (eChipTran)
		Select s.wType, s.wDesc, s.wValue as wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName, s.wOptValue as wCustomerRID, c.wCustCName, s.wItemCode, N'找欠前消費, 金額要轉入[會1]卡'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn left join mCustomer c on s.wOptValue = c.RowID And a.wAgentCodeIn = c.wAgentCodeIn
			Where s.wType ='BFEXP_CARD' And s.wItemCode='SYS'
	-- 找消費, 金額要轉 消2 (即出會員消費卡)
		union all
		Select s.wType, s.wDesc, s.wValue as wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName, s.wOptValue as wCustomerRID, c.wCustCName, s.wItemCode, N'找消費, 金額要轉入[消2]卡 (即出會員消費卡)'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn left join mCustomer c on s.wOptValue = c.RowID And a.wAgentCodeIn = c.wAgentCodeIn
			Where s.wType ='EXP_CARD2' And s.wItemCode='SYS'
	-- 找消費, 金額要轉 消1 (月結Paid 用 [SetSettleTranPaid] ?)
		union all
		Select s.wType, s.wDesc, s.wValue as wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName, '-' as wCustomerRID, '-' as wCustCName, s.wItemCode, N'找消費, 金額要轉入[消1]卡 (月結Paid 用 [SetSettleTranPaid] ?)'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn
			Where s.wType ='EXP_CARD1' And s.wItemCode='SYS'
	-- 馬尼拉消費卡 (eChipTran)
		union all
		Select s.wType, s.wDesc, s.wValue as wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName, '-' as wCustomerRID, '-' as wCustCName, s.wItemCode, N'找馬尼拉消費, 金額要轉入[馬消1]卡 (月結Paid 用 [SetSettleTranPaid] ?)'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn  
			Where s.wType ='EXP_CARD_MANILA' And s.wItemCode='SYS'
	-- B佣即出卡 (eRollTran, eChpTran)
		union all
		Select s.wType, s.wDesc, s.wValue as wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName, '-' as wCustomerRID, '-' as wCustCName, s.wItemCode, N'B佣即出卡'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn
			Where  s.wType ='BPLAY_CARD' And s.wItemCode='SYS'
	-- 即差卡 (cutoff move to 即差卡)
		union all
		Select s.wType, s.wDesc, s.wValue as wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName, '-' as wCustomerRID, '-' as wCustCName, s.wItemCode, N'即差卡 (cutoff move to 即差卡)'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn
			Where  s.wType ='DIFF_CARD' And s.wItemCode='SYS'
	---------------------------------
	-- 即出佣金卡
		Select s.wType, s.wDesc, s.wValue as wStore_AgentCodeIn, a.wAgentCode_Display as wStore_AgentCode_Display, a.wCName as wStoreAgentCName, s.wOptValue as wCustomerRID, c.wCustCName, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, au.wAgentCode_Display as wUpAgentCode_Display, au.wCName as wUpAgentCName, s.wItemCode, N'公司設定- 即出佣金卡'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn left join mCustomer c on s.wOptValue = c.RowID And a.wAgentCodeIn = c.wAgentCodeIn
				left join mAgent au on s.wLvlAgentCodeIn = au.wAgentCodeIn
			Where  s.wType ='INST_CARD' AND s.wItemCode = 'SYS'
		union all
		Select s.wType, s.wDesc, s.wValue as wStore_AgentCodeIn, a.wAgentCode_Display as wStore_AgentCode_Display, a.wCName as wStoreAgentCName, s.wOptValue as wCustomerRID, c.wCustCName, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, au.wAgentCode_Display as wUpAgentCode_Display, au.wCName as wUpAgentCName, s.wItemCode, N'個別廳設定- 即出佣金卡'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn left join mCustomer c on s.wOptValue = c.RowID And a.wAgentCodeIn = c.wAgentCodeIn
				left join mAgent au on s.wLvlAgentCodeIn = au.wAgentCodeIn
			Where  s.wType ='INST_CARD' AND s.wItemCode = 'D'
		union all
		Select s.wType, s.wDesc, s.wValue as wStore_AgentCodeIn, a.wAgentCode_Display as wStore_AgentCode_Display, a.wCName as wStoreAgentCName, s.wOptValue as wCustomerRID, c.wCustCName, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, au.wAgentCode_Display as wUpAgentCode_Display, au.wCName as wUpAgentCName, s.wItemCode, N'個別戶口在廳設定- 即出佣金卡'
			From mSettleInstantSet s inner join mAgent a on s.wValue = a.wAgentCodeIn left join mCustomer c on s.wOptValue = c.RowID And a.wAgentCodeIn = c.wAgentCodeIn
				left join mAgent au on s.wLvlAgentCodeIn = au.wAgentCodeIn
			Where  s.wType ='INST_CARD' AND s.wItemCode = 'I'
		Order by wLineGrp, wLvlAgentCodeIn
	---------------------------------
	-- Elite Card 會員, 即出積分期限
		Select s.wType, s.wDesc, s.wValue as wDrinkPeriod, s.wItemCode, N'Elite會員卡, 即出積分期限'
			From mSettleInstantSet s
			Where  s.wType ='DRINKPERIOD' And s.wItemCode='D'
	-- 即出轉碼要超過此Min Rolling數
		Select s.wType, s.wDesc, s.wValue as wDrinkPeriod, s.wItemCode, N'即出轉碼要超過此Min Rolling數'
			From mSettleInstantSet s
			Where  s.wType ='MIN_ROLL' And s.wItemCode='SYS'
	-- 即出佣金 韓國客，Any Use？　
		SELECT *, N'即出佣金 韓國客, Old setting ? Any Use？ mSettleInstantSet also have individual setting for 韓國客' FROM mSysTable WHERE wItemCode = 'SETTLE_INSTANT_SPECIAL_CHECK'
	-- Check if 馬尼拉, 卡卡灣, Get Rate from fnGetCommRateInstantManila
		Select s.wType, s.wDesc, s.wValue as wSettleType_Need, s.wOption as wType_Need, s.wOptType as wLocationGrp , N'Check if 馬尼拉, 卡卡灣, Get Rate from fnGetCommRateInstantManila'
				From mSettleInstantSet s
				Where s.wType ='LocationGrpSet' And s.wItemCode='SYS'
	-- Group 埋Location即出 ?
		Select s.wType, s.wDesc, s.wOptType as wLocationGrp , N'Group 埋Location即出 ?'
				From mSettleInstantSet s
				Where s.wType ='LocationRollGrp' And s.wItemCode='SYS'
	---------------------------------
	-- 會員卡, 即出玩法 (Rolling, CommRate [wOption/10], DrinkRate [wOptValue/10])
		Select s.wType, s.wDesc, s.wValue as wRolling, s.wOption as wCommRate, s.wOptValue as wDrinkRate, s.wItemCode, N'公司設定 (Elite會員卡玩法)' 
			From mSettleInstantSet s  
			Where  s.wType ='CardRate' And s.wItemCode='SYS'	
		union all
		Select s.wType, s.wDesc, s.wValue as wRolling, s.wOption as wCommRate, s.wOptValue as wDrinkRate, s.wItemCode, N'個別廳設定 (會員卡)' 
			From mSettleInstantSet s  
			Where  s.wType ='CardRate' And s.wItemCode='D' And wValue <> ''
	---------------------------------
	-- CommRate (即出Rate - 現金, 月息)	
		Select s.wType, s.wDesc, 0 as wCompNo, convert(numeric(10,2), s.wValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, s.wSettleType, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, '' as wUpAgentCode_Display, '' as wUpAgentCName, s.wItemCode, N'公司設定 (即出)' 
			From mSettleInstantSet s  
			Where  s.wType ='CommRate' AND s.wItemCode = 'SYS' AND s.wSettleType='I'
		union all
		Select s.wType, s.wDesc, s.wCompNo, convert(numeric(10,2), s.wValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, s.wSettleType, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, '' as wUpAgentCode_Display, '' as wUpAgentCName, s.wItemCode, N'個別廳設定 (即出)' 
			From mSettleInstantSet s  
			Where  s.wType ='CommRate' AND s.wItemCode = 'D' AND s.wSettleType='I'	
		union all
		Select s.wType, s.wDesc, s.wCompNo, convert(numeric(10,2), s.wValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, s.wSettleType, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, a.wAgentCode_Display as wUpAgentCode_Display, a.wCName as wUpAgentCName, s.wItemCode, N'個別戶口在廳設定 (即出)' 
			From mSettleInstantSet s inner join mAgent a on s.wLvlAgentCodeIn = a.wAgentCodeIn  
			Where  s.wType ='CommRate' AND s.wItemCode = 'I' AND s.wSettleType='I'
		Order by wCompNo, wLvlAgentCodeIn, wLineGrp
	-- CommRate (即出月結Rate - 現金, 月息)	
		Select s.wType, s.wDesc, 0 as wCompNo, convert(numeric(10,2), s.wValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, s.wSettleType, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, '' as wUpAgentCode_Display, '' as wUpAgentCName, s.wItemCode, N'公司設定 (即出月結)' 
			From mSettleInstantSet s  
			Where  s.wType ='CommRate' AND s.wItemCode = 'SYS' AND s.wSettleType='MI'
		union all
		Select s.wType, s.wDesc, s.wCompNo, convert(numeric(10,2), s.wValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, s.wSettleType, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, '' as wUpAgentCode_Display, '' as wUpAgentCName, s.wItemCode, N'個別廳設定 (即出月結)' 
			From mSettleInstantSet s  
			Where  s.wType ='CommRate' AND s.wItemCode = 'D' AND s.wSettleType='MI'
		union all
		Select s.wType, s.wDesc, s.wCompNo, convert(numeric(10,2), s.wValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, s.wSettleType, s.wOption as wLineGrp, 
				s.wLvlAgentCodeIn as wUpAgentCodeIn, a.wAgentCode_Display as wUpAgentCode_Display, a.wCName as wUpAgentCName, s.wItemCode, N'個別戶口在廳設定 (即出月結)' 
			From mSettleInstantSet s inner join mAgent a on s.wLvlAgentCodeIn = a.wAgentCodeIn  
			Where  s.wType ='CommRate' AND s.wItemCode = 'I' AND s.wSettleType='MI'
		Order by wCompNo, wLvlAgentCodeIn, wLineGrp
	-- CommRate 卡卡灣 (即出Rate - 現金, 月息)	
		Select s.wType, s.wDesc, s.wCompNo, s.wValue as wPlayType, s.wOption as wChipCode, s.wOptType as wCurrCode, convert(numeric(10,2), s.wOptValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, 
				s.wSettleType, s.wLvlAgentCodeIn as wUpAgentCodeIn, '' as wUpAgentCode_Display, '' as wUpAgentCName, s.wItemCode, N'卡卡灣公司設定 (即出)' 
			From mSettleInstantSet s  
			Where  s.wType ='CommRateCaCaYan' AND s.wItemCode = 'SYS' AND s.wSettleType='CG'
		union all
		Select s.wType, s.wDesc, s.wCompNo, s.wValue as wPlayType, SUBSTRING(s.wOption, 0, CHARINDEX(',', s.wOption)) as wChipCode, LTRIM(SUBSTRING(s.wOption, CHARINDEX(',', s.wOption)+1, 10)) as wCurrCode, 
				convert(numeric(10,2), s.wOptValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, 
				s.wSettleType, s.wLvlAgentCodeIn as wUpAgentCodeIn, a.wAgentCode_Display as wUpAgentCode_Display, a.wCName as wUpAgentCName, s.wItemCode, N'卡卡灣個別戶口在廳設定 (即出)' 
			From mSettleInstantSet s inner join mAgent a on s.wLvlAgentCodeIn = a.wAgentCodeIn  
			Where  s.wType ='CommRateCaCaYan' AND s.wItemCode = 'I' AND s.wSettleType='CG'
		Order by wCompNo, wLvlAgentCodeIn, wPlayType, wChipCode, wCurrCode
	-- CommRate 馬尼拉 (即出Rate - 現金, 月息)	
		Select s.wType, s.wDesc, s.wCompNo, s.wValue as wPlayType, s.wOption as wChipCode, s.wOptType as wCurrCode, convert(numeric(10,2), s.wOptValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, 
				s.wSettleType, s.wLvlAgentCodeIn as wUpAgentCodeIn, '' as wUpAgentCode_Display, '' as wUpAgentCName, s.wItemCode, N'馬尼拉公司設定 (即出)' 
			From mSettleInstantSet s  
			Where  s.wType ='CommRateManila' AND s.wItemCode = 'SYS' AND s.wSettleType='MA'
		union all
		Select s.wType, s.wDesc, s.wCompNo, s.wValue as wPlayType, SUBSTRING(s.wOption, 0, CHARINDEX(',', s.wOption)) as wChipCode, LTRIM(SUBSTRING(s.wOption, CHARINDEX(',', s.wOption)+1, 10)) as wCurrCode, 
				convert(numeric(10,2), s.wOptValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, 
				s.wSettleType, s.wLvlAgentCodeIn as wUpAgentCodeIn, a.wAgentCode_Display as wUpAgentCode_Display, a.wCName as wUpAgentCName, s.wItemCode, N'馬尼拉個別戶口在廳設定 (即出)' 
			From mSettleInstantSet s inner join mAgent a on s.wLvlAgentCodeIn = a.wAgentCodeIn  
			Where  s.wType ='CommRateManila' AND s.wItemCode = 'I' AND s.wSettleType='MA'
		Order by wCompNo, wLvlAgentCodeIn, wPlayType, wChipCode, wCurrCode
	-- CommRate 越南 (即出Rate - 現金, 月息)	
		Select s.wType, s.wDesc, s.wCompNo, s.wValue as wPlayType, s.wOption as wChipCode, s.wOptType as wCurrCode, convert(numeric(10,2), s.wOptValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, 
				s.wSettleType, s.wLvlAgentCodeIn as wUpAgentCodeIn, '' as wUpAgentCode_Display, '' as wUpAgentCName, s.wItemCode, N'越南公司設定 (即出)' 
			From mSettleInstantSet s  
			Where  s.wType ='CommRateVietnam' AND s.wItemCode = 'SYS' AND s.wSettleType='VN'
		union all
		Select s.wType, s.wDesc, s.wCompNo, s.wValue as wPlayType, SUBSTRING(s.wOption, 0, CHARINDEX(',', s.wOption)) as wChipCode, LTRIM(SUBSTRING(s.wOption, CHARINDEX(',', s.wOption)+1, 10)) as wCurrCode, 
				convert(numeric(10,2), s.wOptValue)/10 as wCommRate_Cash, convert(numeric(10,2), s.wOtherValue)/10 as wCommRate_MthInt, 
				s.wSettleType, s.wLvlAgentCodeIn as wUpAgentCodeIn, a.wAgentCode_Display as wUpAgentCode_Display, a.wCName as wUpAgentCName, s.wItemCode, N'越南個別戶口在廳設定 (即出)' 
			From mSettleInstantSet s inner join mAgent a on s.wLvlAgentCodeIn = a.wAgentCodeIn  
			Where  s.wType ='CommRateVietnam' AND s.wItemCode = 'I' AND s.wSettleType='VN'
		Order by wCompNo, wLvlAgentCodeIn, wPlayType, wChipCode, wCurrCode

*/
		

GO
