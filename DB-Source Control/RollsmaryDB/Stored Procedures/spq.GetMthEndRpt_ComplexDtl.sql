SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMthEndRpt_ComplexDtl]
(	
	/*	
		exec spq.GetMthEndRpt_ComplexDtl 0, '201211', '1000010180', '', 'H', 'Y','mac01', 'N'
		exec spq.GetMthEndRpt_ComplexDtl 0, '201211', '1000010180', '', 'H', 'N','mac01', 'N'
		exec spq.GetMthEndRpt_ComplexDtl 0, '201209', '1000010038', '', 'D', 'N','mac01', 'N'
		//
		exec spq.GetMthEndRpt_ComplexDtl 0, '201506', '2800022891', '', 'H', 'N','mac01', 'N'
		exec spq.GetMthEndRpt_ComplexDtl 0, '201504', '1000010180', '', 'D', 'N','philip02', ''
		exec spq.GetMthEndRpt_ComplexDtl 0, '201504', '1000010180', '', 'D', 'N','', ''
		exec spq.GetMthEndRpt_ComplexDtl 0, '201403', '1000010180', '', 'D', 'N','mac01', ''
		exec spq.GetMthEndRpt_ComplexDtl 0, '201403', '1000010180', '', 'D', 'N','philip02', ''
		//
		exec spq.GetMthEndRpt_ComplexDtl 0, '201505', '1000051038', '', 'H', 'N','philip02', 'N'
		exec spq.GetMthEndRpt_ComplexDtl 0, '201505', '1000051038', '', 'D', 'N','philip02', 'N'

		--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
	@pCompNo int,
	@pCageCodeIn varchar(14),
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pTranType varchar(1),
	@pIsSHRMode varchar(1) = 'N', -- Only Enable SHR mode in report
	@pLocationGrp VARCHAR(15) = '',
	@pTryRunMode	VARCHAR(1)= 'N', --'Y' is use eSettleTranDtl_TryRun,
	@pShowType varchar(1)='A'			-- A= A + BX 數, B= B 數 Only, '' = All
)
AS
BEGIN
	SET NOCOUNT ON
-- for dbml
/*
	DECLARE @stemp Table
    (
		wCompCName nvarchar(30),
		wCageCName nvarchar(30),
		wShareGrp nvarchar(18) default '',
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wDnAgentCode nvarchar(20),
		wDnAgentCName nvarchar(30),
		wAgentCode_Display nvarchar(30),
		wDnAgentCode_Display nvarchar(30),
		wCompNo int,
		wCageCodeIn nvarchar(14),
		wAgentCodeIn varchar(18) default '',
		wDnAgentCodeIn varchar(18) default '',
		wCurrCode nvarchar(5) default '',    	
		wC_Roll NUMERIC(18,4) default 0, 	
		wC_Comm NUMERIC(18,4) default 0,
		wC_Drink NUMERIC(18,4) default 0,
		wS_Roll NUMERIC(18,4) default 0,  	
		wS_Comm NUMERIC(18,4) default 0,
		wS_Drink NUMERIC(18,4) default 0,
		wI_Roll NUMERIC(18,4) default 0,    	 	
		wI_Comm NUMERIC(18,4) default 0,
		wI_Drink NUMERIC(18,4) default 0,
		wCI_Roll NUMERIC(18,4) default 0,    	
		wCI_Comm NUMERIC(18,4) default 0,
		wCI_Drink NUMERIC(18,4) default 0,
		wCI_CommToComp NUMERIC(18,4) default 0,		
		wTOTIOU_Roll NUMERIC(18,4) default 0,    	
		wTOTIOU_Comm NUMERIC(18,4) default 0,
		wTOTIOU_Drink NUMERIC(18,4) default 0,
		wDOWN_Roll NUMERIC(18,4) default 0,
		wDOWN_Comm NUMERIC(18,4) default 0,
		wDOWN_Drink NUMERIC(18,4) default 0,
		wAllComm NUMERIC(18,4) default 0,
		wBFDrink NUMERIC(18,4) default 0,  
		wBFExp NUMERIC(18,4) default 0,
		wBFExpDeduct NUMERIC(18,4) default 0,
		wPenaltyDeduct NUMERIC(18,4) default 0,    	
		wPenalty NUMERIC(18,4) default 0,
		wBFPenalty NUMERIC(18,4) default 0,
		wCurTotComm NUMERIC(18,4) default 0,
		wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkTotRemain NUMERIC(18,4),
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,	
		wDrinkPeriod NUMERIC(18,4) default 0,	
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
		wDrinkGrp int,
		wSettleLevel int,
		wTranType nvarchar(3), --H: header, --D: Detail,
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,
		wGlobalPointUse_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointUse_InHKD_Real NUMERIC(18,4) default 0,
		wGlobalPointFxRateToLocal NUMERIC(18,4) default 0,
		wCommissionCutoffHKD NUMERIC(18,4) default 0,
		wCurTotExp_Org NUMERIC(18,4) default 0,
		wCurTotExpFxRate NUMERIC(18,4) default 0,
		wSettleTranNo nvarchar(15),
		wLocationGrp varchar(15)
    );
	SELECT * from @stemp;return;
	--*/

    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	/*
	DECLARE @sRollCommList Table
    (
    	wCompNo int,    		
		--- Cash
    	wC_Roll NUMERIC(18,4) default 0, 
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		--- 股本
		wS_Roll NUMERIC(18,4) default 0, 
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
    	--- IOU
		wI_Roll NUMERIC(18,4) default 0, 
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
    	--- 公司Ｕ
    	wCI_Roll NUMERIC(18,4) default 0,    	
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
		--- IOU + 公司Ｕ
    	wTOTIOU_Roll NUMERIC(18,4) default 0,    	
    	wTOTIOU_Comm NUMERIC(18,4) default 0,
		wTOTIOU_Drink NUMERIC(18,4) default 0,
		--- 下線
		wDOWN_Roll NUMERIC(18,4) default 0,
    	wDOWN_Comm NUMERIC(18,4) default 0,
		wDOWN_Drink NUMERIC(18,4) default 0
		unique clustered (wCompNo)
    );	  
	*/ 
    --DECLARE @sMthEndLst Table
	CREATE Table #sMthEndLst
    (
		wRowId bigint,
    	wCompNo int,
		wCageCodeIn varchar(14),
		wShareGrp nvarchar(10) default '',
    	wAgentCodeIn varchar(14) default '',
    	wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
    	wAgentCName nvarchar(30),
    	wDnAgentCodeIn varchar(14) default '',
    	wDnAgentCode nvarchar(20),
    	wDnAgentCode_Display nvarchar(30),
		wDnAgentCName nvarchar(30),
    	wCurrCode varchar(3) default '',    	
		--- Cash
    	wC_Roll NUMERIC(22,4) default 0, 
    	wC_CommRate NUMERIC(18,4) default 0,
    	wC_DrinkRate NUMERIC(18,4) default 0,   	
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		--- 股本
		wS_Roll NUMERIC(22,4) default 0,    	
    	wS_CommRate NUMERIC(18,4) default 0,
    	wS_DrinkRate NUMERIC(18,4) default 0,   	
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
    	--- IOU
		wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,4) default 0,
    	wI_DrinkRate NUMERIC(18,4) default 0,   	
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
    	--- 公司Ｕ
		wCI_Roll NUMERIC(22,4) default 0,
		wCI_CommRate NUMERIC(18,4) default 0,
    	wCI_DrinkRate NUMERIC(18,4) default 0,   	    	    	
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
		--- CIOU交公司, IOU + 公司Ｕ
		wCI_CommToComp NUMERIC(18,4) default 0,
    	wTOTIOU_Roll NUMERIC(22,4) default 0,    	
    	wTOTIOU_Comm NUMERIC(18,4) default 0,
		wTOTIOU_Drink NUMERIC(18,4) default 0,
		--- 下線
		wDOWN_Roll NUMERIC(22,4) default 0,
    	wDOWN_Comm NUMERIC(18,4) default 0,
		wDOWN_Drink NUMERIC(18,4) default 0,
		---
		wAllComm NUMERIC(18,4) default 0,
    	wBFDrink NUMERIC(18,4) default 0,  
    	wBFExp NUMERIC(18,4) default 0,
        wBFExpDeduct NUMERIC(18,4) default 0,
        wBFPenalty NUMERIC(18,4) default 0,
        wPenaltyDeduct NUMERIC(18,4) default 0,    	
        wPenalty NUMERIC(18,4) default 0,
    	wCurTotComm NUMERIC(18,4) default 0,
    	wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkTotRemain NUMERIC(18,4),
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkPeriod NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,		
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
		wDrinkGrp int,
		wSettleLevel int,
		wTranType varchar(3), --H: header, --D: Detail,
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,
		wGlobalPointUse_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointFxRateToLocal NUMERIC(12,6) default 0,
		wCommissionCutoffHKD NUMERIC(18,4) default 0,
		wCurTotExp_Org NUMERIC(18,4) default 0,
		wCurTotExpFxRate NUMERIC(12,6) default 0,
		wSettleTranNo varchar(14),
		wLocationGrp varchar(15),	
		unique clustered (wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wRowId)
    );	   
	Create table #sShareList
    (	
		wAgentCodeIn varchar(14) primary key
    );
    --------------------------------------------------------------------------------------		
    Declare @sYear varchar(4), @sMonth varchar(2)
    Declare @sAgentCode nvarchar(20), @sAgentCName nvarchar(30)
	Declare @sCompCodeIn varchar(14)
	Declare @sIsOversea varchar(2)
	SET @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);
	SET @sCompCodeIn = (Select wAgentCodeIn from mAgent Where wAgentCode='COMPANY' And wType ='SYS')
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);	
	Select @sAgentCode=wAgentCode, @sAgentCName=wCName From mAgent Where wAgentCodeIn=@pAgentCodeIn;
	--------------------------------------------------------------------------------------
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
--select * from @sLineGrpLst
	-- SHR_MODE ----------------------------------------------------------------	
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END
	--ONLY run SHR on report
	IF (ISNULL(@pIsSHRMode, 'N') = 'Y' and @sSHRInterfaceOn = 'Y')
	BEGIN
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @pYearMth, 'N', 'N', '', @pAgentCodeIn, '0', @pIsSHRMode) vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList Select @pAgentCodeIn as wAgentCodeIn, @pAgentCodeIn as wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
	END
	--------------------------------------------------------------------------------------
	----- BF Drink to Cash (Get Setting) (Only Share Drink (共用) can change to cash)
	Declare @sDrinkToCashRate NUMERIC(18,4), @sDrinkToCashRate_Share NUMERIC(18,4), @sEndDateStr varchar(8),  
		@sDefaultMainCompNo int, @sDefaultMainCageCodeIn varchar(14)
	Declare @sAgentDrinkToCashRate NUMERIC(18,4)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	
	Select @sDefaultMainCageCodeIn = (select top 1 wCageCodeIn From mCage Where wCompNo = @sDefaultMainCageCodeIn )
	Select @sEndDateStr= Convert(varchar(8), wEndDate, 112) From mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo And wYear + wMonth = @pYearMth And wCageCodeIn = @sDefaultMainCageCodeIn;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleItemSet VARCHAR(1),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1);

	SET @sTable = 'eSettleItemSetV2';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSet OUTPUT;

	SET @sTable = 'eSettleTran_TryRun';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	SET @sTable = 'eSettleTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;
							
	;WITH cteAllSettleItemSet AS (
	   SELECT wDrinkToCashRate, wDrinkToCashRate_Share, wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wLineGrp FROM dbo.eSettleItemSetV2 AS esis with (nolock)
	   UNION ALL
	   SELECT wDrinkToCashRate, wDrinkToCashRate_Share, wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wLineGrp FROM arch.vwSettleItemSetV2 AS vsis with (nolock) WHERE @sUseArcheSettleItemSet = 'Y'
	)
	Select top 1 @sDrinkToCashRate = isnull(wDrinkToCashRate,0)/10 , 
				 @sDrinkToCashRate_Share = isnull(wDrinkToCashRate_Share,0)/10
		From cteAllSettleItemSet
		Where wRollTypeCode ='C' And wType='D' And (wDrinkToCashRate <>0 Or wDrinkToCashRate_Share <>0)
			And (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
			And wLineGrp=@pLineGrp

	---- Get Share List
	--Insert into #sShareList 	
	--	Select e.wAgentCodeIn from eCreditTran e 
	--		inner join
	--			(Select wAgentCodeIn, MAX(wCurDateTime) as wInputDateTime from eCreditTran 
	--				Where convert(nvarchar(8), wCurDateTime, 112) <=@sEndDateStr
	--			 Group by wAgentCodeIn) as c
	--			 on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime
	--		Where e.wCapitalAmt > 0 And Convert(nvarchar(8),e.wCurDateTime, 112) <= @sEndDateStr
	--			And e.wAgentCodeIn = @pAgentCodeIn

	Insert into #sShareList
		SELECT e.wAgentCodeIn
		FROM eCreditTran e
		INNER JOIN (
			SELECT wAgentCodeIn,
				e.wCurrCode,
				max(wCurDateTime) AS wInputDateTime
			FROM eCreditTran e  with (nolock)
			WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
			GROUP BY wAgentCodeIn,
				e.wCurrCode
			) c
			ON e.wAgentCodeIn = c.wAgentCodeIn
				AND e.wCurrCode = c.wCurrCode
				AND e.wCurDateTime = c.wInputDateTime
		WHERE (
				e.wCapitalAmt > 0
				OR e.wForeignCapitalAmt > 0
				)
			AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
		GROUP BY e.wAgentCodeIn
	--- Add AgentLevel 1 and (AgentLevel =0 And wagentcode='COMPANY') to Share List (after 201405, 之前D週期用錯左Agent DrinkToCash計)
	Insert into #sShareList 	
		Select e.wAgentCodeIn from mAgent e  with (nolock)
			Where e.wAgentCodeIn = @pAgentCodeIn And wAgentLevel=1 And wType ='AGENT' And wAgentCode between 'A' And 'Z' 
					And len(wAgentCode)=1 And @pYearMth >= '201405'
		Union All
		Select e.wAgentCodeIn from mAgent e  with (nolock)
			Where e.wAgentCodeIn = @pAgentCodeIn And wAgentLevel=0 And wType ='SYS' And wAgentCode='COMPANY'
					 And @pYearMth >= '201405'

	----
	SET @sAgentDrinkToCashRate = @sDrinkToCashRate;
	IF (select count(*) from #sShareList) > 0 BEGIN
		SET @sAgentDrinkToCashRate = @sDrinkToCashRate_Share;
	END
--select @sDrinkToCashRate, @sDrinkToCashRate_Share
--select * from #sShareList;return;
    --------------------------------------------------------------------------------------		
    -- Insert Commission Record To Variable Table
	IF (@pTranType = 'H') BEGIN

		IF (@pTryRunMode = 'Y') BEGIN
			;With cteAllSettleTranDtl_TryRun AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wC_CommOrg, 
				wC_DrinkOrg, wS_RollOrg, wS_CommOrg, wS_DrinkOrg, wI_RollOrg, wI_CommOrg, wI_DrinkOrg, wCI_RollOrg, wCI_CommOrg, 
				wCI_DrinkOrg, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate, wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate,
				wYearMth, wTranType, wSettleLineGrp, wLocationGrp, wShowType, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain,
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo
				FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wC_CommOrg, 
				wC_DrinkOrg, wS_RollOrg, wS_CommOrg, wS_DrinkOrg, wI_RollOrg, wI_CommOrg, wI_DrinkOrg, wCI_RollOrg, wCI_CommOrg, 
				wCI_DrinkOrg, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate, wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate,
				wYearMth, wTranType, wSettleLineGrp, wLocationGrp, wShowType, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain,
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo
				FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
			), cteAllSettleTran_TryRun AS (
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM dbo.eSettleTran_TryRun AS esttr with (nolock) 
				UNION ALL
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM arch.vwSettleTran_TryRun AS vsttr with (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
			), cteRollComm as (
				Select e.wSettleCompNo, e.wSettleCageCodeIn, e.wCurrCode,
					----
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull(e.wC_RollOrg,0) ELSE 0 END)) as wC_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wC_CommOrg,0) ELSE 0 END)) as wC_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wC_DrinkOrg,0) ELSE 0 END)) as wC_Drink, 
					---
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull(e.wS_RollOrg,0) ELSE 0 END)) as wS_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wS_CommOrg,0) ELSE 0 END)) as wS_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wS_DrinkOrg,0) ELSE 0 END)) as wS_Drink, 
					---
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull(e.wI_RollOrg,0) ELSE 0 END)) as wI_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_CommOrg,0) ELSE 0 END)) as wI_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_DrinkOrg,0) ELSE 0 END)) as wI_Drink, 
					---
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull(e.wCI_RollOrg,0) ELSE 0 END)) as wCI_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wCI_CommOrg,0) ELSE 0 END)) as wCI_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wCI_DrinkOrg,0) ELSE 0 END)) as wCI_Drink,
					---
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull(e.wI_RollOrg,0)+
							isnull(e.wCI_RollOrg,0) 
						ELSE 0 END)) as wTOTIOU_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_CommOrg,0)+isnull(e.wCI_CommOrg,0) ELSE 0 END)) as wTOTIOU_Comm,
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_DrinkOrg,0)+isnull(e.wCI_DrinkOrg,0) ELSE 0 END)) as wTOTIOU_Drink,
					---
					SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN 
							isnull(e.wC_RollOrg,0)+
							isnull(e.wS_RollOrg,0)+
							isnull(e.wI_RollOrg,0)+
							isnull(e.wCI_RollOrg,0) 
						ELSE 0 END)) as wDOWN_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_CommOrg,0)+isnull(e.wS_CommOrg,0)+isnull(e.wI_CommOrg,0)+isnull(e.wCI_CommOrg,0) ELSE 0 END)) as wDOWN_Comm,
					SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_DrinkOrg,0)+isnull(e.wS_DrinkOrg,0)+isnull(e.wI_DrinkOrg,0)+isnull(e.wCI_DrinkOrg,0) ELSE 0 END)) as wDOWN_Drink
					/*
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wC_RollOrg ELSE e.wC_Roll END),0) ELSE 0 END)) as wC_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wC_Comm,0) ELSE 0 END)) as wC_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wC_Drink,0) ELSE 0 END)) as wC_Drink, 
					---
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wS_RollOrg ELSE e.wS_Roll END),0) ELSE 0 END)) as wS_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wS_Comm,0) ELSE 0 END)) as wS_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wS_Drink,0) ELSE 0 END)) as wS_Drink, 
					---
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END),0) ELSE 0 END)) as wI_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_Comm,0) ELSE 0 END)) as wI_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_Drink,0) ELSE 0 END)) as wI_Drink, 
					---
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END),0) ELSE 0 END)) as wCI_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wCI_Comm,0) ELSE 0 END)) as wCI_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wCI_Drink,0) ELSE 0 END)) as wCI_Drink,
					---
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END),0)+
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END),0) 
						ELSE 0 END)) as wTOTIOU_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_Comm,0)+isnull(e.wCI_Comm,0) ELSE 0 END)) as wTOTIOU_Comm,
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_Drink,0)+isnull(e.wCI_Drink,0) ELSE 0 END)) as wTOTIOU_Drink,
					---
					SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN 
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wC_RollOrg ELSE e.wC_Roll END),0)+
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wS_RollOrg ELSE e.wS_Roll END),0)+
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END),0)+
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END),0) 
						ELSE 0 END)) as wDOWN_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_Comm,0)+isnull(e.wS_Comm,0)+isnull(e.wI_Comm,0)+isnull(e.wCI_Comm,0) ELSE 0 END)) as wDOWN_Comm,
					SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_Drink,0)+isnull(e.wS_Drink,0)+isnull(e.wI_Drink,0)+isnull(e.wCI_Drink,0) ELSE 0 END)) as wDOWN_Drink
					*/
				From cteAllSettleTranDtl_TryRun e  with (nolock)
				Left Join mAgent m  with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join mAgent m1  with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where e.wYearMth=@pYearMth And e.wTranType = 'D'
					And (@pAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @pLineGrp
					And (@pLocationGrp = ''  or e.wLocationGrp = @pLocationGrp)	
					And (@pShowType ='' 
						or (@pShowType ='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
						or (@pShowType='B' and e.wShowType IN ('B', 'BE'))
				    )				
				Group by wSettleCompNo, wSettleCageCodeIn, wCurrCode 
			)
			Insert into #sMthEndLst
				Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn,(CASE WHEN isnull(m.wGroupNo, '') ='' THEN m.wShareGrp ELSE m.wGroupNo END) as wShareGrp, e.wAgentCodeIn,
						m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName,
						rc.wCurrCode, 
						rc.wC_Roll, e.wC_CommRate, e.wC_DrinkRate, rc.wC_Comm, rc.wC_Drink, 
						rc.wS_Roll, e.wS_CommRate, e.wS_DrinkRate, rc.wS_Comm, rc.wS_Drink, 
						rc.wI_Roll, e.wI_CommRate, e.wI_DrinkRate, rc.wI_Comm, rc.wI_Drink, 
						rc.wCI_Roll, e.wCI_CommRate, e.wCI_DrinkRate, rc.wCI_Comm, rc.wCI_Drink, 
						0 as wCI_CommToComp,
						rc.wTOTIOU_Roll, rc.wTOTIOU_Comm, rc.wTOTIOU_Drink,
						rc.wDOWN_Roll, rc.wDOWN_Comm, rc.wDOWN_Drink,
						(rc.wC_Comm + rc.wS_Comm + rc.wI_Comm + rc.wCI_Comm) as wAllComm,
						e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, isnull(e.wCurTotComm,0), 
						isnull(e.wCurTotDrink,0), e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
						isnull(e.wDrinkToCash,0), e.wExpRemain, e.wCommission, e.wCommissionCutoff, @sAgentDrinkToCashRate as wDrinkToCashRate,
						e.wDrinkGrp, e.wSettleLevel, e.wTranType, e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr,
						t.wGlobalPointFxRateToLocal, e.wCommissionCutoffHKD,e.wCurTotExp_Org, e.wCurTotExpFxRate, e.wSettleTranNo, e.wLocationGrp 
					From cteAllSettleTranDtl_TryRun e  with (nolock)
					Left Join cteAllSettleTran_TryRun t on t.wAgentCodeIn = e.wAgentCodeIn And t.wSettleTranNo = e.wSettleTranNo And t.wStatus != 'X'
					Left Join mAgent m  with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join mAgent m1 with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					Left Join cteRollComm rc on rc.wSettleCompNo = e.wSettleCompNo And rc.wSettleCageCodeIn =e.wSettleCageCodeIn
					Where e.wYearMth=@pYearMth 
						And (@pTranType = '' Or e.wTranType = @pTranType)						
						--And (@pAgentCodeIn ='' or e.wAgentCodeIn = @pAgentCodeIn) 
						And (@pAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
						And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @pLineGrp
						And
							(@pLocationGrp = ''  or e.wLocationGrp = @pLocationGrp)
						And ( ( (@pShowType ='' 
								or (@pShowType ='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
								or (@pShowType='B' and e.wShowType IN ('B', 'BE'))
								) 
							and @pTranType ='D')
							or
							@pTranType ='H')

		END
		ELSE BEGIN
			;WITH cteAllSettleTranDtl AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wC_CommOrg, 
				wC_DrinkOrg, wS_RollOrg, wS_CommOrg, wS_DrinkOrg, wI_RollOrg, wI_CommOrg, wI_DrinkOrg, wCI_RollOrg, wCI_CommOrg, 
				wCI_DrinkOrg, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate, wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate,
				wYearMth, wTranType, wSettleLineGrp, wLocationGrp, wShowType, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain,
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo 
				FROM dbo.eSettleTranDtl AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wC_CommOrg, 
				wC_DrinkOrg, wS_RollOrg, wS_CommOrg, wS_DrinkOrg, wI_RollOrg, wI_CommOrg, wI_DrinkOrg, wCI_RollOrg, wCI_CommOrg, 
				wCI_DrinkOrg, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate, wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate,
				wYearMth, wTranType, wSettleLineGrp, wLocationGrp, wShowType, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain,
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo 
				FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
			), cteRollComm as (
					Select e.wSettleCompNo, e.wSettleCageCodeIn, e.wCurrCode,
						----
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
						isnull(e.wC_RollOrg,0) ELSE 0 END)) as wC_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wC_CommOrg,0) ELSE 0 END)) as wC_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wC_DrinkOrg,0) ELSE 0 END)) as wC_Drink, 
						---
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull(e.wS_RollOrg,0) ELSE 0 END)) as wS_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wS_CommOrg,0) ELSE 0 END)) as wS_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wS_DrinkOrg,0) ELSE 0 END)) as wS_Drink, 
						---
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull(e.wI_RollOrg,0) ELSE 0 END)) as wI_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_CommOrg,0) ELSE 0 END)) as wI_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_DrinkOrg,0) ELSE 0 END)) as wI_Drink, 
						---
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull(e.wCI_RollOrg,0) ELSE 0 END)) as wCI_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wCI_CommOrg,0) ELSE 0 END)) as wCI_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wCI_DrinkOrg,0) ELSE 0 END)) as wCI_Drink,
						---
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
								isnull(e.wI_RollOrg,0)+
								isnull(e.wCI_RollOrg,0) 
							ELSE 0 END)) as wTOTIOU_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_CommOrg,0)+isnull(e.wCI_CommOrg,0) ELSE 0 END)) as wTOTIOU_Comm,
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_DrinkOrg,0)+isnull(e.wCI_DrinkOrg,0) ELSE 0 END)) as wTOTIOU_Drink,
						---
						SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN 
								isnull(e.wC_RollOrg,0)+
								isnull(e.wS_RollOrg,0)+
								isnull(e.wI_RollOrg,0)+
								isnull(e.wCI_RollOrg,0) 
							ELSE 0 END)) as wDOWN_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_CommOrg,0)+isnull(e.wS_CommOrg,0)+isnull(e.wI_CommOrg,0)+isnull(e.wCI_CommOrg,0) ELSE 0 END)) as wDOWN_Comm,
						SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_DrinkOrg,0)+isnull(e.wS_DrinkOrg,0)+isnull(e.wI_DrinkOrg,0)+isnull(e.wCI_DrinkOrg,0) ELSE 0 END)) as wDOWN_Drink
						/*
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wC_RollOrg ELSE e.wC_Roll END),0) ELSE 0 END)) as wC_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wC_Comm,0) ELSE 0 END)) as wC_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wC_Drink,0) ELSE 0 END)) as wC_Drink, 
						---						
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wS_RollOrg ELSE e.wS_Roll END),0) ELSE 0 END)) as wS_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wS_Comm,0) ELSE 0 END)) as wS_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wS_Drink,0) ELSE 0 END)) as wS_Drink, 
						---
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END),0) ELSE 0 END)) as wI_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_Comm,0) ELSE 0 END)) as wI_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_Drink,0) ELSE 0 END)) as wI_Drink, 
						---
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END),0) ELSE 0 END)) as wCI_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wCI_Comm,0) ELSE 0 END)) as wCI_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wCI_Drink,0) ELSE 0 END)) as wCI_Drink,
						---
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN 
								isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END),0)+
								isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END),0) 
							ELSE 0 END)) as wTOTIOU_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_Comm,0)+isnull(e.wCI_Comm,0) ELSE 0 END)) as wTOTIOU_Comm,
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wI_Drink,0)+isnull(e.wCI_Drink,0) ELSE 0 END)) as wTOTIOU_Drink,
						---
						SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN 
								isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wC_RollOrg ELSE e.wC_Roll END),0)+
								isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wS_RollOrg ELSE e.wS_Roll END),0)+
								isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END),0)+
								isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END),0)
							ELSE 0 END)) as wDOWN_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_Comm,0)+isnull(e.wS_Comm,0)+isnull(e.wI_Comm,0)+isnull(e.wCI_Comm,0) ELSE 0 END)) as wDOWN_Comm,
						SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_Drink,0)+isnull(e.wS_Drink,0)+isnull(e.wI_Drink,0)+isnull(e.wCI_Drink,0) ELSE 0 END)) as wDOWN_Drink
						*/
					From cteAllSettleTranDtl e  with (nolock) 
					Left Join mAgent m  with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join mAgent m1  with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					Where e.wYearMth=@pYearMth And e.wTranType = 'D'
						And (@pAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
						And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @pLineGrp
						And (@pLocationGrp = ''  or e.wLocationGrp = @pLocationGrp)	
						And (@pShowType ='' 
								or (@pShowType ='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
								or (@pShowType='B' and e.wShowType IN ('B','BE'))
							)				
					Group by wSettleCompNo, wSettleCageCodeIn, wCurrCode 
				),
				cteAllSettleTran AS (
				   SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM dbo.eSettleTran AS est with (nolock) 
				   UNION ALL
				   SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM arch.vwSettleTran AS vst with (nolock) WHERE @sUseArcheSettleTran = 'Y'
				)
				Insert into #sMthEndLst
					Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn,(CASE WHEN isnull(m.wGroupNo, '') ='' THEN m.wShareGrp ELSE m.wGroupNo END) as wShareGrp, e.wAgentCodeIn,
							m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName,
							rc.wCurrCode, 
							rc.wC_Roll, e.wC_CommRate, e.wC_DrinkRate, rc.wC_Comm, rc.wC_Drink, 
							rc.wS_Roll, e.wS_CommRate, e.wS_DrinkRate, rc.wS_Comm, rc.wS_Drink, 
							rc.wI_Roll, e.wI_CommRate, e.wI_DrinkRate, rc.wI_Comm, rc.wI_Drink, 
							rc.wCI_Roll, e.wCI_CommRate, e.wCI_DrinkRate, rc.wCI_Comm, rc.wCI_Drink, 
							0 as wCI_CommToComp,
							rc.wTOTIOU_Roll, rc.wTOTIOU_Comm, rc.wTOTIOU_Drink,
							rc.wDOWN_Roll, rc.wDOWN_Comm, rc.wDOWN_Drink,
							(rc.wC_Comm + rc.wS_Comm + rc.wI_Comm + rc.wCI_Comm) as wAllComm,
							e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, isnull(e.wCurTotComm,0), 
							isnull(e.wCurTotDrink,0), e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
							isnull(e.wDrinkToCash,0), e.wExpRemain, e.wCommission, e.wCommissionCutoff, @sAgentDrinkToCashRate as wDrinkToCashRate,
							e.wDrinkGrp, e.wSettleLevel, e.wTranType, e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, 
							t.wGlobalPointFxRateToLocal, e.wCommissionCutoffHKD, e.wCurTotExp_Org, e.wCurTotExpFxRate, e.wSettleTranNo, e.wLocationGrp 
						From cteAllSettleTranDtl e with (nolock) 
						Left Join cteAllSettleTran t on t.wAgentCodeIn = e.wAgentCodeIn And t.wSettleTranNo = e.wSettleTranNo And t.wStatus != 'X'
						Left Join mAgent m  with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
						Left Join mAgent m1  with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
						Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
						Left Join cteRollComm rc on rc.wSettleCompNo = e.wSettleCompNo And rc.wSettleCageCodeIn = e.wSettleCageCodeIn
						Where e.wYearMth=@pYearMth 
							And (@pTranType = '' Or e.wTranType = @pTranType)
							--And (@pAgentCodeIn ='' or e.wAgentCodeIn = @pAgentCodeIn) 
							And (@pAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
							And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
							And e.wSettleLineGrp = @pLineGrp
							And (@pLocationGrp = ''  or e.wLocationGrp = @pLocationGrp)
							And ( ( (@pShowType ='' 
								or (@pShowType ='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
								or (@pShowType='B' and e.wShowType IN ('B', 'BE'))
								) 
							and @pTranType ='D')
								or
								@pTranType ='H')
				END 
		END
	ELSE BEGIN
		IF (@pTryRunMode = 'Y') BEGIN
			With cteAllSettleTranDtl_TryRun AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wC_CommOrg, 
				wC_DrinkOrg, wS_RollOrg, wS_CommOrg, wS_DrinkOrg, wI_RollOrg, wI_CommOrg, wI_DrinkOrg, wCI_RollOrg, wCI_CommOrg, 
				wCI_DrinkOrg, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate, wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate,
				wYearMth, wTranType, wSettleLineGrp, wLocationGrp, wShowType, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain,
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo, wCI_Comm, wCurrCodeLocal
				FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wC_CommOrg, 
				wC_DrinkOrg, wS_RollOrg, wS_CommOrg, wS_DrinkOrg, wI_RollOrg, wI_CommOrg, wI_DrinkOrg, wCI_RollOrg, wCI_CommOrg, 
				wCI_DrinkOrg, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate, wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate,
				wYearMth, wTranType, wSettleLineGrp, wLocationGrp, wShowType, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain,
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo, wCI_Comm, wCurrCodeLocal
				FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
			), cteAllSettleTran_TryRun AS (
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM dbo.eSettleTran_TryRun AS esttr with (nolock) 
				UNION ALL
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM arch.vwSettleTran_TryRun AS vsttr with (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
			), cteCICommToComp as (
				Select min(wSettleCompNo) as wSettleCompNo, min(wSettleCageCodeIn) as wSettleCageCodeIn, min(wCurrCode) as wCurrCode, wDnAgentCodeIn, SUM(wCI_Comm) as wCI_CommToComp
				From cteAllSettleTranDtl_TryRun  with (nolock) 
				where wyearMth =@pYearMth and wTranType ='D' And wAgentCodeIn=@sCompCodeIn And wDnAgentCodeIn=@pAgentCodeIn
				Group by wDnAgentCodeIn
			)
			Insert into #sMthEndLst
				Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn, (CASE WHEN isnull(m.wGroupNo, '') ='' THEN m.wShareGrp ELSE m.wGroupNo END) as wShareGrp, e.wAgentCodeIn,
					--m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName, e.wCurrCode, 
					m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName, e.wCurrCodeLocal AS wCurrCode, 
					e.wC_RollOrg , e.wC_CommRate, e.wC_DrinkRate, e.wC_CommOrg, e.wC_DrinkOrg, 
					e.wS_RollOrg , e.wS_CommRate, e.wS_DrinkRate, e.wS_CommOrg, e.wS_DrinkOrg, 
					e.wI_RollOrg , e.wI_CommRate, e.wI_DrinkRate, e.wI_CommOrg, e.wI_DrinkOrg, 
					e.wCI_RollOrg, e.wCI_CommRate, e.wCI_DrinkRate, e.wCI_CommOrg, e.wCI_DrinkOrg, 
					isnull(cic.wCI_CommToComp,0) as wCI_CommToComp,
					(e.wI_RollOrg + 
						e.wCI_RollOrg) as wTOTIOU_Roll, 
					(e.wI_CommOrg  + e.wCI_CommOrg ) as wTOTIOU_Comm, (e.wI_DrinkOrg  + e.wCI_DrinkOrg) as wTOTIOU_Drink,
					0 as wDOWN_Roll, 0 as wDOWN_Comm, 0 as wDOWN_Drink,
					(e.wC_CommOrg + e.wS_CommOrg + e.wI_CommOrg + e.wCI_CommOrg) as wAllComm,
					e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, isnull(e.wCurTotComm,0), 
					isnull(e.wCurTotDrink,0), e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
					isnull(e.wDrinkToCash,0), e.wExpRemain, e.wCommission, e.wCommissionCutoff, @sAgentDrinkToCashRate as wDrinkToCashRate,
					e.wDrinkGrp, (CASE WHEN e.wAgentCodeIn = e.wDnAgentCodeIn THEN 0 ELSE 1 END) as wSettleLevel, e.wTranType,
					e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, t.wGlobalPointFxRateToLocal, 
					e.wCommissionCutoffHKD, e.wCurTotExp_Org, e.wCurTotExpFxRate, e.wSettleTranNo, e.wLocationGrp 
				From cteAllSettleTranDtl_TryRun e with (nolock) 
				Left Join cteAllSettleTran_TryRun t on t.wAgentCodeIn = e.wAgentCodeIn And t.wSettleTranNo = e.wSettleTranNo And t.wStatus != 'X'
				Left Join mAgent m  with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join mAgent m1  with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Left Join cteCICommToComp cic on cic.wDnAgentCodeIn = e.wDnAgentCodeIn 
				And cic.wSettleCompNo = e.wSettleCompNo And cic.wSettleCageCodeIn = e.wSettleCageCodeIn
				And cic.wCurrCode = e.wCurrCode
				Where e.wYearMth=@pYearMth 
					And (@pTranType = '' Or e.wTranType = @pTranType)
					And (@pAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @pLineGrp
					And
						(@pLocationGrp = ''  or e.wLocationGrp = @pLocationGrp)
					And (@pShowType ='' 
							or (@pShowType ='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
							or (@pShowType='B' and e.wShowType IN ('B', 'BE'))
						)
		END
		ELSE BEGIN 
			;WITH cteAllSettleTranDtl AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wC_CommOrg, 
				wC_DrinkOrg, wS_RollOrg, wS_CommOrg, wS_DrinkOrg, wI_RollOrg, wI_CommOrg, wI_DrinkOrg, wCI_RollOrg, wCI_CommOrg, 
				wCI_DrinkOrg, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate, wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate,
				wYearMth, wTranType, wSettleLineGrp, wLocationGrp, wShowType, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain,
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo, wCI_Comm, wCurrCodeLocal 
				FROM dbo.eSettleTranDtl AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wC_CommOrg, 
				wC_DrinkOrg, wS_RollOrg, wS_CommOrg, wS_DrinkOrg, wI_RollOrg, wI_CommOrg, wI_DrinkOrg, wCI_RollOrg, wCI_CommOrg, 
				wCI_DrinkOrg, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate, wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate,
				wYearMth, wTranType, wSettleLineGrp, wLocationGrp, wShowType, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain,
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo, wCI_Comm, wCurrCodeLocal 
				FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
			),
			cteCICommToComp as (
				Select min(wSettleCompNo) as wSettleCompNo, min(wSettleCageCodeIn) as wSettleCageCodeIn, min(wCurrCode) as wCurrCode, wDnAgentCodeIn, SUM(wCI_Comm) as wCI_CommToComp
				From cteAllSettleTranDtl  with (nolock) 
				where wyearMth =@pYearMth and wTranType ='D' And wAgentCodeIn=@sCompCodeIn And wDnAgentCodeIn=@pAgentCodeIn
				Group by wDnAgentCodeIn
			),
			cteAllSettleTran AS (
			    SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM dbo.eSettleTran AS est with (nolock) 
			    UNION ALL
			    SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM arch.vwSettleTran AS vst with (nolock) WHERE @sUseArcheSettleTran = 'Y'
			)
			Insert into #sMthEndLst
				Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn, (CASE WHEN isnull(m.wGroupNo, '') ='' THEN m.wShareGrp ELSE m.wGroupNo END) as wShareGrp, e.wAgentCodeIn,
					--m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName, e.wCurrCode, 
					m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName, e.wCurrCodeLocal AS wCurrCode, 
					e.wC_RollOrg, e.wC_CommRate, e.wC_DrinkRate, e.wC_CommOrg, e.wC_DrinkOrg, 
					e.wS_RollOrg, e.wS_CommRate, e.wS_DrinkRate, e.wS_CommOrg, e.wS_DrinkOrg, 
					e.wI_RollOrg, e.wI_CommRate, e.wI_DrinkRate, e.wI_CommOrg, e.wI_DrinkOrg, 
					e.wCI_RollOrg, e.wCI_CommRate, e.wCI_DrinkRate, e.wCI_CommOrg, e.wCI_DrinkOrg, 
					isnull(cic.wCI_CommToComp,0) as wCI_CommToComp,
					(e.wI_RollOrg + 
						e.wCI_RollOrg) as wTOTIOU_Roll, 
					(e.wI_CommOrg + e.wCI_CommOrg) as wTOTIOU_Comm, (e.wI_DrinkOrg + e.wCI_DrinkOrg) as wTOTIOU_Drink,
					0 as wDOWN_Roll, 0 as wDOWN_Comm, 0 as wDOWN_Drink,
					(e.wC_CommOrg + e.wS_CommOrg + e.wI_CommOrg + e.wCI_CommOrg) as wAllComm,
					e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, isnull(e.wCurTotComm,0), 
					isnull(e.wCurTotDrink,0), e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
					isnull(e.wDrinkToCash,0), e.wExpRemain, e.wCommission, e.wCommissionCutoff, @sAgentDrinkToCashRate as wDrinkToCashRate,
					e.wDrinkGrp, (CASE WHEN e.wAgentCodeIn = e.wDnAgentCodeIn THEN 0 ELSE 1 END) as wSettleLevel, e.wTranType,
					e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, t.wGlobalPointFxRateToLocal,
					e.wCommissionCutoffHKD, e.wCurTotExp_Org , e.wCurTotExpFxRate, e.wSettleTranNo, e.wLocationGrp 
				From cteAllSettleTranDtl e with (nolock) 
				Left Join cteAllSettleTran t on t.wAgentCodeIn = e.wAgentCodeIn And t.wSettleTranNo = e.wSettleTranNo And t.wStatus != 'X'
				Left Join mAgent m  with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join mAgent m1  with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp) 
				Left Join cteCICommToComp cic on cic.wDnAgentCodeIn = e.wDnAgentCodeIn 
				And cic.wSettleCompNo = e.wSettleCompNo And cic.wSettleCageCodeIn = e.wSettleCageCodeIn
				And cic.wCurrCode = e.wCurrCode
				Where e.wYearMth=@pYearMth 
					And (@pTranType = '' Or e.wTranType = @pTranType)
					And (@pAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @pLineGrp
					And
						(@pLocationGrp = ''  or e.wLocationGrp = @pLocationGrp)
					And (@pShowType ='' 
							or (@pShowType ='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
							or (@pShowType='B' and e.wShowType IN ('B', 'BE'))
						)
		END 

	--select * from @sMthEndLst Order by wAgentCodeIn, wCompNo, wDnAgentCodeIn;return;		
	END
	---------------------------------------------------------------------------------
	;With cteTotDrinkRemain as (
		Select e.wDrinkGrp, max(c.wSortSeq) as wSortSeq, sum(e.wDrinkRemain) as wDrinkRemain 
			From #sMthEndLst e inner join mCompany c on c.wCompNo = e.wCompNo  
			inner join mCage cg on cg.wCageCodeIn = e.wCageCodeIn
			Group by e.wDrinkGrp
	)
	Update s Set wDrinkTotRemain = dr.wDrinkRemain
		From #sMthEndLst s 
			inner join mCompany c on c.wCompNo = s.wCompNo  
			inner join mCage cg on cg.wCageCodeIn = s.wCageCodeIn
			Left join cteTotDrinkRemain dr on dr.wDrinkGrp = s.wDrinkGrp And dr.wSortSeq = c.wSortSeq
    ---------------------------------------------------------------------------------
	-- Return Result
    IF (@pTranType = 'D')
    BEGIN
		Select c.wCName + (CASE WHEN e.wCurrCode='CNY' THEN '*' WHEN @sIsOversea='Y' And e.wCurrCode='HKD' THEN '#' ELSE '' END) as wCompCName, 
				cg.wCName + (CASE WHEN e.wCurrCode='CNY' THEN '*' WHEN @sIsOversea='Y' And e.wCurrCode='HKD' THEN '#' ELSE '' END) as wCageCName, e.wShareGrp,
				e.wAgentCode, e.wAgentCName,
				e.wDnAgentCode, e.wDnAgentCName,
				e.wAgentCode_Display as wAgentCode_Display,
				e.wDnAgentCode_Display as wDnAgentCode_Display,
				e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, 
				--e.wC_Roll, e.wC_Comm , e.wC_Drink , e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , 
				ISNULL(e.wC_Roll,0) AS wC_Roll, ISNULL(e.wC_Comm,0) AS wC_Comm , ISNULL(e.wC_Drink,0) AS wC_Drink, ISNULL(e.wS_Roll,0) AS wS_Roll , 
				ISNULL(e.wS_Comm,0) AS wS_Comm , ISNULL(e.wS_Drink,0) AS wS_Drink ,  ISNULL(e.wI_Roll,0) AS wI_Roll ,ISNULL( e.wI_Comm,0) AS wI_Comm , ISNULL(e.wI_Drink,0) AS wI_Drink , 
				--e.wCI_Roll , e.wCI_Comm , e.wCI_Drink, 
				ISNULL(e.wCI_Roll,0) AS wCI_Roll , ISNULL(e.wCI_Comm,0) AS wCI_Comm , ISNULL(e.wCI_Drink,0) AS wCI_Drink,
				e.wCI_CommToComp, 
				--e.wTOTIOU_Roll, e.wTOTIOU_Comm, e.wTOTIOU_Drink, e.wDOWN_Roll, e.wDOWN_Comm, wDOWN_Drink, wAllComm,
				ISNULL(e.wTOTIOU_Roll,0) AS wTOTIOU_Roll, ISNULL(e.wTOTIOU_Comm,0) AS wTOTIOU_Comm, ISNULL(e.wTOTIOU_Drink,0) AS wTOTIOU_Drink, 
				ISNULL(e.wDOWN_Roll,0) AS wDOWN_Roll, ISNULL(e.wDOWN_Comm,0) AS wDOWN_Comm, ISNULL(wDOWN_Drink,0) AS wDOWN_Drink,ISNULL( wAllComm,0) AS wAllComm,
				e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct, e.wPenalty, e.wBFPenalty ,
				isnull(e.wCurTotComm,0) as wCurTotComm , isnull(e.wCurTotDrink,0) as wCurTotDrink ,e.wCurTotExp , e.wCurTotExp_Card, e.wDrinkRemain , 
				isnull(e.wDrinkTotRemain,0) as wDrinkTotRemain, e.wDrinkToNextMonth, 
				isnull(e.wDrinkToCash,0) as wDrinkToCash, e.wDrinkPeriod , e.wExpRemain , e.wCommission , wCommissionCutoff, e.wDrinkToCashRate,
				e.wDrinkGrp, e.wSettleLevel, e.wTranType as wTranType,
				e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, 
				round(e.wGlobalPointUse_InForeignCurr * e.wGlobalPointFxRateToLocal / 0.8, 0, 1) as wGlobalPointUse_InHKD_Real,
				e.wGlobalPointFxRateToLocal,
				e.wCommissionCutoffHKD as wCommissionCutoffHKD,e.wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo, e.wLocationGrp
		From mCompany c with (nolock) 
		INNER JOIN mCage cg with (nolock) on cg.wCompNo = cg.wCompNo
		INNER Join #sMthEndLst e on c.wCompNo = e.wCompNo	and cg.wCageCodeIn = e.wCageCodeIn
		Where 
    		c.wStatus ='A' and isnull(e.wCurrCode,'')<>''
		Order by e.wCurrCode, e.wAgentCode, e.wDnAgentCode, c.wDrinkGrp, c.wSortSeq
	END
    ELSE
    BEGIN
		Select c.wCName as wCompCName,  e.wShareGrp,
				e.wAgentCode, e.wAgentCName,
				e.wDnAgentCode, e.wDnAgentCName,
				e.wAgentCode_Display as wAgentCode_Display,
				e.wDnAgentCode_Display as wDnAgentCode_Display,
				c.wCompNo, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, 
				--e.wC_Roll, e.wC_Comm , e.wC_Drink , e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , 
				ISNULL(e.wC_Roll,0) AS wC_Roll, ISNULL(e.wC_Comm,0) AS wC_Comm , ISNULL(e.wC_Drink,0) AS wC_Drink, ISNULL(e.wS_Roll,0) AS wS_Roll , 
				ISNULL(e.wS_Comm,0) AS wS_Comm , ISNULL(e.wS_Drink,0) AS wS_Drink ,  ISNULL(e.wI_Roll,0) AS wI_Roll ,ISNULL( e.wI_Comm,0) AS wI_Comm , ISNULL(e.wI_Drink,0) AS wI_Drink , 
				--e.wCI_Roll , e.wCI_Comm , e.wCI_Drink, 
				ISNULL(e.wCI_Roll,0) AS wCI_Roll , ISNULL(e.wCI_Comm,0) AS wCI_Comm , ISNULL(e.wCI_Drink,0) AS wCI_Drink, 
				e.wCI_CommToComp, 
				--e.wTOTIOU_Roll, e.wTOTIOU_Comm, e.wTOTIOU_Drink, e.wDOWN_Roll, e.wDOWN_Comm, wDOWN_Drink, wAllComm,
				ISNULL(e.wTOTIOU_Roll,0) AS wTOTIOU_Roll, ISNULL(e.wTOTIOU_Comm,0) AS wTOTIOU_Comm, ISNULL(e.wTOTIOU_Drink,0) AS wTOTIOU_Drink, 
				ISNULL(e.wDOWN_Roll,0) AS wDOWN_Roll, ISNULL(e.wDOWN_Comm,0) AS wDOWN_Comm, ISNULL(wDOWN_Drink,0) AS wDOWN_Drink,ISNULL( wAllComm,0) AS wAllComm,
				e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wBFPenalty ,
				isnull(e.wCurTotComm,0) as wCurTotComm , isnull(e.wCurTotDrink,0) as wCurTotDrink ,e.wCurTotExp , e.wCurTotExp_Card, e.wDrinkRemain , 
				isnull(e.wDrinkTotRemain,0) as wDrinkTotRemain, e.wDrinkToNextMonth , 
				isnull(e.wDrinkToCash,0) as wDrinkToCash, e.wDrinkPeriod , e.wExpRemain , e.wCommission , wCommissionCutoff, e.wDrinkToCashRate,
				e.wDrinkGrp, e.wSettleLevel, isnull(e.wTranType, @pTranType) as wTranType,
				e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, 
				round(e.wGlobalPointUse_InForeignCurr * e.wGlobalPointFxRateToLocal / 0.8, 0, 1) as wGlobalPointUse_InHKD_Real,
				e.wGlobalPointFxRateToLocal,
				e.wCommissionCutoffHKD as wCommissionCutoffHKD, e.wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo, c.wLocationGrp 
		From mCompany c with (nolock) 
		INNER JOIN mCage cg with (nolock) ON cg.wCompNo = c.wCompNo
		Left Join #sMthEndLst e on c.wCompNo = e.wCompNo And cg.wCageCodeIn = e.wCageCodeIn
	Where 
    		c.wStatus ='A' And e.wAgentCodeIn is not null
			and isnull(e.wCurrCode,'')<>''
		Order by e.wCurrCode, e.wAgentCode, e.wDnAgentCode, c.wDrinkGrp, c.wSortSeq
    END
	---------------------------------------------------------------------------------		
	IF OBJECT_ID('tempdb..#sMthEndLst') IS NOT NULL
		DROP TABLE #sMthEndLst
	IF OBJECT_ID('tempdb..#sShareList') IS NOT NULL
		DROP TABLE #sShareList

END

GO
