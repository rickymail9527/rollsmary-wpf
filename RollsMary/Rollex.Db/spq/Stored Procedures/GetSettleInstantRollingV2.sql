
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

	declare @sCompNoMain int, @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn VARCHAR(14)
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
	SET @sUseSettleItemSetCommRate = 'Y'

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

	Create table #sTmpCommRateInstantList
	(
		wLocationGrp varchar(15),
		wCompNo int default(0),
		wCageCodeIn VARCHAR(14),
		wCName nvarchar(100),
		wCommRate NUMERIC(18,6),
		wDrinkRate NUMERIC(18,6),
		wCurrCode varchar(10),
		wChipCode varchar(10),
		wPlayType varchar(10),
		wShowType varchar(10),
		wCommRate_MI NUMERIC(12,6)
	);

	Create table #sCommRateInstantList
	(
		wLocationGrp varchar(15),
		wCompNo int default(0),
		wCageCodeIn VARCHAR(14),
		wCName nvarchar(100),
		wCommRate NUMERIC(18,6),
		wDrinkRate NUMERIC(18,6),
		wCurrCode varchar(10),
		wChipCode varchar(10),
		wPlayType varchar(10),
		wShowType varchar(10),
		wCommRate_MI NUMERIC(12,6)
	);

	Create table #sCommRateInstantList_Def
	(
		wLocationGrp varchar(15),
		wCompNo int default(0),
		wCageCodeIn VARCHAR(14),
		wCName nvarchar(100),
		wCommRate NUMERIC(18,6),
		wDrinkRate NUMERIC(18,6),
		wCurrCode varchar(10),
		wChipCode varchar(10),
		wPlayType varchar(10),
		wShowType varchar(10),
		wCommRate_MI NUMERIC(12,6)
	);

	Create table #sCommRateInstantList_BX
	(
		wLocationGrp varchar(15),
		wCompNo int default(0),
		wCageCodeIn VARCHAR(14),
		wCName nvarchar(100),
		wCommRate NUMERIC(18,6),
		wDrinkRate NUMERIC(18,6),
		wCurrCode varchar(10),
		wChipCode varchar(10),
		wPlayType varchar(10),
		wShowType varchar(10),
		wCommRate_MI NUMERIC(12,6)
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
		wSortSeq					INT
	)

	Create table #sFirstRollTranList
	(
		wCompNo int,
		wCageCodeIn VARCHAR(14),
		wAgentCodeIn varchar(14),
		wRolling NUMERIC(18,6)
	);

	Create Table #sCompList_Fill
	(
    	wCompNo int,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0
	);

	Create Table #sRateList_Fill
	(
		RowID int,
		wLocationGrp VARCHAR(10),
		wLocationGrpDesc NVARCHAR(40),
		wSettleType varchar(10),
		wReferRowID bigint,
		wCompNo int,
		wCompCName nvarchar(30),
		wItemCode varchar(15),
		wLineGrpLst varchar(50) default(''),
		wLvlAgentCodeIn varchar(14) default(''),
		wSpecialLine varchar(18) default('') ,
		wSpecialLineName nvarchar(30) default(''),
		wRolling   NUMERIC(22,4) default(0),
		wCommRate  NUMERIC(22,4) default(0),
		wDrinkRate NUMERIC(22,4) default(0),
		wShowSeqNo varchar(10),
		wCompSortSeq int,
		wRtnStatus varchar(20),
		wCommRate_MI  NUMERIC(22,4) default(0),
		wDrinkRate_MI NUMERIC(22,4) default(0)
	);

    Create table #sCurrListTmp
    (
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr nvarchar(10)
    );

	CREATE TABLE #sLocationGrpLst
	(
		wDesc		 NVARCHAR(30),
		wSettleType  VARCHAR(2)	,
		wType		 VARCHAR(15),
		wLocationGrp varchar(15),
		wComboNo	 VARCHAR(5)
	)

	CREATE TABLE #sRateList_Special
	(
		RowID			bigint  IDENTITY(1,1) NOT NULL PRIMARY KEY,
		wLocationGrp	varchar(15),
		wLocationGrpDesc  NVARCHAR(20),
		wPlayType		VARCHAR(10),
		wPlayTypeDesc	NVARCHAR(20),
		wChipCode		varchar(10),
		wCurrCode		varchar(3),
		wCommRate		numeric(18,4) default 0,
		wCommRate_MI	numeric(18,4) default 0
	)

	Create table #sRollList
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14),
        wRollTypeCode nvarchar(10),
		wTableType nvarchar(10),
		wChipCode nvarchar(10),
        wCurr varchar(4),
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
		wPlayType varchar(5) NULL,
		wChipCode varchar(10) NULL,
		wCurrCode varchar(3) NULL,
		wAgentCodeIn varchar(14) NULL,
		wLvlAgentCodeIn varchar(14) NULL,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0
    );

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
		Left Join (Select wCompNo, wCageCodeIn from dbo.mCage Group by wCompNo, wCageCodeIn) as cg on m.wCompNo = cg.wCompNo
	Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp or
					(@sLocationGrpSet like '%'+wLocationGrp+'%' and @sLocationGrpSet like '%'+@pLocationGrp+'%'))
		AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王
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
	SET @sYearMth =@pYearMth
	--------------------------------------------------------------------------------------
	-- Update Custom Commission Rate and Current Drink Rate in Settement Instant Payment
	-- Get Default
	if isnull(@sEliteMember,'')<>''
	begin
		-- Get First Key 第一轉加彩 轉碼數
		Insert into #sFirstRollTranList (wCompNo, wCageCodeIn, wAgentCodeIn, wRolling)
		Select rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, sum(isnull(rr.wRollRatio,0)) as wRolling
		From dbo.eRollTranDtl rd with (nolock)
		inner join #sLocCompList c on c.wCompNo= rd.wCompNo	AND c.wCageCodeIn = rd.wCageCodeIn
		Left Join dbo.eRollTran t with (nolock) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
		Left Join dbo.eRollTranDtlRatio rr with (nolock) on rr.wReferRID = rd.RowID
		Left Join
			(Select wAgentCodeIn from dbo.eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M'
					and wLocationGrp ='mac01') st on st.wAgentCodein = t.wAgentCodeIn

		Where rd.wYear = @sYear And rd.wMonth = @sMonth
				And t.wAgentCodeIn = @pAgentCodeIn
				and st.wAgentCodeIn is null
				And rr.wRollTypeCode In ('C')
				And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)
				AND ISNULL(t.wShowType,'') in ('','BX')
				AND rd.RowID in (Select RowID from (
							select ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn, wCompNo ORDER BY wAgentCodeIn, wCompNo, wRollDateTime) as wKey,
									RowID, wCompNo, wTranNo, wAgentCodeIn, wRolling, wRollDateTime from dbo.eRollTranDtl h
							where wSetType ='KEY' and wSeqNo =1 and wYear +wMonth =@sYearMth
								and wAgentCodein=@pAgentCodeIn
								and (isnull(h.wSettleInstantTranNo ,'')='' or
													(h.wTranNo not in (Select t.wTranNo from dbo.eSettleTranInstant i
																		inner join eRollTranDtl t on t.wSettleInstantTranNo =i.wSettleTranNo
																		where wType='NORMAL' and i.wAgentCodeIn=@pAgentCodeIn )))
							) as s
							where s.wKey =1
							)
				and c.wLocationGrp ='mac01'
		Group by rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn
		Having sum(isnull(rr.wRollRatio,0)) <>0

		update #sFirstRollTranList set wRolling=(wRolling/10000)

		insert into #sRateList_Fill  (RowID, wLocationGrp, wLocationGrpDesc, wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode, wLineGrpLst, wSpecialLine,
								wLvlAgentCodeIn, wSpecialLineName, wRolling, wCommRate, wDrinkRate, wShowSeqNo, wCompSortSeq, wRtnStatus, wCommRate_MI, wDrinkRate_MI)
		exec spq.GetSettleInstantSet 'C','SYS',''

		insert into #sRateList_Fill (RowID, wLocationGrp, wLocationGrpDesc, wSettleType, wReferRowID, wCompNo, wCompCName, wItemCode, wLineGrpLst, wSpecialLine,
								wLvlAgentCodeIn, wSpecialLineName, wRolling, wCommRate, wDrinkRate, wShowSeqNo, wCompSortSeq, wRtnStatus, wCommRate_MI, wDrinkRate_MI)
		exec spq.GetSettleInstantSet 'C','D',''

		insert into #sRateList_Fill (wCompNo, wRolling, wCommRate, wDrinkRate)
		Select m.wCompNo, s.wRolling, wCommRate, wDrinkRate from dbo.mCompany m cross join #sRateList_Fill s
		where m.wStatus='A' and m.wCompNo<>95
			and m.wCompNo not in (Select wCompNo from #sRateList_Fill where wItemCode='D')
			and s.wItemCode='SYS'
		order by m.wCompNo, s.wRolling


		delete from #sRateList_Fill where wItemCode ='SYS'

		insert into #sCompList_Fill (wCompNo, wCommRate, wDrinkRate)
		Select
			m.wCompNo, isnull(ra.wCommRate,0), isnull(ra.wDrinkRate, 0)
		from
			dbo.mCompany m
		left join (Select r.wCompNo, r.wCommRate, wDrinkRate from #sRateList_Fill r
					inner join #sFirstRollTranList e on r.wCompNo=e.wCompNo and r.wRolling=e.wRolling) as ra on ra.wCompNo =m.wCompNo
		where
			m.wStatus='A' and m.wCompNo<>95 order by wSortSeq
	end


	-- 即出設定
	insert into #sCommRateInstantList_Def (wLocationGrp, wCompNo, wCageCodeIn, wCName, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI)
	Select
		wLocationGrp, s.wCompNo, mc.wCageCodeIn, s.wCName, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI
	From dbo.fnGetCommRateInstantManila() s
	LEFT JOIN dbo.mCage mc
		ON mc.wCompNo = s.wCompNo

	union all
	Select
		m.wLocationGrp,
		m.wCompNo,
		mc2.wCageCodeIn,
		m.wCName,
		cast(s.wOptValue as NUMERIC(18,6))/10 as wCommRate,
		0 as wDrinkrate,
		s.wValue as wPlayCode,
		rtrim(ltrim(s.wOption)) as wChipCode,
		rtrim(ltrim(s.wOptType)) as wCurrCode,
		cast(s.wOtherValue as NUMERIC(18,6))/10 as wCommRate_MI
	from
		dbo.mCompany m
	LEFT JOIN dbo.mCage mc2
		ON mc2.wCompNo = m.wCompNo
	cross join
		dbo.mSettleInstantSet s
	where m.wStatus='A' and wLocationGrp='viet01' and
			s.wType='CommRateVietnam' and s.wItemCode='SYS'


	IF (@sUseSettleItemSetCommRate = 'Y')
	BEGIN
		INSERT INTO #sRateList ( wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate )
		EXEC [spq].[GetCommRate_Instant] 0, '', @pYearMth, @pAgentCodeIn, @pAgentCodeIn, '', 'N', 'Y'

		-- Get from 佣金設定
		;WITH cteSettleItem_C AS (
			SELECT
				srl.wCompNo,
				srl.wCageCodeIn,
				srl.wAgentCodeIn,
				(srl.wCommRate + srl.wDrinkRate) * 10000 AS wCommRate,
				srl.wPlayType,
				srl.wChipCode,
				srl.wCurrCode
			FROM #sRateList srl
			WHERE
				srl.wRollTypeCode = 'C'
		),
		cteSettleItem_MI AS(
			SELECT
				srl.wCompNo,
				srl.wCageCodeIn,
				srl.wAgentCodeIn,
				(srl.wCommRate + srl.wDrinkRate) * 10000 AS wCommRate_MI,
				srl.wPlayType,
				srl.wChipCode,
				srl.wCurrCode
			FROM #sRateList srl
			WHERE
				srl.wRollTypeCode = 'MI'
		)
		insert into #sTmpCommRateInstantList (wLocationGrp, wCompNo, wCageCodeIn, wCName, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI)
		SELECT
			mc.wLocationGrp,
			c.wCompNo,
			c.wCageCodeIn,
			mc2.wCName,
			ISNULL(c.wCommRate, 0),
			0 AS wDrinkrate,
			c.wPlayType,
			c.wChipCode,
			c.wCurrCode,
			ISNULL(mi.wCommRate_MI, 0)
		FROM cteSettleItem_C c
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = c.wCompNo
		INNER JOIN dbo.mCage mc2
			ON mc2.wCompNo = c.wCompNo
			AND mc2.wCageCodeIn = c.wCageCodeIn
		LEFT OUTER JOIN cteSettleItem_MI mi
			ON mi.wCompNo = c.wCompNo
			AND mi.wCageCodeIn = c.wCageCodeIn
			AND mi.wPlayType = c.wPlayType
			AND mi.wChipCode = c.wChipCode
			AND mi.wCurrCode = c.wCurrCode

		INSERT into #sCommRateInstantList (wLocationGrp, wCompNo, wCageCodeIn, wCName, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI, wShowType)
		select
			m.wLocationGrp,
			m.wCompNo,
			m.wCageCodeIn,
			m.wCName,
			CASE WHEN ISNULL(c.wShowType, '') IN ('BX', '') then m.wCommRate - 20 ELSE m.wCommRate END,
			(case when isnull(@sEliteMember,'')<>'' then isnull(m.wDrinkRate,0) else 0 end) as wDrinkRate,
			ISNULL(c.wPlayType, '') AS wPlayType,
			c.wChipCode,
			m.wCurrCode,
			CASE WHEN ISNULL(c.wShowType, '') IN ('BX', '') then m.wCommRate_MI - 20 ELSE m.wCommRate_MI END,
			ISNULL(c.wShowType, '') AS wShowType
		from
			#sTmpCommRateInstantList m
		left join
			dbo.mRollCombo c on c.wLocationGrp=m.wLocationGrp AND c.wCurrCode = m.wCurrCode AND c.wChipCode = m.wChipCode AND c.wPlayType = m.wPlayType


		UPDATE s
		SET
			s.wCommRate = CASE WHEN wCommRate > 0 THEN wCommRate ELSE 0 END,
			s.wCommRate_MI = CASE WHEN wCommRate_MI > 0 THEN wCommRate_MI ELSE 0 END
		FROM #sCommRateInstantList s
	END

	------------------------------------------------------------------------------------------------------------------------
	-- Indivdual Setting for Manila and Vietnam
	-------------------------------------------------------------------------------------------------------------------------
	declare @sType varchar(15)
	declare @sLocationGrp varchar(15)
	declare @sLocationGrpDesc nvarchar(60)
	declare @sDesc nvarchar(200)
	declare @sComboNo varchar(200)
	declare @sLvlAgentCodeIn varchar(14)

	select @sDesc=wDesc,
			@sSettleType=wValue,
			@sType=wOption,
			@sLocationGrp=wOptType,
			@sComboNo=wOptValue
	from mSettleInstantSet where wType ='LocationGrpSet'

	insert into #sLocationGrpLst (wDesc, wSettleType, wType, wLocationGrp, wComboNo )
	select a.item , b.item, c.item, d.item, e.item from dbo.fnSplitN(@sDesc,',') as a
		inner join dbo.fnSplit(@sSettleType, ',') as b on a.RowID=b.RowID
		inner join dbo.fnSplit(@sType,  ',')  as c on a.RowID=c.RowID
		inner join dbo.fnSplit(@sLocationGrp,  ',') as d on a.RowID=d.RowID
		inner join dbo.fnSplit(@sComboNo, ',') as e on a.RowID=e.RowID

	set @sType =''
	set @sLocationGrp =''
	set @sLocationGrpDesc =''
	DECLARE grp_cursor CURSOR FOR
		SELECT wType, wLocationGrp, wDesc From #sLocationGrpLst
		union all
		Select 'CommRateVietnam' as wType, 'viet01' as wLocationGrp, N'越南' as wDesc
	OPEN grp_cursor;
	FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc
	WHILE @@FETCH_STATUS = 0
	BEGIN
		-- Check Special Settting
		Select Top 1 @sLvlAgentCodeIn =ltrim(rtrim(wLvlAgentCodeIn)) from  mSettleInstantSet m where wCompNo=0 and
						wType=@sType and wItemCode='I'
						and	m.wLvlAgentCodeIn In (Select wLvlAgentCodeIn from mAgentLevel where wAgentCodeIn=@pAgentCodeIn
													and wEffectYearMth <= @pYearMth and (wExpireYearMth='' or wExpireYearMth>= @pYearMth))

		if @sLvlAgentCodeIn <>''
		begin
			insert into #sRatelist_Special (wLocationGrp, wLocationGrpDesc, wPlayType, wPlayTypeDesc, wChipCode, wCurrCode, wCommRate, wCommRate_MI)
			select @sLocationGrp, @sLocationGrpDesc, wValue as wPlayType,
				(case when wValue='LIVE' then N'現場' else N'電話' end) as wPlayTypeDesc,
				ltrim(rtrim(left(wOption,CHARINDEX(',', wOption ,1)-1))) as wChipCode ,
				ltrim(rtrim(right(wOption,len(wOption)- CHARINDEX(',', wOption ,1)))) as wCurrCode,
					wOptValue/10 as wCommRate,
					wOtherValue/10 as wCommRate_MI
			from
				mSettleInstantSet
			where
				wType =@sType
				and wItemCode ='I'
				and wLvlAgentCodeIn=@sLvlAgentCodeIn

			update r set r.wCommRate =s.wCommRate,
							r.wCommRate_MI =s.wCommRate_MI
			from
				#sCommRateInstantList_Def r
			inner join
				#sRateList_Special s on s.wPlayType =r.wPlayType
						and s.wChipCode =r.wChipCode  and s.wCurrCode =r.wCurrCode
						and s.wLocationGrp =r.wLocationGrp
		end
	 	FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp, @sLocationGrpDesc
	END;
	CLOSE grp_cursor;
	DEALLOCATE grp_cursor;

	-- Assume All is wShowType=''
	update #sCommRateInstantList_Def set wShowType =''

	-- Update 即出設定
	;with cteManilaSet as
	(
		SELECT * From #sCommRateInstantList_Def
	),
	cteMergeSet as (
		select
			s.wCompNo, s.wCName, s.wCommRate, s.wDrinkRate, s.wCommRate_MI, m.wLocationGrp
		from
			dbo.fnGetCommRateInstant(@pAgentCodeIn, @pYearMth, @pSettleType) s
		inner join
			dbo.mCompany m on m.wCompNo=s.wCompNo
		where
			s.wCompNo not in (Select wCompNo from cteManilaSet)
	)
	insert into #sCommRateInstantList_Def (wLocationGrp, wCompNo, wCageCodeIn, wCName, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI, wShowType)
	select
		m.wLocationGrp,
		m.wCompNo,
		mc.wCageCodeIn,
		m.wCName,
		m.wCommRate,
		(case when isnull(@sEliteMember,'')<>'' then isnull(m.wDrinkRate,0) else 0 end) as wDrinkRate,
		c.wPlayType,
		c.wChipCode,
		c.wCurrCode,
		m.wCommRate_MI,
		c.wShowType
	from
		cteMergeSet m
	LEFT JOIN dbo.mCage mc
		ON mc.wCompNo = m.wCompNo
	left join
		dbo.mRollCombo c on c.wLocationGrp=m.wLocationGrp


	IF (@sUseSettleItemSetCommRate <> 'Y')
	BEGIN
		INSERT INTO #sCommRateInstantList ( wLocationGrp, wCompNo, wCageCodeIn, wCName, wCommRate, wDrinkRate, wCurrCode, wChipCode, wPlayType, wShowType, wCommRate_MI )
		SELECT scrild.wLocationGrp, scrild.wCompNo, scrild.wCageCodeIn, scrild.wCName, scrild.wCommRate, scrild.wDrinkRate,
				scrild.wCurrCode, scrild.wChipCode, scrild.wPlayType, scrild.wShowType, scrild.wCommRate_MI FROM #sCommRateInstantList_Def scrild
	END
	ELSE
	BEGIN
		;WITH cteCommRateInstantV2 AS (
			SELECT 
				s.wCompNo, 
				s.wCName, 
				s.wCommRate, 
				s.wDrinkRate, 
				s.wCommRate_MI, 
				s.wItemCode 
			FROM dbo.fnGetCommRateInstantV2(@pAgentCodeIn, @pYearMth, @pSettleType) s
		)
		UPDATE t
		SET
			t.wCommRate = 
						CASE WHEN ISNULL(d.wItemCode, '') <> 'SYS' THEN 
							d.wCommRate 
						ELSE
							CASE WHEN t.wCommRate > cd.wCommRate THEN 
								cd.wCommRate 
							ELSE 
								t.wCommRate 
							END
						END,
			t.wCommRate_MI = 
						CASE WHEN ISNULL(d.wItemCode, '') <> 'SYS' THEN 
							d.wCommRate_MI 
						ELSE
							CASE WHEN t.wCommRate_MI > cd.wCommRate_MI THEN 
								cd.wCommRate_MI 
							ELSE 
								t.wCommRate_MI 
							END
						END
		FROM #sCommRateInstantList t
		LEFT JOIN cteCommRateInstantV2 d
			ON d.wCompNo = t.wCompNo
		LEFT JOIN #sCommRateInstantList_Def cd
			ON cd.wCompNo = t.wCompNo
			AND cd.wCageCodeIn = t.wCageCodeIn
			AND cd.wChipCode = t.wChipCode
			AND cd.wCurrCode = t.wCurrCode
			AND cd.wPlayType = t.wPlayType
			AND cd.wShowType = t.wShowType
	END

	if exists (Select * from #sCompList_Fill where (wCommRate <>0 or wDrinkRate <>0))
	begin
		update r set
			r.wCommRate=f.wCommRate,
			r.wDrinkRate =f.wDrinkRate,
			r.wCommRate_MI=f.wCommRate
		from
			#sCommRateInstantList r
		inner join
			#sCompList_Fill f on f.wCompNo=r.wCompNo
		where
			(f.wCommRate <>0 or f.wDrinkRate <>0)
	end

	--------------------------------------------------------------------------------------
	--- Get Currency FxRate (default Setting & Period Setting)
	declare @sDefaultCurr varchar(3)
	Set @sDefaultCurr = isnull((Select top 1 wCurrCode from dbo.mCompany Where wCompNo=@sDefaultMainCompNo), '')

	-- A Play Only
	Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wRollTypeCode , wTableType , wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wFxRateChip)
	Select rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,'') as wTableType,
			t.wChipCode,
			t.wCurrCode as wCurr,
			t.wCardCode,
			sum(isnull(rr.wRollRatio,0)) as wRoll, 0 AS wDrinkGrp,
			0 as wCommRate, 0 as wComm, '' as wShowType, isnull(t.wPlayType,''),
			max(rd.wFxRateChip)
	From dbo.eRollTranDtl rd with (nolock)
		inner join #sLocCompList c on c.wCompNo= rd.wCompNo AND c.wCageCodeIn = rd.wCageCodeIn
		Left Join dbo.eRollTran t with (nolock) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
		Left Join dbo.eRollTranDtlRatio rr with (nolock) on rr.wReferRID = rd.RowID
		Left Join
			(Select wAgentCodeIn from dbo.eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M') st
						on st.wAgentCodein = t.wAgentCodeIn
	Where rd.wYear = @sYear And rd.wMonth = @sMonth
			And t.wAgentCodeIn = @pAgentCodeIn
			and st.wAgentCodeIn is NULL -- Test skip Month End Checking
			And rr.wRollTypeCode In ('C', 'MI')
			-- 不包括海外 團 轉碼數
			And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)
			AND ISNULL(t.wShowType,'') in ('')  -- A Play only
            and rd.wCompNo in (Select wCompNo from #sLocCompList)
	Group by rd.wCompNo, rd.wCageCodeIn, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''),  t.wCurrCode,
			t.wCardCode, t.wChipCode, t.wPlayType
		Having sum(isnull(rr.wRollRatio,0)) <>0


	-- B Play / BX 偷食
	;With cteBPlayComm as (
	Select bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn as wAgentCodeIn, 'C' as wRollTypeCode,
		isnull(rt.wTableType,'') as wTableType,
		isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, rd.wFxRateChip,
		(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wSettleCommission,0)) as wComm, lc.wDrinkGrp,
		isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, isnull(rt.wCardCode,'') as wCardCode,
		rt.wTranNo
	From eBPlayTranSettle bps
		inner join eRollTranDtlBPlay rbp on rbp.wBPlayTranRefNo = bps.wRefNo
		inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID
		inner join eRollTranDtl rd on rd.wTranNo = rbp.wTranNo
		inner join eRollTran rt on rt.wTranNo = rd.wTranNo
		inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo AND lc.wCageCodeIn = bpd.wCageCodeIn
		Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
	Where bps.wRollTranYearMth = @sYear + @sMonth
		And isnull(bps.wSettleInstantTranNo,'') =''
		AND bps.wType='MTHCOMM'
		And ((ISNULL(rt.wShowType,'') IN ('B','BG') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
		And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
		And isnull(bpd.wCapitalType,'') In ('C','CM')
	Group by bpd.wCompNo, bpd.wCageCodeIn, bps.wBPlayAgentCodeIn, ISNULL(rt.wTableType,''),
		rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp,
		isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
		rt.wTranNo
	)
	Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn , wRollTypeCode , wTableType, wPlayType, wChipCode,    wCurr,  wCardCode,   wRolling, wDrinkGrp,
							wCommRate, wComm, wShowType, wFxRateChip)

	Select bpc.wCompNo, bpc.wCageCodeIn, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wCardCode,
		SUM(isnull(ertr.wRollRatio,0)) AS wRollingRollTranDtl,
		bpc.wDrinkGrp,
		(case when bpc.wShowType IN ('B','BG') then bpc.wCommRate*10000 else 0 end) as wCommRate,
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
	GROUP BY bpc.wCompNo, bpc.wCageCodeIn, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wCardCode, bpc.wDrinkGrp,
				bpc.wCommRate, bpc.wComm, bpc.wShowType


	update r set wDrinkGrp=c.wDrinkGrp
	from #sRollList r
	inner join #sLocCompList c on c.wCompNo=r.wCompNo AND c.wCageCodeIn = r.wCageCodeIn


	--select * from #sRollList
	/********************/

	-----------------------------------
	delete from #sLocCompList where wCageCodeIn NOT in (Select wCageCodeIn from #sRollList where wRolling>0)

	insert into #sCommRateInstantList_BX (wLocationGrp,	wCompNo, wCageCodeIn, wCName, wCommRate, wDrinkRate, wCurrCode, wChipCode, wPlayType, wShowType, wCommRate_MI)
	Select
		wLocationGrp, wCompNo, wCageCodeIn, wCName, wCommRate, wDrinkRate, wCurrCode, LEFT(wChipCode, len(wChipCode)-1)+'B' as wChipCode, wPlayType, wShowType, wCommRate_MI
	from
		#sCommRateInstantList
	where
		right(wChipCode,1)='A' and isnull(wPlayType,'') <>''

	set @sRtnStatus ='OK'
	;with cteMthEnd as (
		Select
			wShowType,
			wCompNo, wCageCodeIn, wAgentCodeIn, wCurr as wCurrCode, wChipCode, wPlayType,
			sum((case when wRollTypeCode='C' then wRolling * wFxRateChip else 0 end)) as wC_Roll,
			sum((case when wRollTypeCode='MI' then wRolling * wFxRateChip else 0 end)) as wMI_Roll,
			max(wCommRate) as wCommRate
		from
			#sRollList
		where
			wShowType =''
		group by
			wCompNo, wCageCodeIn, wAgentCodeIn, wCurr, wChipCode, wPlayType, wShowType
		union all
		Select
			wShowType,
			wCompNo, wCageCodeIn, wAgentCodeIn, wCurr as wCurrCode, wChipCode, wPlayType,
			sum((case when wRollTypeCode='C' then wRolling * wFxRateChip else 0 end)) as wC_Roll,
			sum((case when wRollTypeCode='MI' then wRolling * wFxRateChip else 0 end)) as wMI_Roll,
			max(wCommRate) as wCommRate
		from
			#sRollList
		where
			wShowType in ('B','BX')
		group by
			wCompNo, wCageCodeIn, wAgentCodeIn, wCurr, wChipCode, wPlayType, wShowType
	),
	cteRateList as (
		Select wCompNo, wCageCodeIn, wChipCode, wPlayType, wShowType, wCurrCode, wCommRate, wDrinkRate, wCommRate_MI
		from #sCommRateInstantList
		union all
		Select wCompNo, wCageCodeIn, wChipCode, wPlayType, 'B' as wShowType, wCurrCode, wCommRate, wDrinkRate, wCommRate_MI
		from #sCommRateInstantList
		union all
		Select wCompNo, wCageCodeIn, wChipCode, wPlayType, 'BX' as wShowType, wCurrCode, wCommRate, wDrinkRate, wCommRate_MI
		from #sCommRateInstantList_BX
	),
	cteRollCommList as (
		Select
			e.wCompNo,
			e.wCageCodeIn,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wChipCode,
			e.wPlayType,
			e.wC_Roll as wC_Roll,
			isnull((case when e.wShowType IN ('B','BG') then e.wCommRate else i.wCommRate end), 0) as wCommRate,
			wMI_Roll as wMI_Roll,
			isnull((case when e.wShowType IN ('B','BG') then e.wCommRate else i.wCommRate_MI end), 0) as wCommRate_MI,
			isnull(i.wDrinkRate,0) as wDrinkRate,
			(case when isnull(e.wShowType,'')='' then 'A' else e.wShowType end) as wShowType_Display
		from
			cteMthEnd e
		left join
			cteRateList i on i.wCompNo=e.wCompNo AND i.wCageCodeIn = e.wCageCodeIn and i.wCurrCode=e.wCurrCode and i.wChipCode =e.wChipCode and i.wPlayType=e.wPlayType and i.wShowType =e.wShowType
	),
	cteRollCommByPlayA_B as (
		Select
			e.wCompNo,
			e.wCageCodeIn,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wChipCode,
			e.wPlayType,
			sum(wC_Roll) as wC_Roll,
			max(isnull(wCommRate, 0)) as wCommRate,
			sum(wMI_Roll) as wMI_Roll,
			max(isnull(wCommRate_MI, 0)) as wCommRate_MI,
			max(isnull(wDrinkRate,0)) as wDrinkRate,
			e.wShowType_Display
		from
			cteRollCommList e
		group by
			e.wCompNo,
			e.wCageCodeIn,
			e.wAgentCodeIn,
			e.wCurrCode,
			e.wChipCode,
			e.wPlayType,
			e.wShowType_Display
	)
	insert into #sResult (wConfirm, wCompNoMain, wYearMth, wCompCName, wAgentCode, wAgentCName,
				wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wCurrCode,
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
				wInstantCardCodeInBPlay, wShowType_Display, wChipCode , wPlayType, wSortSeq)
	Select
		0 as wConfirm, @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, c.wCName as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
		e.wCompNo, e.wCageCodeIn, mc.wCName AS wCageCName, e.wAgentCodeIn, e.wCurrCode,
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
		c.wSortSeq
	from
		#sLocCompList c
	left join
		cteRollCommByPlayA_B e on c.wCompNo=e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn
	Left Join
		dbo.mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
	LEFT JOIN
		dbo.mCage mc WITH (NOLOCK) ON mc.wCompNo = c.wCompNo AND mc.wCageCodeIn = c.wCageCodeIn
	Where
		c.wStatus ='A'
			and (e.wC_Roll<>0 or e.wMI_Roll<>0)
	Order by
		e.wCompNo, e.wCageCodeIn, e.wCurrCode, m.wSort1, m.wSort2, m.wSort3, c.wDrinkGrp, c.wSortSeq

	update s set
		s.wPlayTypeDesc= (case when wPlayType ='LIVE' then N'現場' when wPlayType='TEL' then N'電話' else '' end)
	from #sResult s

	--
	set @sLocationGrpSet_Roll=''
	;with cteLocationGrp as(
		Select
			c.wCompNo, c.wCageCodeIn, c.wLocationGrp
		from
			#sResult e
		inner join
			#sLocCompList c on c.wCompNo=e.wCompNo AND c.wCageCodeIn = e.wCageCodeIn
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
	IF OBJECT_ID('tempdb..#sCommRateInstantList') IS NOT NULL
		DROP TABLE #sCommRateInstantList
	IF OBJECT_ID('tempdb..#sCommRateInstantList_Def') IS NOT NULL
		DROP TABLE #sCommRateInstantList_Def
	IF OBJECT_ID('tempdb..#sCurrListTmp') IS NOT NULL
		DROP TABLE #sCurrListTmp
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sFirstRollTranList') IS NOT NULL
		DROP TABLE #sFirstRollTranList
	IF OBJECT_ID('tempdb..#sRateList_Fill') IS NOT NULL
		DROP TABLE #sRateList_Fill
	IF OBJECT_ID('tempdb..#sLocationGrpLst') IS NOT NULL
		DROP TABLE #sLocationGrpLst
	IF OBJECT_ID('tempdb..#sRateList_Special') IS NOT NULL
		DROP TABLE #sRateList_Special
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult
	IF OBJECT_ID('tempdb..#sCompList_Fill') IS NOT NULL
		DROP TABLE #sCompList_Fill
	IF OBJECT_ID('tempdb..#sCommRateInstantList_BX') IS NOT NULL
		DROP TABLE #sCommRateInstantList_BX
	IF OBJECT_ID('tempdb..#sTmpCommRateInstantList') IS NOT NULL
		DROP TABLE #sTmpCommRateInstantList
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList




END
SET ANSI_NULLS ON