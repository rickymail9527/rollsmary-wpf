SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMthEndRpt_V2]
(	
	/*	
		exec spq.GetMthEndRpt_V2 0, '201211', '1000010180', '', 'H', 'Y','mac01', 'N'
		exec spq.GetMthEndRpt_V2 0, '201211', '1000010180', '', 'H', 'N','mac01', 'N'
		exec spq.GetMthEndRpt_V2 0, '201209', '1000010038', '', 'D', 'N','mac01', 'N'
		//
		exec spq.GetMthEndRpt_V2 0, '201405', '1000010180', '', 'H', 'N','philip01', 'Y'
		exec spq.GetMthEndRpt_V2 0, '201504', '1000010180', '', 'D', 'N','philip02', ''
		exec spq.GetMthEndRpt_V2 0, '201504', '1000010180', '', 'D', 'N','', ''
		exec spq.GetMthEndRpt_V2 0, '201403', '1000010180', '', 'D', 'N','mac01', ''
		exec spq.GetMthEndRpt_V2 0, '201403', '1000010180', '', 'D', 'N','philip02', ''
		//
		exec spq.GetMthEndRpt_V2 0, '201505', '1000051038', '', 'H', 'N','philip02', 'N'
		exec spq.GetMthEndRpt_V2 0, '201505', '1000051038', '', 'D', 'N','philip02', 'N'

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
	@pTryRunMode	VARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
)
AS
BEGIN
	SET NOCOUNT ON
 /*
	--for dbml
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
		wCageCodeIn varchar(14),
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
		wMI_Roll NUMERIC(18,4) default 0,    	
		wMI_Comm NUMERIC(18,4) default 0,
		wMI_Drink NUMERIC(18,4) default 0,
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

    DECLARE
	   @sCompNo	   INT		 = 0,
	   @sCageCodeIn  VARCHAR(14)	 = '',
	   @sYearMth	   VARCHAR(6)	 = '',
	   @sAgentCodeIn VARCHAR(14)	 = '',
	   @sLineGrp	   NVARCHAR(10) = '',
	   @sTranType	   VARCHAR(1)	 = 'N',
	   @sIsSHRMode   VARCHAR(1)	 = 'N', -- Only Enable SHR mode in report
	   @sLocationGrp VARCHAR(15)	 = '',
	   @sTryRunMode  VARCHAR(1)	 = 'N'; --'Y' is use eSettleTranDtl_TryRun

    SET @sCompNo = @pCompNo;
    SET @sCageCodeIn = @pCageCodeIn;
    SET @sYearMth = @pYearMth;
    SET @sAgentCodeIn = @pAgentCodeIn;
    SET @sLineGrp = @pLineGrp;
    SET @sTranType = @pTranType;
    SET @sIsSHRMode = @pIsSHRMode;
    SET @sLocationGrp = @pLocationGrp;
    SET @sTryRunMode = @pTryRunMode;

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
    	--- 月息
		wMI_Roll NUMERIC(22,4) default 0,
		wMI_CommRate NUMERIC(18,4) default 0,
    	wMI_DrinkRate NUMERIC(18,4) default 0,   	    	    	
    	wMI_Comm NUMERIC(18,4) default 0,
    	wMI_Drink NUMERIC(18,4) default 0,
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
		unique clustered (wAgentCodeIn, wCompNo, wCageCodeIn, wRowId)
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
	SET @sIsOversea = dbo.fnIsOverseaLocation(null, @sLocationGrp);
	SET @sCompCodeIn = (Select wAgentCodeIn from mAgent Where wAgentCode='COMPANY' And wType ='SYS')
	SET @sYear = left(@sYearMth ,4);
	SET @sMonth = substring(@sYearMth,5,2);	
	Select @sAgentCode=wAgentCode, @sAgentCName=wCName From mAgent Where wAgentCodeIn=@sAgentCodeIn;
	--------------------------------------------------------------------------------------
	Declare @sInclude smallint
	---
	IF (@sLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @sLineGrp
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
	IF dbo.fnSHRInterfaceOn(@sAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END
	--ONLY run SHR on report
	IF (ISNULL(@sIsSHRMode, 'N') = 'Y' and @sSHRInterfaceOn = 'Y')
	BEGIN
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @sAgentCodeIn, '0', @sIsSHRMode) vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList Select @sAgentCodeIn as wAgentCodeIn, @sAgentCodeIn as wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
	END
	--------------------------------------------------------------------------------------
	----- BF Drink to Cash (Get Setting) (Only Share Drink (共用) can change to cash)
	Declare @sDrinkToCashRate NUMERIC(18,4), @sDrinkToCashRate_Share NUMERIC(18,4), @sEndDateStr varchar(8),  @sDefaultMainCompNo int, @sDefaultMainCageCodeIn varchar(14)
	Declare @sAgentDrinkToCashRate NUMERIC(18,4)
	SET @sDefaultMainCompNo= dbo.fnGetMainCompNo(null, '')	
	SET @sDefaultMainCageCodeIn = (Select Top 1 wCageCodeIn from mCage where wCompNo = @sDefaultMainCompNo)

	Select @sEndDateStr= Convert(varchar(8), wEndDate, 112) From mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo And wYear + wMonth = @sYearMth And wCageCodeIn = @sDefaultMainCageCodeIn;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSet VARCHAR(1),
				@sUseArchSettleTran_TryRun VARCHAR(1),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleItemSetV2';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

	;WITH cteAllSettleItemSet AS (
	   SELECT wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wDrinkToCashRate, wLineGrp, wDrinkToCashRate_Share FROM dbo.eSettleItemSetV2 AS esis
	   UNION ALL
	   SELECT wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wDrinkToCashRate, wLineGrp, wDrinkToCashRate_Share FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
     )
	Select top 1 @sDrinkToCashRate = isnull(wDrinkToCashRate,0)/10 , 
				 @sDrinkToCashRate_Share = isnull(wDrinkToCashRate_Share,0)/10
		From cteAllSettleItemSet 
		Where wRollTypeCode ='C' And wType='D' And (wDrinkToCashRate <>0 Or wDrinkToCashRate_Share <>0)
			And (wEffectYearMth <= @sYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @sYearMth)) 
			And wLineGrp=@sLineGrp
			
	---- Get Share List
	--Insert into #sShareList 	
	--	Select e.wAgentCodeIn from eCreditTran e 
	--		inner join
	--			(Select wAgentCodeIn, MAX(wCurDateTime) as wInputDateTime from eCreditTran 
	--				Where convert(nvarchar(8), wCurDateTime, 112) <=@sEndDateStr
	--			 Group by wAgentCodeIn) as c
	--			 on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime
	--		Where e.wCapitalAmt > 0 And Convert(nvarchar(8),e.wCurDateTime, 112) <= @sEndDateStr
	--			And e.wAgentCodeIn = @sAgentCodeIn

	Insert into #sShareList
		SELECT e.wAgentCodeIn
		FROM eCreditTran e
		INNER JOIN (
			SELECT wAgentCodeIn,
				e.wCurrCode,
				max(wCurDateTime) AS wInputDateTime
			FROM eCreditTran e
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
		Select e.wAgentCodeIn from mAgent e
			Where e.wAgentCodeIn = @sAgentCodeIn And wAgentLevel=1 And wType ='AGENT' And wAgentCode between 'A' And 'Z' 
					And len(wAgentCode)=1 And @sYearMth >= '201405'
		Union All
		Select e.wAgentCodeIn from mAgent e
			Where e.wAgentCodeIn = @sAgentCodeIn And wAgentLevel=0 And wType ='SYS' And wAgentCode='COMPANY'
					 And @sYearMth >= '201405'

	----
	SET @sAgentDrinkToCashRate = @sDrinkToCashRate;
	IF (select count(*) from #sShareList) > 0 BEGIN
		SET @sAgentDrinkToCashRate = @sDrinkToCashRate_Share;
	END
--select @sDrinkToCashRate, @sDrinkToCashRate_Share
--select * from #sShareList;return;
    --------------------------------------------------------------------------------------		
    -- Insert Commission Record To Variable Table
	IF (@sTranType = 'H') BEGIN

		IF (@sTryRunMode = 'Y') BEGIN
			;With cteAllSettleTranDtl_TryRun AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wLocationGrp, wC_RollOrg, wC_Roll,
				wC_Comm, wC_Drink , wS_RollOrg, wS_Roll, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_Comm, wI_Drink, wCI_RollOrg, 
				wCI_Roll, wCI_Comm, wCI_Drink, wYearMth, wTranType, wSettleLineGrp, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate,
				wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate, wCurrCode, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, 
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo , wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				wMI_RollOrg, estd.wIsRewards
				FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wLocationGrp, wC_RollOrg, wC_Roll,
				wC_Comm, wC_Drink , wS_RollOrg, wS_Roll, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_Comm, wI_Drink, wCI_RollOrg, 
				wCI_Roll, wCI_Comm, wCI_Drink, wYearMth, wTranType, wSettleLineGrp, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate,
				wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate, wCurrCode, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, 
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo , wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				wMI_RollOrg, vstd.wIsRewards
				FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
			), cteAllSettleTran_TryRun AS (
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM dbo.eSettleTran_TryRun AS esttr
				UNION ALL
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
			), cteRollComm as (
				Select e.wSettleCompNo,  e.wSettleCageCodeIn,
					----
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
						isnull((CASE WHEN e.wLocationGrp='mac01' THEN isnull(e.wMI_RollOrg,0) ELSE isnull(e.wMI_Roll,0) END),0) ELSE 0 END)) as wMI_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wMI_Comm,0) ELSE 0 END)) as wMI_Comm, 
					SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wMI_Drink,0) ELSE 0 END)) as wMI_Drink,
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
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END),0)+
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN isnull(e.wMI_RollOrg,0) ELSE isnull(e.wMI_Roll,0) END),0)  
						ELSE 0 END)) as wDOWN_Roll, 
					SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_Comm,0)+isnull(e.wS_Comm,0)+isnull(e.wI_Comm,0)+isnull(e.wCI_Comm,0)+isnull(e.wMI_Comm,0) ELSE 0 END)) as wDOWN_Comm,
					SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_Drink,0)+isnull(e.wS_Drink,0)+isnull(e.wI_Drink,0)+isnull(e.wCI_Drink,0)+isnull(e.wMI_Drink,0) ELSE 0 END)) as wDOWN_Drink
				From cteAllSettleTranDtl_TryRun e
				Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where e.wYearMth=@sYearMth And e.wTranType = 'D'
					And (@sAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @sLineGrp
					And (@sLocationGrp = ''  or e.wLocationGrp = @sLocationGrp)		
					AND e.wIsRewards = 'N'	
				Group by wSettleCompNo, wSettleCageCodeIn
			)
			Insert into #sMthEndLst
				Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn,(CASE WHEN isnull(m.wGroupNo, '') ='' THEN m.wShareGrp ELSE m.wGroupNo END) as wShareGrp, e.wAgentCodeIn,
						m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName,
						e.wCurrCode, 
						rc.wC_Roll, e.wC_CommRate, e.wC_DrinkRate, rc.wC_Comm, rc.wC_Drink, 
						rc.wS_Roll, e.wS_CommRate, e.wS_DrinkRate, rc.wS_Comm, rc.wS_Drink, 
						rc.wI_Roll, e.wI_CommRate, e.wI_DrinkRate, rc.wI_Comm, rc.wI_Drink, 
						rc.wCI_Roll, e.wCI_CommRate, e.wCI_DrinkRate, rc.wCI_Comm, rc.wCI_Drink, 
						ISNULL(rc.wMI_Roll,0), ISNULL(e.wMI_CommRate,0), ISNULL(e.wMI_DrinkRate,0), ISNULL(rc.wMI_Comm,0), ISNULL(rc.wMI_Drink,0), 
						0 as wCI_CommToComp,
						rc.wTOTIOU_Roll, rc.wTOTIOU_Comm, rc.wTOTIOU_Drink,
						rc.wDOWN_Roll, rc.wDOWN_Comm, rc.wDOWN_Drink,
						(rc.wC_Comm + rc.wS_Comm + rc.wI_Comm + rc.wCI_Comm + ISNULL(rc.wMI_Comm,0)) as wAllComm,
						e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, isnull(e.wCurTotComm,0), 
						isnull(e.wCurTotDrink,0), e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
						isnull(e.wDrinkToCash,0), e.wExpRemain, e.wCommission, e.wCommissionCutoff, @sAgentDrinkToCashRate as wDrinkToCashRate,
						e.wDrinkGrp, e.wSettleLevel, e.wTranType, e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr,
						t.wGlobalPointFxRateToLocal, e.wCommissionCutoffHKD,e.wCurTotExp_Org, e.wCurTotExpFxRate, e.wSettleTranNo, e.wLocationGrp 
					From cteAllSettleTranDtl_TryRun e
					Left Join cteAllSettleTran_TryRun t on t.wAgentCodeIn = e.wAgentCodeIn And t.wSettleTranNo = e.wSettleTranNo And t.wStatus != 'X'
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					Left Join cteRollComm rc on rc.wSettleCompNo = e.wSettleCompNo And rc.wSettleCageCodeIn = e.wSettleCageCodeIn
					Where e.wYearMth=@sYearMth 
						And (@sTranType = '' Or e.wTranType = @sTranType)
						--And (@sAgentCodeIn ='' or e.wAgentCodeIn = @sAgentCodeIn) 
						And (@sAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
						And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @sLineGrp
						And
							(@sLocationGrp = ''  or e.wLocationGrp = @sLocationGrp)
		END
		ELSE BEGIN
			;With cteAllSettleTranDtl AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wLocationGrp, wC_RollOrg, wC_Roll,
				wC_Comm, wC_Drink , wS_RollOrg, wS_Roll, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_Comm, wI_Drink, wCI_RollOrg, 
				wCI_Roll, wCI_Comm, wCI_Drink, wYearMth, wTranType, wSettleLineGrp, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate,
				wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate, wCurrCode, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, 
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo , wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				wMI_RollOrg, estd.wIsRewards
				FROM dbo.eSettleTranDtl AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wLocationGrp, wC_RollOrg, wC_Roll,
				wC_Comm, wC_Drink , wS_RollOrg, wS_Roll, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_Comm, wI_Drink, wCI_RollOrg, 
				wCI_Roll, wCI_Comm, wCI_Drink, wYearMth, wTranType, wSettleLineGrp, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate,
				wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate, wCurrCode, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, 
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo , wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				wMI_RollOrg, vstd.wIsRewards
				FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
			), cteRollComm as (
					Select e.wSettleCompNo, e.wSettleCageCodeIn,
						----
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
							isnull((CASE WHEN e.wLocationGrp='mac01' THEN isnull(e.wMI_RollOrg,0) ELSE isnull(e.wMI_Roll,0) END),0) ELSE 0 END)) as wMI_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wMI_Comm,0) ELSE 0 END)) as wMI_Comm, 
						SUM((CASE WHEN e.wAgentCodeIn=e.wDnAgentCodeIn THEN isnull(e.wMI_Drink,0) ELSE 0 END)) as wMI_Drink,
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
								isnull((CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END),0)+
								isnull((CASE WHEN e.wLocationGrp='mac01' THEN isnull(e.wMI_RollOrg,0) ELSE isnull(e.wMI_Roll,0) END),0)
							ELSE 0 END)) as wDOWN_Roll, 
						SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_Comm,0)+isnull(e.wS_Comm,0)+isnull(e.wI_Comm,0)+isnull(e.wCI_Comm,0)+isnull(e.wMI_Comm,0) ELSE 0 END)) as wDOWN_Comm,
						SUM((CASE WHEN e.wAgentCodeIn!=e.wDnAgentCodeIn THEN isnull(e.wC_Drink,0)+isnull(e.wS_Drink,0)+isnull(e.wI_Drink,0)+isnull(e.wCI_Drink,0)+isnull(e.wMI_Drink,0) ELSE 0 END)) as wDOWN_Drink
					From cteAllSettleTranDtl e
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					Where e.wYearMth=@sYearMth And e.wTranType = 'D'
						And (@sAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
						And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @sLineGrp
						And (@sLocationGrp = ''  or e.wLocationGrp = @sLocationGrp)	
						AND e.wIsRewards = 'N'				
					Group by wSettleCompNo, wSettleCageCodeIn
				),
				cteAllSettleTran AS (
				   SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM dbo.eSettleTran AS est
				   UNION ALL
				   SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
			     )
				Insert into #sMthEndLst
					Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn,(CASE WHEN isnull(m.wGroupNo, '') ='' THEN m.wShareGrp ELSE m.wGroupNo END) as wShareGrp, e.wAgentCodeIn,
							m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName,
							e.wCurrCode, 
							rc.wC_Roll, e.wC_CommRate, e.wC_DrinkRate, rc.wC_Comm, rc.wC_Drink, 
							rc.wS_Roll, e.wS_CommRate, e.wS_DrinkRate, rc.wS_Comm, rc.wS_Drink, 
							rc.wI_Roll, e.wI_CommRate, e.wI_DrinkRate, rc.wI_Comm, rc.wI_Drink, 
							rc.wCI_Roll, e.wCI_CommRate, e.wCI_DrinkRate, rc.wCI_Comm, rc.wCI_Drink, 
							isnull(rc.wMI_Roll,0), isnull(e.wMI_CommRate,0), isnull(e.wMI_DrinkRate,0), isnull(rc.wMI_Comm,0), isnull(rc.wMI_Drink,0),
							0 as wCI_CommToComp,
							rc.wTOTIOU_Roll, rc.wTOTIOU_Comm, rc.wTOTIOU_Drink,
							rc.wDOWN_Roll, rc.wDOWN_Comm, rc.wDOWN_Drink,
							(rc.wC_Comm + rc.wS_Comm + rc.wI_Comm + rc.wCI_Comm + ISNULL(rc.wMI_Comm,0)) as wAllComm,
							e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, isnull(e.wCurTotComm,0), 
							isnull(e.wCurTotDrink,0), e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
							isnull(e.wDrinkToCash,0), e.wExpRemain, e.wCommission, e.wCommissionCutoff, @sAgentDrinkToCashRate as wDrinkToCashRate,
							e.wDrinkGrp, e.wSettleLevel, e.wTranType, e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, 
							t.wGlobalPointFxRateToLocal, e.wCommissionCutoffHKD, e.wCurTotExp_Org, e.wCurTotExpFxRate, e.wSettleTranNo, e.wLocationGrp 
						From cteAllSettleTranDtl e
						Left Join cteAllSettleTran t on t.wAgentCodeIn = e.wAgentCodeIn And t.wSettleTranNo = e.wSettleTranNo And t.wStatus != 'X'
						Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
						Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
						Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
						Left Join cteRollComm rc on rc.wSettleCompNo = e.wSettleCompNo And rc.wSettleCageCodeIn = e.wSettleCageCodeIn
						Where e.wYearMth=@sYearMth 
							And (@sTranType = '' Or e.wTranType = @sTranType)
							--And (@sAgentCodeIn ='' or e.wAgentCodeIn = @sAgentCodeIn) 
							And (@sAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
							And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
							And e.wSettleLineGrp = @sLineGrp
							And (@sLocationGrp = ''  or e.wLocationGrp = @sLocationGrp)
							AND e.wIsRewards = 'N'
				END 
		END
	ELSE BEGIN
		IF (@sTryRunMode = 'Y') BEGIN
			;With cteAllSettleTranDtl_TryRun AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wLocationGrp, wC_RollOrg, wC_Roll,
				wC_Comm, wC_Drink , wS_RollOrg, wS_Roll, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_Comm, wI_Drink, wCI_RollOrg, 
				wCI_Roll, wCI_Comm, wCI_Drink, wYearMth, wTranType, wSettleLineGrp, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate,
				wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate, wCurrCode, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, 
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo , wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				wMI_RollOrg, wCurrCodeLocal, estd.wIsRewards
				FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wLocationGrp, wC_RollOrg, wC_Roll,
				wC_Comm, wC_Drink , wS_RollOrg, wS_Roll, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_Comm, wI_Drink, wCI_RollOrg, 
				wCI_Roll, wCI_Comm, wCI_Drink, wYearMth, wTranType, wSettleLineGrp, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate,
				wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate, wCurrCode, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, 
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo , wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				wMI_RollOrg, wCurrCodeLocal, vstd.wIsRewards
				FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
			), cteCICommToComp as (
				Select min(wSettleCompNo) as wSettleCompNo,min(wSettleCageCodeIn) as wSettleCageCodeIn, min(wCurrCode) as wCurrCode, wDnAgentCodeIn, SUM(wCI_Comm) as wCI_CommToComp
				from  cteAllSettleTranDtl_TryRun 
				where wyearMth =@sYearMth and wTranType ='D' And wAgentCodeIn=@sCompCodeIn And wDnAgentCodeIn=@sAgentCodeIn
				Group by wDnAgentCodeIn
			), cteAllSettleTran_TryRun AS (
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM dbo.eSettleTran_TryRun AS esttr
				UNION ALL
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
			)
			Insert into #sMthEndLst
				Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn,(CASE WHEN isnull(m.wGroupNo, '') ='' THEN m.wShareGrp ELSE m.wGroupNo END) as wShareGrp, e.wAgentCodeIn,
					--m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName, e.wCurrCode, 
					m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName, e.wCurrCodeLocal AS wCurrCode, 
					(CASE WHEN e.wLocationGrp='mac01' THEN e.wC_RollOrg ELSE e.wC_Roll END), e.wC_CommRate, e.wC_DrinkRate, e.wC_Comm, e.wC_Drink, 
					(CASE WHEN e.wLocationGrp='mac01' THEN e.wS_RollOrg ELSE e.wS_Roll END), e.wS_CommRate, e.wS_DrinkRate, e.wS_Comm, e.wS_Drink, 
					(CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END), e.wI_CommRate, e.wI_DrinkRate, e.wI_Comm, e.wI_Drink, 
					(CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END), e.wCI_CommRate, e.wCI_DrinkRate, e.wCI_Comm, e.wCI_Drink, 
					(CASE WHEN e.wLocationGrp='mac01' THEN ISNULL(e.wMI_RollOrg,0) ELSE ISNULL(e.wMI_Roll,0) END), ISNULL(e.wMI_CommRate,0), ISNULL(e.wMI_DrinkRate,0), ISNULL(e.wMI_Comm,0), ISNULL(e.wMI_Drink,0), 
					isnull(cic.wCI_CommToComp,0) as wCI_CommToComp,
					((CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END) + 
						(CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END)) as wTOTIOU_Roll, 
					(e.wI_Comm + e.wCI_Comm) as wTOTIOU_Comm, (e.wI_Drink + e.wCI_Drink) as wTOTIOU_Drink,
					0 as wDOWN_Roll, 0 as wDOWN_Comm, 0 as wDOWN_Drink,
					(e.wC_Comm + e.wS_Comm + e.wI_Comm + e.wCI_Comm + e.wMI_Comm) as wAllComm,
					e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, isnull(e.wCurTotComm,0), 
					isnull(e.wCurTotDrink,0), e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
					isnull(e.wDrinkToCash,0), e.wExpRemain, e.wCommission, e.wCommissionCutoff, @sAgentDrinkToCashRate as wDrinkToCashRate,
					e.wDrinkGrp, (CASE WHEN e.wAgentCodeIn = e.wDnAgentCodeIn THEN 0 ELSE 1 END) as wSettleLevel, e.wTranType,
					e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, t.wGlobalPointFxRateToLocal, 
					e.wCommissionCutoffHKD, e.wCurTotExp_Org, e.wCurTotExpFxRate, e.wSettleTranNo, e.wLocationGrp 
				From cteAllSettleTranDtl_TryRun e
				Left Join cteAllSettleTran_TryRun t on t.wAgentCodeIn = e.wAgentCodeIn And t.wSettleTranNo = e.wSettleTranNo And t.wStatus != 'X'
				Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Left Join cteCICommToComp cic on cic.wDnAgentCodeIn = e.wDnAgentCodeIn And cic.wSettleCompNo = e.wSettleCompNo And cic.wCurrCode = e.wCurrCode And cic.wSettleCageCodeIn = e.wSettleCageCodeIn
				Where e.wYearMth=@sYearMth 
					And (@sTranType = '' Or e.wTranType = @sTranType)
					And (@sAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @sLineGrp
					And (@sLocationGrp = ''  or e.wLocationGrp = @sLocationGrp)
					AND e.wIsRewards = 'N'
		END 
		ELSE BEGIN 
			With cteAllSettleTranDtl AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wLocationGrp, wC_RollOrg, wC_Roll,
				wC_Comm, wC_Drink , wS_RollOrg, wS_Roll, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_Comm, wI_Drink, wCI_RollOrg, 
				wCI_Roll, wCI_Comm, wCI_Drink, wYearMth, wTranType, wSettleLineGrp, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate,
				wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate, wCurrCode, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, 
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo , wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				wMI_RollOrg, wCurrCodeLocal, estd.wIsRewards
				FROM dbo.eSettleTranDtl AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wLocationGrp, wC_RollOrg, wC_Roll,
				wC_Comm, wC_Drink , wS_RollOrg, wS_Roll, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_Comm, wI_Drink, wCI_RollOrg, 
				wCI_Roll, wCI_Comm, wCI_Drink, wYearMth, wTranType, wSettleLineGrp, wC_CommRate, wC_DrinkRate, wS_CommRate, wS_DrinkRate,
				wI_CommRate, wI_DrinkRate, wCI_CommRate, wCI_DrinkRate, wCurrCode, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, 
				wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
				wCommissionCutoffHKD, wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo , wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				wMI_RollOrg, wCurrCodeLocal, vstd.wIsRewards
				FROM arch.vwSettleTranDtl AS vstd WITH (nolock)
				WHERE @sUseArchSettleTran = 'Y'
			), cteCICommToComp as (
				Select min(wSettleCompNo) as wSettleCompNo, min(wSettleCageCodeIn) as wSettleCageCodeIn,  min(wCurrCode) as wCurrCode, wDnAgentCodeIn, SUM(wCI_Comm) as wCI_CommToComp
				From cteAllSettleTranDtl 
				where wyearMth =@sYearMth and wTranType ='D' And wAgentCodeIn=@sCompCodeIn And wDnAgentCodeIn=@sAgentCodeIn
				Group by wDnAgentCodeIn
			),
			cteAllSettleTran AS (
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM dbo.eSettleTran AS est 
				UNION ALL
				SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
			)
			Insert into #sMthEndLst
				Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn, (CASE WHEN isnull(m.wGroupNo, '') ='' THEN m.wShareGrp ELSE m.wGroupNo END) as wShareGrp, e.wAgentCodeIn,
					--m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName, e.wCurrCode, 
					m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName, e.wCurrCodeLocal AS wCurrCode, 
					(CASE WHEN e.wLocationGrp='mac01' THEN e.wC_RollOrg ELSE e.wC_Roll END), e.wC_CommRate, e.wC_DrinkRate, e.wC_Comm, e.wC_Drink, 
					(CASE WHEN e.wLocationGrp='mac01' THEN e.wS_RollOrg ELSE e.wS_Roll END), e.wS_CommRate, e.wS_DrinkRate, e.wS_Comm, e.wS_Drink, 
					(CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END), e.wI_CommRate, e.wI_DrinkRate, e.wI_Comm, e.wI_Drink, 
					(CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END), e.wCI_CommRate, e.wCI_DrinkRate, e.wCI_Comm, e.wCI_Drink, 
					(CASE WHEN e.wLocationGrp='mac01' THEN ISNULL(e.wMI_RollOrg,0) ELSE ISNULL(e.wMI_Roll,0) END), ISNULL(e.wMI_CommRate,0), ISNULL(e.wMI_DrinkRate,0), ISNULL(e.wMI_Comm,0), ISNULL(e.wMI_Drink,0), 
					isnull(cic.wCI_CommToComp,0) as wCI_CommToComp,
					((CASE WHEN e.wLocationGrp='mac01' THEN e.wI_RollOrg ELSE e.wI_Roll END) + 
						(CASE WHEN e.wLocationGrp='mac01' THEN e.wCI_RollOrg ELSE e.wCI_Roll END)) as wTOTIOU_Roll, 
					(e.wI_Comm + e.wCI_Comm) as wTOTIOU_Comm, (e.wI_Drink + e.wCI_Drink) as wTOTIOU_Drink,
					0 as wDOWN_Roll, 0 as wDOWN_Comm, 0 as wDOWN_Drink,
					(e.wC_Comm + e.wS_Comm + e.wI_Comm + e.wCI_Comm + ISNULL(e.wMI_Comm,0)) as wAllComm,
					e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, isnull(e.wCurTotComm,0), 
					isnull(e.wCurTotDrink,0), e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
					isnull(e.wDrinkToCash,0), e.wExpRemain, e.wCommission, e.wCommissionCutoff, @sAgentDrinkToCashRate as wDrinkToCashRate,
					e.wDrinkGrp, (CASE WHEN e.wAgentCodeIn = e.wDnAgentCodeIn THEN 0 ELSE 1 END) as wSettleLevel, e.wTranType,
					e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, t.wGlobalPointFxRateToLocal,
					e.wCommissionCutoffHKD, e.wCurTotExp_Org , e.wCurTotExpFxRate, e.wSettleTranNo, e.wLocationGrp 
				From cteAllSettleTranDtl e
				Left Join cteAllSettleTran t on t.wAgentCodeIn = e.wAgentCodeIn And t.wSettleTranNo = e.wSettleTranNo And t.wStatus != 'X'
				Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp) 
				Left Join cteCICommToComp cic on cic.wDnAgentCodeIn = e.wDnAgentCodeIn And cic.wSettleCompNo = e.wSettleCompNo And cic.wCurrCode = e.wCurrCode And cic.wSettleCageCodeIn = e.wSettleCageCodeIn
				Where e.wYearMth=@sYearMth 
					And (@sTranType = '' Or e.wTranType = @sTranType)
					And (@sAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @sLineGrp
					And (@sLocationGrp = ''  or e.wLocationGrp = @sLocationGrp)
					AND e.wIsRewards = 'N'
		END 

	--select * from @sMthEndLst Order by wAgentCodeIn, wCompNo, wDnAgentCodeIn;return;		
	END
	---------------------------------------------------------------------------------
	;With cteTotDrinkRemain as (
		Select e.wDrinkGrp, max(c.wSortSeq) as wSortSeq, sum(e.wDrinkRemain) as wDrinkRemain 
			From #sMthEndLst e inner join mCompany c on c.wCompNo = e.wCompNo  
			inner join mCage cg on cg.wCageCodeIn =e.wCageCodeIn
			Group by e.wDrinkGrp
	)
	Update s Set wDrinkTotRemain = dr.wDrinkRemain
		From #sMthEndLst s 
			inner join mCompany c on c.wCompNo = s.wCompNo  
			inner join mCage cg on cg.wCageCodeIn = s.wCageCodeIn
			Left join cteTotDrinkRemain dr on dr.wDrinkGrp = s.wDrinkGrp And dr.wSortSeq = c.wSortSeq
    ---------------------------------------------------------------------------------
	-- Return Result
    IF (@sTranType = 'D')
    BEGIN
		Select c.wCName + (CASE WHEN e.wCurrCode='CNY' THEN '*' WHEN @sIsOversea='Y' And e.wCurrCode='HKD' THEN '#' ELSE '' END) as wCompCName, 
				cg.wCName + (CASE WHEN e.wCurrCode='CNY' THEN '*' WHEN @sIsOversea='Y' And e.wCurrCode='HKD' THEN '#' ELSE '' END) as wCageCName, 
				e.wShareGrp,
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
				ISNULL(e.wMI_Roll,0) AS wMI_Roll , ISNULL(e.wMI_Comm,0) AS wMI_Comm , ISNULL(e.wMI_Drink,0) AS wMI_Drink,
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
		From mCompany c
		INNER Join mCage cg on c.wCompNo = cg.wCompNo
		INNER Join #sMthEndLst e on c.wCompNo = e.wCompNo And cg.wCageCodeIn = e.wCageCodeIn
		Where 
    		c.wStatus ='A' 
		Order by e.wAgentCode, e.wDnAgentCode, c.wDrinkGrp, c.wSortSeq
	END
    ELSE
    BEGIN
		Select c.wCName as wCompCName, cg.wCName as wCageCName,  e.wShareGrp,
				e.wAgentCode, e.wAgentCName,
				e.wDnAgentCode, e.wDnAgentCName,
				e.wAgentCode_Display as wAgentCode_Display,
				e.wDnAgentCode_Display as wDnAgentCode_Display,
				c.wCompNo, cg.wCageCodeIn, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, 
				--e.wC_Roll, e.wC_Comm , e.wC_Drink , e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , 
				ISNULL(e.wC_Roll,0) AS wC_Roll, ISNULL(e.wC_Comm,0) AS wC_Comm , ISNULL(e.wC_Drink,0) AS wC_Drink, ISNULL(e.wS_Roll,0) AS wS_Roll , 
				ISNULL(e.wS_Comm,0) AS wS_Comm , ISNULL(e.wS_Drink,0) AS wS_Drink ,  ISNULL(e.wI_Roll,0) AS wI_Roll ,ISNULL( e.wI_Comm,0) AS wI_Comm , ISNULL(e.wI_Drink,0) AS wI_Drink , 
				--e.wCI_Roll , e.wCI_Comm , e.wCI_Drink, 
				ISNULL(e.wCI_Roll,0) AS wCI_Roll , ISNULL(e.wCI_Comm,0) AS wCI_Comm , ISNULL(e.wCI_Drink,0) AS wCI_Drink, 
				ISNULL(e.wMI_Roll,0) AS wMI_Roll , ISNULL(e.wMI_Comm,0) AS wMI_Comm , ISNULL(e.wMI_Drink,0) AS wMI_Drink, 
				e.wCI_CommToComp, 
				--e.wTOTIOU_Roll, e.wTOTIOU_Comm, e.wTOTIOU_Drink, e.wDOWN_Roll, e.wDOWN_Comm, wDOWN_Drink, wAllComm,
				ISNULL(e.wTOTIOU_Roll,0) AS wTOTIOU_Roll, ISNULL(e.wTOTIOU_Comm,0) AS wTOTIOU_Comm, ISNULL(e.wTOTIOU_Drink,0) AS wTOTIOU_Drink, 
				ISNULL(e.wDOWN_Roll,0) AS wDOWN_Roll, ISNULL(e.wDOWN_Comm,0) AS wDOWN_Comm, ISNULL(wDOWN_Drink,0) AS wDOWN_Drink,ISNULL( wAllComm,0) AS wAllComm,
				e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wBFPenalty ,
				isnull(e.wCurTotComm,0) as wCurTotComm , isnull(e.wCurTotDrink,0) as wCurTotDrink ,e.wCurTotExp , e.wCurTotExp_Card, e.wDrinkRemain , 
				isnull(e.wDrinkTotRemain,0) as wDrinkTotRemain, e.wDrinkToNextMonth , 
				isnull(e.wDrinkToCash,0) as wDrinkToCash, e.wDrinkPeriod , e.wExpRemain , e.wCommission , wCommissionCutoff, e.wDrinkToCashRate,
				e.wDrinkGrp, e.wSettleLevel, isnull(e.wTranType, @sTranType) as wTranType,
				e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, 
				round(e.wGlobalPointUse_InForeignCurr * e.wGlobalPointFxRateToLocal / 0.8, 0, 1) as wGlobalPointUse_InHKD_Real,
				e.wGlobalPointFxRateToLocal,
				e.wCommissionCutoffHKD as wCommissionCutoffHKD, e.wCurTotExp_Org, wCurTotExpFxRate, wSettleTranNo, c.wLocationGrp 
		From mCompany c
		INNER JOIN mCage cg on c.wCompNo = cg.wCompNo
		Left Join #sMthEndLst e on c.wCompNo = e.wCompNo And cg.wCageCodeIn = e.wCageCodeIn
		Where 
    		c.wStatus ='A' And e.wAgentCodeIn is not null
		Order by e.wAgentCode, e.wDnAgentCode, c.wDrinkGrp, c.wSortSeq
    END
	---------------------------------------------------------------------------------		
	IF OBJECT_ID('tempdb..#sMthEndLst') IS NOT NULL
		DROP TABLE #sMthEndLst
	IF OBJECT_ID('tempdb..#sShareList') IS NOT NULL
		DROP TABLE #sShareList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END

GO
