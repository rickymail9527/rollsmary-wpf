SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSettleInstant]
(	
	/*	
		----------------------------------------------------------
		-- RollsMary 即出佣金 (結算, Preview, Void) Process
		--------------------------------------------------------
		-- First Time Load default Setting				
		
		
		--- Print out the completed Transaction (Change to spq.GetSettleInstantRolling)
		exec spqGetSettleInstantInfo 50,'02/06/2013', 1, '201302', '', '', '','',  'H', 'N','P','25_20140510_000072',1000000000, 3, '', '',  0, 'mac01'
		exec spqGetSettleInstantInfo 50,'02/06/2013', 1, '201302', '', '', '','',  'D', 'N','P','25_20140510_000072',1000000000, 3, '', '',  0, 'mac01',0,''
		
		-- Preview --------------------------------------------
		exec spa.SetSettleInstant 10,'2015-10-28T00:00:00', 2, '201510', '1600033118', '', '10','90',  'H', 'N','V','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstant 10,'2015-10-28T00:00:00', 2, '201410', '1600033118', '', '10','90',  'D', 'N','V','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstant 10,'2015-10-28T00:00:00', 2, '201510', '1000010180', '', '10','90',  'D', 'N','V','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','','','','','','90'

		-- Create Rec --------------------------------------------
		exec spa.SetSettleInstant 10,'2015/10/02', 1, '201510', '1000031235', '', '10','90',  'D', 'Y','','',1000000000, 3, '', '', 0, 'mac01',1,'','','','I','0'

		exec spa.SetSettleInstant 10,'02/06/2013', 1, '201302', '1000010601', '', '10,25','80, 80',  'D', 'Y','','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstant 10,'02/06/2013', 1, '201302', '1000015176', '', '10,25','80, 80',  'D', 'Y','','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstant 10,'02/06/2013', 1, '201302', '9000013335', '', '21','115',  'D', 'Y','','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstant 10,'05/26/2014', 1, '201305', '1000031636', '', '10','90',  'D', 'Y','','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		
		-- using Custom Instant Card
		exec spa.SetSettleInstant 15,'02/04/2013', 1, '201302', '1000010237', '', '10,60','90,60',  'D', 'Y','','',1000000000,3, '1000032026', '', 0, 'mac01'	

		-- Cancel/Void Transactions
		exec spa.SetSettleInstant 30,'2012-06-20', 1, '2012006', '1000010205' ,'',  '',   '',  'D', 'N','X', '30_20120620_000013', 1000000000, 9, '', '', 0, 'mac01',0,'','','','I','' 

		--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
	@pCompNo int,							-- 唔會有 zero
 	@pDate datetime,
	@pShift varchar(1),
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pCompLst varchar(200),					-- Comp No. List
	@pCommRateLst varchar(200),				-- Commission Rate List by Selected Comp No List
	@pShowType varchar(1),					-- Show (H)eader/(D)etails
	@pCreateRec varchar(1),				-- Y = (Yes) Write Trans to the Tables
	@pMode nvarchar(1),						-- V = Preview, P = Print, X = Cancel Instant Transaction, C=Confirm Paid Commision, '' = Nothing  for Reporting
	@pSettleTranNo varchar(20),			-- if it has Settlement transaction
	@pUpdBy bigint,
	@pDeductExpOpt int=3,					-- 0 = Deduct Share Expense, 1 = Deduct Non-Share Expense, 3 = Deduct All Type Expense, 9 = Do not Deduct any Type of Expense
	@pInstantCardCodeIn varchar(14)='',	-- ''= Run in Default Card , <>'' move Rolling to special AgentCodeIn
	@pPaidAtMacau varchar(1),				-- Paid at Macau
	@pCommToHKDFxRate numeric(12,6),		-- Foreign Commission to HKD FxRate (when Paid at Macau ='Y')
	@pLocationGrp varchar(15) = '',
	@pGlobalPointFxRate numeric(12,6)=0,	-- Global Point = Macau 共用積分 (HKD), use to exchange HKD to Foreign Currency
	@pCurrLst XML,
	@pCustomerRid bigint,
	@pRemark nvarchar(100),
	@pSettleType varchar(2),				-- I 即出 MI 月結即出 佣金不同
	@pDrinkRateLst varchar(200)='',			-- 積分率 List
	@pInstantCardCodeInBPlay varchar(14)='', -- Instant Card for B Play  AgentCodeIn
	@pPlayTypeCardLst XML='', 				-- 馬尼拉即出佣金Setting List
	@pCompCurrencyLst XML='', 				-- 指定場管, 可即出有關貨幣
	@pCommRateMILst varchar(200)=''			-- Commission Rate [MI] List by Selected Comp No List

	/** 		
		-> Instant Payment Logic (Refer to Visio file Rollex\Doc\2013_InstantSettle_Flow.vsd)
			-> 		(Step 00) load Different type of Cards Setting (e.g. 即出卡Instant Card (Custom Instant Card) by Rules, 消費卡Expense Card and 即差卡Diff Card)

					Instant Card = Sum(Total Selected Rolling in 10000 unit) * 90
					Expense Remain Share Drink = return (BF Share Drink Drink - Expense [BF Share Drink Expense + Current Share Drink Expense]) <0
					Expense Remain Non Share Drink = return (BF Non Share Drink Drink - Expense [BF Non Share Drink Expense + Current Non Share Drink Expense]) <0
					Expense Remain =Expense Remain Share Drink +Expense Remain Non Share Drink
					Expense Card = Sum(Expense Remain)
					Instant Card = Rolling Commission 
					Diff. Card = Instant Card - Final Paid of Commission Cut off [50/100] 
					Settle Current Transactions
						eBFTran Table								(Drink, Expense)
						eExpTran									(CRM, UO Internal/External)
						eRollTran,	eRollTranDtl, eRollTranDtlRatio
						eChipTran									(即出卡/消費卡/即差卡)
					Create Transactions
						eSettleTranInstant with wSettleTranNo <--> related Table's wSettleInstantTranNo as link Key
						eSettleTranInstantDtl with wSettleTranNo <--> related Table's wSettleInstantTranNo as link Key
					  if Void, Void Key wRefSettleTranNo  <--> related Table's wSettleInstantTranNo as link Key
					Sync record with CRM 
						by SP [spa].[SynRecToOtherParties] 'EXPENSE_INSTANT', Table eExpTran.RowID where wExpGroup<>'UO' and wSettleInstantTranNo=Related TranNo

		deduct flow:
		step 01 -> negative Card Expense Deduct positive card Expense
		step 02 -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
		step 03 -> BF Drink - Current Negative Drink 
				-> BF Drink - normal expense
		step 03.1 -> deduct Non-Share Expense by BF Share-Drink if nothing BF Non-Shrink
		step 04 ***** Now It will be set to Zero (不可使用當月食津)
					-> Current Drink - Current Negative Drink 
					-> Current Drink - normal expense + Internal card expense
		step 05 -> Clear Remain Free Drink	
		step 06 -> Internal card expense (use 1:1 deduct) but External Card Expense needs to compare and deduct card expense by 0.8 rate
		step 07 -> Apply Deduct to Free Expense, BF Drink, Current Drink, Card expense base on deduct List at step 04
		
		step 08   -> Use Commission to deduct Remain Negative Drink> Remain Expense> BF Expense > Penalty  
		step 09   -> Use Remain Free Drink, BF Drink , Cur Drink to Deduct Remain BF Exp after Commission Deduct
		step 10   -> ***** Igore Deduct Penalty *******
				   -> Use BF Drink (Expire), Cur Drink (Expire) to Deduct Remain IOU Penalty after Commission Deduct
				   -> can only use BF Drink, Cur Drink which is expire at current period And DrinkGrp = 0 to deduct iou penalty
				   -> remain drink will change to cash
		step 11 -> ***** Skiped Step 11 for Instant payment ********
				   -> Check BF remain, Current Drink Remain
			       -> Change Drink to Cash

		*** Only Accept BF Drink and not including Current Gain Drink
		*** 不扣罰息
	**/
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	
	declare @sCompNoMain int, @sDefaultMainCompNo int, @sCompCName nvarchar(30)
	declare @sCompCurrCode varchar(3)
	declare @sAgentCode nvarchar(20), @sAgentCName nvarchar(30), @sEliteMember nvarchar(15), @sEliteDrinkPeriod numeric(18,4)
	declare @sExpCard1 varchar(14),@sExpCard2 varchar(14),@sBFExpCard varchar(14)
	declare @sExpCard1Code nvarchar(20), @sExpCard2Code nvarchar(20), @sBFExpCardCode nvarchar(20)
	declare @sExpCard1CName nvarchar(100),@sExpCard2CName nvarchar(100),@sBFExpCardCName nvarchar(100)
	declare @sExpCard1CodeIn varchar(14), @sExpCard2CodeIn varchar(14), @sBFExpCardCodeIn varchar(14)	
	declare @sExpCust2 varchar(14), @sBFExpCust varchar(14)
	----
	declare @sInstCard varchar(14), @sInstCardCode nvarchar(20), @sInstCardCName nvarchar(100)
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
	declare @sSynRefRowID bigint, @sEnableSyncCRM varchar(1)
	declare @sFirstTran int, @sCurCompNo int, @sCurRollSettleRolling numeric(22,4)
	declare @sRollDtlSettleCompNo int, @sRollDtlSettleTranNo nvarchar(10), @sRollDtlSettleRolling numeric(22,4)
	declare @sRollDtlRtnCode int
	declare @sRollDtlErrMsg nvarchar(2000)
	declare @sRollDtlXML xml
	declare @cuXML nvarchar(2000)
	declare @sChipTranXML xml
	declare @sRefChipMoveTranNo nvarchar(20)
	declare @sBeginTranCount int
	declare @sStoreNegativeAmt numeric(18,4)
	declare @sCurrCode varchar(4), @sFxRate numeric(12,6)
	declare @sIsInternalUse nvarchar(1), @sEnableIntCardOpt nvarchar(1)
	declare @sIsOversea varchar(1), @sLocationCurrCode varchar(3), @sMissCurrFxRate nvarchar(10)
	declare @sPaidByHKD varchar(1)
	declare @sBPlayCardCName nvarchar(100), @sBPlayCardLineGrp varchar(10)
	declare @sBPlayCardCustCodeIn varchar(14), @sBPlaySettleRidLst varchar(2000)
	declare @sRollByCurrLst nvarchar(1000), @sCommByCurrLst nvarchar(1000)
	declare @sLocationGrpSet varchar(100), @sIsMergeLocGrpMthEndChk varchar(5), @sLocationGrpSet_Roll varchar(100)
	declare @sTestMode varchar(1)
	declare @sRollXMLDateTime datetime2(7)
	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)	
	
	--Carey For Zero Rolling
		DECLARE @sContext_info varbinary(128)
		SET @sContext_info = cast('SetSettleInstant' as varbinary(128))
		SET Context_info @sContext_info

	-- Get Location Grp List e.g. philip01, philip02
	--Select @sLocationGrpSet=wLvlAgentCodeIn from dbo.mSettleInstantSet where wType='LocationGrpSet'
	Select @sLocationGrpSet=wOptType from dbo.mSettleInstantSet where wType='LocationGrpSet'
	set @sIsMergeLocGrpMthEndChk='Y'
	set @sRollXMLDateTime=GETUTCDATE()

	if @@SERVERNAME = 'V2-DB01'	
		set @sTestMode='Y'
	else
		set @sTestMode='N'


	--for dbml
	/*
	Select 
		cast(0 as int) as wCompNoMain,
		cast('201302' as varchar(6)) as wYearMth,
		cast(0 as int) as wConfirm, 
		cast('HELLO TEST' as nvarchar(30)) as wCompCName, 
		cast('AGENTCODE' as nvarchar(20)) as wAgentCode, 
	    cast('AGENTNAME' as nvarchar(30)) as wAgentCName,
		cast('DNAGENTCODE' as nvarchar(20)) as wDnAgentCode, 
		cast('DNAGENTNAME' as nvarchar(30)) as wDnAgentCName, 
		cast(10 as int)			 as wCompNo, 
		cast('00010101' as VARCHAR(14)) as	wAgentCodeIn, 
		cast('50230211' as VARCHAR(14)) as wDnAgentCodeIn, 
		cast('HKD' as varchar(3)) as	wCurrCode, 
		cast(10000  as NUMERIC(18,4))		 as w_TotalRoll, 
		cast(1  as NUMERIC(18,4))		 as wC_Roll, 
		cast(0.1 as NUMERIC(18,4))		 as wC_Comm, 
		cast(2  as NUMERIC(18,4))		 as wC_Drink,
		cast(3  as NUMERIC(18,4))		 as wS_Roll, 
		cast(4  as NUMERIC(18,4))		 as wS_Comm, 
		cast(5  as NUMERIC(18,4))		 as wS_Drink, 
		cast(6  as NUMERIC(18,4))		 as wI_Roll, 
		cast(7  as NUMERIC(18,4))		 as wI_Comm, 
		cast(8  as NUMERIC(18,4))		 as wI_Drink, 
		cast(9  as NUMERIC(18,4))		 as wCI_Roll, 
		cast(10  as NUMERIC(18,4))		 as	wCI_Comm,
		cast(11  as NUMERIC(18,4))		 as	wCI_Drink,
		cast(12  as NUMERIC(18,4))		 as wMI_Roll, 
		cast(54  as NUMERIC(18,4))	 	 as wMI_Comm, 
		cast(87  as NUMERIC(18,4))		 as wMI_Drink, 
		cast(12  as NUMERIC(18,4))		 as	wBFDrink, 
		cast(13  as NUMERIC(18,4))		 as	wBFExp, 
		cast(14  as NUMERIC(18,4))		 as	wBFExpDeduct, 
		cast(15  as NUMERIC(18,4))		 as	wPenaltyDeduct,	
		cast(16  as NUMERIC(18,4))		 as	wPenalty, 
		cast(17  as NUMERIC(18,4))		 as	wBFPenalty,
		cast(18  as NUMERIC(18,4))		 as	wCurTotComm, 
		cast(19  as NUMERIC(18,4))		 as	wCurTotDrink, 
		cast(20  as NUMERIC(18,4))		 as	wCurTotExp, 
		cast(21  as NUMERIC(18,4))		 as	wCurTotExp_Card, 
		cast(22  as NUMERIC(18,4))		 as	wCurTotDrinkRemain_Share,
		cast(23  as NUMERIC(18,4))		 as	wCurTotDrinkRemain_NonShare, 
		cast(24  as NUMERIC(18,4))		 as	wDrinkRemain, 
		cast(25  as NUMERIC(18,4))		 as	wDrinkToNextMonth, 
		cast(26  as NUMERIC(18,4))		 as	wDrinkToCash, 
		cast(27  as NUMERIC(18,4))		 as	wDrinkPeriod, 
		cast(28  as NUMERIC(18,4))		 as	wExpRemain, 
		cast(29  as NUMERIC(18,4))		 as	wCommission, 
		cast(30  as NUMERIC(18,4))		 as	wCommissionCutoff, 
		cast('' as varchar(3))  as	wTranType,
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
		cast(0 as int) as	wDrinkGrp, 
		cast(0 as int) as	wSettleLevel,
		cast(null as datetime2(7)) as wCurDateTime,
		cast(null as int) as wDeductExpOpt,
		cast(0 as NUMERIC(18,4)) as wMinRolling,
		cast('' as varchar(6)) as wLastCompShiftYearMth,
		cast('' as NVARCHAR(10)) as wTableType,		
		cast('' as VARCHAR(3))  as wCurrCodeLocal,	
		cast(29  as NUMERIC(18,4)) as wCommissionHKD, 
		cast(30  as NUMERIC(18,4)) as wCommissionCutoffHKD,
		cast(0   as NUMERIC(12,6)) as wFxRateCurrToHKD,
		cast(0   as NUMERIC(12,6)) as wFxRateDivideCurrToHKD, 
		cast(0 as NUMERIC(12,6)) as wGlobalPointFxRateToLocal,
		cast(0 as NUMERIC(18,4)) as wGlobalPoint_InHKD,
		cast(0 as NUMERIC(18,4)) as wGlobalPoint_InForeignCurr,
		cast('' as varchar(15)) as wLocationGrp,
		cast('' as nvarchar(30)) as wCustomerCName,
		cast(null as datetime2(7)) as wUpdDt,
		cast(1000000000 as bigint ) as wUpdBy,
		cast('' as nvarchar(30)) as wIDNo,
		cast(0  as NUMERIC(18,4)) as wC_Roll_A_Play, 
		cast(0  as NUMERIC(18,4)) as wC_Roll_B_Play, 
		cast(0  as NUMERIC(18,4)) as wC_Roll_BX_Play, 
		cast(0  as NUMERIC(18,4)) as wC_Roll_B_BX_Play,
		cast(0  as NUMERIC(18,4)) as wMI_Roll_A_Play, 
		cast(0  as NUMERIC(18,4)) as wMI_Roll_B_Play, 
		cast(0  as NUMERIC(18,4)) as wMI_Roll_BX_Play, 
		cast(0  as NUMERIC(18,4)) as wMI_Roll_B_BX_Play,
		cast('' as NVARCHAR(1000)) as wRollDtl_Display,
		cast('' as NVARCHAR(1000)) as wCommDtl_Display,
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
			@sMthEnd_ReadyPeriod nvarchar(6)

	set @sLogProcessKey=cast(newid() as nvarchar(128))
	/*
	if @sIsMergeLocGrpMthEndChk='Y' and (@sLocationGrpSet like '%'+@pLocationGrp+'%')
		set @sMthEnd_ReadyPeriod = isnull((Select min(wValue) from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND @sLocationGrpSet like '%'+wLocationGrp+'%' ), @pYearMth)
	else
		set @sMthEnd_ReadyPeriod = isnull((Select wValue from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND wLocationGrp = @pLocationGrp ), @pYearMth)
	*/
	-- Last Ready Period of Month End (綜合)
	set @sMthEnd_ReadyPeriod = isnull((Select wValue from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND wLocationGrp = 'ALL'), @pYearMth)
	
	-- Check @pSettleType empty
	IF ISNULL(@pSettleType,'') = ''
	BEGIN
	SET @pSettleType = 'I'
	END 

	Create table #sParatmeters
		(	
			pCompNo int,					
 			pDate datetime,
			pShift char(1),
			pYearMth varchar(6),
			pAgentCodeIn VARCHAR(14),
			pLineGrp nvarchar(10),
			pCompLst varchar(200),				
			pCommRateLst varchar(200),			
			pShowType nvarchar(1),					
			pCreateRec varchar(1),				
			pMode varchar(1),						
			pSettleTranNo varchar(20),			
			pUpdBy bigint,
			pDeductExpOpt int,					
			pInstantCardCodeIn varchar(14),	
			pPaidAtMacau varchar(1),				
			pCommToHKDFxRate numeric(12,6),		
			pLocationGrp varchar(15),
			pGlobalPointFxRate numeric(12,6),
			--pCurrLst nvarchar(4000),
			pCustomerRid bigint,
			pRemark nvarchar(100),
			pSettleType varchar(2),
			pDrinkRateLst nvarchar(200),
			pInstantCardCodeInBPlay	varchar(14)
			--pPlayTypeCardLst nvarchar(4000),
			--pCompCurrencyLst varchar(4000),
			--pCommRateMILst varchar(200)
		);

		
	insert into #sParatmeters (	pCompNo,	pDate,	pShift, pYearMth, pAgentCodeIn, pLineGrp, pCompLst,	pCommRateLst,			
								pShowType,	pCreateRec, pMode,	pSettleTranNo, pUpdBy, pDeductExpOpt,					
								pInstantCardCodeIn,	pPaidAtMacau, pCommToHKDFxRate, pLocationGrp, pGlobalPointFxRate,
								--pCurrLst, 
								pCustomerRid,	pRemark, pSettleType, pDrinkRateLst, pInstantCardCodeInBPlay 
								--pPlayTypeCardLst, pCompCurrencyLst, pCommRateMILst
								)
		Select  @pCompNo, @pDate, @pShift, @pYearMth, @pAgentCodeIn, @pLineGrp, @pCompLst ,	@pCommRateLst,			
						@pShowType,	@pCreateRec, @pMode, @pSettleTranNo, @pUpdBy, @pDeductExpOpt,					
						@pInstantCardCodeIn,@pPaidAtMacau, @pCommToHKDFxRate, @pLocationGrp, @pGlobalPointFxRate,
						--cast(@pCurrLst as nvarchar(4000)), 
						@pCustomerRid, @pRemark, @pSettleType, @pDrinkRateLst, @pInstantCardCodeInBPlay 
						--cast(@pPlayTypeCardLst as nvarchar(4000)),
						--cast(@pCompCurrencyLst as varchar(4000)),
						--cast(@pCommRateMILst as varchar(200))
	


	set @sParameters= (select pCompNo, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, pCompLst,	pCommRateLst,			
									 pShowType,	pCreateRec, pMode, pSettleTranNo, pUpdBy, pDeductExpOpt,					
									 pInstantCardCodeIn, pPaidAtMacau, pCommToHKDFxRate, pLocationGrp, pGlobalPointFxRate,
									-- pCurrLst, 
									 pCustomerRid, pRemark, pSettleType, pDrinkRateLst, pInstantCardCodeInBPlay 
									-- pPlayTypeCardLst, 
									-- pCompCurrencyLst, 
									-- pCommRateMILst
							  from #sParatmeters as wParameters FOR XML AUTO) 
	
	--set @sParameters= @sParameters+ ' pCurrLst=' + cast(@pCurrLst as nvarchar(2000))
	
	--- Trace Process Time ------
	set @sLogStartTime =getdate()
	set @sLogCurTagTime=@sLogStartTime 
	set @sLogInfo=convert(nvarchar(4000), @sLogProcessKey +' Begin of SP : ' +convert(nvarchar(23), @sLogStartTime, 121) + ' Parameters: '+ @sParameters +', pCurrLst=>'        + cast(@pCurrLst as nvarchar(4000))
																																 +', pPlayTypeCardLst=>'+ cast(@pPlayTypeCardLst as nvarchar(4000))
																																 +', pCompCurrencyLst=>'+ cast(@pCompCurrencyLst as varchar(4000))						  
						  																										 +', pCommRateMILst=>'  + cast(@pCommRateMILst as varchar(200))
						  )	
						  																													
	set @sLogLastTagTime=@sLogCurTagTime		
	
	exec spa.WriteErrorLog @sCompNoMain, @pCompNo,N'spa.SetSettleInstant', @sLogInfo, @sLogRtnCode output, @sLogErrMsg output	
	---------------------------------------------------------------------------------------
	----
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END)
	SET @sCompCName =(Select wCName from dbo.mCompany where wCompNo=@sCompNoMain)
	set @sCompCurrCode= (Select wCurrCode from dbo.mCompany where wCompNo=@sCompNoMain)
	set @sRtnStatus=''
	set @sEnableSyncCRM='Y'		-- Sync with CRM (Expense Tran)
	set @sEnableIntCardOpt='Y'	-- 非內部咭才可做Transfer
	set @sBeginTranCount=@@TRANCOUNT 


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
			wCompNo int,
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
		wTableType nvarchar(10) default(''),
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wFxRateDaily NUMERIC(12,6) default 0,
		wFxRateDivideDaily NUMERIC(12,6) default 0,
		wToCurr nvarchar(10)		
    );
	Create table #sCurrList
    (	
		wTableType nvarchar(10),
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wFxRateDaily NUMERIC(12,6) default 0,
		wFxRateDivideDaily NUMERIC(12,6) default 0,	
		wToCurr nvarchar(10)		
    );
	create table #sRollRatio
		(	wRowId int identity(1,1) primary key,
			wCompNo int,
			wReferRID nvarchar(10) , 
			wRollTypeCode nvarchar(10) , 
			wRollInput NUMERIC(22,4) default(0), 
			wRollRatio NUMERIC(18,4) default(0),  
			wRatio NUMERIC(18,4) default(0)
		)
	Create table #sVoidRollDtl
		(	
			wCompNo int,
			wAgentCodeIn varchar(14),
			wTranNo varchar(14)
		);
	Create table #sVoidRollDtlRatio
		(	
			wCompNo int,
			wAgentCodeIn varchar(14),		
			wRID bigint
		);

	-- Current Still Running Rolling List
	Create table #sRollTranOpenStatusList    
		(	
			wCompNo int,
			wAgentCodeIn varchar(14),
			wTranNo varchar(14),
			wRolling NUMERIC(22,4),
			wType varchar(1),
			wRollingSettle NUMERIC(22,4),
			wTableType varchar(10),
			wChipCode varchar(10),
			wCurrCode varchar(3),
			wCardCode nvarchar(5),
			wFxRate NUMERIC(12,6),
			wShowType varchar(3),
			wPlayType varchar(10),
			wIsMthInterestRoll char(1), 
			wIsLocalCapital char(1),
			wRefNoBPlay varchar(200),
			wRollTranDtlRID BIGINT,
			wRoll_C  NUMERIC(22,4) default(0), 
			wRoll_MI NUMERIC(22,4) default(0),
			wRollTypeCode varchar(10)
		);
	-- Current Still Running Rolling List - Instant
	Create table #sRollInstantCardOpenStatusList    
		(	
			wCompNo int,
			wAgentCodeIn varchar(14),
			wTranNo varchar(14)		
		);

	Create table #sLastRollBal    
		(	
			wCompNo int,
			wAgentCodeIn varchar(14),		
			wDailyBal NUMERIC(22,4),
			wMthBal NUMERIC(22,4)
		);	
	
	Create table #sRollTranDtl
		(
			wCompNo int,
			wCageCodeIn varchar(14),
			wTranNo varchar(14),
			wTableType varchar(10),
			wChipCode varchar(10), 
			wCurrCode varchar(3),
			wCardCode nvarchar(5),
			wRollTypeCode varchar(10),
			wRolling NUMERIC(22,4) default(0), 
			wRemark  nvarchar(100),
			wSetType  nvarchar(5),
			wPeriodCodeIn  varchar(20),		
			wAgentCodeIn varchar(14),
			wCName  nvarchar(30),
			wLineGrp nvarchar(10),
			wCageCName nvarchar(30),	
			wXML nvarchar(2000),						
			wFxRate	 numeric(12,6),
			wShowType varchar(3),
			wPlayType varchar(10),
			wIsMthInterestRoll char(1), 
			wIsLocalCapital	char(1),
			wFxRateRoll	 numeric(12,6),
			wRefNoBPlay	varchar(200),
			wSortKey	int default(99), 
			wKeyNo	int identity(1,1),
			wGuidDateTime datetime2(7) null,
			wGuid	varchar(30) default('')
		)
	
	-- Instant Card Deposit List 
	Create table #sInstCardDepositeLst
		(			
			wCompNo int,
			wCashChip numeric(18,4),
			wSettleChip numeric(18,4),
			wFrCompNo int,
			wFrCompCName nvarchar(30),
			wSortID nvarchar(10),
			wType nvarchar(10),
			wStoreC_CodeIn varchar(14),
			wStoreC_CustCodeIn varchar(14),
			wRemark nvarchar(500),
			wSortKey nvarchar(10),
			wCurrCode varchar(3),
			wFxRate numeric(12,6),
			wCashChipHKD numeric(18,4)
		)

	Create table #sBPlayCardDepositeLst
		(			
			wCompNo int,
			wCashChip numeric(18,4),
			wSettleChip numeric(18,4),
			wFrCompNo int,
			wFrCompCName nvarchar(30),
			wSortID nvarchar(10),
			wType nvarchar(10),
			wStoreC_CodeIn varchar(14),
			wStoreC_CustCodeIn varchar(14),
			wRemark nvarchar(500),
			wSortKey nvarchar(10),
			wCurrCode varchar(3),
			wFxRate numeric(12,6),
			wCashChipHKD numeric(18,4)
		)
	Create table #sDepositeLst
		(			
			wCurrCode varchar(3),
			wComm		numeric(18,4),
			wCashChip	numeric(18,4),
			wRemainChip numeric(18,4)					
		)
    CREATE TABLE #sLocCompList 
		(
			wCompNo int,
			wCageCodeIn varchar(14),
			wCName nvarchar(30),
			wCurr varchar(3),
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
		wSettleCurrCode varchar(3)
    );
	Create table #sCommRateManilaLst
    (	
		RowID bigint,
		wLocationGrp varchar(15),
		wPlayType varchar(10),
		wPlayTypeDesc NVARCHAR(20),
		wChipCode VARCHAR(10),
		wCurrCode VARCHAR(3),
		wCommRate numeric(18,4) default 0,
		wCommRate_MI numeric(12,6) default 0		
    );
	Create table #sCompCurrencyLst
    (			
		wCompNo int,
		wCurrCode VARCHAR(3)		
    );

	Create table #sBPlaySettleTranRID
	(	
		wRID bigint
	);

	DECLARE @sLineGrpLst TABLE
		(
			wLineGrp nvarchar(2)
		);

	--DECLARE @sTmpTable TABLE
	--	(
	--		RowID bigint
	--	)

	/*
	DECLARE @sTxferCTR_RollBackResult AS TABLE(		
			wGUID					VARCHAR(30),
			TranID					INT					
			,DtlID					INT
			,wTranSeq				INT
			,wTranSubSeq			INT
			,wTransferTranType		VARCHAR(6)
			,wTranType				VARCHAR(6)
			,wTransferType			VARCHAR(20)
			,wType					VARCHAR(10)
			,wStoreType				VARCHAR(10)
			,wRefNo					VARCHAR(20)
			,RowID					BIGINT
			,wTranAgentCodeIn		VARCHAR(14)
			,wTranAgentCode			NVARCHAR(20)
			,wTranAgentCode_Display	NVARCHAR(30)
			,wRelateAgentCodeIn		VARCHAR(14) 
			,wRelateAgentCode		NVARCHAR(20)
			,wCompNo				INT
			,wCompCName				NVARCHAR(20)
			,wLocationGrp			VARCHAR(15)		
			,wCurrCode				VARCHAR(3)
			,wCurDateTime			DATETIME2
			,wRemark				NVARCHAR(500)
			,wSysRemark				NVARCHAR(500)
			,wIsInternalTran		CHAR(1)
			,wAmount				NUMERIC(18,4)
			,wAmountHKD				NUMERIC(18,4)
			,wFxRate				NUMERIC(12,6)
			,wFxRateToHKD			NUMERIC(12,6)
			,wPenalty				NUMERIC(18,4)
			,wPenaltyHKD			NUMERIC(18,4)
			,wAction				CHAR(1)
			,wCustomerRID			BIGINT
			,wCustomer				NVARCHAR(50)

		)
	*/
	------------------------------------------------------------------------------------------------
	CREATE TABLE #sInstantResult
	(
		wRowId						INT identity(1,1) primary key,
		wCompNoMain					INT,
		wYearMth					NVARCHAR(6),
		wConfirm					INT, 
		wCompCName					NVARCHAR(30), 
		wAgentCode					NVARCHAR(20), 
	    wAgentCName					NVARCHAR(30),
		wDnAgentCode				VARCHAR(14), 
		wDnAgentCName				NVARCHAR(30), 
		wCompNo						INT, 
		wAgentCodeIn				VARCHAR(14), 
		wDnAgentCodeIn				VARCHAR(14), 
		wCurrCode					VARCHAR(4), 
		w_TotalRoll					NUMERIC(18,4), 
		wC_Roll						NUMERIC(18,4), 
		wC_Comm						NUMERIC(18,4), 
		wC_Drink					NUMERIC(18,4),
		wS_Roll						NUMERIC(18,4), 
		wS_Comm						NUMERIC(18,4), 
		wS_Drink					NUMERIC(18,4), 
		wI_Roll						NUMERIC(18,4), 
		wI_Comm						NUMERIC(18,4), 
		wI_Drink					NUMERIC(18,4), 
		wCI_Roll					NUMERIC(18,4), 
		wCI_Comm					NUMERIC(18,4),
		wCI_Drink					NUMERIC(18,4), 
		wMI_Roll					NUMERIC(18,4), 
		wMI_Comm					NUMERIC(18,4), 
		wMI_Drink					NUMERIC(18,4),
		wBFDrink					NUMERIC(18,4), 
		wBFExp						NUMERIC(18,4), 
		wBFExpDeduct				NUMERIC(18,4), 
		wPenaltyDeduct				NUMERIC(18,4),	
		wPenalty					NUMERIC(18,4), 
		wBFPenalty					NUMERIC(18,4),
		wCurTotComm					NUMERIC(18,4), 
		wCurTotDrink				NUMERIC(18,4), 
		wCurTotExp					NUMERIC(18,4), 
		wCurTotExp_Card				NUMERIC(18,4), 
		wCurTotDrinkRemain_Share	NUMERIC(18,4),
		wCurTotDrinkRemain_NonShare NUMERIC(18,4), 
		wDrinkRemain				NUMERIC(18,4),  
		wDrinkToNextMonth			NUMERIC(18,4), 
		wDrinkToCash				NUMERIC(18,4), 
		wDrinkPeriod				NUMERIC(18,4), 
		wExpRemain					NUMERIC(18,4), 
		wCommission					NUMERIC(18,4), 
		wCommissionCutoff			NUMERIC(18,4), 
		wTranType					NVARCHAR(3),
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
		wDrinkGrp					INT, 
		wSettleLevel				INT,
		wCurDateTime				DATETIME,
		wDeductExpOpt				INT,
		wMinRolling					NUMERIC(18,4),
		wLastCompShiftYearMth		NVARCHAR(6),
		wGlobalPointFxRateToLocal	NUMERIC(12,6),
		wGlobalPoint_InHKD			NUMERIC(18,4),
		wGlobalPoint_InForeignCurr	NUMERIC(18,4),
		wLocationGrp				NVARCHAR(15),
		wCommissionHKD				NUMERIC(18,4), 
		wCommissionCutoffHKD		NUMERIC(18,4), 
		wTableType					NVARCHAR(10),		
		wCurrCodeLocal				NVARCHAR(5),		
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
		wRollDtl_Display			NVARCHAR(1000),
		wCommDtl_Display			NVARCHAR(1000),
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
		(	RowID int,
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

	Create table #sBPlayTranSettle
		 (
			RowID				bigint,
			wBPlayAgentCodeIn	varchar(14), 
			wSettleCurrCode		varchar(3),
			wCommRate			numeric(18,4), 
			wCapitalCommission	numeric(18,4),
			wRefNo				varchar(20),
			wRollTranDtlRID		bigint,		
			wRollTranYearMth	varchar(6),
			wSettleInstantTranNo varchar(20),
			wType				varchar(10),
			wCompNo				int,
			wLocationGrp		varchar(15),
			wPlayType			varchar(10),
			wChipCode			varchar(10),
			wShowType			varchar(3),
			wCurrCode			varchar(3),
			wRolling			numeric(18,4),
			wCommRate_B_BX		numeric(18,4), 
			wCommission_Agent  	numeric(18,4), 
			wCommission_Other  	numeric(18,4),
			wAgentCodeIn_Share	varchar(14)			
		 )

	---------------
	Create table #sBFDrinkListByLocation
	(	
		wLocationGrp_Local	varchar(15),
		wLocationGrp_Ext	varchar(15),
		wCurrCode			varchar(3),
		wToCurrCde			varchar(3),
		wRatio				numeric(12,6),
		wPriority			int,
		wLocation_Ext		varchar(50) default('')
	);
	------------------------------------------------------------------------------------------------
	declare @sLineGrp nvarchar(10)
	declare @sAgentCodeIn varchar(14),  @sCustCodeIn varchar(14)
	declare @sMinRolling NUMERIC(18,4) 
	declare @sCurYearMth nvarchar(6)
	declare @sHasLastMthEnd int
	declare @sProcessType nvarchar(20)
	declare @sLastCompShiftYearMth nvarchar(6)
	declare @sDocHandleCurrtLst INT
	declare @sDocHandleCommRateLst INT
	declare @sDocHandleCompCurrencyLst INT
	declare @sXMLKeyValue int
	---
	set @sHasLastMthEnd=0
	set @sMinRolling = 0

	if cast(@pCurrLst as nvarchar(2000)) =''
		set @pCurrLst =null

	IF (@pCurrLst is not null) BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCurrtLst OUTPUT, @pCurrLst
		
		if (replace(cast(@pCurrLst as varchar(max)), char(13)+char(10),'') like '%/></ArrayOfSettlementCurrList>%')
			set @sXMLKeyValue=1
		else
			set @sXMLKeyValue=2

		Insert into #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wToCurr)
		SELECT	*		
			FROM OPENXML (@sDocHandleCurrtLst,'ArrayOfSettlementCurrList/SettlementCurrList', @sXMLKeyValue)
			WITH (
				wTableType nvarchar(10), wCurr nvarchar(10), wFxRate numeric(12,6), wFxRateDivide numeric(12,6), wToCurr nvarchar(5)
			)
		EXEC sp_xml_removedocument @sDocHandleCurrtLst
		-- insert local to local if missing
		if (isnull((Select count(*) from #sCurrList where wCurr=@sCompCurrCode and wToCurr=@sCompCurrCode), 0)=0)
		begin
			Insert into #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
				Select '', @sCompCurrCode, 1, 1, 1, 1, @sCompCurrCode

			update c set
				wFxRateDaily =wFxRate,
				wFxRateDivideDaily=wFxRateDivide
			from 
				#sCurrList c
		end
		else
		begin
			update c set
				wFxRateDaily =wFxRate,
				wFxRateDivideDaily=wFxRateDivide
			from 
				#sCurrList c
		end
	END
	
	--- IF XML string Not Found, Get From System
	IF ((Select count(*) from #sCurrList where isnull(wCurr,'')<>'' ) = 0) BEGIN
		
		--remove empty currency 
		delete from #sCurrList where isnull(wCurr,'')=''

		Insert into #sCurrListTemp (wTableType,	wCurr,	wFxRate,	wFxRateDivide,	wFxRateDaily,	wFxRateDivideDaily,	wToCurr)
			EXEC dbo.spqGetSettlementCurrList 'ALL', @pYearMth
			--EXEC dbo.spqGetCurrList '', '', @pYearMth, '';			
		Insert into #sCurrList
			Select '' as wTableType, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily,  wToCurr
			from #sCurrListTemp
			group by wCurr, wCName, wEName, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily,  wToCurr
		--- For testing
			--Insert into #sCurrList
			--	Select 'HKD' as wTableType, 'HKD', '', '', 1, 1, 'HKD'
			--	union all
			--	Select 'HKD' as wTableType, 'RMB', '', '', 0, 0.78, 'HKD'
		 
	END
	
	-- add Other CurrList that not pass from parameters
	if (not exists (Select * from #sCurrListTemp))
	begin
		Insert into #sCurrListTemp (wTableType,	wCurr,	wFxRate,	wFxRateDivide,	wFxRateDaily,	wFxRateDivideDaily,	wToCurr)
				EXEC dbo.spqGetSettlementCurrList 'ALL', @pYearMth
				--EXEC dbo.spqGetCurrList '', '', @pYearMth, '';			

	
		;with cteList as (
			Select '' as wTableType, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily,  wToCurr
				from #sCurrListTemp
				group by  wCurr, wCName, wEName, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily,  wToCurr
		)
		Insert into #sCurrList (wTableType, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily,  wToCurr)			
			select '', wCurr, wCName, wEName, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily,  wToCurr
			from 
				cteList c
			where 
				not exists (Select * from #sCurrList where wCurr=c.wCurr and wToCurr=c.wToCurr)
	end

	--IF ((Select count(*) from #sCurrList where wCurr='HKD' and wToCurr='HKD') = 0 and
	--	(Select count(*) from #sCurrList where wCurr !='HKD' and wToCurr='HKD') > 0 ) BEGIN
	--	Insert into #sCurrList (wTableType, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	--			Select '' as wTableType, 'HKD', '', '', 1, 1, 'HKD'			
	--END
	--- Use FxRateDivide Only
	Update #sCurrList Set wFxRate=isnull(wFxRate, 1), wFxRateDivide=isnull(wFxRateDivide, 1), wFxRateDaily=isnull(wFxRateDaily, 1), wFxRateDivideDaily=isnull(wFxRateDivideDaily, 1)
	Update #sCurrList Set wFxRate=1 Where wFxRateDivide Not In (0,1)
	Update #sCurrList Set wFxRateDaily=1 Where wFxRateDivideDaily Not In (0,1)
	
	IF (Select count(*) from #sCurrList where wToCurr='HKD') > 0 
		set @sPaidByHKD='Y'


--Select * from #sCurrList;return;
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
	IF (@pPlayTypeCardLst is not null) and cast(@pPlayTypeCardLst as nvarchar(max))<>'' BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCommRateLst OUTPUT, @pPlayTypeCardLst
		if (replace(cast(@pPlayTypeCardLst as varchar(max)), char(13)+char(10),'') like '%/></ArrayOfSettleCommRateLst>%')
			set @sXMLKeyValue =1
		else
			set @sXMLKeyValue =2

		Insert into #sCommRateManilaLst (RowID, wLocationGrp, wPlayType, wPlayTypeDesc, wChipCode, wCurrCode, wCommRate, wCommRate_MI)
		SELECT	*		
			FROM OPENXML (@sDocHandleCommRateLst, 'ArrayOfSettleCommRateLst/SettleCommRateLst', @sXMLKeyValue)
			WITH (
					RowID bigint, wLocationGrp varchar(15), wPlayType varchar(10), wPlayTypeDesc nvarchar(20), wChipCode varchar(10), wCurrCode varchar(5), wCommRate numeric(18,4),  wCommRate_MI numeric(18,4)
			)
		EXEC sp_xml_removedocument @sDocHandleCommRateLst
	END
	---------------------------

	IF (@pCompCurrencyLst is not null) and cast(@pCompCurrencyLst as varchar(max))<>'' BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCompCurrencyLst OUTPUT, @pCompCurrencyLst
		if (replace(cast(@pCompCurrencyLst as varchar(max)), char(13)+char(10),'') like '%/></ArrayOfCompCurrencyLst>%')
			set @sXMLKeyValue =1
		else
			set @sXMLKeyValue =2

		Insert into #sCompCurrencyLst (wCompNo, wCurrCode)
		SELECT	*		
			FROM OPENXML (@sDocHandleCompCurrencyLst, 'ArrayOfCompCurrencyLst/CompCurrencyLst', @sXMLKeyValue)
			WITH (
					wCompNo int, wCurrCode varchar(3)
			)
		EXEC sp_xml_removedocument @sDocHandleCompCurrencyLst
	END
	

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
	
	--Test
	--set @sLastCompShiftYearMth='201301'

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
	
	if @sHasLastMthEnd >0 and @sTestMode='N'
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
	Select @sLineGrp=wLineGrp, @sAgentCode=wAgentCode, @sAgentCName =wCName, @sEliteMember=wEliteMember from dbo.mAgent with (nolock) where wAgentCodeIn=@pAgentCodeIn and wType='AGENT' 
	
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
								Select wLvlAgentCodeIn from dbo.mAgentLevel with (nolock) where wAgentCodeIn=@pAgentCodeIn 
								and wEffectYearMth <= @pYearMth and (wExpireYearMth='' or wExpireYearMth>=  @pYearMth))
	
	-- Set For Line Default Value with special condition such as Korea Line (2016-02-19: 分開不同地區, 用不同即出咭)
	Select Top 1 @sAgentCodeIn=wValue,@sCustCodeIn =wOptValue from  mSettleInstantSet m where wCompNo=0 and 
		wType='INST_CARD' and wItemCode='I' and CHARINDEX(@sLineGrp, m.wOption ,1)>0 and
		m.wLvlAgentCodeIn In (
								Select wLvlAgentCodeIn from dbo.mAgentLevel where wAgentCodeIn=@pAgentCodeIn 
								and wEffectYearMth <= @pYearMth and (wExpireYearMth='' or wExpireYearMth>=  @pYearMth))
		and isnull(m.wOptType,'')<>''
		and (m.wOptType like '%'+@pLocationGrp+'%')

	if @pInstantCardCodeInBPlay=''
	begin
		-- Set For System Default Value (B佣咭) - Commission Only and Rolling Tran is followed by 
		insert into #sCardList (wType, wAgentCodeIn)
			Select 'BPLAY_CARD', wValue from dbo.mSettleInstantSet where wCompNo=0 and wType='BPLAY_CARD' and wItemCode='SYS'	

		select @pInstantCardCodeInBPlay=wAgentCodeIn from #sCardList where wType ='BPLAY_CARD'		
	end

		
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
	Select @sExpCard1CodeIn =wAgentCodeIn, @sExpCard1Code=wAgentCode, @sExpCard1CName =wCName   from dbo.mAgent with (nolock) where wAgentCodeIn =@sExpCard1
	Select @sExpCard2CodeIn =wAgentCodeIn, @sExpCard2Code=wAgentCode, @sExpCard2CName =wCName   from dbo.mAgent with (nolock) where wAgentCodeIn =@sExpCard2
	Select @sBFExpCardCodeIn=wAgentCodeIn, @sBFExpCardCode=wAgentCode,@sBFExpCardCName =wCName  from dbo.mAgent with (nolock) where wAgentCodeIn =@sBFExpCard
	----

	-- Custom Instant Card
	if @pInstantCardCodeIn <>''	begin 
		if @pAgentCodeIn =@pInstantCardCodeIn begin
			set @sRtnStatus ='FAIL'
			goto ErrorHandle
		end
		set @sInstCard=@pInstantCardCodeIn;				
	end
	Select @sInstCardCodeIn=wAgentCodeIn, @sInstCardCode=wAgentCode, @sInstCardCName =wCName, @sInstCardLineGrp=wLineGrp 
		From dbo.mAgent with (nolock) Where wAgentCodeIn =@sInstCard and wType ='AGENT'

	if @pInstantCardCodeInBPlay<>'' 
	begin		
		Select @sBPlayCardCName =wCName , @sBPlayCardLineGrp=wLineGrp
			From dbo.mAgent with (nolock) Where wAgentCodeIn =@pInstantCardCodeInBPlay
	end
	/*
	if @pInstantCardCodeInBPlay<>'' 
	begin
		if isnull((Select count(*) From dbo.mAgent Where wAgentCodeIn =@pInstantCardCodeInBPlay and wType ='AGENT'),0)>0
		begin
			Select @sBPlayCardCName =wCName , @sBPlayCardLineGrp=wLineGrp
				From dbo.mAgent Where wAgentCodeIn =@pInstantCardCodeInBPlay and wType ='AGENT'
		end
		else
		begin			
			set @sRtnStatus ='This B Play Card Not for Agent Rolling Type'
			goto ErrorHandle		
		end
	end
	*/

	------------------------------------------------------------------------------------------------------------------------------------------	
	-- Set Difference 差額 for Commission Amount (Full - cut_off)  
	Select Top 1 @sDiffCardCodeIn=wValue from  mSettleInstantSet m where wCompNo=0 and wType='DIFF_CARD' and wItemCode='SYS' 
	Select @sDiffCardCode=wAgentCode, @sDiffCardCName =wCName from dbo.mAgent with (nolock) where wAgentCodeIn =@sDiffCardCodeIn 


	-------------------------------------
	
	-- Get Currency Code and Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	Select @sCurrCode =wCurrCode from dbo.mCompany where wCompNo= @pCompNo 
	SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @pYearMth, '', @pLocationGrp)), 0)

	

	

	-------------------------------------

	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode C - Confirm Paid Commision
	****************************************************/
	if @pMode ='C'    -- Confirm Paid Commision (即出左, 但未印, 未當Confirm, 係管理print番先當Confirm)
	begin
		declare @sLocationGrp nvarchar(15)
		set @sLocationGrp='mac01'
		set @sRtnStatus ='FAIL'
		if @pCompNo >0
		begin			
			Select @sLocationGrp =wLocationGrp from dbo.eSettleTranInstant where wSettleTranNo =@pSettleTranNo
			update eSettleTranInstant set wStatus ='C', 
					wPaidCompNo=@pCompNo, wPaidDate=@pDate, wPaidShift=@pShift, wPaidBy=@pUpdBy, 
					wPaidDt=getdate()
				where wSettleTranNo =@pSettleTranNo and  wStatus = 'O'
			if @@error=0				
				set @sRtnStatus ='OK'
		end		
		insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName, 
						wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink, 
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, 
						wMI_Roll, wMI_Comm, wMI_Drink,
						wBFDrink, 
						wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
						wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
						wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn,	wInstCardCode,						
						wInstCardCName, wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
						wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, 
						wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wMinRolling, wLastCompShiftYearMth, 
						wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wLocationGrp, wSortSeq)
		Select	0 as wCompNoMain, '' as wYearMth, 0 as wConfirm, '' as wCompCName, '' as wAgentCode, '' as wAgentCName, '' as wDnAgentCode, '' as wDnAgentCName, 
				0 as wCompNo,  @pAgentCodeIn as wAgentCodeIn, '' as wDnAgentCodeIn, '' as wCurrCode,  0 as w_TotalRoll, 0 as wC_Roll, 0 as wC_Comm,  0 as wC_Drink, 
				0 as wS_Roll, 0 as wS_Comm,  0 as wS_Drink, 0 as wI_Roll, 0 as wI_Comm,  0 as wI_Drink, 0 as wCI_Roll, 0 as wCI_Comm,0 as wCI_Drink, 
				0 as wMI_Roll, 0 as wMI_Comm,  0 as wMI_Drink,
				0 as wBFDrink, 
				0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as wPenalty, 0 as wBFPenalty, 0 as wCurTotComm, 0 as wCurTotDrink, 0 as wCurTotExp, 0 as wCurTotExp_Card, 
				0 as wCurTotDrinkRemain_Share, 0 as wCurTotDrinkRemain_NonShare, 0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 as wDrinkPeriod, 
				0 as wExpRemain, 0 as wCommission, 0 as wCommissionCutoff, '' as wTranType, 0 as wCommRate, 0 as wDrinkRate, '' as wInstCardCodeIn, '' as wInstCardCode, 
				'' as wInstCardCName, '' as wExpCard1CodeIn, '' as wExpCard1Code, '' as wExpCard1CName, '' as wExpCard2CodeIn, '' as wExpCard2Code,	'' as wExpCard2CName, 
				'' as wBFExpCardCodeIn, '' as wBFExpCardCode, '' as wBFExpCardCName, @sRtnStatus as wRtnStatus, isnull(@pSettleTranNo ,'')  as wRtnSettleTran, 
				0 as wDrinkGrp, 0 as wSettleLevel, null as wCurDateTime, null as wDeductExpOpt, 0 as wMinRolling, '' as wLastCompShiftYearMth, 
				0 as wGlobalPointFxRateToLocal, 0 as wGlobalPoint_InHKD, 0 as wGlobalPoint_InForeignCurr,	@sLocationGrp, 0 as wSortSeq				
		goto ResultHandle
	end

	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode P - Print
	****************************************************/
	else if @pMode ='P' begin		-- Print 			
		Select @sAgentCode=wAgentCode, @sAgentCName=wCName From dbo.mAgent with (nolock) Where wAgentCodeIn=@pAgentCodeIn;		
		--
		-- Insert Commission Record To Variable Table
		insert into #sInstantResult (wCompNoMain, wYearMth, wCompNo, wAgentCodeIn, wAgentCode, wAgentCName, wDnAgentCodeIn, wDnAgentCode, wDnAgentCName,
				wCurrCode, 
				wC_Roll, wC_Comm , wC_Drink,
				wS_Roll , wS_Comm , wS_Drink,
				wI_Roll , wI_Comm , wI_Drink , 
				wCI_Roll , wCI_Comm, wCI_Drink,
				wMI_Roll, wMI_Comm , wMI_Drink, 
				wBFDrink , wBFExp , wBFExpDeduct, wBFPenalty, wPenaltyDeduct, wPenalty ,
				wCurTotComm , wCurTotDrink , wCurTotExp , wCurTotExp_Card, wDrinkRemain , wDrinkToNextMonth , wDrinkPeriod , 
				wDrinkToCash, wExpRemain , wCommission , wCommissionCutoff, wTranType, wCurDateTime,
				wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, 
				wTableType, wCurrCodeLocal, wFxRateCurrToLocal,wFxRateDivideCurrToLocal,
				wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD)
			---
			Select e.wCompNo as wCompNoMain, e.wYearMth, e.wSettleCompNo, e.wAgentCodeIn, m.wAgentCode, m.wCName, e.wDnAgentCodeIn, null , null,
					e.wCurrCode, 
					e.wC_Roll, e.wC_Comm, e.wC_Drink, 
					e.wS_Roll, e.wS_Comm, e.wS_Drink, 
					e.wI_Roll, e.wI_Comm, e.wI_Drink, 
					e.wCI_Roll, e.wCI_Comm, e.wCI_Drink,
					e.wMI_Roll, e.wMI_Comm, e.wMI_Drink, 
					e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, 
					e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
					e.wDrinkToCash, e.wExpRemain, e.wCommission, e.wCommissionCutoff, 'D' as wTranType, e.wCurDateTime,
					e.wGlobalPointFxRateToLocal, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr,
					e.wTableType, e.wCurrCodeLocal, e.wFxRateCurrToLocal, e.wFxRateDivideCurrToLocal,
					e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, e.wCommissionHKD, e.wCommissionCutoffHKD
				from dbo.eSettleTranInstantDtl e
					inner join #sLocCompList lc on lc.wCompNo = e.wCompNo
					Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn				
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where (@pSettleTranNo='' or e.wSettleTranNo =@pSettleTranNo)
					And (@pAgentCodeIn ='' or e.wAgentCodeIn = @pAgentCodeIn) 
					And e.wSettleLineGrp = @pLineGrp
					And e.wTranType ='H'
					And (@pShowType = 'D')
			Union all
			Select e.wCompNo, e.wYearMth, 0 as wSettleCompNo, e.wAgentCodeIn, m.wAgentCode, m.wCName, 0 as wDnAgentCodeIn, null , null ,
					e.wCurrCode, 
					e.wC_Roll, e.wC_Comm, e.wC_Drink, 
					e.wS_Roll, e.wS_Comm, e.wS_Drink, 
					e.wI_Roll, e.wI_Comm, e.wI_Drink, 
					e.wCI_Roll, e.wCI_Comm, e.wCI_Drink, 
					e.wMI_Roll, e.wMI_Comm, e.wMI_Drink, 
					e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, 
					e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
					e.wDrinkToCash, e.wExpRemain, e.wCommission, e.wCommissionCutoff, 'H' as wTranType, e.wCurDateTime,
					e.wGlobalPointFxRateToLocal, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr,
					'' as wTableType, '' as wCurrCodeLocal, 0 as wFxRateCurrToLocal, 0 as wFxRateDivideCurrToLocal,
					0 as wFxRateCurrToHKD, 0 as wFxRateDivideCurrToHKD, e.wCommissionHKD, e.wCommissionCutoffHKD
				from dbo.eSettleTranInstant e
					inner join #sLocCompList lc on lc.wCompNo = e.wCompNo
					Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where (@pSettleTranNo='' or e.wSettleTranNo =@pSettleTranNo)
					And (@pShowType = 'H')
		-----------------------------------------------
		Select @sDeductExpOpt =wDeductExpOpt from dbo.eSettleTranInstant where wSettleTranNo =@pSettleTranNo

		-------------------------------------------------------------------
		-- Show B/F Expense, Expense, Expense Remain to First CompNo 
		----
		Select Top 1 @sFirstCompNo_Share=e.wCompNo 
			from dbo.mCompany c			
				inner Join #sInstantResult e on c.wCompNo = e.wCompNo
			Where c.wDrinkGrp =0 and e.wTranType ='D'
				And ((@sIsOversea = 'N' And (e.wC_Roll<>0 or e.wMI_Roll<>0)) or (@sIsOversea = 'Y'))
			Order by c.wSortSeq
		----
		If isnull(@sFirstCompNo_Share,0)=0 Begin
			Select Top 1 @sFirstCompNo_Share=e.wCompNo 
				from dbo.mCompany c	
					inner Join #sInstantResult e on c.wCompNo = e.wCompNo
				where c.wDrinkGrp =0 And (e.wCurTotExp <>0 or e.wCurTotExp_Card <>0) And e.wTranType ='D'
						And ((@sIsOversea = 'N' And e.wC_Roll=0 AND e.wMI_Roll=0 ) or (@sIsOversea = 'Y'))
				order by c.wSortSeq 				
		End			
		----
		set @sFirstCompNo_Share=isnull(@sFirstCompNo_Share,0)

		If isnull(@sFirstCompNo_Share,0)>0 Begin
			Update e
				Set e.wBFDrink=d.wBFDrink,
					e.wCurTotExp =d.wCurTotExp,
					e.wCurTotExp_Card=d.wCurTotExp_Card,
					e.wDrinkRemain =d.wDrinkRemain,
					e.wExpRemain =d.wExpRemain
			From #sInstantResult e
			Left join (Select @sFirstCompNo_Share as wCompNo, sum(wBFDrink) as wBFDrink,
						sum(wCurTotExp) as wCurTotExp,
						sum(wCurTotExp_Card) as wCurTotExp_Card,
						sum(wDrinkRemain) as wDrinkRemain,
						sum(wExpRemain) as wExpRemain
						from #sInstantResult s
						left join mCompany c on s.wCompNo=c.wCompNo
						where c.wDrinkGrp =0 and s.wTranType ='D')  d on e.wCompNo =d.wCompNo 
			Where e.wCompNo =@sFirstCompNo_Share and e.wTranType ='D'
		End
		--------------------
		set @sFirstCompNo_NonShare=0 
		Select Top 1 @sFirstCompNo_NonShare =e.wCompNo 
			From #sInstantResult e 			
				left Join mCompany c on c.wCompNo = e.wCompNo
			where c.wDrinkGrp =1 And e.wTranType='D'
					And ((@sIsOversea = 'N' And (e.wC_Roll<>0 or e.wMI_Roll<>0)) or (@sIsOversea = 'Y'))
			order by c.wSortSeq  
		----
		set @sFirstCompNo_NonShare=isnull(@sFirstCompNo_NonShare,0)

		if isnull(@sFirstCompNo_NonShare,0)=0 begin
			Select Top 1 @sFirstCompNo_NonShare =e.wCompNo 
				from dbo.mCompany c			
					inner Join #sInstantResult e on c.wCompNo = e.wCompNo
				where c.wDrinkGrp =1 And (e.wCurTotExp <>0 or e.wCurTotExp_Card <>0) And e.wTranType ='D'
						And ((@sIsOversea = 'N' And e.wC_Roll=0 AND e.wMI_Roll=0) or (@sIsOversea = 'Y'))
				order by c.wSortSeq			
		end
		set @sFirstCompNo_NonShare=isnull(@sFirstCompNo_NonShare,0)
		----			
		if isnull(@sFirstCompNo_NonShare,0)>0 begin
			Update e
				Set	e.wBFDrink=d.wBFDrink,
					e.wCurTotExp =d.wCurTotExp,
					e.wCurTotExp_Card=d.wCurTotExp_Card,
					e.wDrinkRemain =d.wDrinkRemain,
					e.wExpRemain =d.wExpRemain
			From #sInstantResult e
			Left join (Select @sFirstCompNo_NonShare as wCompNo, sum(wBFDrink) as wBFDrink,
							sum(wCurTotExp) as wCurTotExp,
							sum(wCurTotExp_Card) as wCurTotExp_Card,
							sum(wDrinkRemain) as wDrinkRemain,
							sum(wExpRemain) as wExpRemain
							from #sInstantResult s
							left join mCompany c on s.wCompNo=c.wCompNo
							where c.wDrinkGrp =1 and wTranType ='D') d on e.wCompNo =d.wCompNo 
			Where e.wCompNo =@sFirstCompNo_NonShare and e.wTranType ='D'
		end

		Update #sInstantResult
			SET	wBFDrink=0,
				wCurTotExp =0,
				wCurTotExp_Card=0,
				wDrinkRemain =0,
				wExpRemain =0
		where wCompNo Not in (isnull(@sFirstCompNo_Share,0), isnull(@sFirstCompNo_NonShare,0)) and wTranType ='D'

		----------------------------------------------------------------------------------------
		set @sRollByCurrLst=''
			;with cteCurrLst as (
				/*
				Select (wCurrCode+': '+  dbo.FormatNumber(sum(wC_Roll)/10000, 2,1))  +N'萬' as wItems
				from  eSettleTranInstantDtl
				where wTranType='D' and wSettleTranNo =@pSettleTranNo
				group by wCurrCode
				*/
				Select 
					(wCurrCode+': '+  dbo.FormatNumber(sum(isnull(wC_Roll,0))/10000, 2,1))  +N'萬(現金)' as wItems					
				from  eSettleTranInstantDtl
				where wTranType='D' 
					and wSettleTranNo = @pSettleTranNo
					and isnull(wC_Roll, 0)<>0
				group by 
					wCurrCode 
				union
				Select 
					(wCurrCode+': '+  dbo.FormatNumber(sum(isnull(wMI_Roll,0))/10000, 2,1))  +N'萬(月息)' as wItems					
				from  eSettleTranInstantDtl
				where wTranType='D' 
					and wSettleTranNo = @pSettleTranNo
					and isnull(wMI_Roll,0)<>0
				group by 
					wCurrCode 
				 
			)
		Select @sRollByCurrLst =COALESCE(@sRollByCurrLst+ char(13), '')+wItems from cteCurrLst
		
		Update #sInstantResult
				set wRollDtl_Display =@sRollByCurrLst

		-- Commission List by currency
		set @sCommByCurrLst=''
			;with cteCurrLst as (
				Select (wCurrCode+': '+  dbo.FormatNumber(wCommCutOff,0,0)) as wItems
				from  eSettleTranInstantDtlSum
				where wTranType='H' and wSettleTranNo =@pSettleTranNo				
			)
		Select @sCommByCurrLst =COALESCE(@sCommByCurrLst+ char(13), '')+wItems from cteCurrLst
		set @sCommByCurrLst=(case when left(@sCommByCurrLst,1)=char(13) then right(@sCommByCurrLst, len(@sCommByCurrLst)-1) else @sCommByCurrLst end)
		Update #sInstantResult
				set wCommDtl_Display =@sCommByCurrLst

		--------------------------------------------------------------------------------------------------		
		-- Return Result
		IF (@pShowType = 'D')
		BEGIN
			-- Delete Unless Record
			Delete e 
				From #sInstantResult e
					Left Join mCompany c on c.wCompNo = e.wCompNo
				Where isnull(c.wStatus,'') !='A' Or e.wTranType !='D' 
						Or ((@sIsOversea = 'N' And e.wC_Roll = 0 and e.wMI_Roll=0) And e.wBFDrink=0 And e.wCurTotExp=0 And e.wCurTotExp_Card=0 And e.wExpRemain=0)
			------
			Update e SET
				wCompNoMain = @sCompNoMain, wConfirm = 0, wCompCName = c.wCName, w_TotalRoll=(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll),
				wCurTotDrinkRemain_Share = 0, wCurTotDrinkRemain_NonShare = 0, wTranType = 'H', wCommRate = 0, wDrinkRate = 0,
				wInstCardCodeIn ='', wInstCardCode ='', wInstCardCName ='', wExpCard1CodeIn ='', wExpCard1Code ='', wExpCard1CName ='',
				wExpCard2CodeIn ='', wExpCard2Code ='', wExpCard2CName ='', wBFExpCardCodeIn ='', wBFExpCardCode ='', wBFExpCardCName ='',
				wRtnStatus ='', wRtnSettleTran= '',	wDrinkGrp =0, wSettleLevel =0,
				wDeductExpOpt = @sDeductExpOpt, wMinRolling =@sMinRolling, wLastCompShiftYearMth =@sLastCompShiftYearMth,
				wGlobalPointFxRateToLocal=@pGlobalPointFxRate,
				wSortSeq = c.wSortSeq
			From #sInstantResult e
				Inner Join mCompany c on c.wCompNo = e.wCompNo			
		END
		ELSE
		BEGIN
			Update e SET
				wCompNoMain = @sCompNoMain, wConfirm = 0, wCompCName = c.wCName, wCompNo=c.wCompNo, w_TotalRoll=(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll),
				wCurTotDrinkRemain_Share = 0, wCurTotDrinkRemain_NonShare = 0, wTranType = isnull(e.wTranType, @pShowType), wCommRate = 0, wDrinkRate = 0,
				wInstCardCodeIn ='', wInstCardCode ='', wInstCardCName ='', wExpCard1CodeIn ='', wExpCard1Code ='', wExpCard1CName ='',
				wExpCard2CodeIn ='', wExpCard2Code ='', wExpCard2CName ='', wBFExpCardCodeIn ='', wBFExpCardCode ='', wBFExpCardCName ='',
				wRtnStatus ='', wRtnSettleTran= '',	wDrinkGrp =0, wSettleLevel =0,
				wDeductExpOpt = @sDeductExpOpt, wMinRolling =@sMinRolling, wLastCompShiftYearMth =@sLastCompShiftYearMth,
				wGlobalPointFxRateToLocal=@pGlobalPointFxRate,
				wSortSeq = c.wSortSeq
			From #sInstantResult e
				Left Join mCompany c on c.wCompNo = e.wCompNoMain			
		END
		-------------------------------------		
		goto ResultHandle
	end

	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode X -Cancel Instant Transaction
	****************************************************/
	ELSE IF @pMode ='X'		--- Cancel Instant Transaction
	BEGIN
		Declare @sVoidSettleDate datetime, @sVoidSettleTranNo nvarchar(20), @sVoidSettleSeqNo as nvarchar(6)
		Declare @sVoidCageCodeIn varchar(14)
		Declare @sVoidRecCount int, @sVoidRID bigint
		Declare @sVoidStartRID bigint, @sVoidYearMthDay nvarchar(8)
		Declare @sVoidCurDateTime datetime2
		Declare @sVoidToAgentCodeIn varchar(14), @sVoidToAgentCName nvarchar(30), @sVoidToAgentLineGrp nvarchar(10)
		Declare @sVoidToExpCardCodeIn varchar(14)
		Declare @sVoidToExpCard1CodeIn varchar(14), @sVoidToExpCard2CodeIn varchar(14)
		declare @sVoidToBFExpCardCodeIn varchar(14)
		declare @sVoidRollTranNo_Agent nvarchar(10), @sVoidRollTranNo_ToAgent nvarchar(10)
		declare @sVoidRollDtlRID_Agent bigint, @sVoidRollDtlRID_ToAgent bigint
		declare @sVoidAgentHistRID bigint
		declare @sCurType nvarchar(10)
		declare @sVoidToDiffCardCodeIn varchar(14)
		declare @sVoidRecOpenStatus int
		declare @sVoidYearMth nvarchar(6), @sVoidYearMthOrg varchar(6), @sVoidCompNoOrg int
		declare @sVoidToBPlayAgentCodeIn varchar(14), @sVoidToBPlayAgentCName nvarchar(30), @sVoidToBPlayAgentLineGrp varchar(10), @sVoidToBPlayChipTranRid bigint

		if isnull((select count(*) from dbo.eSettleTranInstant where wType='VOID' and wSettleTranNo =@pSettleTranNo),0)>0 
		begin
			set @sRtnStatus='FAIL'
			goto VoidErrorHandle
		end

		---
		SET @sVoidCurDateTime =SYSDATETIME()
		set @sVoidSettleDate = @pDate 
		Select @sVoidCageCodeIn = wCageCodeIn from dbo.mCage Where wCompNo= @sCompNoMain;
		SET @sVoidYearMthDay =convert(nvarchar(8), @pDate,112)		
		Select Top 1 @sVoidYearMth=substring(wPeriodCodeIn,4,6) from dbo.mSettlePeriod where wCompNo=@sCompNoMain And @pDate between wStartDate and wEndDate 
		---
		EXEC spaGetInstantRefer @sCompNoMain, @rtn = @sVoidSettleSeqNo output;
		Set @sVoidSettleTranNo = CAST(@sCompNoMain as varchar(2)) + '_' +@sVoidYearMthDay + '_' + @sVoidSettleSeqNo; 
		--------------------------------------------------------------------------
		Select	@sVoidCompNoOrg=wCompNo,
				@sVoidYearMthOrg=wYearMth,
				@sVoidToAgentCodein=wToAgentCodeIn, 
				@sVoidToExpCardCodeIn=wToExpCardCodeIn ,
				@sVoidToExpCard1CodeIn=wToExpCard1CodeIn,
				@sVoidToExpCard2CodeIn=wToExpCard2CodeIn, 
				@sVoidToBFExpCardCodeIn =wToBFExpCardCodeIn,
				@sVoidToDiffCardCodeIn  =wToDiffCardCodeIn,
				@sCurType =wType, @sVoidAgentHistRID= wReferRID,
				@sVoidToBPlayAgentCodein=wToBPlayAgentCodeIn,
				@sVoidToBPlayChipTranRid =wBPlayChipTranRid
			from dbo.eSettleTranInstant 
			Where wSettleTranNo =@pSettleTranNo  
		--------------------------------------------------------------------------
		-- Back Day with Instant  YearMth's Period
		if @sVoidYearMth<>@sVoidYearMthOrg
		begin
			set @sVoidYearMth=@sVoidYearMthOrg
			Select Top 1 @pDate=wEndDate from dbo.mSettlePeriod where wPeriod='00' and wCompNo=@sVoidCompNoOrg And wYear+wMonth=@sVoidYearMth
			set @pShift='3'
			set @sVoidSettleDate = @pDate
		end
		if @sCurType<>'NORMAL'
		begin
			set @sRtnStatus='FAIL'
			goto VoidErrorHandle
		end
		
		--------------------------------------------------------------------------
		BEGIN TRY
			BEGIN TRAN VoidInstantTran
			/* Delete And Void Below Item:
				eSettleTranInstant Set to VOID Type
				IOU Penalty and Settle (Delete Action)
				BF Tran and Settle (Delete Action)
				Rolling Tran Detail (Void Action)
				Expense Trans.===> eExpTran (Void Action) + Void Expense Sync to CRM
				存卡 Trans ===> eChipTran (Void Action)  (Void 即出佣金, 找前消費, 消費, 即差咭)
			*/

			------------------------------------------------
			-- *** 即出Tran Record, eSettleTranInstant Set to VOID Type *** 
			Update eSettleTranInstant set 
						wType='VOID', 
						wRefSettleTranNo =@sVoidSettleTranNo,
						wVoidCompNo= @sCompNoMain,
						wVoidDate= @sVoidSettleDate,
						wVoidShift=@pShift,
						wVoidDateTime =@sVoidCurDateTime,
						wVoidUpdBy =@pUpdby,
						wVoidUpdDt =@sVoidCurDateTime,
						wRemarkCancel = @pRemark
				Where wSettleTranNo =@pSettleTranNo 
		
			if isnull((select count(*) from dbo.eSettleTranInstant where wType='VOID' 
						and wSettleTranNo =@pSettleTranNo 
						and wRefSettleTranNo=@sVoidSettleTranNo),0)=0 begin
				set @sRtnStatus='The Transaction has void before!'
				raiserror(@sRtnStatus, 11,1)
			end

			------------------------------------------------
			-- *** IOU Penalty and Settle (Delete Action) *** 
			delete from dbo.eIOUPenalty where wSettleInstantTranNo =@pSettleTranNo 
			delete from dbo.eIOUPenaltySettle where wSettleInstantTranNo =@pSettleTranNo 

			------------------------------------------------			-- *** BF Tran and Settle (Delete Action) *** 		
				--- Update Header base on wSettleRID
			Update e Set wTotSetAmt = wTotSetAmt - b.wAmount , wLastSettleDate =null,
							wStatus = (CASE WHEN wTotSetAmt - b.wAmount  = wInAmt THEN 'C' ELSE 'O' END)
				from dbo.eBFTran e Left Join eBFTranSettle  b on b.wBFRID= e.RowID 
				Where b.wSettleInstantTranNo =@pSettleTranNo 

			delete from dbo.eBFTran where wSettleInstantTranNo =@pSettleTranNo 
			delete from dbo.eBFTranSettle where wSettleInstantTranNo =@pSettleTranNo
				 
			------------------------------------------------
			-- *** Agent History Remark (Delete Action) *** 
				--if (@sVoidAgentHistRID is not null)
				--	delete from dbo.mAgentRemarkHis where Rowid =@sVoidAgentHistRID 
		
			------------------------------------------------
			-- *** Rolling Tran Detail (Void Action) *** 
			Select @sVoidToAgentLineGrp=wLineGrp, @sVoidToAgentCName =wCName 
				From dbo.mAgent with (nolock) where wAgentCodeIn=@sVoidToAgentCodein and wType ='AGENT'

			Select @sVoidToBPlayAgentLineGrp=wLineGrp, @sVoidToBPlayAgentCName =wCName 
				From dbo.mAgent with (nolock) where wAgentCodeIn=@sVoidToBPlayAgentCodein and wType ='AGENT'

--			Delete from #sRollTranOpenStatusList  -- Clear the Table		
			-- Get All 即出 Rolling Detail which is related to @pSettleTranNo

			/*
			Insert into #sRollTranOpenStatusList 
					(wCompNo, wAgentCodeIn, wTranNo, wRollingSettle, wRolling, wType, wCurrCode, wFxRate)
				Select d.wCompNo, d.wAgentCodeIn, 
						d.wTranNo as wTranNo, d.wRolling as wRollingSettle,
						d.wRolling, 'D' as wType, d.wCurrCode, d.wFxRate  		
					From eRollTranDtl d
						Left join eRollTran h on h.wTranNo =d.wTranNo 
					Where d.wSettleInstantTranNo = @pSettleTranNo
							And h.wStatus ='O'
				Union all
				Select d.wCompNo, d.wAgentCodeIn, 
						''  as wTranNo, sum(d.wRolling) as wRollingSettle,
						sum(d.wRolling) as wRolling, 'D' as wType,  max(d.wCurrCode), max(d.wFxRate)
					From eRollTranDtl d
						Left join eRollTran h on h.wTranNo =d.wTranNo 
					Where d.wSettleInstantTranNo = @pSettleTranNo  
							And h.wStatus <>'O'
					Group by d.wCompNo, d.wAgentCodeIn

			-- (做了即出後便離場, 然後又再入場), Find 在場 RollTranNo (exclude 即出左果D RollTranNo) base on CompNo & AgentCodeIn
			Update e set e.wTranNo =isnull((Select Top 1 wTranNo 
											from eRollTran h 
											where h.wCompNo =e.wCompNo 
												and h.wAgentCodeIn =e.wAgentCodeIn 
												and h.wStatus ='O' 
												and h.wTranNo not in (Select wTranNo 
																		From #sRollTranOpenStatusList 
																		where wCompNo=h.wCompNo 
																				and wAgentCodeIn =h.wAgentCodeIn 
																				and wTranNo <>'')
									),'')
				From #sRollTranOpenStatusList e where e.wTranNo=''
			
			--- Create Void Rolling Detail of 即出 
			/*
				1. Get Roll Record which relate to 即出 AgentCodeIn 
				2. Get Roll Record which insert to ToAgentCodeIn (即出卡) when 即出
			*/
			delete from #sRollTranDtl
			insert into #sRollTranDtl 
					(wCompNo, wCageCodeIn, wTranNo, wCardCode, wRolling, wRemark, wSetType, 
					 wPeriodCodeIn, wAgentCodeIn, wCName, wLineGrp, wCageCName, wCurrCode, wFxRate)			
				Select	wCompNo, cast(wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn, wTranNo, '' as wCardCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						CAST(wCompNo as nvarchar(2)) +'_' + left(@sVoidYearMthDay,6) + '_00' as wPeriodCodeIn,
						wAgentCodeIn, @sAgentCName as wCName, @sLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as nvarchar(2))+ '00000001') as wCageName,
						wCurrCode, wFxRate
					From #sRollTranOpenStatusList 
					Where wRollingSettle<0 and wAgentCodein=@pAgentCodeIn 
				Union all
				Select	wCompNo, cast(wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn, wTranNo, '' as wCardCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						CAST(wCompNo as nvarchar(2)) +'_' + left(@sVoidYearMthDay,6) + '_00' as wPeriodCodeIn,
						wAgentCodeIn, @sVoidToAgentCName as wCName, @sVoidToAgentLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as nvarchar(2))+ '00000001') as wCageName,
						wCurrCode, wFxRate 
					From #sRollTranOpenStatusList 
					Where wRollingSettle >0 and wAgentCodein=@sVoidToAgentCodein 		
			---
			Update t Set t.wCardCode =e.wCardCode 
				From #sRollTranDtl t
					inner join eRollTran e on e.wTranNo =t.wTranNo 
				Where t.wTranNo <>''

		*/
			-- Get All 即出 Rolling Detail which is related to @pSettleTranNo
			Delete from #sRollTranOpenStatusList  -- Clear the Table		
			delete from #sRollTranDtl
			--
		
			
			Insert into #sRollTranOpenStatusList 
					(wCompNo, wAgentCodeIn, wTranNo, wRollingSettle, wRolling, wType, wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
					 wRollTranDtlRID)
				Select d.wCompNo, d.wAgentCodeIn, 
						d.wTranNo as wTranNo, d.wRolling as wRollingSettle,
						d.wRolling, 'D' as wType, h.wTableType, h.wChipCode, h.wCurrCode, h.wCardCode, d.wFxRate, h.wShowType, h.wPlayType, d.wIsMthInterestRoll, d.wIsLocalCapital, h.wRefNoBPlay,
						d.RowID 		
					From dbo.eRollTranDtl d
						Left join eRollTran h on h.wTranNo =d.wTranNo 
					Where d.wSettleInstantTranNo = @pSettleTranNo
			
			;with cteRollRatio as (
				Select 
					wReferRID, 
					sum((case when rr.wRollTypeCode='C' then wRollRatio else 0 end)) as wRoll_C,
					sum((case when rr.wRollTypeCode='MI' then wRollRatio else 0 end)) as wRoll_MI
				from 
					dbo.eRollTranDtlRatio rr
				where 
					wReferRID in (Select wRollTranDtlRID from #sRollTranOpenStatusList)
					and rr.wRollTypeCode in ('C', 'MI')
				group by
					wReferRID, rr.wRollTypeCode
			)
			update e set 
				wRoll_C=rr.wRoll_C,
				wRoll_MI=rr.wRoll_MI
			from 
				#sRollTranOpenStatusList e
			inner join 
				cteRollRatio rr on rr.wReferRID=e.wRollTranDtlRID
	

			-- 因即出時已獨了每轉的一個RollTypeCode
			update e set
				wRollTypeCode =(case when wRoll_C<>0 then 'C' else 'MI' end)
			from 
				#sRollTranOpenStatusList e
			

			insert into #sRollTranDtl 
					(wCompNo, wCageCodeIn, wTranNo, wRollTypeCode, wRolling, wRemark, wSetType, 
					 wPeriodCodeIn, wAgentCodeIn, wCName, wLineGrp, wCageCName, wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay)			
				Select	wCompNo, cast(wCompNo as varchar(2))+ '00000001' as wCageCodeIn, wTranNo,			
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						CAST(wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00' as wPeriodCodeIn,
						wAgentCodeIn, @sAgentCName as wCName, @sLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay
					From #sRollTranOpenStatusList 
					Where wRollingSettle<>0 and wAgentCodein=@pAgentCodeIn and isnull(wShowType,'')=''
				Union all -- A Play Rolling
				Select	wCompNo, cast(wCompNo as varchar(2))+ '00000001' as wCageCodeIn, wTranNo, 
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						CAST(wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00' as wPeriodCodeIn,
						wAgentCodeIn, @sVoidToAgentCName as wCName, @sVoidToAgentLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay   
					From #sRollTranOpenStatusList 
					Where wRollingSettle <>0 and wAgentCodein=@sVoidToAgentCodein and isnull(wShowType,'')=''
				Union all   -- B Play Rolling
				Select	wCompNo, cast(wCompNo as varchar(2))+ '00000001' as wCageCodeIn, wTranNo,
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						CAST(wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00' as wPeriodCodeIn,
						wAgentCodeIn, @sAgentCName as wCName, @sLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay   
					From #sRollTranOpenStatusList 
					Where wRollingSettle<>0 and wAgentCodein=@pAgentCodeIn and isnull(wShowType,'')='B'
				Union all  -- B Play Rolling
				Select	wCompNo, cast(wCompNo as varchar(2))+ '00000001' as wCageCodeIn, wTranNo, 
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						CAST(wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00' as wPeriodCodeIn,
						wAgentCodeIn, @sVoidToBPlayAgentCName as wCName, @sVoidToBPlayAgentLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay  
					From #sRollTranOpenStatusList 
					Where wRollingSettle <>0 
							--and wAgentCodein=@sVoidToBPlayAgentCodein 
							and wAgentCodein=@sVoidToAgentCodein
							and isnull(wShowType,'')='B'	
				Union all   -- BX Play Rolling
				Select	wCompNo, cast(wCompNo as varchar(2))+ '00000001' as wCageCodeIn, wTranNo,
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						CAST(wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00' as wPeriodCodeIn,
						wAgentCodeIn, @sAgentCName as wCName, @sLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay 
					From #sRollTranOpenStatusList 
					Where wRollingSettle<>0 and wAgentCodein=@pAgentCodeIn and isnull(wShowType,'')='BX'
				Union all  -- BX Play Rolling
				Select	wCompNo, cast(wCompNo as varchar(2))+ '00000001' as wCageCodeIn, wTranNo, 
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						CAST(wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00' as wPeriodCodeIn,
						wAgentCodeIn, @sVoidToBPlayAgentCName as wCName, @sVoidToBPlayAgentLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay   
					From #sRollTranOpenStatusList 
					Where wRollingSettle <>0 
						--and wAgentCodein=@sVoidToBPlayAgentCodein 
						and wAgentCodein=@sVoidToAgentCodein
						and isnull(wShowType,'')='BX'						
			
			-- Update 除了 B/BX 用番原本條Detail TranNo, 其他可自動新/用原本條TranNo
			update r set 
				r.wTranNo =''
			from 
				#sRollTranDtl r 
			where 
				r.wAgentCodein=@sVoidToAgentCodein
				or (r.wAgentCodein=@pAgentCodeIn and isnull(r.wShowType,'')='')

			-- 2016-08-10 因IsLocalCapital Y/N 不可共存在同一Set eRollTranDtl by wTranNo, 故此要分開Header and Detail
			-- 加個KeyNo 去處理何時Set eRollTran.wStatus 'C' or 'O'
			update e 
				set e.wRemark='[[['+cast(e.wKeyNo as varchar)+']]]' +e.wRemark
			from 
				#sRollTranDtl e
			where 
				isnull(e.wShowType,'')='' 
				and isnull(e.wTranNo,'') =''

			-- 如果, 有Roling 未離場Status='O', 先處理相對同類先
			;with cteOpenRoll as (
				Select 
					d.wAgentCodeIn, d.wCompNo, h.wCardCode, h.wChipCode, d.wCurrCode, isnull(h.wPlayType,'') as wPlayType, max(d.wIsLocalCapital) as wIsLocalCapital
				from	
					dbo.eRollTran h 
				inner join 
					dbo.eRollTranDtl d on d.wTranNo =h.wTranNo
				where 
					h.wStatus='O' and isnull(h.wShowType ,'')=''
					and d.wAgentCodeIn in (Select wAgentCodeIn from #sRollTranDtl)
					and d.wYear +d.wMonth =@sVoidYearMth
				group by
					d.wAgentCodeIn, d.wCompNo, h.wCardCode, h.wChipCode, d.wCurrCode, isnull(h.wPlayType,'')
			)		
			update s
				set s.wSortKey =0 
			from 
				#sRollTranDtl s
			inner join 
				cteOpenRoll r on r.wAgentCodeIn=s.wAgentCodeIn 
								and r.wCompNo=s.wCompNo and  r.wCardCode =s.wCardCode 
								and r.wChipCode=s.wChipCode and r.wCurrCode=s.wCurrCode
								and r.wPlayType=isnull(s.wPlayType,'') and r.wIsLocalCapital=s.wIsLocalCapital
		

			--update r  set r.wChipCode=m.wCurrCode
			--from #sRollTranDtl r
			--inner join mCompany m on m.wCompNo=r.wCompNo 
			---
			
			-- Pass Guid into RollInsertXML
			;with cteRoll as (
				select *, 
					row_number() over (order by wCompNo) as wRowNo
				from #sRollTranDtl
			)
			update r set r.wGuidDateTime =dateadd(ms, r.wRowNo, @sRollXMLDateTime)
			from cteRoll r
			
			-- Set Guid Format
			update 
				r set r.wGUID=FORMAT(DATEADD(HOUR, 8, wGuidDateTime), 'yyyyMMddHHmmssfff') + '_' + cast(@sCompNoMain as varchar(2))+'00_INS'
			from 
				#sRollTranDtl r

						
			Update #sRollTranDtl set wXML =	N'<DataSet><Record'+
											' RowID="0"'+
											' wCompNo='+ dbo.fnDq (wCompNo)+
											' wCageCodeIn='+dbo.fnDq (wCageCodeIn)+
										--	' wTranNo=""'+
											' wTranNo='+ dbo.fnDq(wTranNo)+
											' wSeqNo="1"'+
											' wDate='+dbo.fnDq(convert(nvarchar(10), @sVoidSettleDate, 121))+
											' wShift='+dbo.fnDq(@pShift)+
											' wRollDateTime='+dbo.fnDq(convert(nvarchar(10), @sVoidCurDateTime, 121))+
											' wCashType="N"' +
											' wChipCode='+dbo.fnDq(wChipCode)+
											' wRolling='+dbo.fnDq(wRolling)+
											' wDailyBal="0"'+
											' wMthBal="0"'+
											' wRemark='+ dbo.fnDq(wRemark)+
											' wSetType='+ dbo.fnDq(wSetType)+
											' wUpdBy='+dbo.fnDq(@pUpdBy)+
											' wUpdDt='+dbo.fnDq(convert(nvarchar(10), @sVoidCurDateTime, 121))+ 
											' wPrtPage="1"'+ 
											' wPrtRow="1"'+ 											
											' wPeriodCodeIn='+dbo.fnDq(wPeriodCodeIn)+
											' wTableType='+ dbo.fnDq(wTableType)+ 
											' wCurrCode='+dbo.fnDq(wCurrCode)+
											' wCardCode='+ dbo.fnDq(wCardCode)+ 
											' wFxRate='+dbo.fnDq(wFxRate)+
											' wCounter="1"'+
											' wAgentStaffName=""' + 
											' wAgentCodeIn='+ dbo.fnDq(wAgentCodeIn)+
											' wCName='+dbo.fnDq(wCName)+ 
											' wLineGrp='+dbo.fnDq(wLineGrp)+ 
											' wCageCName='+dbo.fnDq(wCageCName)+ 
											' wCashAmt='+dbo.fnDq((case when wRollTypeCode='C' then wRolling else 0 end))+
											' wCapitalAmt="0"'+
											' wIOUAmt="0"'+ 
											' wCIOUAmt="0"'+ 
											' wOperateRefNo=""'+
											' wSettleInstantTranNo='+ dbo.fnDq(@sVoidSettleTranNo)+ 
											' wRefNoBPlay='+ dbo.fnDq(wShowType)+ 
											' wPlayType='+ dbo.fnDq(wPlayType)+
											' wIsMthInterestRoll='+ dbo.fnDq(wIsMthInterestRoll)+
											' wIsLocalCapital='+ dbo.fnDq(wIsLocalCapital)+
											' wMIOUAmt='+dbo.fnDq((case when wRollTypeCode='MI' then wRolling else 0 end))+
											' wMIORatioAmt ="0"'+
											' wMIORatio ="0"'+
											' wRollSource ="" '+
											' wGuid='+ dbo.fnDq(wGuid)+											
											'/></DataSet>'
			
			declare @sVoidKeyNo int
			declare @sVoidCurrIsLocalCapital varchar(1)
			declare @sVoidIsLocalCapital varchar(1)
			declare @sVoidNewRollTranNo varchar(14)
			declare @sVoidNewRollRowID bigint
			declare @sVoidTmpKey varchar(50)
			declare @sVoidAgentCodeIn varchar(14)

			set @sVoidCurrIsLocalCapital=''

			-- Loop for inserting eRollTranDtl 
			DECLARE cuTran CURSOR local static read_only		
			FOR 
				SELECT 
					wAgentCodeIn, wXML, wKeyNo, wIsLocalCapital
				FROM 
					#sRollTranDtl
				ORDER BY 
					wAgentCodeIn, wCompNo, wCardCode, wChipCode, wCurrCode, wPlayType, wIsLocalCapital
				--order by wAgentCodeIn, wCompNo	
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @sVoidAgentCodeIn, @cuXML, @sVoidKeyNo, @sVoidIsLocalCapital
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				if @sVoidCurrIsLocalCapital=''
				begin
					set @sVoidCurrIsLocalCapital= @sVoidIsLocalCapital
				end
				-- Force to close
				else if @sVoidCurrIsLocalCapital<>@sVoidIsLocalCapital and isnull(@sVoidNewRollTranNo,'')<>''
				begin
					set @sVoidCurrIsLocalCapital=@sVoidIsLocalCapital				
					update e 
						set e.wStatus='C',
							e.wOutDateTime=SYSDATETIME()
					from 
						dbo.eRollTran e
					where						
						e.wTranNo=@sVoidNewRollTranNo
				end

				set @sRollDtlRtnCode=NULL
				set @sRollDtlErrMsg=NULL		
				set @sRollDtlXML=convert(xml, @cuXML)
				--PRINT @cuXML;
				--insert into @sTmpTable (RowID)		
				exec spa.eRollTranRecordInsertXML '', @sRollDtlRtnCode output, @sRollDtlErrMsg output, 'N',  @sCompNoMain, @sRollDtlXML 		
				if @sRollDtlErrMsg<>'OK' begin 
					--ROLLBACK TRAN
					set @sRtnStatus='Fail in Insert eRollTranDtl (Void):'+ @sRollDtlErrMsg
					raiserror(@sRtnStatus, 11,1)
					--goto ErrorHandle 
				end
				
				set @sVoidTmpKey = '[[['+cast(@sVoidKeyNo as varchar)+']]]'

				-- Get the New RowID
				;with cteTran as (
					Select 
						RowID, wTranNo, wRemark					
					from 
						dbo.eRollTranDtl with (nolock)
					where 
						wAgentCodeIn=@sVoidAgentCodeIn
						and wSettleInstantTranNo=@sVoidSettleTranNo					  
				)
				Select 
					@sVoidNewRollRowID=RowID,
					@sVoidNewRollTranNo=wTranNo
				from 
					cteTran
				where 
					wRemark like '%'+ @sVoidTmpKey +'%'					   
				

				-- Update back to Org of Remark
				update e 
					set e.wRemark =replace(e.wRemark, @sVoidTmpKey, '')						
				from 
					dbo.eRollTranDtl e
				where
					e.wSettleInstantTranNo=@sVoidSettleTranNo
					and e.RowID=@sVoidNewRollRowID				
								
				FETCH NEXT FROM cuTran INTO  @sVoidAgentCodeIn, @cuXML, @sVoidKeyNo, @sVoidIsLocalCapital
			END
			CLOSE cuTran
			DEALLOCATE cuTran

			--------------------------------------------------------------------------------
			-- Force Leave (Instant Card Only)
			/* remark at 20151126 - want to leave by user 
			;with cteRollDtlTranNo as(
				Select wTranNo from eRollTranDtl 
					where wSettleInstantTranNo=@sVoidSettleTranNo and wAgentCodeIn=@sVoidToAgentCodein
				group by wTranNo
			)
			update h set h.wStatus='C',
						 h.wOutDateTime=SYSDATETIME()
			from eRollTran h
			inner join eRollTranDtl d on h.wTranNo=d.wTranNo 
			where d.wSettleInstantTranNo=@sVoidSettleTranNo 
					and d.wAgentCodeIn=@sVoidToAgentCodein and h.wStatus='O'
					and d.wTranNo not in (Select wTranNo from eRollTranDtl 
											where wSettleInstantTranNo!=@sVoidSettleTranNo
													and wTranNo in (Select wTranNo from cteRollDtlTranNo)
										  )
			*/

			------------------------------------------------
			-- *** Expense Trans.===> eExpTran (Void Action) *** 
			Select @sVoidRecCount = count(*)+1 from dbo.eExpTran where wSettleInstantTranNo =@pSettleTranNo 				
			EXEC spaGetRowID @sCompNoMain, 'eExpTran', @sVoidRecCount, @rtn = @sVoidRID output;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)

			Insert into eExpTran(
					RowID, wCompNo,wCageCodeIn,wTranNo, wDate,	wCurDateTime,	wShift,
					wAgentCodeIn, wCardCodeIn,	wCustName,	wShopName,
					wExpTypeCode, wExpTargetCode,	wExpCode,	wExpSubCode1,	wCurCode,
					wRoomNo, wRoomCfmCode,	wRoomBookDt,	wRoomCheckInDt,	wRoomDeptDt,	wNight,	wUnit,
					wPrice,	wRoomExpAmt, wAmount, wExpLocation,	wVoucherNo,	wVoucherDt,	wRemark,
					wPeriodCodeIn,	wExpType, wExpGroup, wDeductType,	wPrtPage,	wPrtRow,	wTotSetAmt,	wUpdBy,	wUpdDt,
					wRefRid, wReferId,	wExpSite, wReferUpdBy,	wSettleInstantTranNo, wEliteCodeIn, wIsAdj,wExpCategory)
				select @sVoidStartRID +(ROW_NUMBER() OVER (Order by RowID)), wCompNo, wCageCodeIn, wTranNo, 
					@sVoidSettleDate as wDate,	@sVoidCurDateTime as wCurDateTime,	@pShift as wShift,
					wAgentCodeIn, wCardCodeIn,	wCustName,	wShopName,
					wExpTypeCode, wExpTargetCode,	wExpCode,	wExpSubCode1,	wCurCode,
					wRoomNo, wRoomCfmCode,	wRoomBookDt,	wRoomCheckInDt,	wRoomDeptDt,	wNight,	wUnit,
					wPrice*-1, wRoomExpAmt, wAmount*-1, wExpLocation,	wVoucherNo,	@sVoidSettleDate as wVoucherDt,	
					'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
					wPeriodCodeIn,	wExpType, wExpGroup, wDeductType,	wPrtPage,	wPrtRow, wTotSetAmt, @pUpdBy, @sVoidCurDateTime,
					wRefRid, wReferId,	wExpSite, wReferUpdBy, @sVoidSettleTranNo , wEliteCodeIn, wIsAdj,wExpCategory			
				from dbo.eExpTran 
				where wSettleInstantTranNo =@pSettleTranNo 	

			-- Sync Records with CRM System
			if @sEnableSyncCRM='Y' begin
				
				DECLARE @dSyncRefRowID BIGINT                
				DECLARE Sync_cursor CURSOR FOR
					SELECT RowID FROM dbo.eExpTran 
						WHERE wExpGroup<>'UO' AND wSettleInstantTranNo = @sVoidSettleTranNo 
						ORDER BY RowID
				OPEN Sync_cursor;
				FETCH NEXT FROM Sync_cursor INTO @dSyncRefRowID
				WHILE @@FETCH_STATUS = 0				
				BEGIN
					EXEC [spa].[SynRecToOtherParties]
						@pCompMainNo = @pCompNo,
						@pActionName = N'EXPENSE_INSTANT',
						@pSyncRefRowID = @dSyncRefRowID,
						@pSyncData = NULL,
						@pActionType = N'I',
						@pErrCode = @vSync_ErrCode OUTPUT,
						@pErrMsg = @vSync_ErrMsg OUTPUT	
				FETCH NEXT FROM Sync_cursor INTO @dSyncRefRowID
				END;
				CLOSE Sync_cursor
				DEALLOCATE Sync_cursor;	
										
				/* Move to [spa].[SynRecToOtherParties] 
					/*************************************************/
					/******* Sync to CRM API                         */
					/************************************************/				
					declare @dSyncCRMUrl nvarchar(3000)
					declare @dSyncUrl nvarchar(3000)		
					declare @dSyncRefRowID bigint
					declare @pErrCode int
					declare @pErrMsg  nvarchar(200)
					declare	@dCRMLicKey				AS varchar(40) = '',
							@dApiName				AS varchar(50) = 'CRM_API_',
							@dDataXml				AS xml,								
							@dDataStr				AS nvarchar(max) = ''				
					set @dSyncCRMUrl =null
					set @pErrCode =0
					set @pErrMsg =''				
					set @dCRMLicKey  =null
					SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
					SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
				
					IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
					BEGIN					
						SET @dSyncUrl = @dSyncCRMUrl + '/api/updateExpense'+'?key='+@dCRMLicKey	
						SET @dApiName = @dApiName + 'Expense'
						DECLARE Sync_cursor CURSOR FOR
							Select RowID from dbo.eExpTran 
								Where wExpGroup<>'UO' and wSettleInstantTranNo = @sVoidSettleTranNo 
								order by RowID
						OPEN Sync_cursor;
						FETCH NEXT FROM Sync_cursor INTO @dSyncRefRowID
						WHILE @@FETCH_STATUS = 0				
						BEGIN						
							SET @dDataXml = (Select 
												cast(e.RowID as varchar(14)) as RollexId,
												e.wCompNo as CompNo,
												e.wAgentCodeIn as AgentId,
												convert(varchar(19),e.wCurDateTime,120) as ExpenseDate,
												e.wCurCode as Currency,
												e.wAmount as Amount,
												isnull(e.wRemark,'') as Description,		
												isnull(e.wVoucherNo,'') as ReferenceNo
											 FROM 
												eExpTran e										
											 where 
												e.RowID=@dSyncRefRowID  FOR XML PATH ('expense')
											)
							SET @dDataStr= dbo.fn_XmlToJson(@dDataXml)						
							EXEC [spa].[WriteApiLog] 
								@pCompNo = @pCompNo,
								@pApiName = @dApiName,
								@pQueryStr = @dSyncUrl,
								@pPostData = @dDataStr,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @dSyncRefRowID,
								@pStatus = 'O',
								@pActionDt = NULL,
								@pType = 'SYNC',
								@pRtnCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT
						FETCH NEXT FROM Sync_cursor INTO @dSyncRefRowID
						END;
						CLOSE Sync_cursor
						DEALLOCATE Sync_cursor;	
					END
					ELSE
					BEGIN
								
						DECLARE Sync_cursor CURSOR FOR
							Select RowID from dbo.eExpTran 
								Where wExpGroup<>'UO' and wSettleInstantTranNo = @sVoidSettleTranNo order by RowID
						OPEN Sync_cursor;
						FETCH NEXT FROM Sync_cursor INTO @sSynRefRowID
						WHILE @@FETCH_STATUS = 0				
						BEGIN	
							exec dbo.spaCreateApilog 'EXP', @pCompNo, @sSynRefRowID	
						FETCH NEXT FROM Sync_cursor INTO @sSynRefRowID
						END;
						CLOSE Sync_cursor
						DEALLOCATE Sync_cursor;	
					END
				*/
			END

			------------------------------------------------
			-- *** 存卡 Trans ===> eChipTran (Void Action) *** 

			-- Void Commission Tran 即出咭
			Select @sVoidRecCount =  count(*)+1 from dbo.eChipTran where wSettleInstantTranNo =@pSettleTranNo and wAgentCodeIn=@sVoidToAgentCodein 
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sVoidRecCount, @rtn = @sVoidRID output ;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)		
	
			
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
								wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
								wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)
										
					Select @sVoidStartRID +(ROW_NUMBER() OVER (Order by RowID)) as RowID,
							e.wCompNo,  e.wCageCodeIn , @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS', 
							wAgentCodeIn, wDepositor , null, 'HKD', e.wCurrCode, e.wFxRate, e.wCashChip, 0, 0, 0,
							'STORE_C', 'B',  N'回'+'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出佣金]', 'O', null, 0, 0, e.wPeriodCodeIn,
							0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
							null, null, null, null, wCustomerRid, @sVoidSettleTranNo  
					from dbo.eChipTran e 
					Where e.wSettleInstantTranNo=@pSettleTranNo and wAgentCodeIn=@sVoidToAgentCodein 


			------------------------------------
			-- Void Transfer Centre Rollback
			-------------------------------------------
			
			if exists (Select * from dbo.eSettleTranInstantDtlSum where wSettleTranNo=@pSettleTranNo and wTranType ='TC')
			begin
					-- RollBack
					declare @sVoidGuid varchar(30)
					declare @sVoidErrCode int
					declare @sVoidErrMsg nvarchar(2000)
					declare @sVoidRemark nvarchar(500)
					declare @sVoidRtnGuid varchar(30)

					set @sVoidRemark = N'取消 - ['+@sAgentCode+@sAgentCName+N'於'+@sCompCName+']' +N'即出時的即出咭轉帳'
					Select top 1 
						@sVoidGuid=wGuid 
					from 
						dbo.eSettleTranInstantDtlSum 
					where 
						wSettleTranNo=@pSettleTranNo and wTranType ='TC'
					
					if (isnull(@sVoidGuid,'') !='')
					begin						
						EXEC spa.SetTransferCentreRollBack @sCompNoMain, 'INSTANT', @sVoidRemark, @sVoidGuid, 'N','Y', @pUpdBy, 0,'','N', @sVoidErrCode OUTPUT, @sVoidErrMsg OUTPUT
					end
					IF @sVoidErrCode > 0 
					BEGIN						
						set @sRtnStatus= @sVoidErrMsg
						raiserror (@sRtnStatus,11,1)
					END 
					ELSE IF NOT EXISTS(SELECT * FROM dbo.eTransferCentre where wGuid=@sVoidGuid) 
					BEGIN
						set @sRtnStatus='Missing return in spa.SetTransferCentreRollBack'
						raiserror (@sRtnStatus,11,1)
					END
					-- Get Return Guid 
					SELECT TOP 1 @sVoidRtnGuid =wRollBackGuid FROM dbo.eTransferCentre where wGuid=@sVoidGuid

					-- add Void Dtl Sum -------------------------------------------------------------------
					set @sVoidRecCount = 1
					EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @rtn = @sVoidRID output ;					
					SET @sVoidStartRID = @sVoidRID  
					insert into eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
								wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, 
								wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid)
						Select @sVoidStartRID +(ROW_NUMBER() OVER (Order by s.RowID)) as RowID, @sVoidSettleTranNo as wSettleTranNo, s.wAgentCodeIn, s.wTranType, s.wSettleCompNo, s.wRollType, 
								wTableType, wPlayType, 
								s.wChipCode, s.wCurrCode, s.wCardCode, s.wShowType, s.wRolling, s.wComm, s.wCommCutOff, s.wCommDiff, wReferRID, 
								'VOID' as wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay,
								@sVoidRtnGuid as wGuid
						FROM 
							dbo.eSettleTranInstantDtlSum s						
						WHERE
							s.wSettleTranNo =@pSettleTranNo and s.wTranType='TC'
					--------------------------------------------------------------------------------	
			end
			

			-----------------------



			-- Void Commission Tran 即出咭
			Select @sVoidRecCount =  count(*)+1 FROM dbo.eSettleTranInstantDtlSum s
										left join eChipTran e on e.wCurrCode=s.wCurrCode
										and e.wSettleInstantTranNo=@sVoidSettleTranNo and e.wAgentCodeIn=@sVoidToAgentCodein 
										where s.wSettleTranNo =@pSettleTranNo and s.wTranType='CD' and s.wShowType='A'
										and e.wSettleInstantTranNo=@sVoidSettleTranNo and e.wAgentCodeIn=@sVoidToAgentCodein

			EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @rtn = @sVoidRID output ;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)
			insert into eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
								wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
				Select @sVoidStartRID +(ROW_NUMBER() OVER (Order by s.RowID)), @sVoidSettleTranNo as wSettleTranNo, s.wAgentCodeIn, s.wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
								s.wChipCode, s.wCurrCode, s.wCardCode, s.wShowType, wRolling, (e.wCashChip*-1) as wComm, wCommCutOff, wCommDiff, e.RowID as wReferRID, 
								'VOID' as wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay 
				FROM dbo.eSettleTranInstantDtlSum s
				left join eChipTran e on e.wCurrCode=s.wCurrCode
							and e.wSettleInstantTranNo=@sVoidSettleTranNo and e.wAgentCodeIn=@sVoidToAgentCodein 
				where s.wSettleTranNo =@pSettleTranNo and s.wTranType='CD' and s.wShowType='A'
						and e.wSettleInstantTranNo=@sVoidSettleTranNo and e.wAgentCodeIn=@sVoidToAgentCodein

			--if isnull(@sVoidToBPlayChipTranRid,0)<>0
			if isnull((Select count(*) from dbo.eSettleTranInstantDtlSum where wSettleTranNo=@pSettleTranNo and wTranType='CD' and wShowType='B'),0)>0
			begin
				-- Void Commission Tran 即出 B數咭
				Select @sVoidRecCount =  count(*)+1 from dbo.eChipTran where wSettleInstantTranNo =@pSettleTranNo+'B' and wAgentCodeIn=@sVoidToBPlayAgentCodein
				EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sVoidRecCount, @rtn = @sVoidRID output ;
				SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)		

				insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
									wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
									wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
									wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
									wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
						Select (@sVoidStartRID + (ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn))) as RowID,
								e.wCompNo,  e.wCageCodeIn , @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS', 
								wAgentCodeIn, wDepositor , null, 'HKD', e.wCurrCode, e.wFxRate, e.wCashChip, 0, 0, 0,
								'STORE_C', 'B',  N'回'+'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出佣金](B數)', 'O', null, 0, 0, e.wPeriodCodeIn,
								0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
								null, null, null, null, wCustomerRid, @sVoidSettleTranNo+'B'  
						from dbo.eChipTran e 
						Where e.wSettleInstantTranNo=@pSettleTranNo+'B' and wAgentCodeIn=@sVoidToBPlayAgentCodein	--因加插 B 代表B數即出咭 , 故尋找時要附加B去找
			
				Select @sVoidRecCount = count(*)+1 FROM dbo.eSettleTranInstantDtlSum s
					left join eChipTran e on e.wCurrCode=s.wCurrCode
								and e.wSettleInstantTranNo=@sVoidSettleTranNo and e.wAgentCodeIn=@sVoidToAgentCodein 
					where s.wSettleTranNo =@pSettleTranNo and s.wTranType='CD' and s.wShowType='B'
							and e.wSettleInstantTranNo=@sVoidSettleTranNo+'B' and e.wAgentCodeIn=@sVoidToAgentCodein

				EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @rtn = @sVoidRID output ;
				SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)
				
				insert into eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
								wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
					Select @sVoidStartRID +(ROW_NUMBER() OVER (Order by s.RowID)), @sVoidSettleTranNo as wSettleTranNo, @sVoidToAgentCodein as wAgentCodeIn, s.wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
									s.wChipCode, s.wCurrCode, s.wCardCode, s.wShowType, wRolling, (e.wCashChip*-1) as wComm, wCommCutOff, wCommDiff, e.RowID as wReferRID, 
									'VOID' as wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay 
					FROM dbo.eSettleTranInstantDtlSum s
					left join eChipTran e on e.wCurrCode=s.wCurrCode
								and e.wSettleInstantTranNo=@sVoidSettleTranNo and e.wAgentCodeIn=@sVoidToAgentCodein 
					where s.wSettleTranNo =@pSettleTranNo and s.wTranType='CD' and s.wShowType='B'
							and e.wSettleInstantTranNo=@sVoidSettleTranNo+'B' and e.wAgentCodeIn=@sVoidToAgentCodein

			
			end
			
			-- Void Commission Tran 即出 B數 佣金差額數
			DECLARE @sChipTranRowID bigint				
			DECLARE @sInstantDtlSumRowID bigint
			DECLARE @sVoidChipTranRowID bigint

			if isnull((Select count(*) from dbo.eSettleTranInstantDtlSum where wSettleTranNo=@pSettleTranNo and wTranType='S'),0)>0
			begin 					
				

				DECLARE gVoldBPlay_cursor CURSOR FOR					
					Select 
						e.RowID as wChipTranRowID, s.RowID as wInstantDtlSumRowID
					from dbo.eChipTran e
					inner join dbo.eSettleTranInstantDtlSum s on s.wReferRID =e.RowID 				
					where e.wSettleInstantTranNo =@pSettleTranNo+'S' 
						  and s.wType='NORMAL'
				OPEN gVoldBPlay_cursor;
				FETCH NEXT FROM gVoldBPlay_cursor INTO @sChipTranRowID,  @sInstantDtlSumRowID
				WHILE @@FETCH_STATUS = 0
				BEGIN				
					set @sVoidRecCount = 1
					EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sVoidRecCount, @rtn = @sVoidRID output ;
					SET @sVoidStartRID = @sVoidRID				
			
					insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
										wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
										wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
										wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
										wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
						Select @sVoidStartRID as RowID,
								e.wCompNo,  e.wCageCodeIn , @pDate , SYSDATETIME(), @pShift , @pDate, 1, 
								(case when e.wTranType='CS' then 'CR' else 'CS' end), 
								e.wAgentCodeIn, e.wDepositor , null, 'HKD', e.wCurrCode, e.wFxRate, e.wCashChip, 0, 0, 0,
								'STORE_C', 'B',  N'回'+'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'佣金差額]'+s.wShowType +N'數, B數單:'+s.wTableType, 'O', null, 0, 0, e.wPeriodCodeIn,
								0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
								null, null, null, null, e.wCustomerRid, @sVoidSettleTranNo+'S'  
						from dbo.eChipTran e 
						inner join dbo.eSettleTranInstantDtlSum s on s.wSettleTranNo +'S'=e.wSettleInstantTranNo and e.RowID=s.wReferRID
						Where e.RowID =@sChipTranRowID and s.wType='NORMAL'			--因加插 S 代表 B數 佣金差額, 故尋找時要附加S去找
					
					set @sVoidChipTranRowID=@sVoidStartRID
					set @sVoidRecCount = 1		
					EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @rtn = @sVoidRID output ;
					SET @sVoidStartRID = @sVoidRID				
					insert into eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
									wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
						Select @sVoidStartRID as RowID, @sVoidSettleTranNo as wSettleTranNo, s.wAgentCodeIn as wAgentCodeIn, s.wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
										s.wChipCode, s.wCurrCode, s.wCardCode, s.wShowType, wRolling, (s.wComm * -1) as wComm, wCommCutOff, wCommDiff, @sVoidChipTranRowID as wReferRID, 
										'VOID' as wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay  
						FROM 
							dbo.eSettleTranInstantDtlSum s
						WHERE 
							s.RowID =	@sInstantDtlSumRowID											
					FETCH NEXT FROM gVoldBPlay_cursor INTO  @sChipTranRowID,  @sInstantDtlSumRowID
				END
				CLOSE gVoldBPlay_cursor 
				DEALLOCATE  gVoldBPlay_cursor 
			
			end

			-- Void BF Expense Tran 會1
			set @sVoidRecCount=2
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sVoidRecCount, @rtn = @sVoidRID output ;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)	
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
								wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
								wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
					Select @sVoidStartRID as RowID,
							e.wCompNo, e.wCageCodeIn , @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
							wAgentCodeIn, wDepositor  , null, 'HKD', e.wCurrCode , e.wFxRate, e.wCashChip, 0, 0, 0,
							'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]'+N'-找前消費', 'O', null, 0, 0, e.wPeriodCodeIn,
							0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
							null, null, null, null, wCustomerRid, @sVoidSettleTranNo
					from dbo.eChipTran e
					where e.wSettleInstantTranNo=@pSettleTranNo and wAgentCodeIn=@sVoidToBFExpCardCodeIn 

			-- Void Expense Tran 消1
			--set @sVoidRecCount=2
			Select @sVoidRecCount =  count(*)+1 from dbo.eChipTran e where e.wSettleInstantTranNo=@pSettleTranNo and wAgentCodeIn=@sVoidToExpCard2CodeIn
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sVoidRecCount, @rtn = @sVoidRID output ;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)	
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
								wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
								wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
					Select @sVoidStartRID +(ROW_NUMBER() OVER (Order by RowID)) as RowID,
							e.wCompNo, e.wCageCodeIn , @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
							wAgentCodeIn, wDepositor , null, 'HKD', e.wCurrCode, e.wFxRate, e.wCashChip, 0, 0, 0,
							'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]'+N'-消費', 'O', null, 0, 0, e.wPeriodCodeIn,
							0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
							null, null, null, null, wCustomerRid, @sVoidSettleTranNo  
					from dbo.eChipTran e
					where e.wSettleInstantTranNo=@pSettleTranNo and wAgentCodeIn=@sVoidToExpCard2CodeIn
			

			-- Header and detail of Detail Summary
			Select @sVoidRecCount = count(*)+1 	FROM dbo.eSettleTranInstantDtlSum s
														where s.wSettleTranNo =@pSettleTranNo and wTranType in ('H','D')
			EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @rtn = @sVoidRID output ;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)

			insert into eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
								wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
					Select @sVoidStartRID +(ROW_NUMBER() OVER (Order by s.RowID)), @sVoidSettleTranNo as wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
									wChipCode, wCurrCode, wCardCode, wShowType, (wRolling *-1), (wComm *-1) as wComm, (wCommCutOff *-1), (wCommDiff *-1), null as wReferRID, 
									'VOID' as wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay  
					FROM dbo.eSettleTranInstantDtlSum s
					where s.wSettleTranNo =@pSettleTranNo and wTranType in ('H','D')
							
			
			
			-- Void Diff Commission Tran 即差咭
			if isnull(@sVoidToDiffCardCodeIn,'')<>''
			begin
				Select @sVoidRecCount =count(*)+1  from dbo.eChipTran e where e.wSettleInstantTranNo=@pSettleTranNo and wAgentCodeIn=@sVoidToDiffCardCodeIn
				EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sVoidRecCount, @rtn = @sVoidRID output ;
				SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)		

				insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
									wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate,  wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
									wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
									wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
									wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
						Select  (@sVoidStartRID + (ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn))) as RowID,
								e.wCompNo,  e.wCageCodeIn , @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
								wAgentCodeIn, wDepositor , null, 'HKD', e.wCurrCode, e.wFxRate, e.wCashChip, 0, 0, 0,
								'STORE_C', 'B',  N'回'+'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即差]', 'O', null, 0, 0, e.wPeriodCodeIn,
								0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
								null, null, null, null, wCustomerRid, @sVoidSettleTranNo  
						from dbo.eChipTran e where e.wSettleInstantTranNo=@pSettleTranNo and wAgentCodeIn=@sVoidToDiffCardCodeIn
				
				-- Update Dtl Summary Header (Diff. RowID)
				update s set s.wReferRID=e.RowID
				FROM dbo.eSettleTranInstantDtlSum s
					left join eChipTran e on e.wCurrCode=s.wCurrCode  
								and e.wSettleInstantTranNo=@sVoidSettleTranNo and e.wAgentCodeIn=@sVoidToDiffCardCodeIn 
					where s.wSettleTranNo =@sVoidSettleTranNo and s.wTranType='H'
							and e.wSettleInstantTranNo=@sVoidSettleTranNo and e.wAgentCodeIn=@sVoidToDiffCardCodeIn
							
				
			end

			-- Void eBPlayTranSettle
			if @sVoidToBPlayAgentCodein<>''
			begin
				update e set wSettleInstantTranNo=null
				from dbo.eBPlayTranSettle e where wSettleInstantTranNo=@pSettleTranNo
			end
			
			------------------------------------------------------------------------------------------------------------------------------------------
			if @@error <> 0 
			BEGIN
				--if @@trancount - @sBeginTranCount>0 ROLLBACK TRAN VoidInstantTran
				set @sRtnStatus=@@error 	
				raiserror (@sRtnStatus,11,1)
			END
			ELSE
			BEGIN
				----------------------				
				--IF XACT_STATE() = 1
				IF @sBeginTranCount = 0 AND @@trancount > 0  
				begin
					COMMIT TRAN VoidInstantTran
					set @sRtnStatus='OK'	
					/*
					Rollback TRANSACTION VoidInstantTran	
					set @sRtnStatus='Testing Rollback'
					*/
					
				end
				else
					raiserror ('Unexpected Error', 11,1)
				------------------------------------------------
				
				
			END
		END TRY
		BEGIN CATCH
			if @@trancount- @sBeginTranCount>0 ROLLBACK TRAN VoidInstantTran
			set @sRtnStatus='Unexpected Error In Void ' +isnull(@sRtnStatus,'')
		
			declare     	
				@vVoidLogInfo 			nvarchar(max),
    			@vVoidApiRtnCode		INT,
				@vVoidApiLogRtnErrMsg	NVARCHAR(MAX)        
			set @vVoidLogInfo = cast(ERROR_NUMBER() as nvarchar) +':'+ ERROR_MESSAGE() 			
			exec spa.WriteErrorLog @sCompNoMain, @pCompNo,N'spa.SetSettleInstant', @vVoidLogInfo, @vVoidApiRtnCode output, @vVoidApiLogRtnErrMsg output		
			goto VoidErrorHandle 
		END CATCH

VoidErrorHandle:
		insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName, 
						wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink, 
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, 
						wMI_Roll, wMI_Comm, wMI_Drink,
						wBFDrink, 
						wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
						wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
						wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn,	wInstCardCode,						
						wInstCardCName, wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
						wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, 
						wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wMinRolling, wLastCompShiftYearMth, 
						wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr,	wSortSeq)
		Select	0 as wCompNoMain, @pYearMth as wYearMth, 0 as wConfirm, '' as wCompCName, '' as wAgentCode, '' as wAgentCName, '' as wDnAgentCode, '' as wDnAgentCName, 
				0 as wCompNo,  @pAgentCodeIn as wAgentCodeIn, '' as wDnAgentCodeIn, '' as wCurrCode,  0 as w_TotalRoll, 0 as wC_Roll, 0 as wC_Comm,  0 as wC_Drink,  
				0 as wS_Roll, 0 as wS_Comm,  0 as wS_Drink, 0 as wI_Roll, 0 as wI_Comm,  0 as wI_Drink, 0 as wCI_Roll, 0 as wCI_Comm,0 as wCI_Drink, 
				0 as wMI_Roll, 0 as wMI_Comm,  0 as wMI_Drink, 
				0 as wBFDrink, 
				0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as wPenalty, 0 as wBFPenalty, 0 as wCurTotComm, 0 as wCurTotDrink, 0 as wCurTotExp, 0 as wCurTotExp_Card, 
				0 as wCurTotDrinkRemain_Share, 0 as wCurTotDrinkRemain_NonShare, 0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 as wDrinkPeriod, 
				0 as wExpRemain, 0 as wCommission, 0 as wCommissionCutoff, '' as wTranType, 0 as wCommRate, 0 as wDrinkRate, @sVoidToAgentCodein as wInstCardCodeIn, '' as wInstCardCode,  
				'' as wInstCardCName, '' as wExpCard1CodeIn, '' as wExpCard1Code, '' as wExpCard1CName, '' as wExpCard2CodeIn, '' as wExpCard2Code,	'' as wExpCard2CName, 
				'' as wBFExpCardCodeIn, '' as wBFExpCardCode, '' as wBFExpCardCName, @sRtnStatus as wRtnStatus, isnull(@sVoidSettleTranNo ,'')  as wRtnSettleTran, 
				0 as wDrinkGrp, 0 as wSettleLevel, null as wCurDateTime, null as wDeductExpOpt, 0 as wMinRolling, @sLastCompShiftYearMth as wLastCompShiftYearMth, 
				0 as wGlobalPoint_InHKD, 0 as wGlobalPoint_InForeignCurr, 0 as wSortSeq
		goto ResultHandle 
	END

	
	-------------------------------------

	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode V - 即出Process (Preview Mode can select create Record or not) 
	Mode '' - For Reporting
	****************************************************/
	Create table #sAllCompAgent
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,        
        wAgentCodeIn varchar(14),
        UNIQUE Clustered (wCompNo,wAgentCodeIn)
    )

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
		wCurrCode varchar(5)
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );
	
	Create table #sRollList
    (	
        wCompNo int,        
        wAgentCodeIn varchar(14),
        wRollTypeCode nvarchar(10),
		wTableType nvarchar(10),
		wChipCode nvarchar(10),
        wCurr nvarchar(10),
		wCardCode nvarchar(5),
        wRolling NUMERIC(22,4) default 0,
		wDrinkGrp int,
		wCommRate NUMERIC(18,6) default 0,	-- for BPlay
    	wComm NUMERIC(18,4) default 0,		-- for BPlay
		wShowType varchar(3),
		wPlayType varchar(10),
		wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),
		wFxRate numeric(12,6),
		wRefNoBPlay varchar(200),
		wRoll_C NUMERIC(18,4) default 0,
		wRoll_C_Comm NUMERIC(18,4) default 0,
		wRoll_MI NUMERIC(18,4) default 0,
		wRoll_MI_Comm NUMERIC(18,4) default 0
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
		wCurrCodeLocal nvarchar(5) default '',   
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
		wSettleCurrCode nvarchar(5) default '', 
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wCommCurrToLocal_Org NUMERIC(18,4) default 0,
		wIsMthInterestRoll char(1),
		wIsLocalCapital	   char(1),
		wFxRateRoll	NUMERIC(12,6),
		wRefNoBPlay varchar(200)	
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
		wCurrCodeLocal nvarchar(5) default '',   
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
		wSettleCurrCode nvarchar(5) default '', 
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
		wComm_BX_Play_Org NUMERIC(18,4) default 0,
		wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),
		wFxRateRoll NUMERIC(12,6),
		wRefNoBPlay varchar(200),
		wMI_Roll_A_Play NUMERIC(18,4) default 0, 
		wMI_Roll_B_Play NUMERIC(18,4) default 0, 
		wMI_Roll_BX_Play NUMERIC(18,4) default 0
    );  
	Create Table #sCommListDtlSum (
		wRID			int	IDENTITY(1,1) NOT NULL,				
		wAgentCodeIn	VARCHAR(14)  null,
		wTranType		varchar(3)   null,
		wSettleCompNo	int NULL,		
		wRollType		varchar(10)  NULL,
		wTableType		varchar(10)  NULL,		
		wPlayType		varchar(30)  NULL,
		wChipCode		varchar(10)  NULL,
		wCurrCode		varchar(10)  NULL,
		wCardCode		nvarchar(5)  NULL,		-- 因有中文字 e.g. '組' 才用nvarchar
		wShowType		varchar(10)  NULL,
		wRolling		numeric(18, 4) default 0,
		wComm			numeric(18, 4) default 0,
		wCommCutOff		numeric(18, 4) default 0,
		wCommDiff		numeric(18, 4) default 0,
		wExpDeduct		numeric(18, 4) default 0,
		wReferRID		bigint	NULL,
		wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),
		wFxRateRoll NUMERIC(12,6),
		wRefNoBPlay varchar(200),
		wCommOrg		numeric(18, 4) default 0,
		wGuid			varchar(30) default('')
	);
	Create Table #sBFExpSettleDtlSum (			
		wRefRID bigint NOT NULL,
		wSettleBFExp	numeric(18, 4) default 0		
	);
    Create table #sExpList -- include UO Exp
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,       
        wAgentCodeIn varchar(14),
        wAgentCode nvarchar(20),
		wCardCodeIn varchar(14) ,    
        wExpShare NUMERIC(18,4) default 0,
        wExpNonShare NUMERIC(18,4) default 0,
        wExpShareSettle NUMERIC(18,4) default 0,
        wExpNonShareSettle NUMERIC(18,4) default 0,
        wExpShareRemain NUMERIC(18,4) default 0,
        wExpNonShareRemain NUMERIC(18,4) default 0,
        wDrinkGrp nvarchar(10),
        wExpGroup nvarchar(10), 		
        wSubCard nvarchar(1),
        wFreeExp nvarchar(1),
        wDrinkShareExpirePeriod nvarchar(6),
    	wDrinkNonShareExpirePeriod nvarchar(6),
		wAllowToUse nvarchar(1),
		wFxRateRMB NUMERIC(12,6) default 0,
		wFxRateHKD NUMERIC(12,6) default 0,
		wSettleCurrCode nvarchar(5),
		wExpCategory nvarchar(10) default ''
    );

    Create table #sPenaltyList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPenaltyRID bigint,
		wYearMth nvarchar(10),
		wCompNo int,       
        wAgentCodeIn varchar(14),
        wPenalty NUMERIC(18,4) default 0,
        wPenaltySettle NUMERIC(18,4) default 0,
        wSettleRID bigint
    );    
    Create table #sBFDrinkList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wBFDrinkRID bigint,
		wCompNo int,      
        wAgentCodeIn varchar(14), 
		wCurrCode nvarchar(5),
		wFxRate NUMERIC(12,6) default 0,         
        wExpirePeriod nvarchar(10),
        wBFDrinkShare NUMERIC(18,4) default 0,
        wBFDrinkNonShare NUMERIC(18,4) default 0,
        wBFDrinkShareSettle NUMERIC(18,4) default 0,
        wBFDrinkNonShareSettle NUMERIC(18,4) default 0,
        wBFDRinkShareToCash NUMERIC(18,4) default 0,
        wBFDRinkNonShareToCash NUMERIC(18,4) default 0 ,
        wDrinkGrp nvarchar(10),
        wSettleRID bigint,
		wAllowToUse nvarchar(1),
		wDrinkCurr nvarchar(10),
		wGlobalUse smallint,
		wPointFxRate NUMERIC(12,6) default 0,		
		wDeductRatio NUMERIC(18,4) default 0,		--- 1.25 Ratio		
		wBFDrinkShare_Org NUMERIC(18,4) default 0,
        wBFDrinkNonShare_Org NUMERIC(18,4) default 0,
		wSettleSeqNo int default 0, 
		wCurFxRate NUMERIC(12,6) default 0,  
		wCurFxRateDivide NUMERIC(12,6) default 0 ,
		wCurFxRate_InHKD NUMERIC(12,6) default 0,  
		wCurFxRateDivide_InHKD NUMERIC(12,6) default 0  

    );    
    Create table #sBFExp
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wBFExpRID bigint,
		wCompNo int,        
        wAgentCodeIn varchar(14),
		wCurrCode nvarchar(5),
		wFxRate NUMERIC(12,6) default 0,
        wBFExp NUMERIC(18,4) default 0,
        wBFExpSettle NUMERIC(18,4) default 0,
        wSettleRID bigint
    );    
    Create table #sSettleSet
    (
		wCompNo int,
        wAgentCodeIn varchar(14),
        wDrinkPeriod NUMERIC(18,4) default 0,
        wDrinkStatus nvarchar(5)
    );
    Create table #sMthEndLst
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
    	wAgentCodeIn varchar(14) default '',
    	wDnAgentCodeIn varchar(14) default '',
    	wTableType nvarchar(10),
		wChipCode nvarchar(10) default '',
		wCurrCode nvarchar(5) default '',
		wCardCode nvarchar(5) default '',   	
    	--wFxRate NUMERIC(18,4) default 0, 
		wCurrCodeLocal nvarchar(5) default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
    	wC_Roll NUMERIC(22,4) default 0, 
    	wC_CommRate NUMERIC(18,6) default 0,
    	wC_DrinkRate NUMERIC(18,6) default 0,   	
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,    	
    	wS_CommRate NUMERIC(18,6) default 0,
    	wS_DrinkRate NUMERIC(18,6) default 0,   	
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
    	wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,6) default 0,
    	wI_DrinkRate NUMERIC(18,6) default 0,   	
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
    	wCI_CommRate NUMERIC(18,6) default 0,
    	wCI_DrinkRate NUMERIC(18,6) default 0,   	
    	wCI_Roll NUMERIC(22,4) default 0,    	
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
		wMI_Roll NUMERIC(22,4) default 0, 
    	wMI_CommRate NUMERIC(12,6) default 0,
    	wMI_DrinkRate NUMERIC(12,6) default 0,   	
    	wMI_Comm NUMERIC(18,4) default 0,
    	wMI_Drink NUMERIC(18,4) default 0,
    	wBFDrink NUMERIC(18,4) default 0,  
    	wBFDrinkDeduct NUMERIC(18,4) default 0,  
    	wBFExp NUMERIC(18,4) default 0,
        wBFExpDeduct NUMERIC(18,4) default 0,
        wPenaltyDeduct NUMERIC(18,4) default 0,    	
    	wPenalty NUMERIC(18,4) default 0,
        wBFPenalty NUMERIC(18,4) default 0,
    	wCurTotComm NUMERIC(18,4) default 0,
    	wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_Share NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_NonShare NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkPeriod NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,	
		wGlobalPoint_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointFxRateToLocal NUMERIC (12,6) default 0,
		wSettleCurrCode nvarchar(5) default '',
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wCommissionHKD NUMERIC(12,6) default 0,
		wCommissionCutoffHKD NUMERIC(18,4) default 0,			
    	wBonusType varchar(10) default '',	  -- BONUS (奬金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5) default '',  -- KEEP
    	wRollTranNo nvarchar(10) default '',    	
		wTranType nvarchar(3), --H: header, --D: Detail,
		wPlayType varchar(10),
		wCommission_Org NUMERIC(18,4) default 0,
		wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),
		wFxRateRoll	numeric(12,6),
		wRefNoBPlay varchar(200) null
		unique clustered (wAgentCodeIn, wCompNo, wRowId)
    );	  
	Create table #sMthEndLst_Bonus
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
    	wAgentCodeIn varchar(14) default '',
    	wDnAgentCodeIn varchar(14) default '',
    	wTableType nvarchar(10),
		wCurrCode nvarchar(5) default '',    	
		wCardCode nvarchar(5) default '',
    	wC_Roll NUMERIC(22,4) default 0, 
    	wC_CommRate NUMERIC(18,6) default 0,
    	wC_DrinkRate NUMERIC(18,6) default 0,   	
    	wC_Comm NUMERIC(18,6) default 0,
    	wC_Drink NUMERIC(18,6) default 0,
		wS_Roll NUMERIC(22,4) default 0,    	
    	wS_CommRate NUMERIC(18,6) default 0,
    	wS_DrinkRate NUMERIC(18,6) default 0,   	
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
    	wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,6) default 0,
    	wI_DrinkRate NUMERIC(18,6) default 0,   	
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
    	wCI_CommRate NUMERIC(18,6) default 0,
    	wCI_DrinkRate NUMERIC(18,6) default 0,   	
    	wCI_Roll NUMERIC(22,4) default 0,    	
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
		wMI_Roll NUMERIC(22,4) default 0, 
    	wMI_CommRate NUMERIC(18,6) default 0,
    	wMI_DrinkRate NUMERIC(18,6) default 0,   	
    	wMI_Comm NUMERIC(18,6) default 0,
    	wMI_Drink NUMERIC(18,6) default 0,
    	wBFDrink NUMERIC(18,4) default 0,  
    	wBFDrinkDeduct NUMERIC(18,4) default 0,  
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
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkPeriod NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,		
    	wBonusType varchar(10) default '',	  -- BONUS (奬金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5) default '',  -- KEEP
    	wRollTranNo nvarchar(10) default '',    	
		wTranType nvarchar(3),				 --H: header, --D: Detail,
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,	
		wGlobalPoint_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointFxRateToLocal NUMERIC(12,6) default 0,
		wSettleCurrCode nvarchar(5) default '',
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wCommissionHKD NUMERIC(18,4) default 0,
		wCommissionCutoffHKD NUMERIC(18,4),		
		wFxRateCurrToLocal NUMERIC(12,6),
		wFxRateDivideCurrToLocal NUMERIC(12,6),
		wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),
		wFxRateRoll	numeric(12,6),
		wRefNoBPlay varchar(200) null,
		unique clustered (wAgentCodeIn, wCompNo, wRowId)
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

    Create table #sShareList
    (	
		wAgentCodeIn varchar(14) primary key
    ); 

    Create table #sDrinkCompareList
    (	
		wAgentCodeIn varchar(14) primary key,
		wFreeExp NUMERIC(18,4) default 0,
		wBFDrink NUMERIC(18,4) default 0,
		wCurDrink NUMERIC(18,4) default 0,
		wCardExp NUMERIC(18,4) default 0,
		wDrinkConvert NUMERIC(18,4) default 0,
		wCardExpConvert NUMERIC(18,4) default 0,
		wConvertDiff NUMERIC(18,4) default 0,
		wIsCardExpRule nvarchar(1),
		wDrinkDeduct NUMERIC(18,4) default 0,
		wCardExpDeduct NUMERIC(18,4) default 0
    ); 
	--- Store Currency of macau (foreign currency to HKD, if 海外廳, don't use this)
   /*
    Create table #sCurrList 
    (	
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(18,4) default 0,
		wFxRateDivide numeric(18,4) default 0,
		wToCurr nvarchar(10)
    );
	*/
    Create table #sCurrListTmp 
    (	
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr nvarchar(10)
    );


	-------------------------------------

    --------------------------------------------------------------------------------------
	--SET @pCreateRec ='N'; -- for testing
    --------------------------------------------------------------------------------------		
    Declare @sEndDateStr nvarchar(8), @sBase int
    Declare @sNextYearMth nvarchar(6), @sConvertRatio NUMERIC(18,4),  @sDefaultKeeperCodeIn varchar(14), @sCompGrpID nvarchar(50)
	Declare @sCurDateTime datetime2, @sYearMth as nvarchar(6), @sYearMthDay as nvarchar(8)
	Declare @sNotFinished int, @sSettleYearMth varchar(6)
	---
	SET @sCurDateTime =SYSDATETIME()
	SET @sBase = 10000;
	SET @sDeductExpOpt =@pDeductExpOpt 
	SET @sCompGrpID = (Select wValue from dbo.mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	set @sEndDateStr=Convert(nvarchar(8), @sCurDateTime, 112)	
	---
	Select @sYear= wYear , @sMonth=wMonth from dbo.mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo And @sCurDateTime between wStartDateTime  and wEndDateTime 

	Set @sLocationCurrCode = isnull((Select top 1 wCurrCode from dbo.mCompany Where wCompNo=@sDefaultMainCompNo), '')

	
	-- Adjust Actual transaction by YearMth
	if @pMode != 'V'
	begin
		Select Top 1 @sSettleYearMth=wYear+wMonth from dbo.mSettlePeriod where wCompNo=@pCompNo And @pDate between wStartDate and wEndDate 

		if ISNULL(@sSettleYearMth,'')=''
		begin
			set @sRtnStatus ='Missing Settle Period Record for transaction Date: ' +convert(varchar(10), @pDate, 105) + ', CompNo=' + cast(@pCompNo as varchar)
			goto ErrorHandle
		end
		else if @sSettleYearMth<>@pYearMth 
		begin
			Select Top 1 @pDate=wEndDate from dbo.mSettlePeriod where wCompNo=@pCompNo And wYear+wMonth =@pYearMth
			set @pShift ='3'		 
		end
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
	if @pCompLst <>'' and @pCommRateLst<>'' and @pCommRateMILst<>'' begin      -- Split Comp No , Commate and CommRate_MI
		insert into #sCompList_Instant (wCompNo , wCommRate, wDrinkRate, wDrinkGrp, wSortSeq, wCommRate_MI)			
			Select cast(c.Item as int), 
				cast(r.Item as NUMERIC(18,6)), 
				cast(d.Item as NUMERIC(18,6)),				 
				p.wDrinkGrp, p.wSortSeq,
				cast(mi.Item as NUMERIC(12,6)) 
				From dbo.fnSplit (@pCompLst,',') c 
				inner join dbo.fnSplit (@pCommRateLst,',') r on c.RowId =r.RowId 
				inner join dbo.fnSplit (@pDrinkRateLst,',') d on c.RowId =d.RowId
				inner join dbo.fnSplit (@pCommRateMILst,',') mi on c.RowId =mi.RowId  
				inner join mCompany p on p.wCompNo = cast(c.Item as int)
--Select * from #sCompList_Instant;return;
		-- Remove Comp Instant List that not in Local Group List		
		Delete from #sCompList_Instant where wCompNo not in (Select wCompNo from #sLocCompList)

	end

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



	--------------------------------------------------------------------------------------
	-- Update Custom Commission Rate and Current Drink Rate in Settement Instant Payment 
	-- Get Default
	--if isnull(@sEliteMember,'')<>'' and @pLocationGrp<>'philip02' 
	if isnull(@sEliteMember,'')<>'' and (@sLocationGrpSet not like '%'+@pLocationGrp+'%') and @pLocationGrp='mac01'
	begin

			-- Get First Key 第一轉加彩 轉碼數
			Insert into #sFirstRollTranList (wCompNo, wAgentCodeIn, wRolling)
				Select rd.wCompNo, t.wAgentCodeIn, sum(isnull(rr.wRollRatio,0)) as wRolling
					From dbo.eRollTranDtl rd
						inner join #sLocCompList c on c.wCompNo= rd.wCompNo
						Left join #sCompList_Instant lc on lc.wCompNo= rd.wCompNo
						Left Join dbo.eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo				
						Left Join dbo.eRollTranDtlRatio rr on rr.wReferRID = rd.RowID			
						Left Join
							(Select wAgentCodeIn from dbo.eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M' 
									and wLocationGrp =@pLocationGrp) st on st.wAgentCodein = t.wAgentCodeIn
					Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
						  And t.wAgentCodeIn = @pAgentCodeIn
						  And (@pCompLst ='' Or lc.wCompNo is not null)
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
					Group by rd.wCompNo, t.wAgentCodeIn
					Having sum(isnull(rr.wRollRatio,0)) <>0
					
			
		
		
		update #sFirstRollTranList set wRolling=(wRolling/10000)

		insert into #sRateList_Fill  (RowID, wLocationGrp, wLocationGrpDesc, wSettleType,	wReferRowID, wCompNo, wCompCName, wItemCode, wLineGrpLst, wSpecialLine,
								wSpecialLineName, wRolling, wCommRate, wDrinkRate, wShowSeqNo, wCompSortSeq, wRtnStatus, wCommRate_MI, wDrinkRate_MI) 
			--exec dbo.spqGetSettleInstantSet 'C','SYS',''
			exec spq.GetSettleInstantSet 'C','SYS',''

		insert into #sRateList_Fill (RowID, wLocationGrp, wLocationGrpDesc, wSettleType,	wReferRowID, wCompNo, wCompCName, wItemCode, wLineGrpLst, wSpecialLine,
								wSpecialLineName, wRolling, wCommRate, wDrinkRate, wShowSeqNo, wCompSortSeq, wRtnStatus, wCommRate_MI, wDrinkRate_MI) 
			--exec dbo.spqGetSettleInstantSet 'C','D',''
			exec spq.GetSettleInstantSet 'C','D',''

		insert into #sRateList_Fill (wCompNo, wRolling, wCommRate, wDrinkRate)
			Select m.wCompNo, s.wRolling, wCommRate, wDrinkRate from dbo.mCompany m cross join #sRateList_Fill s 
				where m.wStatus='A' and m.wCompNo<>95 
					and m.wCompNo not in (Select wCompNo from #sRateList_Fill where wItemCode='D')
					and s.wItemCode='SYS'
				order by m.wCompNo, s.wRolling

		
		delete from #sRateList_Fill where wItemCode ='SYS'
		
		insert into #sCompList_Fill (wCompNo, wCommRate, wDrinkRate)
			Select m.wCompNo, isnull(ra.wCommRate,0)  , isnull(ra.wDrinkRate, 0) from dbo.mCompany m
			left join (Select r.wCompNo, r.wCommRate, wDrinkRate from #sRateList_Fill r 
						inner join #sFirstRollTranList e on r.wCompNo=e.wCompNo and r.wRolling=e.wRolling) as ra on ra.wCompNo =m.wCompNo 
			where m.wStatus='A' and m.wCompNo<>95 order by wSortSeq

	
		insert into #sCommRateInstantList (wCompNo, wCName , wCommRate, wDrinkRate)
			Select c.wCompNo, m.wCName, (wCommRate) as wCommRate, (wDrinkRate) as wDrinkRate
				from #sCompList_Fill c 
				left join mCompany m on m.wCompNo=c.wCompNo order by m.wSortSeq 
	
			
	end
	--else if @pLocationGrp='philip02' 
	else if (@sLocationGrpSet like '%'+@pLocationGrp+'%')
	begin	
		insert into #sCommRateInstantList (wLocationGrp, wCompNo, wCName , wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI)		
			Select 
				wLocationGrp, wCompNo, wCName, wCommRate/10, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI/10
			from 
				dbo.fnGetCommRateInstantManila()
		
		 --select 'Default Before', * from #sCommRateInstantList		
		 if (Select count(*) from #sCommRateManilaLst)>0 
		 begin
			-- 因UI 是除了10, 所以乘番10
			--update s set s.wCommRate=s.wCommRate *10 from #sCommRateManilaLst s

			update s set	s.wCommRate = c.wCommRate,
							s.wCommRate_MI = c.wCommRate_MI
			from 
				#sCommRateInstantList s
			inner join 
				#sCommRateManilaLst c on c.wPlayType=s.wPlayType 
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
			From 
				dbo.fnGetCommRateInstantV2(@pAgentCodeIn, @pYearMth, @pSettleType)
	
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
			select wAgentCodeIn from dbo.mAgent with (nolock) Where 
				(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
				 or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
				)
				And wType='AGENT'	

	end

	--------------------------------------------------------------------------------------			
	--- Get Currency FxRate (default Setting & Period Setting)
	declare @sDefaultCurr nvarchar(5)
	Set @sDefaultCurr = isnull((Select top 1 wCurrCode from dbo.mCompany Where wCompNo=@sDefaultMainCompNo), '')	
	/*
	Insert into #sCurrList
		EXEC dbo.spqGetCurrList '', @sDefaultCurr, @pYearMth, ''
	*/
	

	--------------------------------------------------------------------------------------
	-- BF Expense
	Insert into #sBFExp (wBFExpRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wBFExp, wBFExpSettle, wSettleRID)
		Select e.RowID, e.wCompNo, e.wAgentCodeIn,  e.wCurrCode, e.wFxRate, (e.wInAmt - isnull(e.wTotSetAmt,0)), 0, 0 as wSettleRID
			From dbo.eBFTran e 
				inner join #sLocCompList lc on lc.wCompNo= e.wCompNo
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
				And (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
				And e.wActionType ='' And e.wItemGrp = 'BFEXP' And e.wStatus = 'O'
				And e.wAgentCodeIn=@pAgentCodeIn
 --Select * from #sBFExp; return;
/********************/

	

	-- Expense List (Get All Share, NonShare Expense)
	-- wDeductType = 'X' means use Cash and need not deduct the Drink Quota

	Insert into #sExpList (wCompNo, wAgentCodeIn, wAgentCode, wCardCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle,
							wExpShareRemain, wExpNonShareRemain, wDrinkGrp, wExpGroup, wSubCard, wFreeExp, wDrinkShareExpirePeriod,
    						wDrinkNonShareExpirePeriod, wAllowToUse,wExpCategory)
		Select e.wCompNo, e.wAgentCodeIn, a.wAgentCode, e.wCardCodeIn,
				round(sum((CASE WHEN m.wDrinkGrp = 0 and @pDeductExpOpt in (0,3) THEN isnull(e.wAmount,0)/ cu.wFxRateDivideDaily ELSE 0 END)),2) as wExpShare,
				round(sum((CASE WHEN m.wDrinkGrp = 1 and @pDeductExpOpt in (1,3) THEN isnull(e.wAmount,0)/ cu.wFxRateDivideDaily ELSE 0 END)),2) as wExpNonShare, 
				0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wExpShareRemain, 0 as wExpNonShareRemain, m.wDrinkGrp, 
				(CASE WHEN e.wExpGroup = 'UO' THEN 'UO'+ wExpType ELSE '' END) as wExpGroup, 
				'N' as wSubCard, 'N' as wFreeExp, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,
				'' as wAllowToUse,e.wExpCategory			
			from dbo.mSettlePeriod s
				inner Join eExpTran e on e.wCompNo = s.wCompNo And e.wPeriodCodeIn = s.wPeriodCodeIn
				inner Join #sLocCompList m on m.wCompNo = e.wCompNo
				inner Join mAgent a with (nolock) on a.wAgentCodeIn = e.wAgentCodeIn
				inner join #sCurrList cu on cu.wCurr =e.wCurCode and cu.wToCurr=@sCompCurrCode
			Where  s.wYear = @sYear And s.wMonth = @sMonth	And isnull(e.wDeductType, '') !='X' 
				And e.wAgentCodeIn=@pAgentCodeIn	
				and e.wAgentCodeIn  not in (Select wAgentCodeIn from dbo.eSettleTran with (nolock) where wAgentCodeIn=@pAgentCodeIn and wLocationGrp=@pLocationGrp and wYearMth =@sYearMth and wSettleType='M')
			Group by e.wCompNo, e.wAgentCodeIn, a.wAgentCode, e.wCardCodeIn, m.wDrinkGrp,
					(CASE WHEN e.wExpGroup = 'UO' THEN 'UO'+ wExpType ELSE '' END)
	
	--- Find Free Expense
	Update #sExpList set wFreeExp='Y' Where wExpGroup != 'UO' And (wExpShare <0 Or wExpNonShare <0)
	--- Find SubCard and Change to MainCard AgentCodeIn
	Update #sExpList set wSubCard='Y' Where right(wAgentCode,1) between 'a' and 'z'
	Update #sExpList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) Where wSubCard='Y'
	Update #sExpList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) 
		Where wSubCard='Y' and right(wAgentCode,1) between 'a' and 'z'
	Update e set wAgentCodeIn=m.wAgentCodeIn 
		From #sExpList e
			inner join mAgent m with (nolock) on m.wAgentCode=e.wAgentCode And m.wType ='AGENT'
		Where wSubCard='Y'


 --Select * from #sExpList Where wFreeExp='N' Order by wAgentCodeIn, wDrinkGrp; return;
/********************/
	---------------------------------------------------------------------------------				
	-- BF Drink
--	if (@pMode <>'')
--	begin
		Insert into #sBFDrinkList (wBFDrinkRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, 
									wBFDrinkShareSettle, wBFDrinkNonShareSettle,  wBFDRinkShareToCash, wBFDRinkNonShareToCash, 
									wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
									wBFDrinkShare_Org, wBFDrinkNonShare_Org, wSettleSeqNo, wCurFxRate, wCurFxRateDivide) 
			Select e.RowID, (CASE WHEN c.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) as wCompNo, 
				   e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
				--(((CASE WHEN c.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) / cu.wFxRateDivide) as wBFShare,
				--(((CASE WHEN c.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) / cu.wFxRateDivide) as wBFNonShare, 
				(((CASE WHEN c.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) ) as wBFShare,
				(((CASE WHEN c.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) ) as wBFNonShare, 
				0 ,0, 0,0, c.wDrinkGrp, 0 as wSettleRID,'' as wAllowToUse,
				c.wCurr as wDrinkCurr, 				
				0 as wGlobalUse, curr.wFxRateDivideDaily as wPointFxRate, 1 as wDeductRatio, 
				((CASE WHEN c.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
				((CASE WHEN c.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,
				(case when e.wCurrCode=@sCompCurrCode then 0 else 1 end) as wSettleSeqNo,
				cu.wFxRateDaily, cu.wFxRateDivideDaily
				from dbo.eBFTran e
					inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
					inner Join #sLocCompList c on c.wCompNo = e.wCompNo	
					inner Join mAgent a with (nolock) on a.wAgentCodeIn = e.wAgentCodeIn
					inner join #sCurrList cu on cu.wCurr=e.wCurrCode and cu.wToCurr=@sCompCurrCode
					inner join #sCurrList curr on curr.wCurr=@sCompCurrCode and curr.wToCurr=e.wCurrCode
				Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
					And (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))			
					And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
					And e.wExpirePeriod >= @sYear+@sMonth
					And e.wAgentCodeIn=@pAgentCodeIn	
	

--	end			





/********************/	
	-- Penalty List (**)	 (後期 Confirm不扣罰息, 月結先扣)
	/*
	if (@pMode <>'')
	begin
		Insert into #sPenaltyList	
			Select e.RowID, m.wYear+m.wMonth, e.wCompNo, e.wAgentCodeIn, 
				   (e.wInAmt - e.wTotSettleAmt), 0 , 0 as wSettleRID
				from dbo.eIOUPenalty e
					inner Join #sLocCompList c on c.wCompNo = e.wCompNo
					inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth)) 
					And e.wItemType ='' And e.wActionType ='' And e.wStatus = 'O'
					And e.wDisable_Permanent != 1 And e.wDisable_Current != 1
					And e.wAgentCodeIn=@pAgentCodeIn
	end
	*/

--Select * from #sPenaltyList ; return;		
/********************/	

	----------------------------------------------------------------------------------------------
    -- Rolling
	/*
	-- Checking Rolling finished (離場) by Comp No.	
		insert into #sRollStatusList (wCompNo, wAgentCodeIn ,wStatus )
				Select h.wCompNo, h.wAgentCodeIn ,  (case when (max(isnull(h.wStatus,''))='O' or max(isnull(h.wStatus_Place,''))='O')  then N'轉碼未離場' else  'OK' end)
				from dbo.eRollTranDtl rd
				Left Join eRollTran h on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
				Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
					  And t.wAgentCodeIn = @pAgentCodeIn	
					  And (@pCompLst='' Or h.wCompNo in (Select wCompNo from #sCompList_Instant))					
				Group by h.wCompNo, h.wAgentCodeIn	

		if @pCompLst <>'' begin	
			Select  @sNotFinished=isnull(count(*),0) from #sRollStatusList   where wStatus<>'OK'
			if @sNotFinished >0 begin
				set @sRtnStatus =N'轉碼未離場'
				goto ErrorHandle 
			end
		end
	*/


	-- A Play Only
	--if @pLocationGrp ='philip02'				-- Manila Sites Only
	if (@sLocationGrpSet like '%'+@pLocationGrp+'%')
	begin

		Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType , wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, 
								wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,'') as wTableType, 
					--(CASE WHEN t.wCardCode like '%R%' THEN 'RMB' ELSE 'HKD' END) as wCurr,
					t.wChipCode,
					t.wCurrCode as wCurr,
					t.wCardCode,
					sum(isnull(rr.wRollRatio,0)) as wRoll, lc.wDrinkGrp, 
					0 as wCommRate, 0 as wComm, '' as wShowType, t.wPlayType, 
					isnull(rd.wIsMthInterestRoll,'N') as wIsMthInterestRoll, 
					isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital,
					rd.wFxRate, '' as wRefNoBPlay
				From dbo.eRollTranDtl rd 
					inner join #sLocCompList c on c.wCompNo= rd.wCompNo
					Left join #sCompList_Instant lc on lc.wCompNo= rd.wCompNo
					Left Join dbo.eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo				
					Left Join dbo.eRollTranDtlRatio rr on rr.wReferRID = rd.RowID			
					Left Join
						(Select wAgentCodeIn from dbo.eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M' and wLocationGrp =@pLocationGrp) st 
									on st.wAgentCodein = t.wAgentCodeIn
				Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
					  And t.wAgentCodeIn = @pAgentCodeIn
					  And (@pCompLst ='' Or lc.wCompNo is not null)
					  and st.wAgentCodeIn is null					-- Test 	 skip Month End Checking					
					  And rr.wRollTypeCode In ('C', 'MI')
					  -- 不包括海外 團 轉碼數
					  And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)    
					  --AND ISNULL(t.wShowType,'') in ('','BX')
					  AND ISNULL(t.wShowType,'') in ('')  -- A Play only
                      and rd.wCompNo in (Select wCompNo from #sLocCompList)
					  and exists (Select * from #sCompCurrencyLst where wCompNo=rd.wCompNo and wCurrCode=rd.wCurrCode)
				Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''),  t.wCurrCode, 
						t.wCardCode, lc.wDrinkGrp, t.wChipCode, t.wPlayType, isnull(rd.wIsMthInterestRoll,'N'), isnull(rd.wIsLocalCapital,'N'),
						rd.wFxRate
					Having sum(isnull(rr.wRollRatio,0)) <>0

	end
	else
	begin
		Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType , wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, 
								wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,'') as wTableType, 
					--(CASE WHEN t.wCardCode like '%R%' THEN 'RMB' ELSE 'HKD' END) as wCurr,
					t.wChipCode,
					t.wCurrCode as wCurr,
					t.wCardCode,
					sum(isnull(rr.wRollRatio,0)) as wRoll, lc.wDrinkGrp, 
					0 as wCommRate, 0 as wComm, '' as wShowType,
					isnull(rd.wIsMthInterestRoll, 'N') as wIsMthInterestRoll, 
					isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital,
					rd.wFxRate, '' as wRefNoBPlay
				From dbo.eRollTranDtl rd
					inner join #sLocCompList c on c.wCompNo= rd.wCompNo
					Left join #sCompList_Instant lc on lc.wCompNo= rd.wCompNo
					Left Join dbo.eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo				
					Left Join dbo.eRollTranDtlRatio rr on rr.wReferRID = rd.RowID			
					Left Join
						(Select wAgentCodeIn from dbo.eSettleTran 
							where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M' and wLocationGrp =@pLocationGrp) st on st.wAgentCodein = t.wAgentCodeIn
				Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
					  And t.wAgentCodeIn = @pAgentCodeIn
					  And (@pCompLst ='' Or lc.wCompNo is not null)
					  and st.wAgentCodeIn is null
					  And rr.wRollTypeCode In ('C','MI')
					  -- 不包括海外 團 轉碼數
					  And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign)    
					  --AND ISNULL(t.wShowType,'') in ('','BX')
					  AND ISNULL(t.wShowType,'') in ('')  -- A Play only
					  and exists (Select * from #sCompCurrencyLst where wCompNo=rd.wCompNo and wCurrCode=rd.wCurrCode)
				Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''),  t.wCurrCode, t.wCardCode, lc.wDrinkGrp, t.wChipCode, 
					isnull(rd.wIsMthInterestRoll,'N'), isnull(rd.wIsLocalCapital,'N'), rd.wFxRate
					Having sum(isnull(rr.wRollRatio,0)) <>0
		
	end

	
		/*
		;With cteRolling as (
			Select roll.wTranNo, sum(roll.wRolling) as wRolling 	
				From dbo.eBPlayTranSettle bps
					inner join dbo.eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
					inner join dbo.eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
					inner join dbo.eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
					inner join dbo.eRollTran rt on rt.wTranNo = rd.wTranNo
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
						and exists (Select * from #sCompCurrencyLst where wCompNo=rt.wCompNo and wCurrCode=rt.wCurrCode)
				Group by roll.wTranNo
		)	
		, 
		*/

	-- Recal B Play / BX 偷食 Commission
	;with cteBPlaySettle as (
		Select bps.RowID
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
				  And isnull(bpd.wCapitalType,'') In ('C','CM')
				  And ((ISNULL(rt.wShowType,'')='B' And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
				  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)		 
				Group by  bps.RowID
	)
	Insert into #sBPlayTranSettle (RowID, wBPlayAgentCodeIn, wSettleCurrCode, wCommRate, wCapitalCommission, wRefNo,
									wRollTranDtlRID, wRollTranYearMth, wSettleInstantTranNo, wType,
									wCompNo, wLocationGrp, wPlayType, wChipCode, wShowType, wCurrCode, wRolling, 
									wCommRate_B_BX, wCommission_Agent, wCommission_Other)
	Select	
		bps.RowID,
		bps.wBPlayAgentCodeIn, 
		bps.wSettleCurrCode,
		bp.wCompCommRate, 
		bps.wCapitalCommission,
		bps.wRefNo,
		bps.wRollTranDtlRID,		
		bps.wRollTranYearMth,
		bps.wSettleInstantTranNo,
		bps.wType,
		rt.wCompNo, lc.wLocationGrp, rt.wPlayType, rt.wChipCode, rt.wShowType, rt.wCurrCode, rt.wRolling,
		0 as wCommRate_B_BX,
		0 as wCommission_Agent,
		0 as wCommission_Other		
	From 
		eBPlayTranSettle bps
		 inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
		 inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID
		 inner join eBPlayTran bp on bp.wRefNo=bps.wRefNo  
		 inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
		 inner join eRollTran rt on rt.wTranNo = rd.wTranNo
		 inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo 
	where 
		bps.RowID in (Select RowID from cteBPlaySettle)

	update e set 
		wAgentCodeIn_Share=(case when e.wShowType='BX' then bpa.wAgentCodeIn else @sInstCardCodeIn end)
	from 
		#sBPlayTranSettle e
	inner join eBPlayTran bp on bp.wRefNo=e.wRefNo
	inner join eBPlayTranAgent bpa on bpa.wBPlayTranRID = bp.RowID
	where isnull(bpa.wAgentCodeIn,'')<>'' and bpa.wAgentCodeIn <> e.wBPlayAgentCodeIn

	if @pLocationGrp='mac01'	-- Assume only ONE Comm Rate in Macau
	begin	
		update e set 
			e.wCommRate_B_BX=c.wCommRate
		from 
			#sBPlayTranSettle e
		inner join 
			#sRateList c on c.wCompNo=e.wCompNo and c.wRollTypeCode ='C'
	end
	else
	begin
		update e set 
			e.wCommRate_B_BX=c.wCommRate/10000
		from 
			#sBPlayTranSettle e
		inner join 
			#sCommRateManilaLst c on 
				c.wLocationGrp=e.wLocationGrp 
				and c.wPlayType=e.wPlayType 
				and c.wChipCode =e.wChipCode 
				and c.wCurrCode =e.wCurrCode 
	end
   
	update e set  wCommission_Other =(wCapitalCommission - round((wCommRate_B_BX/(wCommRate/100)) * wCapitalCommission, 0, 1)),
				  wCommission_Agent =round((wCommRate_B_BX/(wCommRate/100)) * wCapitalCommission, 0, 1)
	from #sBPlayTranSettle e


	if isnull((Select count(*) from #sBPlayTranSettle where wCommission_Other<0),0)>0
	begin		
		set @sRtnStatus=''
		Select @sRtnStatus =COALESCE(@sRtnStatus+',', '')+wRefNo from #sBPlayTranSettle
		set @sRtnStatus=(case when left(@sRtnStatus,1)=',' then right(@sRtnStatus, len(@sRtnStatus)-1) else @sRtnStatus end)
		set @sRtnStatus ='Overdraw B/BX Play Settled Commission: '+ @sRtnStatus				
		goto ErrorHandle
	end

	-- replace the old commission
	update e set 
			wCapitalCommission =  wCommission_Agent
    from #sBPlayTranSettle e 

	
	-- B Play / BX 偷食
	;With cteBPlayComm as (
	   Select bpd.wCompNo, bps.wBPlayAgentCodeIn as wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END) as wRollTypeCode, 
		isnull(rt.wTableType,'') as wTableType, 
		--isnull(rt.wCustType,'N') as wCustType,
		isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, rd.wFxRateChip, 
		(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp, 
		isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital,
		rd.wFxRate as wFxRate, 
		isnull(rd.wIsMthInterestRoll,'N') as wIsMthInterestRoll, 
		isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, isnull(rt.wCardCode,'') as wCardCode,
		rt.wTranNo,
		rt.wRefNoBPlay
	   --From eBPlayTranSettle bps
		From #sBPlayTranSettle bps
		 inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
		 inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID   
		 inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
		 inner join eRollTran rt on rt.wTranNo = rd.wTranNo
		 inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
		 Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn		
		Where bps.wRollTranYearMth = @sYear + @sMonth 
		  And isnull(bps.wSettleInstantTranNo,'') =''
		  AND bps.wType='MTHCOMM'
		  And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
		  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
		  And isnull(bpd.wCapitalType,'') In ('C','CM')		 
		Group by bpd.wCompNo, bps.wBPlayAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
		   isnull(rt.wTableType,''), 
		   --isnull(rt.wCustType,'N'), 
		   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
		   isnull(rd.wIsLocalCapital,'N'), isnull(rd.wIsMthInterestRoll,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
		   rt.wTranNo,
		   rd.wFxRate,
		   rt.wRefNoBPlay
	  )
	  Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType, wPlayType, wChipCode,    wCurr,  wCardCode,   wRolling, wDrinkGrp, wIsLocalCapital, wIsMthInterestRoll,  
								wCommRate, wComm, wShowType, wFxRate, wRefNoBPlay)
	   Select bpc.wCompNo, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wCardCode, 
			--(bp.wRolling * bpc.wFxRateChip) as wRolling, 
			SUM(ertd.wRolling) AS wRollingRollTranDtl,
			bpc.wDrinkGrp, bpc.wIsLocalCapital, bpc.wIsMthInterestRoll,
		 bpc.wCommRate, 0 as wComm, bpc.wShowType, bpc.wFxRate, bpc.wRefNoBPlay		 
		from cteBPlayComm bpc
		inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
		INNER JOIN dbo.eRollTranDtl ertd ON bpc.wTranNo = ertd.wTranNo
		GROUP BY bpc.wCompNo, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wCardCode, bpc.wDrinkGrp,
				bpc.wIsLocalCapital, bpc.wCommRate, bpc.wShowType, bpc.wIsLocalCapital, bpc.wIsMthInterestRoll, bpc.wFxRate, bpc.wRefNoBPlay
	

	-- 分開B Play Rolling By Roll Type Code 
	--  C, MI
	;with cteRollTran as (
		Select 
			e.wRefNoBPlay, 
			sum((case when rr.wRollTypeCode='C' then  isnull(rr.wRollRatio, 0) else 0 end)) as wRoll_C,
			sum((case when rr.wRollTypeCode='MI' then isnull(rr.wRollRatio, 0) else 0 end)) as wRoll_MI
		from 
			#sRollList e
		inner join 
			eRollTran rt on rt.wRefNoBPlay=e.wRefNoBPlay and rt.wAgentCodeIn=e.wAgentCodeIn
		inner join 
			eRollTranDtl rd on rt.wTranNo=rd.wTranNo and rd.wAgentCodeIn=e.wAgentCodeIn
		inner join 
			eRollTranDtlRatio rr on rr.wReferRID=rd.RowID
		where 
			e.wShowType in ('B', 'BX')
			and rr.wRollTypeCode in ('C', 'MI')		
		group by 
			e.wRefNoBPlay
	)
	update e set 
		e.wRoll_C=rr.wRoll_C,
		e.wRoll_MI=rr.wRoll_MI	
	from 
		#sRollList e
	inner join 
		cteRollTran rr on rr.wRefNoBPlay=e.wRefNoBPlay
	

	-- 再更新B Play Commission 
	;With cteUpdBPlayComm as (
		Select bpd.wCompNo, bps.wBPlayAgentCodeIn as wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END) as wRollTypeCode, 
			isnull(rt.wTableType,'') as wTableType, 
			--isnull(rt.wCustType,'N') as wCustType,
			isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, rd.wFxRateChip, 
			(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp, 
			isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital, 
			rd.wFxRate as wFxRate,
			isnull(rd.wIsMthInterestRoll,'N') as wIsMthInterestRoll, 
			isnull(rt.wShowType, '') as wShowType, isnull(rt.wCardCode,'') as wCardCode,
			isnull(rt.wRefNoBPlay, '') as wRefNoBPlay		
		   --From eBPlayTranSettle bps
			 From #sBPlayTranSettle bps
			 inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
			 inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID   
			 inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
			 inner join eRollTran rt on rt.wTranNo = rd.wTranNo
			 inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
			 Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn		
			Where bps.wRollTranYearMth = @sYear + @sMonth 
			  And isnull(bps.wSettleInstantTranNo,'') =''
			  AND bps.wType='MTHCOMM'
			  And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
			  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
			  And isnull(bpd.wCapitalType,'') In ('C','CM')		 
			Group by bpd.wCompNo, bps.wBPlayAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
			   isnull(rt.wTableType,''), 
			   --isnull(rt.wCustType,'N'), 
			   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
			   isnull(rd.wIsLocalCapital,'N'), isnull(rd.wIsMthInterestRoll,'N'), isnull(rt.wShowType, ''), isnull(rt.wCardCode,''), rd.wFxRate, rt.wRefNoBPlay		   
	)
	update e
		set e.wComm=bpc.wComm
	from #sRollList e
			inner join cteUpdBPlayComm bpc on 
					bpc.wCompNo = e.wCompNo 
				and bpc.wRollTypeCode = e.wRollTypeCode
				and bpc.wTableType =e.wTableType
				and bpc.wChipCode = e.wChipCode
				and bpc.wCurr  = e.wCurr
				and bpc.wCardCode =e.wCardCode		
				and bpc.wShowType =e.wShowType 
				and bpc.wPlayType =e.wPlayType
				and bpc.wIsMthInterestRoll =e.wIsMthInterestRoll
				and bpc.wIsLocalCapital =e.wIsLocalCapital
				and bpc.wFxRate=e.wFxRate
				and bpc.wRefNoBPlay=e.wRefNoBPlay
	where e.wShowType in ('B', 'BX')


	-- Calculate each of Type of Rolling by Ratio
	update e set
		e.wRoll_C_Comm= round(((e.wComm * e.wRoll_C)/(e.wRoll_C +e.wRoll_MI)), 4, 0)
	from #sRollList e
	where e.wShowType in ('B', 'BX')
			and e.wRolling<>0

	update e set
		e.wRoll_MI_Comm = (e.wComm -  e.wRoll_C_Comm)
	from 
		#sRollList e
	where 
		e.wShowType in ('B', 'BX')
	----------------------------------------------------

	/*
	;with cteBPlayComm as (
		
		Select bpd.wCompNo, bpd.wAgentCodeIn,  'C' as wRollTypeCode, 
			isnull(rt.wTableType,'') as wTableType, rt.wChipCode, rt.wCardCode, bpd.wCapitalCurrCode as wCurr, sum(r.wRolling) as wRolling,  rd.wFxRateChip, bps.wCommRate, 
			sum(isnull(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp, 
			isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, rt.wPlayType, 
			isnull(rd.wIsMthInterestRoll,'N') as wIsMthInterestRoll, 
			isnull(rd.wIsLocalCapital, 'N') as wIsLocalCapital, bps.wRefNo
			From dbo.eBPlayTranSettle bps
				inner join dbo.eRollTran r on r.wRefNoBPlay = bps.wRefNo
				inner join dbo.eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				inner join dbo.eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
				inner join dbo.eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
				inner join dbo.eRollTran rt on rt.wTranNo = rd.wTranNo			
				inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
			--	inner join cteRolling roll on roll.wTranNo=rt.wTranNo
				Left Join mAgent m with (nolock) on m.wAgentCodeIn = rt.wAgentCodeIn			
			Where bps.wRollTranYearMth = @sYear + @sMonth 
					And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
					And (rt.wAgentCodeIn = @pAgentCodeIn)
					And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
						 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
					And isnull(bpd.wCapitalType,'') In ('C','CM')		-- CASH Only
					And isnull(bps.wSettleInstantTranNo,'')=''
					And isnull(bps.wCapitalCommission,0)<>0
					and exists (Select * from #sCompCurrencyLst where wCompNo=rt.wCompNo and wCurrCode=rt.wCurrCode)					
			Group by bpd.wCompNo, bpd.wAgentCodeIn, 
						isnull(rt.wTableType,''), rt.wChipCode,  rt.wCardCode, bpd.wCapitalCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, isnull(rt.wShowType, ''), 
						bpd.wBPlayTranRID, rt.wPlayType,
						isnull(rd.wIsMthInterestRoll,'N'), isnull(rd.wIsLocalCapital,'N'), bps.wRefNo
						
	)
	--Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType , wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital)
		Select bpc.wCompNo, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType, bpc.wChipCode, bpc.wCurr, bpc.wCardCode, (bpc.wRolling * bpc.wFxRateChip) as wRolling, bpc.wDrinkGrp,  
				bpc.wCommRate, bpc.wComm, bpc.wShowType, bpc.wPlayType, bpc.wIsMthInterestRoll, bpc.wIsLocalCapital, bpc.wRefNo
			from cteBPlayComm bpc
			inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
			order by bpc.wRefNo
	*/

	if isnull((Select sum(wComm) from #sRollList where wShowType in ('B', 'BX')),0)>0
	begin
		insert into #sBPlaySettleTranRID (wRID)
			Select bps.RowID
				 --From eBPlayTranSettle bps
				 from #sBPlayTranSettle bps
				 inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				 inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID   
				 inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
				 inner join eRollTran rt on rt.wTranNo = rd.wTranNo
				 inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
				 Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn		
				Where bps.wRollTranYearMth = @sYear + @sMonth 
				  And isnull(bps.wSettleInstantTranNo,'') =''
				  AND bps.wType='MTHCOMM'
				  And isnull(bpd.wCapitalType,'') In ('C','CM')
				  And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
				  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)		 
				Group by  bps.RowID, bpd.wCompNo, bps.wBPlayAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
				   isnull(rt.wTableType,''), 
				   --isnull(rt.wCustType,'N'), 
				   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
				   isnull(rd.wIsLocalCapital,'N'), isnull(rd.wIsMthInterestRoll,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
				   rd.wFxRate
			
			Select @sBPlaySettleRIDLst =COALESCE(@sBPlaySettleRIDLst+ ',', '')+cast(wRID as varchar) from #sBPlaySettleTranRID	
			set @sBPlaySettleRIDLst =isnull(@sBPlaySettleRIDLst,'')

		-- 再新重整 Roll Type Code
		update e set 
			wRollTypeCode=''
		from 
			#sRollList e
		where 
			e.wShowType in ('B', 'BX')

		-- 分開變為Detail 
		Insert into #sRollList (wCompNo, wAgentCodeIn , wRollTypeCode , wTableType, wPlayType, wChipCode,    wCurr,  wCardCode,   wRolling, wDrinkGrp, wIsLocalCapital, wIsMthInterestRoll,  
								wCommRate, wComm, wShowType, wFxRate, wRefNoBPlay)
			Select 
				wCompNo, wAgentCodeIn , 'C' as wRollTypeCode , wTableType, wPlayType, wChipCode, wCurr,  wCardCode,  e.wRoll_C as wRolling, wDrinkGrp, wIsLocalCapital, wIsMthInterestRoll,  
								wCommRate, e.wRoll_C_Comm as wComm, wShowType, wFxRate, wRefNoBPlay
			from 
				#sRollList e
			where  
				e.wShowType in ('B', 'BX')
				and e.wRoll_C<>0
			
			union all
			Select 
				wCompNo, wAgentCodeIn , 'MI' as wRollTypeCode , wTableType, wPlayType, wChipCode, wCurr,  wCardCode, e.wRoll_MI as wRolling, wDrinkGrp, wIsLocalCapital, wIsMthInterestRoll,  
								wCommRate, e.wRoll_MI_Comm as wComm, wShowType, wFxRate, wRefNoBPlay
			from 
				#sRollList e
			where 
				e.wShowType in ('B', 'BX')
				and e.wRoll_MI<>0 
		
		-- Remove Old 		
		delete from #sRollList where wRollTypeCode='' and wShowType in ('B', 'BX')


		/*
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
				  And isnull(bpd.wCapitalType,'') In ('C','CM')
				  And ((ISNULL(rt.wShowType,'')='B' And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
				  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)		 
				Group by  bps.RowID, bpd.wCompNo, bps.wBPlayAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
				   isnull(rt.wTableType,''), 
				   --isnull(rt.wCustType,'N'), 
				   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
				   isnull(rd.wIsLocalCapital,'N'), isnull(rd.wIsMthInterestRoll,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,'')
			    for xml auto, ELEMENTS)
	 */
			/*(Select bps.RowID 
				From dbo.eBPlayTranSettle bps
					inner join dbo.eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
					inner join dbo.eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
					inner join dbo.eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
					inner join dbo.eRollTran rt on rt.wTranNo = rd.wTranNo
					inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
					Left Join mAgent m with (nolock) on m.wAgentCodeIn = rt.wAgentCodeIn			
				Where bps.wRollTranYearMth = @sYear + @sMonth 
						And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
						And (rt.wAgentCodeIn = @pAgentCodeIn)
						And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
							 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
						And isnull(bpd.wCapitalType,'') In ('C','CM')		-- CASH Only
						And isnull(bps.wSettleInstantTranNo,'')=''
						And isnull(bps.wCapitalCommission,0)<>0
						and exists (Select * from #sCompCurrencyLst where wCompNo=rt.wCompNo and wCurrCode=rt.wCurrCode)			
				Group by bpd.wCompNo, bpd.wAgentCodeIn, 
							isnull(rt.wTableType,''), rt.wChipCode,  rt.wCardCode, bpd.wCapitalCurrCode, 
							rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, isnull(rt.wShowType, ''), 
							bpd.wBPlayTranRID, bps.RowID,
							isnull(rd.wIsMthInterestRoll,'N'), isnull(rd.wIsLocalCapital,'N') 
							
							for xml auto, ELEMENTS)*/
			--set @sBPlaySettleRIDLst= replace(replace(replace(@sBPlaySettleRIDLst,'</RowID></bps><bps><RowID>',','), '<bps><RowID>',''), '</RowID></bps>','')
	end
	---------------------------------------------------------------------
	-- Check B Play Instant Card
	if @pCreateRec ='Y' and isnull(@pInstantCardCodeInBPlay,'')='' 
			and isnull((Select count(*) from #sRollList where wShowType in ('B', 'BX') and wComm<>0),0)>0
	begin
		set @sRtnStatus ='Missing  B Play Instant Card'				
		goto ErrorHandle
	end
	--
	--Select * from #sRollList 
	-----------------------------------------------------
	update r set wDrinkGrp=c.wDrinkGrp  
	from #sRollList r
	inner join #sLocCompList c on c.wCompNo=r.wCompNo

	
 ---- if oversea 
	IF @sIsOversea = 'Y' BEGIN
		-- Find Settle List which is settle at HKD
		;With cteAgentList as (
			Select distinct wAgentCodeIn From #sRollList
		 	union all
			Select distinct wAgentCodeIn From #sBFDrinkList
		    union all
			Select distinct wAgentCodeIn From #sExpList
		)
		Insert into #sAgentSettleAtHKDList
			Select c.wAgentCodeIn, v.wSettleCurrCode
				From (Select distinct wAgentCodeIn From cteAgentList) c
				inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode from dbo.eSettleItemSetV2 v 
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							  And v.wType = 'I' And v.wCompNo = @sDefaultMainCompNo And v.wRollTypeCode = 'C'
							  And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn
				Group by c.wAgentCodeIn, v.wSettleCurrCode
			
		-- if oversea, need to find the Real Expense base on Settle CurrCode (no use now, all expense need not calculate using currency ratio)
		Update e Set wSettleCurrCode = v.wSettleCurrCode,
					 wExpShare = e.wExpShare,
					 wExpNonShare = e.wExpNonShare
					 --wExpShare = (CASE WHEN v.wSettleCurrCode is null THEN e.wExpShare
						--			   WHEN v.wSettleCurrCode = 'HKD' THEN round(e.wExpShare * isnull(e.wFxRateHKD,1) / isnull(@sFxRate_ForeignToHKD,1), 0)
						--			   WHEN v.wSettleCurrCode = 'RMB' THEN round(e.wExpShare * isnull(e.wFxRateRMB,1) / isnull(@sFxRate_ForeignToRMB,1), 0)
						--		  ELSE e.wExpShare END),
					 --wExpNonShare = (CASE WHEN v.wSettleCurrCode is null THEN e.wExpNonShare
						--			   WHEN v.wSettleCurrCode = 'HKD' THEN round(e.wExpNonShare * isnull(e.wFxRateHKD,1) / isnull(@sFxRate_ForeignToHKD,1), 0)
						--			   WHEN v.wSettleCurrCode = 'RMB' THEN round(e.wExpNonShare * isnull(e.wFxRateRMB,1) / isnull(@sFxRate_ForeignToRMB,1), 0)
						--		     ELSE e.wExpNonShare END)
			From #sExpList e
				inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode from dbo.eSettleItemSetV2 v 
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							  And v.wType = 'I' And v.wCompNo = @sDefaultMainCompNo And v.wRollTypeCode = 'C'
							  And wSettleCurrCode is not null) v
					on e.wAgentCodeIn = v.wagentCodeIn
	---- if oversea is Y, then Add Macau 共用 drink to list
		
	END
	/*---------------------------------------------
	  -- 用其他區 BF 積分 去扣減Expense, 但有條件
	*/------------------------------------------------------
	IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') BEGIN
			--Declare @sDeductRatio numeric(18,4) = (1/1.25);
			--Declare @sGlobalPointFxRateCNY numeric(12,6)
		
		-- Preset Rules	
		insert into #sBFDrinkListByLocation (wLocationGrp_Local, wLocationGrp_Ext, wCurrCode, wRatio, wPriority, wToCurrCde)
			select 'mac01'	,	'philip01',	'HKD'	,	1	,	1	,	'HKD'
			union all
			select 'mac01'	,	'philip01',	'CNY'	,	1	,	2	,	'HKD'
			union all
			select 'mac01'	,	'philip01',	'PHP'	,	1	,	3	,	'HKD'
			union all
			select 'mac01'	,	'philip02',	'HKD'	,	1	,	1	,	'HKD'
			union all
			select 'mac01'	,	'philip02',	'CNY'	,	1	,	2	,	'HKD'
			union all
			select 'mac01'	,	'philip02',	'PHP'	,	1	,	3	,	'HKD'
			union all
			select 'philip01',	'mac01'	,	'CNY'	,	1	,	1	,	'PHP'
			union all
			select 'philip01',	'mac01'	,	'HKD'	,	1	,	2	,	'PHP'
			union all
			select 'philip02',	'mac01'	,	'CNY'	,	1	,	1	,	'PHP'
			union all
			select 'philip02',	'mac01'	,	'HKD'	,	1	,	2	,	'PHP'
			union all
			select 'kor01',		'mac01'	,	'CNY'	,	0.8	,	1	,	'KRW'
			union all
			select 'kor01',		'mac01'	,	'HKD'	,	0.8	,	2	,	'KRW'
			union all
			select 'kor01',		'philip01'	,'CNY'	,	0.8	,	3	,	'KRW'
			union all
			select 'kor01',		'philip01'	,'HKD'	,	0.8	,	4	,	'KRW'
			union all
			select 'kor01',		'philip01'	,'PHP'	,	0.8	,	5	,	'KRW'
			union all
			select 'kor01',		'philip02'	,'CNY'	,	0.8	,	3	,	'KRW'
			union all
			select 'kor01',		'philip02'	,'HKD'	,	0.8	,	4	,	'KRW'
			union all
			select 'kor01',		'philip02'	,'PHP'	,	0.8	,	5	,	'KRW'
			union all
			select 'aust01'	,	'mac01',	'CNY'	,	0.8	,	1	,	'AUD'
			union all
			select 'aust01'	,	'mac01'	,	'HKD'	,	0.8	,	2	,	'AUD'
			union all
			select 'aust01'	,	'philip01'	,'CNY'	,	0.8	,	3	,	'AUD'
			union all
			select 'aust01'	,	'philip01'	,'HKD'	,	0.8	,	4	,	'AUD'
			union all
			select 'aust01'	,	'philip01'	,'PHP'	,	0.8	,	5	,	'AUD'
			union all
			select 'aust01'	,	'philip02'	,'CNY'	,	0.8	,	3	,	'AUD'
			union all
			select 'aust01'	,	'philip02'	,'HKD'	,	0.8	,	4	,	'AUD'
			union all
			select 'aust01'	,	'philip02'	,'PHP'	,	0.8	,	5	,	'AUD'
						
		update b
			set b.wLocation_Ext=c.wLocation
		from 
			#sBFDrinkListByLocation b
		inner join 
			dbo.mCompany c with (nolock) on c.wLocationGrp=b.wLocationGrp_Ext

		
		
			
		delete from #sCurrListTmp 
		insert into #sCurrListTmp 
			EXEC dbo.spqGetCurrList '', @sCompCurrCode, @pYearMth, ''
		

		Insert into #sBFDrinkList (wBFDrinkRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, 
									wBFDrinkShareSettle, wBFDrinkNonShareSettle,  wBFDRinkShareToCash, wBFDRinkNonShareToCash, 
									wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
									wBFDrinkShare_Org, wBFDrinkNonShare_Org, wSettleSeqNo, wCurFxRate, wCurFxRateDivide) 
			Select e.RowID, (CASE WHEN lc.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) as wCompNo, 
					e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
					--round((CASE WHEN lc.wDrinkGrp = 0 THEN (isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0)) ELSE 0 END) * curr.wFxRate * bf.wRatio , 4, 1) as wBFDrinkShare,
					--round((CASE WHEN lc.wDrinkGrp = 1 THEN (isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0)) ELSE 0 END) * curr.wFxRate * bf.wRatio , 4, 1) as wBFDrinkNonShare, 
					round((CASE WHEN lc.wDrinkGrp = 0 THEN (isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0)) ELSE 0 END) , 4, 1) as wBFDrinkShare,
					round((CASE WHEN lc.wDrinkGrp = 1 THEN (isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0)) ELSE 0 END) , 4, 1) as wBFDrinkNonShare, 
					0 ,0, 0,0, lc.wDrinkGrp, 0 as wSettleRID,'' as wAllowToUse,
					lc.wCurrCode as wDrinkCurr, 1 as wGlobalUse, 
					curr.wFxRate as wPointFxRate, bf.wRatio as wDeductRatio, 
					((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
					((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,
					bf.wPriority as wSettleSeqNo,
					1, 1
				From dbo.eBFTran e
					inner join dbo.mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
					inner Join (  Select c.*
									from 
										dbo.mCompany c
									inner join 
										(	Select 
												wLocation_Ext 
												from 
												#sBFDrinkListByLocation 
												where 
												wLocationGrp_Local=@pLocationGrp 
												group by 
												wLocation_Ext
										) b on b.wLocation_Ext=c.wLocation
									Where c.wStatus='A'																						
								) lc on lc.wCompNo = e.wCompNo							
					inner join #sBFDrinkListByLocation bf on bf.wLocationGrp_Ext=lc.wLocationGrp and bf.wCurrCode=e.wCurrCode and bf.wLocationGrp_Local=@pLocationGrp
					inner Join dbo.mAgent a with (nolock) on a.wAgentCodeIn = e.wAgentCodeIn
					inner join #sCurrListTmp curr on curr.wCurr = e.wCurrCode
				Where lc.wDrinkGrp = 0
					And (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
					And (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !=''And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))						
					And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
					And e.wExpirePeriod >= @sYear+@sMonth
					And e.wAgentCodeIn=@pAgentCodeIn				
		
			-- For To HKD Currency
			if (@sCompCurrCode!='HKD')
			begin
				insert into #sCurrListTmp 
					EXEC dbo.spqGetCurrList '', 'HKD', @pYearMth, ''
			end
			update bf set
				bf.wCurFxRate_InHKD =curr.wFxRate, 
				bf.wCurFxRateDivide_InHKD=curr.wFxRateDivide				
			from 
				#sBFDrinkList bf
			inner join 
				#sCurrListTmp curr on  curr.wCurr=bf.wCurrCode and curr.wToCurr ='HKD'
			where 
				bf.wGlobalUse = 1 and curr.wToCurr ='HKD'

		--test				
		--select * from #sBFDrinkList

			/*		
			if (@sLocationGrpSet like '%'+@pLocationGrp+'%')  -- Manila region will be 1:1
			begin
				set @sDeductRatio = 1				
			end
			if @pGlobalPointFxRate=0
			begin
				delete from #sCurrListTmp 
				insert into #sCurrListTmp 
					EXEC dbo.spqGetCurrList 'HKD', @sCompCurrCode, @pYearMth, ''
				Select Top 1 @pGlobalPointFxRate=wFxRate from #sCurrListTmp
			end
			set @pGlobalPointFxRate=isnull(@pGlobalPointFxRate,0)

			-- Handle CNY case:
			--select Top 1  @sGlobalPointFxRateCNY=wFxRateDivide from #sCurrList where wCurr='CNY' and wToCurr=@sCompCurrCode
			
			set @sGlobalPointFxRateCNY=isnull(@sGlobalPointFxRateCNY,0)		
			if @sGlobalPointFxRateCNY=0
			begin
				delete from #sCurrListTmp 
				insert into #sCurrListTmp 
					EXEC dbo.spqGetCurrList 'CNY', @sCompCurrCode, @pYearMth, ''
				Select Top 1 @sGlobalPointFxRateCNY=wFxRate from #sCurrListTmp
				set @sGlobalPointFxRateCNY=isnull(@sGlobalPointFxRateCNY,0)	
			end			
	
			---
			Insert into #sBFDrinkList (wBFDrinkRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, 
									  wBFDrinkShareSettle, wBFDrinkNonShareSettle,  wBFDRinkShareToCash, wBFDRinkNonShareToCash, 
									  wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
										wBFDrinkShare_Org, wBFDrinkNonShare_Org, wSettleSeqNo, wCurFxRate, wCurFxRateDivide) 
				Select e.RowID, (CASE WHEN lc.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) as wCompNo, 
						e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
						round((CASE WHEN lc.wDrinkGrp = 0 THEN (isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0)) ELSE 0 END) * 
												(case when e.wCurrCode='HKD' then @pGlobalPointFxRate else @sGlobalPointFxRateCNY end) * @sDeductRatio, 0,1) as wBFDrinkShare,
						round((CASE WHEN lc.wDrinkGrp = 1 THEN (isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0)) ELSE 0 END) * 
												(case when e.wCurrCode='HKD' then @pGlobalPointFxRate else @sGlobalPointFxRateCNY end) * @sDeductRatio, 0,1) as wBFDrinkNonShare, 
						0 ,0, 0,0, lc.wDrinkGrp, 0 as wSettleRID,'' as wAllowToUse,
						lc.wCurrCode as wDrinkCurr, 1 as wGlobalUse, 
						(case when e.wCurrCode='HKD' then @pGlobalPointFxRate else @sGlobalPointFxRateCNY end) as wPointFxRate, @sDeductRatio as wDeductRatio, 
						((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
						((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,
						(CASE WHEN e.wCurrCode=@sCompCurrCode then 0 else 1 end) as wSettleSeqNo,
						1, 1
					From dbo.eBFTran e
						inner join dbo.mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
						inner Join (Select * from dbo.mCompany Where wLocationGrp='mac01') lc on lc.wCompNo = e.wCompNo	
						inner Join dbo.mAgent a with (nolock) on a.wAgentCodeIn = e.wAgentCodeIn						
					Where lc.wDrinkGrp = 0
						And (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
						And (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !=''And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))						
						And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
						And e.wExpirePeriod >= @sYear+@sMonth
						And e.wAgentCodeIn=@pAgentCodeIn				
				*/
		END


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
								wCommCurrToLocal_Org, wComm_A_Play_Org, wComm_B_Play_Org, wComm_BX_Play_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay,
								wMI_Roll_A_Play, wMI_Roll_B_Play, wMI_Roll_BX_Play)
		Select r.wCompNo, r.wAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode,
				@sLocationCurrCode as wCurrCodeLocal, 
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDaily END),0)) as wFxRateCurrToLocal,
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivideDaily END),0)) as wFxRateDivideCurrToLocal, 
				sum(r.wRolling), max(isnull(ra.wCommRate,0)), max(isnull(ra.wDrinkRate,0)),
				--sum(r.wRolling) * isnull(max(ra.wCommRate),0) as wCommOrg,
				sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else r.wComm end)) as wCommOrg, -- Edit by Mark 2015/07/19
				sum((CASE WHEN m.wDrinkGrp = 0 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
				sum((CASE WHEN m.wDrinkGrp = 1 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,				
				--round((sum(r.wRolling) * isnull(max(ra.wCommRate),0)) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
				round(sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm,
				round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) 
						 * isnull(max(cu.wFxRateDaily),1) / isnull(max(cu.wFxRateDivideDaily),1),0) as wDrinkShare,
				round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0))
						 * isnull(max(cu.wFxRateDaily),1) / isnull(max(cu.wFxRateDivideDaily),1),0) as wDrinkNonShare,				 			
				r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
				null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, r.wPlayType,
				sum((case when r.wShowType='' and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_A_Play,
				sum((case when r.wShowType='B' and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_B_Play,
				sum((case when r.wShowType='BX' and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_BX_Play,
				round(sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_A_Play,
				round(sum((case when r.wShowType='B' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_B_Play,
				round(sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_BX_Play,
				sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivideDaily),1) as wCommCurrToLocal_Org,
				sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_A_Play_Org,
				sum((case when r.wShowType='B' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_B_Play_Org,
				sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_BX_Play_Org,
				r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRate, r.wRefNoBPlay,
				sum((case when r.wShowType='' and r.wRollTypeCode='MI' then r.wRolling else 0 end)) as wMI_Roll_A_Play,
				sum((case when r.wShowType='B' and r.wRollTypeCode='MI'  then r.wRolling else 0 end)) as wMI_Roll_B_Play,
				sum((case when r.wShowType='BX' and r.wRollTypeCode='MI' then r.wRolling else 0 end)) as wMI_Roll_BX_Play 
			From #sRollList r
				LEFT Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''  
								and ra.wChipCode=r.wChipCode
								and ra.wCurrCode=r.wCurr 
								and ra.wPlayType=r.wPlayType
				inner Join #sLocCompList m on m.wCompNo = r.wCompNo
				Left Join #sCurrList cu on cu.wCurr = r.wCurr and cu.wToCurr =@sLocationCurrCode 
			--Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wCurr, m.wDrinkGrp
			Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, 
						r.wCardCode, r.wDrinkGrp, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRate, r.wRefNoBPlay 
		
			-- Checking Commission Setting Missing for Rolling
			/*
			set @sCountRateSet=isnull((Select count(*)
										from #sRollList r
											left  Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode 
															and r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''  
															and ra.wChipCode=r.wChipCode
															and ra.wCurrCode=r.wCurr 
															and ra.wPlayType=r.wPlayType
											where ra.wRowId is null),0)
			*/

			set @sCountRateSet=isnull((Select count(*)
										from #sRollList r
											LEFT JOIN dbo.mCompany mc ON r.wCompNo = mc.wCompNo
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
								wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, 
								wC_Roll_A_Play, wC_Roll_B_Play, wC_Roll_BX_Play, 
								wComm_A_Play, wComm_B_Play, wComm_BX_Play,
								wCommCurrToLocal_Org, wComm_A_Play_Org, wComm_B_Play_Org, wComm_BX_Play_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay,
								wMI_Roll_A_Play, wMI_Roll_B_Play, wMI_Roll_BX_Play)
		Select r.wCompNo, r.wAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode,
				@sLocationCurrCode as wCurrCodeLocal, 
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDaily END),0)) as wFxRateCurrToLocal,
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivideDaily END),0)) as wFxRateDivideCurrToLocal, 
				sum(r.wRolling), max(isnull(ra.wCommRate,0)), max(isnull(ra.wDrinkRate,0)),
				--sum(r.wRolling) * isnull(max(ra.wCommRate),0) as wCommOrg,
				sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else r.wComm end)) as wCommOrg,
				sum((CASE WHEN m.wDrinkGrp = 0 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
				sum((CASE WHEN m.wDrinkGrp = 1 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,				
				--round((sum(r.wRolling) * isnull(max(ra.wCommRate),0)) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
				round(sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm,
				round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) 
						 * isnull(max(cu.wFxRateDaily),1) / isnull(max(cu.wFxRateDivideDaily),1),0) as wDrinkShare,
				round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0))
						 * isnull(max(cu.wFxRateDaily),1) / isnull(max(cu.wFxRateDivideDaily),1),0) as wDrinkNonShare,				 			
				r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
				null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
				sum((case when r.wShowType='' and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_A_Play,
				sum((case when r.wShowType='B' and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_B_Play,
				sum((case when r.wShowType='BX' and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_BX_Play,
				round(sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_A_Play,
				round(sum((case when r.wShowType='B' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_B_Play,
				round(sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_BX_Play,
				sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivideDaily),1) as wCommCurrToLocal_Org,
				sum((case when r.wShowType='' then (r.wRolling * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_A_Play_Org,
				sum((case when r.wShowType='B' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_B_Play_Org,
				sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_BX_Play_Org,
				r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRate, r.wRefNoBPlay,
				sum((case when r.wShowType='' and r.wRollTypeCode='MI' then r.wRolling else 0 end)) as wMI_Roll_A_Play,
				sum((case when r.wShowType='B' and r.wRollTypeCode='MI'  then r.wRolling else 0 end)) as wMI_Roll_B_Play,
				sum((case when r.wShowType='BX' and r.wRollTypeCode='MI' then r.wRolling else 0 end)) as wMI_Roll_BX_Play  
			From #sRollList r
				inner  Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''
				inner Join #sLocCompList m on m.wCompNo = r.wCompNo
				Left Join #sCurrList cu on cu.wCurr = r.wCurr and cu.wToCurr =@sLocationCurrCode 
			--Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wCurr, m.wDrinkGrp
			Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, r.wCardCode, r.wDrinkGrp, r.wChipCode, 
						r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRate, r.wRefNoBPlay
			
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

	--

	-- Update HKD Settle's FxRate when there is HKD record
	Update cd Set wSettleCurrCode='HKD', wFxRateCurrToHKD=isnull(cu.wFxRateDaily, 1), wFxRateDivideCurrToHKD=isnull(cu.wFxRateDivideDaily, 1)
		From #sCommListDtl cd
			Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = cd.wAgentCodeIn
			inner Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'



	IF @sPaidByHKD ='Y' 
	BEGIN
		Update cd Set wSettleCurrCode='HKD', wFxRateCurrToHKD=1, wFxRateDivideCurrToHKD=1
			From #sCommListDtl cd
				Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = cd.wAgentCodeIn				
			where cd.wCurrCodeLocal=@sLocationCurrCode and cd.wCurr ='HKD'
	END
				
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
							wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommCurrToLocal_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)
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
						sum(r.wCommCurrToLocal_Org) as wCommCurrToLocal_Org, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay
					From #sCommListDtl r
					Where r.wAgentCodeIn is not null							
					Group by r.wCompNo, r.wDrinkGrp, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode, r.wCurrCodeLocal, 
							 r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD, 
							 r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay




--Select * from #sCommListDtl;		
--select * from #sCommList order by wAgentCodeIn;return;
/********************/

	---------------------------------------------------------------------------------
	-- Add Record which have (BF Drink, Exp) but no Rolling
	if (@pMode <>'')
		begin	
			Insert into #sCommList (wCompNo, wAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode,
							wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
							wRolling, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
							wComm, wDrinkShare,wDrinkNonShare,	
							wCommExpSettle,	wCommBFExpSettle, wCommPenaltySettle,
    						wDrinkShareSettle, wDrinkNonShareSettle, 
							wDrinkShare_NegativeRemain, wDrinkNonShare_NegativeRemain,
    						wDrinkToCash, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, 
							wDrinkGrp, wAllowToUse, 
							wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommCurrToLocal_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)
				Select b.wCompNo, b.wAgentCodeIn , 'C' as wRollTypeCode, '' as wTableType, '' as wChipCode, @sLocationCurrCode as wCurrCode, '' as wCardCode,
						@sLocationCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, 
						0 as wRolling, 0 as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,
						0 as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare,
						0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 
						0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
						0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
						0 as wDrinkToCash, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
						0 as wDrinkGrp, '' as wAllowToUse, 
						(CASE WHEN s.wAgentCodeIn is not null THEN 'HKD' ELSE null END) as wSettleCurrCode,
						(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRateDaily ELSE null END) as wFxRateCurrToHKD, 
						(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRateDivideDaily ELSE null END) as wFxRateDivideCurrToHKD,
						0 as wCommCurrToLocal_Org,
						'N' as wIsMthInterestRoll, 
						'N' as wIsLocalCapital,
						0 as wFxRateRoll,
						'' as wRefNoBPlay
				From 
					(Select distinct wCompNo, wAgentCodeIn From #sBFDrinkList
						union all
					 Select distinct wCompNo, wAgentCodeIn From #sExpList) as b
					Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = b.wAgentCodeIn
					Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = @sLocationCurrCode And cu.wToCurr = 'HKD'
					Left Join #sCommList r on r.wAgentCodeIn=b.wAgentCodeIn
				Where r.wAgentCodeIn is null
		end	

	if (@pMode='')			 
		--goto SkipHdle




	--------------------------------------------------------------------------------------	
	/***************************************************
	Step 01 -> negative Card Expense Clear positive card Expense
	****************************************************/
	-- Process  negative Card Expense Clear positive card Expense
	Declare @sGExpRid bigint, @sGExpCompNo int, @sGExpAgentCodeIn varchar(14), @sGExpShare NUMERIC(18,4), @sGExpNonShare NUMERIC(18,4)
	Declare @sExpRid bigint, @sExpCompNo int, @sExpAgentCodeIn varchar(14), @sExpShare NUMERIC(18,4)
	Declare @sExpNonShare NUMERIC(18,4), @sExpDrinkGrp int
	Declare @sGExpShareRemain NUMERIC(18,4), @sGExpNonShareRemain NUMERIC(18,4), @sGExpDrinkGrp int
	---

 

	DECLARE gexp_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where wFreeExp='N' And wExpGroup ='UOE' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp
		)		
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wExpShare - b.wExpShareSettle), 
				(b.wExpNonShare - b.wExpNonShareSettle), b.wDrinkGrp 
			From #sExpList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp
			Where b.wFreeExp='N' And wExpGroup = 'UOE' And round(b.wExpShare+ b.wExpNonShare- b.wExpShareSettle- b.wExpNonShareSettle,0)<0
	OPEN gexp_cursor;
	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sGExpShareRemain = @sGExpShare * -1;
		Set @sGExpNonShareRemain = @sGExpNonShare * -1;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), 
					(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp 
				From #sExpList e
				Where wFreeExp='N' And wExpGroup = 'UOE' And wAgentCodeIn = @sGExpAgentCodeIn And wDrinkGrp = @sGExpDrinkGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0 
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) BREAK;
			IF (@sGExpShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sGExpShareRemain >= @sExpShare)
				BEGIN
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;					
					Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sExpShare * -1) Where wRID = @sGExpRid;
					--select 1, @sExpShare, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
					SET @sGExpShareRemain = @sGExpShareRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sGExpShareRemain Where wRID = @sExpRid;
					Update #sExpList Set wExpShareSettle = wExpShareSettle +(@sGExpShareRemain * -1) Where wRID = @sGExpRid;
					--select 2, @sGExpShareRemain, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
					SET @sGExpShareRemain = 0;					
				END				
			END
			---
			IF (@sGExpNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sGExpNonShareRemain >= @sExpNonShare)
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sExpNonShare*-1) Where wRID = @sGExpRid;
					--Select 3, @sGExpNonShareRemain, @sGExpCompNo
					SET @sGExpNonShareRemain = @sGExpNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sGExpNonShareRemain Where wRID = @sExpRid;
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sGExpNonShareRemain*-1) 
						Where wRID = @sGExpRid;
					--Select 4, @sGExpNonShareRemain, @sGExpCompNo
					SET @sGExpNonShareRemain = 0;
				END	
			END		

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp
	END;
	CLOSE gexp_cursor;
	DEALLOCATE gexp_cursor;
-- Select * from #sExpList  Order by wAgentCodeIn; return;	
/********************/


	--------------------------------------------------------------------------------------	
	/***************************************************
	Step 02 -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
	****************************************************/
	-- Process Free Expense (送Expense)	(Settle use negative value)
	-- use negative deduct ExpGroup='' (deduct 飛房)
	---
	DECLARE gexp_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where wFreeExp='N' And wExpGroup != 'UOE' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp
		)		
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wExpShare - b.wExpShareSettle), 
				(b.wExpNonShare - b.wExpNonShareSettle), b.wDrinkGrp 
			From #sExpList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp
			Where b.wFreeExp='Y' And round(b.wExpShare+ b.wExpNonShare- b.wExpShareSettle- b.wExpNonShareSettle,0)<0
	OPEN gexp_cursor;
	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sGExpShareRemain = @sGExpShare * -1;
		Set @sGExpNonShareRemain = @sGExpNonShare * -1;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), 
					(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp 
				From #sExpList e
				Where wFreeExp='N' And wExpGroup != 'UOE' And wAgentCodeIn = @sGExpAgentCodeIn And wDrinkGrp = @sGExpDrinkGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0 
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) BREAK;
			IF (@sGExpShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sGExpShareRemain >= @sExpShare)
				BEGIN
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;					
					Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sExpShare * -1) Where wRID = @sGExpRid;
					--select 1, @sExpShare, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
					SET @sGExpShareRemain = @sGExpShareRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sGExpShareRemain Where wRID = @sExpRid;
					Update #sExpList Set wExpShareSettle = wExpShareSettle +(@sGExpShareRemain * -1) Where wRID = @sGExpRid;
					--select 2, @sGExpShareRemain, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
					SET @sGExpShareRemain = 0;					
				END				
			END
			---
			IF (@sGExpNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sGExpNonShareRemain >= @sExpNonShare)
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sExpNonShare*-1) Where wRID = @sGExpRid;
					--Select 3, @sGExpNonShareRemain, @sGExpCompNo
					SET @sGExpNonShareRemain = @sGExpNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sGExpNonShareRemain Where wRID = @sExpRid;
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sGExpNonShareRemain*-1) 
						Where wRID = @sGExpRid;
					--Select 4, @sGExpNonShareRemain, @sGExpCompNo
					SET @sGExpNonShareRemain = 0;
				END	
			END		

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp
	END;
	CLOSE gexp_cursor;
	DEALLOCATE gexp_cursor;
--Select * from #sExpList Where wExpNonShareSettle <>0 Or wExpShareSettle<>0 Order by wAgentCodeIn; return;	
/********************/


	
	--------------------------------------------------------------------------------------
	/***************************************************
	step 03 -> BF Drink - Current Negative Drink 
			-> BF Drink - normal expense	
	****************************************************/	
	-- Process BF Drink Deduct (deduct 飛房first)
	Declare @sBfDrinkRid bigint, @sBfDrinkCompNo int, @sBfDrinkAgentCodeIn varchar(14), @sBfDrinkShare NUMERIC(18,4), @sBfDrinkNonShare NUMERIC(18,4)
	Declare @sBFDrinkFxRate NUMERIC(12, 6), @sBFDrinkDeductRatio NUMERIC(18, 4)
	Declare @sBfDrinkShareRemain NUMERIC(18,4), @sBFDrinkNonShareRemain NUMERIC(18,4), @sBfDrinkGrp int	
	-- Process BF Drink Deduct (deduct Current Negative Drink base on Negative Rolling)
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
			From #sCommList b
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn,(b.wBFDrinkShare - b.wBFDrinkShareSettle), 
				(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), b.wDrinkGrp 
			From #sBFDrinkList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) >0
			Order by b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBfDrinkShareRemain = @sBFDrinkShare;
		Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1, 
					(wDrinkNonShare - wDrinkNonShareSettle) * -1, e.wDrinkGrp 
				From #sCommList e
				Where e.wAgentCodeIn = @sBfDrinkAgentCodeIn 
					  And round(e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle,0)< 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			IF (@sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;	
			IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sBfDrinkShareRemain >= @sExpShare)
				BEGIN
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sExpShare * -1) Where wRID = @sExpRid;	
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sExpShare Where wRID = @sBfDrinkRid;
					SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sBfDrinkShareRemain * -1) Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain Where wRID = @sBfDrinkRid;
					SET @sBfDrinkShareRemain = 0;					
				END				
			END
			---
			IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sBFDrinkNonShareRemain >= @sExpNonShare)
				BEGIN
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) Where wRID = @sExpRid;					
					Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sExpNonShare Where wRID = @sBfDrinkRid;
					SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN	
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sBFDrinkNonShareRemain * -1) Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sBfDrinkRid;
					SET @sBFDrinkNonShareRemain = 0;
				END	
			END
			
			-- 2016-07-14: e.g. 永利用大左, 永利積分唔夠扣, 而通用積分去扣				
			IF (@sBfDrinkShareRemain > 0 And @sExpShare = 0 and @sBFDrinkNonShareRemain  = 0 and @sExpNonShare > 0) 		
			BEGIN
				IF (@sBFDrinkShareRemain >= @sExpNonShare)
				BEGIN
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) Where wRID = @sExpRid;					
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sExpNonShare Where wRID = @sBfDrinkRid;
					SET @sBFDrinkShareRemain = @sBFDrinkShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN	
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sBFDrinkShareRemain * -1) Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkShareRemain Where wRID = @sBfDrinkRid;
					SET @sBFDrinkShareRemain = 0;
				END	
			END

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;

--Select * from #sBFDrinkList order by wAgentCodeIn;
--Select * from #sCommList e order by wAgentCodeIn; return;	
	---------------------------------------------------------------------------------
	-- Process BF Drink Deduct (deduct 飛房first)	
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where wFreeExp='N' And (wExpGroup != 'UOE') And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn,(b.wBFDrinkShare - b.wBFDrinkShareSettle), 
				(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), b.wDrinkGrp , b.wPointFxRate, b.wDeductRatio
			From #sBFDrinkList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) >0
			Order by b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo 
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio 
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBfDrinkShareRemain = @sBFDrinkShare;
		Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), (wExpNonShare - wExpNonShareSettle),
				   e.wDrinkGrp 
				From #sExpList e
				Where wFreeExp='N' And (wExpGroup != 'UOE' ) And wAgentCodeIn = @sBfDrinkAgentCodeIn And wDrinkGrp = @sBfDrinkGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0	
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			--select @sBFDrinkShareRemain, @sBfDrinkNonShareRemain, @sExpShare		
			IF (@sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;	
			IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				--IF (@sBfDrinkShareRemain >= @sExpShare )
				IF (@sBfDrinkShareRemain >= (@sExpShare /@sBFDrinkFxRate/@sBFDrinkDeductRatio))
				BEGIN
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;					
					--Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sExpShare Where wRID = @sBfDrinkRid;
					
					--SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - @sExpShare;					
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + (@sExpShare /@sBFDrinkFxRate/@sBFDrinkDeductRatio) Where wRID = @sBfDrinkRid;
					SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - (@sExpShare /@sBFDrinkFxRate/@sBFDrinkDeductRatio)					
				END
				ELSE
				BEGIN				
					--Update #sExpList Set wExpShareSettle = wExpShareSettle + @sBfDrinkShareRemain Where wRID = @sExpRid;
					Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sBfDrinkShareRemain * @sBFDrinkFxRate * @sBFDrinkDeductRatio) Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain Where wRID = @sBfDrinkRid;
					
					SET @sBfDrinkShareRemain = 0;					
				END				
			END
			---
			IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sBFDrinkNonShareRemain >= (@sExpNonShare /@sBFDrinkFxRate/@sBFDrinkDeductRatio))
				BEGIN
					--Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					--Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sExpNonShare Where wRID = @sBfDrinkRid;
					--SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sExpNonShare;

					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + (@sExpNonShare /@sBFDrinkFxRate/@sBFDrinkDeductRatio) Where wRID = @sBfDrinkRid;
					SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - (@sExpNonShare /@sBFDrinkFxRate/@sBFDrinkDeductRatio);
				END
				ELSE
				BEGIN
					--Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sExpRid;
					--Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sBfDrinkRid;
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sBFDrinkNonShareRemain * @sBFDrinkFxRate * @sBFDrinkDeductRatio) Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sBfDrinkRid;				
					SET @sBFDrinkNonShareRemain = 0;
				END	
			END		
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio 
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;
--Test
--Select * from #sBFDrinkList;
--Select * from #sCommList;
--Select * from #sExpList; -- return
/********************/

	----------------------------------------------
	--step 03.1 -> deduct Non-Share Expense by BF Share-Drink if nothing BF Non-Shrink
	-- [如永利積分不足以支付, 永利消費, 會用BF 共用積分扣減 不共用消費]
	-----------------------------------------------------------------
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where	wFreeExp='N' 
					And (wExpGroup != 'UOE') 
					And (wExpNonShare - wExpNonShareSettle) > 0
					And wDrinkGrp=1
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn,
				(b.wBFDrinkShare - b.wBFDrinkShareSettle), 
				1 as wDrinkGrp,  -- b.wDrinkGrp 
				b.wPointFxRate, 
				b.wDeductRatio
			From 
				#sBFDrinkList b 
			inner join 
				cteExp e on e.wAgentCodeIn=b.wAgentCodeIn 
			Where 
				round(b.wBFDrinkShare - b.wBFDrinkShareSettle, 0) >0				
				and b.wDrinkGrp=0    -- Share Grp
			Order by 
				b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo 
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio 
	WHILE @@FETCH_STATUS = 0
	BEGIN		
		Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpNonShare - wExpNonShareSettle),
				   e.wDrinkGrp 
				From #sExpList e
				Where wFreeExp='N' And (wExpGroup != 'UOE' ) And wAgentCodeIn = @sBfDrinkAgentCodeIn And wDrinkGrp = @sBfDrinkGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0	
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN					
			IF (@sBFDrinkNonShareRemain = 0) BREAK;	
			IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				--IF (@sBFDrinkNonShareRemain >= @sExpNonShare)
				IF (@sBFDrinkNonShareRemain >= (@sExpNonShare/@sBFDrinkFxRate/@sBFDrinkDeductRatio) )				 
				BEGIN
					--Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					--Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sExpNonShare Where wRID = @sBfDrinkRid;
					--SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sExpNonShare;
					
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + (@sExpNonShare/@sBFDrinkFxRate/@sBFDrinkDeductRatio) Where wRID = @sBfDrinkRid;

					SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - (@sExpNonShare/@sBFDrinkFxRate/@sBFDrinkDeductRatio);
				END
				ELSE
				BEGIN
					--Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sExpRid;
					--Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBFDrinkShareRemain Where wRID = @sBfDrinkRid;
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sBFDrinkNonShareRemain * @sBFDrinkFxRate * @sBFDrinkDeductRatio) Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBFDrinkShareRemain Where wRID = @sBfDrinkRid;
			
					SET @sBFDrinkNonShareRemain = 0;
				END	
			END		
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio 
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;


	----------------------------------------------


	
	---------------------------------------------------------------------------------	
	/***************************************************
	step 04 -> Current Drink - Current Negative Drink 
			-> Current Drink - normal expense 
	****************************************************/	
	Declare @sDrinkRid bigint, @sDrinkCompNo int, @sDrinkAgentCodeIn varchar(14), @sDrinkShare NUMERIC(18,4), @sDrinkNonShare NUMERIC(18,4)
	Declare @sDrinkShareRemain NUMERIC(18,4), @sDrinkNonShareRemain NUMERIC(18,4), @sDrinkGrp int
	-- Process Cur Drink Deduct (deduct Current Negative Drink base on Negative Rolling)
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
			From #sCommList b
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkShare -b.wDrinkShareSettle),
				(b.wDrinkNonShare - b.wDrinkNonShareSettle), b.wDrinkGrp
			From #sCommList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)>0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sDrinkShareRemain = @sDrinkShare;
		Set @sDrinkNonShareRemain = @sDrinkNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1, 
					(wDrinkNonShare - wDrinkNonShareSettle) * -1, e.wDrinkGrp 
				From #sCommList e
				Where e.wAgentCodeIn = @sDrinkAgentCodeIn
					  And round(e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle,0)< 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sDrinkShareRemain + @sDrinkNonShareRemain = 0) BREAK;
			IF (@sDrinkShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sDrinkShareRemain >= @sExpShare)
				BEGIN
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sExpShare * -1) Where wRID = @sExpRid;					
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sExpShare Where wRID = @sDrinkRid;
					SET @sDrinkShareRemain = @sDrinkShareRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sDrinkShareRemain * -1) Where wRID = @sExpRid;
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShareRemain Where wRID = @sDrinkRid;
					SET @sDrinkShareRemain = 0;					
				END				
			END
			---
			IF (@sDrinkNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sDrinkNonShareRemain >= @sExpNonShare)
				BEGIN
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) Where wRID = @sExpRid;
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sExpNonShare Where wRID = @sDrinkRid;
					SET @sDrinkNonShareRemain = @sDrinkNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkNonShareRemain * -1) Where wRID = @sExpRid;
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNonShareRemain Where wRID = @sDrinkRid;
					SET @sDrinkNonShareRemain = 0;
				END	
			END		

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;



--Select * from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare > 0
--		And wAgentCodeIn In (Select wAgentCodeIn from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0) order by wAgentCodeIn;
--Select * from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0 order by wAgentCodeIn; return;		
	---------------------------------------------------------------------------------
	-- Process Cur Drink Deduct (deduct 飛房first)	
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where wFreeExp='N' And (wExpGroup != 'UOE' ) And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkShare -b.wDrinkShareSettle),
				(b.wDrinkNonShare - b.wDrinkNonShareSettle), b.wDrinkGrp
			From #sCommList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)>0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sDrinkShareRemain = @sDrinkShare;
		Set @sDrinkNonShareRemain = @sDrinkNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), (wExpNonShare - wExpNonShareSettle),
				   e.wDrinkGrp 
				From #sExpList e
				Where wFreeExp='N' And (wExpGroup != 'UOE') And wAgentCodeIn = @sDrinkAgentCodeIn And wDrinkGrp = @sDrinkGrp
					And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sDrinkShareRemain + @sDrinkNonShareRemain = 0) BREAK;	
			IF (@sDrinkShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sDrinkShareRemain >= @sExpShare)
				BEGIN
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;					
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sExpShare Where wRID = @sDrinkRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sDrinkShareRemain = @sDrinkShareRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sDrinkShareRemain Where wRID = @sExpRid;
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShareRemain Where wRID = @sDrinkRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sDrinkShareRemain = 0;					
				END				
			END
			---
			IF (@sDrinkNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sDrinkNonShareRemain >= @sExpNonShare)
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sExpNonShare Where wRID = @sDrinkRid;
					--Select 3, @sBfDrinkShareRemain, @sBfDrinkCompNo
					SET @sDrinkNonShareRemain = @sDrinkNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNonShareRemain Where wRID = @sExpRid;
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNonShareRemain Where wRID = @sDrinkRid;
					--Select 4, @sBfDrinkShareRemain, @sBfDrinkCompNo
					SET @sDrinkNonShareRemain = 0;
				END	
			END
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;
--Select * from #sExpList --Where wExpNonShareSettle > 0 or wExpShareSettle >0
--Select * from #sCommList Where wDrinkNonShareSettle <>0 or wDrinkShareSettle <> 0
/********************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 05 -> Clear Remain Free Drink	
	****************************************************/		
	----- No Current Drink at Instant Settle
	----- if have free expense then clear (no remain free expense can change to drink at Instant Settle)
	Insert into #sSettleSet
		--Select s.wCompNo, s.wAgentCodeIn, 0 as wDrinkPeriod, s.wDrinkStatus 
		--	From #sCommList c inner join eSettleItemSet s on s.wCompNo=c.wCompNo And s.wAgentCodeIn=c.wAgentCodeIn
		--	Where s.wRollTypeCode ='C' And s.wType='I' And s.wDrinkStatus ='C'
		--	And (wEffectYearMth <= @sYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @sYearMth)) 
		--Union All
		Select wCompNo, '', 
			(case when isnull(@sEliteMember,'')='' then 0 else @sEliteDrinkPeriod end) as wDrinkPeriod,
			'O' from dbo.eSettleItemSetV2 s
			Where s.wRollTypeCode ='C' And s.wType='D'
			And (wEffectYearMth <= @sYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @sYearMth)) 
			And wLineGrp=@pLineGrp



	---	Apply Individual Setting (for free Expense)
		--Update c Set wDrinkShareExpirePeriod = Convert(nvarchar(6), DATEADD(month, 
		--			(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
		--			CONVERT(datetime, @sYear+@sMonth+'01')),112) 
		--		From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo And c.wAgentCodeIn = s.wAgentCodeIn
		--		Where c.wFreeExp='Y' And (c.wExpShare - c.wExpShareSettle) < 0
		--Update c Set wDrinkNonShareExpirePeriod = Convert(nvarchar(6), DATEADD(month, 
		--			(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
		--			CONVERT(datetime, @sYear+@sMonth+'01')),112) 
		--		From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo And c.wAgentCodeIn = s.wAgentCodeIn
		--		Where c.wFreeExp='Y' And (c.wExpNonShare - c.wExpNonShareSettle) < 0
	---	Apply Individual Setting (for Current Month Drink)
		--Update c Set wDrinkShareExpirePeriod = Convert(nvarchar(6), DATEADD(month, 
		--			(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
		--			CONVERT(datetime, @sYear+@sMonth+'01')),112) 
		--		From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo And c.wAgentCodeIn = s.wAgentCodeIn
		--		Where c.wDrinkShare > 0
		--Update c Set wDrinkNonShareExpirePeriod = Convert(nvarchar(6), DATEADD(month, 
		--			(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
		--			CONVERT(datetime, @sYear+@sMonth+'01')),112)
		--		From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo And c.wAgentCodeIn = s.wAgentCodeIn
		--		Where c.wDrinkNonShare > 0
	---	Apply Default Setting which have no individual Setting (for free Expense)
	Update c Set wDrinkShareExpirePeriod = Convert(nvarchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo
			Where c.wFreeExp='Y' And c.wDrinkShareExpirePeriod='' And (c.wExpShare - c.wExpShareSettle) < 0	
	Update c Set wDrinkNonShareExpirePeriod = Convert(nvarchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo
			Where c.wFreeExp='Y' And c.wDrinkNonShareExpirePeriod='' And (c.wExpNonShare - c.wExpNonShareSettle) < 0
	

	---	Apply Default Setting which have no individual Setting (for Current Month Drink)
	Update c Set wDrinkShareExpirePeriod = Convert(nvarchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo
			Where s.wDrinkStatus = 'O' And c.wAgentCodeIn is not null And c.wDrinkShareExpirePeriod=''
				 And c.wDrinkShare > 0
	Update c Set wDrinkNonShareExpirePeriod = Convert(nvarchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo
			Where s.wDrinkStatus = 'O' And c.wAgentCodeIn is not null And c.wDrinkNonShareExpirePeriod='' 
				And c.wDrinkNonShare > 0

	---------------------------------------------------------------------------------	
	--- Update Allow to Use 'Y', 即出 need not the special setting like Month end
	Update c Set wAllowToUse = 'Y' From #sCommList c
	Update c Set wAllowToUse = 'Y' From #sExpList c
	Update c Set wAllowToUse = 'Y' From #sBFDrinkList c


--/********************				
--Select * from #sCommList Where wDrinkShare >0 or wDrinkNonShare >0; return;
--Select * from #sCommList Where wDrinkShareExpirePeriod != '' or wDrinkNonShareExpirePeriod !=''	
--********************/


	

	---------------------------------------------------------------------------------	
	/***************************************************
	step 06 -> check (Free Expense + BF Drink + current) > card expense or not (Create Compare List)
			   if total drink < card expense, then (total drink * 0.8)
			   if total drink >= card expense, then (card expense / 0.8)
			   Create Deduct List of Free Expense, BF Drink, Current Drink, Card expense base on Compare
	****************************************************/	
	Insert into #sDrinkCompareList
		Select bfd.wAgentCodeIn, ISNULL(wFreeExp,0), isnull(wBFDrink,0), isnull(wCurDrink,0), isnull(wCardExp ,0), 
			---
			round(((isnull(wFreeExp,0)+isnull(wBFDrink,0)+isnull(wCurDrink,0)) *
				(CASE WHEN isnull(wFreeExp,0)+isnull(wBFDrink,0)+isnull(wCurDrink,0) >=isnull(wCardExp ,0) 
				 THEN 1 ELSE @sConvertRatio END)),0) as wDrinkConvert,
			---
			round((isnull(wCardExp ,0)/
				(CASE WHEN isnull(wFreeExp,0)+isnull(wBFDrink,0)+isnull(wCurDrink,0) >=isnull(wCardExp ,0) 
				 THEN @sConvertRatio ELSE 1 END)),0) as wCardExpConvert, 
			0 as wConvertDiff, 
			(CASE WHEN isnull(wFreeExp,0)+isnull(wBFDrink,0)+isnull(wCurDrink,0)>=isnull(wCardExp ,0) 
				 THEN 'Y' ELSE 'N' END) as wIsCardExpRule,
			0 as wDrinkDeduct, 0 as wCardExpDeduct
		From
			 -- don't using round(c.wDrinkShare - c.wDrinkShareSettle,0) > 0 And c.wAllowToUse='Y' at where filter, the #sCommlist is need to use all record to join other tran
			 ((Select c.wAgentCodeIn, SUM((CASE WHEN c.wAllowToUse = 'Y' THEN (c.wDrinkShare - c.wDrinkShareSettle) ELSE 0 END)) as wCurDrink
				From #sCommList c
				Group by c.wAgentCodeIn) as bfd
			 Left Join
			 (Select c.wAgentCodeIn, SUM((c.wExpShare - c.wExpShareSettle)* -1) as wFreeExp
				From #sExpList c
				Where c.wFreeExp='Y' And (round(c.wExpShare- c.wExpShareSettle,0) * -1) >0 And c.wAllowToUse='Y'
				Group by c.wAgentCodeIn) as fp on fp.wAgentCodeIn=bfd.wAgentCodeIn
			 Left Join
			 (Select c.wAgentCodeIn, SUM((c.wBFDrinkShare - c.wBFDrinkShareSettle)*c.wPointFxRate) as wBFDrink
				From #sBFDrinkList c
				Where ((c.wBFDrinkShare - c.wBFDrinkShareSettle) *c.wPointFxRate ) >0 And c.wAllowToUse='Y'
				Group by c.wAgentCodeIn) as cd on cd.wAgentCodeIn=bfd.wAgentCodeIn
			 Left Join
			 (Select wAgentCodeIn, SUM((wExpShare-wExpShareSettle)) as wCardExp 
				From #sExpList Where wFreeExp='N' And wExpGroup = 'UOE' And (wExpShare-wExpShareSettle) >0
				Group by wAgentCodeIn) as ex on ex.wAgentCodeIn=bfd.wAgentCodeIn  					 
			 )

	---
	--Test
	--Select * from #sDrinkCompareList

	-- Delete if no Drink or no Exp
	Delete #sDrinkCompareList Where (wFreeExp = 0 And wBFDrink =0 And wCurDrink =0) or wCardExp=0
	-- Use Converted Drink - Converted Card Exp, if is Card Exp Rule and Diff <0 then drink * 0.8
	Update #sDrinkCompareList Set wConvertDiff= wDrinkConvert-wCardExpConvert;
	Update #sDrinkCompareList Set wDrinkConvert= round((wFreeExp+wBFDrink+wCurDrink) * @sConvertRatio,2) ,
			wCardExpConvert=wCardExp, wConvertDiff=round(((wFreeExp+wBFDrink+wCurDrink) * @sConvertRatio)-wCardExp,2),
			wIsCardExpRule=''
		Where wIsCardExpRule='Y' And wConvertDiff<0
	Update #sDrinkCompareList Set wDrinkDeduct=wFreeExp+wBFDrink+wCurDrink - wConvertDiff, wCardExpDeduct=wCardExp
		Where wConvertDiff >= 0 
	Update #sDrinkCompareList Set wDrinkDeduct=wFreeExp+wBFDrink+wCurDrink, wCardExpDeduct=wCardExp+wConvertDiff
		Where wConvertDiff < 0 



--Test		
--select * from #sDrinkCompareList
--select * from #sBFDrinkList;
--return
/********************/	 



	---------------------------------------------------------------------------------
	/***************************************************
	step 07 -> Apply Deduct to Free Expense, BF Drink, Current Drink, Card expense base on deduct List at step 06
	****************************************************/		
	Declare @sSpAgentCodeIn varchar(14), @sSpDrinkDeduct NUMERIC(18,4), @sSpCardExpDeduct NUMERIC(18,4), @sSpDrinkGrp int
	Declare @sSpDrinkDeductRemain NUMERIC(18,4), @sSpCardExpDeductRemain NUMERIC(18,4)
	----------------------------------------------------------------
	DECLARE sep_cursor CURSOR FOR
		with cteSource as (
			SELECT c.wAgentCodeIn, c.wDrinkGrp
				From #sExpList c
				Where c.wDrinkGrp=0 And c.wFreeExp='Y' And (round(c.wExpShare- c.wExpShareSettle,0) * -1) >0 And c.wAllowToUse ='Y'
				Group by c.wAgentCodeIn, c.wDrinkGrp
			UNION
			SELECT c.wAgentCodeIn, c.wDrinkGrp
				From #sBFDrinkList c
				Where c.wDrinkGrp=0 And (c.wBFDrinkShare - c.wBFDrinkShareSettle) >0 And c.wAllowToUse ='Y'
				Group by c.wAgentCodeIn, c.wDrinkGrp
			UNION
			SELECT c.wAgentCodeIn, c.wDrinkGrp
				From #sCommList c
				Where c.wDrinkGrp=0 And (c.wDrinkShare- c.wDrinkShareSettle)>0 And c.wAllowToUse ='Y'
				Group by c.wAgentCodeIn, c.wDrinkGrp
			UNION
			SELECT wAgentCodeIn, wDrinkGrp
				From #sExpList 
				Where wDrinkGrp=0 And wFreeExp='N' And wExpGroup = 'UOE' And (wExpShare - wExpShareSettle)>0
				Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wAgentCodeIn, b.wDrinkDeduct, b.wCardExpDeduct, 0 as wDrinkGrp
			From #sDrinkCompareList b inner join cteSource s on b.wAgentCodeIn=s.wAgentCodeIn
			Where wDrinkDeduct >0 or wCardExp > 0	
	OPEN sep_cursor;
	FETCH NEXT FROM sep_cursor INTO @sSpAgentCodeIn, @sSpDrinkDeduct, @sSpCardExpDeduct, @sSpDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sSpDrinkDeductRemain = @sSpDrinkDeduct;
		Set @sSpCardExpDeductRemain = @sSpCardExpDeduct;
--Select 	@sSpDrinkDeductRemain,	@sSpCardExpDeductRemain
		----------------------------------------------------
		----- Deduct Free Expense base on wDrinkDeduct of #sDrinkCompareList
		DECLARE gexp_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle)* -1, wDrinkGrp 
				From #sExpList b
				Where wAgentCodeIn = @sSpAgentCodeIn And wFreeExp='Y' And (round(wExpShare- wExpShareSettle,0) * -1) >0 And wAllowToUse ='Y'
		OPEN gexp_cursor;
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sSpDrinkDeductRemain = 0) BREAK;
			IF (@sSpDrinkDeductRemain > 0 And @sGExpShare > 0)
			BEGIN
				IF (@sSpDrinkDeductRemain >= @sGExpShare)
				BEGIN							
					Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sGExpShare* -1) Where wRID = @sGExpRid;
					SET @sSpDrinkDeductRemain = @sSpDrinkDeductRemain - @sGExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sSpDrinkDeductRemain  * -1)
							Where wRID = @sGExpRid;
					SET @sSpDrinkDeductRemain = 0;					
				END				
			END						
			------
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp	
		END;
		CLOSE gexp_cursor;
		DEALLOCATE gexp_cursor;
		----------------------------------------------------
		----- Deduct BF Drink base on wDrinkDeduct of #sDrinkCompareList
		DECLARE bfdk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wBFDrinkShare - wBFDrinkShareSettle) , b.wPointFxRate, b.wDeductRatio
				From #sBFDrinkList b 
				Where wAgentCodeIn = @sSpAgentCodeIn And wDrinkGrp = @sSpDrinkGrp
						And (wBFDrinkShare - wBFDrinkShareSettle) >0 And wAllowToUse ='Y'
				Order by b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBFDrinkFxRate, @sBFDrinkDeductRatio 
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sSpDrinkDeductRemain = 0) BREAK;
			IF (@sSpDrinkDeductRemain > 0 And @sBfDrinkShare > 0)
			BEGIN
				--IF (@sSpDrinkDeductRemain >= @sBfDrinkShare)
				IF ((@sSpDrinkDeductRemain / @sBFDrinkFxRate / @sBFDrinkDeductRatio) >= @sBfDrinkShare)
				BEGIN							
					--Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShare Where wRID = @sBfDrinkRid;
					--SET @sSpDrinkDeductRemain = @sSpDrinkDeductRemain - @sBfDrinkShare;
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShare Where wRID = @sBfDrinkRid;
					SET @sSpDrinkDeductRemain = @sSpDrinkDeductRemain - (@sBfDrinkShare * @sBFDrinkFxRate * @sBFDrinkDeductRatio);						
				END
				ELSE
				BEGIN				
					--Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sSpDrinkDeductRemain 
					--		Where wRID = @sBfDrinkRid;
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + (@sSpDrinkDeductRemain / @sBFDrinkFxRate / @sBFDrinkDeductRatio)
							Where wRID = @sBfDrinkRid;
					SET @sSpDrinkDeductRemain = 0;					
				END				
			END						
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBFDrinkFxRate, @sBFDrinkDeductRatio
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		----------------------------------------------------		
		----- Deduct Current Drink base on wDrinkDeduct of #sDrinkCompareList
		DECLARE dk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wDrinkShare -wDrinkShareSettle)
				From #sCommList b
				Where wAgentCodeIn = @sSpAgentCodeIn And wDrinkGrp = @sSpDrinkGrp
						And (wDrinkShare- wDrinkShareSettle)>0 And wAllowToUse ='Y'
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare  
		WHILE @@FETCH_STATUS = 0
		BEGIN				
--select 'SpDrinkDeductRemain', @sSpDrinkDeductRemain, @sDrinkShare		
			IF (@sSpDrinkDeductRemain = 0) BREAK;	
			IF (@sSpDrinkDeductRemain > 0 And @sDrinkShare > 0) 
			BEGIN
				IF (@sSpDrinkDeductRemain >= @sDrinkShare)
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShare Where wRID = @sDrinkRid;
					SET @sSpDrinkDeductRemain = @sSpDrinkDeductRemain - @sDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sSpDrinkDeductRemain 
							Where wRID = @sDrinkRid;
					SET @sSpDrinkDeductRemain = 0;					
				END				
			END			
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		----------------------------------------------------
		----- Deduct Expense base on wCardExpDeduct of #sDrinkCompareList	
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle)
				From #sExpList e
				Where wAgentCodeIn = @sSpAgentCodeIn And wFreeExp='N' And wExpGroup = 'UOE' And wDrinkGrp = @sSpDrinkGrp
						And (wExpShare - wExpShareSettle)>0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
	--select @sSpCardExpDeductRemain
			IF (@sSpCardExpDeductRemain = 0) BREAK;	
			IF (@sSpCardExpDeductRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sSpCardExpDeductRemain >= @sExpShare)
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;
					SET @sSpCardExpDeductRemain = @sSpCardExpDeductRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sSpCardExpDeductRemain 
							Where wRID = @sExpRid;
					SET @sSpCardExpDeductRemain = 0;					
				END
			END						
			------
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		----------------------------------------------------		
		FETCH NEXT FROM sep_cursor INTO @sSpAgentCodeIn, @sSpDrinkDeduct, @sSpCardExpDeduct, @sSpDrinkGrp
	END;
	CLOSE sep_cursor;
	DEALLOCATE sep_cursor;	
--select * from #sBFDrinkList		
--select * from #sCommList	
--Select * from #sExpList

	---------------------------------------------------------------------------------
	-- Expense Remain (未扣佣金前)
	Update #sExpList Set wExpShareRemain = wExpShare - wExpShareSettle,
						 wExpNonShareRemain = wExpNonShare - wExpNonShareSettle	
			Where wFreeExp='N' 
	-- Negative Drink Remain (未扣佣金前)
	Update #sCommList Set wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle,
						  wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
			Where round(wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle,0)< 0

--Select * from #sCommList e order by wAgentCodeIn; 
--Select * from #sExpList Where wExpNonShareSettle > 0 or wExpShareSettle >0
--Select * from #sBFDrinkList Where  wAgentCodeIn In (Select wAgentCodeIn From #sExpList);return;

	---------------------------------------------------------------------------------
	/***************************************************
	step 08 -> Use Commission to deduct Remain Negative Drink, Remain Expense, BF Expense, Penalty
	****************************************************/		
	-- Process Deduct Negative Drink (Use Comm)
	Declare @sCommRid bigint, @sCommCompNo int, @sCommAgentCodeIn varchar(14), @sComm NUMERIC(18,4)
	Declare @sCommRemain NUMERIC(18,4)
	---------
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn 
			From #sCommList b
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0
			Group by wAgentCodeIn		
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) 
			From #sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
			Where round(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		-----				
		DECLARE exp_cursor CURSOR FOR							 
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1, 
					(wDrinkNonShare - wDrinkNonShareSettle) * -1 
				From #sCommList e
				Where e.wAgentCodeIn = @sCommAgentCodeIn 
					  And round(e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle,0)< 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sCommRemain = 0) BREAK;	
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sExpShare * -1) Where wRID = @sExpRid;	
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpShare Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sBfDrinkShareRemain * -1) Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					SET @sCommRemain = 0;					
				END				
			END		
			----	
			IF (@sCommRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpNonShare)
				BEGIN
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) Where wRID = @sExpRid;		
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpNonShare Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sExpNonShare;					
				END
				ELSE
				BEGIN		
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sBFDrinkNonShareRemain * -1) Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					SET @sCommRemain = 0;
				END				
			END	
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;


/********************	
Select * from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0 order by wAgentCodeIn
Select * from #sCommList Where wComm >0 And wAgentCodeIn In (Select wAgentCodeIn from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0);return;
********************/
	---------------------------------------------------------------------------------
	-- Process Deduct Expense (Use Comm)
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn
				From #sExpList e
				Where wFreeExp='N' And (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
				Group by wAgentCodeIn			
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) 
			From #sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
			Where round(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare-wExpShareSettle), (wExpNonShare-wExpNonShareSettle)
				From #sExpList e 
				Where wFreeExp='N' And wAgentCodeIn = @sCommAgentCodeIn And 
					 (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sCommRemain = 0) BREAK;	
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;	
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpShare Where wRID = @sCommRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sCommRemain = @sCommRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sCommRemain Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sCommRemain = 0;					
				END				
			END		
			----	
			IF (@sCommRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpNonShare)
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;	
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpNonShare Where wRID = @sCommRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sCommRemain = @sCommRemain - @sExpNonShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sCommRemain Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sCommRemain = 0;
				END				
			END	
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;	

/********************	
Select * from #sExpList --Where wExpNonShareSettle > 0 or wExpShareSettle >0	
Select * from #sCommList --Where wCommExpSettle <>0
return
********************/


	---------------------------------------------------------------------------------
	-- Process Deduct BF Expense (Use Comm)
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn From #sBFExp e
				Group by wAgentCodeIn			
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) 
			From #sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn 
			Where round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wBFExp - wBFExpSettle)
				From #sBFExp e
				Where wAgentCodeIn = @sCommAgentCodeIn And (wBFExp - wBFExpSettle) > 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sCommRemain = 0) BREAK;
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sExpShare Where wRID = @sExpRid;					
					Update #sCommList Set wCommBFExpSettle = wCommBFExpSettle + @sExpShare Where wRID = @sCommRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sCommRemain = @sCommRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sCommRemain Where wRID = @sExpRid;
					Update #sCommList Set wCommBFExpSettle = wCommBFExpSettle + @sCommRemain Where wRID = @sCommRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sCommRemain = 0;					
				END				
			END			

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;
/********************	
--Select * from #sCommList --Where wCommBFExpSettle <>0 	
********************/

	---------------------------------------------------------------------------------
	-- Process Deduct Penalty (Use Comm)
	DECLARE dk_cursor CURSOR FOR
		with ctePenalty as (
			SELECT wAgentCodeIn From #sPenaltyList e 
				Group by wAgentCodeIn			
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) 
		From #sCommList b inner join ctePenalty p on p.wAgentCodeIn = b.wAgentCodeIn 
		Where round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wPenalty - wPenaltySettle)
				From #sPenaltyList e
				Where wAgentCodeIn = @sCommAgentCodeIn And (wPenalty - wPenaltySettle) >0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sCommRemain = 0) BREAK;
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sExpShare Where wRID = @sExpRid;					
					Update #sCommList Set wCommPenaltySettle = wCommPenaltySettle + @sExpShare Where wRID = @sCommRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sCommRemain = @sCommRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sCommRemain Where wRID = @sExpRid;
					Update #sCommList Set wCommPenaltySettle = wCommPenaltySettle + @sCommRemain Where wRID = @sCommRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sCommRemain = 0;					
				END				
			END			

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;
/********************	
--Select * from #sPenaltyList		
--Select * from #sCommList Where wCommPenaltySettle <>0 
********************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 09 -> Use Remain Free Drink, BF Drink, Cur Drink to Deduct Remain BF Exp after Commission Deduct
	****************************************************/	
	-- Process Deduct BF Exp (Use Remain Free Drink, BF Drink, Cur Drink)
	Declare @sBFExpRid bigint, @sBFExpCompNo int, @sBFExpAgentCodeIn varchar(14), @sBFExp NUMERIC(18,4)	
	Declare @sBFExpRemain NUMERIC(18,4)
	--
	DECLARE bfexp_cursor CURSOR FOR
		with cteDrink as (
			SELECT wAgentCodeIn
				From #sBFDrinkList b
				Where wDrinkGrp = 0 And (wBFDrinkShare - wBFDrinkShareSettle) >0
				GROUP by wAgentCodeIn
			UNION
			SELECT wAgentCodeIn
				From #sCommList b
				Where wDrinkGrp = 0 And (wDrinkShare- wDrinkShareSettle)>0
		)
		SELECT e.wRID, e.wCompNo, e.wAgentCodeIn, round(e.wBFExp - e.wBFExpSettle,0)
				From #sBFExp e inner join cteDrink d on d.wAgentCodeIn = e.wAgentCodeIn
			Where round(e.wBFExp - e.wBFExpSettle,0) >0
	OPEN bfexp_cursor;
	FETCH NEXT FROM bfexp_cursor INTO @sBFExpRid, @sBFExpCompNo, @sBFExpAgentCodeIn, @sBFExp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBFExpRemain = @sBFExp;
		----------------------------------------------------
		----- Deduct Remain Free Expense if IOU Penalty remain
			--DECLARE gexp_cursor CURSOR FOR
			--	SELECT wRID, b.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle)* -1, wDrinkGrp 
			--		From #sExpList b
			--		Where wAgentCodeIn = @sBFExpAgentCodeIn And wFreeExp='Y' And (round(wExpShare- wExpShareSettle,0) * -1) >0
			--OPEN gexp_cursor;
			--FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp
			--WHILE @@FETCH_STATUS = 0
			--BEGIN
			--	IF (@sBFExpRemain = 0) BREAK;
			--	IF (@sBFExpRemain > 0 And @sGExpShare > 0)
			--	BEGIN
			--		IF (@sBFExpRemain >= @sGExpShare)
			--		BEGIN							
			--			Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sGExpShare* -1) Where wRID = @sGExpRid;
			--			Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sGExpShare Where wRID = @sBFExpRid;	
			--			SET @sBFExpRemain = @sBFExpRemain - @sGExpShare;					
			--		END
			--		ELSE
			--		BEGIN				
			--			Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sBFExpRemain  * -1)
			--					Where wRID = @sGExpRid;
			--			Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBFExpRemain Where wRID = @sBFExpRid;	
			--			SET @sBFExpRemain = 0;					
			--		END				
			--	END						
			--	------
			--	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp	
			--END;
			--CLOSE gexp_cursor;
			--DEALLOCATE gexp_cursor;
		----------------------------------------------------
		----- Deduct Remain BF Drink if IOU Penalty remain
		DECLARE bfdk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wBFDrinkShare - wBFDrinkShareSettle) 
				From #sBFDrinkList b 
				Where wAgentCodeIn = @sBFExpAgentCodeIn And wDrinkGrp = 0
						And (wBFDrinkShare - wBFDrinkShareSettle) >0
				Order by b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sBFExpRemain = 0) BREAK;
			IF (@sBFExpRemain > 0 And @sBfDrinkShare > 0)
			BEGIN
				IF (@sBFExpRemain >= @sBfDrinkShare)
				BEGIN							
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShare Where wRID = @sBfDrinkRid;
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBfDrinkShare Where wRID = @sBFExpRid;	
					SET @sBFExpRemain = @sBFExpRemain - @sBfDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBFExpRemain 
							Where wRID = @sBfDrinkRid;
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBFExpRemain Where wRID = @sBFExpRid;	
					SET @sBFExpRemain = 0;					
				END				
			END						
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		----------------------------------------------------
		----- Deduct Remain Current Drink if IOU Penalty remain
		DECLARE dk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wDrinkShare -wDrinkShareSettle)
				From #sCommList b
				Where wAgentCodeIn = @sBFExpAgentCodeIn And wDrinkGrp = 0
						And (wDrinkShare- wDrinkShareSettle)>0
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare  
		WHILE @@FETCH_STATUS = 0
		BEGIN				
--select 'SpDrinkDeductRemain', @sSpDrinkDeductRemain, @sDrinkShare		
			IF (@sBFExpRemain = 0) BREAK;	
			IF (@sBFExpRemain > 0 And @sDrinkShare > 0) 
			BEGIN
				IF (@sBFExpRemain >= @sDrinkShare)
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShare Where wRID = @sDrinkRid;
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sDrinkShare Where wRID = @sBFExpRid;
					SET @sBFExpRemain = @sBFExpRemain - @sDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sBFExpRemain 					
							Where wRID = @sDrinkRid;
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBFExpRemain Where wRID = @sBFExpRid;
					SET @sBFExpRemain = 0;					
				END				
			END			
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		----------------------------------------------------
		FETCH NEXT FROM bfexp_cursor INTO @sBFExpRid, @sBFExpCompNo, @sBFExpAgentCodeIn, @sBFExp
	END;
	CLOSE bfexp_cursor;
	DEALLOCATE bfexp_cursor;

	---------------------------------------------------------------------------------
	/***************************************************
	step 10 -> ***** Igore Deduct Penalty *******
				   -> Use BF Drink (Expire), Cur Drink (Expire) to Deduct Remain IOU Penalty after Commission Deduct
				   -> can only use BF Drink, Cur Drink which is expire at current period And DrinkGrp = 0 to deduct iou penalty
				   -> remain drink will change to cash
	****************************************************/	
	-- Process Deduct Penalty (Use Remain Free Drink, BF Drink, Cur Drink)
	Declare @sPenRid bigint, @sPenCompNo int, @sPenAgentCodeIn varchar(14), @sPenalty NUMERIC(18,4)
	Declare @sPenRemain NUMERIC(18,4)
	--
--SELECT * From #sBFDrinkList b Where wDrinkGrp = 0 And (wBFDrinkShare - wBFDrinkShareSettle) >0 Order by wExpirePeriod
--SELECT * From #sCommList b Where wDrinkGrp = 0 And (wDrinkShare- wDrinkShareSettle)>0;return;
	DECLARE pen_cursor CURSOR FOR
		with cteDrink as (
			SELECT wAgentCodeIn
				From #sBFDrinkList b
				Where wDrinkGrp = 0 And (wBFDrinkShare - wBFDrinkShareSettle) >0
				GROUP by wAgentCodeIn
			UNION
			SELECT wAgentCodeIn
				From #sCommList b
				Where wDrinkGrp = 0 And (wDrinkShare- wDrinkShareSettle)>0
		)
		SELECT e.wRID, e.wCompNo, e.wAgentCodeIn, round(e.wPenalty - e.wPenaltySettle, 0)
			From #sPenaltyList e inner join cteDrink d on d.wAgentCodeIn = e.wAgentCodeIn
			Where round(e.wPenalty - e.wPenaltySettle,0) >0
	OPEN pen_cursor;
	FETCH NEXT FROM pen_cursor INTO @sPenRid, @sPenCompNo, @sPenAgentCodeIn, @sPenalty
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sPenRemain = @sPenalty;
		----------------------------------------------------
		----- Deduct Remain Free Expense if IOU Penalty remain
			--DECLARE gexp_cursor CURSOR FOR
			--	SELECT wRID, b.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle)* -1, wDrinkGrp 
			--		From #sExpList b
			--		Where wAgentCodeIn = @sPenAgentCodeIn And wFreeExp='Y' And (round(wExpShare- wExpShareSettle,0) * -1) >0
			--OPEN gexp_cursor;
			--FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp
			--WHILE @@FETCH_STATUS = 0
			--BEGIN
			--	IF (@sPenRemain = 0) BREAK;
			--	IF (@sPenRemain > 0 And @sGExpShare > 0)
			--	BEGIN
			--		IF (@sPenRemain >= @sGExpShare)
			--		BEGIN							
			--			Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sGExpShare* -1) Where wRID = @sGExpRid;
			--			Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sGExpShare Where wRID = @sPenRid;
			--			SET @sPenRemain = @sPenRemain - @sGExpShare;					
			--		END
			--		ELSE
			--		BEGIN				
			--			Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sPenRemain  * -1)
			--					Where wRID = @sGExpRid;
			--			Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sPenRemain Where wRID = @sPenRid;
			--			SET @sPenRemain = 0;					
			--		END				
			--	END						
			--	------
			--	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp	
			--END;
			--CLOSE gexp_cursor;
			--DEALLOCATE gexp_cursor;


		----------------------------------------------------
		----- Deduct Remain BF Drink if IOU Penalty remain
		DECLARE bfdk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wBFDrinkShare - wBFDrinkShareSettle) 
				From #sBFDrinkList b 
				Where wAgentCodeIn = @sPenAgentCodeIn And wDrinkGrp = 0
						And (wBFDrinkShare - wBFDrinkShareSettle) >0 And wExpirePeriod = @sYearMth
				Order by b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sPenRemain = 0) BREAK;
			IF (@sPenRemain > 0 And @sBfDrinkShare > 0)
			BEGIN
				IF (@sPenRemain >= @sBfDrinkShare)
				BEGIN							
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShare Where wRID = @sBfDrinkRid;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sBfDrinkShare Where wRID = @sPenRid;
					SET @sPenRemain = @sPenRemain - @sBfDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sPenRemain 
							Where wRID = @sBfDrinkRid;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sPenRemain Where wRID = @sPenRid;
					SET @sPenRemain = 0;					
				END				
			END						
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		----------------------------------------------------
		----- Deduct Remain Current Drink if IOU Penalty remain
		DECLARE dk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wDrinkShare -wDrinkShareSettle)
				From #sCommList b
				Where wAgentCodeIn = @sPenAgentCodeIn And wDrinkGrp = 0
						And (wDrinkShare- wDrinkShareSettle)>0 And b.wDrinkShareExpirePeriod = @sYearMth
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare  
		WHILE @@FETCH_STATUS = 0
		BEGIN				
--select 'SpDrinkDeductRemain', @sSpDrinkDeductRemain, @sDrinkShare		
			IF (@sPenRemain = 0) BREAK;	
			IF (@sPenRemain > 0 And @sDrinkShare > 0) 
			BEGIN
				IF (@sPenRemain >= @sDrinkShare)
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShare Where wRID = @sDrinkRid;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sDrinkShare Where wRID = @sPenRid;
					SET @sPenRemain = @sPenRemain - @sDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sPenRemain 					
							Where wRID = @sDrinkRid;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sPenRemain Where wRID = @sPenRid;
					SET @sPenRemain = 0;					
				END				
			END			
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		----------------------------------------------------
		FETCH NEXT FROM pen_cursor INTO @sPenRid, @sPenCompNo, @sPenAgentCodeIn, @sPenalty
	END;
	CLOSE pen_cursor;
	DEALLOCATE pen_cursor;



/*   

	---------------------------------------------------------------------------------
	/***************************************************
	step 11 -> Skiped Step 11 for Instant payment
				Check BF remain, Current Drink Remain
			    Change Drink to Cash
	****************************************************/	
	----- BF Drink to Cash (Get Setting) (Only Share Drink (共用) can change to cash)
	Declare @sDrinkToCashRate NUMERIC(18,4), @sDrinkToCashRate_Share NUMERIC(18,4)
	Select top 1 @sDrinkToCashRate = isnull(wDrinkToCashRate,0)/100 , 
				 @sDrinkToCashRate_Share = isnull(wDrinkToCashRate_Share,0)/100 
		From eSettleItemSet 
		Where wRollTypeCode ='C' And wType='D' And (wDrinkToCashRate <>0 Or wDrinkToCashRate_Share <>0)
			And (wEffectYearMth <= @sYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @sYearMth)) 
			And wLineGrp=@pLineGrp
--Select @sDrinkToCashRate, @sDrinkToCashRate_Share
	---- Get Share List
	Insert into #sShareList 	
		Select e.wAgentCodeIn from eCreditTran e 
			inner join
				(Select wAgentCodeIn, MAX(wCurDateTime) as wInputDateTime from eCreditTran 
					Where convert(nvarchar(8), wCurDateTime, 112) <=@sEndDateStr
				 Group by wAgentCodeIn) as c
				 on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime
			Where e.wCapitalAmt > 0 And Convert(nvarchar(8),e.wCurDateTime, 112) <= @sEndDateStr	
	---- Apply Setting
	Update b Set wBFDrinkShareToCash= (wBFDrinkShare - wBFDrinkShareSettle) * @sDrinkToCashRate_Share 
		From #sBFDrinkList b inner join #sShareList s on s.wAgentCodeIn=b.wAgentCodeIn
		Where wExpirePeriod = @sYearMth And wDrinkGrp =0
	Update b Set wBFDrinkShareToCash= (wBFDrinkShare - wBFDrinkShareSettle ) * @sDrinkToCashRate 
		From #sBFDrinkList b left join #sShareList s on s.wAgentCodeIn=b.wAgentCodeIn
		Where wExpirePeriod = @sYearMth And wDrinkGrp =0 And s.wAgentCodeIn is null			

--Select *, @sDrinkToCashRate_Share, @sDrinkToCashRate from #sBFDrinkList Where  wAgentCodeIn In (Select wAgentCodeIn From #sExpList);return;
/********************/

	---------------------------------------------------------------------------------
	----- Current Drink to Cash (Only Share Drink (共用) can change to cash if Expire or only use at current month)	
	Update c Set wDrinkToCash= (wDrinkShare - wDrinkShareSettle) * @sDrinkToCashRate_Share 
		From #sCommList c inner join #sShareList s on s.wAgentCodeIn=c.wAgentCodeIn
		Where wDrinkShareExpirePeriod = @sYearMth And wDrinkGrp =0
	Update c Set wDrinkToCash= (wDrinkShare - wDrinkShareSettle ) * @sDrinkToCashRate 
		From #sCommList c Left join #sShareList s on s.wAgentCodeIn=c.wAgentCodeIn
		Where wDrinkShareExpirePeriod = @sYearMth And wDrinkGrp =0 And s.wAgentCodeIn is null

*/	
SkipHdle:		
	---------------------------------------------------------------------------------
	-- Add Header
	-- added by Clifford
	Insert into #sAllCompAgent (wCompNo, wAgentCodeIn )
		Select distinct c.wCompNo, p.wAgentCodeIn from #sLocCompList c cross join #sCommList p
				 Where c.wStatus ='A' and p.wAgentCodeIn=@pAgentCodeIn 
	--	
	Insert into #sMthEndLst (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wTableType, wCardCode,
		--	wCurrCode, wFxRate,
			wChipCode,
			wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm , wMI_Drink , 
			wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty,
    		wCurTotComm , wCurTotDrink ,wCurTotExp, wCurTotExp_Card, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain , wDrinkToNextMonth ,
    		wDrinkToCash, wDrinkPeriod, wExpRemain , wCommission , 
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wTranType, wCommission_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)		
		Select p.wCompNo, p.wAgentCodeIn, '', '' as wTableType, '' as wCardCode,
			max(c.wChipCode) as wChipCode,
			@sLocationCurrCode as wCurrCode, @sLocationCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal,
		-- @sCurrCode, @sFxRate, 
			sum((CASE WHEN wRollTypeCode ='C' THEN wRolling ELSE 0 END)) as wC_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='C' THEN wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN wRollTypeCode ='C' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN wRollTypeCode ='S' THEN wRolling ELSE 0 END)) as wS_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='S' THEN wComm ELSE 0 END)) as wS_Roll,
			sum((CASE WHEN wRollTypeCode ='S' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN wRollTypeCode ='I' THEN wRolling ELSE 0 END)) as wI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='I' THEN wComm ELSE 0 END)) as wI_Roll,
			sum((CASE WHEN wRollTypeCode ='I' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wRolling ELSE 0 END)) as wCI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wComm ELSE 0 END)) as wCI_Roll,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wRolling ELSE 0 END)) as wMI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wComm ELSE 0 END)) as wMI_Comm,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wMI_Drink,
			0 as wBFDrink, 0 as wBFDrinkDeduct, 
			0 as wBFExp, 
			0 as wBFExpDeduct, 0 as wPenaltyDeduct, 
			0 as Penalty, 0 as wBFPenalty, 	SUM(wComm) as wCurTotComm, SUM(wDrinkShare+wDrinkNonShare) as wCurTotDrink, 
			0 as wCurTotExp, 0 as wCurTotExp_Card,
			round(SUM((CASE WHEN wDrinkShareExpirePeriod > @sYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END)),0) as wCurTotDrinkRemain_Share,
			round(SUM((CASE WHEN wDrinkNonShareExpirePeriod > @sYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)),0) as wCurTotDrinkRemain_NonShare,
			round(SUM((CASE WHEN wDrinkShareExpirePeriod > @sYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				 (CASE WHEN wDrinkNonShareExpirePeriod > @sYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				 ),0) as wDrinkRemain,
			SUM((CASE WHEN wDrinkShareExpirePeriod > @sYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				 (CASE WHEN wDrinkNonShareExpirePeriod > @sYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				 ) as wDrinkToNextMonth, 
			Sum(c.wDrinkToCash) as wDrinkToCash, 0 as wDrinkPeriod, 0 as wExpRemain, 
			round(SUM(wComm - wCommBFExpSettle-wCommPenaltySettle),0) as wCommission,	
			max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN c.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRateDaily,1) ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRateDivideDaily,1) ELSE null END)) as wFxRateDivideCurrToHKD,		  
			-- Revert the AUD currency to Rolling Currency then change to HKD
			(CASE WHEN max(isnull(c.wSettleCurrCode, ''))<>'' THEN 
					round(SUM((wComm - isnull(wCommBFExpSettle,0)-isnull(wCommPenaltySettle,0)) 
								* c.wFxRateDivideCurrToLocal / c.wFxRateCurrToLocal		--- reverse Location Currency to Rolling Currency
								* c.wFxRateCurrToHKD / c.wFxRateDivideCurrToHKD), 0)
				ELSE null END) as wCommissionHKD,
			null as wCommissionCutoffHKD,
			'' as wBonusType, '' as wCondition, '' as wRollTranNo, 'H',   -- exclude wCommExpSettle
			SUM(wCommCurrToLocal_Org - wCommBFExpSettle-wCommPenaltySettle) as wCommission_Org,
			'N' as wIsMthInterestRoll, 'N' as wIsLocalCapital, 0 as wFxRateRoll, '' as wRefNoBPlay
		From #sAllCompAgent	as p -- modified by Clifford
			Left Join #sCommList c on c.wCompNo = p.wCompNo And c.wAgentCodeIn = p.wAgentCodeIn 
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = @sLocationCurrCode And cu.wToCurr = 'HKD'
				-- wAgentCodeIn != '1000000000'
			Group by p.wCompNo, p.wAgentCodeIn--, c.wCurr   


--/********************			
--select * from #sCommList; return;
--select * from #sMthEndLst Where wAgentCodeIn='1000000000'
--********************/		


--	if (@pMode<>'')
--	begin
		---------------------------------------------------------------------------------	
		---- update BF drink, BF Remain to Next Month, BF Drink to Cash
		Update m set wBFDrink=isnull(b.wBFDrink,0), wBFDrinkDeduct = isnull(b.wBFDrinkDeduct,0),
					 wDrinkToCash = round(isnull(wDrinkToCash,0) + isnull(b.wBFDrinkToCash,0),0)					 
			From #sMthEndLst m Left Join 
				  (Select wCompNo, wAgentCodeIn, 
					SUM(wBFDrinkShare+wBFDrinkNonShare) as wBFDrink,
					SUM(wBFDrinkShareSettle+wBFDrinkNonShareSettle) as wBFDrinkDeduct,
					SUM(wBFDrinkShareToCash+wBFDRinkNonShareToCash) as wBFDrinkToCash
				From #sBFDrinkList where wGlobalUse = 0 Group by wCompNo, wAgentCodeIn) as b 
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
				Where b.wCompNo is not null
		---- update Drink Remain
		Update m set wDrinkRemain= wDrinkRemain + b.wBFDrink,
					 wDrinkToNextMonth= wDrinkToNextMonth + b.wBFDrink
			From 
				#sMthEndLst m 
			Left Join 
					(Select wCompNo, wAgentCodeIn, SUM(wBFDrinkShare + wBFDrinkNonShare - wBFDrinkShareSettle - wBFDrinkNonShareSettle) as wBFDrink
						From 
							#sBFDrinkList 
						Where 
							wExpirePeriod > @sYearMth And wGlobalUse = 0 Group by wCompNo, wAgentCodeIn
					) as b 
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null
		
		---- update GlobalPoint Use
		Update m set wGlobalPoint_InHKD= wDrinkRemain + b.wGlobalPoint_InHKD,
					 wGlobalPoint_InForeignCurr= wDrinkToNextMonth + b.wGlobalPoint_InForeignCurr,
					 wGlobalPointFxRateToLocal=0
			From #sMthEndLst m 
				Left Join 
					(Select @sMainCompNo_Share as wCompNo, wAgentCodeIn, 
							SUM(round(((wBFDrinkShareSettle + wBFDrinkNonShareSettle))* wCurFxRate_InHKD, 4, 1)) as wGlobalPoint_InHKD,
							SUM(round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * wPointFxRate * wDeductRatio, 4, 1)) as wGlobalPoint_InForeignCurr,
							@pGlobalPointFxRate as wGlobalPointFxRateToLocal
						From #sBFDrinkList Where wGlobalUse = 1 Group by wAgentCodeIn) as b 
					on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null

		
		---- update Free Expense to Drink
		Update m set wCurTotDrinkRemain_Share = wCurTotDrinkRemain_Share + (CASE WHEN cp.wDrinkGrp=0 THEN b.wFreeExp ELSE 0 END),
					 wCurTotDrinkRemain_NonShare = wCurTotDrinkRemain_NonShare + (CASE WHEN cp.wDrinkGrp=1 THEN b.wFreeExp ELSE 0 END),
					 wDrinkRemain= wDrinkRemain + b.wFreeExp,
					 wDrinkToNextMonth= wDrinkToNextMonth + b.wFreeExp
			From #sMthEndLst m 
			Left Join 
				(Select wCompNo, wAgentCodeIn, SUM((wExpShare-wExpShareSettle) * -1) as wFreeExp
					From #sExpList Where wFreeExp='Y' And (wExpShare-wExpShareSettle) < 0
					Group by wCompNo, wAgentCodeIn) 
				as b on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Left JOIN #sLocCompList cp ON cp.wCompNo=m.wCompNo
			Where b.wCompNo is not null	
		---- update Drink Remain to zero if Negative
		Update #sMthEndLst Set wDrinkRemain = 0 Where wDrinkRemain < 0
		---- update BF Exp
		Update m set wBFExp=b.wBFExp, wBFExpDeduct=b.wBFExpSettle
			From #sMthEndLst m Left Join (Select wCompNo, wAgentCodeIn, SUM(wBFExp) as wBFExp, 
					SUM(wBFExpSettle) as wBFExpSettle
				From #sBFExp Group by wCompNo, wAgentCodeIn) as b 
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
				Where b.wCompNo is not null
		---- update BF Penalty		
		--Select * from @sPenaltyList Where wAgentCodeIn='1000010266'

		Update m set wBFPenalty=b.wPenalty, wPenaltyDeduct=b.wPenaltySettle
			From #sMthEndLst m Left Join 
				(Select wCompNo, wAgentCodeIn, SUM(wPenalty) as wPenalty, 
					round(SUM(wPenaltySettle),2) as wPenaltySettle
					From #sPenaltyList Group by wCompNo, wAgentCodeIn) 
				as b on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
				Where b.wCompNo is not null				
--Select *	From #sPenaltyList Where wAgentCodeIn='1000010266'		
--select 1,* from #sMthEndLst Where wAgentCodeIn='1000010266'
--return		
    --end
		
		---- update Total Normal Expense
		Update m set wCurTotExp=isnull(b.wExp,0)
			From #sMthEndLst m Left Join 
				(Select wCompNo, wAgentCodeIn, 
					round(SUM(wExpShare+wExpNonShare),2) as wExp
				From #sExpList Where wFreeExp='N' And wExpGroup!='UOE' Group by wCompNo, wAgentCodeIn) as b 
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null and m.wTranType ='H'
				
		--- update Total Card Expense
		Update m set wCurTotExp_Card=isnull(b.wExp,0)
			From #sMthEndLst m Left Join 
				(Select wAgentCodeIn, 
					round(SUM(wExpShare+wExpNonShare),2) as wExp
				From #sExpList Where wFreeExp='N' And wExpGroup='UOE' Group by wAgentCodeIn) as b 
				on m.wCompNo=@sMainCompNo_Share And b.wAgentCodeIn=m.wAgentCodeIn
			where m.wTranType ='H'

		--- update ExpRemain (Share, NonShare)	
		Update m set wExpRemain= round(isnull(b.wExpRemain,0) + ISNULL(c.wDrink_NegativeRemain,0),0)
			From #sMthEndLst m 
			Left Join 
				(Select @sLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM(wExpShareRemain+wExpNonShareRemain),2) as wExpRemain
					From #sExpList Where wFreeExp='N' And wCompNo Not In (Select wCompNo From #sLocCompList Where wDrinkGrp=1) 
					Group by wAgentCodeIn
				 union all
				 Select @sLastCompNo_NonShare as wCompNo, wAgentCodeIn, 
						round(SUM(wExpShareRemain+wExpNonShareRemain),2) as wExpRemain
					From #sExpList Where wFreeExp='N' And wCompNo In (Select wCompNo From #sLocCompList Where wDrinkGrp=1)
					Group by wAgentCodeIn
				) as b
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Left Join 
				(Select @sLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM(wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain),2) as wDrink_NegativeRemain
					From #sCommList Where wDrinkShare+ wDrinkNonShare < 0 
						And wCompNo Not In (Select wCompNo From #sLocCompList Where wDrinkGrp=1) 
					Group by wAgentCodeIn
				 union all
				 Select @sLastCompNo_NonShare as wCompNo, wAgentCodeIn, 
						round(SUM(wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain),2) as wDrink_NegativeRemain
					From #sCommList Where wDrinkShare+ wDrinkNonShare < 0 
						And wCompNo In (Select wCompNo From #sLocCompList Where wDrinkGrp=1)
					Group by wAgentCodeIn
				) as c 
				on c.wCompNo=m.wCompNo And c.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null or c.wCompNo is not null and m.wTranType ='H'

		--- Update DrinkPeriod
			--Update m set wDrinkPeriod=b.wExp
			--	From #sMthEndLst m Left Join (Select wCompNo, wAgentCodeIn, SUM(wExpShare+wExpNonShare) as wExp
			--		From @sExpList Group by wCompNo, wAgentCodeIn) as b 
			--		on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			--		Where b.wCompNo is not null	 

		--------------------------------------------------------------------------------- 	
	
		-- Add Drink to Cash to Commission
		Update e Set wCommission= isnull(wCommission,0) + isnull(e.wDrinkToCash,0),
					 wCommissionHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
								isnull(wCommissionHKD,0) + (isnull(e.wDrinkToCash,0) * @pGlobalPointFxRate) END), -- LocationCurr to HKD
					 wCommission_Org= isnull(wCommission_Org,0) + isnull(e.wDrinkToCash,0)
			From #sMthEndLst e 
			Where e.wTranType ='H'
	

		-- Show wExpRemain
		Update e Set wCommission= isnull(wCommission,0) + isnull(e.wExpRemain,0) * -1,
					wCommissionHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
							--	isnull(wCommissionHKD,0) + (isnull(e.wExpRemain,0) * -1 * @pGlobalPointFxRate) END),	-- LocationCurr to HKD
								isnull(wCommissionHKD,0) + ((isnull(e.wExpRemain,0)/@pGlobalPointFxRate)* -1) END),	-- LocationCurr to HKD
					wCommission_Org= isnull(wCommission_Org,0) + isnull(e.wExpRemain,0) * -1
			From #sMthEndLst e 
			Where e.wTranType ='H' And e.wExpRemain > 0   /**** wExpRemain > 0 ******/
		-- Sum all commission and use 50 rule (if >50 then 50, if <50 the 0)
	


		Update e Set wCommissionCutoff= round(isnull(wCommission,0) + isnull(f.wComm ,0),0),
					wCommissionCutoffHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
										round(isnull(wCommissionHKD,0) + isnull(f.wCommHKD,0),0) END)
			From #sMthEndLst e Left Join
				(Select wAgentCodeIn, SUM(wCommission) as wComm, SUM(wCommissionHKD) as wCommHKD From #sMthEndLst
					Where wTranType = 'H' And wCompNo !=(Select Top 1 wCompNo from #sLocCompList) Group by wAgentCodeIn) as f
					on f.wAgentCodeIn=e.wAgentCodeIn
			Where e.wTranType = 'H'  And e.wCompNo =(Select Top 1 wCompNo from #sLocCompList)  
				  --@sDefaultMainCompNo
		---	


		Update e Set wCommissionCutOff =
				(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOff AS bigint)),2) as int) < 50 
					THEN wCommissionCutoff - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOff AS bigint)),2) as int)
					ELSE wCommissionCutoff - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOff AS bigint)),2) as int) +50
				 END),
				  wCommissionCutOffHKD =
					(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) < 50 
						THEN wCommissionCutOffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int)
						ELSE wCommissionCutOffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) +50
					 END)
			From #sMthEndLst e  
			Where wCommissionCutOff >0 and wTranType ='H'
		

	------------------------------------------------------------------------------------			
	-- Add Detail
	Insert into #sMthEndLst (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wTableType, wCardCode,
			wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm , wMI_Drink , 
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty ,
    		wCurTotComm , wCurTotDrink ,wCurTotExp, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth , wDrinkToCash, 
    		wDrinkPeriod, wExpRemain , wCommission , wCommissionCutoff, 
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wTranType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)		
		Select cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, cd.wCardCode,
			cd.wChipCode, cd.wCurr, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRolling ELSE 0 END)) as wC_Roll, 
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wCommRate ELSE 0 END)) as wC_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkRate ELSE 0 END)) as wC_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRolling ELSE 0 END)) as wS_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wCommRate ELSE 0 END)) as wS_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkRate ELSE 0 END)) as wS_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wComm ELSE 0 END)) as wS_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRolling ELSE 0 END)) as wI_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wCommRate ELSE 0 END)) as wI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkRate ELSE 0 END)) as wI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wComm ELSE 0 END)) as wI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRolling ELSE 0 END)) as wCI_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wCommRate ELSE 0 END)) as wCI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkRate ELSE 0 END)) as wCI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wComm ELSE 0 END)) as wCI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wRolling ELSE 0 END)) as wMI_Roll, 
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wCommRate ELSE 0 END)) as wMI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wDrinkRate ELSE 0 END)) as wMI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wComm ELSE 0 END)) as wMI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wMI_Drink,
			0 as wBFDrink, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as Penalty, 0 as wBFPenalty,
			round(SUM(wComm),2), round(SUM(wDrinkShare+wDrinkNonShare),2), 0 as wCurTotExp, 0 as wCurTotDrinkRemain_Share, 0 AS wCurTotDrinkRemain_NonShare, 
			0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 as wDrinkPeriod, 0 as wExpRemain, 
			0 as wCommission, 0 as wCommissionCutoff,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cd.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cd.wFxRateCurrToHKD  ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cd.wFxRateDivideCurrToHKD ELSE null END)) as wFxRateDivideCurrToHKD, 
			null as wCommissionHKD, null as wCommissionCutoffHKD, 
			(CASE WHEN wBonusType = 'BONUS' THEN wBonusType ELSE '' END) as wBonusType, wCondition, 
			(CASE WHEN wBonusType = 'BONUS' THEN wRollTranNo ELSE '' END) as wRollTranNo, 'D', cd.wPlayType,
			cd.wIsMthInterestRoll, cd.wIsLocalCapital, cd.wFxRateRoll, cd.wRefNoBPlay
		From #sCommListDtl cd
		--	Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'		
		Group by cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, cd.wChipCode, cd.wCurr, cd.wCardCode, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END), cd.wCondition, 
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END),
				cd.wFxRateCurrToHKD , cd.wFxRateDivideCurrToHKD , cd.wPlayType, cd.wIsMthInterestRoll, cd.wIsLocalCapital, cd.wFxRateRoll, cd.wRefNoBPlay
				--cu.wFxRate, cu.wFxRateDivide

	------------------------------------------------------------------------------------		
	-- Add Detail (BASE, UPLINE, Bonus)
	Insert into #sMthEndLst_Bonus (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wTableType, wCurrCode, wCardCode, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm , wMI_Drink ,
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty ,
    		wCurTotComm , wCurTotDrink ,wCurTotExp , wDrinkRemain , wDrinkToNextMonth , wDrinkToCash, 
    		wDrinkPeriod, wExpRemain , wCommission, wCommissionCutoff, 
			wFxRateCurrToHKD, wFxRateDivideCurrToHKD,
			wBonusType, wCondition, wRollTranNo, wTranType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)		
		Select cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, cd.wCurr, cd.wCardCode, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRolling ELSE 0 END)) as wC_Roll, 
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wCommRate ELSE 0 END)) as wC_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkRate ELSE 0 END)) as wC_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRolling ELSE 0 END)) as wS_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wCommRate ELSE 0 END)) as wS_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkRate ELSE 0 END)) as wS_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wComm ELSE 0 END)) as wS_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRolling ELSE 0 END)) as wI_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wCommRate ELSE 0 END)) as wI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkRate ELSE 0 END)) as wI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wComm ELSE 0 END)) as wI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRolling ELSE 0 END)) as wCI_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wCommRate ELSE 0 END)) as wCI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkRate ELSE 0 END)) as wCI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wComm ELSE 0 END)) as wCI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wRolling ELSE 0 END)) as wMI_Roll, 
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wCommRate ELSE 0 END)) as wMI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wDrinkRate ELSE 0 END)) as wMI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wComm ELSE 0 END)) as wMI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wMI_Drink,
			0 as wBFDrink, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as Penalty, 0 as wBFPenalty,
			round(SUM(wComm),2), round(SUM(wDrinkShare+wDrinkNonShare),2), 0 as wCurTotExp, 0 as wDrinkRemain,
			0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 as wDrinkPeriod, 0 as wExpRemain, 
			0 as wCommission, 0 as wCommissionCutoff, 
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRateDaily ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRateDivideDaily ELSE null END)) as wFxRateDivideCurrToHKD,
			wBonusType, wCondition, wRollTranNo, 'D', cd.wIsMthInterestRoll, cd.wIsLocalCapital, cd.wFxRateRoll, cd.wRefNoBPlay
		From #sCommListDtl cd
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		Where wBonusType != ''
		Group by cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn , cd.wTableType, cd.wCurr, cd.wCardCode, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				 cd.wBonusType, cd.wCondition, cd.wRollTranNo, cu.wFxRateDaily, cu.wFxRateDivideDaily, cd.wIsMthInterestRoll, cd.wIsLocalCapital, cd.wFxRateRoll, cd.wRefNoBPlay

--Test

	-- Old Ver. 先扣外幣先, 最後才是本地貨幣 e.g. wCurr =wCurrCodeLocal 當地貨幣 會Set到最後99
	-- 2016-01-28 New Ver. 先扣本地先, 最後才是外幣貨幣 e.g. wCurr =wCurrCodeLocal 當地貨幣 會Set到最後99
	update c set wCommDeductPriority =(case when wCurr =wCurrCodeLocal then 99 else 0 end)
	from #sCommListDtl c where wComm <>0

	update c set wCommDeductPriority =wPriority
	from #sCommListDtl c 
	inner join (Select (ROW_NUMBER() OVER (ORDER BY wCurr)) as wPriority, 
					wRID 
				from #sCommListDtl 
				where wCommDeductPriority<>99) as s on s.wRID=c.wRID
	where wComm <>0 and wCommDeductPriority <>99

	-- 如負Rolling, 便會出現負 佣金, 所以先排先
	--update c set wCommDeductPriority = 100
	--from #sCommListDtl c where wComm < 0
	
	update c set wCommDeductPriority = -1
	from #sCommListDtl c where wComm < 0

	declare @sLocalCommRemain numeric(18,4) 

	--Select @sLocalCommRemain=sum(wBFExpDeduct+wCommission_Org) from #sMthEndLst e where wTranType='H'	
	Select @sLocalCommRemain=sum(wCommission_Org) from #sMthEndLst e where wTranType='H'
	
	 
	-- Checking
	if isnull(@sLocalCommRemain,0)<=0
	begin
		set @sRtnStatus ='NO COMMISSION'
		goto ErrorHandle		
	end
	declare @sGComm_SettleCompNo int
	declare @sGComm_TableType varchar(10), @sGComm_PlayType varchar(30), @sGComm_ChipCode varchar(10)
	declare @sGComm_CurrCode varchar(10), @sGComm_CardCode nvarchar(5), @sGComm_ShowType varchar(10)
	declare @sGComm_Rolling numeric(18,4)
	declare @sGComm_Comm numeric(18,4)
	declare @sGComm_CommOrg numeric(18,4)
	declare @sGComm_FxRateDivideCurrToLocal NUMERIC(12,6)	
	declare @sGComm_DeductPriority int
	declare @sGComm_IsMthInterestRoll char(1)
	declare @sGComm_IsLocalCapital char(1)
	declare @sGComm_FxRateRoll numeric(12,6)
	declare @sGComm_RefNoBPlay varchar(200)
	declare @sGComm_RollTypeCode varchar(10)


	DECLARE gComm_cursor CURSOR FOR	
		select wCompNo, wTableType, wPlayType, wChipCode, wCurr, wCardCode , wRollTypeCode, (wC_Roll_A_Play + wMI_Roll_A_Play), wFxRateDivideCurrToLocal, 
				wComm_A_Play_Org, 'A' as wShowType, wCommDeductPriority, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg 
			from #sCommListDtl where wComm_A_Play_Org<>0
		union
		select wCompNo, wTableType, wPlayType, wChipCode, wCurr, wCardCode , wRollTypeCode, (wC_Roll_B_Play + wMI_Roll_B_Play), wFxRateDivideCurrToLocal, 
				wComm_B_Play_Org, 'B' as wShowType, wCommDeductPriority, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg
			from #sCommListDtl where wComm_B_Play_Org<>0
		union
		select wCompNo, wTableType, wPlayType, wChipCode, wCurr, wCardCode , wRollTypeCode, (wC_Roll_BX_Play+ wMI_Roll_BX_Play), wFxRateDivideCurrToLocal, 
				wComm_BX_Play_Org, 'BX' as wShowType, wCommDeductPriority, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg
			from #sCommListDtl where wComm_BX_Play_Org<>0
		--order by wCommDeductPriority DESC 
		order by wCommDeductPriority  --先扣本地先, 最後才是外幣貨幣

	OPEN gComm_cursor;
	FETCH NEXT FROM gComm_cursor INTO @sGComm_SettleCompNo, @sGComm_TableType, @sGComm_PlayType, @sGComm_ChipCode, @sGComm_CurrCode, @sGComm_CardCode, @sGComm_RollTypeCode , @sGComm_Rolling, 
										@sGComm_FxRateDivideCurrToLocal, @sGComm_Comm, @sGComm_ShowType, @sGComm_DeductPriority, @sGComm_IsMthInterestRoll, @sGComm_IsLocalCapital,
										@sGComm_FxRateRoll, @sGComm_RefNoBPlay,  @sGComm_CommOrg
	WHILE @@FETCH_STATUS = 0
	BEGIN
		--IF (@sLocalCommRemain = 0) BREAK; --edit by mark 28/07/2015
		if @sLocalCommRemain>=@sGComm_Comm or @sGComm_Comm<0
		begin
			set @sLocalCommRemain =(@sLocalCommRemain - @sGComm_Comm)
			insert into #sCommListDtlSum (wAgentCodeIn, wTranType, wSettleCompNo,  wTableType, wPlayType, 
											wChipCode, wCurrCode, wCardCode, wRollType, wShowType, 
											wRolling, wComm, wExpDeduct, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg)
				Select @pAgentCodeIn,'D', @sGComm_SettleCompNo,  @sGComm_TableType, @sGComm_PlayType, 
											@sGComm_ChipCode, @sGComm_CurrCode, @sGComm_CardCode , @sGComm_RollTypeCode as wRollType, @sGComm_ShowType,
											 @sGComm_Rolling, @sGComm_Comm * @sGComm_FxRateDivideCurrToLocal as wComm, 
											 0 AS wExpDeduct, @sGComm_IsMthInterestRoll, @sGComm_IsLocalCapital, @sGComm_FxRateRoll, @sGComm_RefNoBPlay,  @sGComm_CommOrg
		end
		else
		begin
			insert into #sCommListDtlSum (wAgentCodeIn, wTranType, wSettleCompNo,  wTableType, wPlayType, 
											wChipCode, wCurrCode, wCardCode, wRollType, wShowType, 
											wRolling, wComm, wExpDeduct, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg)
				Select @pAgentCodeIn,'D', @sGComm_SettleCompNo,  @sGComm_TableType, @sGComm_PlayType, 
											@sGComm_ChipCode, @sGComm_CurrCode, @sGComm_CardCode , @sGComm_RollTypeCode as wRollType, @sGComm_ShowType,
											 @sGComm_Rolling, @sLocalCommRemain * @sGComm_FxRateDivideCurrToLocal as wComm,
											 (@sGComm_Comm-@sLocalCommRemain)* @sGComm_FxRateDivideCurrToLocal AS wExpDeduct,
											 @sGComm_IsMthInterestRoll, @sGComm_IsLocalCapital, @sGComm_FxRateRoll, @sGComm_RefNoBPlay,  @sGComm_CommOrg
			set @sLocalCommRemain =0
		end
		FETCH NEXT FROM gComm_cursor INTO @sGComm_SettleCompNo, @sGComm_TableType, @sGComm_PlayType, @sGComm_ChipCode, @sGComm_CurrCode, @sGComm_CardCode, @sGComm_RollTypeCode, @sGComm_Rolling, 
										@sGComm_FxRateDivideCurrToLocal, @sGComm_Comm, @sGComm_ShowType, @sGComm_DeductPriority, @sGComm_IsMthInterestRoll, @sGComm_IsLocalCapital,
										@sGComm_FxRateRoll, @sGComm_RefNoBPlay,  @sGComm_CommOrg
	END;
	CLOSE gComm_cursor;
	DEALLOCATE gComm_cursor;
	
	-- 如冇Expense 扣, 用番原來佣金
	-------------------------------------------------
	update s set 
		wComm=wCommOrg	
	from 
		#sCommListDtlSum s
	where 
		wExpDeduct=0 
	-------------------
	

	/*
	declare @sBF_CurrCode varchar(3), @sBF_ExpDeduct numeric(18,4), @sBF_DrinkGrp int
	declare @sBFSet_RefRID int, @sBFSet_ExpDeduct numeric(18,4)
	DECLARE BFExp_cursor CURSOR FOR
		Select wCurrCode, sum(wBFExpDeduct) as wBFExpDeduct, m.wDrinkGrp 
		from #sMthEndLst e 
		inner Join #sLocCompList m on m.wCompNo = e.wCompNo
		where wTranType='H' and wBFExpDeduct>0
		group by wCurrCode, m.wDrinkGrp 
	OPEN BFExp_cursor
	FETCH NEXT FROM BFExp_cursor INTO @sBF_CurrCode, @sBF_ExpDeduct, @sBF_DrinkGrp
	WHILE @@FETCH_STATUS = 0
		BEGIN
			DECLARE BFExpSettle_cursor CURSOR FOR
				Select s.wRID, wExpDeduct
				from #sCommListDtlSum s 
					inner Join #sLocCompList m on m.wCompNo =s.wSettleCompNo 
				where wTranType='D' and wExpDeduct>0 and s.wCurrCode =@sBF_CurrCode and m.wDrinkGrp =@sBF_DrinkGrp 
			OPEN BFExpSettle_cursor
			FETCH NEXT FROM BFExpSettle_cursor INTO @sBFSet_RefRID, @sBFSet_ExpDeduct
			WHILE  @@FETCH_STATUS = 0
			BEGIN
				IF (@sBF_ExpDeduct <=0) BREAK;
				IF @sBF_ExpDeduct <=@sBFSet_ExpDeduct
				BEGIN					
					insert into #sBFExpSettleDtlSum (wRefRID, wSettleBFExp)
						Select @sBFSet_RefRID, @sBF_ExpDeduct 
					SET @sBF_ExpDeduct=0
				END
				ELSE
				BEGIN					
					insert into #sBFExpSettleDtlSum (wRefRID, wSettleBFExp)
						Select @sBFSet_RefRID, @sBFSet_ExpDeduct 
					SET @sBF_ExpDeduct=@sBF_ExpDeduct - @sBFSet_ExpDeduct
				END
				FETCH NEXT FROM BFExpSettle_cursor INTO  @sBFSet_RefRID, @sBFSet_ExpDeduct
			END
			CLOSE BFExpSettle_cursor;
			DEALLOCATE BFExpSettle_cursor;
			FETCH NEXT FROM BFExp_cursor INTO @sBF_CurrCode, @sBF_ExpDeduct, @sBF_DrinkGrp
		END;
	CLOSE BFExp_cursor;
	DEALLOCATE BFExp_cursor;	
	*/

	--// 欠前消費, 不可入消費咭 group by wCurrCode
	declare @sBF_CurrCode varchar(3), @sBF_ExpDeduct numeric(18,4)
	declare @sBFSet_RefRID int, @sBFSet_ExpDeduct numeric(18,4)
	DECLARE BFExp_cursor CURSOR FOR
		Select wCurrCode, sum(wBFExpDeduct) as wBFExpDeduct
		from #sMthEndLst e 
		inner Join #sLocCompList m on m.wCompNo = e.wCompNo
		where wTranType='H' and wBFExpDeduct>0
		group by wCurrCode
	OPEN BFExp_cursor
	FETCH NEXT FROM BFExp_cursor INTO @sBF_CurrCode, @sBF_ExpDeduct
	WHILE @@FETCH_STATUS = 0
		BEGIN
			DECLARE BFExpSettle_cursor CURSOR FOR
				Select s.wRID, wExpDeduct
				from #sCommListDtlSum s 
					inner Join #sLocCompList m on m.wCompNo =s.wSettleCompNo 
				where wTranType='D' and wExpDeduct>0 and s.wCurrCode =@sBF_CurrCode
			OPEN BFExpSettle_cursor
			FETCH NEXT FROM BFExpSettle_cursor INTO @sBFSet_RefRID, @sBFSet_ExpDeduct
			WHILE  @@FETCH_STATUS = 0
			BEGIN
				IF (@sBF_ExpDeduct <=0) BREAK;
				IF @sBF_ExpDeduct <=@sBFSet_ExpDeduct
				BEGIN					
					insert into #sBFExpSettleDtlSum (wRefRID, wSettleBFExp)
						Select @sBFSet_RefRID, @sBF_ExpDeduct 
					SET @sBF_ExpDeduct=0
				END
				ELSE
				BEGIN					
					insert into #sBFExpSettleDtlSum (wRefRID, wSettleBFExp)
						Select @sBFSet_RefRID, @sBFSet_ExpDeduct 
					SET @sBF_ExpDeduct=@sBF_ExpDeduct - @sBFSet_ExpDeduct
				END
				FETCH NEXT FROM BFExpSettle_cursor INTO  @sBFSet_RefRID, @sBFSet_ExpDeduct
			END
			CLOSE BFExpSettle_cursor;
			DEALLOCATE BFExpSettle_cursor;
			FETCH NEXT FROM BFExp_cursor INTO @sBF_CurrCode, @sBF_ExpDeduct
		END;
	CLOSE BFExp_cursor;
	DEALLOCATE BFExp_cursor;

	---- Out 番 BFExp 數 
	UPDATE e set e.wExpDeduct =(e.wExpDeduct - s.wSettleBFExp)
	FROM #sCommListDtlSum e
	inner join #sBFExpSettleDtlSum s on e.wRID=s.wRefRID
	
	--//-------------------------------------------------------

	--Group Header
	insert into #sCommListDtlSum (wAgentCodeIn, wTranType, wSettleCompNo,  wTableType, wPlayType, wChipCode, wCurrCode, wCardCode, wRollType, wShowType, wRolling, wComm, 
									wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)		
		Select wAgentCodeIn,'H',  0, '', '', '', wCurrCode, '', '', '', sum(wRolling) as wRolling, sum(wComm) as wComm, '', '', 0, ''
				from #sCommListDtlSum 
				where wTranType='D'
				group by wAgentCodeIn, wCurrCode

	-- Round up the Comm when is decimal place 0.xxxx
	update e set e.wComm=round(e.wComm, 0)
	from #sCommListDtlSum e
	where wTranType='H'


	;with cteInstantCard as
	 (  /*
		select  wAgentCodeIn, wCurr as wCurrCode,  wCommOrg, 'A' as wShowType
			from #sCommListDtl where wComm_A_Play<>0
		union
		select  wAgentCodeIn, wCurr as wCurrCode,  wCommOrg, 'B' as wShowType
			from #sCommListDtl where wComm_B_Play<>0
		union
		select  wAgentCodeIn, wCurr as wCurrCode,  wCommOrg, 'BX' as wShowType
			from #sCommListDtl where wComm_BX_Play<>0
		*/
		--select  wAgentCodeIn, wCurr as wCurrCode, wCommOrg, '' as wShowType
		--	from #sCommListDtl	
		
		select  wAgentCodeIn, wCurr as wCurrCode, wCommOrg, 'A' as wShowType
			from #sCommListDtl where (wComm_A_Play<>0)
		union all
		select  wAgentCodeIn, wCurr as wCurrCode, wCommOrg, 'B' as wShowType
			from #sCommListDtl where wComm_B_Play<>0 or wComm_BX_Play<>0		
		
	 )
	insert into #sCommListDtlSum (wAgentCodeIn, wTranType, wSettleCompNo,  wTableType, wPlayType, wChipCode, wCurrCode, wCardCode, wRollType, wShowType, wRolling, wComm, 
									wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)
		Select wAgentCodeIn,'CD',  0, '', '', '', wCurrCode , '', '', wShowType, 0 as wRolling, sum(wCommOrg) as wComm, '', '', 0, ''
				from cteInstantCard				
				group by wAgentCodeIn, wCurrCode, wShowType 		

	-- Round up the Comm when is decimal place 0.xxxx
	update e set e.wComm=round(e.wComm, 0)
	from #sCommListDtlSum e
	where wTranType='CD'

	-- Cut off to 50 /100 				
	update e set wCommCutOff =	(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wComm AS bigint)),2) as int) < 50 
					THEN wComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wComm AS bigint)),2) as int)
					ELSE wComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wComm AS bigint)),2) as int) +50
				 END)
	from #sCommListDtlSum e where wTranType='H'

	update e set wCommDiff =wComm - wCommCutOff 
	from #sCommListDtlSum e 
	where wTranType='H'
	
	
--select * from #sCurrList
--select * from #sCommListDtl order by wCommDeductPriority
--select * from #sMthEndLst
--Select 'DtlSum', c.*, cu.wFxRate  from #sCommListDtlSum c
--	left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=c.wCurrCode


--select * from #sCommListDtl order by wBonusType
--select * from #sMthEndLst Where wBonusType !='' order by wTranType, wBonusType
--Select * From #sExpList c Where wFreeExp='Y' And round(c.wExpShare - c.wExpShareSettle,0) < 0
--		And wAgentCodeIn='1000010299'
--Select * From #sCommList c Where wAgentCodeIn='1000010299' 
/********************/
--return

--Test
--Select 10, * from #sMthEndLst;return;


	------------------------------------------------------------------------------------------------------------------
	-- Create Record 
	--Select sum(wCommissionCutOff) as 'COMMISION' from #sMthEndLst where wTranType ='H'

	
	---------------------------------------------------
	-- Check 即出咭是否足夠==>Sum(所有場)
	-----------------------------------------

	IF (@pCreateRec ='Y' or @pMode ='V')
	BEGIN
		declare @sCurTotComm numeric(18,4)
		declare @sCurDeposite numeric(18,4)
		declare @sCurCommLst nvarchar(100)	-- 即出地區
		declare @sCurDepositLst nvarchar(100)
		declare @sRemainChipLst nvarchar(100)

		/*
		Select @sCurTotComm=sum(wCurTotComm)  
		From #sMthEndLst e
		Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
		Where m.wAgentCodeIn Not In 
				(select wAgentCodeIn from #sAgentUnShowList) 
					and	(wC_Roll>0 or (wCurTotExp + wCurTotExp_Card)<>0 or wExpRemain <>0) 
					and e.wTranType ='H'
		group by e.wAgentCodeIn


	
					
		INSERT INTO #sInstCardDepositeLst (wCompNo , wCashChip , wSettleChip)
		SELECT	wCompNo, 
				SUM((CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END) * 
									(isnull(wCashChip,0) + isnull(wNNChip,0))) AS wBAmount,
				0  as wSettleChip
		FROM
        		eChipTran
		WHERE
				wAgentCodeIn = @sInstCardCodeIn
				--	In (SELECT wAgentCodeIn 
				--		FROM dbo.fnGetLevelListWithFilter(null, @pYearMth , 'N', 'N', '', @sInstCardCodeIn, 0, 'Y') 
				--		)
				AND	(wType = 'B')
		GROUP BY wCompNo
		*/

		-- 計算現時需要提取現金(Total In HKD)
		Select @sCurTotComm=sum(wComm/c.wFxRateDivide)		
		from #sCommListDtlSum s
		left join dbo.fnGetCurrListByDate('','HKD', @pDate) c on c.wCurr =s.wCurrCode 
		where s.wTranType='CD' and s.wShowType ='A'

		

		-- 計算現時可提取現金(各種貨幣By wCompNo, wCurrCode)
		INSERT INTO #sInstCardDepositeLst (wCompNo , wCurrCode, wCashChip , wSettleChip, wCashChipHKD)
			select m.wCompNo, wCurrCode, sum(m.wStoreCashChip - m.wHoldChipAmt) as wCashChip, 0 as wSettleChip,
					sum((m.wStoreCashChip - m.wHoldChipAmt)/c.wFxRateDivide) as wCashChipHKD
			from mAgentBal m with (nolock) 
			left join dbo.fnGetCurrListByDate('','HKD', @pDate) c on c.wCurr =m.wCurrCode
			where wAgentCodeIn=@sInstCardCodeIn
			group by wCompNo, m.wCurrCode 

		
		--Select  @sCurDeposite =sum(wCashChip) from #sInstCardDepositeLst
		
		-- 計算現時可提取現金(Total In HKD)
		select @sCurDeposite= sum(wCashChipHKD)
			from #sInstCardDepositeLst

		-- Check Check 是否足夠支付 (環球)
		if isnull(@sCurDeposite,0) < @sCurTotComm begin
			set @sStoreNegativeAmt =isnull((Select wStoreNegativeAmt from dbo.mAgent with (nolock) where wAgentCodeIn=@sInstCardCodeIn and wStoreNegative ='Y'),0) 
			if (isnull(@sCurDeposite,0) - @sCurTotComm) <  @sStoreNegativeAmt begin
				set @sRtnStatus =N'即出咭('+ isnull(@sInstCardCode,'')+N')不足以支付, 現存: ' + 
							dbo.FormatNumber(isnull(@sCurDeposite,0), 2, 1) +  '(HKD)'+			
							(case when @sStoreNegativeAmt<0 then N', 可負卡限存額:'+dbo.FormatNumber(@sStoreNegativeAmt, 2, 1) else '' end)
				goto ErrorHandle
			end
		end	
		
		if @pInstantCardCodeInBPlay<>''
		begin
			-- 計算現時需要提取現金(Total In HKD)
			Select @sCurTotComm=sum(wComm/c.wFxRateDivide)		
			from #sCommListDtlSum s
			left join dbo.fnGetCurrListByDate('','HKD', @pDate) c on c.wCurr =s.wCurrCode 
			where s.wTranType='CD' and s.wShowType ='B'

			-- 計算現時可提取現金(各種貨幣By wCompNo, wCurrCode)
			INSERT INTO #sBPlayCardDepositeLst (wCompNo , wCurrCode, wCashChip , wSettleChip, wCashChipHKD)
				select m.wCompNo, wCurrCode, sum(m.wStoreCashChip - m.wHoldChipAmt) as wCashChip, 0 as wSettleChip,
						sum((m.wStoreCashChip - m.wHoldChipAmt)/c.wFxRateDivide) as wCashChipHKD
				from mAgentBal m with (nolock) 
				left join dbo.fnGetCurrListByDate('','HKD', @pDate) c on c.wCurr =m.wCurrCode
				where wAgentCodeIn=@pInstantCardCodeInBPlay
				group by wCompNo, m.wCurrCode 
		

			--Select  @sCurDeposite =sum(wCashChip) from #sInstCardDepositeLst
		
			-- 計算現時可提取現金(Total In HKD)
			select @sCurDeposite= sum(wCashChipHKD)
				from #sBPlayCardDepositeLst

			-- Check Check 是否足夠支付 (環球)
			if isnull(@sCurDeposite,0) < @sCurTotComm begin
				set @sStoreNegativeAmt =isnull((Select wStoreNegativeAmt from dbo.mAgent with (nolock) where wAgentCodeIn=@pInstantCardCodeInBPlay and wStoreNegative ='Y'),0) 
				if (isnull(@sCurDeposite,0) - @sCurTotComm) <  @sStoreNegativeAmt begin
					set @sRtnStatus =isnull(@sBPlayCardCName,'')+N')不足以支付, 現存: ' + 
								dbo.FormatNumber(isnull(@sCurDeposite,0), 2, 1) +  '(HKD)'+			
								(case when @sStoreNegativeAmt<0 then N', 可負卡限存額:'+dbo.FormatNumber(@sStoreNegativeAmt, 2, 1) else '' end)							

					goto ErrorHandle
				end
			end	
		end

		/*
		-- Check Check 是否足夠支付 (本區)
		;with cteCommDtlSum as						-- 需支付不同貨幣的佣金
			(Select wCurrCode, sum(wComm) as wComm		
				from #sCommListDtlSum s
				where s.wTranType='CD' 
				group by s.wCurrCode
			),
		cteDepositeLst as							-- 現存(本區)有多少不同貨幣
			(Select  wCurrCode, sum(wCashChip) as wCashChip
				 from #sInstCardDepositeLst d
				 where wCompNo in (Select wCompNo from mCompany with (nolock) where wLocationGrp =@pLocationGrp )
				 group by d.wCurrCode 
			)
		insert into #sDepositeLst (wCurrCode, wComm, wCashChip, wRemainChip)
			Select c.wCurrCode, sum(c.wComm), sum(d.wCashChip), sum(d.wCashChip - c.wComm) as wRemainChip
			from cteCommDtlSum c
			inner join cteDepositeLst d on c.wCurrCode =d.wCurrCode 
			group by c.wCurrCode 
		
		if isnull((Select count(*) from #sDepositeLst where wRemainChip<0 ), 0)> 0 begin
				-- Commission 需支付佣金
				set @sCurCommLst=''
				;with cteCommLst as (
						Select (wCurrCode+':'+  dbo.FormatNumber(wComm,2,1)) as wItems
						from  #sDepositeLst						
					)
				Select @sCurCommLst=COALESCE(@sCurCommLst+'/', '')+wItems from cteCommLst
				set @sCurCommLst=(case when left(@sCurCommLst,1)='/' then right(@sCurCommLst, len(@sCurCommLst)-1) else @sCurCommLst end)
			
				-- Deposit 現存有關貨幣
				set @sCurDepositLst=''
				;with cteDepositLst as (
						Select (wCurrCode+':'+  dbo.FormatNumber(wCashChip,2,1)) as wItems
						from  #sDepositeLst
					)
				Select @sCurDepositLst=COALESCE(@sCurDepositLst+'/', '')+wItems from cteDepositLst
				set @sCurDepositLst=(case when left(@sCurDepositLst,1)='/' then right(@sCurDepositLst, len(@sCurDepositLst)-1) else @sCurDepositLst end)
				
				-- Remamin Outstanding 還欠貨幣
				set @sRemainChipLst=''
				;with cteRemainLst as (
						Select (wCurrCode+':'+  dbo.FormatNumber(wRemainChip* -1,2,1)) as wItems
						from  #sDepositeLst
						where wRemainChip < 0						
					)
				Select @sRemainChipLst=COALESCE(@sRemainChipLst+'/', '')+wItems from cteRemainLst
				set @sRemainChipLst=(case when left(@sRemainChipLst,1)='/' then right(@sRemainChipLst, len(@sRemainChipLst)-1) else @sRemainChipLst end)
				
				set @sRtnStatus =N'(本區)即出咭('+ @sInstCardCode+N')不足支付,' + char(13)+
								 N'需付:'+ @sCurCommLst +char(13)+
								 N'現存有關貨幣: '+ @sCurDepositLst +char(13)+
								 N'還欠:'+ @sRemainChipLst

				set @sRtnStatus=left(@sRtnStatus,100)
			goto ErrorHandle			
		end
		*/		
		Select @sIsInternalUse=wInternalUse from dbo.mAgent with (nolock) where wAgentCodeIn=@sInstCardCodeIn and wStoreNegative ='Y' and wInternalUse ='Y'
		set @sIsInternalUse=isnull(@sIsInternalUse,'') 
	END



/*
	-- Check ===>Is Paid by HKD
	if (Select count(*) from #sMthEndLst where wTranType='H' and wSettleCurrCode ='HKD')>0
	BEGIN
		declare @sExpRemain numeric(18,4)
		declare @sExp_RowID bigint, @sExp_CurTotComm numeric(18,4)
		Select @sExpRemain = sum(isnull(wExpRemain,0)) from #sMthEndLst where wTranType='H' group by wAgentCodein
		if @sExpRemain>0 
		BEGIN
			DECLARE dExp_cursor CURSOR FOR
				SELECT wRowid, wCurTotComm From #sMthEndLst Where wTranType='D' and wCurTotComm>0 
					order by (case when wCurrCode=@sLocationCurrCode then 0 else 1 end), 
						  wCurTotComm desc, wCurrCode 
			OPEN dExp_cursor;
			FETCH NEXT FROM dExp_cursor INTO @sExp_RowID, @sExp_CurTotComm
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sExpRemain = 0) BREAK;	
				IF @sExpRemain > 0
				BEGIN
					IF (@sExpRemain >= @sExp_CurTotComm)
					BEGIN				
						Update #sMthEndLst Set wExpRemain = @sExp_CurTotComm Where wRowID =@sExp_RowID;					
						SET @sExpRemain = @sExpRemain - @sExp_CurTotComm;					
					END
					ELSE
					BEGIN				
						Update #sMthEndLst Set wExpRemain =@sExpRemain where wRowID =@sExp_RowID;
						SET @sExpRemain= 0;					
					END				
				END			
				------
				FETCH NEXT FROM dExp_cursor INTO @sExp_RowID, @sExp_CurTotComm
			END;
			CLOSE dExp_cursor;
			DEALLOCATE dExp_cursor;
		END
		
		-- Details
		update e set wCommissionHKD  = (wCurTotComm - wExpRemain )  * wFxRateCurrToHKD / wFxRateDivideCurrToHKD
		from #sMthEndLst e where wTranType ='D' 
		-- Header
		update e set wCommissionHKD  =round((Select sum(wCommissionHKD) from #sMthEndLst where wTranType ='D' and wCompNo =e.wCompNo),0)
			from #sMthEndLst e where e.wTranType ='H' 

		Update e Set wCommissionCutoffHKD= round(isnull(wCommissionHKD,0) + isnull(f.wCommHKD,0),0)
			From #sMthEndLst e Left Join
				(Select wAgentCodeIn, SUM(wCommissionHKD) as wCommHKD From #sMthEndLst
					Where wTranType = 'H' And wCompNo !=(Select Top 1 wCompNo from #sLocCompList) Group by wAgentCodeIn) as f
					on f.wAgentCodeIn=e.wAgentCodeIn
			Where e.wTranType = 'H'  And e.wCompNo =(Select Top 1 wCompNo from #sLocCompList)  
				  
		Update e Set wCommissionCutOffHKD =
					(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) < 50 
						THEN wCommissionCutOffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int)
						ELSE wCommissionCutOffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) +50
					 END)
			From #sMthEndLst e  
			Where wCommissionCutOff >0 and wTranType ='H'

	END
*/
	--Test
	--Select * From #sBFDrinkLst
	--Test


	IF (@pCreateRec = 'Y')
	BEGIN		
		-------------------------------------------------------------------------------------
		--- Get RowID
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint, @sCageCodeIn nvarchar(10)
		Declare @sSettleDate datetime, @sSettleTranNo nvarchar(20), @sSettleSeqNo as nvarchar(6)
		Declare @sCheckAmt NUMERIC(18,4)
		
		-- eChipTran Transfer
		declare @cuCompNo int, @cuCashChip numeric(18,4), @cuSettleChip numeric(18,4)
		declare @cuFrCompCName nvarchar(30), @sTmpAmt numeric(18,4)
		declare @cuRemark nvarchar(500), @cuType nvarchar(10), @cuStoreC_CodeIn varchar(14), @cuStoreC_CustCodeIn varchar(14)
		declare @cuCurrCode nvarchar(5), @cuFxRate numeric(12,6)
		declare @sTmpStr nvarchar(max), @sTmpRowID int, @sBatchNo nvarchar(15)
		declare @sTmpCustomerRID bigint, @sTmpRecCount bigint
		declare @sTmpP1XML xml, @sTmpP2XML xml, @sRtnCode int, @sErrMsg nvarchar(max)

		
		set @sRefChipMoveTranNo=null				

	
		
	-- Start Begin Tran
	BEGIN TRY

				-------------------------------------------------------------------------------------
		-- Rolling 
		---------------	
			declare @sRecRollOpenStatus NUMERIC(18,4), @sRecRollInstantCardOpenStatus NUMERIC(18,4)
			Select @sRecCount = count(*)+1 from 
							(Select s.wCompNo, s.wAgentCodeIn from #sMthEndLst s where wC_Roll + wS_Roll +wI_Roll +wCI_Roll+wMI_Roll >0 and wTranType ='H' group by s.wCompNo, s.wAgentCodeIn) as s
			if @sRecCount >0 
			 begin
				--------------------------------------
			    -- Rolling Header
				
				/*				
				-- The process will handled by spa.eRollTranRecordInsertXML				
				*/

/*
			-- 勾取代理 轉碼數 
			delete from #sRollTranOpenStatusList
			insert into #sRollTranOpenStatusList (wCompNo, wAgentCodeIn, wTranNo, wRolling, wType, wCurrCode, wFxRate)
				Select rd.wCompNo, t.wAgentCodeIn, t.wTranNo, sum(isnull(rr.wRollRatio,0)) as wRolling,
				'D' as wType, t.wCurrCode, t.wFxRate
				From eRollTranDtl rd
					Left Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
					Left Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID			
				Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
					  And t.wAgentCodeIn = @pAgentCodeIn
					  And (@pCompLst ='' Or rd.wCompNo in (Select wCompNo from #sCompList_Instant ))
					  and t.wAgentCodeIn not in (Select wAgentCodeIn from eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M')
					  And rr.wRollTypeCode In ('C')
					  And t.wStatus ='O'
				Group by rd.wCompNo, t.wAgentCodeIn, t.wTranNo 
				Having sum(isnull(rr.wRollRatio,0)) <>0
				Order by rd.wCompNo 
			
			-- Header
			insert into #sRollTranOpenStatusList (wCompNo, wAgentCodeIn, wTranNo, wRolling, wType, wCurrCode, wFxRate)
				Select	r.wCompNo, @pAgentCodeIn, 
						'' as wTranNo,
						sum(wC_Roll) as wRolling,
						'H' as wType,
						r.wCurrCode, r.wFxRate							
				from #sMthEndLst r 	where wC_Roll>0 and wTranType ='H' group by r.wCompNo 

		
			
			-- Loop with update Settle
			set @sCurCompNo=0
			DECLARE cuTran CURSOR local static read_only		
			FOR 
				SELECT wCompNo, wTranNo, wRolling FROM #sRollTranOpenStatusList where wType='D' order by wCompNo, wRolling	
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @sRollDtlSettleCompNo, @sRollDtlSettleTranNo, @sRollDtlSettleRolling
			WHILE (@@FETCH_STATUS = 0)
			BEGIN

				if @sCurCompNo<> @sRollDtlSettleCompNo begin
					SELECT @sCurCompNo=wCompNo, @sCurRollSettleRolling=wRolling 
					FROM #sRollTranOpenStatusList 
					where wCompNo=@sRollDtlSettleCompNo and wType='H'
				end
				if (@sCurRollSettleRolling>=@sRollDtlSettleRolling) begin     
					set @sCurRollSettleRolling = @sCurRollSettleRolling - @sRollDtlSettleRolling					
					update #sRollTranOpenStatusList set wRollingSettle=@sRollDtlSettleRolling
					where wCompNo =@sRollDtlSettleCompNo and wTranNo=@sRollDtlSettleTranNo
				end
				else if (@sCurRollSettleRolling<@sRollDtlSettleRolling) begin					
					update #sRollTranOpenStatusList set wRollingSettle=@sCurRollSettleRolling
					where wCompNo =@sRollDtlSettleCompNo and wTranNo=@sRollDtlSettleTranNo
					set @sCurRollSettleRolling =0
				end
				
				FETCH NEXT FROM cuTran INTO  @sRollDtlSettleCompNo, @sRollDtlSettleTranNo, @sRollDtlSettleRolling
			END
			CLOSE cuTran
			DEALLOCATE cuTran

			-- Update O/S Settled Rolling at Header
			update h
			set wRollingSettle=h.wRolling- isnull((Select sum(wRollingSettle) 
											from #sRollTranOpenStatusList 
											where wCompNo=h.wCompNo and wType='D'),0)
			from #sRollTranOpenStatusList h where wType='H' 

			-- Move header's Settled Rolling to one of Detail Tran
			update d set wRollingSettle = wRollingSettle + (Select sum(wRollingSettle) from #sRollTranOpenStatusList where wType='H' and wCompNo=d.wCompNo)
			from #sRollTranOpenStatusList d 
			where d.wType='D' 
				and wTranNo in (Select Top 1 wTranNo from #sRollTranOpenStatusList where wCompNo=d.wCompNo and wType='D' order by wRollingSettle)
			
			-- Clear Settle Roll after moved the Settled Rolling to one of Detail Tran
			update h set wRollingSettle=0
			from #sRollTranOpenStatusList h 
			where	h.wType='H' 
					and h.wCompNo in (Select wCompNo from  #sRollTranOpenStatusList where wType='D' and wCompNo=h.wCompNo)

						
			delete from #sRollTranDtl
			
			insert into #sRollTranDtl (wCompNo, wCageCodeIn , 
										wTranNo,
										wCardCode,
										wRolling, 
										wRemark, 
										wSetType, 
										wPeriodCodeIn, 
										wAgentCodeIn,
										wCName, wLineGrp, 
										wCageCName)			
			Select	wCompNo, cast(wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,
					wTranNo, 
					'' as wCardCode,
					wRollingSettle*-1,					
					'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
											N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
											N' 即出:'+dbo.FormatNumber (cast(wRollingSettle as decimal (38, 4))/10000,4,1)+N'萬]' as wRemark,
					--(case when wTranNo<>'' then 'NORM' else 'KEY' end) as wSetType,
					'KEY' as wSetType,
					CAST(wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
					wAgentCodeIn,
					@sAgentCName, 
					@sLineGrp,
					(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as nvarchar(2))+ '00000001') as wCageName
			from #sRollTranOpenStatusList where wRollingSettle >0
		
			-- 轉碼數轉入 即出咭
			delete from #sRollTranOpenStatusList
			insert into #sRollTranOpenStatusList (wCompNo, wAgentCodeIn, wTranNo, wRolling, wType)
				Select rd.wCompNo, t.wAgentCodeIn, t.wTranNo, 0 as wRolling,
				'D' as wType
				From eRollTranDtl rd
					Left Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
					Left Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID			
				Where rd.wYear = @sYear And rd.wMonth = @sMonth 				 
					  And t.wAgentCodeIn = @sInstCardCodeIn
					  And rd.wCompNo in (Select wCompNo from #sCompList_Instant )	
					  And t.wStatus ='O'
				Group by rd.wCompNo, t.wAgentCodeIn, t.wTranNo 				
				Order by rd.wCompNo 
	
			
			insert into #sRollTranDtl (wCompNo, wCageCodeIn, 
									wTranNo,
									wCardCode,
									wRolling, 
									wRemark, 
									wSetType, 
									wPeriodCodeIn, 
									wAgentCodeIn,
									wCName, wLineGrp, 
									wCageCName)				
				select  s.wCompNo, 
					cast(s.wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,
							s.wTranNo as wTranNo,
							'' as wCardCode,
							s.wRolling,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
							N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
							N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
							N'轉碼數轉入' as wRemark,
							--(case when s.wTranNo<>'' then 'NORM' else 'KEY' end) as wSetKey,
							'KEY' as wSetType,
							CAST(s.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@sInstCardCodeIn,
							@sInstCardCName,  @sInstCardLineGrp, 
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(s.wCompNo as nvarchar(2))+ '00000001') as wCageName		
				from (Select r.wCompNo, isnull(p.wTranNo,'') as wTranNo, sum(wC_Roll + wS_Roll +wI_Roll +wCI_Roll) as wRolling							
								from #sMthEndLst r 
								left join (Select wCompNo, isnull(max(wTranNo), '') as wTranNo from #sRollTranOpenStatusList group by wCompNo) as p on p.wCompNo =r.wCompNo 
								where wC_Roll + wS_Roll +wI_Roll +wCI_Roll >0 and wTranType ='H'
								group by r.wCompNo, p.wTranNo) as s
*/
		-- A Play Rolling
		if isnull((Select count(*) from #sRollList where isnull(wShowType,'')=''), 0)>0
		begin
			insert into #sRollTranDtl (wCompNo, wCageCodeIn, 
									wTranNo,
									wTableType,
									wChipCode, 
									wCurrCode,
									wCardCode,
									wRollTypeCode,
									wRolling, 
									wRemark, 
									wSetType, 
									wPeriodCodeIn, 
									wAgentCodeIn,
									wCName, wLineGrp, 
									wCageCName,									
									wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)				
				
				-- A Play RollTypeCode= C 轉碼轉入 即出咭
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType as wTableType,
							s.wChipCode,
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'C' as wRollTypeCode,
							s.wRolling,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
							N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
							N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
							N'轉碼轉入' as wRemark,						 
							'KEY' as wSetType,
							CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@sInstCardCodeIn,
							@sInstCardCName,  @sInstCardLineGrp, 
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(s.wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, '' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(wC_Roll - isnull(s.wC_Roll_B_BX_Play,0)) as wRolling,   
									max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay							
									from #sMthEndLst r
									left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode,
													 sum((case when wShowType in ('B','BX') then wRolling else 0 end)) as wC_Roll_B_BX_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												from 
													#sRollList
												where
													wRollTypeCode='C' 
												group by 
													wCompNo, wTableType, wCardCode, wCurr, wChipCode, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode and s.wChipCode =r.wChipCode
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay  
									where (wC_Roll - isnull(s.wC_Roll_B_BX_Play,0))<>0 and wTranType ='D'
									group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				
				union
				-- A Play RollTypeCode= MI  轉碼轉入 即出咭
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType as wTableType,
							s.wChipCode,
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'MI' as wRollTypeCode,
							s.wRolling,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
							N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
							N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
							N'轉碼轉入' as wRemark,						 
							'KEY' as wSetType,
							CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@sInstCardCodeIn,
							@sInstCardCName,  @sInstCardLineGrp, 
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(s.wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, '' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(wMI_Roll - isnull(s.wMI_Roll_B_BX_Play,0)) as wRolling,   
									max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay							
									from #sMthEndLst r
									left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode,
													 sum((case when wShowType in ('B','BX') then wRolling else 0 end)) as wMI_Roll_B_BX_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												from 
													#sRollList
												where 
													wRollTypeCode='MI' 
												group by 
													wCompNo, wTableType, wCardCode, wCurr, wChipCode, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode and s.wChipCode =r.wChipCode
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay  
									where 
										(wMI_Roll - isnull(s.wMI_Roll_B_BX_Play,0)<>0) 
										and wTranType ='D'
									group by 
										r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- A Play RollTypeCode= C    扣代理 轉碼
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType,
							s.wChipCode, 
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'C' as wRollTypeCode,
							s.wRolling*-1,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
											N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
											N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]' as wRemark,
							'KEY' as wSetType,
							CAST(wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@pAgentCodeIn,
							@sAgentCName, 
							@sLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, '' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(wC_Roll - isnull(s.wC_Roll_B_BX_Play,0)) as wRolling,  
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay
								from #sMthEndLst r 
								left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode,
													 sum((case when wShowType in ('B','BX') then wRolling else 0 end)) as wC_Roll_B_BX_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											from 
												#sRollList
											where 
												wRollTypeCode='C' 
											group by 
												wCompNo, wTableType, wCardCode, wCurr, wChipCode, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
								where (wC_Roll - isnull(s.wC_Roll_B_BX_Play,0)) <>0 and wTranType ='D'
								group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- A Play RollTypeCode= MI    扣代理 轉碼
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType,
							s.wChipCode, 
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'MI' as wRollTypeCode,
							s.wRolling*-1,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
											N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
											N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]' as wRemark,
							'KEY' as wSetType,
							CAST(wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@pAgentCodeIn,
							@sAgentCName, 
							@sLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, '' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(wMI_Roll - isnull(s.wMI_Roll_B_BX_Play,0)) as wRolling,  
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay
								from #sMthEndLst r 
								left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode,
													 sum((case when wShowType in ('B','BX') then wRolling else 0 end)) as wMI_Roll_B_BX_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											from 
												#sRollList
											where 
												wRollTypeCode='MI' 
											group by 
												wCompNo, wTableType, wCardCode, wCurr, wChipCode, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
								where (wMI_Roll - isnull(s.wMI_Roll_B_BX_Play,0)) <>0 and wTranType ='D'
								group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
		end

		-- B Play Rolling
		if @pInstantCardCodeInBPlay<>''
		begin
				insert into #sRollTranDtl (wCompNo, wCageCodeIn, 
									wTranNo,
									wTableType,
									wChipCode, 
									wCurrCode,
									wCardCode,
									wRollTypeCode,
									wRolling, 
									wRemark, 
									wSetType, 
									wPeriodCodeIn, 
									wAgentCodeIn,
									wCName, wLineGrp, 
									wCageCName,									
									wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay)				
				-- B Play, RollTypeCode=C
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType as wTableType,
							s.wChipCode,
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'C' as wRollTypeCode,
							s.wRolling,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
							N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
							N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
							N'轉碼(B數)轉入' as wRemark,						 
							'KEY' as wSetType,
							CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							--@pInstantCardCodeInBPlay,
							--@sBPlayCardCName,  @sBPlayCardLineGrp, 
							@sInstCardCodeIn,
							@sInstCardCName,  @sInstCardLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(s.wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, 'B' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll_B_Play,0)) as wRolling,   
									max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay							
									from #sMthEndLst r
									left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType,
													 sum((case when wShowType ='B' then wRolling else 0 end)) as wC_Roll_B_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												from 
													#sRollList
												where
													wRollTypeCode='C' 
												group by 
													wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode 
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wPlayType=r.wPlayType
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
									where isnull(s.wC_Roll_B_Play,0)>0 and wTranType ='D'
									group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- B Play, RollTypeCode=MI
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType as wTableType,
							s.wChipCode,
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'MI' as wRollTypeCode,
							s.wRolling,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
							N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
							N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
							N'轉碼(B數)轉入' as wRemark,						 
							'KEY' as wSetType,
							CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							--@pInstantCardCodeInBPlay,
							--@sBPlayCardCName,  @sBPlayCardLineGrp, 
							@sInstCardCodeIn,
							@sInstCardCName,  @sInstCardLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(s.wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, 'B' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wMI_Roll_B_Play,0)) as wRolling,   
									max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay							
									from #sMthEndLst r
									left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType,
													 sum((case when wShowType ='B' then wRolling else 0 end)) as wMI_Roll_B_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												from 
													#sRollList
												where
													wRollTypeCode='MI' 
												group by 
													wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode 
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wPlayType=r.wPlayType
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
									where isnull(s.wMI_Roll_B_Play,0)>0 and wTranType ='D'
									group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- 即出咭 BX Play, RollTypeCode=C
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType as wTableType,
							s.wChipCode,
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'C' as wRollTypeCode,
							s.wRolling,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
							N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
							N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
							N'轉碼(BX數)轉入' as wRemark,						 
							'KEY' as wSetType,
							CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							--@pInstantCardCodeInBPlay,
							--@sBPlayCardCName,  @sBPlayCardLineGrp, 
							@sInstCardCodeIn,
							@sInstCardCName,  @sInstCardLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(s.wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, 'BX' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll_BX_Play,0)) as wRolling,   
									max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay							
									from #sMthEndLst r
									left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType,
													 sum((case when wShowType ='BX' then wRolling else 0 end)) as wC_Roll_BX_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												from 
													#sRollList
												where
													wRollTypeCode='C' 
												group by 
													wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode
														and s.wIsMthInterestRoll=r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wPlayType =r.wPlayType
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
									where isnull(s.wC_Roll_BX_Play,0)>0 and wTranType ='D'
									group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- 即出咭 BX Play, RollTypeCode=MI
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType as wTableType,
							s.wChipCode,
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'MI' as wRollTypeCode,
							s.wRolling,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
							N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
							N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
							N'轉碼(BX數)轉入' as wRemark,						 
							'KEY' as wSetType,
							CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							--@pInstantCardCodeInBPlay,
							--@sBPlayCardCName,  @sBPlayCardLineGrp, 
							@sInstCardCodeIn,
							@sInstCardCName,  @sInstCardLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(s.wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, 'BX' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wMI_Roll_BX_Play,0)) as wRolling,   
									max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay							
									from #sMthEndLst r
									left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType,
													 sum((case when wShowType ='BX' then wRolling else 0 end)) as wMI_Roll_BX_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												from 
													#sRollList
												where
													wRollTypeCode='MI' 
												group by 
													wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
												) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode
														and s.wIsMthInterestRoll=r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wPlayType =r.wPlayType
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
									where isnull(s.wMI_Roll_BX_Play,0)>0 and wTranType ='D'
									group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- 代理 B Play, RollTypeCode=C
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType,
							s.wChipCode, 
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'C' as wRollTypeCode,
							s.wRolling*-1,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
											N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
											N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬](B數)' as wRemark,
							'KEY' as wSetType,
							CAST(wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@pAgentCodeIn,
							@sAgentCName, 
							@sLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, 'B' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll_B_Play,0)) as wRolling,  
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay
								from #sMthEndLst r 
								left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType,
													 sum((case when wShowType ='B' then wRolling else 0 end)) as wC_Roll_B_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											from 
												#sRollList
											where 
												wRollTypeCode='C' 
											group by 
												wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode 
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wPlayType =r.wPlayType
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
								where isnull(s.wC_Roll_B_Play,0) >0 and wTranType ='D'
								group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- 代理 B Play, RollTypeCode=MI
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType,
							s.wChipCode, 
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'MI' as wRollTypeCode,
							s.wRolling*-1,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
											N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
											N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬](B數)' as wRemark,
							'KEY' as wSetType,
							CAST(wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@pAgentCodeIn,
							@sAgentCName, 
							@sLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, 'B' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wMI_Roll_B_Play,0)) as wRolling,  
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay
								from #sMthEndLst r 
								left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType,
													 sum((case when wShowType ='B' then wRolling else 0 end)) as wMI_Roll_B_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											from 
												#sRollList
											where 
												wRollTypeCode='MI' 
											group by 
												wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode 
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wPlayType =r.wPlayType
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
								where isnull(s.wMI_Roll_B_Play,0) >0 and wTranType ='D'
								group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- 代理 BX Play, RollTypeCode=C
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType,
							s.wChipCode, 
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'C' as wRollTypeCode,
							s.wRolling*-1,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
											N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
											N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬](BX數)' as wRemark,
							'KEY' as wSetType,
							CAST(wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@pAgentCodeIn,
							@sAgentCName, 
							@sLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, 'BX' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll_BX_Play,0)) as wRolling,  
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay
								from #sMthEndLst r 
								left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType,
													 sum((case when wShowType ='BX' then wRolling else 0 end)) as wC_Roll_BX_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											from 
												#sRollList
											where 
												wRollTypeCode='C' 
											group by 
												wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode 
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wPlayType =r.wPlayType
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
								where isnull(s.wC_Roll_BX_Play,0) >0 and wTranType ='D'
								group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
				union
				-- 代理 BX Play, RollTypeCode=MI
				select  s.wCompNo, 
					cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,
							'' as wTranNo,
							s.wTableType,
							s.wChipCode, 
							s.wCurrCode,
							s.wCardCode as wCardCode,
							'MI' as wRollTypeCode,
							s.wRolling*-1,
							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
											N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
											N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬](BX數)' as wRemark,
							'KEY' as wSetType,
							CAST(wCompNo as varchar(2)) +'_' + @sYearMth + '_00' as wPeriodCodeIn,
							@pAgentCodeIn,
							@sAgentCName, 
							@sLineGrp,
							(Select Top 1 wCName from dbo.mCage where wCageCodeIn =cast(wCompNo as varchar(2))+ '00000001') as wCageName,
							wFxRateCurrToLocal as wFxRate, 'BX' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay
					from (Select r.wCompNo, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wMI_Roll_BX_Play,0)) as wRolling,  
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay
								from #sMthEndLst r 
								left join (Select wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType,
													 sum((case when wShowType ='BX' then wRolling else 0 end)) as wMI_Roll_BX_Play,
													 wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											from 
												#sRollList
											where 
												wRollTypeCode='MI' 
											group by 
												wCompNo, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
											) as s on s.wCompNo =r.wCompNo 
														and s.wTableType =r.wTableType 
														and s.wCardCode =r.wCardCode 
														and s.wCurr=r.wCurrCode 
														and s.wChipCode =r.wChipCode 
														and s.wIsMthInterestRoll =r.wIsMthInterestRoll 
														and s.wIsLocalCapital =r.wIsLocalCapital
														and s.wPlayType =r.wPlayType
														and s.wFxRate=r.wFxRateRoll
														and s.wRefNoBPlay=r.wRefNoBPlay 
								where isnull(s.wMI_Roll_BX_Play,0) >0 and wTranType ='D'
								group by r.wCompNo, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay) as s
					
		end
		
		-- Get B /BX TranNo by RefNo B /BX 數 要入番原本條Tran. No 否則當Void 即出時找不到
		update e set 
			e.wTranNo=rt.wTranNo
		from 
			#sRollTranDtl e 
		inner join 
			eRollTran rt on rt.wRefNoBPlay =e.wRefNoBPlay 
		where 
			e.wAgentCodeIn =@pAgentCodeIn
			and isnull(e.wShowType, '') in ('B', 'BX') and isnull(e.wRefNoBPlay,'')<>''


		-- Group 即出咭為冇 Card No. 
		update e set e.wCardCode =''
		from #sRollTranDtl e 
		where e.wAgentCodeIn =@sInstCardCodeIn
			
		-- 2016-08-10 因IsLocalCapital Y/N 不可共存在同一Set eRollTranDtl by wTranNo, 故此要分開Header and Detail
		-- 加個KeyNo 去處理何時Set eRollTran.wStatus 'C' or 'O'
		update e 
			set e.wRemark='[[['+cast(e.wKeyNo as varchar)+']]]' +e.wRemark
		from 
			#sRollTranDtl e
		where 
			isnull(e.wShowType,'')='' 
			and isnull(e.wTranNo,'') =''


		-- 如果, 有Roling 未離場Status='O', 先處理相對同類先
		;with cteOpenRoll as (
			Select 
				d.wAgentCodeIn, d.wCompNo, h.wCardCode, h.wChipCode, d.wCurrCode, isnull(h.wPlayType,'') as wPlayType, max(d.wIsLocalCapital) as wIsLocalCapital
			from	
				dbo.eRollTran h 
			inner join 
				dbo.eRollTranDtl d on d.wTranNo =h.wTranNo
			where 
				h.wStatus='O' and isnull(h.wShowType ,'')=''
				and d.wAgentCodeIn in (Select wAgentCodeIn from #sRollTranDtl)
				and d.wYear +d.wMonth = @sYearMth
			group by
				d.wAgentCodeIn, d.wCompNo, h.wCardCode, h.wChipCode, d.wCurrCode, isnull(h.wPlayType,'')
		)		
		update s
			set s.wSortKey =0 
		from 
			#sRollTranDtl s
		inner join 
			cteOpenRoll r on r.wAgentCodeIn=s.wAgentCodeIn 
							and r.wCompNo=s.wCompNo and  r.wCardCode =s.wCardCode 
							and r.wChipCode=s.wChipCode and r.wCurrCode=s.wCurrCode
							and r.wPlayType=isnull(s.wPlayType,'') and r.wIsLocalCapital=s.wIsLocalCapital
		
		
			--update r  set r.wChipCode=m.wCurrCode
			--from #sRollTranDtl r
			--inner join mCompany m on m.wCompNo=r.wCompNo 

			

			---------------------------------------------------
			-- Force Leave (Instant Card Only)			
			/*
			;with cteRollDtlTranNo as(
				Select wTranNo from eRollTranDtl 
					where wSettleInstantTranNo=@sSettleTranNo and wAgentCodeIn=@sInstCardCodeIn 
				group by wTranNo
			)
			update h set h.wStatus='C',
						 h.wOutDateTime=SYSDATETIME()
			from eRollTran h
			inner join eRollTranDtl d on h.wTranNo=d.wTranNo 
			where d.wSettleInstantTranNo=@sSettleTranNo 
					and d.wAgentCodeIn=@sInstCardCodeIn and h.wStatus='O'
					and d.wTranNo not in (Select wTranNo from eRollTranDtl 
											where wSettleInstantTranNo!=@sSettleTranNo
													and wTranNo in (Select wTranNo from cteRollDtlTranNo)
										  )
			*/							  		

			--Test
			/*
			select h.wChipCode, h.wCurrCode, d.wCurrCode, * from eRollTran h
			inner join eRollTranDtl d on h.wTranNo=d.wTranNo where d.wSettleInstantTranNo=@sSettleTranNo
			*/


		end

		BEGIN TRAN InstantTran
			Declare @cuCurr varchar(3)
			Declare @cuComm numeric(18,4)
 
			DECLARE cuCurrency CURSOR local static read_only		
			FOR 
				Select wCurrCode, wComm 
				from #sCommListDtlSum s
				where wTranType='CD' and wShowType ='A' 			
			OPEN cuCurrency
			FETCH NEXT FROM cuCurrency INTO @cuCurr, @cuComm
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
					------------------------------------------------------------
					-- 如當廳即出咭存款不足時, 先要由其他廳存入
					--IF @sCurTotComm>isnull((Select wCashchip from #sInstCardDepositeLst where wCompNo=@pCompNo), 0) and (@sIsInternalUse <>'Y' or @sEnableIntCardOpt='N')  -- 非內部咭才可做Transfer

					IF @cuComm>isnull((Select wCashChip from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr), 0) and (@sIsInternalUse <>'Y' or @sEnableIntCardOpt='N')  -- 非內部咭才可做Transfer
					BEGIN	
						if isnull((Select wCashchip from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr), 0)>0 
							-- 先扣減自己場
							set @sTmpAmt=@cuComm - isnull((Select wCashchip from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr), 0)
						else
							set @sTmpAmt=@cuComm

						--Remove the local CompNo
						delete from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr
					END
					ELSE	-- 即是自已場足夠扣
					BEGIN						
						set @sTmpAmt=0
						delete from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr
					END
					IF @sTmpAmt >0 
					BEGIN 
						-- Loop for Settle of Current CashChip
						DECLARE cuTran CURSOR local static read_only		
						FOR 
							Select e.wCompNo, e.wCashChip 
							from #sInstCardDepositeLst e
							inner join dbo.mCompany m with (nolock) on m.wCompNo=e.wCompNo
							where e.wCashChip >0 and e.wCurrCode =@cuCurr
									and m.wLocationGrp =@pLocationGrp
							order by (case when m.wCompNo =95 then 1 else 0 end), e.wCashChip desc 			-- 中央排最後				
							--order by (case when m.wLocationGrp =@pLocationGrp then 0 else 1 end), e.wCashChip desc 
						OPEN cuTran
						FETCH NEXT FROM cuTran INTO @cuCompNo, @cuCashChip
						WHILE (@@FETCH_STATUS = 0)
						BEGIN
							if @cuCashChip >=@sTmpAmt 
							begin
								update #sInstCardDepositeLst set wSettleChip =@sTmpAmt where wCompNo =@cuCompNo and wCurrCode =@cuCurr
								break 
							end	
							else 
							begin
								update #sInstCardDepositeLst set wSettleChip =wCashChip where wCompNo =@cuCompNo and wCurrCode =@cuCurr
								set @sTmpAmt=@sTmpAmt - @cuCashChip
							end
							FETCH NEXT FROM cuTran INTO  @cuCompNo, @cuCashChip
						END
						CLOSE cuTran
						DEALLOCATE cuTran
					END			
				FETCH NEXT FROM cuCurrency INTO  @cuCurr, @cuComm
			END
			CLOSE cuCurrency
			DEALLOCATE cuCurrency
			-- Remove the Unsettled CompNo list
			delete from #sInstCardDepositeLst where wSettleChip=0

			Select Top 1 
				@sTmpCustomerRID =c.RowID
			from 
				dbo.mCustomer c with (nolock)
			left join 
				dbo.mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn and m.wCName =c.wCustCName 
			where 
				m.wAgentCodeIn =@sInstCardCodeIn and c.wCustCName=@sInstCardCName and c.wStatus='A' and c.wType='CHIP'
			
			if isnull(@sTmpCustomerRID,0)=0
			begin
				-- Create New Customer
				Set @sRecCount = 1
				EXEC spaGetRowID @sCompNoMain, 'mCustomer', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)	

				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, 
										wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo , cast(@pCompNo as varchar(2))+'00000001' as wCageCodeIn, 
										@sInstCardCodeIn,  @sInstCardCName, null as wCustEName, null as wNickName, 
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, @pUpdBy as wUpdBy, getdate() as wUpdDt, 
										null as wIDNo, null as wEliteCodeIn				
					
				set  @sTmpCustomerRID=@sStartRID 
			end

			-- using Transfer Center
			DECLARE @sXMLStr nvarchar(max)
			DECLARE @sGuid varchar(30)
			DECLARE @sTransferCtrRtnCode int
			DECLARE @sTransferCtrErrMessage nvarchar(2000)

			
			if exists (select wCurrCode, sum(wSettleChip) from 	#sInstCardDepositeLst group by wCurrCode having sum(wSettleChip)>0)
			begin
				set @sGuid= dbo.fnGetGuid(@sCompNoMain, 'INS')	
				insert into #sCommListDtlSum (wAgentCodeIn,	wTranType, wSettleCompNo, wRollType, wTableType, wPlayType,	wChipCode, wCurrCode,
											  wCardCode, wShowType,	wRolling ,	wComm,	wCommCutOff, wCommDiff,	wExpDeduct,	wReferRID,
											  wIsMthInterestRoll, wIsLocalCapital,	wFxRateRoll, wRefNoBPlay, wCommOrg,	wGuid)
				select 	@sInstCardCodeIn, 'TC' as wTranType, 0 as wSettleCompNo	, '' as wRollType, '' as wTableType, 
						'' as wPlayType, '' as wChipCode, '' as wCurrCode, '' as wCardCode, '' as wShowType,	
						0 as wRolling ,	0 as wComm,	0 as wCommCutOff, 0 as wCommDiff,	0 as wExpDeduct, @sTmpCustomerRID as wReferRID,
						'N' as wIsMthInterestRoll, 'N' as wIsLocalCapital,	0 as wFxRateRoll, '' as  wRefNoBPlay, 0 as wCommOrg,	
						@sGuid as wGuid
				
			end
			
			DECLARE cuCurrency CURSOR local static read_only		
			FOR 
				select 
					wCurrCode, sum(wSettleChip) 
				from 
					#sInstCardDepositeLst 
				group by 
					wCurrCode
				having
					sum(wSettleChip)>0

			OPEN cuCurrency
			FETCH NEXT FROM cuCurrency INTO @cuCurr, @cuComm
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				
				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @sCompNoMain 
				,wCompNo = @pCompNo 	
				,wUpdBy	= @pUpdBy	
				,wAuthBy = 0
				,wDepositor	= @sInstCardCName
				,wCustomerRid = @sTmpCustomerRID
				,wIDNo = ''
				,wFuncCd = 'spa.SetSettleInstant'	
				,wAgentCodeIn = @sInstCardCodeIn
				FOR XML RAW('TransferModel'), TYPE) ,
				
				(SELECT 
				RunData = 'Y'					
				,TranID = '1'
				,DtlID = '1'
				,wTranSeq = '1'
				,RowID = 0
				,wAgentCodeIn = @sInstCardCodeIn
				,wTransferTranType = 'FROM'
				,wTransferType = 'CHIP'
				,wType = 'B'
				,wCompNo = 0
				,wAmount = @cuComm
				,wCurrCode = @cuCurr
				,wFxRate = 1				
				,wRefNo = ''
				,wRemark = '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出], 因(即出咭)不足,需轉帳到('+@sCompCName+')'

				FOR XML RAW('TransferModelDtl'), TYPE), 

				(SELECT 
				RunData = 'Y'					
				,TranID = '1'
				,DtlID = '2'
				,wTranSeq = '2'
				,RowID = 0
				,wAgentCodeIn = @sInstCardCodeIn
				,wTransferTranType = 'TO'
				,wTransferType = 'CHIP'
				,wType = 'B'
				,wCompNo = @pCompNo
				,wAmount = @cuComm
				,wCurrCode = @cuCurr
				,wFxRate = 1				
				,wRefNo = ''
				,wRemark = '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出], 因(即出咭)不足,需轉帳到('+@sCompCName+')'

				FOR XML RAW('TransferModelDtl'), TYPE), 
							
				(SELECT 
				DtlID = '2'
				,wStoreType = 'STORE_C'
					FOR XML RAW('ChipTranDtl'), TYPE) 
				FOR XML PATH('DataSet'))				
			
				exec spa.SetTransferCentre @sXMLStr,'N','', 'N', @sGUID output, @sTransferCtrRtnCode output, @sTransferCtrErrMessage OUTPUT
				
				IF @sTransferCtrRtnCode > 0 BEGIN					
					set @sRtnStatus= @sTransferCtrErrMessage
					RAISERROR (@sTransferCtrErrMessage, 16, 1);
				END 

				FETCH NEXT FROM cuCurrency INTO  @cuCurr, @cuComm
			END
			CLOSE cuCurrency
			DEALLOCATE cuCurrency

			/*
			Declare @cuCurr varchar(3)
			Declare @cuComm numeric(18,4)
 
			DECLARE cuCurrency CURSOR local static read_only		
			FOR 
				Select wCurrCode, wComm 
				from #sCommListDtlSum s
				where wTranType='CD' and wShowType ='A' 			
			OPEN cuCurrency
			FETCH NEXT FROM cuCurrency INTO @cuCurr, @cuComm
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
					------------------------------------------------------------
					-- 如當廳即出咭存款不足時, 先要由其他廳存入
					--IF @sCurTotComm>isnull((Select wCashchip from #sInstCardDepositeLst where wCompNo=@pCompNo), 0) and (@sIsInternalUse <>'Y' or @sEnableIntCardOpt='N')  -- 非內部咭才可做Transfer

					IF @cuComm>isnull((Select wCashChip from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr), 0) and (@sIsInternalUse <>'Y' or @sEnableIntCardOpt='N')  -- 非內部咭才可做Transfer
					BEGIN	
						if isnull((Select wCashchip from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr), 0)>0 
							-- 先扣減自己場
							set @sTmpAmt=@cuComm - isnull((Select wCashchip from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr), 0)
						else
							set @sTmpAmt=@cuComm

						--Remove the local CompNo
						delete from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr
					END
					ELSE	-- 即是自已場足夠扣
					BEGIN						
						set @sTmpAmt=0
						delete from #sInstCardDepositeLst where wCompNo=@pCompNo and wCurrCode =@cuCurr
					END
					IF @sTmpAmt >0 
					BEGIN 
						-- Loop for Settle of Current CashChip
						DECLARE cuTran CURSOR local static read_only		
						FOR 
							Select e.wCompNo, e.wCashChip 
							from #sInstCardDepositeLst e
							inner join dbo.mCompany m with (nolock) on m.wCompNo=e.wCompNo
							where e.wCashChip >0 and e.wCurrCode =@cuCurr
									and m.wLocationGrp =@pLocationGrp
							order by (case when m.wCompNo =95 then 1 else 0 end), e.wCashChip desc 			-- 中央排最後				
							--order by (case when m.wLocationGrp =@pLocationGrp then 0 else 1 end), e.wCashChip desc 
						OPEN cuTran
						FETCH NEXT FROM cuTran INTO @cuCompNo, @cuCashChip
						WHILE (@@FETCH_STATUS = 0)
						BEGIN
							if @cuCashChip >=@sTmpAmt 
							begin
								update #sInstCardDepositeLst set wSettleChip =@sTmpAmt where wCompNo =@cuCompNo and wCurrCode =@cuCurr
								break 
							end	
							else 
							begin
								update #sInstCardDepositeLst set wSettleChip =wCashChip where wCompNo =@cuCompNo and wCurrCode =@cuCurr
								set @sTmpAmt=@sTmpAmt - @cuCashChip
							end
							FETCH NEXT FROM cuTran INTO  @cuCompNo, @cuCashChip
						END
						CLOSE cuTran
						DEALLOCATE cuTran
					END			
				FETCH NEXT FROM cuCurrency INTO  @cuCurr, @cuComm
			END
			CLOSE cuCurrency
			DEALLOCATE cuCurrency


			-- Remove the Unsettled CompNo list
			delete from #sInstCardDepositeLst where wSettleChip=0

			
			select * from #sInstCardDepositeLst
			
			update #sInstCardDepositeLst set wSortID =cast(wCompNo as varchar(2))+cast(@pCompNo as varchar(2))+'CR', wType='CR'

			-- Clone 相對的存入 'CS'
			insert into #sInstCardDepositeLst (wCompNo, wCashChip, wSettleChip, wFrCompNo, wFrCompCName, wSortID, wType, wCurrCode)
						Select @pCompNo, 0, wSettleChip,t.wCompNo, m.wCName, cast(t.wCompNo as varchar(2))+cast(@pCompNo as varchar(2))+'CS', 'CS', t.wCurrCode
						from #sInstCardDepositeLst t
						left join mCompany m on m.wCompNo =t.wCompNo 
			
			-- Clone 過數咭
			insert into #sInstCardDepositeLst (wCompNo, wCashChip, wSettleChip, wFrCompNo, wFrCompCName, wSortID, wType, wStoreC_CodeIn, wCurrCode)
						select t.wCompNo, t.wCashChip, t.wSettleChip, m.wCompNo, m.wCName, left(t.wSortID,4)+'CST', 'CST' as wType, m.wAgentCodeIn, t.wCurrCode 
						from #sInstCardDepositeLst t
						left join  mAgent m with (nolock) on m.wCompNo=cast(substring(t.wSortID,3,2) as int) and m.wType='STOREC'
						where m.wType='STOREC' and t.wType='CR'

			insert into #sInstCardDepositeLst (wCompNo, wCashChip, wSettleChip, wFrCompNo, wFrCompCName, wSortID, wType, wStoreC_CodeIn, wCurrCode)
						select t.wCompNo, t.wCashChip, t.wSettleChip, m.wCompNo, m.wCName, left(t.wSortID,4)+'CRT', 'CRT' as wType, m.wAgentCodeIn, t.wCurrCode  
						from #sInstCardDepositeLst t
						left join  mAgent m with (nolock) on m.wCompNo=cast(substring(t.wSortID,1,2) as int) and m.wType='STOREC'
						where m.wType='STOREC' and t.wType='CS'
			


			update t set t.wStoreC_CustCodeIn=m.RowID 
			from #sInstCardDepositeLst t			
			left join mCustomer m 
					on m.wAgentCodeIn=t.wStoreC_CodeIn and m.wCustCName = t.wFrCompCName and m.wStatus ='A'
			where t.wType in ('CRT','CST')
			
			update t set wRemark='['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出], 因(即出咭)不足,需轉帳到('+@sCompCName+')'
			from #sInstCardDepositeLst t  
			where wType='CR' 

			update t set wRemark='['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出], 因本廳(即出咭)不足,需從('+wFrCompCName+N')轉帳存入'
			from #sInstCardDepositeLst t  
			where wType='CS' 

			update t set wRemark =N'從['+m.wCName +N']轉入('+@sInstCardCode+' '+ @sInstCardCName +')'
			from #sInstCardDepositeLst t  
			left join mCompany m on m.wCompNo=cast(substring(wSortID,1,2) as int)
			where wType='CST'

			update t set wRemark =N'轉帳到['+m.wCName +']('+@sInstCardCode+' '+ @sInstCardCName +')'
			from #sInstCardDepositeLst t  
			left join mCompany m on m.wCompNo=cast(substring(wSortID,3,2) as int)
			where wType='CRT'

			update  #sInstCardDepositeLst set wSortKey = left(wSortID,4)+'_'+
															(case when wType='CR' then 
																		'1' else
																(case when wType='CST' then
																		'2' else
																		(case when wType='CS' then
																				'3' else '4'
																		end)
																end)
															end)
																		


			--select * from  #sInstCardDepositeLst order by  wSortKey
				
			-- Found Customer RID by Instant Card
			
			if isnull(@sTmpCustomerRID,0)=0
			begin
				-- Create New Customer
				Set @sRecCount = 1
				EXEC spaGetRowID @sCompNoMain, 'mCustomer', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)	

				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, 
										wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo , cast(@pCompNo as varchar(2))+'00000001' as wCageCodeIn, 
										@sInstCardCodeIn,  @sInstCardCName, null as wCustEName, null as wNickName, 
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, @pUpdBy as wUpdBy, getdate() as wUpdDt, 
										null as wIDNo, null as wEliteCodeIn				
					
				set  @sTmpCustomerRID=@sStartRID 
			end
				
			set @sTmpStr=''
			set @sTmpRowID =0
			set @sBatchNo=replace(replace(replace(replace(cast(@sCurDateTime as nvarchar(30)) ,'-',''),':',''),'.',''),' ', '')
			
			/*
			update t set t.wCurrCode=m.wCurrCode
			from #sInstCardDepositeLst t
			left join mCompany m on m.wCompNo=t.wCompNo
			

			update t set t.wFxRate=c.wFxRate
			from #sInstCardDepositeLst t
			left join #sCurrList c on c.wCurr=t.wCurrCode
			*/
			update t set t.wFxRate=c.wFxRate
			from #sInstCardDepositeLst t
			inner join dbo.fnGetCurrListByDate('', 'HKD', @pDate) c on c.wCurr=t.wCurrCode


			if isnull((Select count(*) as rCnt from #sInstCardDepositeLst where wSettleChip >0), 0)>0 begin
				-- Generate ChipMoveTranNo 
				EXEC spaGetInstantRefer  @sCompNoMain, @rtn = @sSettleSeqNo output;
				Set @sRefChipMoveTranNo = CAST(@sCompNoMain as varchar(2)) + '_' + @sYearMthDay + '_' + @sSettleSeqNo; 
			end
			DECLARE cuTran CURSOR local static read_only		
			FOR 
				Select wCompNo, wSettleChip, wType, wFrCompCName, wStoreC_CodeIn, wStoreC_CustCodeIn, wRemark, wCurrCode, wFxRate  from #sInstCardDepositeLst where wSettleChip >0 
				order by wSettleChip desc, wSortKey  
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @cuCompNo, @cuCashChip, @cuType, @cuFrCompCName, @cuStoreC_CodeIn, @cuStoreC_CustCodeIn, @cuRemark, @cuCurrCode, @cuFxRate 
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
					set @sTmpStr  = @sTmpStr+
							' <Record RowID=' +  dbo.fnDq (@sTmpRowID)+
							' wCompNo=' + dbo.fnDq(cast(@cuCompNo as nvarchar))+
							' wCageCodeIn=' + dbo.fnDq(cast(@cuCompNo as nvarchar)+'00000001')+
							' wDate=' + dbo.fnDq(convert(nvarchar(10), @pDate, 120)+ ' 00:00:00.000000')+
							' wCurDateTime='+ dbo.fnDq(convert(nvarchar(10),@sCurDateTime, 121)+' '+cast(convert(time(7), @sCurDateTime) as nvarchar(16)))+
							' wShift=' +dbo.fnDq(@pShift)+
							' wOrgDate='+ dbo.fnDq(convert(nvarchar(10),@sCurDateTime, 121)+' '+cast(convert(time(7), @sCurDateTime) as nvarchar(16)))+
							' wCounter="1"'+
							--' wTranType='+dbo.fnDq((case when @cuCompNo<>@pCompNo then 'CR' else 'CS' end))+
							' wTranType='+dbo.fnDq(left(@cuType, 2))+
							' wAgentCodeIn='+ dbo.fnDq((case when right(@cuType,1)='T' then @cuStoreC_CodeIn else @sInstCardCodeIn end))+							
							' wDepositor='+ dbo.fnDq((case when right(@cuType,1)='T' then @cuFrCompCName else @sInstCardCName end))+
							' wRefNo=""'+
							' wChipCode="HK"' + 
							' wCurrCode='+dbo.fnDq(@cuCurrCode)+
							' wFxRate='+dbo.fnDq(@cuFxRate)+
							' wCashChip='+dbo.fnDq(cast(@cuCashChip as nvarchar))+
							' wNNChip="0"'+ 
							' wStoreType="STORE_C"'+
							' wType="B"'+ 
						--	' wRemark='+ dbo.fnDq((case when @cuCompNo<>@pCompNo then 
						--							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出], 因(即出咭)不足,需轉帳到('+@sCompCName+')' else
						--							'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出], 因本廳(即出咭)不足,需從('+@cuFrCompCName+N')轉帳存入' end))+
							' wRemark='+ dbo.fnDq(@cuRemark)+
							' wStatus="O"'+ 
							' wTotSetAmt_NN="0"'+
							' wPeriodCodeIn='+ dbo.fnDq(cast(@cuCompNo as varchar(2))+'_'+@pYearMth+'_00')+ 
							' wPrtPage="0"'+
							' wPrtRow="0"'+
							' wGuid='+ dbo.fnDq(@sBatchNo)+
							' wUpdBy='+ dbo.fnDq(@pUpdBy)+
							' wUpdDt='+ dbo.fnDq(convert(nvarchar(10),@sCurDateTime, 121)+' '+cast(convert(time(7), @sCurDateTime) as nvarchar(16)))+
							' wIsInternal="Y"'+ 
							' wIsInterest="N"'+ 
							' wCustomerRid='+ dbo.fnDq((case when @cuType in ('CR', 'CS') then @sTmpCustomerRID else @cuStoreC_CustCodeIn end))+
							' wSettleInstantTranNo='+dbo.fnDq(@sRefChipMoveTranNo)+
							'/>'
					set @sTmpRowID=@sTmpRowID + 1
				FETCH NEXT FROM cuTran INTO  @cuCompNo, @cuCashChip, @cuType, @cuFrCompCName, @cuStoreC_CodeIn, @cuStoreC_CustCodeIn, @cuRemark, @cuCurrCode, @cuFxRate 
			END
			CLOSE cuTran
			DEALLOCATE cuTran


	
			if @sTmpStr<>'' begin
            	DECLARE @sTmpCageCodeIn AS VARCHAR(14)
                SET @sTmpCageCodeIn = CAST(@pCompNo AS VARCHAR(5)) + '00000001';		
				set @sTmpStr= N'<DataSet>'+@sTmpStr+'</DataSet>'
				--select @sTmpStr  
				-- Create Rec in eChipTran 
				set @sTmpP1XML=convert(xml,@sTmpStr)
				set @sTmpP2XML=convert(xml,N'<DataSet></DataSet>')
				set @sRtnCode=0
				set @sErrMsg=''

				Select *  from #sInstCardDepositeLst where wSettleChip >0 
				order by wSettleChip desc, wSortKey  
				
				
				exec dbo.spaChipMovementCentre  @pRtnCode=@sRtnCode output, 
												@pErrMessage=@sErrMsg output, 											 
												@pSessionInfo='', 
												@pIsReturnUpdatedData='N',
												@pMainCompNo=@sCompNoMain, 
                                                @pCompNo = @pCompNo,
                                                @pCageCodeIn = @sTmpCageCodeIn,
												@pUserLineGrp = @pLineGrp, 
												@pXMLChipTran=@sTmpP1XML, 
												@pXMLCapitalTran=@sTmpP2XML,
												@pXMLIOUTran=@sTmpP2XML, 
												@pXMLSpecialIOUTran=@sTmpP2XML,
												@pXMLPenaltyTran=@sTmpP2XML,
												@pXMLMonthlyInterest=@sTmpP2XML
			
				if (@sRtnCode<>0 or @sErrMsg<>'')
				begin
					set @sRtnStatus =N'即出咭內部轉帳發生問題:' + @sErrMsg
					set @sSettleTranNo =''
					raiserror (@sRtnStatus, 11, 1)
					-- goto ErrorHandle
				end

			
			end

			*/

			/*
			-- Check ChipTran' Balance 

			SELECT	@cuCashChip= SUM((CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END) * 
									(isnull(wCashChip,0) + isnull(wNNChip,0))) 				
			FROM
        		eChipTran
			WHERE
				wAgentCodeIn 
					In (SELECT wAgentCodeIn 
						FROM dbo.fnGetLevelListWithFilter(null, @pYearMth , 'N', 'N', '', @sInstCardCodeIn, 0, 'Y') 
						)
				AND	(wType = 'B') 
				AND (wCompNo =@pCompNo)
			
			if @sCurTotComm>@cuCashChip
			BEGIN
				set @sRtnStatus =N'即出咭內部轉帳發生問題(轉帳後也不足):' + @sErrMsg
				set @sSettleTranNo =''
				goto ErrorHandle
			END
			*/
		
		

		--- Checking have commission or no commission if <50 , no commission
		/*
		Select @sCheckAmt =sum(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission-wExpRemain AS bigint)),2) as int) < 50 
					THEN wCommission-wExpRemain - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission-wExpRemain AS bigint)),2) as int)
					ELSE wCommission-wExpRemain - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission-wExpRemain AS bigint)),2) as int) +50
				 END)
			From #sMthEndLst e  
			Where wCommission-wExpRemain >0 and wTranType ='H'
		*/

		Select @sCheckAmt =sum(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(isnull(wCurTotComm,0)-wExpRemain AS bigint)),2) as int) < 50 
					THEN isnull(wCurTotComm,0)-wExpRemain - CAST(RIGHT(CONVERT(nvarchar(20), CAST(isnull(wCurTotComm,0)-wExpRemain AS bigint)),2) as int)
					ELSE isnull(wCurTotComm,0)-wExpRemain - CAST(RIGHT(CONVERT(nvarchar(20), CAST(isnull(wCurTotComm,0)-wExpRemain AS bigint)),2) as int) +50
				 END)
			From #sMthEndLst e  
			Where wTranType ='H'

		---
		if (isnull(@sCheckAmt,0)<=0)
		begin
			set @sRtnStatus ='NO COMMISSION'
			set @sSettleTranNo =''
			raiserror (@sRtnStatus, 11, 1)
			-- goto ErrorHandle
		end		

		-------------------------------------------------------------------------------------
		set @sSettleDate = @pDate 
		Select @sCageCodeIn = wCageCodeIn From #sLocCompList Where wCompNo= @sCompNoMain;
		if isnull(@sCageCodeIn,'')=''
		begin
			Select Top 1 @sCageCodeIn=wCageCodeIn From #sLocCompList
		end



		EXEC spaGetInstantRefer  @sCompNoMain, @rtn = @sSettleSeqNo output;
		Set @sSettleTranNo = CAST(@sCompNoMain as varchar(2)) + '_' + @sYearMthDay + '_' + @sSettleSeqNo; 



		-- Get Customer Code In if exist else create new in mCustomer

		declare @sCustomerRid VARCHAR(14)
		set @sCustomerRid=''
		--Select Top 1 @sCustomerRid=RowID from dbo.mCustomer where wType='CUST' and wAgentCodeIn=@sExpCard2CodeIn and wCustCName =@sExpCard2CName 
		Select Top 1 @sCustomerRid=RowID from dbo.mCustomer c where wAgentCodeIn=@sExpCard2CodeIn and wCustCName =@sExpCard2CName and c.wStatus='A' and isnull(c.wGroup,'')=''		
		if @sCustomerRid=''
		begin			
			Set @sRecCount = 2
			EXEC spaGetRowID @sCompNoMain, 'mCustomer', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)	

			insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, 
									wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
					SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @sExpCard2CodeIn,  @sExpCard2CName, null as wCustEName, null as wNickName, 
									null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CUST' as wType, @pUpdBy as wUpdBy, getdate() as wUpdDt, 
									null as wIDNo, null as wEliteCodeIn				
			set  @sCustomerRid=@sStartRID 		
		end
		insert into #sCardList (wType , wAgentCodeIn )
			Select 'ExpCard2Cust', @sCustomerRid

		------------------------------------------
		-- Get Differnce Card's Customer Code In 
		------------------------------------------
		set @sCustomerRid=''
		--Select Top 1 @sCustomerRid=RowID from dbo.mCustomer where wType='CUST' and wAgentCodeIn=@sDiffCardCodeIn and wCustCName = @sDiffCardCName 
		Select Top 1 @sCustomerRid=RowID from dbo.mCustomer where wStatus='A' and wAgentCodeIn=@sDiffCardCodeIn and wCustCName = @sDiffCardCName 
		if @sCustomerRid=''
		begin			
			Set @sRecCount = 2
			EXEC spaGetRowID @sCompNoMain, 'mCustomer', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)	


			insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, 
									wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
					SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @sDiffCardCodeIn,  @sDiffCardCName , null as wCustEName, null as wNickName, 
									null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, @pUpdBy as wUpdBy, getdate() as wUpdDt, 
									null as wIDNo, null as wEliteCodeIn				
			set  @sCustomerRid=@sStartRID 		
		end
		insert into #sCardList (wType , wAgentCodeIn )
			Select 'DiffCardCust', @sCustomerRid





		-------------------------------------------------------------------------------------
		--- Create eSettleTranInstantDtl
		Select @sRecCount = count(*)+1 from #sMthEndLst;
		EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtl', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
--select 'SETTLE', @sRecCount, @sRID, @sStartRID

		

		---
		Insert into eSettleTranInstantDtl
				(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, 
				 wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
				 wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
				 wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink,				  
				 wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, 				 
				 wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				 wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
				 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wCurTotDrinkRemain, wDrinkRemain, wExpRemain, wCommission, 
				 wCommissionCutoff, wDrinkGrp, wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, wUpdBy, wUpdDt,
				 wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wLocationGrp, 
				 wTableType, wCardCode, wCurrCodeLocal, wFxRateCurrToLocal,wFxRateDivideCurrToLocal,
				 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select @sStartRID +wRowId, 
				 @sCompNoMain, @sCageCodeIn, @sSettleTranNo, @sYearMth, @sSettleDate, @sCurDateTime, @pShift, @pSettleType, e.wCompNo, e.wAgentCodeIn, wDnAgentCodeIn, e.wCurrCode, 
				 wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, 
				 wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, 
				 wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, 
				 wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wBFPenalty, 
				 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wCurTotDrinkRemain_Share + wCurTotDrinkRemain_NonShare, 
				 wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, 0, null as wSettleLevel, wTranType, 'O', @pLineGrp, wBonusType, wCondition, @pUpdBy, @sCurDateTime,
				 wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, @pLocationGrp, 
				 wTableType, wCardCode, wCurrCodeLocal, wFxRateCurrToLocal,wFxRateDivideCurrToLocal,
				 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wPlayType, e.wIsMthInterestRoll , e.wIsLocalCapital, e.wFxRateRoll, e.wRefNoBPlay				 
			From #sMthEndLst e
				Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
			Where m.wAgentCodeIn Not In 
				(select wAgentCodeIn from #sAgentUnShowList) and
				((wC_Roll+wI_Roll+wS_Roll+wCI_Roll+wMI_Roll)<>0 or 
				 (wCurTotExp + wCurTotExp_Card)<>0 or wExpRemain <>0) 
				 and e.wTranType in ('H','D')

			--Order by wRowId
			--Update eSettleTranDtl set wSettleTranNo=RowID Where wCompNo=@sCompNoMain And wYearMth= @sYearMth And wSettleTranNo='';		
		------- Update Drink Group
		Update eSettleTranInstantDtl Set wDrinkGrp=c.wDrinkGrp from dbo.eSettleTranInstantDtl s
			inner join mCompany c on c.wCompNo = s.wSettleCompNo
			Where wSettleTranNo = @sSettleTranNo and wTranType='H'
		------- Update Level (99 - 其他戶口, 98-獎金)
		Update eSettleTranInstantDtl Set wSettleLevel=0
			Where wSettleTranNo = @sSettleTranNo And wTranType='D' And wAgentCodeIn=wDnAgentCodeIn

		-------
	--	update eSettleTranInstantDtl set wCommission =(wCommission - wExpRemain) where wSettleTranNo = @sSettleTranNo and wTranType ='H' 

		------------------
		
		-- D TranType
		Update e Set 
					e.wC_Roll_A_Play=r.wC_Roll_A_Play, 
					e.wC_Comm_A_Play=e.wC_Comm - round(isnull(r.wC_Comm_B_BX_Play,0)/e.wFxRateDivideCurrToLocal,0,0), 
					e.wC_Roll_B_Play=r.wC_Roll_B_Play, 
					e.wC_Comm_B_Play=r.wC_Comm_B_Play, 
					e.wC_Roll_BX_Play=r.wC_Roll_BX_Play, 
					e.wC_Comm_BX_Play=r.wC_Comm_BX_Play,
					e.wC_Roll_B_BX_Play=r.wC_Roll_B_BX_Play, 
					e.wC_Comm_B_BX_Play=r.wC_Comm_B_BX_Play,
					e.wMI_Roll_A_Play=r.wMI_Roll_A_Play, 
					e.wMI_Comm_A_Play=e.wMI_Comm - round(isnull(r.wMI_Comm_B_BX_Play,0)/e.wFxRateDivideCurrToLocal,0,0), 
					e.wMI_Roll_B_Play=r.wMI_Roll_B_Play, 
					e.wMI_Comm_B_Play=r.wMI_Comm_B_Play, 
					e.wMI_Roll_BX_Play=r.wMI_Roll_BX_Play, 
					e.wMI_Comm_BX_Play=r.wMI_Comm_BX_Play,
					e.wMI_Roll_B_BX_Play=r.wMI_Roll_B_BX_Play, 
					e.wMI_Comm_B_BX_Play=r.wMI_Comm_B_BX_Play
		from dbo.eSettleTranInstantDtl e
		left join (Select wAgentCodeIn, wCompNo, wCurr, wCardCode, wPlayType,
						-- C
						sum((case when wShowType=''  and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
						0 as wC_Comm_A_Play,
						sum((case when wShowType='B' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
						sum((case when wShowType='B' and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_B_Play,
						sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
						sum((case when wShowType='BX' and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_B_BX_Play,
						-- MI
						sum((case when wShowType=''  and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
						0 as wMI_Comm_A_Play,
						sum((case when wShowType='B' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
						sum((case when wShowType='B' and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_B_Play,
						sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
						sum((case when wShowType='BX' and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_B_BX_Play,

						wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay 
					from 
						#sRollList 
					group by 
						wAgentCodeIn, wCompNo, wCurr, wCardCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay) as r 
						on r.wAgentCodeIn =e.wAgentCodeIn and r.wCompNo=e.wSettleCompNo and r.wCurr =e.wCurrCode 
							and r.wCardCode =e.wCardCode and r.wPlayType=e.wPlayType
							and r.wIsMthInterestRoll =e.wIsMthInterestRoll
							and r.wIsLocalCapital =e.wIsLocalCapital
							and r.wFxRate =e.wFxRate
							and r.wRefNoBPlay=e.wRefNoBPlay
			Where wSettleTranNo = @sSettleTranNo And wTranType='D' And e.wAgentCodeIn=e.wDnAgentCodeIn

		-- H TranType
		Update e Set 
					-- C
					e.wC_Roll_A_Play=r.wC_Roll_A_Play, 
					e.wC_Comm_A_Play=e.wC_Comm - isnull(wC_CommCurLocal_B_BX_Play,0), 
					e.wC_Roll_B_Play=r.wC_Roll_B_Play, 
					e.wC_Comm_B_Play=r.wC_Comm_B_Play, 
					e.wC_Roll_BX_Play=r.wC_Roll_BX_Play, 
					e.wC_Comm_BX_Play=r.wC_Comm_BX_Play,
					e.wC_Roll_B_BX_Play=r.wC_Roll_B_BX_Play, 
					e.wC_Comm_B_BX_Play=r.wC_Comm_B_BX_Play,
					-- MI
					e.wMI_Roll_A_Play=r.wMI_Roll_A_Play, 
					e.wMI_Comm_A_Play=e.wMI_Comm - isnull(wMI_CommCurLocal_B_BX_Play,0), 
					e.wMI_Roll_B_Play=r.wMI_Roll_B_Play, 
					e.wMI_Comm_B_Play=r.wMI_Comm_B_Play, 
					e.wMI_Roll_BX_Play=r.wMI_Roll_BX_Play, 
					e.wMI_Comm_BX_Play=r.wMI_Comm_BX_Play,
					e.wMI_Roll_B_BX_Play=r.wMI_Roll_B_BX_Play, 
					e.wMI_Comm_B_BX_Play=r.wMI_Comm_B_BX_Play
		from dbo.eSettleTranInstantDtl e
		left join (Select roll.wAgentCodeIn, roll.wCompNo,
						-- C
						sum((case when wShowType='' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
						0 as wC_Comm_A_Play,
						sum((case when wShowType='B' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
						sum((case when wShowType='B' and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_B_Play,
						sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
						sum((case when wShowType='BX' and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_B_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='C' then round(wComm/cu.wFxRateDivideDaily,0,0) else 0 end)) as wC_CommCurLocal_B_BX_Play,
						-- MI
						sum((case when wShowType='' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
						0 as wMI_Comm_A_Play,
						sum((case when wShowType='B' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
						sum((case when wShowType='B' and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_B_Play,
						sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
						sum((case when wShowType='BX' and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_B_BX_Play,
						sum((case when wShowType in ('B', 'BX') and wRollTypeCode='MI' then round(wComm/cu.wFxRateDivideDaily,0,0) else 0 end)) as wMI_CommCurLocal_B_BX_Play
					from #sRollList roll
						Left Join #sCurrList cu on cu.wCurr = roll.wCurr and cu.wToCurr =@sLocationCurrCode 						
					group by roll.wAgentCodeIn, roll.wCompNo) as r 
						on r.wAgentCodeIn =e.wAgentCodeIn and r.wCompNo=e.wSettleCompNo
		Where wSettleTranNo = @sSettleTranNo And wTranType='H' And e.wAgentCodeIn<>e.wDnAgentCodeIn

		-- Move Expense Amount But no rolling to Highest Commission CompNo
		select Top 1 @sMaxComm_CompNo =wSettleCompNo 
		from dbo.eSettleTranInstantDtl 
		where wCommission >0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' 
		order by wCommission desc		

		if @sMaxComm_CompNo >0 begin
			update eSettleTranInstantDtl set wCommission =wCommission + 
															isnull(
															(Select sum(wCommission) from  eSettleTranInstantDtl 
																where wCommission < 0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo!=@sMaxComm_CompNo ), 0)
			where wCommission >0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo=@sMaxComm_CompNo
			

			-- Reset to Zero when Commission is -ve
			update eSettleTranInstantDtl set wCommission =0
				where wCommission < 0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo!=@sMaxComm_CompNo
			
			-- For HKD
			update eSettleTranInstantDtl set wCommissionHKD =wCommissionHKD + 
															isnull(
															(Select sum(wCommissionHKD) from  eSettleTranInstantDtl 
																where wCommissionHKD < 0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo!=@sMaxComm_CompNo ), 0)
			where wCommissionHKD >0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo=@sMaxComm_CompNo

			-- Reset to Zero when Commission is -ve
			update eSettleTranInstantDtl set wCommissionHKD =0
				where wCommissionHKD < 0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo !=@sMaxComm_CompNo

		end

		-------
		update eSettleTranInstantDtl set wCommissionCutoff =(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int) < 50 
					THEN wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int)
					ELSE wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int) +50 END)
				    where wSettleTranNo = @sSettleTranNo and wTranType ='H'
		
		-------For HKD
		update eSettleTranInstantDtl set wCommissionCutoffHKD =(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionHKD AS bigint)),2) as int) < 50 
					THEN wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionHKD AS bigint)),2) as int)
					ELSE wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionHKD AS bigint)),2) as int) +50 END)
				    where wSettleTranNo = @sSettleTranNo and wTranType ='H' and wCommissionHKD is not null
		-------
		--select * from eSettleTranInstantDtl where wSettleTranNo =@sSettleTranNo 
		-------------------------------------------------------------------------------------
		--- 獎金類: 轉C 及 獎金
		/*	
		IF @sHaveBonusIOU = 'Y' begin			
			Update eSettleTranInstantDtl Set wSettleLevel=98
				Where wSettleTranNo = @sSettleTranNo And wTranType='D' And wBonusType != '' And (wBonusType In ('BONUS') Or wC_Roll<>0)
		end
		*/

		
		declare @sCompFinalDescLst nvarchar(100)
		declare @sfinalCompNo int, @sfinalCName nvarchar(30)
		declare @sRoll nvarchar(30)
		set @sCompFinalDescLst=''
		DECLARE gComp_cursor CURSOR FOR
			Select f.wCompNo, m.wCName from #sCompList_Instant f left join mCompany m on m.wCompNo=f.wCompNo
		OPEN gComp_cursor;
				FETCH NEXT FROM gComp_cursor INTO @sfinalCompNo, @sfinalCName
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			set @sCompFinalDescLst =@sCompFinalDescLst+@sfinalCName
			Select 
				@sRoll=dbo.FormatNumber(cast(sum(wC_Roll+wI_Roll+wS_Roll+wMI_Roll) as decimal (38, 4))/10000,4,1) 
			From 
				#sMthEndLst e
			Left Join 
				mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
			Where 
				m.wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList) 
				and	(wC_Roll+wI_Roll+wS_Roll+wMI_Roll)>0 and e.wTranType ='H' 
				and e.wCompNo= @sfinalCompNo 				

			set @sCompFinalDescLst =@sCompFinalDescLst+':' + @sRoll +N'萬'
			FETCH NEXT from gComp_cursor INTO @sfinalCompNo, @sfinalCName
			if @@FETCH_STATUS = 0 
			begin
				set @sCompFinalDescLst =@sCompFinalDescLst+','	
			end
		END			
		CLOSE gComp_cursor;
		DEALLOCATE gComp_cursor



		-------------------------------------------------------------------------------------


		declare @sAgentHistRID bigint 
		set @sAgentHistRID =null 
		---
		--- Create eSettleTranInstant
		Select @sRecCount = count(distinct wAgentCodeIn)+1 from dbo.eSettleTranInstantDtl 
							Where wTranType='H' And wSettleTranNo=@sSettleTranNo;	
		EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstant', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)		


		

		---
		Insert into eSettleTranInstant 
			( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, 
			  wAgentCodeIn, wCurrCode, wFxRate , 
			  wC_Roll, wC_Comm, wC_Drink, 
			  wS_Roll, wS_Comm, wS_Drink, 
			  wI_Roll, wI_Comm, wI_Drink, 
			  wCI_Roll, wCI_Comm, wCI_Drink, 
			  wMI_Roll, wMI_Comm, wMI_Drink,
			  wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
			  wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, 
			  wDrinkToCash, wCurTotDrinkRemain, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, 
			  wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wSettleLineGrp, wUpdBy, wUpdDt, 
			  wToAgentCodeIn, wToExpCard1CodeIn , wToExpCard2CodeIn, wToBFExpCardCodeIn ,  wType, wReferRID, 
			  wDeductExpOpt, wRefChipMoveTranNo, wLocationGrp, 
			  wGlobalPointFxRateToLocal, wCommissionHKD, wCommissionCutoffHKD, wCustomerRid, wRemark, wEliteMember,
			  wToBPlayAgentCodeIn, wBPlaySettleRidLst, 
			  wC_Roll_A_Play,   wC_Comm_A_Play,  wC_Roll_B_Play,  wC_Comm_B_Play,  wC_Roll_BX_Play,  wC_Comm_BX_Play,  wC_Roll_B_BX_Play,  wC_Comm_B_BX_Play,
			  wMI_Roll_A_Play, wMI_Comm_A_Play, wMI_Roll_B_Play, wMI_Comm_B_Play, wMI_Roll_BX_Play, wMI_Comm_BX_Play, wMI_Roll_B_BX_Play, wMI_Comm_B_BX_Play
			 )
			select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
					@sCompNoMain, @sCageCodeIn, @sSettleTranNo, @sYearMth, @sSettleDate, @sCurDateTime, @pShift,@pSettleType,					
					wAgentCodeIn, MAX(wCurrCode), Max(wFxRate), SUM(isnull(wC_Roll,0)), SUM(isnull(wC_Comm,0)), SUM(isnull(wC_Drink,0)),
					SUM(isnull(wS_Roll,0)), SUM(isnull(wS_Comm,0)), SUM(isnull(wS_Drink,0)),
					SUM(isnull(wI_Roll,0)), SUM(isnull(wI_Comm,0)), SUM(isnull(wI_Drink,0)),
					SUM(isnull(wCI_Roll,0)), SUM(isnull(wCI_Comm,0)), SUM(isnull(wCI_Drink,0)),
					SUM(isnull(wMI_Roll,0)), SUM(isnull(wMI_Comm,0)), SUM(isnull(wMI_Drink,0)),
					SUM(isnull(wBFDrink,0)), SUM(isnull(wBFDrinkDeduct,0)), SUM(isnull(wBFExp,0)), 
					SUM(isnull(wBFExpDeduct,0)), SUM(isnull(wPenalty,0)), SUM(isnull(wPenaltyDeduct,0)), 
					SUM(isnull(wCurTotComm,0)), SUM(isnull(wCurTotDrink,0)), SUM(isnull(wCurTotExp,0)), 
					SUM(isnull(wCurTotExp_Card,0)), SUM(isnull(wDrinkToNextMonth,0)), 
					SUM(isnull(wDrinkToCash,0)), SUM(isnull(wCurTotDrinkRemain,0)), SUM(isnull(wDrinkRemain,0)), SUM(isnull(wExpRemain,0)), 
					SUM(isnull(wCommission,0)), SUM(isnull(wCommissionCutoff,0)), 'O', null, null, '', 
					MAX(wUpdBy), MAX(wUpdDt), @pLineGrp, MAX(wUpdBy), MAX(wUpdDt), @sInstCard, @sExpCard1 , @sExpCard2, @sBFExpCard, 'NORMAL', @sAgentHistRID, 
					@sDeductExpOpt, @sRefChipMoveTranNo, @pLocationGrp, 
					@pGlobalPointFxRate, SUM(isnull(wCommissionHKD,0)), SUM(isnull(wCommissionCutoffHKD,0)),
					@pCustomerRid,
					@pRemark, @sEliteMember,
					@pInstantCardCodeInBPlay,
					@sBPlaySettleRidLst,
					-- C
					SUM(isnull(wC_Roll_A_Play,0)), SUM(isnull(wC_Comm_A_Play,0)), 
					SUM(isnull(wC_Roll_B_Play,0)), SUM(isnull(wC_Comm_B_Play,0)), 
					SUM(isnull(wC_Roll_BX_Play,0)), SUM(isnull(wC_Comm_BX_Play,0)),
					SUM(isnull(wC_Roll_B_BX_Play,0)), SUM(isnull(wC_Comm_B_BX_Play,0)),
					-- MI
					SUM(isnull(wMI_Roll_A_Play,0)), SUM(isnull(wMI_Comm_A_Play,0)), 
					SUM(isnull(wMI_Roll_B_Play,0)), SUM(isnull(wMI_Comm_B_Play,0)), 
					SUM(isnull(wMI_Roll_BX_Play,0)), SUM(isnull(wMI_Comm_BX_Play,0)),
					SUM(isnull(wMI_Roll_B_BX_Play,0)), SUM(isnull(wMI_Comm_B_BX_Play,0))
				from dbo.eSettleTranInstantDtl 
				Where wTranType='H' And wSettleTranNo=@sSettleTranNo
				Group by wAgentCodeIn

		--Select @pAgentCodeIn as wAgentCodeIn, 
		--		sum(e.wBFDrink) as wBFDrink, 
		--		sum(e.wBFExp) as wBFExp, 
		--		sum(e.wBFExpDeduct) as wBFExpDeduct, 
		--		sum(e.wPenaltyDeduct) as wPenaltyDeduct,
		--		sum(e.wPenalty) as wPenalty,					
		--		sum(e.wCommission) as wCommission, 
		--		sum((CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int) < 50 
		--			THEN e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int)
		--			ELSE e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int) +50 END)) as wCommissionCutoff
		--		from #sMthEndLst e where e.wTranType='H' 

		update h set	h.wBFDrink=s.wBFDrink,
						h.wBFExp=s.wBFExp, 
						h.wBFExpDeduct=s.wBFExpDeduct, 
						h.wPenaltyDeduct=s.wPenaltyDeduct,
						h.wPenalty=s.wPenalty,
						h.wGlobalPoint_InHKD=s.wGlobalPoint_InHKD,
						h.wGlobalPoint_InForeignCurr=s.wGlobalPoint_InForeignCurr					
					--	h.wCommission=s.wCommission, 
					--	h.wCommissionCutoff=s.wCommissionCutoff,
					--	h.wToDiffCardCodeIn =(case when (s.wCommission - s.wCommissionCutoff)>0 
					--							then @sDiffCardCodeIn 
					--							else null end)
		  from dbo.eSettleTranInstant h
		  left join (Select @pAgentCodeIn as wAgentCodeIn, 
				sum(e.wBFDrink) as wBFDrink, 
				sum(e.wBFExp) as wBFExp, 
				sum(e.wBFExpDeduct) as wBFExpDeduct, 
				sum(e.wPenaltyDeduct) as wPenaltyDeduct,
				sum(e.wPenalty) as wPenalty,
				sum(e.wGlobalPoint_InHKD) as wGlobalPoint_InHKD,
				sum(e.wGlobalPoint_InForeignCurr) as wGlobalPoint_InForeignCurr
			--	sum(e.wCommission) as wCommission, 
			--	sum((CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int) < 50 
			--		THEN e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int)
			--		ELSE e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int) +50 END)) as wCommissionCutoff
				from #sMthEndLst e where e.wTranType='H' ) as s on s.wAgentCodeIn=h.wAgentCodeIn 
				where wSettleTranNo =@sSettleTranNo

		 
		 update eSettleTranInstant set wCommissionCutoff= (CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int) < 50 
																THEN wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int)
																ELSE wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission AS bigint)),2) as int) +50 END),
									   wCommissionCutoffHKD = (CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionHKD AS bigint)),2) as int) < 50 
																THEN wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionHKD AS bigint)),2) as int)
																ELSE wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionHKD AS bigint)),2) as int) +50 END)
				where wSettleTranNo =@sSettleTranNo 

		 update eSettleTranInstant set wToDiffCardCodeIn =(case when (wCommission - wCommissionCutoff)>0 
																then @sDiffCardCodeIn 
																else null end)
					 where wSettleTranNo =@sSettleTranNo


		----------------------------------------------------------------------------------------
		-- Auto Confirm paid Commission			
		update eSettleTranInstant set wStatus ='C', 
					wPaidCompNo=wCompNo, wPaidDate=wDate, wPaidShift=wShift, wPaidBy=wUpdBy, 
					wPaidDt= wUpdDt
				where wSettleTranNo =@sSettleTranNo
		-------------------------------------------------------------------------------------
		
		-- Special case 
		if @pInstantCardCodeIn=@sInstCard and @pInstantCardCodeIn<>''
		begin
			declare @sCustCName nvarchar(30)
			set @sInstCustCodeIn=''
			Select Top 1 @sInstCustCodeIn =c.RowID, @sCustCName=c.wCustCName from dbo.mCustomer c
					left join mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn and m.wCName =c.wCustCName 
					where m.wAgentCodeIn =@pInstantCardCodeIn and c.wStatus='A'

			-- Create a new record at Customer Master
			if isnull(@sInstCustCodeIn,'')=''
			begin

				Set @sRecCount = 2
				EXEC spaGetRowID @sCompNoMain, 'mCustomer', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)	

				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, 
									   wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @pAgentCodeIn,  @sCustCName , null as wCustEName, null as wNickName, 
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, cast(@pUpdBy as bigint) as wUpdBy, getdate() as wUpdDt, 
										null as wIDNo, null as wEliteCodeIn

				set  @sInstCustCodeIn=@sStartRID 				
			end
		end

		if @pInstantCardCodeInBPlay<>'' and isnull((Select count(*) from #sRollList where wShowType in ('B', 'BX')), 0)>0
		begin
			declare @sBPlayCardCustCName nvarchar(30)
			set @sBPlayCardCustCodeIn=''
			Select Top 1 @sBPlayCardCustCodeIn=c.RowID, @sBPlayCardCustCName=c.wCustCName from dbo.mCustomer c
					left join mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn and m.wCName =c.wCustCName 
					where m.wAgentCodeIn =@pInstantCardCodeInBPlay and c.wStatus='A'

			-- Create a new record at Customer Master
			if isnull(@sBPlayCardCustCodeIn,'')=''
			begin

				Set @sRecCount = 2
				EXEC spaGetRowID @sCompNoMain, 'mCustomer', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)	

				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, 
									   wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @pInstantCardCodeInBPlay,  @sBPlayCardCustCName , null as wCustEName, null as wNickName, 
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, cast(@pUpdBy as bigint) as wUpdBy, getdate() as wUpdDt, 
										null as wIDNo, null as wEliteCodeIn

				set  @sBPlayCardCustCodeIn=@sStartRID 				
			end
			if isnull(@sBPlaySettleRidLst,'')<>''
			begin 
				update e set wSettleInstantTranNo=@sSettleTranNo
				from dbo.eBPlayTranSettle e where e.RowID in (Select wRID from #sBPlaySettleTranRID)
				/*
				update e set wSettleInstantTranNo=@sSettleTranNo
				from dbo.eBPlayTranSettle e where e.RowID in (Select item from dbo.fnSplit(@sBPlaySettleRidLst,','))
				*/
			end
		end

		-------------------------------------------------------------------------------------
		
		/*
		insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
				Select @sStartRID as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
						@sInstCardCodeIn, @sInstCardCName , null, 'HKD', h.wCurrCode, h.wFxRate, h.wCurTotComm, 	0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼', 'O', null, 0, 0, CAST(@pCompNo as nvarchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sInstCustCodeIn, @sSettleTranNo 
				from eSettleTranInstant h where h.wSettleTranNo =@sSettleTranNo  
	*/

		-- A Play Commission
			-- Withdraw the Commission from relation Agent's Chip Store		
		--if @pLocationGrp<>'philip02'
		if (@sLocationGrpSet not like '%'+@pLocationGrp+'%')
		begin
			/*
			Set @sRecCount = 2
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)	
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
				Select @sStartRID as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
						@sInstCardCodeIn, @sInstCardCName , null, 'HKD', h.wCurrCode, h.wFxRate, h.wC_Comm_A_Play, 	0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼(A數)', 'O', null, 0, 0, CAST(@pCompNo as nvarchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sInstCustCodeIn, @sSettleTranNo 
				from eSettleTranInstant h where h.wSettleTranNo =@sSettleTranNo  
			*/
			SELECT @sRecCount=count(*)+1 from (Select wCurrCode from #sCommListDtlSum c where wTranType='CD'
						 and wShowType='A' 
						group by wCurrCode) as s
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)	
			;with cteCommDtlSum as (
			Select wCurrCode, sum(wComm) as wComm  from #sCommListDtlSum c
						where wTranType='CD' 
						and wShowType='A'
					group by wCurrCode
			)	
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
			 Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY c.wCurrCode)) as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
						@sInstCardCodeIn, @sInstCardCName , null, 'HKD', c.wCurrCode, cu.wFxRate as wFxRate, c.wComm, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼', 'O', null, 
						0, 0, CAST(@pCompNo as varchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sInstCustCodeIn, @sSettleTranNo
			 from 
				cteCommDtlSum c 
			 left join 
				dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=c.wCurrCode

			-- Update Refer RID
			update c set 
				c.wReferRID=e.RowID 
			from 
				#sCommListDtlSum c
			inner join 
				eChipTran e on e.wCurrCode=c.wCurrCode
			where 
				e.wSettleInstantTranNo= @sSettleTranNo 
				and e.wAgentCodeIn=@sInstCardCodeIn
				and c.wTranType='CD' 
				and wShowType='A'

		end
		else
		begin
			
				

			--SELECT @sRecCount=count(*)+1 FROM eSettleTranInstantDtl where wTranType='D' and  wSettleTranNo =@sSettleTranNo group by wAgentCodeIn, wCompNo, wCurrCode
			SELECT @sRecCount=count(*)+1 from (Select wCurrCode from #sCommListDtlSum c where wTranType='CD' 
						and wShowType='A' 
						group by wCurrCode) as s
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)	

			/*
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
				Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY d.wAgentCodeIn)) as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
						@sInstCardCodeIn, @sInstCardCName , null, 'HKD', d.wCurrCode, (1/max(wFxRateDivideCurrToLocal)) as wFxRate, sum(d.wC_Comm_A_Play), 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼(A數)', 'O', null, 
						0, 0, CAST(@pCompNo as nvarchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sInstCustCodeIn, @sSettleTranNo 
				from eSettleTranInstantDtl d where d.wSettleTranNo =@sSettleTranNo  and wTranType='D' and wC_Comm_A_Play<>0 
				group by d.wAgentCodeIn, d.wCompNo, d.wCurrCode
			*/
			;with cteCommDtlSum as (
			Select wCurrCode, sum(wComm) as wComm  from #sCommListDtlSum c
						where wTranType='CD' 
						and wShowType='A'
					group by wCurrCode
			)	
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
			 Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY c.wCurrCode)) as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
						@sInstCardCodeIn, @sInstCardCName , null, 'HKD', c.wCurrCode, cu.wFxRate as wFxRate, c.wComm, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼', 'O', null, 
						0, 0, CAST(@pCompNo as varchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sInstCustCodeIn, @sSettleTranNo
			 from cteCommDtlSum c 
			    	left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=c.wCurrCode
			
			-- Update Refer RID
			update c set c.wReferRID=e.RowID 
			from #sCommListDtlSum c
			inner join eChipTran e on e.wCurrCode=c.wCurrCode
			where e.wSettleInstantTranNo= @sSettleTranNo and e.wAgentCodeIn=@sInstCardCodeIn
				  and c.wTranType='CD' 
				  and wShowType='A'
			
		end

		-------------------------------------------------------------------------------------------------------------------------------
		-- reused Date: 2015-10-27
		------------------------------------------------------------------------------------------------------------------------
		
		-- B Play Commission
		if @pInstantCardCodeInBPlay<>'' and  exists (Select wCurrCode from #sCommListDtlSum where wTranType='CD' and wShowType='B')
		begin		
			
			--SELECT @sRecCount=count(*)+1	from eSettleTranInstantdtl d 
			--								where d.wSettleTranNo =@sSettleTranNo and wTranType='D' and d.wC_Comm_B_BX_Play<>0 
			--								group by wAgentCodeIn, wCompNo, wCurrCode

			SELECT @sRecCount=count(*)+1 from (Select wCurrCode from #sCommListDtlSum c where wTranType='CD' and wShowType='B' group by wCurrCode) as s
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)		
			
			;with cteCommDtlSum as (
			Select wCurrCode, sum(wComm) as wComm  from #sCommListDtlSum c
						where wTranType='CD' 
						and wShowType='B'
					group by wCurrCode
			)	
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
			Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY c.wCurrCode)) as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
						@pInstantCardCodeInBPlay, @sBPlayCardCName , null, 'HKD', c.wCurrCode, cu.wFxRate as wFxRate, c.wComm, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼', 'O', null, 
						0, 0, CAST(@pCompNo as varchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sBPlayCardCustCodeIn, @sSettleTranNo+'B'
				 from cteCommDtlSum c 
			    	left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=c.wCurrCode



			-- B Play Chip Tran Rid			-- 只Mark著有B數的即出咭, 放便Void 交易時用 
			update h set wBPlayChipTranRid=@sStartRID
					from eSettleTranInstant h where h.wSettleTranNo =@sSettleTranNo

		   /*	
			;with cteCommDtlSum as (
			Select wCurrCode, sum(wComm) as wComm  from #sCommListDtlSum c
						where wTranType='CD' and wShowType ='B'
					group by wCurrCode
			)	
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
				Select  @sStartRID +(ROW_NUMBER() OVER (ORDER BY c.wCurrCode)) as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
						@pInstantCardCodeInBPlay, @sBPlayCardCName , null, 'HKD', c.wCurrCode, cu.wFxRate as wFxRate, c.wComm, 	0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼(B數)', 'O', null, 0, 0, CAST(@pCompNo as nvarchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sBPlayCardCustCodeIn, @sSettleTranNo+'B'			--加插 B 代表B數即出咭
			from cteCommDtlSum c 
			    	left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=c.wCurrCode
			
			-- Update Refer RID
			update c set c.wReferRID=e.RowID 
			from #sCommListDtlSum c
			inner join eChipTran e on e.wCurrCode=c.wCurrCode
			where e.wSettleInstantTranNo= @sSettleTranNo+'B' and e.wAgentCodeIn=@pInstantCardCodeInBPlay
				  and c.wTranType='CD' and wShowType ='B'
			*/
			
		end
		
		-------------------------------------------------------------------------------------------------------------

		-- Insert to eSettleTranInstantDtlSum
		SELECT @sRecCount =  count(*)+1 from #sCommListDtlSum 
		EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)							

		insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid)
			 Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), @sSettleTranNo, wAgentCodeIn, wTranType,  wSettleCompNo	,wRollType	,wTableType	,wPlayType,
					wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, 'NORMAL' as wType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wGuid 		
				from #sCommListDtlSum
	
		

		-- B 數/BX 數 給與有關股東/公司
		DECLARE @sBPlayAgentCodeIn varchar(14)
		DECLARE @sBPlayRefNo varchar(20)
		DECLARE @sBPlayCompNo int
		DECLARE @sBPlayCurrCode varchar(3)
		DECLARE @sBPlayShowType varchar(3)
		DECLARE @sBPlayRolling numeric(18,4)
		DECLARE @sBPlayCommission numeric(18,4)
		DECLARE @sBPlayAgentCode nvarchar(20)
		DECLARE @sBPlayAgentCName nvarchar(30)
		DECLARE @sBPlayFxRate numeric(12,6)
		DECLARE @sBPlayCommDesc nvarchar(100)
		DECLARE @sBPlayCustCodeIn varchar(14)
		DECLARE @sBPlayCustCName nvarchar(30)
		DECLARE @sBPlayRefChipTranRID bigint
		-------------------------------------------------------------------------------------------------------------------		
		DECLARE gBPlay_cursor CURSOR FOR	
			SELECT	e.wAgentCodeIn_Share, 
					e.wRefNo, 
					e.wCompNo, 
					e.wCurrCode, 
					e.wShowType, 
					e.wRolling, 
					e.wCommission_Other, 					 
					m.wAgentCode,
					m.wCName,
					cu.wFxRate
			From #sBPlayTranSettle e
			inner join mAgent m with (nolock) on m.wAgentCodeIn =e.wAgentCodeIn_Share 
			left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=e.wCurrCode			
		OPEN gBPlay_cursor;
		FETCH NEXT FROM gBPlay_cursor INTO @sBPlayAgentCodeIn, @sBPlayRefNo, @sBPlayCompNo, @sBPlayCurrCode, @sBPlayShowType, @sBPlayRolling, @sBPlayCommission, @sBPlayAgentCode, @sBPlayAgentCName, @sBPlayFxRate
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			set @sBPlayCustCodeIn=''
			set @sBPlayCustCName=''
			Select Top 1 @sBPlayCustCodeIn=c.RowID, @sBPlayCustCName=c.wCustCName 
					from 
						dbo.mCustomer c
					left join 
						mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn and m.wCName =c.wCustCName 
					where 
						m.wAgentCodeIn =@sBPlayAgentCodeIn and c.wStatus='A'

			-- Create a new record at Customer Master
			if isnull(@sBPlayCustCodeIn,'')=''
			begin
				set @sBPlayCustCName=@sBPlayAgentCName
				Set @sRecCount = 1
				EXEC spaGetRowID @sCompNoMain, 'mCustomer', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID
				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, 
									   wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @sBPlayCustCodeIn,  @sBPlayCustCName , null as wCustEName, null as wNickName, 
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, cast(@pUpdBy as bigint) as wUpdBy, getdate() as wUpdDt, 
										null as wIDNo, null as wEliteCodeIn

				set  @sBPlayCustCodeIn=@sStartRID 				
			end						
			set @sBPlayCommDesc=@sBPlayCurrCode +':'+ dbo.FormatNumber(@sBPlayCommission, 4,1)
						
			-- From B佣咭 勾數客戶差額數 To 股東/公司
			Set @sRecCount = 1
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)					
			Select @sStartRID as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR', 
						@pInstantCardCodeInBPlay, @sBPlayCardCName, null, 'HKD', @sBPlayCurrCode, @sBPlayFxRate as wFxRate, @sBPlayCommission, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'B數單:'+ @sBPlayRefNo +N' - 勾取客戶('+@sBPlayCommDesc+N')佣金差額, 給予['+ @sBPlayAgentCode+']',
						'O', null, 
						0, 0, CAST(@pCompNo as varchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sBPlayCardCustCodeIn, @sSettleTranNo+'S'
			set @sBPlayRefChipTranRID =@sStartRID
			
			-- Insert to eSettleTranInstantDtlSum
			Set @sRecCount = 1
			EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID
			insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select  @sStartRID as RowID,	 
					@sSettleTranNo as wSettleTranNo,	
					@pInstantCardCodeInBPlay as wAgentCodeIn, 
					'S' as wTranType, 
					@sBPlayCompNo as wSettleCompNo, '' as wRollType, 
					--left(@sBPlayRefNo, 10) as wTableType, 
					'' as wTableType, 
					'' as wPlayType, '' as wChipCode,
					@sBPlayCurrCode as wCurrCode, '' as wCardCode, 
					@sBPlayShowType as wShowType, 
					@sBPlayRolling as wRolling, 
					(@sBPlayCommission * -1) as wComm, 
					0 as wCommCutOff, 0 as wCommDiff,
					@sBPlayRefChipTranRID as wReferRID, 
					'NORMAL' as wType, '' as wIsMthInterestRoll, '' as wIsLocalCapital, 0 as wFxRate,
					@sBPlayRefNo as wRefNoBPlay				
			
			Set @sRecCount = 1
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID 
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)						
			Select @sStartRID as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS', 
						@sBPlayAgentCodeIn, @sBPlayAgentCName , null, 'HKD', @sBPlayCurrCode, @sBPlayFxRate as wFxRate, @sBPlayCommission, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'B數單:'+ @sBPlayRefNo +N' - 勾取客戶('+@sBPlayCommDesc+N')佣金差額, 由['+@sBPlayCardCName+ N']存入', 
						'O', null, 
						0, 0, CAST(@pCompNo as varchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sBPlayCustCodeIn, @sSettleTranNo+'S'
			
			set @sBPlayRefChipTranRID =@sStartRID

			-- Insert to eSettleTranInstantDtlSum
			Set @sRecCount = 1
			EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID 
			insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, 
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select  @sStartRID as RowID,	 
					@sSettleTranNo as wSettleTranNo,	
					@sBPlayAgentCodeIn as wAgentCodeIn, 
					'S' as wTranType, 
					@sBPlayCompNo as wSettleCompNo, '' as wRollType, 
					--left(@sBPlayRefNo, 10) as wTableType, 
					'' as wTableType, 
					'' as wPlayType, '' as wChipCode,
					@sBPlayCurrCode as wCurrCode, '' as wCardCode, 
					@sBPlayShowType as wShowType, 
					@sBPlayRolling as wRolling, 
					@sBPlayCommission as wComm, 
					0 as wCommCutOff, 0 as wCommDiff,
					@sBPlayRefChipTranRID as wReferRID, 
					'NORMAL' as wType, '' as wIsMthInterestRoll, '' as wIsLocalCapital, 0 as wFxRate,
					@sBPlayRefNo as wRefNoBPlay
										 
			FETCH NEXT FROM gBPlay_cursor INTO @sBPlayAgentCodeIn, @sBPlayRefNo, @sBPlayCompNo, @sBPlayCurrCode, @sBPlayShowType, @sBPlayRolling, @sBPlayCommission, @sBPlayAgentCode, @sBPlayAgentCName, @sBPlayFxRate
		END
		CLOSE gBPlay_cursor
		DEALLOCATE gBPlay_cursor	

		

		-------------------------------------------------------------------------------------------------------------------


		--Test
		--select * from dbo.eSettleTranInstantDtlSum
		--select * from eSettleTranInstantDtl d where d.wSettleTranNo =@sSettleTranNo
		--select * from eChipTran where (wSettleInstantTranNo=@sSettleTranNo or wSettleInstantTranNo=@sSettleTranNo+'B')
		-------------------------------------------------------------------------------------
		--- Create IOU Bonus (eIOUBonusDtl)		
		/*	
			IF @sHaveBonusIOU = 'Y' begin
				Insert into eIOUBonusDtl
						(wCompNo, wRollTranNo, wYearMth_Create, wAgentCodeIn_Gain, wRolling, wComm_Cash, wComm_IOU, wComm_Share, wComm_CIOU, 
						  wPartialPercentage, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wYearMth_Complete, wSettleTranNo, 
						  wType, wStatus, wUpdBy, wUpdDt)
					Select @sCompNoMain, m.wRollTranNo, @sYearMth, m.wAgentCodeIn , 
							(m.wC_Roll+m.wS_Roll+m.wI_Roll+m.wCI_Roll) as wRolling, m.wC_Comm, m.wI_Comm, m.wS_Comm, m.wCI_Comm, 
							b.wPartialPercentage, m.wC_Comm, m.wI_Comm, m.wS_Comm, m.wCI_Comm,  
							(CASE WHEN m.wCondition = 'KEEP' THEN '' ELSE @sYearMth END) as wYearMth_Complete, @sSettleTranNo,
							m.wBonusType, (CASE WHEN m.wCondition = 'KEEP' THEN m.wCondition ELSE 'C' END),
							@pUpdBy, @sCurDateTime					
					From #sMthEndLst_Bonus m
						Left Join
							(Select wRollTranNo, min(wPartialPercentage) as wPartialPercentage From #sRollList_Bonus Group by wRollTranNo) b 
						on b.wRollTranNo = m.wRollTranNo
					Where m.wBonusType != ''
			end
		*/
		-------------------------------------------------------------------------------------
		--- Create BF Expense (eBFTran - wItemGrp='BFEXP')
		Select @sRecCount = count(distinct wagentcodein)+1 From #sMthEndLst Where wCommissionCutoff <0
		EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount)
--select 'BFEXP', @sRecCount, @sRID, @sStartRID		

				
		
		---
		Insert into eBFTran
				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
				  wFrAgentCodeIn, wCurrCode, wFxRate , wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
				  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, wUpdBy, wUpdDt, wSettleInstantTranNo,
				  wInAmtHKD, 
				  wOutAmtHKD, wTotSetAmtHKD)
			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
					@sCompNoMain, @sCageCodeIn, CAST(@sCompNoMain as varchar(2)) +'_' + @sYearMth + '_00', @sSettleDate, @pShift,
					@sCurDateTime, '', wAgentCodeIn, '',  @sLocationCurrCode, 
					max((CASE WHEN @pGlobalPointFxRate is null THEN isnull(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) as wFxRate, 
					ROUND(sum(wCommissionCutoff)*-1,0),
					0, '' as wExpirePeriod, '' as wActionType, 'BFEXP', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' as wRemark,'', 0, 
					null as wLastSettleDate, CAST(@sCompNoMain as varchar(2)) +'_' + @sNextYearMth + '_00',					
					'O' as wStatus, @pUpdBy, @sCurDateTime, @sSettleTranNo,
					max((CASE WHEN @pGlobalPointFxRate is null THEN isnull(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) * ROUND(sum(wCommissionCutoff)*-1,0) as wInAmtHKD,
					0 as wOutAmtHKD, 0 as wTotSetAmtHKD					
			From #sMthEndLst Where wCommissionCutoff <0
					and wTranType ='H'
					Group by wAgentCodeIn 
					--Order by wAgentCodeIn;

	
		---
		--Update eBFTran set wTranNo = RowID Where wCompNo=@sCompNoMain And SUBSTRING(wPeriodCodeIn,4,6)= @sYearMth 
		--				And wTranNo='' And wActionType ='' And wItemGrp='BFEXP' ;		
		Update eBFTran set wTranNo = RowID Where wCompNo=@sCompNoMain And SUBSTRING(wPeriodCodeIn,4,6)= @sYearMth 
						And wTranNo='' And wActionType ='' And wItemGrp='BFEXP' and wSettleInstantTranNo=@sSettleTranNo;	

		
		-------------------------------------------------------------------------------------		
		--- Create BF Expense Settle (eBFTran - wItemGrp='BFEXP')				
		--- Create eBFTranSettle Record
		Select @sRecCount = count(*)+1 From #sBFExp Where wBFExpSettle >0;
		EXEC spaGetRowID @sCompNoMain, 'eBFTranSettle', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)


	
		--- 
		Insert into eBFTranSettle
				(RowID, wCompNo, wCageCodeIn, wBFRID,      wSettleRID, wAmount, wUpdBy, wUpdDt, wSettleInstantTranNo,
					wCurrCode, wFxRate, wAmountHKD)
			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
					e.wCompNo, cg.wCageCodeIn, wBFExpRID,  wSettleRID, wBFExpSettle, @pUpdBy, @sCurDateTime, @sSettleTranNo,
					e.wCurrCode, e.wFxRate, (e.wBFExpSettle * e.wFxRate) as wAmountHKD					
			From #sBFExp e Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo 
			Where wBFExpSettle >0;

		
		--- Update Header base on wBFExpRID
		Update e Set wTotSetAmt = wTotSetAmt + b.wBFExpSettle, wLastSettleDate = @sSettleDate,
					 wStatus = (CASE WHEN wTotSetAmt + b.wBFExpSettle = wInAmt THEN 'C' ELSE 'O' END)
			from dbo.eBFTran e Left Join #sBFExp b on b.wBFExpRID = e.RowID 
			Where b.wBFExpRID is not null
		-------------------------------------------------------------------------------------			
		Select @sRecCount = count(*)+1 From #sBFExp Where wBFExpSettle >0;
		EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output;		
		SET @sStartRID = @sRID - (@sRecCount-1)	
		Update s  set wSettleRID = s1.wRecRID
			From #sBFExp s Left Join 
				(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
				 From #sBFExp Where wBFExpSettle >0) as s1 on s1.wRID = s.wRID; 


		
		----
		Insert into eBFTran
				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
				  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
				  wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, wUpdBy, wUpdDt,
				  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD)
			Select wSettleRID, 
					e.wCompNo, cg.wCageCodeIn, CAST(e.wCompNo as varchar(2)) +'_' + @sYearMth + '_00', @sSettleDate, @pShift,
					@sCurDateTime, '', wAgentCodeIn, '', wCurrCode, wFxRate, 0 as wInAmt, wBFExpSettle as wOutAmt,
					'' as wExpirePeriod, 'ADJ' as wActionType, 'BFEXP', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'- 回'+ @sBFExpCardCName  as wRemark, @sSettleTranNo,
					0, null as wLastSettleDate, CAST(e.wCompNo as varchar(2)) +'_' + @sYearMth + '_00',
					'O', @pUpdBy, @sCurDateTime	,
					0 as wInAmtHKD, (wBFExpSettle * wFxRate) as wOutAmtHKD, 0 as wTotSetAmtHKD									
			From #sBFExp e Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo
			Where wBFExpSettle >0
			--Order by wSettleRID		
		---
		Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo=''	
							And wActionType ='ADJ' And wItemGrp='BFEXP'				
		---
		Update s set wSettleRID =b.RowID  
			from dbo.eBFTranSettle s left join eBFTran b on s.wCompNo =s.wCompNo and b.wSettleInstantTranNo =s.wSettleInstantTranNo 
			where s.wSettleInstantTranNo =@sSettleTranNo and b.wAgentCodeIn =@pAgentCodeIn 

		
		-------------------------------------------------------------------------------------
		-- Added by Lego
		-- Move to Other Account (e.g. 會1)		
		/*			
			Select @sRecCount = count(*)+1 From #sBFExp Where wBFExpSettle >0;
			EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output;		
			SET @sStartRID = @sRID - (@sRecCount-1)	

			Update s  set wSettleRID = s1.wRecRID
				From #sBFExp s Left Join 
					(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
					 From #sBFExp Where wBFExpSettle >0) as s1 on s1.wRID = s.wRID; 

			---
			Insert into eBFTran
					(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
					  wFrAgentCodeIn, wCurrCode, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
					  wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, wUpdBy, wUpdDt)
				Select wSettleRID, 
						e.wCompNo, cg.wCageCodeIn, CAST(e.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00', @sSettleDate, @pShift,
						@sCurDateTime, '', @sBFExpCard, '', 'HKD', wBFExpSettle as wInAmt , 0 as wOutAmt,
						'' as wExpirePeriod, 'ADJ' as wActionType, 'BFEXP', N'即結 -'+@sAgentCode + '之欠消費' as wRemark, @sSettleTranNo,
						0, null as wLastSettleDate, CAST(e.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00',
						'O', @pUpdBy, @sCurDateTime										
				From #sBFExp e Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo
				Where wBFExpSettle >0
				--Order by wSettleRID

			---
			Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo=''	
								And wActionType ='ADJ' And wItemGrp='BFEXP'
		*/
		;With #TmpBFExp as (Select wAgentCodeIn, sum(wBFExpSettle) as wTotalBFExp from #sBFExp 
												where wAgentCodeIn=@pAgentCodeIn and wBFExpSettle<>0
												group by wAgentCodeIn)
		Select @sRecCount = count(*)+1 From #TmpBFExp
		-----
		EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output;		
		SET @sStartRID = @sRID - (@sRecCount-1)	

		-----
		--Update s  set wSettleRID = s1.wRecRID
		--	From #sBFExp s Left Join 
		--		(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
		--		 From #sBFExp Where wBFExpSettle >0) as s1 on s1.wRID = s.wRID; 
		
		insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)
			Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn))) as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS', 
						@sBFExpCardCodeIn, @sBFExpCardCName , null, 'HKD', @sCurrCode , @sFxRate, round(e.wTotalBFExp,0), 	0, 0, 0,
						'STORE_C', 'B',  N'找前消費從['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出轉入]', 'O', null, 0, 0, CAST(@pCompNo as varchar(2)) +'_' + @sYearMth + '_00',					
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, @sBFExpCust, @sSettleTranNo 
				from (Select wAgentCodeIn, sum(wBFExpSettle) as wTotalBFExp from #sBFExp 
												where wAgentCodeIn=@pAgentCodeIn and wBFExpSettle<>0
												group by wAgentCodeIn) as e 
			
		-------------------------------------------------------------------------------------		
		--- Create BF Drink (eBFTran - wItemGrp='DRINK')
		Select @sRecCount = count(*)+1 From 
						(Select distinct wCompNo, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
						  From #sCommList 
						 Where (wDrinkShareExpirePeriod > @sYearMth or wDrinkNonShareExpirePeriod > @sYearMth)
							And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0) a;						 
		EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)
--select 'BFDRINK', @sRecCount, @sRID, @sStartRID


		---
		Insert into eBFTran
				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, 
					wCurDateTime, wTranNo, wAgentCodeIn, 
					wFrAgentCodeIn, wCurrCode, wFxRate, 
					wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
					wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
					wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, 
					wUpdBy, wUpdDt)
			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
					c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @sYearMth + '_00', @sSettleDate, @pShift,
					@sCurDateTime, '', wAgentCodeIn, 
					'', @sLocationCurrCode as wCurrCode, max(isnull(wFxRateCurrToHKD,1)) as wFxRate , 
					ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) as wInAmt, 0 as wOutAmt,
					(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod, 
					'' as wActionType, 'DRINK', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' as wRemark, @sSettleTranNo, 0,
					null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00',
					'O' as wStatus, 
					ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) * max(isnull(wFxRateCurrToHKD,1)) as wInAmtHKD,
					0 as wOutAmtHKD, 0 as wTotSetAmtHKD,
					@pUpdBy, @sCurDateTime					
			From #sCommList c Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo
			Where (wDrinkShareExpirePeriod > @sYearMth or wDrinkNonShareExpirePeriod > @sYearMth)
				  And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0
			Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod		

			--Order by wAgentCodeIn
		---
		Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo='' 
									And wActionType ='' And wItemGrp='DRINK';



		

		-------------------------------------------------------------------------------------		
		--- Create BF Drink (Free Expense) (eBFTran - wItemGrp='DRINK')
		Select @sRecCount = count(*)+1 From 
						(Select distinct wCompNo, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
						  From #sExpList Where wFreeExp='Y' And round(wExpShare - wExpShareSettle,0) < 0
								And (wDrinkShareExpirePeriod > @sYearMth or wDrinkNonShareExpirePeriod > @sYearMth)) a;						 
		EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'BFDRINK', @sRecCount, @sRID, @sStartRID				


		---	
		Insert into eBFTran
				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
				  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
				  wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
				  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, 
				  wUpdBy, wUpdDt)
			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
					c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @sYearMth + '_00', @sSettleDate, @pShift,
					@sCurDateTime, '', c.wAgentCodeIn, '', @sLocationCurrCode as wCurrCode, max(isnull(cu.wFxRateDaily,1)) as wFxRate, 
					ROUND(sum(wExpShare - wExpShareSettle)* -1,0), 0,
					(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod, 
					'' as wActionType, 'DRINK', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' as wRemark, @sSettleTranNo, 0,
					null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00',
					'O' as wStatus, 
					ROUND(sum(wExpShare - wExpShareSettle)* -1,0) * max(isnull(cu.wFxRateDaily,1)) as wInAmt, 
					0 as wOutAmtHKD, 0 as wTotSetAmtHKD, 
					@pUpdBy, @sCurDateTime					
			From #sExpList c Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo 
							 Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = @sLocationCurrCode And cu.wToCurr = 'HKD'
			Where wFreeExp='Y' And round(c.wExpShare - c.wExpShareSettle,0) < 0
				And (wDrinkShareExpirePeriod > @sYearMth or wDrinkNonShareExpirePeriod > @sYearMth)
			Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
			--Order by wAgentCodeIn	

		---
		Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo='' 
											And wActionType ='' And wItemGrp='DRINK';

		
		-------------------------------------------------------------------------------------
		--- Create BF Drink Settle (eBFTran - wItemGrp='BFEXP')
		Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
		EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Update s set wSettleRID = s1.wRecRID
			From #sBFDrinkList s Left Join 
				(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
				 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0) as s1 on s1.wRID = s.wRID; 
--select 'BFDRINKSET', @sRecCount, @sRID, @sStartRID


	
		---
		Insert into eBFTran
				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
				  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
				  wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
				   wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
			Select wSettleRID, 
					d.wCompNo, cg.wCageCodeIn, CAST(d.wCompNo as varchar(2)) +'_' + @sYearMth + '_00', @sSettleDate, @pShift,
					@sCurDateTime, '', d.wAgentCodeIn, '', 
					d.wCurrCode, d.wFxRate, 
					0 as wInAmt, 
					round((wBFDrinkShareSettle + wBFDrinkNonShareSettle), 4, 1) as wOutAmt,					
					'' as wExpirePeriod, 'ADJ' as wActionType, 'DRINK', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' +
					 (case when (wBFDrinkShareSettle + wBFDrinkNonShareSettle)>0 and wGlobalUse>=1 then 
						N', 扣減其他區積分 (積分以'+ @sCompCurrCode+ N'計算),'+
						N'(貨幣兌換率:'+format(d.wPointFxRate ,'##0.######') +')'+									
						N'(折扣比率:'+format(d.wDeductRatio ,'##0.######') +')'+					
						N', 當作'+@sCompCName+' ' +format(isnull((wBFDrinkShareSettle + wBFDrinkNonShareSettle)* d.wPointFxRate * d.wDeductRatio ,0) ,'##0.######') + N'積分使用'
						--N', 當作'+@sCompCName+' ' +format(isnull(wGlobalPoint_InForeignCurr,0) ,'##0.######') + N'積分使用'
						else 
							'' 
						end) as wRemark, 
						@sSettleTranNo,
					0, null as wLastSettleDate, CAST(d.wCompNo as varchar(2)) +'_' + @sYearMth + '_00',
					'O', 
					0 as wInAmtHKD, (round(((wBFDrinkShareSettle + wBFDrinkNonShareSettle)), 4, 1) * d.wCurFxRate_InHKD) as wOutAmtHKD,
					0 as wTotSetAmtHKD,
					@pUpdBy, @sCurDateTime					
			From #sBFDrinkList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo
								 --left join 
								 --(Select wCompNo, wAgentCodeIn, sum(wGlobalPoint_InHKD) as wGlobalPoint_InHKD,
									--	sum(wGlobalPoint_InForeignCurr) as wGlobalPoint_InForeignCurr
									-- from #sMthEndLst where wTranType='H' group by wCompNo, wAgentCodeIn) as m 
									-- on m.wCompNo =d.wCompNo and m.wAgentCodeIn =d.wAgentCodeIn 
			Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0
			--Order by wSettleRID;		

		---
		Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo='' 
								And wActionType ='ADJ' And wItemGrp='DRINK';			
		
												
		--- Create eBFTranSettle Record
		Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
		EXEC spaGetRowID @sCompNoMain, 'eBFTranSettle', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)

	

		--- 
		Insert into eBFTranSettle
				(RowID, wCompNo, wCageCodeIn, wBFRID,  wCurrCode,  wFxRate,  wSettleRID, wAmount, wAmountHKD, wUpdBy, wUpdDt,wSettleInstantTranNo)
			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
					d.wCompNo, cg.wCageCodeIn, wBFDrinkRID,  d.wCurrCode, d.wFxRate , wSettleRID, 					
					round((((wBFDrinkShareSettle + wBFDrinkNonShareSettle))), 4, 1),					
					round((((wBFDrinkShareSettle + wBFDrinkNonShareSettle))) * d.wCurFxRate_InHKD, 4, 1),
					--(wBFDrinkShareSettle+wBFDrinkNonShareSettle), 
					@pUpdBy, @sCurDateTime, @sSettleTranNo				
			From #sBFDrinkList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo
			Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;	



		--------- Update Header base on wBFExpRID
		------Update e Set wTotSetAmt = wTotSetAmt + (b.wBFDrinkShareSettle+b.wBFDrinkNonShareSettle), 
		------			 wLastSettleDate = @sSettleDate,  wStatus = (CASE WHEN wTotSetAmt + 
		------					(b.wBFDrinkShareSettle+b.wBFDrinkNonShareSettle) = wInAmt THEN 'C' ELSE 'O' END)
		------	From eBFTran e Left Join #sBFDrinkList b on b.wBFDrinkRID = e.RowID 
		------	Where b.wBFDrinkRID is not null			

		
		--- Update Header base on wBFExpRID
		/*
		Update e Set wTotSetAmt = wTotSetAmt + (round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) /b.wPointFxRate /b.wDeductRatio, 0, 1)), 
						wLastSettleDate = @sSettleDate,  wStatus = (CASE WHEN wTotSetAmt + 
							round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wDeductRatio, 0, 1) = wInAmt THEN 'C' ELSE 'O' END)
			From eBFTran e Left Join #sBFDrinkList b on b.wBFDrinkRID = e.RowID 
			Where b.wBFDrinkRID is not null	
		*/
		Update e Set wTotSetAmt = wTotSetAmt + (round(((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle)), 4, 1)), 
						wTotSetAmtHKD = (wTotSetAmt + (round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wCurFxRate_InHKD * b.wDeductRatio, 4, 1))), 
						wLastSettleDate = @sSettleDate,  wStatus = (CASE WHEN wTotSetAmt + 
							round(((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle)), 4, 1) = wInAmt THEN 'C' ELSE 'O' END)
			from dbo.eBFTran e Left Join #sBFDrinkList b on b.wBFDrinkRID = e.RowID 
			Where b.wBFDrinkRID is not null	

		
		-------------------------------------------------------------------------------------
		--- Create Penalty Settle (eIOUPenalty)
		Select @sRecCount = count(*)+1 From #sPenaltyList Where wPenaltySettle > 0
		EXEC spaGetRowID @sCompNoMain, 'eIOUPenalty', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Update s set wSettleRID = s1.wRecRID
			From #sPenaltyList s Left Join 
				(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
				 From #sPenaltyList Where wPenaltySettle > 0) as s1 on s1.wRID = s.wRID;
--select 'PENALTY', @sRecCount, @sRID, @sStartRID		 

		-----
		Insert into eIOUPenalty
			(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, 
			 wInAmt, wOutAmt, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wActionType, wLastSettleDate, 
			 wUpdBy, wUpdDt, wRefNo, wIOURid, wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, 
             wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, 
             wPenaltyRID, wStatus, wSettleInstantTranNo, wSettleType)		
			Select wSettleRID, d.wCompNo, cg.wCageCodeIn, @sSettleDate, @pShift, @sCurDateTime, 
					CAST(d.wCompNo as varchar(2)) +'_' + @sYearMth + '_00', '', wAgentCodeIn, 0 as wInAmt, 
					wPenaltySettle as wOutAmt, '', 0 as wTotSettleAmt, '' as wItemType, 
					'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' as wRemark, 'I', null as wLastSettleDate, @pUpdBy, @sCurDateTime, '', 0, 
					null as wCreateDate, 0, 0 as wCreditDays, null as wPenaltyStartDate, 0, 0, null as wRtnDate, 
					0, 0, 0, 0 as wRemainAmt, 0, 0 as wDisable_Current, 0, 'O', @sSettleTranNo, 'IP'
			From #sPenaltyList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo 
			Where wPenaltySettle > 0	
			--Order by wSettleRID		

					

		------------------------------------
		--- Create eIOUPenaltySettle Record
		Select @sRecCount = count(*)+1 From #sPenaltyList Where wPenaltySettle > 0
		EXEC spaGetRowID @sCompNoMain, 'eIOUPenaltySettle', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		
			
		Insert into eIOUPenaltySettle
				(RowID, wCompNo, wCageCodeIn, wPenaltyRID, wSettleRID, wAmount, wType, wUpdBy, wUpdDt, wSettleInstantTranNo)
			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
					d.wCompNo, cg.wCageCodeIn, wPenaltyRID, wSettleRID, wPenaltySettle, 'I',
					@pUpdBy, @sCurDateTime, @sSettleTranNo 				
			From #sPenaltyList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo  
			Where wPenaltySettle > 0;
		--- Update Header base on wBFExpRID
		Update e Set wTotSettleAmt = wTotSettleAmt + wPenaltySettle, 
					 wLastSettleDate = @sSettleDate,  
					 wStatus = (CASE WHEN (wTotSettleAmt + wPenaltySettle) = wInAmt THEN 'C' ELSE 'O' END)
			from dbo.eIOUPenalty e Left Join #sPenaltyList b on b.wPenaltyRID = e.RowID 
			Where b.wPenaltyRID is not null		


		-------------------------------------------------------------------------------------
	/*
		-- Update Mark eRollTranDtl has Settled By SettleTranNo + A			
			Update eRollTranDtl set wSettleInstantTranNo = @sSettleTranNo+'_A' where RowID in (Select wRID from #sRollTranDtl_RowID)

			-- Mark RollTran
			Update h set h.wSettleInstantTranNo = @sSettleTranNo+'_A' 
			from eRollTran h left join  eRollTranDtl d on h.wTranNo =d.wTranNo where d.wSettleInstantTranNo =@sSettleTranNo+'_A' 

		-- Update Mark eExpTran has Settled By SettleTranNo		
			Update eExpTran set wSettleInstantTranNo =@sSettleTranNo+'_A'  where RowID in (Select wRID from #sExpTran_RowID )
	*/	


		-------------------------------------------------------------------------------------
		-- Add (-)ve Transactions at eExpTran		
		-- Settle 卡消費 (外External)

		Select @sRecCount = count(*)+1 from (Select s.wCompNo from #sMthEndLst s where wCurTotExp_Card <>0 and s.wTranType='H' group by s.wCompNo) as s
		if @sRecCount >0 
		begin
			-- External for UO
			Select @sRecCount =count(*)+1 from #sExpList where wExpGroup ='UOE' and (wExpShare +wExpNonShare)<>0
			 
			EXEC spaGetRowID @sCompNoMain, 'eExpTran', @sRecCount, @rtn = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)

		
			Insert into eExpTran(
				RowID, wCompNo,wCageCodeIn,wTranNo, wDate,	wCurDateTime,	wShift,
				wAgentCodeIn,	wCardCodeIn,	wCustName,	wShopName,
				wExpTypeCode,	wExpTargetCode,	wExpCode,	wExpSubCode1,	wCurCode,
				wRoomNo,	wRoomCfmCode,	wRoomBookDt,	wRoomCheckInDt,	wRoomDeptDt,	wNight,	wUnit,
				wPrice,	wRoomExpAmt,	wAmount,	wExpLocation,	wVoucherNo,	wVoucherDt,	wRemark,
				wPeriodCodeIn,	wExpType,	wExpGroup,	wDeductType,	wPrtPage,	wPrtRow,	wTotSetAmt,	wUpdBy,	wUpdDt,
				wRefRid,	wReferId,	wExpSite,	wReferUpdBy,	wSettleInstantTranNo,	wEliteCodeIn, wIsAdj,wExpCategory)
			Select	@sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				s.wAgentCodeIn , s.wCardCodeIn 	, '', '',
				NULL,	NULL, NULL,	NULL,	@sCurrCode,
				'', '', NULL,	NULL, NULL,	0,	1,			
				isnull(sum(s.wExpShare +s.wExpNonShare),0) * -1,
				0,	
				isnull(sum(s.wExpShare +s.wExpNonShare),0) * -1,
				'', '', @sSettleDate as wVoucherDt, '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N' 卡消費支',
				CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00','E','UO','DC',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y',wExpCategory
				from #sExpList s 
				where s.wExpGroup ='UOE' and (s.wExpShare +s.wExpNonShare)<>0
				group by s.wCompNo, s.wAgentCodeIn, s.wCardCodeIn 


	
		/*
			Select 				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				s.wAgentCodeIn , ''	, '', '',
				NULL,	NULL, NULL,	NULL,	'HKD',
				'', '', NULL,	NULL, NULL,	0,	1,			
				isnull(sum(wUO_E),0) * -1,
				0,	
				isnull(sum(wUO_E),0) * -1,
				'', '', NULL, '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N' 卡消費支',
				CAST(s.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00','E','UO','DC',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y'
				from #sExpList s 
				where wUO_E<>0
				group by s.wCompNo, s.wAgentCodeIn
		*/ 
		/*
			Select 				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				s.wAgentCodeIn , ''	, '', '',
				NULL,	NULL, NULL,	NULL,	'HKD',
				'', '', NULL,	NULL, NULL,	0,	1,
				--sum(wCurTotExp_Card) * -1,	
				isnull((Select sum(wUO_E) from #sExpList where wCompNo=s.wCompNo),0) * -1,
				0,	
				--sum(wCurTotExp_Card)* -1, 
				isnull((Select sum(wUO_E) from #sExpList where wCompNo=s.wCompNo),0) * -1,
				'', '', NULL, '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N' 卡消費支',
				CAST(s.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00','E','UO','DC',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y'
				from #sMthEndLst s 
				where wCurTotExp_Card <>0 and isnull((Select sum(wUO_E) from #sExpList where wCompNo=s.wCompNo),0) >0 
				group by s.wCompNo, s.wAgentCodeIn 	
		*/	

	
			-- Internal for UO
			Select @sRecCount =count(*)+1 from #sExpList where wExpGroup  ='UOI' and (wExpShare+wExpNonShare)<>0
			EXEC spaGetRowID @sCompNoMain, 'eExpTran', @sRecCount, @rtn = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)
			Insert into eExpTran(
				RowID, wCompNo,wCageCodeIn,wTranNo, wDate,	wCurDateTime,	wShift,
				wAgentCodeIn,	wCardCodeIn,	wCustName,	wShopName,
				wExpTypeCode,	wExpTargetCode,	wExpCode,	wExpSubCode1,	wCurCode,
				wRoomNo,	wRoomCfmCode,	wRoomBookDt,	wRoomCheckInDt,	wRoomDeptDt,	wNight,	wUnit,
				wPrice,	wRoomExpAmt,	wAmount,	wExpLocation,	wVoucherNo,	wVoucherDt,	wRemark,
				wPeriodCodeIn,	wExpType,	wExpGroup,	wDeductType,	wPrtPage,	wPrtRow,	wTotSetAmt,	wUpdBy,	wUpdDt,
				wRefRid,	wReferId,	wExpSite,	wReferUpdBy,	wSettleInstantTranNo,	wEliteCodeIn, wIsAdj,wExpCategory)
			Select  @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				s.wAgentCodeIn , s.wCardCodeIn , '', '',
				NULL,	NULL, NULL,	NULL,	@sCurrCode,
				'', '', NULL,	NULL, NULL,	0,	1,
				isnull(sum(s.wExpShare +s.wExpNonShare),0)* -1,
				0,	
				isnull(sum(s.wExpShare +s.wExpNonShare),0)* -1,
				 '', '', @sSettleDate as wVoucherDt, '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N' 卡消費支',
				CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00','I','UO','DC',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y',wExpCategory
				from #sExpList s 		
				where s.wExpGroup  ='UOI' and (s.wExpShare +s.wExpNonShare)<>0
				group by s.wCompNo, s.wAgentCodeIn, s.wCardCodeIn 

			

			/*
			Select 				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				s.wAgentCodeIn , ''	, '', '',
				NULL,	NULL, NULL,	NULL,	'HKD',
				'', '', NULL,	NULL, NULL,	0,	1,
				isnull(sum(wUO_I),0)* -1,
				0,	
				isnull(sum(wUO_I),0)* -1,
				 '', '', NULL, '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N' 卡消費支',
				CAST(s.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00','I','UO','DC',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y'
				from #sExpList s 		
				where wUO_I<>0
				group by s.wCompNo, s.wAgentCodeIn 	
			*/
			/*
			Select 				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				s.wAgentCodeIn , ''	, '', '',
				NULL,	NULL, NULL,	NULL,	'HKD',
				'', '', NULL,	NULL, NULL,	0,	1,
				--sum(wCurTotExp_Card) * -1,	
				isnull((Select sum(wUO_I) from #sExpList where wCompNo=s.wCompNo),0)* -1,
				0,	
				--sum(wCurTotExp_Card)* -1,
				isnull((Select sum(wUO_I) from #sExpList where wCompNo=s.wCompNo),0)* -1,
				 '', '', NULL, '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N' 卡消費支',
				CAST(s.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00','I','UO','DC',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y'
				from #sMthEndLst s 
				left join #sExpList e on e.wCompNo=s.wCompNo 
				where wCurTotExp_Card <>0 and isnull((Select sum(wUO_I) from #sExpList where wCompNo=s.wCompNo),0)>0 
				group by s.wCompNo, s.wAgentCodeIn 	
				*/
		end	

	/*
		Select @sRecCount = count(*)+1 from (Select s.wCompNo from #sMthEndLst s where wCurTotExp_Card >0 group by s.wCompNo) as s
		if @sRecCount >0 
		begin	
			-- Transfer to 公司 Expense Card
			EXEC spaGetRowID @sCompNoMain, 'eExpTran', @sRecCount, @rtn = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)
			Insert into eExpTran(
				RowID, wCompNo,wCageCodeIn,wTranNo, wDate,	wCurDateTime,	wShift,
				wAgentCodeIn,	wCardCodeIn,	wCustName,	wShopName,
				wExpTypeCode,	wExpTargetCode,	wExpCode,	wExpSubCode1,	wCurCode,
				wRoomNo,	wRoomCfmCode,	wRoomBookDt,	wRoomCheckInDt,	wRoomDeptDt,	wNight,	wUnit,
				wPrice,	wRoomExpAmt,	wAmount,	wExpLocation,	wVoucherNo,	wVoucherDt,	wRemark,
				wPeriodCodeIn,	wExpType,	wExpGroup,	wDeductType,	wPrtPage,	wPrtRow,	wTotSetAmt,	wUpdBy,	wUpdDt,
				wRefRid,	wReferId,	wExpSite,	wReferUpdBy,	wSettleInstantTranNo,	wEliteCodeIn, wIsAdj)
			Select 
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				@sExpCard2CodeIn , ''	, '', '',
				NULL,	NULL, NULL,	NULL,	'HKD',
				'', '', NULL,	NULL, NULL,	0,	1,
				sum(wCurTotExp_Card),	0,	sum(wCurTotExp_Card), '', '', NULL, N'即出-'+ @sAgentCName  +N'會員卡消費',
				CAST(s.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00','E','UO','DC',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y'
				from #sMthEndLst s where wCurTotExp_Card >0 
				group by s.wCompNo, s.wAgentCodeIn 

		end

  */
		-----------------------------
		-- Settle 內消費 (內Internal)
		Select  @sRecCount = count(*)+1 from (Select wCompNo from #sMthEndLst s where wCurTotExp <>0 and s.wTranType='H' group by s.wCompNo) as s
		--Select @sRecCount = count(*)+1 from #sMthEndLst s where wCurTotExp >0 group by s.wCompNo
		if @sRecCount >0 
		begin
			EXEC spaGetRowID @sCompNoMain, 'eExpTran', @sRecCount, @rtn = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)

		

			Insert into eExpTran(
				RowID, wCompNo,wCageCodeIn,wTranNo, wDate,	wCurDateTime,	wShift,
				wAgentCodeIn,	wCardCodeIn,	wCustName,	wShopName,
				wExpTypeCode,	wExpTargetCode,	wExpCode,	wExpSubCode1,	wCurCode,
				wRoomNo,	wRoomCfmCode,	wRoomBookDt,	wRoomCheckInDt,	wRoomDeptDt,	wNight,	wUnit,
				wPrice,	wRoomExpAmt,	wAmount,	wExpLocation,	wVoucherNo,	wVoucherDt,	wRemark,
				wPeriodCodeIn,	wExpType,	wExpGroup,	wDeductType,	wPrtPage,	wPrtRow,	wTotSetAmt,	wUpdBy,	wUpdDt,
				wRefRid,	wReferId,	wExpSite,	wReferUpdBy,	wSettleInstantTranNo,	wEliteCodeIn, wIsAdj,wExpCategory)
			Select 
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as varchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				s.wAgentCodeIn, ''	, '', '',
				NULL,	NULL, NULL,	NULL,	@sCurrCode,
				'', '', NULL,	NULL, NULL,	0,	1,
				sum(s.wExpShare +s.wExpNonShare) * -1,	0,	sum(s.wExpShare +s.wExpNonShare)* -1, 'M', '', @sSettleDate as wVoucherDt, 
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N'卡消費支' as wRemark,
				CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00','I','CRM','',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y',wExpCategory
				from #sExpList s 
				where s.wExpGroup ='' and (s.wExpShare +s.wExpNonShare)<>0
				group by s.wCompNo, s.wAgentCodeIn
			/*
			Select 
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				s.wAgentCodeIn, ''	, '', '',
				NULL,	NULL, NULL,	NULL,	'HKD',
				'', '', NULL,	NULL, NULL,	0,	1,
				sum(wCurTotExp) * -1,	0,	sum(wCurTotExp)* -1, 'M', '', NULL, '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N'卡消費支',
				CAST(s.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00','I','CRM','',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y'
				from #sMthEndLst s where wCurTotExp <>0  
				group by s.wCompNo, s.wAgentCodeIn 
			*/
				
				

	
		end
/*
		Select @sRecCount = count(*)+1 from (Select s.wCompNo from #sMthEndLst s where wCurTotExp >0 group by s.wCompNo) as s
		if @sRecCount >0 
		begin
		-- 	Transfer to 公司 Expense Card (Internal)
			EXEC spaGetRowID @sCompNoMain, 'eExpTran', @sRecCount, @rtn = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)
			Insert into eExpTran(
				RowID, wCompNo,wCageCodeIn,wTranNo, wDate,	wCurDateTime,	wShift,
				wAgentCodeIn,	wCardCodeIn,	wCustName,	wShopName,
				wExpTypeCode,	wExpTargetCode,	wExpCode,	wExpSubCode1,	wCurCode,
				wRoomNo,	wRoomCfmCode,	wRoomBookDt,	wRoomCheckInDt,	wRoomDeptDt,	wNight,	wUnit,
				wPrice,	wRoomExpAmt,	wAmount,	wExpLocation,	wVoucherNo,	wVoucherDt,	wRemark,
				wPeriodCodeIn,	wExpType,	wExpGroup,	wDeductType,	wPrtPage,	wPrtRow,	wTotSetAmt,	wUpdBy,	wUpdDt,
				wRefRid,	wReferId,	wExpSite,	wReferUpdBy,	wSettleInstantTranNo,	wEliteCodeIn, wIsAdj)
			Select 
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				 s.wCompNo,	cast(s.wCompNo as nvarchar(2))+ '00000001' as wCageCodeIn,	
				 @sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, @sSettleDate, @sCurDateTime,	@pShift,
				@sExpCard2CodeIn, ''	, '', '',
				NULL,	NULL, NULL,	NULL,	'HKD',
				'', '', NULL,	NULL, NULL,	0,	1,
				sum(wCurTotExp) ,	0,	sum(wCurTotExp), 'M', '', NULL, N'即出消費-'+@sAgentCName,
				CAST(s.wCompNo as nvarchar(2)) +'_' + @sYearMth + '_00','I','','DC',	0,	0,	0,	@pUpdBy , @sCurDateTime,
				NULL,	NULL,'',NULL,@sSettleTranNo, NULL,'Y'
				from #sMthEndLst s where wCurTotExp >0 
				group by s.wCompNo, s.wAgentCodeIn 

		end

*/



			-- Sync Records with CRM System
			IF @sEnableSyncCRM='Y' BEGIN
				
				DECLARE @zSyncRefRowID BIGINT
				DECLARE Sync_cursor CURSOR FOR
					SELECT RowID 
						FROM dbo.eExpTran 
						WHERE wExpGroup<>'UO' and wSettleInstantTranNo = @sSettleTranNo 
						ORDER BY RowID
				OPEN Sync_cursor;
				FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
				WHILE @@FETCH_STATUS = 0				
				BEGIN
					EXEC [spa].[SynRecToOtherParties]
						@pCompMainNo = @pCompNo,
						@pActionName = N'EXPENSE_INSTANT',
						@pSyncRefRowID = @zSyncRefRowID,
						@pSyncData = NULL,
						@pActionType = N'I',
						@pErrCode = @vSync_ErrCode OUTPUT,
						@pErrMsg = @vSync_ErrMsg OUTPUT
				FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
				END;
				CLOSE Sync_cursor
				DEALLOCATE Sync_cursor;	


				/* Move to [spa].[SynRecToOtherParties]
					/*************************************************/
					/******* Sync to CRM API                         */
					/************************************************/				
					declare @zSyncCRMUrl nvarchar(3000)
					declare @zSyncUrl nvarchar(3000)		
					declare @zSyncRefRowID bigint
					declare @zErrCode int
					declare @zErrMsg  nvarchar(200)
					declare	@zCRMLicKey				AS varchar(40) = '',
							@zApiName				AS varchar(50) = 'CRM_API_',
							@zDataXml				AS xml,								
							@zDataStr				AS nvarchar(max) = ''				
					set @zSyncCRMUrl =null
					set @zErrCode =0
					set @zErrMsg =''				
					set @zCRMLicKey  =null
					SELECT TOP 1 @zSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
					SELECT TOP 1 @zCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
				
					IF @zSyncCRMUrl IS NOT NULL	and @zCRMLicKey is not null
					BEGIN					
						SET @zSyncUrl = @zSyncCRMUrl + '/api/updateExpense'+'?key='+@zCRMLicKey	
						SET @zApiName = @zApiName + 'Expense'
						DECLARE Sync_cursor CURSOR FOR
							Select RowID from dbo.eExpTran 
								Where wExpGroup<>'UO' and wSettleInstantTranNo = @sSettleTranNo 
								order by RowID
						OPEN Sync_cursor;
						FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
						WHILE @@FETCH_STATUS = 0				
						BEGIN						
							SET @zDataXml = (Select 
												cast(e.RowID as varchar(14)) as RollexId,
												e.wCompNo as CompNo,
												e.wAgentCodeIn as AgentId,
												convert(varchar(19), e.wCurDateTime,120) as ExpenseDate,
												e.wCurCode as Currency,
												e.wAmount as Amount,
												isnull(e.wRemark,'') as Description,		
												isnull(e.wVoucherNo,'') as ReferenceNo
											 FROM 
												eExpTran e										
											 where 
												e.RowID=@zSyncRefRowID  FOR XML PATH ('expense')
											)
							SET @zDataStr= dbo.fn_XmlToJson(@zDataXml)						
							EXEC [spa].[WriteApiLog] 
								@pCompNo = @pCompNo,
								@pApiName = @zApiName,
								@pQueryStr = @zSyncUrl,
								@pPostData = @zDataStr,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @zSyncRefRowID,
								@pStatus = 'O',
								@pActionDt = NULL,
								@pType = 'SYNC',
								@pRtnCode = @zErrCode OUTPUT,
								@pErrMsg = @zErrMsg OUTPUT
						FETCH NEXT FROM Sync_cursor INTO @zSyncRefRowID
						END;
						CLOSE Sync_cursor
						DEALLOCATE Sync_cursor;	
					END				
					ELSE
						BEGIN
						DECLARE Sync_cursor CURSOR FOR
								Select RowID from dbo.eExpTran where wExpGroup<>'UO' and wSettleInstantTranNo =@sSettleTranNo order by RowID 

						OPEN Sync_cursor;
						FETCH NEXT FROM Sync_cursor INTO @sSynRefRowID
						WHILE @@FETCH_STATUS = 0				
						BEGIN	
							exec dbo.spaCreateApilog 'EXP', @pCompNo, @sSynRefRowID
						FETCH NEXT FROM Sync_cursor INTO @sSynRefRowID
						END;
						CLOSE Sync_cursor
						DEALLOCATE Sync_cursor;	
					END
				*/
				
			END


		-------------------------------------------------------------------------------------		
		-- Move to eChipTran by Expense Type
		/*
		; with tmpExp as (Select wAgentCodeIn, sum(wBFExpDeduct+wCurTotExp_Card+wCurTotExp) as wTotalExp 
											from #sMthEndLst
											where (wCurTotExp_Card<>0 or wCurTotExp <>0 or wBFExpDeduct<>0)
											group by wAgentCodeIn)
		*/
		--  Edit by Mark 2015/07/19
		/*
		SELECT sRecCount = count(*) 
		FROM #sCommListDtlSum clds
		WHERE clds.wExpDeduct <> 0;
		*/
		if @sRecCount >0 
		begin
		-- 	Transfer to 公司 Expense Card (Internal)
			;With #TmpComm as (Select * 
								FROM #sCommListDtlSum clds
								left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=clds.wCurrCode
								WHERE clds.wExpDeduct <> 0)
			Select @sRecCount = count(*)+1 From #TmpComm
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)

			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
			SELECT (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as RowID,
				@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS', 
				@sExpCard2CodeIn, @sExpCard2CName, null, 'HKD', clds.wCurrCode , cu.wFxRate, round(clds.wExpDeduct,0),	0, 0, 0,
				'STORE_C', 'B',  N'找消費從['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]轉入', 'O', null, 0, 0, CAST(@pCompNo as varchar(2)) +'_' + @sYearMth + '_00',
				0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
				null, null, null, null, (Select wAgentCodeIn from #sCardList where wType='ExpCard2Cust') as wCustomerRid, @sSettleTranNo 
			FROM #sCommListDtlSum clds
			left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=clds.wCurrCode
			WHERE clds.wExpDeduct <> 0;
		END
		/* Edit by Mark 2015/07/19
		; with tmpExp as (Select wAgentCodeIn, sum(wExpRemain) as wTotalExp 
											from #sMthEndLst
											where (wExpRemain<>0 ) and wTranType ='H'
											group by wAgentCodeIn)
		Select @sRecCount = count(*)+1 from tmpExp 

		if @sRecCount >0 
		begin
		-- 	Transfer to 公司 Expense Card (Internal)
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)


			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
				Select (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as RowID,
						@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS', 
						@sExpCard2CodeIn, @sExpCard2CName, null, 'HKD', @sCurrCode , @sFxRate, e.wTotalExp,	0, 0, 0,
						'STORE_C', 'B',  N'找消費從['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]轉入', 'O', null, 0, 0, CAST(@pCompNo as nvarchar(2)) +'_' + @sYearMth + '_00',
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
						null, null, null, null, (Select wAgentCodeIn from #sCardList where wType='ExpCard2Cust') as wCustomerRid, @sSettleTranNo 
				from (Select wAgentCodeIn, round(sum(wExpRemain),0) as wTotalExp 
											from #sMthEndLst
											where (wExpRemain<>0) and wTranType ='H'
											group by wAgentCodeIn) as e 


		end
		*/

		-------------------------------------------------------------------------------------
		-- Add to Difference of Commission Amount to DiffCard 即差咭 
		-------------------------------------------------------------------------------------	
		declare @sDiffComm NUMERIC(18,4)
		/*
		Select @sDiffComm=(wCommission - wCommissionCutoff) from eSettleTranInstant h where h.wSettleTranNo =@sSettleTranNo
		if @sDiffComm >0 
		begin 
			Set @sRecCount = 1
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)		

		
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
								wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
								wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
					Select @sStartRID as RowID,
							@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS', 
							@sDiffCardCodeIn, @sDiffCardCName , null, 'HKD', h.wCurrCode, h.wFxRate, (h.wCommission - h.wCommissionCutoff), 	0, 0, 0,
							'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'-即差金額]', 'O', null, 0, 0, CAST(@pCompNo as nvarchar(2)) +'_' + @sYearMth + '_00',
							0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
							null, null, null, null, (Select wAgentCodeIn from #sCardList where wType='DiffCardCust') as wCustomerRid , @sSettleTranNo 
					from eSettleTranInstant h where h.wSettleTranNo =@sSettleTranNo  

			

		end
		*/
		
		/* ---------------------------------------------------------------------------------------------
		-- Recal  即出差咭 , 因之前的咭被Round了, 有幾會再出現差額
		-- 即出差咭 =  即出碼佣咭 - 實出佣金  - 即出佣金消費咭 - 會消費(前消費咭) 
		*/
		;with cteComm as (
			Select 
				wCurrCode, 
				sum(wComm) as wComm
			from 
				#sCommListDtlSum
			where 
				wTranType='CD'
			group by 
				wCurrCode
		), cteCommCutOff as (
			Select 	
				wCurrCode, 
				sum(wCommCutOff) as wCommCutOff
			from
				#sCommListDtlSum
			where 
				wTranType='H'
			group by 
				wCurrCode
		), cteCurExp as (
			select	
				wCurrCode,
				sum(wCashChip) as wCashChip
			from 
				eChipTran 
			where 
				wSettleInstantTranNo=@sSettleTranNo
				and wAgentCodeIn=@sExpCard2CodeIn 
			group by 
				wCurrCode 
		), cteBFExp as (
			select	
				wCurrCode,
				sum(wCashChip) as wCashChip
			from 
				eChipTran 
			where 
				wSettleInstantTranNo=@sSettleTranNo
				and wAgentCodeIn=@sBFExpCardCodeIn
			group by 
				wCurrCode 
		)
		-- 即出差咭 =  即出碼佣咭 - 實出佣金  - 即出佣金消費咭 - 會消費(前消費咭) 
		update h 
			set wCommDiff = isnull(comm.wComm,0) 
							- isnull(commcutoff.wCommCutOff, 0) 
							- isnull(curExp.wCashChip, 0) 
							- isnull(bfExp.wCashChip, 0)
		from 
			#sCommListDtlSum h
		left join 
			cteComm comm on comm.wCurrCode =h.wCurrCode 
		left join 
			cteCommCutOff commCutOff on commCutOff.wCurrCode =h.wCurrCode 
		left join 
			cteCurExp curExp on curExp.wCurrCode =h.wCurrCode 
		left join 
			cteBFExp bfExp on bfExp.wCurrCode =h.wCurrCode 
		where 
			wTranType='H'
		
		------------------------------------------------------------------------------------------------------------------------

		if isnull((Select count(*) from #sCommListDtlSum where wTranType='H' and (wCommDiff)<>0),0)>0		
		begin 
			Set @sRecCount = isnull((Select count(*) from #sCommListDtlSum where wTranType='H' and (wCommDiff)<>0),0) +1
			EXEC spaGetRowID @sCompNoMain, 'eChipTran', @sRecCount, @rtn = @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)		
		
			insert into eChipTran (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
								wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
								wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
								wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
								wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo)		
					Select  (@sStartRID + (ROW_NUMBER() OVER (ORDER BY h.wAgentCodeIn))) as RowID,
							@pCompNo, @sCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS', 
							@sDiffCardCodeIn, @sDiffCardCName , null, 'HKD', h.wCurrCode, cu.wFxRate, (h.wCommDiff), 	0, 0, 0,
							'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'-即差金額]', 'O', null, 0, 0, CAST(@pCompNo as varchar(2)) +'_' + @sYearMth + '_00',
							0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N', 
							null, null, null, null, (Select wAgentCodeIn from #sCardList where wType='DiffCardCust') as wCustomerRid , @sSettleTranNo 
					from #sCommListDtlSum h 
					left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=h.wCurrCode
					where wTranType='H' and (wCommDiff)<>0
			

			update e set wReferRID= c.RowID 
			from dbo.eSettleTranInstantDtlSum e
			inner join eChipTran c on c.wSettleInstantTranNo=@sSettleTranNo and c.wAgentCodeIn=@sDiffCardCodeIn and e.wCurrCode=c.wCurrCode
			where c.wSettleInstantTranNo=@sSettleTranNo and c.wAgentCodeIn=@sDiffCardCodeIn
				 and e.wSettleTranNo =@sSettleTranNo and e.wTranType ='H'

			--test
			--Select * from eSettleTranInstantDtlSum where wSettleTranNo =@sSettleTranNo and wTranType ='H'
			--select * from eChipTran where wSettleInstantTranNo=@sSettleTranNo and wAgentCodeIn=@sDiffCardCodeIn
		end

		-------------------------------
		-- Rolling - Add (-ve) Rolling Trans
		---------------------------------

		-- Pass Guid into RollInsertXML
			;with cteRoll as (
				select *, 
					row_number() over (order by wCompNo) as wRowNo
				from #sRollTranDtl
			)
			update r set r.wGuidDateTime =dateadd(ms, r.wRowNo, @sRollXMLDateTime)
			from cteRoll r
			
			-- Set Guid Format
			update 
				r set r.wGUID=FORMAT(DATEADD(HOUR, 8, wGuidDateTime), 'yyyyMMddHHmmssfff') + '_' + cast(@sCompNoMain as varchar(2))+'00_INS'
			from 
				#sRollTranDtl r

			-- Convert to XML	
			Update #sRollTranDtl set wXML =	N'<DataSet><Record'+
											' RowID="0"'+
											' wCompNo='+ dbo.fnDq (wCompNo)+
											' wCageCodeIn='+dbo.fnDq (wCageCodeIn)+
											--' wTranNo=""'+
											' wTranNo='+dbo.fnDq (wTranNo)+
											' wSeqNo="1"'+
											' wDate='+dbo.fnDq(convert(nvarchar(10), @sSettleDate, 121))+
											' wShift='+dbo.fnDq(@pShift)+
											' wRollDateTime='+dbo.fnDq(convert(nvarchar(10), @sCurDateTime, 121))+
											' wCashType="N"' +
											' wChipCode='+ dbo.fnDq(wChipCode)+
											' wRolling='+dbo.fnDq(wRolling)+
											' wDailyBal="0"'+											
											' wMthBal="0"'+
											' wRemark='+ dbo.fnDq(wRemark)+
											' wSetType='+ dbo.fnDq(wSetType)+
											' wUpdBy='+dbo.fnDq(@pUpdBy)+
											' wUpdDt='+dbo.fnDq(convert(nvarchar(10), @sCurDateTime, 121))+ 
											' wPrtPage="1"'+ 
											' wPrtRow="1"'+ 											
											' wPeriodCodeIn='+dbo.fnDq(wPeriodCodeIn)+
											' wTableType='+ dbo.fnDq(wTableType)+
											' wCurrCode='+ dbo.fnDq(wCurrCode)+
											' wCardCode='+ dbo.fnDq(wCardCode)+
											' wFxRate='+ dbo.fnDq(wFxRateRoll)+
										--	' wFxRate='+ dbo.fnDq(wFxRate)+
											' wCounter="1"'+
											' wAgentStaffName=""' + 
											' wAgentCodeIn='+ dbo.fnDq(wAgentCodeIn)+
											' wCName='+dbo.fnDq(wCName)+ 
											' wLineGrp='+dbo.fnDq(wLineGrp)+ 
											' wCageCName='+dbo.fnDq(wCageCName)+ 
											' wCashAmt='+dbo.fnDq((case when wRollTypeCode='C' then wRolling else 0 end))+
											' wCapitalAmt="0"'+
											' wIOUAmt="0"'+ 
											' wCIOUAmt="0"'+ 
											' wOperateRefNo=""'+
											' wSettleInstantTranNo='+ dbo.fnDq(@sSettleTranNo)+
											' wRefNoBPlay='+dbo.fnDq(wShowType)+ 
											' wPlayType='+dbo.fnDq(wPlayType)+
											' wIsMthInterestRoll='+dbo.fnDq(wIsMthInterestRoll)+
											' wIsLocalCapital='+dbo.fnDq(wIsLocalCapital)+ 
											' wMIOUAmt='+dbo.fnDq((case when wRollTypeCode='MI' then wRolling else 0 end))+
											' wMIORatioAmt ="0"'+
											' wMIORatio ="0"'+
											' wRollSource ="" '+
											' wGuid='+dbo.fnDq(wGuid)+
											'/></DataSet>'
			
			--Test
			--select * from #sRollTranDtl
			--Debug 
            --DECLARE @v XML = (SELECT * FROM #sRollTranDtl FOR XML AUTO)

			declare @sKeyNo int
			declare @sCurrIsLocalCapital varchar(1)
			declare @sIsLocalCapital varchar(1)
			declare @sNewRollTranNo varchar(14)
			declare @sNewRollRowID bigint
			declare @sTmpKey varchar(50)
			declare @cuAgentCodeIn varchar(14)

			set @sCurrIsLocalCapital=''
			-- Loop for inserting eRollTranDtl 
			DECLARE cuTran CURSOR local static read_only		
			FOR 
				SELECT 
					wAgentCodeIn, wXML, wKeyNo, wIsLocalCapital 
				FROM 
					#sRollTranDtl 
				ORDER BY
					wAgentCodeIn, wCompNo, wCardCode,wChipCode, wCurrCode, wPlayType, wSortKey, wIsLocalCapital
				--order by wAgentCodeIn, wCompNo	

			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @cuAgentCodeIn, @cuXML, @sKeyNo, @sIsLocalCapital
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				if @sCurrIsLocalCapital=''
				begin
					set @sCurrIsLocalCapital= @sIsLocalCapital
				end
				-- Force to close
				else if @sCurrIsLocalCapital<>@sIsLocalCapital and isnull(@sNewRollTranNo,'')<>''
				begin
					set @sCurrIsLocalCapital=@sIsLocalCapital				
					update e 
						set e.wStatus='C',
							e.wOutDateTime=SYSDATETIME()
					from 
						dbo.eRollTran e
					where						
						e.wTranNo=@sNewRollTranNo
				end

				set @sRollDtlRtnCode=NULL
				set @sRollDtlErrMsg=NULL		
				set @sRollDtlXML=convert(xml, @cuXML)
            --    PRINT 'abc' + @cuXML;
			/*	
				set @sLogLastTagTime=@sLogCurTagTime
				set @sLogCurTagTime =getdate()
				set @sLogDurationTime =datediff(second, @sLogLastTagTime, @sLogCurTagTime)
				set @sLogInfo=@sLogProcessKey+' looping in  spa.eRollTranRecordInsertXML ' +  cast(@sLogDurationTime as varchar) + @cuXML
				exec spa.WriteErrorLog @sCompNoMain, @pCompNo,'spqGetSettleInstantInfo', @sLogInfo, @sLogRtnCode output, @sLogErrMsg output 
				*/
				--insert into @sTmpTable (RowID)				
				exec spa.eRollTranRecordInsertXML '', @sRollDtlRtnCode output, @sRollDtlErrMsg output, 'N',  @sCompNoMain, @sRollDtlXML 
				if @sRollDtlErrMsg<>'OK' begin 
					--ROLLBACK TRAN
					set @sRtnStatus=@sRollDtlErrMsg + ', Fail in Insert eRollTranDtl:' + @sRollDtlErrMsg + CHAR(10) + CHAR(13) + @cuXML
					raiserror (@sRtnStatus, 11, 1)
					--goto ErrorHandle 
				end
				
				set @sTmpKey = '[[['+cast(@sKeyNo as varchar)+']]]'

				-- Get the New RowID
				;with cteTran as (
					Select 
						RowID, wTranNo, wRemark
					from 
						dbo.eRollTranDtl with (nolock)
					where 
						wAgentCodeIn=@cuAgentCodeIn 
						and	wSettleInstantTranNo=@sSettleTranNo	
				)
				Select 
					@sNewRollRowID=RowID,
					@sNewRollTranNo=wTranNo
				from 
					cteTran
				where wRemark like '%'+ @sTmpKey +'%'					   

				-- Update back to Org of Remark
				update e 
					set e.wRemark =replace(e.wRemark, @sTmpKey, '')						
				from 
					dbo.eRollTranDtl e
				where
					e.RowID=@sNewRollRowID	
					and e.wAgentCodeIn=@cuAgentCodeIn
					and	e.wSettleInstantTranNo=@sSettleTranNo				
					  			
				
				FETCH NEXT FROM cuTran INTO @cuAgentCodeIn, @cuXML, @sKeyNo, @sIsLocalCapital
			END
			CLOSE cuTran
			DEALLOCATE cuTran		




		--
		/* --test
		select * from eRollTranDtl where wSettleInstantTranNo like @sSettleTranNo+'%'
		select * from eChipTran where wSettleInstantTranNo like @sSettleTranNo+'%'
		select * from eSettleTranInstant where wSettleTranNo= @sSettleTranNo
		select * from eSettleTranInstantDtl where wSettleTranNo= @sSettleTranNo
		select * from eSettleTranInstantDtlSum where wSettleTranNo= @sSettleTranNo
		*/
		--------------------------------------
		--IF XACT_STATE() = 1 
		IF @sBeginTranCount = 0 AND @@trancount > 0  
		begin
			COMMIT TRANSACTION InstantTran		
			/*
			Select 'Rolling',  * from #sRollTranDtl 
				order by wCompNo, wCardCode, wCurrCode, wChipCode, wPlayType, wIsLocalCapital

			Select 'MthEndLst', *  from #sMthEndLst
			Select * from dbo.eSettleTranInstant where wSettleTranNo=@sSettleTranNo 
			Select * from dbo.eSettleTranInstantDtl where wSettleTranNo=@sSettleTranNo 
			Select * from dbo.eSettleTranInstantDtlSum where wSettleTranNo=@sSettleTranNo 
			Select 'eRollTran', h.* from dbo.eRollTranDtl d inner join dbo.eRollTran h on h.wTranNo=d.wTranNo where d.wSettleInstantTranNo=@sSettleTranNo 
			Select 'eRollTranDtl', * from dbo.eRollTranDtl where wSettleInstantTranNo=@sSettleTranNo 			
			Select 'eBFTran', * from dbo.eBFTran where wSettleInstantTranNo=@sSettleTranNo 
			Select 'eBFTranSettle', * from dbo.eBFTranSettle where wSettleInstantTranNo=@sSettleTranNo 
			Select 'eExpTran', * from dbo.eExpTran where wSettleInstantTranNo=@sSettleTranNo 
			Select 'eChipTran', * from dbo.eChipTran where wSettleInstantTranNo in (@sSettleTranNo, @sSettleTranNo+'B',  @sSettleTranNo+'S')
			Select 'eChipTran', * from dbo.eChipTran where wAgentCodeIn=@sInstCardCodeIn and wUpdDt>='2016-08-12 15:00:00'
				
			ROLLBACK TRANSACTION InstantTran
			set @sRtnStatus='Testing Rollback'
			goto ErrorHandle
			*/
			
		end
		else
			raiserror ('Unexpected Error', 11,1)
		-----------------------------------------------------------

	END TRY
		BEGIN CATCH
			if @@TRANCOUNT - @sBeginTranCount >0 ROLLBACK TRAN InstantTran
			set @sRtnStatus=@sRtnStatus+ 'Unexpected Error:' + cast(ERROR_NUMBER() as nvarchar) +'=>'+ ERROR_MESSAGE() 
		
			declare     	
			@vLogInfo 			nvarchar(max),
    		@vApiRtnCode		INT,
			@vApiLogRtnErrMsg	NVARCHAR(MAX)        
			set @vLogInfo = @sRtnStatus+ ','+ cast(ERROR_NUMBER() as nvarchar) +':'+ ERROR_MESSAGE() + ', eRollTranXML:'+isnull(@cuXML ,'')
			
			exec spa.WriteErrorLog @sCompNoMain, @pCompNo, N'spqGetSettleInstantInfo', @vLogInfo, @vApiRtnCode output, @vApiLogRtnErrMsg output		
			goto ErrorHandle 
		END CATCH
		--------------------------------------------------------------------
		-- Add Log when update
		DECLARE @sOldAgentRid	BIGINT,
				@sContentNew	NVARCHAR(1000),
				@sUpdDt			DATETIME2(7)
		SET @sContentNew = 'pCompNo:' + fns.ToString(@pCompNo) + ','  + 	
							    'pDate:' + fns.ToString(@pDate)  + ',' +							
								'pShift:' + fns.ToString(@pShift)  + ',' +
								'pYearMth:' + fns.ToString(@pYearMth)  + ',' +
								'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn)  + ',' +
								'pLineGrp:' + fns.ToString(@pLineGrp) + ','  + 
								'pCompLst:' + fns.ToString(@pCompLst) + ','  + 
								'pCommRateLst:' + fns.ToString(@pCommRateLst) + ','  + 								
								'pShowType: ' + fns.ToString(@pShowType) + ',' + 
								'pCreateRec:' + fns.ToString(@pCreateRec)+ ',' +
								'pMode:' +fns.ToString (@pMode)+ ','+
								'pSettleTranNo:' +fns.ToString (@pSettleTranNo) +','+
								'pUpdBy:' + fns.ToString(@pUpdBy)+','+
								'pSettleTranNo:' +fns.ToString (@pSettleTranNo) +','+
								'pDeductExpOpt:' +fns.ToString (@pDeductExpOpt) +','+
								'pInstantCardCodeIn:' +fns.ToString(@pInstantCardCodeIn) +',' +
								'pInstantCardCodeInBPlay:' +fns.ToString(@pInstantCardCodeInBPlay)
		SET @sUpdDt = GETDATE()
		IF (@pAgentCodeIn != '') 
		BEGIN
			SELECT @sOldAgentRid = RowId FROM dbo.mAgent with (nolock) WHERE wAgentCodeIn=@pAgentCodeIn
		END
		--
		EXEC spa.WriteTableLog 10, N'1000000001', @pAgentCodeIn, @sOldAgentRid, N'spqGetSettleInstantInfo', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
									   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
		-----------------------------------------------------------------------------------										
ErrorHandle:	
        if @@error<>0		 
			set @sRtnStatus=@sRtnStatus +', error no:'+cast(@@error as varchar)
		else if isnull(@sRtnStatus,'')='' 
			set @sRtnStatus='OK'

	


		insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName, 
						wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink, 
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, 
						wMI_Roll, wMI_Comm, wMI_Drink,
						wBFDrink, 
						wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
						wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
						wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn,	wInstCardCode,						
						wInstCardCName, wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
						wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, 
						wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wMinRolling, wLastCompShiftYearMth, 
						wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wLocationGrp, wSortSeq, wCommissionHKD, wCommissionCutoffHKD, 
						wInstantCardCodeInBPlay)
		Select  0 as wCompNoMain, @pYearMth as wYearMth,	0 as wConfirm, '' as wCompCName, '' as wAgentCode, '' as wAgentCName, '' as wDnAgentCode, '' as wDnAgentCName, 
				0 as wCompNo, @pAgentCodeIn as wAgentCodeIn, '' as wDnAgentCodeIn, '' as wCurrCode, 0 as w_TotalRoll, 0 as wC_Roll, 0 as wC_Comm, 0 as wC_Drink,
				0 as wS_Roll, 0 as wS_Comm, 0 as wS_Drink, 	0 as wI_Roll, 0 as wI_Comm, 0 as wI_Drink, 0 as wCI_Roll, 0 as wCI_Comm, 0 as wCI_Drink, 
				0 as wMI_Roll, 0 as wMI_Comm, 0 as wMI_Drink,
				0 as wBFDrink, 
				0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as wPenalty, 0 as wBFPenalty, 0 as wCurTotComm, 0 as	wCurTotDrink, 0 as wCurTotExp, 0 as	wCurTotExp_Card,
				0 as wCurTotDrinkRemain_Share, 0 as	wCurTotDrinkRemain_NonShare, 0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 as	wDrinkPeriod, 
				0 as wExpRemain, 0 as wCommission, 0 as	wCommissionCutoff, '' as wTranType,	0 as wCommRate, 0 as wDrinkRate, @sInstCardCodeIn as wInstCardCodeIn, '' as wInstCardCode,
				'' as wInstCardCName, '' as wExpCard1CodeIn, '' as wExpCard1Code, '' as wExpCard1CName,	'' as wExpCard2CodeIn, '' as wExpCard2Code,	'' as wExpCard2CName,
				'' as wBFExpCardCodeIn,	'' as wBFExpCardCode,'' as wBFExpCardCName,	convert(NVARCHAR(100), @sRtnStatus) as wRtnStatus, isnull(@sSettleTranNo,'')  as wRtnSettleTran,
				0  as wDrinkGrp, 0 as wSettleLevel,	null as wCurDateTime, @sDeductExpOpt as wDeductExpOpt, @sMinRolling as wMinRolling,	@sLastCompShiftYearMth as wLastCompShiftYearMth, 
				@pGlobalPointFxRate, 0 as wGlobalPoint_InHKD, 0 as wGlobalPoint_InForeignCurr, @pLocationGrp, 0 as wSortSeq, 0 as wCommissionHKD, 0 as wCommissionCutoffHKD, 
				'' as wInstantCardCodeInBPlay
		goto ResultHandle
		--return 
	END
	ELSE IF @pMode ='V' 
	BEGIN

		/*
		Select @sCheckAmt =sum(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission-wExpRemain AS bigint)),2) as int) < 50 
					THEN wCommission-wExpRemain - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission-wExpRemain AS bigint)),2) as int)
					ELSE wCommission-wExpRemain - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommission-wExpRemain AS bigint)),2) as int) +50
				 END)
			From #sMthEndLst e  
			Where wCommission-wExpRemain >0 and wTranType ='H'
	    */
		Select @sCheckAmt =sum(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(isnull(wCurTotComm,0)-wExpRemain AS bigint)),2) as int) < 50 
					THEN isnull(wCurTotComm,0)-wExpRemain - CAST(RIGHT(CONVERT(nvarchar(20), CAST(isnull(wCurTotComm,0)-wExpRemain AS bigint)),2) as int)
					ELSE isnull(wCurTotComm,0)-wExpRemain - CAST(RIGHT(CONVERT(nvarchar(20), CAST(isnull(wCurTotComm,0)-wExpRemain AS bigint)),2) as int) +50
				 END)
			From #sMthEndLst e  
			Where wTranType ='H'

		if (isnull(@sCheckAmt,0)<=0)
		begin
			set @sRtnStatus ='NO COMMISSION'
			set @sSettleTranNo =''			
		end		

		
			

		IF @sRtnStatus<>'' and @sRtnStatus <>'OK'
		BEGIN
			insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName, 
					wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink, 
					wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, 
					wMI_Roll, wMI_Comm, wMI_Drink,
					wBFDrink, 
					wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
					wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
					wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn,	wInstCardCode,						
					wInstCardCName, wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
					wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, 
					wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wMinRolling, wLastCompShiftYearMth, 
					wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wLocationGrp, wSortSeq, wCommissionHKD, wCommissionCutoffHKD,
					wInstantCardCodeInBPlay)
			Select  0 as wCompNoMain, '' as wYearMth,	0 as wConfirm, '' as wCompCName, '' as wAgentCode, '' as wAgentCName, '' as wDnAgentCode, '' as wDnAgentCName, 
					0 as wCompNo, @pAgentCodeIn as wAgentCodeIn, '' as wDnAgentCodeIn, '' as wCurrCode, 0 as w_TotalRoll, 0 as wC_Roll, 0 as wC_Comm, 0 as wC_Drink,
					0 as wS_Roll, 0 as wS_Comm, 0 as wS_Drink, 	0 as wI_Roll, 0 as wI_Comm, 0 as wI_Drink, 0 as wCI_Roll, 0 as wCI_Comm, 0 as wCI_Drink, 
					0 as wMI_Roll, 0 as wMI_Comm, 0 as wMI_Drink,
					0 as wBFDrink, 
					0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as wPenalty, 0 as wBFPenalty, 0 as wCurTotComm, 0 as	wCurTotDrink, 0 as wCurTotExp, 0 as	wCurTotExp_Card,
					0 as wCurTotDrinkRemain_Share, 0 as	wCurTotDrinkRemain_NonShare, 0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 as	wDrinkPeriod, 
					0 as wExpRemain, 0 as wCommission, 0 as	wCommissionCutoff, '' as wTranType,	0 as wCommRate, 0 as wDrinkRate, ''  as wInstCardCodeIn, '' as wInstCardCode,						
					'' as wInstCardCName, '' as wExpCard1CodeIn, '' as wExpCard1Code, '' as wExpCard1CName,	'' as wExpCard2CodeIn, '' as wExpCard2Code,	'' as wExpCard2CName,
					'' as wBFExpCardCodeIn,	'' as wBFExpCardCode,'' as wBFExpCardCName,	@sRtnStatus as wRtnStatus, isnull(@sSettleTranNo,'')  as wRtnSettleTran,
					0  as wDrinkGrp, 0 as wSettleLevel,	null as wCurDateTime, @sDeductExpOpt as wDeductExpOpt, @sMinRolling as wMinRolling,	@sLastCompShiftYearMth as wLastCompShiftYearMth, 
					@pGlobalPointFxRate, 0 as wGlobalPoint_InHKD, 0 as wGlobalPoint_InForeignCurr, @pLocationGrp, 0 as wSortSeq, 0 as wCommissionHKD, 0 as wCommissionCutoffHKD,
					'' as wInstantCardCodeInBPlay
			goto ResultHandle			
		END
	END

	----------------------------------------------------------------------------------
	-- Return List by Type 
	---------------------------------------------------------------------------------------
	 if @pShowType='D' 
	 begin

		-----------------------------------
		---- use to display the penalty when popup the Instant Paid box at 查數易
		declare @sTmpBFPenalty NUMERIC(18,4)
		set @sTmpBFPenalty=0
		if @pMode ='' and @pCreateRec ='N'
		begin			
			Select @sTmpBFPenalty=isnull(sum(e.wInAmt - e.wTotSettleAmt),0)
				from dbo.eIOUPenalty e
					inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth)) 
					And wItemType ='' And wActionType ='' And e.wStatus = 'O'
					And wDisable_Permanent != 1 And wDisable_Current != 1
					And  e.wAgentCodeIn=@pAgentCodeIn

			set @sTmpBFPenalty=isnull(@sTmpBFPenalty,0)
		end
		-----------------------------------
		if @pMode ='' and @pCreateRec ='N'    -- Skip that no Rolling  
		begin
			delete from #sLocCompList where wCompNo not in (Select wCompNo from #sMthEndLst where wTranType='H' and (wC_Roll+wS_Roll+wI_Roll+wCI_Roll+wMI_Roll)>0 group by wCompNo)
		end
--select * from #sCompList
--select * from #sMthEndLst;

		--
		-- Show B/F Expense, Expense, Expense Remain to First CompNo 
		-------------------------------------------------------------------
			Select Top 1 @sFirstCompNo_Share=e.wCompNo from #sLocCompList c			
			inner Join #sMthEndLst e on c.wCompNo = e.wCompNo
			where c.wDrinkGrp =0 and (e.wC_Roll<>0 or e.wMI_Roll<>0) and e.wTranType ='H'
			order by wSortSeq  
			
			set @sFirstCompNo_Share=isnull(@sFirstCompNo_Share,0)

			if isnull(@sFirstCompNo_Share,0)=0 begin			
				Select Top 1 @sFirstCompNo_Share=e.wCompNo from #sLocCompList c			
					inner Join #sMthEndLst e on c.wCompNo = e.wCompNo
					where c.wDrinkGrp =0 and e.wC_Roll=0 and e.wMI_Roll=0 and (e.wCurTotExp <>0 or e.wCurTotExp_Card <>0) and e.wTranType='H'
					order by wSortSeq 				
			end	

			set @sFirstCompNo_Share=isnull(@sFirstCompNo_Share,0)		

			if isnull(@sFirstCompNo_Share,0)>0 begin
				update e  
				set e.wBFDrink=d.wBFDrink,
					e.wCurTotExp =d.wCurTotExp,
					e.wCurTotExp_Card=d.wCurTotExp_Card,
					e.wDrinkRemain=d.wDrinkRemain,
					e.wExpRemain =d.wExpRemain
				from #sMthEndLst e
				left join (Select @sFirstCompNo_Share as wCompNo, sum(wBFDrink) as wBFDrink,
								sum(wCurTotExp) as wCurTotExp,
								sum(wCurTotExp_Card) as wCurTotExp_Card,
								sum(wDrinkRemain) as wDrinkRemain,
								sum(wExpRemain) as wExpRemain
								from #sMthEndLst s 
								left join #sLocCompList c on s.wCompNo=c.wCompNo
								where c.wDrinkGrp =0 and s.wTranType ='H')  d on e.wCompNo =d.wCompNo 
				where e.wCompNo =@sFirstCompNo_Share and e.wTranType ='H'
			end

			set @sFirstCompNo_NonShare=0 
			Select Top 1 @sFirstCompNo_NonShare =e.wCompNo 
			from #sMthEndLst e 			
			left Join #sLocCompList c on c.wCompNo = e.wCompNo
			where c.wDrinkGrp =1 and (e.wC_Roll<>0 or e.wMI_Roll<>0) and e.wTranType ='H'
			order by wSortSeq  
			

			if isnull(@sFirstCompNo_NonShare,0)=0 begin			
				Select Top 1 @sFirstCompNo_NonShare =e.wCompNo from #sLocCompList c			
					inner Join #sMthEndLst e on c.wCompNo = e.wCompNo
					where c.wDrinkGrp =1 and e.wC_Roll=0 and e.wMI_Roll=0 and (e.wCurTotExp <>0 or e.wCurTotExp_Card <>0) and e.wTranType ='H'
					order by wSortSeq			
			end		
			set @sFirstCompNo_NonShare=isnull(@sFirstCompNo_NonShare,0)

			if isnull(@sFirstCompNo_NonShare,0)>0 begin
				update e  
				set e.wBFDrink=d.wBFDrink,
					e.wCurTotExp =d.wCurTotExp,
					e.wCurTotExp_Card=d.wCurTotExp_Card,
					e.wDrinkRemain =d.wDrinkRemain,
					e.wExpRemain =d.wExpRemain
				from #sMthEndLst e
				left join (Select @sFirstCompNo_NonShare as wCompNo, sum(wBFDrink) as wBFDrink,
								sum(wCurTotExp) as wCurTotExp,
								sum(wCurTotExp_Card) as wCurTotExp_Card,
								sum(wDrinkRemain) as wDrinkRemain,
								sum(wExpRemain) as wExpRemain
								from #sMthEndLst s
								left join #sLocCompList c on s.wCompNo=c.wCompNo
								where c.wDrinkGrp =1 and s.wTranType ='H') d on e.wCompNo =d.wCompNo 
				where e.wCompNo =@sFirstCompNo_NonShare and e.wTranType ='H'
			end

			
			update #sMthEndLst
			set wBFDrink=0,
				wCurTotExp =0,
				wCurTotExp_Card=0,
				wDrinkRemain=0,
				wExpRemain =0
			where wCompNo Not in (isnull(@sFirstCompNo_Share,0),isnull(@sFirstCompNo_NonShare,0))
				and wTranType ='H'
			
		
		---------------------------------------------------------------------------------
		set @sRollByCurrLst=''
			;with cteCurrLst as (
				/*
				Select (wCurrCode+': '+  dbo.FormatNumber(sum(wC_Roll)/10000, 2,1))  +N'萬' as wItems
				from  #sMthEndLst 
				where wTranType='D' group by wCurrCode 
				*/
				Select 
					(wCurrCode+': '+  dbo.FormatNumber(sum(wC_Roll)/10000, 2,1))  +N'萬(現金)' as wItems					
				from  #sMthEndLst 
				where wTranType='D' 					
					and wC_Roll<>0
				group by 
					wCurrCode 
				union
				Select 
					(wCurrCode+': '+  dbo.FormatNumber(sum(wMI_Roll)/10000, 2,1))  +N'萬(月息)' as wItems					
				from  #sMthEndLst
				where wTranType='D' 					
					and wMI_Roll<>0
				group by 
					wCurrCode 
			)
		Select @sRollByCurrLst =COALESCE(@sRollByCurrLst+ char(13), '')+wItems from cteCurrLst
		

		set @sCommByCurrLst=''
			;with cteCurrLst as (
				Select (wCurrCode+': '+  dbo.FormatNumber(wCommCutOff,0,0)) as wItems
				from  #sCommListDtlSum 
				where wTranType='H' 				
			)
		Select @sCommByCurrLst =COALESCE(@sCommByCurrLst+ char(13), '')+wItems from cteCurrLst
		set @sCommByCurrLst=(case when left(@sCommByCurrLst,1)=char(13) then right(@sCommByCurrLst, len(@sCommByCurrLst)-1) else @sCommByCurrLst end)
		
		Update #sInstantResult
				set wCommDtl_Display =@sCommByCurrLst

		--if @pLocationGrp='philip02'
		if (@sLocationGrpSet like '%'+@pLocationGrp+'%')
		begin
			delete from #sCommRateInstantList		
		end

		if (isnull(@pMode,'')='' and  @pShowType='D')			-- 初次Load 數時, 要顯示個埸Detail, e.g. Currency (要 group by wCompNo, wCurr)
		begin
			if	isnull((Select sum(wRolling) from #sRollList where wShowType in ('B', 'BX')),0)=0  -- Check 有冇B 數
			begin
				set @pInstantCardCodeInBPlay=''
			end

			;with cteMthEnd as (
			   Select 
				 wCompNo, wAgentCodeIn, wAgentCodeIn as wDnAgentCodeIn, wCurrCode, 
				 sum(wC_Roll) as wC_Roll, 
				 sum(wS_Roll) as wS_Roll,
				 sum(wI_Roll) as wI_Roll,
				 sum(wCI_Roll) as wCI_Roll,
				 sum(wMI_Roll) as wMI_Roll,
				 0 as wC_Comm, 
				 0 as wC_Drink,
				 0 as wS_Comm, 
				 0 as wS_Drink, 
				 0 as wI_Comm, 
				 0 as wI_Drink , 
				 0 as wCI_Comm,	
				 0 as wCI_Drink, 
				 0 as wMI_Comm, 
				 0 as wMI_Drink,
				 0 as wBFDrink, 
				 0 as wBFExp , 
				 0 as wBFExpDeduct, 
				 0 as wPenaltyDeduct,	
				 0 as wPenalty,
				 0 as wBFPenalty,
				 0 as wCurTotComm , 
				 0 as wCurTotDrink , 0 as wCurTotExp,  0 as  wCurTotExp_Card, 
				 0 as wCurTotDrinkRemain_Share, 0 as wCurTotDrinkRemain_NonShare, 0 as wDrinkRemain, 
				 0 as wDrinkToNextMonth , 0 as wDrinkToCash,  0 as wDrinkPeriod, 
				 0 as wExpRemain ,  0 as wCommission, 
				 0 as wCommissionCutoff, 
				'D' as wTranType, 
			 	'' as wTableType, '' as wCurrCodeLocal,
				0 as wGlobalPoint_InHKD, 0 as wGlobalPoint_InForeignCurr, 
				0 as wFxRateCurrToHKD, 0 as wFxRateDivideCurrToHKD,
				0 as wSortSeq, 
				0 as wCommissionHKD,
				0 as wCommissionCutoffHKD,			
				'' as wBonusType			
				from #sMthEndLst 
				where wTranType ='D'
				group by wCompNo, wAgentCodeIn, wCurrCode
			)			
			insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,
						wDnAgentCode, wDnAgentCName, wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, 
						w_TotalRoll, 
						wC_Roll, wC_Comm, wC_Drink, 
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, 
						wMI_Roll, wMI_Comm, wMI_Drink, 
						wBFDrink, 
						wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, 
						wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
						wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
						wExpRemain, wCommission, 
						wCommissionCutoff, wTranType, wCommRate, wDrinkRate, 
						wInstCardCodeIn, wInstCardCode,	wInstCardCName, 
						wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, 
						wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
						wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, 
						wRtnStatus, wRtnSettleTran, 
						wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wMinRolling, 
						wLastCompShiftYearMth, 
						wTableType, wCurrCodeLocal,
						wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wLocationGrp, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wSortSeq, wCommissionHKD, wCommissionCutoffHKD, wFxRateCurrToHKD, wFxRateDivideCurrToHKD,
						wC_Roll_A_Play, wC_Roll_B_Play,wC_Roll_BX_Play, wC_Roll_B_BX_Play,
						wMI_Roll_A_Play, wMI_Roll_B_Play,wMI_Roll_BX_Play, wMI_Roll_B_BX_Play, 
						wRollDtl_Display, wCommDtl_Display, wInstantCardCodeInBPlay)					
			Select  @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, 0 as wConfirm, c.wCName as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
			 	m1.wAgentCode as wDnAgentCode, m1.wCName as wDnAgentCName, e.wCompNo, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, 
				(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll) as w_TotalRoll,
				e.wC_Roll, e.wC_Comm , e.wC_Drink ,
				e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , e.wCI_Roll , e.wCI_Comm ,	e.wCI_Drink , 
				e.wMI_Roll, e.wMI_Comm , e.wMI_Drink ,
				e.wBFDrink , 
				e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , (e.wBFPenalty+@sTmpBFPenalty) as wBFPenalty,
				e.wCurTotComm , e.wCurTotDrink , e.wCurTotExp, e.wCurTotExp_Card, 
				e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, e.wDrinkRemain, e.wDrinkToNextMonth , e.wDrinkToCash, e.wDrinkPeriod, 
				e.wExpRemain , e.wCommission , 
				--(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int) < 50 
				--	THEN e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int)
				--	ELSE e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int) +50 END) as wCommissionCutoff, 
				0 as wCommissionCutoff,
				'H' as wTranType, i.wCommRate as wCommRate, i.wDrinkRate as wDrinkRate,
				isnull(@sInstCard,'') as wInstCardCodeIn, isnull(@sInstCardCode,'') as wInstCardCode, isnull(@sInstCardCName,'') as wInstCardCName,
				isnull(@sExpCard1,'') as wExpCard1CodeIn, isnull(@sExpCard1Code,'')	as wExpCard1Code, isnull(@sExpCard1CName,'') as wExpCard1CName,				
				isnull(@sExpCard2,'') as wExpCard2CodeIn, isnull(@sExpCard2Code,'')	as wExpCard2Code, isnull(@sExpCard2CName,'') as wExpCard2CName,				
				isnull(@sBFExpCard,'') as wBFExpCardCodeIn,	isnull(@sBFExpCardCode,'') as wBFExpCardCode, isnull(@sBFExpCardCName,'') as wBFExpCardCName,	
				isnull(s.wStatus,'OK')   as wRtnStatus, cast(@sProcessType as nvarchar(100)) as wRtnSettleTran,
				0  as wDrinkGrp, 0  as wSettleLevel, @sCurDateTime as wCurDateTime, @sDeductExpOpt as wDeductExpOpt, @sMinRolling as wMinRolling,
				@sLastCompShiftYearMth as wLastCompShiftYearMth, 
				e.wTableType, e.wCurrCodeLocal,
				@pGlobalPointFxRate, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr, @pLocationGrp, 
				isnull(e.wFxRateCurrToHKD,0) as wFxRateCurrToHKD, isnull(e.wFxRateDivideCurrToHKD,0) as wFxRateDivideCurrToHKD,
				0 as wSortSeq, 
				e.wCommissionHKD,
				--(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) as int) < 50 
				--	THEN e.wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) as int)
				--	ELSE e.wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) as int) +50 END) as wCommissionCutoffHKD,
				0 as wCommissionCutoffHKD,
				e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD,
				r.wC_Roll_A_Play , r.wC_Roll_B_Play, r.wC_Roll_BX_Play, r.wC_Roll_B_BX_Play , 
				r.wMI_Roll_A_Play , r.wMI_Roll_B_Play, r.wMI_Roll_BX_Play, r.wMI_Roll_B_BX_Play , 
				isnull(@sRollByCurrLst,''), isnull(@sCommByCurrLst,''), @pInstantCardCodeInBPlay
			from #sLocCompList c
			Left Join cteMthEnd e on c.wCompNo = e.wCompNo
			Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
			Left Join mAgent m1 with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
			Left Join #sCommRateInstantList i on i.wCompNo=c.wCompNo
			Left Join #sRollStatusList s on s.wCompNo =e.wCompNo and s.wAgentCodeIn=e.wAgentCodeIn
			Left join (Select wCompNo, wAgentCodeIn, wCurr,
							 sum((case when wShowType='' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
							 sum((case when wShowType='B' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
							 sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
							 sum((case when wShowType in ('B','BX') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
							 sum((case when wShowType='' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
							 sum((case when wShowType='B' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
							 sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
							 sum((case when wShowType in ('B','BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play
						from 
							#sRollList 
						group by 
							wCompNo, wAgentCodeIn, wCurr) as  r on  r.wCompNo =e.wCompNo and r.wAgentCodeIn=e.wAgentCodeIn and r.wCurr=e.wCurrCode
			Where 
				c.wStatus ='A'  and e.wTranType ='D' and
				  ((e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll)<>0 or 
						(e.wCurTotExp + e.wCurTotExp_Card)<>0 or e.wExpRemain <>0 or
										@pCompLst='' )  	 --  and wDnAgentCodeIn =''			 		
			Order by 
				e.wTranType desc, e.wBonusType, e.wCompNo, e.wCurrCode, m.wSort1, m.wSort2, m.wSort3, m1.wSort1, m1.wSort2, m1.wSort3, c.wDrinkGrp, c.wSortSeq
			-- 
			set @sLocationGrpSet_Roll=''
			;with cteLocationGrp as(
				Select c.wCompNo, c.wLocationGrp
				from #sInstantResult e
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
			from #sInstantResult e 

		end
		else
		begin
			insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,
						wDnAgentCode, wDnAgentCName, wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, 
						w_TotalRoll, 
						wC_Roll, wC_Comm, wC_Drink, 
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, 
						wMI_Roll, wMI_Comm, wMI_Drink, 
						wBFDrink, 
						wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, 
						wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
						wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
						wExpRemain, wCommission, 
						wCommissionCutoff, wTranType, wCommRate, wDrinkRate, 
						wInstCardCodeIn, wInstCardCode,	wInstCardCName, 
						wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, 
						wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
						wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, 
						wRtnStatus, wRtnSettleTran, 
						wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wMinRolling, 
						wLastCompShiftYearMth, 
						wTableType, wCurrCodeLocal,
						wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wLocationGrp, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wSortSeq, wCommissionHKD, wCommissionCutoffHKD, wFxRateCurrToHKD, wFxRateDivideCurrToHKD,
						wC_Roll_A_Play, wC_Roll_B_Play,wC_Roll_BX_Play, wC_Roll_B_BX_Play, 
						wMI_Roll_A_Play, wMI_Roll_B_Play,wMI_Roll_BX_Play, wMI_Roll_B_BX_Play, 
						wRollDtl_Display, wCommDtl_Display, wInstantCardCodeInBPlay)
				Select  @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, 0 as wConfirm, c.wCName as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
			 		m1.wAgentCode as wDnAgentCode, m1.wCName as wDnAgentCName, e.wCompNo, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, 
					(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll) as w_TotalRoll,
					e.wC_Roll, e.wC_Comm , e.wC_Drink,
					e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , e.wCI_Roll , e.wCI_Comm ,	e.wCI_Drink ,
					e.wMI_Roll, e.wMI_Comm , e.wMI_Drink,
					e.wBFDrink , 
					e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , (e.wBFPenalty+@sTmpBFPenalty) as wBFPenalty,
					e.wCurTotComm , e.wCurTotDrink , e.wCurTotExp, e.wCurTotExp_Card, 
					e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, e.wDrinkRemain, e.wDrinkToNextMonth , e.wDrinkToCash, e.wDrinkPeriod, 
					e.wExpRemain , e.wCommission , 
					(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int) < 50 
						THEN e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int)
						ELSE e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) as int) +50 END) as wCommissionCutoff, 
					'H' as wTranType, i.wCommRate as wCommRate, i.wDrinkRate as wDrinkRate,
					isnull(@sInstCard,'') as wInstCardCodeIn, isnull(@sInstCardCode,'') as wInstCardCode, isnull(@sInstCardCName,'') as wInstCardCName,
					isnull(@sExpCard1,'') as wExpCard1CodeIn, isnull(@sExpCard1Code,'')	as wExpCard1Code, isnull(@sExpCard1CName,'') as wExpCard1CName,				
					isnull(@sExpCard2,'') as wExpCard2CodeIn, isnull(@sExpCard2Code,'')	as wExpCard2Code, isnull(@sExpCard2CName,'') as wExpCard2CName,				
					isnull(@sBFExpCard,'') as wBFExpCardCodeIn,	isnull(@sBFExpCardCode,'') as wBFExpCardCode, isnull(@sBFExpCardCName,'') as wBFExpCardCName,	
					isnull(s.wStatus,'OK')   as wRtnStatus, cast(@sProcessType as nvarchar(100)) as wRtnSettleTran,
					0  as wDrinkGrp, 0  as wSettleLevel, @sCurDateTime as wCurDateTime, @sDeductExpOpt as wDeductExpOpt, @sMinRolling as wMinRolling,
					@sLastCompShiftYearMth as wLastCompShiftYearMth, 
					e.wTableType, e.wCurrCodeLocal,
					@pGlobalPointFxRate, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr, @pLocationGrp, 
					isnull(e.wFxRateCurrToHKD,0) as wFxRateCurrToHKD, isnull(e.wFxRateDivideCurrToHKD,0) as wFxRateDivideCurrToHKD,
					0 as wSortSeq, 
					e.wCommissionHKD,
					(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) as int) < 50 
						THEN e.wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) as int)
						ELSE e.wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) as int) +50 END) as wCommissionCutoffHKD,
					e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD,
					r.wC_Roll_A_Play, r.wC_Roll_B_Play, r.wC_Roll_BX_Play, r.wC_Roll_B_BX_Play,
					r.wMI_Roll_A_Play, r.wMI_Roll_B_Play, r.wMI_Roll_BX_Play, r.wMI_Roll_B_BX_Play,
					isnull(@sRollByCurrLst,''), isnull(@sCommByCurrLst,''), @pInstantCardCodeInBPlay
				from #sLocCompList c
				Left Join #sMthEndLst e on c.wCompNo = e.wCompNo
				Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join mAgent m1 with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
				Left Join #sCommRateInstantList i on i.wCompNo=c.wCompNo
				Left Join #sRollStatusList s on s.wCompNo =e.wCompNo and s.wAgentCodeIn=e.wAgentCodeIn
				Left join (Select wCompNo, wAgentCodeIn,
								 sum((case when wShowType='' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
								 sum((case when wShowType='B' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
								 sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
								 sum((case when wShowType in ('B','BX')  and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
								 sum((case when wShowType='' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
								 sum((case when wShowType='B' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
								 sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
								 sum((case when wShowType in ('B','BX')  and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play
							from #sRollList group by wCompNo, wAgentCodeIn) as  r on  r.wCompNo =e.wCompNo and r.wAgentCodeIn=e.wAgentCodeIn
				Where c.wStatus ='A'  and wTranType ='H' and
					  ((e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll)<>0 or 
							(e.wCurTotExp + e.wCurTotExp_Card)<>0 or e.wExpRemain <>0 or
											@pCompLst='' )  	 --  and wDnAgentCodeIn =''			 		
				Order by e.wTranType desc, e.wBonusType, m.wSort1, m.wSort2, m.wSort3, m1.wSort1, m1.wSort2, m1.wSort3, c.wDrinkGrp, c.wSortSeq 
		end
		goto ResultHandle
	end
	else
	begin

		Select Top 1 @sMaxComm_CompNo=wCompNo from #sMthEndLst where wCommission>0 and wTranType='H' order by wCommission desc
		if  @sMaxComm_CompNo >0 begin
			
			 update #sMthEndLst set wCommission=wCommission+ isnull((Select sum(wCommission) from #sMthEndLst where wTranType ='H' and wCommission <0),0)
				 where wCompNo=  @sMaxComm_CompNo and wTranType ='H'

			 -- Reset to zero
			 update #sMthEndLst set wCommission=0 
				where wTranType ='H' and wCommission <0 and wCompNo !=@sMaxComm_CompNo
		end	


		--Update Header
		update #sMthEndLst set wCommissionCutoff =isnull((Select sum(wCommission) from #sMthEndLst where wTranType ='H'),0)
		from #sMthEndLst e 
		where e.wTranType='H' 
			and e.wRowId =(Select min(wRowId) from #sMthEndLst where wTranType ='H')

		-- Update Rolling Details By Currency
		set @sRollByCurrLst=''
			;with cteCurrLst as (
				/*
				Select (wCurrCode+': '+  dbo.FormatNumber(sum(wC_Roll)/10000, 2,1))  +N'萬' as wItems
				from  #sMthEndLst 
				where wTranType='D' group by wCurrCode 
				*/
				Select 
					(wCurrCode+': '+  dbo.FormatNumber(sum(wC_Roll)/10000, 2,1))  +N'萬(現金)' as wItems					
				from  #sMthEndLst 
				where wTranType='D' 					
					and wC_Roll<>0
				group 
					by wCurrCode 
				union
				Select 
					(wCurrCode+': '+  dbo.FormatNumber(sum(wMI_Roll)/10000, 2,1))  +N'萬(月息)' as wItems					
				from  #sMthEndLst
				where wTranType='D' 					
					and wMI_Roll<>0
				group by 
					wCurrCode 
			)
		Select @sRollByCurrLst =COALESCE(@sRollByCurrLst+ char(13), '')+wItems from cteCurrLst

		set @sCommByCurrLst=''
			;with cteCurrLst as (
				Select (wCurrCode+': '+  dbo.FormatNumber(wCommCutOff,0,0)) as wItems
				from  #sCommListDtlSum 
				where wTranType='H' 				
			)
		Select @sCommByCurrLst =COALESCE(@sCommByCurrLst+ char(13), '')+wItems from cteCurrLst
		set @sCommByCurrLst=(case when left(@sCommByCurrLst,1)=char(13) then right(@sCommByCurrLst, len(@sCommByCurrLst)-1) else @sCommByCurrLst end)
		
		
		insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,
					wDnAgentCode, wDnAgentCName, wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, 
					w_TotalRoll, 
					wC_Roll, wC_Comm, wC_Drink, 
					wS_Roll, wS_Comm, wS_Drink, 
					wI_Roll, wI_Comm, wI_Drink, 
					wCI_Roll, wCI_Comm, wCI_Drink,
					wMI_Roll, wMI_Comm, wMI_Drink, 
					wBFDrink, wBFExp, wBFExpDeduct, wPenaltyDeduct, 
					wPenalty, wBFPenalty, 
					wCurTotComm, wCurTotDrink, wCurTotExp, 
					wCurTotExp_Card, 
					wCurTotDrinkRemain_Share, 
					wCurTotDrinkRemain_NonShare, wDrinkRemain, 
					wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
					wExpRemain, wCommission, 
					wCommissionCutoff, 
					wTranType, wCommRate, wDrinkRate, 
					wInstCardCodeIn, wInstCardCode,	wInstCardCName, 
					wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, 
					wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
					wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, 
					wRtnStatus, wRtnSettleTran, 
					wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wMinRolling, 
					wLastCompShiftYearMth, 
					wTableType, wCurrCodeLocal,
					wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wLocationGrp, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
					wSortSeq, wCommissionHKD, wCommissionCutoffHKD, 
					wFxRateCurrToHKD, wFxRateDivideCurrToHKD,
					wC_Roll_A_Play, wC_Roll_B_Play,wC_Roll_BX_Play, wC_Roll_B_BX_Play,
					wMI_Roll_A_Play, wMI_Roll_B_Play,wMI_Roll_BX_Play, wMI_Roll_B_BX_Play, 
					wRollDtl_Display, wCommDtl_Display, wInstantCardCodeInBPlay)
		 Select @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, 0 as wConfirm, '' as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
				'' as wDnAgentCode, '' as wDnAgentCName, 0 as wCompNo, e.wAgentCodeIn, '' as wDnAgentCodeIn, max(e.wCurrCode) as wCurrCode, 
				sum(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll) as w_TotalRoll,
				sum(e.wC_Roll) as wC_Roll, sum(e.wC_Comm) as wC_Comm, sum(e.wC_Drink) as wC_Drink,
				0 as wS_Roll, 0 as wS_Comm, 0 as wS_Drink, 
				0 as wI_Roll, 0 as wI_Comm, 0 as wI_Drink, 
				0 as wCI_Roll, 0 as wCI_Comm, 0 as wCI_Drink,
				sum(e.wMI_Roll) as wMI_Roll, sum(e.wMI_Comm) as wMI_Comm, sum(e.wMI_Drink) as wMI_Drink,
				sum(e.wBFDrink) as wBFDrink, sum(e.wBFExp) as wBFExp, sum(e.wBFExpDeduct) as wBFExpDeduct, sum(e.wPenaltyDeduct) as wPenaltyDeduct,
				sum(e.wPenalty) as wPenalty, sum(e.wBFPenalty) as wBFPenalty,
				sum(e.wCurTotComm) as wCurTotComm,	sum(e.wCurTotDrink) as wCurTotDrink, sum(e.wCurTotExp) as wCurTotExp, 
				sum(isnull(e.wCurTotExp_Card, 0)) as wCurTotExp_Card, 
				sum(e.wCurTotDrinkRemain_Share) as wCurTotDrinkRemain_Share, 
				sum(e.wCurTotDrinkRemain_NonShare) as wCurTotDrinkRemain_NonShare, sum(e.wDrinkRemain) as wDrinkRemain, 
				sum(e.wDrinkToNextMonth) as wDrinkToNextMonth, sum(e.wDrinkToCash) as wDrinkToCash, 0 as wDrinkPeriod , 
				sum(e.wExpRemain) as wExpRemain, sum(e.wCommission) as wCommission, 
				sum((CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionCutoff AS bigint)),2) as int) < 50 
					THEN e.wCommissionCutoff - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionCutoff AS bigint)),2) as int)
					ELSE e.wCommissionCutoff - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionCutoff AS bigint)),2) as int) +50 END)) as wCommissionCutoff, 
				'H' as wTranType,  0 as wCommRate, 0 as wDrinkRate,
				isnull(@sInstCard,'') as wInstCardCodeIn, isnull(@sInstCardCode,'') as wInstCardCode, isnull(@sInstCardCName,'') as wInstCardCName,				
				isnull(@sExpCard1,'') as wExpCard1CodeIn, isnull(@sExpCard1Code,'')	as wExpCard1Code, isnull(@sExpCard1CName,'') as wExpCard1CName,				
				isnull(@sExpCard2,'') as wExpCard2CodeIn, isnull(@sExpCard2Code,'') as wExpCard2Code, isnull(@sExpCard2CName,'') as wExpCard2CName,				
				isnull(@sBFExpCard,'') as wBFExpCardCodeIn,	isnull(@sBFExpCardCode,'')	as wBFExpCardCode, isnull(@sBFExpCardCName,'') as wBFExpCardCName,				
				'OK' as wRtnStatus,	cast('' as nvarchar(100)) as wRtnSettleTran, 
				0 as wDrinkGrp, 0 as wSettleLevel, @sCurDateTime as wCurDateTime, @sDeductExpOpt as wDeductExpOpt, @sMinRolling as wMinRolling,
				@sLastCompShiftYearMth as wLastCompShiftYearMth, 
				max(e.wTableType), max(e.wCurrCodeLocal),
				@pGlobalPointFxRate, sum(e.wGlobalPoint_InHKD) as wGlobalPoint_InHKD, sum(e.wGlobalPoint_InForeignCurr) as wGlobalPoint_InForeignCurr, @pLocationGrp,
				max(wFxRateCurrToLocal), max(wFxRateDivideCurrToLocal),
				0 as wSortSeq, sum(e.wCommissionHKD) as wCommissionHKD, 
				sum((CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionCutoffHKD AS bigint)),2) as int) < 50 
					THEN e.wCommissionCutoffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionCutoffHKD AS bigint)),2) as int)
					ELSE e.wCommissionCutoffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionCutoffHKD AS bigint)),2) as int) +50 END)) as wCommissionCutoffHKD,
				max(e.wFxRateCurrToHKD), max(e.wFxRateDivideCurrToHKD),
				max(r.wC_Roll_A_Play) , max(r.wC_Roll_B_Play), max(r.wC_Roll_BX_Play), max(r.wC_Roll_B_BX_Play),
				max(r.wMI_Roll_A_Play) , max(r.wMI_Roll_B_Play), max(r.wMI_Roll_BX_Play), max(r.wMI_Roll_B_BX_Play), 
				@sRollByCurrLst, @sCommByCurrLst , @pInstantCardCodeInBPlay
			from #sLocCompList c
			Left Join #sMthEndLst e on c.wCompNo = e.wCompNo
			Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
			Left Join mAgent m1 with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn 
			Left join (Select wAgentCodeIn,
							 sum((case when wShowType='' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
							 sum((case when wShowType='B' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
							 sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
							 sum((case when wShowType in ('B','BX') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
							 sum((case when wShowType='' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
							 sum((case when wShowType='B' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
							 sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
							 sum((case when wShowType in ('B','BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play
						from #sRollList group by wAgentCodeIn) as  r on  r.wAgentCodeIn=e.wAgentCodeIn
			Where c.wStatus ='A' and e.wTranType='H'
			group by e.wAgentCodeIn, m.wAgentCode, m.wCName 

		
			goto ResultHandle
	end		

ResultHandle:
	/*
	Select * from #sRollList
	Select * from #sCommList 
	select * from #sBFDrinkList 
	Select * from #sCommListDtl 
	Select * from #sMthEndLst
	Select * from #sCommListDtlSum
	*/
	
	-- Return Final Records
	Select wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName, 
				wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, 
				wC_Roll, wC_Comm, wC_Drink, 
				wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, 
				wMI_Roll, wMI_Comm, wMI_Drink, 
				wBFDrink, 
				wBFExp, wBFExpDeduct, wPenaltyDeduct,	wPenalty, wBFPenalty,wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
				wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
				wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn,	wInstCardCode,						
				wInstCardCName, wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
				wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, wDrinkGrp,  wSettleLevel,
				wCurDateTime, wDeductExpOpt, wMinRolling, wLastCompShiftYearMth, 
				wTableType,	wCurrCodeLocal, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, 
				wGlobalPoint_InForeignCurr, wLocationGrp,				
				wCommissionHKD, wCommissionCutoffHKD,
				wFxRateCurrToHKD, wFxRateDivideCurrToHKD, '' AS wCustomerCName, null as wUpdDt, cast(1000000000 as bigint ) as wUpdBy, '' AS wIDNo,
				wC_Roll_A_Play, wC_Roll_B_Play, wC_Roll_BX_Play, wC_Roll_B_BX_Play, 
				wMI_Roll_A_Play, wMI_Roll_B_Play, wMI_Roll_BX_Play, wMI_Roll_B_BX_Play, 
				wRollDtl_Display, wCommDtl_Display, wLocationGrpLst, wInstantCardCodeInBPlay 
	From #sInstantResult 
	Order by wAgentCode, wDnAgentCode, wDrinkGrp, wSortSeq
	return 
		
	IF OBJECT_ID('tempdb..#sShareList') IS NOT NULL
		DROP TABLE #sShareList
	IF OBJECT_ID('tempdb..#sDrinkCompareList') IS NOT NULL
		DROP TABLE #sDrinkCompareList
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
	IF OBJECT_ID('tempdb..#sAllCompAgent') IS NOT NULL
		DROP TABLE #sAllCompAgent
	IF OBJECT_ID('tempdb..#sAgentUnShowList') IS NOT NULL
		DROP TABLE #sAgentUnShowList
	IF OBJECT_ID('tempdb..#sCardList') IS NOT NULL
		DROP TABLE #sCardList
	IF OBJECT_ID('tempdb..#sCommRateInstantList') IS NOT NULL
		DROP TABLE #sCommRateInstantList
	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sRollRatio') IS NOT NULL
		DROP TABLE #sRollRatio
	IF OBJECT_ID('tempdb..#sVoidRollDtl') IS NOT NULL
		DROP TABLE #sVoidRollDtl
	IF OBJECT_ID('tempdb..#sVoidRollDtlratio') IS NOT NULL
		DROP TABLE #sVoidRollDtlratio
	IF OBJECT_ID('tempdb..#sRollTranOpenStatusList') IS NOT NULL
		DROP TABLE #sRollTranOpenStatusList
	IF OBJECT_ID('tempdb..#sRollInstantCardOpenStatusList') IS NOT NULL
		DROP TABLE #sRollInstantCardOpenStatusList
	IF OBJECT_ID('tempdb..#sLastRollBal') IS NOT NULL
		DROP TABLE #sLastRollBal
	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
		DROP TABLE #sRollTranDtl
	IF OBJECT_ID('tempdb..#sinstcarddepositelst') IS NOT NULL
		DROP TABLE #sinstcarddepositelst
	IF OBJECT_ID('tempdb..#sCompList_instant') IS NOT NULL
		DROP TABLE #sCompList_instant
	IF OBJECT_ID('tempdb..#sCurrListtmp') IS NOT NULL
		DROP TABLE #sCurrListtmp
	IF OBJECT_ID('tempdb..#sParatmeters') IS NOT NULL
		DROP TABLE #sParatmeters
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sAgentSettleAtHKDList') IS NOT NULL
		DROP TABLE #sAgentSettleAtHKDList
	IF OBJECT_ID('tempdb..#sMthEndLst') IS NOT NULL
		DROP TABLE #sMthEndLst
	IF OBJECT_ID('tempdb..#sMthEndLst_Bonus') IS NOT NULL
		DROP TABLE #sMthEndLst_Bonus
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
	IF OBJECT_ID('tempdb..#sCommListDtlSum') IS NOT NULL
		DROP TABLE #sCommListDtlSum
	IF OBJECT_ID('tempdb..#sDepositeLst') IS NOT NULL 
		DROP TABLE #sDepositeLst
	IF OBJECT_ID('tempdb..#sBFExpSettleDtlSum') IS NOT NULL 
		DROP TABLE #sBFExpSettleDtlSum 
	IF OBJECT_ID('tempdb..#sCompCurrencyLst') IS NOT NULL 
		DROP TABLE #sCompCurrencyLst
	IF OBJECT_ID('tempdb..#sBPlaySettleTranRID') IS NOT NULL 
		DROP TABLE #sBPlaySettleTranRID
	IF OBJECT_ID('tempdb..#sBPlayTranSettle') IS NOT NULL 
		DROP TABLE #sBPlayTranSettle	
	IF OBJECT_ID('tempdb..#sBFDrinkListByLocation') IS NOT NULL 
		DROP TABLE #sBFDrinkListByLocation
		
END
SET ANSI_NULLS ON


GO
