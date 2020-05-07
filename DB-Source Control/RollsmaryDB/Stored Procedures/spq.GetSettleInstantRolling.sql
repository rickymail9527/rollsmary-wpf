SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleInstantRolling]
(	

	/*			
		-- First Time Load default Setting				
	
		-- Get Current Outstanding Rolling (A and B) with basic setting 
		exec spq.GetSettleInstantRolling 10,'2016-01-28', 1, '201601', '6100021253', '', 1000000000, 'philip02', 'MI'
		exec spq.GetSettleInstantRolling 33,'2015-06-28', 1, '201506', '3000013387', '', 1000000000, 'philip02', 'I'
		exec spq.GetSettleInstantRolling 10,'2015-10-02', 1, '201510', '1000010180', '', 1000000000, 'mac01', 'I'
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
	
	declare @sCompNoMain int, @sDefaultMainCompNo int, @sCompCName nvarchar(30)
	declare @sAgentCode nvarchar(20), @sAgentCName nvarchar(30), @sEliteMember nvarchar(15), @sEliteDrinkPeriod numeric(18,4)
	declare @sExpCard1 varchar(14),@sExpCard2 varchar(14),@sBFExpCard varchar(14)
	declare @sExpCard1Code nvarchar(20), @sExpCard2Code nvarchar(20), @sBFExpCardCode nvarchar(20)
	declare @sExpCard1CName nvarchar(100),@sExpCard2CName nvarchar(100),@sBFExpCardCName nvarchar(100)
	declare @sExpCard1CodeIn varchar(14),@sExpCard2CodeIn varchar(14),@sBFExpCardCodeIn varchar(14)	
	declare @sExpCust2 nvarchar(18), @sBFExpCust nvarchar(18)
	declare @sInstantCardCodeInBPlay varchar(14)
	----
	declare @sInstCard nvarchar(18), @sInstCardCode nvarchar(20), @sInstCardCName nvarchar(100)
	declare @sInstCardCodeIn varchar(14)
	declare @sInstCustCodeIn varchar(14)
	declare @sInstCardLineGrp nvarchar(10)
	declare @sRtnStatus nvarchar(MAX), @sYear varchar(4), @sMonth varchar(2)
	declare @sInclude smallint
	declare @sDeductExpOpt int
	declare @sDiffCardCode nvarchar(20), @sDiffCardCodeIn varchar(14), @sDiffCardCName nvarchar(100)
	declare @sTmpRemark nvarchar(300)
	declare @sFirstCompNo_Share int, @sFirstCompNo_NonShare int
	declare @sMaxComm_CompNo int
	declare @sSynRefRowID bigint, @sEnableSyncCRM nvarchar(1)
	declare @sFirstTran int, @sCurCompNo int, @sCurRollSettleRolling numeric(22,4)
	declare @sRollDtlSettleCompNo int, @sRollDtlSettleTranNo nvarchar(10), @sRollDtlSettleRolling numeric(22,4)
	declare @sRollDtlRtnCode int
	declare @sRollDtlErrMsg nvarchar(2000)
	declare @sChipTranXML xml
	declare @sRefChipMoveTranNo nvarchar(20)

	declare @sStoreNegativeAmt numeric(18,4)
	declare @sCurrCode nvarchar(5), @sFxRate numeric(12,6)
	declare @sIsInternalUse nvarchar(1), @sEnableIntCardOpt nvarchar(1)
	declare @sIsOversea varchar(1), @sLocationCurrCode nvarchar(10), @sMissCurrFxRate nvarchar(10)
	declare @sBPlayCardCName nvarchar(100), @sBPlayCardLineGrp varchar(10)
	declare @sBPlaySettleRidLst varchar(2000)

	declare @sLocationGrpSet varchar(100), @sIsMergeLocGrpMthEndChk varchar(5), @sLocationGrpSet_Roll varchar(100)
	declare @sSettleType varchar(2)	
	declare @sGlobalPointFxRate numeric(12,6)
	declare @sTestMode varchar(1)
	Select @sLocationGrpSet=wOptType from dbo.mSettleInstantSet where wType='LocationGrpSet'
	set @sIsMergeLocGrpMthEndChk='Y'

	-- Get Currency Code and Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	Select @sCurrCode =wCurrCode from dbo.mCompany where wCompNo= @pCompNo 
	SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @pYearMth, '', @pLocationGrp)), 0)

	if @@SERVERNAME = 'V2-DB01'	
		set @sTestMode='Y'
	else
		set @sTestMode='N'

	--for dbml
	/*
	Select 
		cast(0 as int) as wConfirm,
		cast(0 as int) as wCompNoMain,
		cast('201302' as varchar(6)) as wYearMth,
		cast('HELLO TEST' as nvarchar(30)) as wCompCName, 
		cast('AGENTCODE' as nvarchar(18)) as wAgentCode, 
	    cast('AGENTNAME' as nvarchar(30)) as wAgentCName,
		cast(10 as int)					 as wCompNo, 
		cast('00010101' as VARCHAR(14))  as	wAgentCodeIn, 
		cast('HKD' as varchar(3))		 as	wCurrCode, 
		cast(10000  as NUMERIC(18,4))	 as w_TotalRoll, 
		cast(90 as NUMERIC(18,6)) as wCommRate,
		cast(0 as NUMERIC(18,6)) as wDrinkRate,
		cast(''as varchar(14))  as wInstCardCodeIn,	
		cast(''as nvarchar(20))  as wInstCardCode,						
		cast(''as nvarchar(100)) as wInstCardCName,
		cast(''as varchar(14))  as wExpCard1CodeIn,		
		cast(''as nvarchar(20))  as wExpCard1Code,		
		cast(''as nvarchar(100)) as wExpCard1CName,
		cast(''as varchar(14))  as wExpCard2CodeIn,		
		cast(''as nvarchar(20))  as wExpCard2Code,		
		cast(''as nvarchar(100)) as wExpCard2CName,
		cast(''as varchar(14))  as wBFExpCardCodeIn,		
		cast(''as nvarchar(20))  as wBFExpCardCode,		
		cast(''as nvarchar(100)) as wBFExpCardCName,
		cast(''as nvarchar(100)) as wRtnStatus,
		cast(''as nvarchar(100)) as wRtnSettleTran,	
		cast(null as datetime) as wCurDateTime,		
		cast(0 as NUMERIC(18,4)) as wMinRolling,
		cast('' as nvarchar(6)) as wLastCompShiftYearMth,			
		cast(0 as NUMERIC(12,6)) as wGlobalPointFxRateToLocal,
		cast('' as nvarchar(15)) as wLocationGrp,
		cast(0  as NUMERIC(18,4)) as wC_Roll_A_Play, 
		cast(0  as NUMERIC(18,4)) as wC_Roll_B_Play, 
		cast(0  as NUMERIC(18,4)) as wC_Roll_BX_Play, 
		cast(0  as NUMERIC(18,4)) as wC_Roll_B_BX_Play,
		cast(0  as NUMERIC(18,4)) as wMI_Roll_A_Play, 
		cast(0  as NUMERIC(18,4)) as wMI_Roll_B_Play, 
		cast(0  as NUMERIC(18,4)) as wMI_Roll_BX_Play, 
		cast(0  as NUMERIC(18,4)) as wMI_Roll_B_BX_Play,
		cast(90 as NUMERIC(12,6)) as wCommRate_MI,
		cast('' as varchar(100)) as wLocationGrpLst,
		cast('' as varchar(14)) as wInstantCardCodeInBPlay
return 
*/
	---------------------------------------------------------------------------------------
	-- Trac Process: Check slow process during making Instant Setlement
	declare @sLogProcessKey nvarchar(128), @sLogStartTime datetime, @sLogLastTagTime datetime, @sLogCurTagTime datetime, @sLogDurationTime int,
			@sLogInfo nvarchar(4000), @sLogRtnCode int, @sLogErrMsg nvarchar(2000),		
			@sLogFileInfo nvarchar(255),			
			@sParameters nvarchar(4000),
			@sMthEnd_ReadyPeriod varchar(6)

	set @sLogProcessKey=cast(newid() as nvarchar(128))
	if @sIsMergeLocGrpMthEndChk='Y' and (@sLocationGrpSet like '%'+@pLocationGrp+'%')
		set @sMthEnd_ReadyPeriod = isnull((Select min(wValue) from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND @sLocationGrpSet like '%'+wLocationGrp+'%' ), @pYearMth)
	else
		set @sMthEnd_ReadyPeriod = isnull((Select wValue from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND wLocationGrp = @pLocationGrp ), @pYearMth)
	
	
	SET @sSettleType = @pSettleType
	
	Create table #sParatmeters
		(	
			pCompNo int,					
 			pDate datetime,
			pShift nvarchar(1),
			pYearMth varchar(6),
			pAgentCodeIn VARCHAR(14),
			pLineGrp nvarchar(10),
			pCompLst varchar(200),				
			pCommRateLst varchar(200),			
			pShowType nvarchar(1),					
			pUpdBy bigint,
			pLocationGrp varchar(15)			
		);

		
	insert into #sParatmeters (	pCompNo,	pDate,	pShift, pYearMth, pAgentCodeIn, pLineGrp, pUpdBy, pLocationGrp )
		Select  @pCompNo, @pDate, @pShift, @pYearMth, @pAgentCodeIn, @pLineGrp,	@pUpdBy , @pLocationGrp
						
	


	set @sParameters= (select pCompNo, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, pUpdBy, pLocationGrp
							  from #sParatmeters as wParameters FOR XML AUTO) 
	
	
	--- Trace Process Time ------
	set @sLogStartTime =getdate()
	set @sLogCurTagTime=@sLogStartTime 
	set @sLogInfo=@sLogProcessKey +' Begin of SP (Rolling Info) : ' +convert(nvarchar(23), @sLogStartTime, 121) + ' Parameters: '+ @sParameters
	set @sLogLastTagTime=@sLogCurTagTime		
	
	--exec spa.WriteErrorLog @sCompNoMain, @pCompNo,N'GetSettleInstantRolling', @sLogInfo, @sLogRtnCode output, @sLogErrMsg output	
	---------------------------------------------------------------------------------------
	----
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END)
	SET @sCompCName =(Select wCName from dbo.mCompany where wCompNo=@sCompNoMain)
	set @sRtnStatus=''
	set @sEnableSyncCRM='Y'		-- Sync with CRM (Expense Tran)
	set @sEnableIntCardOpt='Y'	-- 非內部咭才可做Transfer

	set @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);	-- if oversea, Rolling and expense need not filter the yearMth
	
	------------------------------------------------------------------------------------------------
	Create table #sCardList
		(	
			wType varchar(15),
			wAgentCodeIn varchar(14)
		);
	Create table #sCommRateInstantList
		(
			wLocationGrp varchar(15),
			wCompNo int default(0),
			wCName nvarchar(100),
			wCommRate NUMERIC(18,6),
			wDrinkRate NUMERIC(18,6),
			wCurrCode varchar(10),
			wChipCode varchar(10),
			wPlayType varchar(10),
			wCommRate_MI NUMERIC(12,6)
		);
	Create table #sCurrListTemp
    (	
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr nvarchar(10)		
    );
	Create table #sCurrList
    (	
		wTableType nvarchar(10),
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr varchar(3)		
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

	Create table #sAgentSettleAtHKDList
    (
        wAgentCodeIn varchar(14),
		wSettleCurrCode nvarchar(10)
    );
	Create table #sCommRateManilaLst
    (	
		RowID bigint,
		wLocationGrp varchar(15),
		wPlayType varchar(10),
		wPlayTypeDesc NVARCHAR(20),
		wChipCode VARCHAR(10),
		wCurrCode VARCHAR(5),
		wCommRate numeric(18,4) default 0,
		wCommRate_MI numeric(12, 6) default 0,
    );
	DECLARE @sLineGrpLst TABLE
		(
			wLineGrp nvarchar(2)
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
		wAgentCodeIn				VARCHAR(14), 
		wCurrCode					VARCHAR(3), 
		w_TotalRoll					NUMERIC(18,4), 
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
		wGlobalPoint_InHKD			NUMERIC(18,4),
		wLocationGrp				NVARCHAR(15),
		wCurrCodeLocal				VARCHAR(3),		
		wFxRateCurrToLocal			NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal	NUMERIC(12,6) default 0,	
		wFxRateCurrToHKD			NUMERIC(12,6) default 0,
		wFxRateDivideCurrToHKD		NUMERIC(12,6) default 0,
		wSortSeq					INT,
		wC_Roll_A_Play				NUMERIC(18,4) default 0,
		wC_Roll_B_Play				NUMERIC(18,4) default 0,
		wC_Roll_BX_Play				NUMERIC(18,4) default 0,
		wC_Roll_B_BX_Play			NUMERIC(18,4) default 0,
		wMI_Roll_A_Play				NUMERIC(18,4) default 0,
		wMI_Roll_B_Play				NUMERIC(18,4) default 0,
		wMI_Roll_BX_Play			NUMERIC(18,4) default 0,
		wMI_Roll_B_BX_Play			NUMERIC(18,4) default 0,
		wCommRate_MI				NUMERIC(12,6),
		wLocationGrpLst				VARCHAR(100),
		wInstantCardCodeInBPlay		VARCHAR(14) default ('')
	)
	Create table #sFirstRollTranList
		(
			wCompNo int,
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

	------------------------------------------------------------------------------------------------
	declare @sLineGrp nvarchar(10)
	declare @sAgentCodeIn VARCHAR(14),  @sCustCodeIn varchar(14)
	declare @sMinRolling NUMERIC(18,4) 
	declare @sCurYearMth nvarchar(6)
	declare @sHasLastMthEnd int
	declare @sProcessType nvarchar(20)
	declare @sLastCompShiftYearMth nvarchar(6)
	declare @sDocHandleCurrtLst INT
	declare @sDocHandleCommRateLst INT
	declare @sXMLKeyValue int
	---
	set @sHasLastMthEnd=0
	set @sMinRolling = 0

	Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
			EXEC dbo.spqGetCurrList '', '', @pYearMth, '';
		Insert into #sCurrList
			Select '' as wTableType, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr from #sCurrListTemp

	Update #sCurrList Set wFxRate=isnull(wFxRate, 1), wFxRateDivide=isnull(wFxRateDivide, 1)
	Update #sCurrList Set wFxRate=1 Where wFxRateDivide Not In (0,1)
	
	------------------------------------------------------------------------------------------------
	-- Get Comp List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
		Select m.wCompNo, cg.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, m.wLocationGrp
			from dbo.mCompany m
			Left Join (Select wCompNo, MAX(wCageCodeIn) as wCageCodeIn from dbo.mCage Group by wCompNo) as cg on m.wCompNo = cg.wCompNo			
		Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp or 
						(@sLocationGrpSet like '%'+wLocationGrp+'%' and @sLocationGrpSet like '%'+@pLocationGrp+'%'))
			AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王
	------------------------------------------------------------------------------------------------
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
	--------------------------------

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
	Select @sLineGrp=wLineGrp, @sAgentCode=wAgentCode, @sAgentCName =wCName, @sEliteMember=wEliteMember from dbo.mAgent where wAgentCodeIn=@pAgentCodeIn and wType='AGENT' 
	
	if isnull(@sEliteMember,'')<>''
	begin
		Select @sEliteDrinkPeriod=cast(wValue as numeric(18,4)) from dbo.mSettleInstantSet where wSettleType='C' and wType='DRINKPERIOD' and wItemCode ='D'
	end
	-------------------------------------------------------------------------------------------------
	--- Get Card Info
	-- Default Min. Rolling 
	Select @sMinRolling = 0;
	if (@sIsOversea = 'N') begin	-- no need to run when 海外即出 (Y)
		Select @sMinRolling =
			(case when isnull(@sEliteMember,'')<>'' then 10000 else cast(wValue as NUMERIC(18,4)) end)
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
	Select @sInstCustCodeIn =wAgentCodeIn from #sCardList where wType='INST_CUST'
	Select @sExpCust2 =wAgentCodeIn from #sCardList where wType='EXP_CUST2'
	Select @sBFExpCust=wAgentCodeIn from #sCardList where wType='BFEXP_CUST'
	----
	Select @sExpCard1CodeIn =wAgentCodeIn, @sExpCard1Code=wAgentCode, @sExpCard1CName =wCName   from dbo.mAgent where wAgentCodeIn =@sExpCard1
	Select @sExpCard2CodeIn =wAgentCodeIn, @sExpCard2Code=wAgentCode, @sExpCard2CName =wCName   from dbo.mAgent where wAgentCodeIn =@sExpCard2
	Select @sBFExpCardCodeIn=wAgentCodeIn, @sBFExpCardCode=wAgentCode,@sBFExpCardCName =wCName  from dbo.mAgent where wAgentCodeIn =@sBFExpCard
	----


	Select @sInstCardCodeIn=wAgentCodeIn, @sInstCardCode=wAgentCode, @sInstCardCName =wCName, @sInstCardLineGrp=wLineGrp 
		From dbo.mAgent Where wAgentCodeIn =@sInstCard and wType ='AGENT'

	-------------------------------------
	
	-- Get Currency Code and Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	Select @sCurrCode =wCurrCode from dbo.mCompany where wCompNo= @pCompNo 
	SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @pYearMth, '', @pLocationGrp)), 0)

	
	-------------------------------------
	insert into #sCurrListTmp 
					EXEC dbo.spqGetCurrList 'HKD', @sCurrCode, @pYearMth, ''
				Select Top 1 @sGlobalPointFxRate=wFxRate from #sCurrListTmp
	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode V - 即出Process (Preview Mode can select create Record or not) 
	Mode '' - For Reporting
	****************************************************/

	Create table #sAgentUnShowList
    (	
        wAgentCodeIn varchar(14)
    );

    Create table #sRateList
    (
		wRowId int identity(1,1) primary key,
		wCompNo int,
    	wRollTypeCode nvarchar(10),
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wType varchar(1) default '',  -- B-Bonus, '' -Normal
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurrCode varchar(3)		
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );
	
	Create table #sRollList
    (	
        wCompNo int,        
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
		wPlayType varchar(10)
    );  

	Create table #sRollStatusList
    (	
        wCompNo int,        
        wAgentCodeIn varchar(14),
        wStatus nvarchar(100)
    );   

    Create table #sCommList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL primary key,
		wCompNo int,
    	wAgentCodeIn varchar(14),    	
    	wRollTypeCode nvarchar(10),
    	wTableType nvarchar(10),
		wChipCode nvarchar(10),
		wCurr nvarchar(10),
		wCardCode nvarchar(5),
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
    	wRolling NUMERIC(22,4) default 0,
    	wCommOrg NUMERIC(18,4) default 0,    	
    	wDrinkShareOrg NUMERIC(18,4) default 0,
    	wDrinkNonShareOrg NUMERIC(18,4) default 0,
    	wComm NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,    	
    	wCommExpSettle NUMERIC(18,4) default 0,
    	wCommBFExpSettle NUMERIC(18,4) default 0,
    	wCommPenaltySettle NUMERIC(18,4) default 0,
    	wDrinkShareSettle NUMERIC(18,4) default 0,
    	wDrinkNonShareSettle NUMERIC(18,4) default 0,
    	wDrinkShare_NegativeRemain NUMERIC(18,4) default 0,
        wDrinkNonShare_NegativeRemain NUMERIC(18,4) default 0,
    	wDrinkToCash NUMERIC(18,4) default 0,
    	wDrinkShareExpirePeriod nvarchar(6),
    	wDrinkNonShareExpirePeriod nvarchar(6),
    	wDrinkGrp nvarchar(10),
		wAllowToUse nvarchar(1),
		wSettleCurrCode varchar(3) default '', 
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wCommCurrToLocal_Org NUMERIC(18,4) default 0
    	UNIQUE Clustered (wCompNo, wAgentCodeIn, wRID)
    );    
    Create table #sCommListDtl
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
    	wAgentCodeIn varchar(14),
    	wDnAgentCodeIn varchar(14),
    	wRollTypeCode nvarchar(10),
    	wTableType nvarchar(10),
		wChipCode nvarchar(10),
		wCurr nvarchar(10),
		wCardCode nvarchar(5),
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
    	wRolling NUMERIC(22,4) default 0,
    	wCommRate NUMERIC(18,6) default 0,
    	wDrinkRate NUMERIC(18,6) default 0,
    	wCommOrg NUMERIC(18,4) default 0,    	
    	wDrinkShareOrg NUMERIC(18,4) default 0,
    	wDrinkNonShareOrg NUMERIC(18,4) default 0,
    	wComm NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,    	
    	wDrinkGrp nvarchar(10),
    	wIsBonus varchar(1) default '',	  -- BONUS (奬金), UPLINE (上線), BASE-自己, ''-Normal
    	wBonusType varchar(10) default '',	  -- BONUS (奬金), UPLINE (上線), BASE-自己, ''-Normal    	
    	wCondition varchar(5) default '',  -- KEEP
    	wRollTranNo nvarchar(10),
		wSettleCurrCode varchar(3) default '', 
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wPlayType varchar(10),
		wCommDeductPriority int,
		wC_Roll_A_Play NUMERIC(18,4) default 0, 
		wC_Roll_B_Play NUMERIC(18,4) default 0, 
		wC_Roll_BX_Play NUMERIC(18,4) default 0,
		wComm_A_Play NUMERIC(18,4) default 0, 
		wComm_B_Play NUMERIC(18,4) default 0, 
		wComm_BX_Play NUMERIC(18,4) default 0,		
		wCommCurrToLocal_Org NUMERIC(18,4) default 0, 
		wComm_A_Play_Org NUMERIC(18,4) default 0, 
		wComm_B_Play_Org NUMERIC(18,4) default 0, 
		wComm_BX_Play_Org NUMERIC(18,4) default 0
    );  
	
   

	Create table #sCompList_Instant
    (	
        wCompNo int,        
        wCommRate NUMERIC(18,6),
		wDrinkRate NUMERIC(18,6),
		wDrinkGrp int,
		wSortSeq int,
		wCommRate_MI NUMERIC(12,6)
    ); 

	
	
    --------------------------------------------------------------------------------------		
    Declare @sEndDateStr nvarchar(8), @sBase int
    Declare @sNextYearMth nvarchar(6), @sConvertRatio NUMERIC(18,4),  @sDefaultKeeperCodeIn varchar(14), @sCompGrpID nvarchar(50)
	Declare @sCurDateTime datetime2, @sYearMth as nvarchar(6), @sYearMthDay as nvarchar(8)
	Declare @sNotFinished int, @sSettleYearMth varchar(6)
	---
	SET @sCurDateTime =SYSDATETIME()
	SET @sBase = 10000;
	SET @sDeductExpOpt =3
	SET @sCompGrpID = (Select wValue from dbo.mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	set @sEndDateStr=Convert(nvarchar(8), @sCurDateTime, 112)	
	---
	Select @sYear= wYear , @sMonth=wMonth from dbo.mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo And @sCurDateTime between wStartDateTime  and wEndDateTime 

	Set @sLocationCurrCode = isnull((Select top 1 wCurrCode from dbo.mCompany Where wCompNo=@sDefaultMainCompNo), '')

	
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
	Set @sConvertRatio = 0.8;
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);
	SET @sYearMth =@pYearMth
	SET @sYearMthDay =convert(nvarchar(8), @pDate,112)
	

	--------------------------------------------------------------------------------------
	Declare @sMainCompNo_Share int, @sMainCompNo_NonShare int, @sLastCompNo_Share int, @sLastCompNo_NonShare int 
	--- Get Intant Settle Company List And Commission Rate base on Parameter


	---------------------------------------------------------------------------------
	-- Get Commission Rate of Normal Rolling that setting as 0
	--if  @pLocationGrp<>'philip02' 
	if (@sLocationGrpSet not like '%'+@pLocationGrp+'%')
	begin
		Insert into #sRateList (wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)			
			Select m.wCompNo, r.wRollTypeCode , @pAgentCodeIn , @pAgentCodeIn, 0 as wCommRate, 0 as wDrinkRate
				From #sLocCompList m			
				left join mRollType r on r.wCompNo =m.wCompNo 
			order by m.wSortSeq

	end

	---------------------------------------------------------------------------------
	-- All RollTranDtl	

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYear, @sMonth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYear, @sMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wCompNo, wYear, wMonth, wRolling, wRollDateTime, wSettleInstantTranNo, wSetType, wSeqNo
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wCompNo, wYear, wMonth, wRolling, wRollDateTime, wSettleInstantTranNo, wSetType, wSeqNo
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	inner join #sLocCompList c on c.wCompNo= rtd.wCompNo
	WHERE rtd.wYear = @sYear And rtd.wMonth = @sMonth 
	And rtd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCompNo, wChipCode, wCurrCode, wCardCode, wTableType, wPlayType
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCompNo, wChipCode, wCurrCode, wCardCode, wTableType, wPlayType
		from dbo.eRollTran WITH (nolock)
	)
	SELECT DISTINCT rt.* INTO #sAllRollTran
	FROM #sAllRollTranDtl rtd WITH (nolock)
	INNER JOIN cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo AND rt.wCompNo = rtd.wCompNo
	WHERE rt.wAgentCodeIn = @pAgentCodeIn
	--------------------------------------------------------------------------------------
	-- Update Custom Commission Rate and Current Drink Rate in Settement Instant Payment 
	-- Get Default
	--if isnull(@sEliteMember,'')<>'' and @pLocationGrp<>'philip02' 
	if isnull(@sEliteMember,'')<>'' and (@sLocationGrpSet not like '%'+@pLocationGrp+'%') and @pLocationGrp='mac01'
	begin

			-- Get First Key 第一轉加彩 轉碼數
			Insert into #sFirstRollTranList (wCompNo, wAgentCodeIn, wRolling)
				Select rd.wCompNo, t.wAgentCodeIn, sum(isnull(rr.wRollRatio,0)) as wRolling
					From #sAllRollTranDtl rd with (nolock)
						inner join #sLocCompList c on c.wCompNo= rd.wCompNo
						Left join #sCompList_Instant lc on lc.wCompNo= rd.wCompNo
						Left Join #sAllRollTran t with (nolock) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo				
						Left Join dbo.eRollTranDtlRatio rr with (nolock) on rr.wReferRID = rd.RowID			
						Left Join
							(Select wAgentCodeIn from dbo.eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M' 
									and wLocationGrp =@pLocationGrp) st on st.wAgentCodein = t.wAgentCodeIn
					Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
						  And t.wAgentCodeIn = @pAgentCodeIn
						  and st.wAgentCodeIn is null
						  And rr.wRollTypeCode In ('C')
						  And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)  				
						  AND ISNULL(t.wShowType,'') in ('','BX','E')
						  AND rd.RowID in (Select RowID from (
										select ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn, wCompNo ORDER BY wAgentCodeIn, wCompNo, wRollDateTime) as wKey, 
												RowID, wCompNo, wTranNo, wAgentCodeIn, wRolling, wRollDateTime from #sAllRollTranDtl h 
										where wSetType ='KEY' and wSeqNo =1 and wYear +wMonth =@sYearMth
											and wAgentCodein=@pAgentCodeIn
											and (isnull(h.wSettleInstantTranNo ,'')='' or
																(h.wTranNo not in (Select t.wTranNo from dbo.eSettleTranInstant i 
																					inner join #sAllRollTranDtl t on t.wSettleInstantTranNo =i.wSettleTranNo 
																					where wType='NORMAL' and i.wAgentCodeIn=@pAgentCodeIn )))
										) as s
										where s.wKey =1
										)
					Group by rd.wCompNo, t.wAgentCodeIn
					Having sum(isnull(rr.wRollRatio,0)) <>0
					
			
		
		
		update #sFirstRollTranList set wRolling=(wRolling/10000)

		insert into #sRateList_Fill  (RowID, wLocationGrp, wLocationGrpDesc, wSettleType,	wReferRowID, wCompNo, wCompCName, wItemCode, wLineGrpLst, wSpecialLine,
								wSpecialLineName, wRolling, wCommRate, wDrinkRate, wShowSeqNo, wCompSortSeq, wRtnStatus, wCommRate_MI, wDrinkRate_MI) 
			exec spq.GetSettleInstantSet 'C','SYS',''
		
		insert into #sRateList_Fill (RowID, wLocationGrp, wLocationGrpDesc, wSettleType,	wReferRowID, wCompNo, wCompCName, wItemCode, wLineGrpLst, wSpecialLine,
								wSpecialLineName, wRolling, wCommRate, wDrinkRate, wShowSeqNo, wCompSortSeq, wRtnStatus, wCommRate_MI, wDrinkRate_MI) 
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
				m.wCompNo, isnull(ra.wCommRate,0)  , isnull(ra.wDrinkRate, 0) 
			from 
				dbo.mCompany m
			left join (Select r.wCompNo, r.wCommRate, wDrinkRate from #sRateList_Fill r 
						inner join #sFirstRollTranList e on r.wCompNo=e.wCompNo and r.wRolling=e.wRolling) as ra on ra.wCompNo =m.wCompNo 
			where 
				m.wStatus='A' and m.wCompNo<>95 order by wSortSeq

	
		insert into #sCommRateInstantList (wCompNo, wCName , wCommRate, wDrinkRate)
			Select c.wCompNo, m.wCName, (wCommRate) as wCommRate, (wDrinkRate) as wDrinkRate
				from #sCompList_Fill c 
				left join mCompany m on m.wCompNo=c.wCompNo order by m.wSortSeq 
	
			
	end
	--else if @pLocationGrp='philip02' 
	else if (@sLocationGrpSet like '%'+@pLocationGrp+'%')
	begin	
		insert into #sCommRateInstantList (wLocationGrp, wCompNo, wCName , wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI)		
			Select wLocationGrp, wCompNo, wCName, wCommRate/10, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI/10
			From dbo.fnGetCommRateInstantManila()
		
		 --select 'Default Before', * from #sCommRateInstantList		
		 if (Select count(*) from #sCommRateManilaLst)>0 
		 begin
			-- 因UI 是除了10, 所以乘番10
			--update s set s.wCommRate=s.wCommRate *10 from #sCommRateManilaLst s

			update s set s.wCommRate = c.wCommRate,
						 s.wCommRate_MI = c.wCommRate_MI
			from  #sCommRateInstantList s
			inner join #sCommRateManilaLst c on c.wPlayType=s.wPlayType 
								and c.wChipCode=s.wChipCode 
								and c.wCurrCode=s.wCurrCode
								and c.wLocationGrp=s.wLocationGrp
		 end
		 --select 'Default after', * from #sCommRateInstantList	
		 --select 'Custom setting', * from #sCommRateManilaLst

	end
	else
	begin
		insert into #sCommRateInstantList (wCompNo, wCName , wCommRate, wDrinkRate, wCommRate_MI)		
			Select wCompNo, wCName, wCommRate, 
				(case when  isnull(@sEliteMember,'')='' then 0 else wDrinkRate end) as wDrinkRate,
				wCommRate_MI
				From dbo.fnGetCommRateInstantV2(@pAgentCodeIn, @pYearMth, @sSettleType)
		-- Check Return 
		-- Select * from fnGetCommRateInstantV2('1000010209','201101', 'I')		 -- A Line Agent
	end
-- select * from #sCommRateInstantList


	--if @pLocationGrp='philip02'
	if (@sLocationGrpSet like '%'+@pLocationGrp+'%')
	begin
	--	update v set v.wCommRate=i.wCommRate/10000, v.wDrinkRate=i.wDrinkRate/10000      
		--	from #sRateList v left join #sCommRateInstantList i on v.wCompNo=i.wCompNo 
		Insert into #sRateList (wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode)
			Select 
				wCompNo, 'C' as wRollType, @pAgentCodeIn, @pAgentCodeIn, wCommRate/10000, wDrinkRate/10000, wPlayType, wChipCode, wCurrCode
			from  
				#sCommRateInstantList
			union all
			Select 
				wCompNo, 'MI' as wRollType, @pAgentCodeIn, @pAgentCodeIn, wCommRate_MI/10000, 0, wPlayType, wChipCode, wCurrCode 
			from 
				#sCommRateInstantList
	end
	else
	begin
		----- Update to Default Commission Rate
		-- No Current Drink if not Elite Member
		-- 80 ===> 80/10000 ---> 0.008
		update v set v.wCommRate=i.wCommRate/10000, v.wDrinkRate=i.wDrinkRate/10000
		from 
			#sRateList v 
		inner join 
			#sCommRateInstantList i on v.wCompNo=i.wCompNo and v.wRollTypeCode ='C'
		where 
			v.wRollTypeCode ='C'

		----- Update Custom Commission Rate
		update v set v.wCommRate=i.wCommRate/10000, v.wDrinkRate=i.wDrinkRate/10000
		from 
			#sRateList v 
		inner join 
			#sCompList_Instant i on v.wCompNo=i.wCompNo and v.wRollTypeCode ='C'
		where 
			v.wRollTypeCode ='C'
	
		update v set v.wCommRate=i.wCommRate_MI/10000
		from 
			#sRateList v 
		inner join 
			#sCommRateInstantList i on v.wCompNo=i.wCompNo and v.wRollTypeCode ='MI'
		where 
			v.wRollTypeCode ='MI'

		----- Update Custom Commission Rate
		update v set v.wCommRate=i.wCommRate_MI/10000
		from 
			#sRateList v 
		inner join 
			#sCompList_Instant i on v.wCompNo=i.wCompNo and v.wRollTypeCode ='MI'
		where 
			v.wRollTypeCode ='MI'	
			
	end
-- Select 0,* from #sRateList;return;

	--------------------------------------------------------------------------------------
	--- Get ShareDrink Comp And Non-ShareDrink Comp
	SET @sMainCompNo_Share = (Select wCompNo From #sLocCompList Where wDrinkGrp=0 And wMain =1 And wStatus='A' And wNotForRolling=0);
	if (@sMainCompNo_Share is null) begin
		SET @sMainCompNo_Share = (Select top 1 wCompNo From #sLocCompList Where wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 Order by wSortSeq);
	end
	IF (dbo.fnIsOverseaLocation(null, @pLocationGrp)) = 'N' BEGIN
		SET @sMainCompNo_NonShare = 60;	 	
	end
	else begin
		SET @sMainCompNo_NonShare = (Select top 1 wCompNo From #sLocCompList Where wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 Order by wSortSeq);
	end
	---
	SET @sLastCompNo_Share = (Select min(wCompNo) From #sLocCompList Where wSortSeq = (Select MAX(wSortSeq) from #sLocCompList Where wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 ))
	SET @sLastCompNo_NonShare = (Select min(wCompNo) From #sLocCompList Where wSortSeq = (Select MAX(wSortSeq) from #sLocCompList Where wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 ))	
	IF (Select count(*) from #sCompList_Instant Where wDrinkGrp = 0) >0 BEGIN
		SET @sLastCompNo_Share = (Select min(wCompNo) From #sCompList_Instant Where wDrinkGrp =0 And wSortSeq = (Select MAX(wSortSeq) from #sCompList_Instant Where wDrinkGrp=0))
		SET @sMainCompNo_Share = (Select min(wCompNo) From #sCompList_Instant Where wDrinkGrp =0 And wSortSeq = (Select MIN(wSortSeq) from #sCompList_Instant Where wDrinkGrp=0))
	END
	IF (Select count(*) from #sCompList_Instant Where wDrinkGrp = 1) >0 BEGIN
		SET @sLastCompNo_NonShare = (Select min(wCompNo) From #sCompList_Instant Where wDrinkGrp =1 And wSortSeq = (Select MAX(wSortSeq) from #sCompList_Instant Where wDrinkGrp=1))
		SET @sMainCompNo_NonShare = (Select min(wCompNo) From #sCompList_Instant Where wDrinkGrp =1 And wSortSeq = (Select MIN(wSortSeq) from #sCompList_Instant Where wDrinkGrp=1))
	END
	---
	IF @sLastCompNo_Share is null BEGIN
		SET @sLastCompNo_Share =0
	END
	IF @sLastCompNo_NonShare is null BEGIN
		SET @sLastCompNo_NonShare =0
	END	

	--------------------------------------------------------------------------------------	
	-- for suncity only
	if (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin 
		--- SunCity Unshow List (Need not 即出 of 外團卡)
		Insert into #sAgentUnShowList
			select wAgentCodeIn from dbo.mAgent Where 
				(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
				 or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
				)
				And wType='AGENT'	

	end

	--------------------------------------------------------------------------------------			
	--- Get Currency FxRate (default Setting & Period Setting)
	declare @sDefaultCurr varchar(3)
	Set @sDefaultCurr = isnull((Select top 1 wCurrCode from dbo.mCompany Where wCompNo=@sDefaultMainCompNo), '')	
	/*
	Insert into #sCurrList
		EXEC dbo.spqGetCurrList '', @sDefaultCurr, @pYearMth, ''
	*/	
		
		
	-- A Play Only
	--if @pLocationGrp ='philip02'				-- Manila Sites Only
	if (@sLocationGrpSet like '%'+@pLocationGrp+'%')
	begin

		Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType , wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType)
			Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,'') as wTableType, 
					--(CASE WHEN t.wCardCode like '%R%' THEN 'RMB' ELSE 'HKD' END) as wCurr,
					t.wChipCode,
					t.wCurrCode as wCurr,
					t.wCardCode,
					sum(isnull(rr.wRollRatio,0)) as wRoll, lc.wDrinkGrp, 
					0 as wCommRate, 0 as wComm, '' as wShowType, t.wPlayType
				From #sAllRollTranDtl rd with (nolock)
					inner join #sLocCompList c on c.wCompNo= rd.wCompNo
					Left join #sCompList_Instant lc on lc.wCompNo= rd.wCompNo
					Left Join #sAllRollTran t with (nolock) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo				
					Left Join dbo.eRollTranDtlRatio rr with (nolock) on rr.wReferRID = rd.RowID			
					Left Join
						(Select wAgentCodeIn from dbo.eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M' and wLocationGrp =@pLocationGrp) st 
									on st.wAgentCodein = t.wAgentCodeIn
				Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
					  And t.wAgentCodeIn = @pAgentCodeIn
					  and st.wAgentCodeIn is null					-- Test 	 skip Month End Checking					
					  And rr.wRollTypeCode In ('C', 'MI')
					  -- 不包括海外 團 轉碼數
					  And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)    
					  --AND ISNULL(t.wShowType,'') in ('','BX')
					  AND ISNULL(t.wShowType,'') in ('','E')  -- A Play only
                      and rd.wCompNo in (Select wCompNo from #sLocCompList)
				Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''),  t.wCurrCode, 
						t.wCardCode, lc.wDrinkGrp, t.wChipCode, t.wPlayType 
					Having sum(isnull(rr.wRollRatio,0)) <>0

	end
	else
	begin
		Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType , wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType)
			Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,'') as wTableType, 
					--(CASE WHEN t.wCardCode like '%R%' THEN 'RMB' ELSE 'HKD' END) as wCurr,
					t.wChipCode,
					t.wCurrCode as wCurr,
					t.wCardCode,
					sum(isnull(rr.wRollRatio,0)) as wRoll, lc.wDrinkGrp, 
					0 as wCommRate, 0 as wComm, '' as wShowType
				From #sAllRollTranDtl rd
					inner join #sLocCompList c on c.wCompNo= rd.wCompNo
					Left join #sCompList_Instant lc with (nolock) on lc.wCompNo= rd.wCompNo
					Left Join #sAllRollTran t with (nolock) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo				
					Left Join dbo.eRollTranDtlRatio rr with (nolock) on rr.wReferRID = rd.RowID			
					Left Join
						(Select wAgentCodeIn from dbo.eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M' and wLocationGrp =@pLocationGrp) st on st.wAgentCodein = t.wAgentCodeIn
				Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
					  And t.wAgentCodeIn = @pAgentCodeIn
					  and st.wAgentCodeIn is null
					  And rr.wRollTypeCode In ('C', 'MI')
					  -- 不包括海外 團 轉碼數
					  And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)    
					  --AND ISNULL(t.wShowType,'') in ('','BX')
					  AND ISNULL(t.wShowType,'') in ('','E')  -- A Play only
				Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''),  t.wCurrCode, t.wCardCode, lc.wDrinkGrp, t.wChipCode
					Having sum(isnull(rr.wRollRatio,0)) <>0
		
	end


	-- B Play / BX 偷食
	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wCompNo, wShowType, wPlayType, wTableType, wChipCode, wCardCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wShowType, wPlayType, wTableType, wChipCode, wCardCode from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wFxRateChip from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wFxRateChip  from dbo.eRollTranDtl WITH (nolock)
	), cteBPlayComm as (
	   Select bpd.wCompNo, bps.wBPlayAgentCodeIn as wAgentCodeIn, 'C' as wRollTypeCode, 
		isnull(rt.wTableType,'') as wTableType,	
		isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, rd.wFxRateChip, 
		(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wSettleCommission,0)) as wComm, lc.wDrinkGrp, 		
		isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, isnull(rt.wCardCode,'') as wCardCode,
		rt.wTranNo
	   From eBPlayTranSettle bps
		 inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
		 inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID   
		 inner join cteAllRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
		 inner join cteAllRollTran rt on rt.wTranNo = rd.wTranNo
		 inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
		 Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn		
		Where bps.wRollTranYearMth = @sYear + @sMonth 
		  And isnull(bps.wSettleInstantTranNo,'') =''
		  AND bps.wType='MTHCOMM'
		  And ((ISNULL(rt.wShowType,'') IN ('B','BG','BE') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
		  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)	
		  And isnull(bpd.wCapitalType,'') In ('C','CM')
		Group by bpd.wCompNo, bps.wBPlayAgentCodeIn,
				   isnull(rt.wTableType,''), 
		   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
		   isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
		   rt.wTranNo
	  )
	  Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType, wPlayType, wChipCode,    wCurr,  wCardCode,   wRolling, wDrinkGrp,  
								wCommRate, wComm, wShowType)
	   
	 --  Select bpc.wCompNo, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr,bpc.wCardCode, (bp.wRolling * bpc.wFxRateChip) as wRolling, bpc.wDrinkGrp,
		-- bpc.wCommRate, bpc.wComm, bpc.wShowType
		--from cteBPlayComm bpc
		--inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID		
		Select bpc.wCompNo, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wCardCode, 
			--(bp.wRolling * bpc.wFxRateChip) as wRolling, 
			SUM(isnull(ertr.wRollRatio,0)) AS wRollingRollTranDtl,
			bpc.wDrinkGrp,
			--bpc.wCommRate, sum(bpc.wComm) as wComm, 
			0 as wCommRate,
			0 as wComm,
			bpc.wShowType
		from cteBPlayComm bpc
		inner join 
			eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
		INNER JOIN 
			cteAllRollTranDtl ertd ON bpc.wTranNo = ertd.wTranNo
		INNER JOIN 
			dbo.eRollTranDtlRatio ertr ON ertd.RowID = ertr.wReferRID 
		where
			ertr.wRollTypeCode in ('C', 'MI')
		GROUP BY bpc.wCompNo, bpc.wAgentCodeIn, ertr.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wCardCode, bpc.wDrinkGrp,
				 bpc.wCommRate, bpc.wComm, bpc.wShowType

	/*
	;With cteRolling as (
		Select roll.wTranNo, sum(roll.wRolling) as wRolling 	
			From dbo.eBPlayTranSettle bps
				inner join dbo.eRollTranDtlBPlay rbp with (nolock) on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				inner join dbo.eBPlayTranDtl bpd with (nolock) on bpd.RowID = rbp.wBPlayTranDtlRID			
				inner join dbo.eRollTranDtl rd with (nolock) on rd.RowID = bps.wRollTranDtlRID
				inner join dbo.eRollTran rt with (nolock) on rt.wTranNo = rd.wTranNo
				inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
				inner join dbo.eRollTranDtl roll on roll.wTranNo = rt.wTranNo			
			Where bps.wRollTranYearMth = @sYear + @sMonth 
					And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
					And (rt.wAgentCodeIn = @pAgentCodeIn)
					And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
						 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
					And isnull(bpd.wCapitalType,'') In ('C','CM')		-- CASH Only
					And isnull(bps.wSettleInstantTranNo,'')=''
					And isnull(bps.wCapitalCommission,0)<>0	
			Group by roll.wTranNo
	)	
	, cteBPlayComm as (
		Select bpd.wCompNo, bpd.wAgentCodeIn,  'C' as wRollTypeCode, 
			isnull(rt.wTableType,'') as wTableType, rt.wChipCode, rt.wCardCode, bpd.wCapitalCurrCode as wCurr, sum(roll.wRolling) as wRolling,  rd.wFxRateChip, bps.wCommRate, 
			sum(isnull(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp, 
			isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, rt.wPlayType 
			From dbo.eBPlayTranSettle bps
				inner join dbo.eRollTranDtlBPlay rbp with (nolock) on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				inner join dbo.eBPlayTranDtl bpd with (nolock) on bpd.RowID = rbp.wBPlayTranDtlRID			
				inner join dbo.eRollTranDtl rd with (nolock) on rd.RowID = bps.wRollTranDtlRID
				inner join dbo.eRollTran rt with (nolock) on rt.wTranNo = rd.wTranNo			
				inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
				inner join cteRolling roll on roll.wTranNo=rt.wTranNo
				Left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn			
			Where bps.wRollTranYearMth = @sYear + @sMonth 
					And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
					And (rt.wAgentCodeIn = @pAgentCodeIn)
					And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
						 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
					And isnull(bpd.wCapitalType,'') In ('C','CM')		-- CASH Only
					And isnull(bps.wSettleInstantTranNo,'')=''
					And isnull(bps.wCapitalCommission,0)<>0					
			Group by bpd.wCompNo, bpd.wAgentCodeIn, 
						isnull(rt.wTableType,''), rt.wChipCode,  rt.wCardCode, bpd.wCapitalCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, isnull(rt.wShowType, ''), 
						bpd.wBPlayTranRID, rt.wPlayType
	)
	Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType , wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType)
		Select bpc.wCompNo, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType, bpc.wChipCode, bpc.wCurr, bpc.wCardCode, (bpc.wRolling * bpc.wFxRateChip) as wRolling, bpc.wDrinkGrp,  
				bpc.wCommRate, bpc.wComm, bpc.wShowType, bpc.wPlayType
			from cteBPlayComm bpc
			inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
	*/
	/*
	if isnull((Select sum(wComm) from #sRollList where wShowType in ('B', 'BX')),0)>0
	begin
		/*set @sBPlaySettleRIDLst=
			(Select bps.RowID 
				From dbo.eBPlayTranSettle bps
					inner join dbo.eRollTranDtlBPlay rbp with (nolock) on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
					inner join dbo.eBPlayTranDtl bpd with (nolock) on bpd.RowID = rbp.wBPlayTranDtlRID			
					inner join dbo.eRollTranDtl rd with (nolock) on rd.RowID = bps.wRollTranDtlRID
					inner join dbo.eRollTran rt with (nolock) on rt.wTranNo = rd.wTranNo
					inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
					Left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn			
				Where bps.wRollTranYearMth = @sYear + @sMonth 
						And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
						And (rt.wAgentCodeIn = @pAgentCodeIn)
						And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
							 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
						And isnull(bpd.wCapitalType,'') In ('C','CM')		-- CASH Only
						And isnull(bps.wSettleInstantTranNo,'')=''
						And isnull(bps.wCapitalCommission,0)<>0			
				Group by bpd.wCompNo, bpd.wAgentCodeIn, 
							isnull(rt.wTableType,''), rt.wChipCode,  rt.wCardCode, bpd.wCapitalCurrCode, 
							rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, isnull(rt.wShowType, ''), 
							bpd.wBPlayTranRID, bps.RowID for xml auto, ELEMENTS)
							*/
		set @sBPlaySettleRIDLst=
					(Select bps.RowID
					   From eBPlayTranSettle bps
						 inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
						 inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID   
						 inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
						 inner join eRollTran rt on rt.wTranNo = rd.wTranNo
						 inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
						 Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn		
						Where bps.wRollTranYearMth = @sYear + @sMonth 
						  And isnull(bps.wSettleInstantTranNo,'') =''
						  AND bps.wType='MTHCOMM'
						  And ((ISNULL(rt.wShowType,'')='B' And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
						  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)	
						  And isnull(bpd.wCapitalType,'') In ('C','CM')
						Group by bps.RowID, bpd.wCompNo, bps.wBPlayAgentCodeIn,
								   isnull(rt.wTableType,''), 
						   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
						   isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,'')  for xml auto, ELEMENTS)

		set @sBPlaySettleRIDLst= replace(replace(replace(@sBPlaySettleRIDLst,'</RowID></bps><bps><RowID>',','), '<bps><RowID>',''), '</RowID></bps>','')
	end
	-----------------------------------------------------
	*/
	


	update r set wDrinkGrp=c.wDrinkGrp  
	from #sRollList r
	inner join #sLocCompList c on c.wCompNo=r.wCompNo

	

/********************/

-- select * from #sRateList Order by wAgentCodeIn, wCompNo
/********************/
	declare @sCountRateSet int
	-- Commission List Dtl of Normal Rolling
	--if @pLocationGrp='philip02'
	if (@sLocationGrpSet like '%'+@pLocationGrp+'%')
	begin
		
		Insert into #sCommListDtl (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode, 
								wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
								wRolling, wCommRate, wDrinkRate, 
								wCommOrg,
								wDrinkShareOrg,	
								wDrinkNonShareOrg, 
								wComm, 
								wDrinkShare,
								wDrinkNonShare,	
								wDrinkGrp, wIsBonus, wBonusType, wCondition, wRollTranNo,
								wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wPlayType, 
								wC_Roll_A_Play, wC_Roll_B_Play, wC_Roll_BX_Play, 
								wComm_A_Play, wComm_B_Play, wComm_BX_Play, 
								wCommCurrToLocal_Org, wComm_A_Play_Org, wComm_B_Play_Org, wComm_BX_Play_Org)
		Select r.wCompNo, r.wAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode,
				@sLocationCurrCode as wCurrCodeLocal, 
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal, 
				sum(r.wRolling), max(isnull(ra.wCommRate,0)), max(isnull(ra.wDrinkRate,0)),
				--sum(r.wRolling) * isnull(max(ra.wCommRate),0) as wCommOrg,
				round(sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else r.wComm end)),0) as wCommOrg, -- Edit by Mark 2015/07/19
				sum((CASE WHEN m.wDrinkGrp = 0 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
				sum((CASE WHEN m.wDrinkGrp = 1 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,				
				--round((sum(r.wRolling) * isnull(max(ra.wCommRate),0)) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
				round(sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivide),1),0) as wComm,
				round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) 
						 * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkShare,
				round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0))
						 * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkNonShare,				 			
				r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
				null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, r.wPlayType,
				sum((case when r.wShowType in ('', 'E') then r.wRolling else 0 end)) as wC_Roll_A_Play,
				sum((case when r.wShowType IN('B','BG','BE') then r.wRolling else 0 end)) as wC_Roll_B_Play,
				sum((case when r.wShowType='BX' then r.wRolling else 0 end)) as wC_Roll_BX_Play,
				round(sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivide),1),0) as wComm_A_Play,
				round(sum((case when r.wShowType IN('B','BG','BE') then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivide),1),0) as wComm_B_Play,
				round(sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivide),1),0) as wComm_BX_Play,
				sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivide),1) as wCommCurrToLocal_Org,
				sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivide),1) as wComm_A_Play_Org,
				sum((case when r.wShowType IN('B','BG','BE') then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivide),1) as wComm_B_Play_Org,
				sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivide),1) as wComm_BX_Play_Org
			From #sRollList r
				LEFT Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''  
								and ra.wChipCode=r.wChipCode
								and ra.wCurrCode=r.wCurr 
								and ra.wPlayType=r.wPlayType
				inner Join #sLocCompList m on m.wCompNo = r.wCompNo
				Left Join #sCurrList cu on cu.wCurr = r.wCurr and cu.wToCurr =@sLocationCurrCode 
			--Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wCurr, m.wDrinkGrp
			Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, r.wCardCode, r.wDrinkGrp, r.wChipCode, r.wPlayType 
		
	
			set @sCountRateSet=isnull((Select count(*)
										from #sRollList r
											LEFT JOIN dbo.mCompany mc with (nolock) ON r.wCompNo = mc.wCompNo
											left Join dbo.vwManilaRollCombo ra ON
															mc.wLocationGrp = ra.wLocationGrp
															and ra.wChipCode=r.wChipCode
															and ra.wCurrCode=r.wCurr 
															and ra.wPlayType=r.wPlayType
															and ra.wShowType=r.wShowType
											where ra.wChipCode is null),0)
			----Test
			--Select 'commlistdtl', * from #sCommListDtl
			--Select * from #sRollList
			--Select * from #sRateList

			if @sCountRateSet>0 
			begin
				set @sRtnStatus ='Commission Setting Missing for Rolling'

				goto ErrorHandle
			end
			
	end
	else
	begin
		Insert into #sCommListDtl (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode, 
								wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
								wRolling, wCommRate, wDrinkRate, 
								wCommOrg,
								wDrinkShareOrg,	
								wDrinkNonShareOrg, 
								wComm, 
								wDrinkShare,
								wDrinkNonShare,	
								wDrinkGrp, wIsBonus, wBonusType, wCondition, wRollTranNo,
								wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wComm_A_Play, wComm_B_Play, wComm_BX_Play,
								wCommCurrToLocal_Org, wComm_A_Play_Org, wComm_B_Play_Org, wComm_BX_Play_Org)
		Select r.wCompNo, r.wAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode,
				@sLocationCurrCode as wCurrCodeLocal, 
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal, 
				sum(r.wRolling), max(isnull(ra.wCommRate,0)), max(isnull(ra.wDrinkRate,0)),
				--sum(r.wRolling) * isnull(max(ra.wCommRate),0) as wCommOrg,
				sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else r.wComm end)) as wCommOrg,
				sum((CASE WHEN m.wDrinkGrp = 0 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
				sum((CASE WHEN m.wDrinkGrp = 1 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,				
				--round((sum(r.wRolling) * isnull(max(ra.wCommRate),0)) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
				round(sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivide),1),0) as wComm,
				round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) 
						 * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkShare,
				round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0))
						 * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkNonShare,				 			
				r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
				null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
				round(sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivide),1),0) as wComm_A_Play,
				round(sum((case when r.wShowType IN ('B','BG', 'BE') then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivide),1),0) as wComm_B_Play,
				round(sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivide),1),0) as wComm_BX_Play,
				sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivide),1) as wCommCurrToLocal_Org,
				sum((case when r.wShowType in ('', 'E') then (r.wRolling * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivide),1) as wComm_A_Play_Org,
				sum((case when r.wShowType IN ('B','BG', 'BE') then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivide),1) as wComm_B_Play_Org,
				sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivide),1) as wComm_BX_Play_Org
			From #sRollList r
				inner  Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''
				inner Join #sLocCompList m on m.wCompNo = r.wCompNo
				Left Join #sCurrList cu on cu.wCurr = r.wCurr and cu.wToCurr =@sLocationCurrCode 
			--Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wCurr, m.wDrinkGrp
			Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, r.wCardCode, r.wDrinkGrp, r.wChipCode 
			
			-- Checking Commission Setting Missing for Rolling
			set @sCountRateSet=isnull((Select count(*)
										from #sRollList r
											left  Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode 
														And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''  								
											where ra.wRowId is null),0)
			if @sCountRateSet>0 
			begin
				set @sRtnStatus ='Commission Setting Missing for Rolling'				
				goto ErrorHandle
			end
	end

	

	--Update cd Set wFxRateCurrToLocal=cast(1/wFxRateDivideCurrToLocal as numeric(18,4))
	--	From #sCommListDtl cd where wCurr<>@sLocationCurrCode and wFxRateDivideCurrToLocal<>0


	-- Update HKD Settle's FxRate when there is HKD record
	Update cd Set wSettleCurrCode='HKD', wFxRateCurrToHKD=isnull(cu.wFxRate, 1), wFxRateDivideCurrToHKD=isnull(cu.wFxRateDivide, 1)
		From #sCommListDtl cd
			Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = cd.wAgentCodeIn
			inner Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'



				
	--Update cd Set wFxRateCurrToHKD=cu.wFxRate, wFxRateDivideCurrToHKD=cast(1/cu.wFxRateDivide as numeric(18,4))
	--	From #sCommListDtl cd
	--		Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = cd.wAgentCodeIn
	--		Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = 'HKD' And cu.wToCurr = @sLocationCurrCode
	--	where cd.wCurr =@sLocationCurrCode and cd.wSettleCurrCode ='HKD'
	


	-- Check if any Currcode fxrate Missing

	SET @sMissCurrFxRate = isnull((Select top 1 wCurr from #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0), '')
	IF @sMissCurrFxRate != '' BEGIN
		set @sRtnStatus ='Missing Exchange Rate of Currency'
				
		goto ErrorHandle		
	END


-- select 1,* from #sCommListDtl order by wAgentCodeIn; return;
-- select c.wDnAgentCodeIn, m.wAgentCode, m.wCName  from @CommListDtl c Left Join mAgent m on m.wAgentCodeIn=c.wDnAgentCodeIn
--		Where c.wAgentCodeIn is null Group by c.wDnAgentCodeIn, m.wAgentCode, m.wCName
-- return;
/********************/
	-- Commission List
	Insert into #sCommList (wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode,
							wRolling,
							wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
							wComm, wDrinkShare,wDrinkNonShare,	
							wCommExpSettle,	wCommBFExpSettle, wCommPenaltySettle,
    						wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShare_NegativeRemain, wDrinkNonShare_NegativeRemain,
    						wDrinkToCash, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkGrp,
							wAllowToUse, 
							wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
							wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommCurrToLocal_Org)
				Select r.wCompNo, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode,
						sum((CASE WHEN r.wBonusType != 'BONUS' THEN r.wRolling ELSE 0 END)) as wRolling,
						sum(r.wCommOrg) as wCommOrg,
						sum(r.wDrinkShareOrg) as wDrinkShareOrg,
						sum(r.wDrinkNonShareOrg) as wDrinkNonShareOrg,
						round(sum(r.wComm),0) as wComm,
						round(sum(r.wDrinkShare),0) as wDrinkShare,
						round(sum(r.wDrinkNonShare),0) as wDrinkNonShare,
						0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 
						0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
						0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
						0 as wDrinkToCash, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
						r.wDrinkGrp, '' as wAllowToUse, 
						r.wCurrCodeLocal, r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal,
						r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD,
						sum(r.wCommCurrToLocal_Org) as wCommCurrToLocal_Org
					From #sCommListDtl r
					Where r.wAgentCodeIn is not null							
					Group by r.wCompNo, r.wDrinkGrp, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode, r.wCurrCodeLocal, 
							 r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD

		
		-----------------------------------
		delete from #sLocCompList where wCompNo not in (Select wCompNo from #sRollList where wRolling>0)
		
		if (@sLocationGrpSet like '%'+@pLocationGrp+'%')
		begin
			delete from #sCommRateInstantList		
		end

		set @sRtnStatus ='OK'
		;with cteMthEnd as (		
			Select wCompNo, wAgentCodeIn, wCurr as wCurrCode,
							sum((case when wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll,
							sum((case when wShowType in ('', 'E') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
							sum((case when wShowType IN ('B','BG', 'BE') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
							sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
							sum((case when wShowType in ('B','BX','BG', 'BE') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
							sum((case when wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll,
							sum((case when wShowType IN ('', 'E') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
							sum((case when wShowType IN ('B','BG', 'BE') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
							sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
							sum((case when wShowType in ('B','BX','BG', 'BE') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play
					from #sRollList group by wCompNo, wAgentCodeIn, wCurr
		)			
		insert into #sResult (wCompNoMain, wYearMth, wCompCName, wAgentCode, wAgentCName,
					wCompNo, wAgentCodeIn, wCurrCode, 
					w_TotalRoll, 
					wCommRate, wDrinkRate, 
					wInstCardCodeIn, wInstCardCode,	wInstCardCName, 
					wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, 
					wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
					wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, 
					wRtnStatus, wRtnSettleTran, 
					wCurDateTime, wMinRolling, 
					wLastCompShiftYearMth, 						
					wGlobalPointFxRateToLocal, wLocationGrp, 						
					wC_Roll_A_Play, wC_Roll_B_Play,wC_Roll_BX_Play, wC_Roll_B_BX_Play, 
					wMI_Roll_A_Play, wMI_Roll_B_Play,wMI_Roll_BX_Play, wMI_Roll_B_BX_Play, 
					wCommRate_MI,
					wInstantCardCodeInBPlay)					
		Select  @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, c.wCName as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
			e.wCompNo, e.wAgentCodeIn, e.wCurrCode, 
			(e.wC_Roll+e.wMI_Roll) as w_TotalRoll,					
			i.wCommRate as wCommRate, i.wDrinkRate as wDrinkRate,
			isnull(@sInstCard,'') as wInstCardCodeIn, isnull(@sInstCardCode,'') as wInstCardCode, isnull(@sInstCardCName,'') as wInstCardCName,
			isnull(@sExpCard1,'') as wExpCard1CodeIn, isnull(@sExpCard1Code,'')	as wExpCard1Code, isnull(@sExpCard1CName,'') as wExpCard1CName,				
			isnull(@sExpCard2,'') as wExpCard2CodeIn, isnull(@sExpCard2Code,'')	as wExpCard2Code, isnull(@sExpCard2CName,'') as wExpCard2CName,				
			isnull(@sBFExpCard,'') as wBFExpCardCodeIn,	isnull(@sBFExpCardCode,'') as wBFExpCardCode, isnull(@sBFExpCardCName,'') as wBFExpCardCName,	
			isnull(s.wStatus,'OK')   as wRtnStatus, cast(@sProcessType as nvarchar(100)) as wRtnSettleTran,
			@sCurDateTime as wCurDateTime,  @sMinRolling as wMinRolling,
			@sLastCompShiftYearMth as wLastCompShiftYearMth, 				
			@sGlobalPointFxRate, @pLocationGrp,
			e.wC_Roll_A_Play , e.wC_Roll_B_Play, e.wC_Roll_BX_Play, e.wC_Roll_B_BX_Play, 
			e.wMI_Roll_A_Play , e.wMI_Roll_B_Play, e.wMI_Roll_BX_Play, e.wMI_Roll_B_BX_Play,
			i.wCommRate_MI as wCommRate_MI, 
			isnull(@sInstantCardCodeInBPlay,'') as wInstantCardCodeInBPlay				
		from #sLocCompList c
		Left Join cteMthEnd e on c.wCompNo = e.wCompNo
		Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn			
		Left Join #sCommRateInstantList i on i.wCompNo=c.wCompNo
		Left Join #sRollStatusList s on s.wCompNo =e.wCompNo and s.wAgentCodeIn=e.wAgentCodeIn		
		Where c.wStatus ='A'  
				and (e.wC_Roll<>0 or e.wMI_Roll<>0)
		Order by e.wCompNo, e.wCurrCode, m.wSort1, m.wSort2, m.wSort3, c.wDrinkGrp, c.wSortSeq
		-- 
		set @sLocationGrpSet_Roll=''
		;with cteLocationGrp as(
			Select c.wCompNo, c.wLocationGrp
			from #sResult e
			inner join #sLocCompList c on c.wCompNo=e.wCompNo
			group by c.wCompNo, c.wLocationGrp 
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
			wConfirm, wCompNoMain, wYearMth, wCompCName, wAgentCode, wAgentCName,
			wCompNo, wAgentCodeIn, wCurrCode, 
			w_TotalRoll, 
			wCommRate, wDrinkRate, 
			wInstCardCodeIn, wInstCardCode,	wInstCardCName, 
			wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, 
			wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
			wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, 
			wRtnStatus, wRtnSettleTran, 
			wCurDateTime, wMinRolling, 
			wLastCompShiftYearMth, 						
			wGlobalPointFxRateToLocal, wLocationGrp, 						
			wC_Roll_A_Play, wC_Roll_B_Play,wC_Roll_BX_Play, wC_Roll_B_BX_Play, 
			wMI_Roll_A_Play, wMI_Roll_B_Play,wMI_Roll_BX_Play, wMI_Roll_B_BX_Play,
			wCommRate_MI,
			wLocationGrpLst, wInstantCardCodeInBPlay 
	From 
		#sResult 
	Order by 
		wAgentCode, wSortSeq
	return 
		

	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sRollStatusList') IS NOT NULL
		DROP TABLE #sRollStatusList
	IF OBJECT_ID('tempdb..#sCommList') IS NOT NULL
		DROP TABLE #sCommList
	IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
		DROP TABLE #sCommListDtl
	IF OBJECT_ID('tempdb..#sAgentUnShowList') IS NOT NULL
		DROP TABLE #sAgentUnShowList
	IF OBJECT_ID('tempdb..#sCardList') IS NOT NULL
		DROP TABLE #sCardList
	IF OBJECT_ID('tempdb..#sCommRateInstantList') IS NOT NULL
		DROP TABLE #sCommRateInstantList
	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp



	IF OBJECT_ID('tempdb..#sCompList_instant') IS NOT NULL
		DROP TABLE #sCompList_instant
	IF OBJECT_ID('tempdb..#sCurrListTmp') IS NOT NULL
		DROP TABLE #sCurrListTmp
	IF OBJECT_ID('tempdb..#sParatmeters') IS NOT NULL
		DROP TABLE #sParatmeters
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sAgentSettleAtHKDList') IS NOT NULL
		DROP TABLE #sAgentSettleAtHKDList
	IF OBJECT_ID('tempdb..#sFirstRollTranList') IS NOT NULL
		DROP TABLE #sFirstRollTranList
		IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#sRateList_Fill') IS NOT NULL
		DROP TABLE #sRateList_Fill
	IF OBJECT_ID('tempdb..#sRollList_Fill') IS NOT NULL
		DROP TABLE #sRollList_Fill 	
	IF OBJECT_ID('tempdb..#sCommRateManilaLst') IS NOT NULL
		DROP TABLE #sCommRateManilaLst 		
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END
SET ANSI_NULLS ON

GO
