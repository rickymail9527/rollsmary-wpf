SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSettleInstantV2]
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
		exec spa.SetSettleInstantV2 10,'2015-10-28T00:00:00', 2, '201510', '1600033118', '', '10','90',  'H', 'N','V','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstantV2 10,'2015-10-28T00:00:00', 2, '201410', '1600033118', '', '10','90',  'D', 'N','V','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstantV2 10,'2015-10-28T00:00:00', 2, '201510', '1000010180', '', '10','90',  'D', 'N','V','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','','','','','','90'

		-- Create Rec --------------------------------------------
		exec spa.SetSettleInstantV2 10,'2015/10/02', 1, '201510', '1000031235', '', '10','90',  'D', 'Y','','',1000000000, 3, '', '', 0, 'mac01',1,'','','','I','0'

		exec spa.SetSettleInstantV2 10,'02/06/2013', 1, '201302', '1000010601', '', '10,25','80, 80',  'D', 'Y','','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstantV2 10,'02/06/2013', 1, '201302', '1000015176', '', '10,25','80, 80',  'D', 'Y','','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstantV2 10,'02/06/2013', 1, '201302', '9000013335', '', '21','115',  'D', 'Y','','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'
		exec spa.SetSettleInstantV2 10,'05/26/2014', 1, '201305', '1000031636', '', '10','90',  'D', 'Y','','',1000000000,3, '', '', 0, 'mac01',1,'','','','I','0'

		-- using Custom Instant Card
		exec spa.SetSettleInstantV2 15,'02/04/2013', 1, '201302', '1000010237', '', '10,60','90,60',  'D', 'Y','','',1000000000,3, '1000032026', '', 0, 'mac01'

		-- Cancel/Void Transactions
		exec spa.SetSettleInstantV2 10,'2015-10-03', 1, '201510', '3000013387' ,'',  '',   '',  'D', 'N','X', '10_20151003_000755', 1000000000, 9, '', '', 0, 'mac01',0,'','','','I',''
		exec spa.SetSettleInstantV2 10,'2015-10-03', 3, '201510', '3000013387', '',  '',   '',  '',  '',   1000000000, 3, '', '',   0, 'mac01', 3, @pCurrLst,'','','I', '', @pCompCurrencyLst

		-- Void
		exec spa.SetSettleInstantV2 10,'2015-10-03', 3, '201510', '3000013387', '', 'H', 'N','X','10_20151003_000755',1000000000, 3, '', '',   0, 'mac01', 3, '','','','I', '', ''


		#1 分cage handle, 1st step, data分cage, call Transfer Centre update
		#2 spa.eRollTranRecordInsertXML Change to spa.SetRolling 

		--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
	@pCompNo int,							-- 唔會有 zero
 	@pDate datetime,
	@pShift varchar(1),
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),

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
	@pInstantCardCodeInBPlay varchar(14)='', -- Instant Card for B Play  AgentCodeIn
	@pCompCurrencyLst XML='', 				-- 指定場管, 可即出有關貨幣
	@pAuthBy BIGINT,							-- 授權人RID
	@pCageCodeIn VARCHAR(14),
	@pCounter VARCHAR(2)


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
						by SP spa.SynRecToOtherParties 'EXPENSE_INSTANT', Table eExpTran.RowID where wExpGroup<>'UO' and wSettleInstantTranNo=Related TranNo

		deduct flow:
		step 01 -> negative Card Expense Deduct positive card Expense
		step 02 -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
		Step 02.1 -> Use BF Drink - 去扣 >> 前欠消費(Normal BF Expense)
		step 03 -> BF Drink - Current Negative Drink
				-> BF Drink - normal expense
				--Step 03.1 -> 用BF 積分扣 當月消費
				--step 03.2 -> deduct Non-Share Expense by BF Share-Drink if nothing BF Non-Shrink
				-- [如永利積分不足以支付, 永利消費, 會用BF 共用積分扣減 不共用消費]
		step 04 ***** Now It will be set to Zero (不可使用當月食津)
					-> Current Drink - Current Negative Drink
					-> Current Drink - normal expense + Internal card expense
		step 05 -> Clear Remain Free Drink

		step 06 -> Internal card expense (use 1:1 deduct) but External Card Expense needs to compare and deduct card expense by 0.8 rate
					->	Remark: card expense = [BF Card Expense + Current Card Expense]

		step 07 -> Apply Deduct to Free Expense, BF Drink, Current Drink, Card expense base on deduct List at step 04
					-> 用 Free Card Expense + BFDRINK 去扣減 Card BF Expense
					-> 用 Free Card Expense + BFDRINK 去扣減 Card Expense

		step 08   -> Use Commission to deduct Remain Negative Drink> Remain Expense> BF Expense > Penalty
					-- Step 08.1
						-- Process Deduct Expense (Use Comm)
					-> Step 08.2
						-- Process Deduct BF Expense (Use Comm)  因直接用佣金扣減, 不理會(共用/不共用)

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

	declare @sCompNoMain int, @sDefaultMainCompNo int, @sCompCName nvarchar(30), @sCageCodeInMain VARCHAR(14)
	declare @sCompCurrCode varchar(3)
	declare @sAgentCode nvarchar(20), @sAgentCName nvarchar(30), @sEliteMember nvarchar(15), @sEliteDrinkPeriod numeric(18,4), @sUpLvlAgentCodeIn VARCHAR(14)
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
	declare @sFirstCompNo_Share int, @sFirstCompNo_NonShare INT
	declare @sFirstCageCodeIn_Share int, @sFirstCageCodeIn_NonShare int
	declare @sMaxComm_CompNo INT, @sMaxComm_CageCodeIn VARCHAR(14)
	declare @sSynRefRowID bigint, @sEnableSyncCRM varchar(1)
	declare @sFirstTran int, @sCurCompNo int, @sCurRollSettleRolling numeric(22,4)
	declare @sRollDtlSettleCompNo int, @sRollDtlSettleTranNo nvarchar(10), @sRollDtlSettleRolling numeric(22,4)
	declare @sRollDtlRtnCode int
	declare @sRollDtlErrMsg nvarchar(2000)
	DECLARE @sRollTranDtlRID BIGINT
	DECLARE @sRollTranRID BIGINT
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
	declare @sBPlayCardCName nvarchar(100)
	declare @sBPlayCardCustCodeIn varchar(14), @sBPlaySettleRidLst varchar(2000)
	declare @sRollByCurrLst nvarchar(1000), @sCommByCurrLst nvarchar(1000), @sCurrRateLst nvarchar(1000)
	declare @sLocationGrpSet varchar(100), @sIsMergeLocGrpMthEndChk varchar(5), @sLocationGrpSet_Roll varchar(100)
	declare @sTestMode varchar(1)
	declare @sRollXMLDateTime datetime2(7)
	declare @sCurLocationSet varchar(50)
	declare @sIsDeductExpByComm varchar(1)
	DECLARE @sPointPayAgentCodeIn VARCHAR(14), @sPointPayCardCName NVARCHAR(40)
	DECLARE @sEasyBetBPlayCodeIn VARCHAR(14), @sEasyBetCardCName NVARCHAR(40)
	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)
	DECLARE @sEasyBetCustCodeIn varchar(14)
	DECLARE @sLogXML XML, @sInsertLog VARCHAR(1) = 'Y'

	-- Check 有冇消費, 要用佣金扣
	set @sIsDeductExpByComm='N'

	--Carey For Zero Rolling
		DECLARE @sContext_info varbinary(128)
		SET @sContext_info = cast('SetSettleInstantV2' as varbinary(128))
		SET Context_info @sContext_info

	-- Get Location Grp List e.g. philip01, philip02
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
	    cast('AGENTNAME' as nvarchar(50)) as wAgentCName,
		cast('DNAGENTCODE' as nvarchar(20)) as wDnAgentCode,
		cast('DNAGENTNAME' as nvarchar(50)) as wDnAgentCName,
		cast(10 as int)			 as wCompNo,
		CAST('1000000001' AS VARCHAR(14)) AS wCageCodeIn,
		CAST(N'星際' AS NVARCHAR(30)) AS wCageCName,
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
		cast(''as nvarchar(max)) as wRtnStatus,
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
		cast('' as varchar(14)) as wInstantCardCodeInBPlay,
		cast('' as varchar(20)) as wRpt_ItemCode,
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_Share_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_Share_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_NonShare_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_NonShare_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Philip_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Philip_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Philip_PHP,
		cast(0  as NUMERIC(18,4)) as wRpt_Philip_TWD,
		cast(0  as NUMERIC(18,4)) as wRpt_Aust_AUD,
		cast(0  as NUMERIC(18,4)) as wRpt_Aust_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Aust_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Korea_KRW,
		cast(0  as NUMERIC(18,4)) as wRpt_Korea_CNY,
		cast('' as NVARCHAR(1000)) as wCurrRateLst_Display,
		cast(0  as NUMERIC(18,4)) as wRpt_Viet_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Viet_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Camb_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Camb_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Camb_USD
return
--*/
	---------------------------------------------------------------------------------------
	-- Trac Process: Check slow process during making Instant Setlement
	declare @sLogProcessKey nvarchar(128), @sLogStartTime datetime, @sLogLastTagTime datetime, @sLogCurTagTime datetime, @sLogDurationTime int,
			@sLogInfo nvarchar(max), @sLogRtnCode int, @sLogErrMsg nvarchar(2000),	@sLogFileInfo nvarchar(255),
			@sParameters nvarchar(max),
			@sMthEnd_ReadyPeriod nvarchar(6)
	DECLARE @sLogTraceTime NVARCHAR(MAX), @sLogTracePrevTime DATETIME2, @sLogTraceCurTime DATETIME2, @sLogTraceBeginTranTime DATETIME2, @sLogTraceDuration numeric(12,3)
	
	--print 'Step 0:' +cast (sysdatetime() as varchar)

	set @sLogProcessKey=cast(newid() as nvarchar(128))
	-- Last Ready Period of Month End (綜合)
	set @sMthEnd_ReadyPeriod = isnull((Select wValue from dbo.mSysTable where wItemCode='MTHEND_READYPERIOD'+(CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND wLocationGrp = 'ALL'), @pYearMth)	

	-- Check @pSettleType empty
	IF ISNULL(@pSettleType,'') = ''
	BEGIN
	SET @pSettleType = 'I'
	END

	--- Trace Process Time ------
	set @sLogStartTime =getdate()
		
	/* Trace Time */
	SET @sLogTraceCurTime = @sLogStartTime
	SET @sLogTraceTime = @sLogProcessKey + CHAR(13) + CHAR(10)
						 + ' Begin of SP : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + char(13) + char(10) -- trace time
	

	-- 新Log Table
	SELECT @sLogXML = (
		SELECT 
			@pCompNo AS wCompNo,
			@pCageCodeIn AS wCageCodeIn,
			'SetSettleInstantV2' AS wPage,
			CONVERT(DATE, @pDate) AS wDate,
			dbo.fnUTC8Now() AS wCurDateTime,
			CONVERT(VARCHAR(1), @pShift) AS wShift,
			@pYearMth AS wYearMth,
			@pAgentCodeIn AS wAgentCodeIn,
			@pLineGrp AS wLineGrp,
			@pSettleType AS wSettleType,
			'N' AS wHavePoint,
			@pShowType AS wShowType,
			@pCreateRec AS wCreateRec,
			@pMode AS wMode,
			@pSettleTranNo AS wSettleTranNo,
			@pUpdBy AS wUpdBy,
			@pDeductExpOpt AS wDeductExpOpt,
			@pInstantCardCodeIn AS wInstantCardCodeIn,
			@pLocationGrp AS wLocationGrp,
			@pGlobalPointFxRate AS wGlobalPointFxRate,
			@pCustomerRid AS wCustomerRid,
			ISNULL(@pRemark, '') AS wRemark,
			@pCounter AS wCounter,
			CAST(@pCurrLst AS NVARCHAR(MAX)) AS wCurrLst,
			CAST(@pCompCurrencyLst AS NVARCHAR(MAX)) AS wCommLst,
			'' AS wTransferCentreDataSet,
			'' AS wGuid	
	FOR XML RAW('Record'), ROOT('DataSet'));

	IF (@sInsertLog = 'Y') BEGIN
		EXEC spa.SetSettleInstantLog @pXML = @sLogXML, @pActionType = 'I', @pMainCompNo = 10, @pNonceToken = NULL, @pErrCode = 0, @pErrMsg = N''
	END
	---------------------------------------------------------------------------------------
	----
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END)
	SET @sCageCodeInMain = (SELECT MIN(mc.wCageCodeIn) FROM dbo.mCage mc WHERE mc.wCompNo = @sCompNoMain)
	SET @sCompCName =(Select wCName from dbo.mCompany where wCompNo=@sCompNoMain)
	set @sCompCurrCode= (Select wCurrCode from dbo.mCompany where wCompNo=@sCompNoMain)
	set @sRtnStatus=''
	set @sEnableSyncCRM='Y'		-- Sync with CRM (Expense Tran)
	set @sEnableIntCardOpt='Y'	-- 非內部咭才可做Transfer
	set @sBeginTranCount=@@TRANCOUNT

	-- Nick Set Default Cage & Counter
	IF (ISNULL(@pCageCodeIn, '') = '')
		SELECT @pCageCodeIn = MIN(mc.wCageCodeIn) FROM dbo.mCage mc WHERE mc.wCompNo = @pCompNo

	IF (ISNULL(@pCounter, '') = '')
		SET @pCounter = '1'


	set @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);	-- if oversea, Rolling and expense need not filter the yearMth

	------------------------------------------------------------------------------------------------
	Create table #sCardList
	(
		wType varchar(15),
		wAgentCodeIn varchar(14)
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

	-- Current Still Running Rolling List
	Create table #sRollTranOpenStatusList
	(
		wCompNo int,
		wCageCodeIn VARCHAR(14),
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
		wRollTypeCode varchar(10),
		wFxRateChip NUMERIC(12,6) default(1),
		wTelbSessionID varchar(14) NULL,
		wSettleCurrCode VARCHAR(3)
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
		wGuid	varchar(30) default(''),
		wFxRateChip numeric(12,6) default(1),
		wTelbSessionID varchar(14) NULL,
		wSettleCurrCode VARCHAR(3)
	)

	-- Instant Card Deposit List
	Create table #sInstCardDepositeLst
	(
		wCompNo int,
		wCageCodeIn VARCHAR(14),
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
		wCageCodeIn VARCHAR(14),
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
		wLocationGrp varchar(15),
		wLocationSet varchar(50)
	);

	Create table #sAgentSettleAtHKDList
    (
        wAgentCodeIn varchar(14),
		wSettleCurrCode varchar(3)
    );

	Create table #sCompCurrencyLst
    (
		wCompNo int,
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurrCode VARCHAR(3),
		wShowType_Display VARCHAR(10),
		wCommRate  numeric(12,6) default 0,
		wCommRate_MI numeric(12,6) default 0,
		wDrinkRate  numeric(12,6) default 0,
		wSettleCurrCode	VARCHAR(3),
		wRefNo	VARCHAR(15)
    );

	Create table #sBPlaySettleTranRID
	(
		wRID bigint
	);

	DECLARE @sLineGrpLst TABLE
	(
		wLineGrp nvarchar(10)
	);

	------------------------------------------------------------------------------------------------
	CREATE TABLE #sInstantResult
	(
		wRowId						INT identity(1,1) primary key,
		wCompNoMain					INT,
		wYearMth					NVARCHAR(6),
		wConfirm					INT,
		wCompCName					NVARCHAR(30),
		wAgentCode					NVARCHAR(20),
	    wAgentCName					NVARCHAR(50),
		wDnAgentCode				VARCHAR(14),
		wDnAgentCName				NVARCHAR(50),
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
		wCageCName					NVARCHAR(30),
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
		wRtnStatus					NVARCHAR(MAX),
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
		wInstantCardCodeInBPlay		VARCHAR(14) default (''),
		wRpt_ItemCode				VARCHAR(20) default(''),
		wRpt_Macau_Share_HKD		NUMERIC(18,4) default 0,
		wRpt_Macau_Share_CNY		NUMERIC(18,4) default 0,
		wRpt_Macau_NonShare_HKD		NUMERIC(18,4) default 0,
		wRpt_Macau_NonShare_CNY		NUMERIC(18,4) default 0,
		wRpt_Philip_HKD				NUMERIC(18,4) default 0,
		wRpt_Philip_CNY				NUMERIC(18,4) default 0,
		wRpt_Philip_PHP				NUMERIC(18,4) default 0,
		wRpt_Philip_TWD				NUMERIC(18,4) default 0,
		wRpt_Aust_AUD				NUMERIC(18,4) default 0,
		wRpt_Aust_HKD				NUMERIC(18,4) default 0,
		wRpt_Aust_CNY				NUMERIC(18,4) default 0,
		wRpt_Korea_KRW				NUMERIC(18,4) default 0,
		wRpt_Korea_CNY				NUMERIC(18,4) default 0,
		wCurrRateLst_Display		NVARCHAR(1000),
		wRpt_Viet_HKD				NUMERIC(18,4) default 0,
		wRpt_Viet_CNY				NUMERIC(18,4) default 0,
		wRpt_Camb_HKD				NUMERIC(18,4) default 0,
		wRpt_Camb_CNY				NUMERIC(18,4) default 0,
		wRpt_Camb_USD				NUMERIC(18,4) default 0
	);

	Create table #sBPlayTranSettle
	(
		RowID				bigint,
		wBPlayAgentCodeIn	varchar(14),
		wSettleCurrCode		varchar(3),
		wSourceCurrCode		VARCHAR(3),
		wCommRate			numeric(18,4),
		wCapitalCommission	numeric(18,4),
		wRefNo				varchar(20),
		wRollTranDtlRID		bigint,
		wRollTranYearMth	varchar(6),
		wSettleInstantTranNo varchar(20),
		wType				varchar(10),
		wCompNo				int,
		wCageCodeIn			VARCHAR(14),
		wLocationGrp		varchar(15),
		wPlayType			varchar(10),
		wChipCode			varchar(10),
		wShowType			varchar(3),
		wCurrCode			varchar(3),
		wRolling			numeric(18,4),
		wRoll_C				numeric(18,4),
		wRoll_MI			numeric(18,4),
		wCommRate_B_BX		numeric(18,4),
		wCommRateMI_B_BX	numeric(18,4),
		wCommission_Agent  	numeric(18,4),
		wCommission_Other  	numeric(18,4),
		wAgentCodeIn_Share	varchar(14),
		wSettleDrink		numeric(18,4),
		wAgentCodeIn_Drink	varchar(14)
	);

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

	-------------------------------------
	Create table #sCommListByLocation
	(
		wLocationGrp_Local	varchar(15),
		wLocationGrp_Ext	varchar(15),
		wCurrCode			varchar(3),
		wToCurrCde			varchar(3),
		wRatio				numeric(12,6),
		wPriority			int,
		wLocation_Ext		varchar(50) default('')
	);

	----------------------------------------------------------
	CREATE TABLE #sPointExpenseList
	(
		wRpt_ItemCode				VARCHAR(20) default(''),
		wRpt_Macau_Share_HKD		NUMERIC(18,4) default 0,
		wRpt_Macau_Share_CNY		NUMERIC(18,4) default 0,
		wRpt_Macau_NonShare_HKD		NUMERIC(18,4) default 0,
		wRpt_Macau_NonShare_CNY		NUMERIC(18,4) default 0,
		wRpt_Philip_HKD				NUMERIC(18,4) default 0,
		wRpt_Philip_CNY				NUMERIC(18,4) default 0,
		wRpt_Philip_PHP				NUMERIC(18,4) default 0,
		wRpt_Philip_TWD				NUMERIC(18,4) default 0,
		wRpt_Aust_AUD				NUMERIC(18,4) default 0,
		wRpt_Aust_HKD				NUMERIC(18,4) default 0,
		wRpt_Aust_CNY				NUMERIC(18,4) default 0,
		wRpt_Korea_KRW				NUMERIC(18,4) default 0,
		wRpt_Korea_CNY				NUMERIC(18,4) default 0,
		wRpt_Viet_HKD				NUMERIC(18,4) default 0,
		wRpt_Viet_CNY				NUMERIC(18,4) default 0,
		wRpt_Camb_HKD				NUMERIC(18,4) default 0,
		wRpt_Camb_CNY				NUMERIC(18,4) default 0,
		wRpt_Camb_USD				NUMERIC(18,4) default 0
	);

	Create table #sSettleCurrPrioritySet
	(
		wType					varchar(20),
		wLocationGrp_Source		varchar(15),
		wLocationGrp_Target		varchar(15),
		wCurrCode				varchar(3),
		wPriority				NUMERIC(18, 4) default 0,
		wLocationGrpPriority	NUMERIC(18, 4) default 0,
		wPointRatio				NUMERIC(18, 4) default 0
	)
	CREATE NONCLUSTERED INDEX IDX_SETTLEPRISET_KEY ON #sSettleCurrPrioritySet (wType, wLocationGrpPriority, wPriority)


	Create Table #sChipTran
	(
		RowID			INT identity(1,1) primary key,
		wCompNo			int not null,
		wCageCodeIn		varchar(14) not null,
		wDate			date not null,
		wCurDateTime	datetime2(7) not null,
		wShift			char(1) not null,
		wOrgDate		datetime2(7) not null,
		wCounter		varchar(2) not null,
		wTranType		varchar(2) not null,
        wAgentCodeIn	varchar(14) not null,
		wDepositor		nvarchar(50) not null,
		wRefNo			varchar(15) null,
		wChipCode		varchar(10) not null,
		wCurrCode		varchar(3) not null,
		wFxRate			numeric(12, 6) null,
		wCashChip		numeric(18,4) not null,
		wNNChip			numeric(18,4) null,
		wCashChip_ToNew numeric(18,4) null,
		wNNChip_ToNew	numeric(18,4) null,
        wStoreType		varchar(10) null,
		wType			char(1) null,
		wRemark			nvarchar(1500) null,
		wStatus			char(1) null,
		wLastSettleDate date null,
		wTotSetAmt_Cash numeric(18,4) null,
		wTotSetAmt_NN	numeric(18,4) null,
		wPeriodCodeIn	varchar(14) null,
        wPrtPage		int null,
		wPrtRow			int null,
		wLinkRefNo		varchar(15) null,
		wGuid			varchar(30) null,
		wUpdBy			bigint null,
		wUpdDt			datetime2(7) null,
		wGrpTotAmt_Cash	numeric(18,4) null,
		wIsInternal		char(1) not null,
		wIsInterest		char(1) not null,
        wInterestYearMth varchar(6) null,
		wAuthBy			bigint null,
		wIOURefNo		varchar(15) null,
		wGuidType		varchar(15) null,
		wCustomerRid	bigint	null,
		wSettleInstantTranNo varchar(20) null,
		wKey			varchar(2) not null,
		wKeyRefNo		varchar(200) default(''),
		wToRemark		nvarchar(1500) null,
		wShowTypeGrp	varchar(10) default('')
	)

	Create Table #sChipTranFromTo
	(
		wGuid					varchar(30) default(''),
		wGuidDateTime			datetime2(7) null,
		wKey					varchar(2),
		wSettleInstantTranNo	VARCHAR(20),
		wCompNo					int,
		wCageCodeIn				VARCHAR(14),
		wCurrCode				varchar(3),
		wDepositor				nvarchar(50),
		wAmount					numeric(18,4),
		wAgentCodeIn			varchar(14),
		wRemark					nvarchar(1500),
		wCustomerRid			bigint,
		wToCompNo				int,
		wToCageCodeIn			VARCHAR(14),
		wToCurrCode				varchar(3),
		wToDepositor			nvarchar(50),
		wToAmount				numeric(18,4),
		wToAgentCodeIn			varchar(14),
		wToRemark				nvarchar(1500),
		wToCustomerRID			bigint,
		wGrpKey					varchar(2)
	)

	Create Table #sChipTranFromToGrp
	(
		RID						INT identity(1,1) primary key,
		wTransferTranType		varchar(10),
		wGuid					varchar(30) default(''),
		wGuidDateTime			datetime2(7) null,
		wKey					varchar(2),
		wSettleInstantTranNo	VARCHAR(20),
		wCompNo					int,
		wCageCodeIn				VARCHAR(14),
		wCurrCode				varchar(3),
		wDepositor				nvarchar(50),
		wAmount					numeric(18,4),
		wAgentCodeIn			varchar(14),
		wRemark					nvarchar(1500),
		wCustomerRid			bigint
	)

	CREATE TABLE #sAgentLockLst
	(
		RowID bigint,
		wAgentCodeIn varchar(14),
		wAgentCode_Display nvarchar(60)
	)

	-- From 即出Process
	Create table #sAllCompAgent
    (
        wRowId int identity(1,1) primary key,
        wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14),
        UNIQUE Clustered (wCompNo, wCageCodeIn, wAgentCodeIn)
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
		wCurrCode varchar(5),
		wShowType varchar(3),
		wSettleCurrCode	VARCHAR(3),
		wRefNo VARCHAR(15)
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );

	Create table #sRollList
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14),
		wTranNo VARCHAR(14),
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
		wRoll_MI_Comm NUMERIC(18,4) default 0,
		wFxRateChip NUMERIC(12,6) default 1,
		wTelbSessionID varchar(14) NULL,
		wSettleCurrCode VARCHAR(3)
    );

    Create table #sCommList
    (
		wRID bigint IDENTITY(1,1) NOT NULL primary key,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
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
		wRefNoBPlay varchar(200),
		wLocationGrp varchar(15) default(''),
		wSettleSeqNo int default(99),
		wFxRateChip	NUMERIC(12,6) default(1),
		wTelbSessionID varchar(14) null
    	UNIQUE Clustered (wCompNo, wAgentCodeIn, wRID)
    );
	CREATE NONCLUSTERED INDEX IDX_COMMLIST_LOCGRP ON #sCommList (wLocationGrp)

    Create table #sCommListDtl
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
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
		wShowType VARCHAR(10),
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
		wMI_Roll_BX_Play NUMERIC(18,4) default 0,
		wFxRateChip		numeric(12,6) default 1,
		wTelbSessionID  varchar(14) null
    );

	Create Table #sCommListDtlSum (
		wRID				int	IDENTITY(1,1) NOT NULL,
		wAgentCodeIn		VARCHAR(14)  null,
		wTranType			varchar(3)   null,
		wSettleCompNo		int NULL,
		wSettleCageCodeIn	VARCHAR(14),
		wRollType			varchar(10)  NULL,
		wTableType			varchar(10)  NULL,
		wPlayType			varchar(30)  NULL,
		wChipCode			varchar(10)  NULL,
		wCurrCode			varchar(10)  NULL,
		wCardCode			nvarchar(5)  NULL,		-- 因有中文字 e.g. '組' 才用nvarchar
		wShowType			varchar(10)  NULL,
		wRolling			numeric(18, 4) default 0,
		wComm				numeric(18, 4) default 0,
		wCommCutOff			numeric(18, 4) default 0,
		wCommDiff			numeric(18, 4) default 0,
		wExpDeduct			numeric(18, 4) default 0,
		wBFExpDeduct		numeric(18, 4) default 0,
		wReferRID			bigint	NULL,
		wIsMthInterestRoll	CHAR(1),
		wIsLocalCapital		CHAR(1),
		wFxRateRoll			NUMERIC(12,6),
		wRefNoBPlay			varchar(200),
		wCommOrg			numeric(18, 4) default 0,
		wGuid				varchar(30) default(''),
		wCommDtlOrg			numeric(18, 4) default 0,
		wCommRate			numeric(12, 6) default 0,
		wDrinkRate			numeric(12, 6) default 0,
		wFxRateChip			numeric(12, 6) default 1,
		wTelbSessionID		VARCHAR(14) NULL,
		wSettleCurrCode		VARCHAR(3),
		wSettleFxRate		NUMERIC(12,6)
	);

    Create table #sExpList -- include UO Exp
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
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
		wLocationGrp varchar(15),
		wCurrCode	varchar(3),
		wExpShareOrg NUMERIC(18,4) default 0,
        wExpNonShareOrg NUMERIC(18,4) default 0,
        wExpShareOrgSettle NUMERIC(18,4) default 0,
        wExpNonShareOrgSettle NUMERIC(18,4) default 0,
        wExpShareOrgRemain NUMERIC(18,4) default 0,
        wExpNonShareOrgRemain NUMERIC(18,4) default 0,
		wDeductPriority	int default 0,
		wRequestAgentCodeIn varchar(14)
    );
	CREATE NONCLUSTERED INDEX IDX_EXPLIST_RID ON #sExpList (wRID)
	CREATE NONCLUSTERED INDEX IDX_EXPLIST_LOCGRP ON #sExpList (wLocationGrp)

	CREATE TABLE #sExpDepositLst (
		RowID	BIGINT
	)

    Create table #sBFDrinkList
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wBFDrinkRID bigint,
		wLocationGrp varchar(15),
		wCompNo int,
		wCageCodeIn VARCHAR(14),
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
		wCurFxRateDivide_InHKD NUMERIC(12,6) default 0,
		wPointType varchar(20) default(''),
		wPointTypeSeqNo int default(99)
    );

	Create table #sExpSettleDtlList
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wType varchar(20),
		wRefRID bigint,
		wLocationGrp varchar(15),
		wLocationSet varchar(50) default(''),
		wCurrCode varchar(3),
		wShareAmount numeric(18,4) default(0),
		wNonShareAmount numeric(18,4) default(0),
		wSettleRID bigint,
		wSettleLocationGrp varchar(15),
		wSettleLocationSet varchar(50) default(''),
		wFxRateDaily numeric(12,6) default(0),
		wDeductRatio	numeric(18, 4) default(0),
		wSettleCurrCode varchar(3),
		wShareSettleAmount numeric(18,4) default(0),
		wNonShareSettleAmount numeric(18,4) default(0)
    );

    Create table #sBFExp
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wBFExpRID bigint,
		wDrinkGrp int,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14),
		wCurrCode nvarchar(5),
		wFxRate NUMERIC(12,6) default 0,
        wBFExp NUMERIC(18,4) default 0,
        wBFExpSettle NUMERIC(18,4) default 0,
        wBFExpShare NUMERIC(18,4) default 0,
        wBFExpNonShare NUMERIC(18,4) default 0,
	    wBFExpShareSettle NUMERIC(18,4) default 0,
        wBFExpNonShareSettle NUMERIC(18,4) default 0,
        wSettleRID bigint,
		wLocationGrp varchar(15),
		wDeductPriority	int default 0,
		wExpGroup varchar(10) default('')
    );

    Create table #sSettleSet
    (
		wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14),
        wDrinkPeriod NUMERIC(18,4) default 0,
        wDrinkStatus nvarchar(5)
    );

    Create table #sMthEndLst
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wAgentCodeIn varchar(14) default '',
    	wDnAgentCodeIn varchar(14) default '',
    	wTableType nvarchar(10),
		wChipCode nvarchar(10) default '',
		wCurrCode nvarchar(5) default '',
		wCardCode nvarchar(5) default '',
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
		wCommission NUMERIC(22,4) default 0,
		wCommissionCutoff NUMERIC(22,4) default 0,
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,
		wGlobalPoint_InForeignCurr NUMERIC(18,4) default 0,
		wGlobalPointFxRateToLocal NUMERIC (12,6) default 0,
		wSettleCurrCode nvarchar(5) default '',
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wCommissionHKD NUMERIC(22,6) default 0,
		wCommissionCutoffHKD NUMERIC(22,4) default 0,
    	wBonusType varchar(10) default '',	  -- BONUS (奬金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5) default '',  -- KEEP
    	wRollTranNo nvarchar(10) default '',
		wTranType nvarchar(3), --H: header, --D: Detail,
		wPlayType varchar(10),
		wCommission_Org NUMERIC(22,4) default 0,
		wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),
		wFxRateRoll	numeric(12,6),
		wRefNoBPlay varchar(200) null,
		wFxRateChip	numeric(12,6) default(1),
		wTelbSessionID varchar(14) NULL,
		wShowType VARCHAR(10),
		unique clustered (wAgentCodeIn, wCompNo, wRowId)
    );

	Create table #sMthEndLst_Bonus
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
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
		wCommission NUMERIC(22,4) default 0,
		wCommissionCutoff NUMERIC(22,4) default 0,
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
		wCommissionHKD NUMERIC(22,6) default 0,
		wCommissionCutoffHKD NUMERIC(22,4),
		wFxRateCurrToLocal NUMERIC(12,6),
		wFxRateDivideCurrToLocal NUMERIC(12,6),
		wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),
		wFxRateRoll	numeric(12,6),
		wRefNoBPlay varchar(200) null,
		wTelbSessionID varchar(14) NULL,
		wShowType VARCHAR(10),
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
		wCardExpDeduct NUMERIC(18,4) default 0,
		wLocationGrp varchar(15),
		wCurrCode	varchar(3)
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

	Create table #sRtnRollTranDtl
	(
		wRollTranDtlRid BIGINT
	);
	
	Create table #sEasyBetBPlayLst
	(
		RowID				BIGINT,
		wCompNo				INT,
		wRefNo				VARCHAR(20),
		wSessionID			BIGINT,
		wCommRate			NUMERIC(18,6) default 0,
		wSettleCommission	NUMERIC(18,4) default 0
	);

	Create table #sEasyBetRollList
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14),
		wTranNo VARCHAR(14),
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
		wRoll_MI_Comm NUMERIC(18,4) default 0,
		wFxRateChip NUMERIC(12,6) default 1,
		wTelbSessionID varchar(14) NULL,
		wCommRate_B_BX		numeric(18,4),
		wCommRateMI_B_BX	numeric(18,4),
		wCommission_Agent  	numeric(18,4),
		wCommission_Other  	numeric(18,4),
		wAgentCodeIn_Share	varchar(14),
		wSettleDrink		numeric(18,4),
		wAgentCodeIn_Drink	varchar(14),
		wSettleCurrCode		VARCHAR(3)
    );

	Create table #sEasyBetNewFlowList
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14),
		wTranNo VARCHAR(14),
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
		wRoll_MI_Comm NUMERIC(18,4) default 0,
		wFxRateChip NUMERIC(12,6) default 1,
		wTelbSessionID varchar(14) NULL,
		wCommRate_B_BX		numeric(18,4),
		wCommRateMI_B_BX	numeric(18,4),
		wCommission_Agent  	numeric(18,4),
		wCommission_Other  	numeric(18,4),
		wAgentCodeIn_Share	varchar(14),
		wSettleDrink		numeric(18,4),
		wAgentCodeIn_Drink	varchar(14),
		wSettleCurrCode		VARCHAR(3)
    );

	CREATE TABLE #sUpdateRollTranLst (
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wTableType			NVARCHAR(10),
		wCardCode			NVARCHAR(5),
		wCurr				NVARCHAR(10),
		wChipCode			NVARCHAR(10),
		wPlayType			VARCHAR(10),
		wRollTypeCode		VARCHAR(5),
		wRolling			NUMERIC(22,4) default 0,
		wIsMthInterestRoll	CHAR(1),
		wIsLocalCapital		CHAR(1),
		wFxRate				NUMERIC(12,6),
		wRefNoBPlay			VARCHAR(200),
		wFxRateChip			NUMERIC(12,6) default 1,
		wTelbSessionID		VARCHAR(14),
		wShowType			VARCHAR(3),
		wIsEasyBet			CHAR(1),
		wSettleCurrCode		VARCHAR(3)
	);

	CREATE TABLE #sExpTranLst (
		RowID					BIGINT,
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wTranNo					VARCHAR(14),
		wDate					DATE,
		wCurDateTime			DATETIME2(7),
		wShift					CHAR(1),
		wAgentCodeIn			VARCHAR(14),
		wCardCodeIn				VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wPrice					NUMERIC(18,4),
		wAmount					NUMERIC(18,4),
		wRemark					NVARCHAR(500),
		wPeriodCodeIn			VARCHAR(14),
		wExpType				VARCHAR(2), 
		wExpGroup				VARCHAR(10), 
		wDeductType				VARCHAR(2),
		wSettleInstantTranNo	VARCHAR(20),
		wIsAdj					CHAR(1), 
		wRequestAgentCodeIn		VARCHAR(14)
	)

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' GET DATA Start : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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

	-- Create Agent Lock
	declare @sLock_XMLStr xml
	declare @sLock_ErrCode int, @sLock_ErrMsg nvarchar(2000)

	---
	set @sHasLastMthEnd=0
	set @sMinRolling = 0

	if cast(@pCurrLst as varchar(max)) =''
		set @pCurrLst =null

	IF (@pCurrLst is not null) BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCurrtLst OUTPUT, @pCurrLst

		if (replace(cast(@pCurrLst as varchar(max)), char(13)+char(10),'') like '%/></ArrayOfSettlementCurrList>%')
			set @sXMLKeyValue=1
		else
			set @sXMLKeyValue=2

		Insert into #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
		SELECT	*
			FROM OPENXML (@sDocHandleCurrtLst,'ArrayOfSettlementCurrList/SettlementCurrList', @sXMLKeyValue)
			WITH (
				wTableType nvarchar(10), wCurr nvarchar(10), wFxRate numeric(12,6), wFxRateDivide numeric(12,6), wFxRateDaily NUMERIC(12,6), wFxRateDivideDaily NUMERIC(12,6), wToCurr nvarchar(5)
			)
		EXEC sp_xml_removedocument @sDocHandleCurrtLst
		-- insert local to local if missing
		if (isnull((Select count(*) from #sCurrList where wCurr=@sCompCurrCode and wToCurr=@sCompCurrCode), 0)=0)
		begin
			Insert into #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
				Select '', @sCompCurrCode, 1, 1, 1, 1, @sCompCurrCode
		end		
	END

	--- IF XML string Not Found, Get From System
	IF ((Select count(*) from #sCurrList where isnull(wCurr,'')<>'' ) = 0) BEGIN

		--remove empty currency
		delete from #sCurrList where isnull(wCurr,'')=''

		Insert into #sCurrListTemp (wTableType,	wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
			EXEC dbo.spqGetSettlementCurrList 'ALL', @pYearMth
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
		Insert into #sCurrListTemp (wTableType,	wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
				EXEC dbo.spqGetSettlementCurrList 'ALL', @pYearMth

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

	---------------------------------------------------
	--Refill Currency List that missing same currency (From and To) 1:1
	-----------------------------------------------------------------------
	;with cteCurrLst as (
		Select wCurr from #sCurrList
		group by wCurr
	)
	Insert into #sCurrList (wTableType, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
	Select '' as wTableType, c.wCurr, '', '', 1, 1, 1, 1, c.wCurr
	from
		cteCurrLst c
	where
		not exists (Select * from #sCurrList where wCurr =c.wCurr and wToCurr=c.wCurr)

	-----------------------------------------------------------------------------------------------


	--- Use FxRateDivide Only
	Update #sCurrList Set wFxRate=isnull(wFxRate, 1), wFxRateDivide=isnull(wFxRateDivide, 1), wFxRateDaily=isnull(wFxRateDaily, 1), wFxRateDivideDaily=isnull(wFxRateDivideDaily, 1)

	IF (Select count(*) from #sCurrList where wToCurr='HKD') > 0
		set @sPaidByHKD='Y'

--Select * from #sCurrList;return;
	------------------------------------------------------------------------------------------------
	-- Get Comp List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp, wLocationSet)
	Select m.wCompNo, cg.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, m.wLocationGrp, m.wLocation
		from dbo.mCompany m
		--Left Join (Select wCompNo, MAX(wCageCodeIn) as wCageCodeIn from dbo.mCage Group by wCompNo) as cg on m.wCompNo = cg.wCompNo
		-- #1 Will more than 1 cage
		Left Join (Select wCompNo, wCageCodeIn from dbo.mCage Group by wCompNo, wCageCodeIn) as cg on m.wCompNo = cg.wCompNo
	Where
			m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王

	-- Force to group manila to philippines
	update #sLocCompList set wLocationSet = 'philippines' where wLocationSet='manila'
	update #sLocCompList set wLocationGrp = 'philip02' where wLocationGrp='philip01'

	Select Top 1 @sCurLocationSet =wLocationSet from #sLocCompList where wLocationGrp =@pLocationGrp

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


	IF (@pCompCurrencyLst is not null) and cast(@pCompCurrencyLst as varchar(max))<>'' BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCompCurrencyLst OUTPUT, @pCompCurrencyLst
		if (replace(cast(@pCompCurrencyLst as varchar(max)), char(13)+char(10),'') like '%/></ArrayOfCompCurrencyLstV2>%')
			set @sXMLKeyValue =1
		else
			set @sXMLKeyValue =2

		Insert into #sCompCurrencyLst (wCompNo, wPlayType, wChipCode, wCurrCode, wShowType_Display, wCommRate, wCommRate_MI, wDrinkRate, wSettleCurrCode, wRefNo)
		SELECT	*
			FROM OPENXML (@sDocHandleCompCurrencyLst, 'ArrayOfCompCurrencyLstV2/CompCurrencyLstV2', @sXMLKeyValue)
			WITH (
					wCompNo INT, wPlayType VARCHAR(10), wChipCode VARCHAR(10),	wCurrCode VARCHAR(3), wShowType_Display VARCHAR(10), wCommRate numeric(12,6),
					wCommRate_MI numeric(12,6), wDrinkRate numeric(12,6), wSettleCurrCode VARCHAR(3), wRefNo VARCHAR(15)
			)
		EXEC sp_xml_removedocument @sDocHandleCompCurrencyLst
	END
	--test
	--select * from #sCompCurrencyLst

	------------------------------------------------------------------------------------------------
	-- To Find out the YearMth base on Date Shift of all Company
	SET @sLastCompShiftYearMth = '-1' -- 海外即出 need not check the last YearMth Period
	if (@sIsOversea = 'N') begin	-- no need to run when 海外即出 (Y)
		Select @sLastCompShiftYearMth= Max(sp.wYear+sp.wMonth)
			from dbo.eCompShift e
				inner join #sLocCompList lc on lc.wCompNo= e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn -- #1
				inner join mSettlePeriod sp on sp.wCompNo= e.wCompNo AND sp.wCageCodeIn = e.wCageCodeIn And e.wDate between sp.wStartDate and sp.wEndDate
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
			--inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
			-- #1
		inner join #sLocCompList lc on lc.wCompNo= s.wCompNo AND lc.wCageCodeIn = s.wCageCodeIn
		where s.wYearMth =@pYearMth And s.wSettleLineGrp = @pLineGrp
	end
	else
	begin
		Select @sHasLastMthEnd=count(*) from dbo.eSettleTran s with (nolock)
			--inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
			-- #1
		inner join #sLocCompList lc on lc.wCompNo= s.wCompNo AND lc.wCageCodeIn = s.wCageCodeIn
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
	Select @sLineGrp=wLineGrp, @sAgentCode=wAgentCode, @sAgentCName =wCName, @sEliteMember=wEliteMember, @sUpLvlAgentCodeIn = wUpLvlAgentCodeIn from dbo.mAgent with (nolock) where wAgentCodeIn=@pAgentCodeIn and wType='AGENT'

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

	-- PointPay B分卡 OP#1324
	SET @sPointPayAgentCodeIn = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_POINTS_CARD');
	SELECT @sPointPayCardCName = ma.wCName FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sPointPayAgentCodeIn


	-- 好E投B數即出卡 EASYBET_CARD
	insert into #sCardList (wType, wAgentCodeIn)
	Select 'EASYBET_CARD', wValue from dbo.mSettleInstantSet where wCompNo=0 and wType='EASYBET_CARD' and wItemCode='SYS'

	SELECT @sEasyBetBPlayCodeIn = wAgentCodeIn from #sCardList where wType ='EASYBET_CARD'
	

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
		SET @sEasyBetBPlayCodeIn = @pInstantCardCodeIn;
	END
	
	Select @sInstCardCodeIn=wAgentCodeIn, @sInstCardCode=wAgentCode, @sInstCardCName =wCName, @sInstCardLineGrp=wLineGrp
		From dbo.mAgent with (nolock) Where wAgentCodeIn =@sInstCard and wType ='AGENT'

	SELECT @sEasyBetCardCName = ma.wCName FROM dbo.mAgent ma with (nolock) 
	WHERE ma.wAgentCodeIn = @sEasyBetBPlayCodeIn and wType ='AGENT'

	if @pInstantCardCodeInBPlay<>''
	begin
		Select @sBPlayCardCName =wCName
			From dbo.mAgent with (nolock) Where wAgentCodeIn =@pInstantCardCodeInBPlay
	end

	------------------------------------------------------------------------------------------------------------------------------------------
	-- Set Difference 差額 for Commission Amount (Full - cut_off)
	Select Top 1 @sDiffCardCodeIn=wValue from  mSettleInstantSet m where wCompNo=0 and wType='DIFF_CARD' and wItemCode='SYS'
	Select @sDiffCardCode=wAgentCode, @sDiffCardCName =wCName from dbo.mAgent with (nolock) where wAgentCodeIn =@sDiffCardCodeIn


	-------------------------------------

	-- Get Currency Code and Rates (海外即出FxRate is 1, 澳門即出 exchange to HKD need search mCurrencyPeriod)
	Select @sCurrCode =wCurrCode from dbo.mCompany where wCompNo= @pCompNo
	SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @pYearMth, '', @pLocationGrp)), 0)

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' GET Setting (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode C - Confirm Paid Commision
	****************************************************/
	if @pMode ='C'    -- Confirm Paid Commision (即出左, 但未印, 未當Confirm, 係管理print番先當Confirm)
	begin		
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode C (Start) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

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
						wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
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
				0 as wCompNo, '' AS wCageCodeIn, '' AS wCageCName,  @pAgentCodeIn as wAgentCodeIn, '' as wDnAgentCodeIn, '' as wCurrCode,  0 as w_TotalRoll, 0 as wC_Roll, 0 as wC_Comm,  0 as wC_Drink,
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
		
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;		
		SET @sLogTraceTime = @sLogTraceTime +' Mode C (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		goto ResultHandle
	end

	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode P - Print
	****************************************************/
	else if @pMode ='P' begin		-- Print
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode P (Start) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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
					inner join #sLocCompList lc on lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn -- #1
					Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where (@pSettleTranNo='' or e.wSettleTranNo = @pSettleTranNo)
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
					inner join #sLocCompList lc on lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn -- #1
					Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where (@pSettleTranNo='' or e.wSettleTranNo = @pSettleTranNo)
					And (@pShowType = 'H')

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode P GET Data (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		-----------------------------------------------
		Select @sDeductExpOpt = wDeductExpOpt from dbo.eSettleTranInstant where wSettleTranNo = @pSettleTranNo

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

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode P UPDATE 1 #sInstantResult (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		----------------------------------------------------------------------------------------
		set @sRollByCurrLst=''
			;with cteCurrLst as (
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

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode P UPDATE 2 #sInstantResult (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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
				wCompNoMain = @sCompNoMain, wConfirm = 0, wCompCName = c.wCName, e.wCageCName = mc.wCName, w_TotalRoll=(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll),
				wCurTotDrinkRemain_Share = 0, wCurTotDrinkRemain_NonShare = 0, wTranType = 'H', wCommRate = 0, wDrinkRate = 0,
				wInstCardCodeIn ='', wInstCardCode ='', wInstCardCName ='', wExpCard1CodeIn ='', wExpCard1Code ='', wExpCard1CName ='',
				wExpCard2CodeIn ='', wExpCard2Code ='', wExpCard2CName ='', wBFExpCardCodeIn ='', wBFExpCardCode ='', wBFExpCardCName ='',
				wRtnStatus ='', wRtnSettleTran= '',	wDrinkGrp =0, wSettleLevel =0,
				wDeductExpOpt = @sDeductExpOpt, wMinRolling =@sMinRolling, wLastCompShiftYearMth =@sLastCompShiftYearMth,
				wGlobalPointFxRateToLocal=@pGlobalPointFxRate,
				wSortSeq = c.wSortSeq
			From #sInstantResult e
				Inner Join mCompany c on c.wCompNo = e.wCompNo
				INNER JOIN dbo.mCage mc ON mc.wCageCodeIn = e.wCageCodeIn AND mc.wCompNo = c.wCompNo
		END
		ELSE
		BEGIN
			Update e SET
				wCompNoMain = @sCompNoMain, wConfirm = 0, wCompCName = c.wCName, e.wCageCName = mc.wCName, wCompNo=c.wCompNo, w_TotalRoll=(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll),
				wCurTotDrinkRemain_Share = 0, wCurTotDrinkRemain_NonShare = 0, wTranType = isnull(e.wTranType, @pShowType), wCommRate = 0, wDrinkRate = 0,
				wInstCardCodeIn ='', wInstCardCode ='', wInstCardCName ='', wExpCard1CodeIn ='', wExpCard1Code ='', wExpCard1CName ='',
				wExpCard2CodeIn ='', wExpCard2Code ='', wExpCard2CName ='', wBFExpCardCodeIn ='', wBFExpCardCode ='', wBFExpCardCName ='',
				wRtnStatus ='', wRtnSettleTran= '',	wDrinkGrp =0, wSettleLevel =0,
				wDeductExpOpt = @sDeductExpOpt, wMinRolling =@sMinRolling, wLastCompShiftYearMth =@sLastCompShiftYearMth,
				wGlobalPointFxRateToLocal=@pGlobalPointFxRate,
				wSortSeq = c.wSortSeq
			From #sInstantResult e
				Left Join mCompany c on c.wCompNo = e.wCompNoMain
				LEFT JOIN dbo.mCage mc ON mc.wCompNo = e.wCompNoMain AND mc.wCageCodeIn = e.wCageCodeIn
		END
		-------------------------------------
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode P (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		goto ResultHandle
	end

	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode X -Cancel Instant Transaction
	****************************************************/
	ELSE IF @pMode ='X'		--- Cancel Instant Transaction
	BEGIN
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode X (Start) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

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
		declare @sVoidAgentCodeIn_Lock varchar(14)

		if isnull((select count(*) from dbo.eSettleTranInstant with (nolock) where wType='VOID' and wSettleTranNo =@pSettleTranNo),0)>0
		begin
			set @sRtnStatus='FAIL'
			goto VoidErrorHandle
		end

		---
		SET @sVoidCurDateTime =SYSDATETIME()
		set @sVoidSettleDate = @pDate
		Select @sVoidCageCodeIn = wCageCodeIn from dbo.mCage Where wCompNo= @sCompNoMain;
		SET @sVoidYearMthDay =convert(nvarchar(8), @pDate,112)
		Select Top 1 @sVoidYearMth=substring(wPeriodCodeIn,4,6) from dbo.mSettlePeriod where wCompNo=@sCompNoMain AND wCageCodeIn = @sCageCodeInMain And @pDate between wStartDate and wEndDate
		---
		EXEC spaGetInstantRefer @sCompNoMain, @rtn = @sVoidSettleSeqNo output;
		Set @sVoidSettleTranNo = CAST(@sCompNoMain as varchar(2)) + '_' +@sVoidYearMthDay + '_' + @sVoidSettleSeqNo;
		--------------------------------------------------------------------------
		Select	@sVoidCompNoOrg=wCompNo,
				@sVoidYearMthOrg=wYearMth,
				@sVoidAgentCodeIn_Lock=wAgentCodeIn,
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

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceBeginTranTime = @sLogTraceCurTime;
		SET @sLogTraceTime = @sLogTraceTime +' Mode X Begin Tran (Start) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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

			--------------------------------------------------------------------
			-- Create Agent Lock for preventing duplicated process By Same Agent
			------------------------------------------------------------
			if exists (Select *
						from
							dbo.eAgentLock with (nolock)
						where
							wActionCode ='INSTANT_PROCESS' and wStatus ='O'
							and wAgentCodeIn  =@sVoidAgentCodeIn_Lock
					   )
			begin
				set @sRtnStatus= 'Duplicated Process By Same Agent'
				raiserror (@sRtnStatus, 11, 1)
			end
			else
			begin
				set @sLock_XMLStr=(Select
				(SELECT
					RowID=0
					,wCompNo =@sCompNoMain
					,wCageCodeIn=@sVoidCageCodeIn
					,wCurDateTime=dbo.fnUTC8Now()
					,wAgentCodeIn=@sVoidAgentCodeIn_Lock
					,wActionCode='INSTANT_PROCESS'
					,wToken=lower(@sLogProcessKey)
					,wExt=0
					,wFailCnt=0
					,wStatus='O'
					,wReqLock=1
					,wUpdBy=@pUpdBy
					,wUpdDt=dbo.fnUTC8Now()
					,wHasIVR=0
					,wIVRInputPwd=null
					,wIVRAgentCodeIn=null
					,wMacAddr=null
					,wExpireDateTime=dateadd(minute, 5, dbo.fnUTC8Now())
					,wAuthID=null
					,wRemark=''
					,wMachineName=@@SERVERNAME
				 FOR XML RAW('Record'), Type
				 )
				FOR XML PATH('DataSet')
				)
				insert into #sAgentLockLst (RowID, wAgentCodeIn, wAgentCode_Display)
					exec spa.SetAgentLock @sLock_XMLStr, 'I', @sCompNoMain  , '',  @sLock_ErrCode Output, @sLock_ErrMsg Output

				if not exists (Select * from #sAgentLockLst) or @sLock_ErrCode>0
				begin
					set @sRtnStatus= 'Cannot Create Agent Lock Record'
					raiserror (@sRtnStatus, 11, 1)
				end
			end

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X Set agent Lock (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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
						wRemarkCancel = @pRemark,
						wVoidAuthBy=@pAuthBy
				Where wSettleTranNo =@pSettleTranNo

			if isnull((select count(*) from dbo.eSettleTranInstant where wType='VOID'
						and wSettleTranNo =@pSettleTranNo
						and wRefSettleTranNo=@sVoidSettleTranNo),0)=0 begin
				set @sRtnStatus='The Transaction has void before!'
				raiserror(@sRtnStatus, 11,1)
			end

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X update eSettleTranInstant (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
			------------------------------------------------			-- *** BF Tran and Settle (Delete Action) ***
				--- Update Header base on wSettleRID
			Update e Set wTotSetAmt = wTotSetAmt - b.wAmount , wLastSettleDate =null,
						wStatus = (CASE WHEN wTotSetAmt - b.wAmount  = wInAmt THEN 'C' ELSE 'O' END)
			from dbo.eBFTran e Left Join eBFTranSettle  b on b.wBFRID= e.RowID
			Where b.wSettleInstantTranNo =@pSettleTranNo

			delete from dbo.eBFTran where wSettleInstantTranNo =@pSettleTranNo
			delete from dbo.eBFTranSettle where wSettleInstantTranNo =@pSettleTranNo

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X update eBFTran (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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
--
			-- Get All 即出 Rolling Detail which is related to @pSettleTranNo
			Delete from #sRollTranOpenStatusList  -- Clear the Table
			delete from #sRollTranDtl
			--

			Insert into #sRollTranOpenStatusList
					(wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRollingSettle, wRolling, wType, wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
					 wRollTranDtlRID, wFxRateChip, wTelbSessionID, wSettleCurrCode)
			Select d.wCompNo, d.wCageCodeIn, d.wAgentCodeIn,
					d.wTranNo as wTranNo, d.wRolling as wRollingSettle,
					d.wRolling, 'D' as wType, h.wTableType, h.wChipCode, h.wCurrCode, h.wCardCode, d.wFxRate, h.wShowType, h.wPlayType, d.wIsMthInterestRoll, d.wIsLocalCapital, h.wRefNoBPlay,
					d.RowID, d.wFxRateChip, h.wTelbSessionID, d.wSettleCurrCode
			From dbo.eRollTranDtl d WITH (NOLOCK)
				Left join eRollTran h WITH (NOLOCK) on h.wTranNo =d.wTranNo
			Where d.wSettleInstantTranNo = @pSettleTranNo

			;with cteRollRatio as (
				Select
					wReferRID,
					sum((case when rr.wRollTypeCode='C' then wRollRatio else 0 end)) as wRoll_C,
					sum((case when rr.wRollTypeCode='MI' then wRollRatio else 0 end)) as wRoll_MI
				from
					dbo.eRollTranDtlRatio rr WITH (NOLOCK)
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
					 wPeriodCodeIn, wAgentCodeIn, wCName, wLineGrp, wCageCName, wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wFxRateChip, wTelbSessionID, wSettleCurrCode)
				-- A Play Rolling
				SELECT	r.wCompNo, r.wCageCodeIn, wTranNo,
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						ISNULL(msp.wPeriodCodeIn, CAST(r.wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00') as wPeriodCodeIn,
						r.wAgentCodeIn, ma.wCName as wCName, ma.wLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = r.wCageCodeIn) as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wFxRateChip, wTelbSessionID, r.wSettleCurrCode
					From #sRollTranOpenStatusList r
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = r.wAgentCodeIn
					LEFT JOIN dbo.mSettlePeriod msp
						ON msp.wCompNo = r.wCompNo
						AND msp.wCageCodeIn = r.wCageCodeIn
						AND msp.wYear + msp.wMonth = @sVoidYearMth
					Where
						wRollingSettle<>0
						AND isnull(wShowType,'') IN ('', 'E')
				
				Union all   -- B Play Rolling
				Select	r.wCompNo, r.wCageCodeIn, wTranNo,
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						ISNULL(msp.wPeriodCodeIn, CAST(r.wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00') as wPeriodCodeIn,
						r.wAgentCodeIn, ma.wCName as wCName, ma.wLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = r.wCageCodeIn) as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wFxRateChip, wTelbSessionID, r.wSettleCurrCode
					From #sRollTranOpenStatusList r
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = r.wAgentCodeIn
					LEFT JOIN dbo.mSettlePeriod msp
						ON msp.wCompNo = r.wCompNo
						AND msp.wCageCodeIn = r.wCageCodeIn
						AND msp.wYear + msp.wMonth = @sVoidYearMth
					Where
						wRollingSettle<>0						
						AND isnull(wShowType,'') IN ('B', 'BG', 'BE')
				
				Union all   -- BX Play Rolling
				Select	r.wCompNo, r.wCageCodeIn, wTranNo,
						wRollTypeCode,
						wRollingSettle*-1 as wRolling,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
						'KEY' as wSetType,
						ISNULL(msp.wPeriodCodeIn, CAST(r.wCompNo as varchar(2)) +'_' + @sVoidYearMth + '_00') as wPeriodCodeIn,
						r.wAgentCodeIn, ma.wCName as wCName, ma.wLineGrp as wLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = r.wCageCodeIn) as wCageName,
						wTableType, wChipCode, wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wFxRateChip, wTelbSessionID, r.wSettleCurrCode
					From #sRollTranOpenStatusList r
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = r.wAgentCodeIn
					LEFT JOIN dbo.mSettlePeriod msp
						ON msp.wCompNo = r.wCompNo
						AND msp.wCageCodeIn = r.wCageCodeIn
						AND msp.wYear + msp.wMonth = @sVoidYearMth
					Where
						wRollingSettle<>0
						AND isnull(wShowType,'')='BX'				

			-- Update 除了 B/BX 用番原本條Detail TranNo,  And Not TelBSessionID ===>  其他可自動新/用原本條TranNo
			update r set
				r.wTranNo =''
			from
				#sRollTranDtl r
			where
				(r.wAgentCodein=@sVoidToAgentCodein and isnull(wTelbSessionID, '')='')
				or (r.wAgentCodein=@pAgentCodeIn and isnull(r.wShowType,'')='' and isnull(wTelbSessionID, '')='')


			-- 2016-08-10 因IsLocalCapital Y/N 不可共存在同一Set eRollTranDtl by wTranNo, 故此要分開Header and Detail
			-- 加個KeyNo 去處理何時Set eRollTran.wStatus 'C' or 'O'
			update e
				set e.wRemark='[[['+cast(e.wKeyNo as varchar)+']]]' +e.wRemark
			from
				#sRollTranDtl e
			where
				isnull(e.wShowType,'') IN ('', 'E')
				and isnull(e.wTranNo,'') =''

			-- 如果, 有Roling 未離場Status='O', 先處理相對同類先
			;with cteOpenRoll as (
				Select
					d.wAgentCodeIn, d.wCompNo, d.wCageCodeIn, h.wCardCode, h.wChipCode, d.wCurrCode, isnull(h.wPlayType,'') as wPlayType, max(d.wIsLocalCapital) as wIsLocalCapital
				from
					dbo.eRollTran h WITH (NOLOCK)
				inner join
					dbo.eRollTranDtl d WITH (NOLOCK) on d.wTranNo =h.wTranNo
				where
					h.wStatus='O' and isnull(h.wShowType ,'') in ('', 'E')
					and d.wAgentCodeIn in (Select wAgentCodeIn from #sRollTranDtl)
					and d.wYear +d.wMonth =@sVoidYearMth
				group by
					d.wAgentCodeIn, d.wCompNo, d.wCageCodeIn, h.wCardCode, h.wChipCode, d.wCurrCode, isnull(h.wPlayType,'')
			)
			update s
				set s.wSortKey =0
			from
				#sRollTranDtl s
			inner join
				cteOpenRoll r on r.wAgentCodeIn=s.wAgentCodeIn
								and r.wCompNo=s.wCompNo AND r.wCageCodeIn = s.wCageCodeIn and r.wCardCode =s.wCardCode
								and r.wChipCode=s.wChipCode and r.wCurrCode=s.wCurrCode
								and r.wPlayType=isnull(s.wPlayType,'') and r.wIsLocalCapital=s.wIsLocalCapital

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
											' wFxRateChip='+dbo.fnDq(wFxRateChip)+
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
											' wSettleCurrCode='+dbo.fnDq(wSettleCurrCode)+
											'/></DataSet>'

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;											
			SET @sLogTraceTime = @sLogTraceTime +' Mode X Prepare Update RollTran (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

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
						dbo.eRollTran e WITH (NOLOCK)
					where
						e.wTranNo=@sVoidNewRollTranNo
				end

				set @sRollDtlRtnCode = 0
				set @sRollDtlErrMsg = ''
				SET @sRollTranDtlRID = 0
				SET @sRollTranRID = 0
				set @sRollDtlXML=convert(xml, @cuXML)
				--PRINT @cuXML;
				exec spa.eRollTranRecordInsertXML '', @sRollDtlRtnCode output, @sRollDtlErrMsg output, 'N',  @sCompNoMain, @sRollDtlXML
				-- #2 spa.eRollTranRecordInsertXML Change to spa.SetRolling 
				--INSERT INTO #sRtnRollTranDtl ( wRollTranDtlRid )
				--EXEC spa.SetRolling @sCompNoMain, @sRollDtlXML, NULL, @sRollDtlRtnCode OUTPUT, @sRollDtlErrMsg OUTPUT, @sRollTranDtlRID OUTPUT, @sRollTranRID OUTPUT
				
				if (@sRollDtlErrMsg <> 'OK') begin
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
					dbo.eRollTranDtl e WITH (NOLOCK)
				where
					e.wSettleInstantTranNo=@sVoidSettleTranNo
					and e.RowID=@sVoidNewRollRowID

				FETCH NEXT FROM cuTran INTO  @sVoidAgentCodeIn, @cuXML, @sVoidKeyNo, @sVoidIsLocalCapital
			END
			CLOSE cuTran
			DEALLOCATE cuTran

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X eRollTranRecordInsertXML loop (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15))  
									+ ' , Record Count : ' + CONVERT(VARCHAR(3), ISNULL((SELECT COUNT(*) FROM #sRollTranDtl),0))
									+ char(13) + char(10) -- trace time

			------------------------------------------------
			-- *** Expense Trans.===> eExpTran (Void Action) ***
			Select @sVoidRecCount = count(*)+1 from dbo.eExpTran where wSettleInstantTranNo =@pSettleTranNo
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eExpTran', @sVoidRecCount, @sVoidRID output;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)

			Insert into eExpTran(
					RowID, wCompNo,wCageCodeIn,wTranNo, wDate, wCurDateTime, wShift,
					wAgentCodeIn, wCardCodeIn, wCustName, wShopName,
					wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wCurCode,
					wRoomNo, wRoomCfmCode, wRoomBookDt, wRoomCheckInDt, wRoomDeptDt, wNight, wUnit,
					wPrice,	wRoomExpAmt, wAmount, wExpLocation,	wVoucherNo,	wVoucherDt,	wRemark,
					wPeriodCodeIn, wExpType, wExpGroup, wDeductType, wPrtPage, wPrtRow, wTotSetAmt, wUpdBy, wUpdDt,
					wRefRid, wReferId, wExpSite, wReferUpdBy, wSettleInstantTranNo, wEliteCodeIn, wIsAdj, wRequestAgentCodeIn)
			select @sVoidStartRID +(ROW_NUMBER() OVER (Order by RowID)), wCompNo, wCageCodeIn, wTranNo,
				@sVoidSettleDate as wDate, @sVoidCurDateTime as wCurDateTime, @pShift as wShift,
				wAgentCodeIn, wCardCodeIn, wCustName, wShopName,
				wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wCurCode,
				wRoomNo, wRoomCfmCode, wRoomBookDt, wRoomCheckInDt, wRoomDeptDt, wNight, wUnit,
				wPrice*-1, wRoomExpAmt, wAmount*-1, wExpLocation, wVoucherNo, @sVoidSettleDate as wVoucherDt,
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark,
				wPeriodCodeIn, wExpType, wExpGroup, wDeductType, wPrtPage, wPrtRow, wTotSetAmt, @pUpdBy, @sVoidCurDateTime,
				wRefRid, wReferId, wExpSite, wReferUpdBy, @sVoidSettleTranNo , wEliteCodeIn, wIsAdj, wRequestAgentCodeIn
			from dbo.eExpTran
			where wSettleInstantTranNo =@pSettleTranNo

			IF (SELECT COUNT(1) FROM dbo.eExpTran WHERE wSettleInstantTranNo = @pSettleTranNo AND wExpGroup = 'RCRM') > 0
			BEGIN
				DECLARE @vXML	XML;
                
				SELECT @vXML= ( 
					SELECT 
						wCompNo,
						@sVoidSettleDate as wDate,
						wAgentCodeIn,
						@sVoidStartRID +(ROW_NUMBER() OVER (Order by RowID)) AS wExpTranRid,
						wCurCode AS wCurrCode,
						wAmount*-1 AS wAmount,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark
					from dbo.eExpTran
					where 
						wSettleInstantTranNo = @pSettleTranNo
						AND wExpGroup = 'RCRM'
				FOR XML RAW('Record'), ROOT('DataSet'))

				DECLARE @vErrCode INT,
				        @vErrMsg NVARCHAR(200);
				EXEC spa.SetQueProcsSettleInstantSyncExp @pXML = @vXML,                 -- xml
				                                         @pErrCode = @vErrCode OUTPUT, -- int
				                                         @pErrMsg = @vErrMsg OUTPUT    -- nvarchar(200)
				
			END

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X Update eExpTran (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

			-- Sync Records with CRM System
			IF @sEnableSyncCRM='Y' BEGIN
				DECLARE @dSyncRefRowID bigint
				
				DECLARE Sync_cursor CURSOR FOR
					Select RowID from dbo.eExpTran
						Where wExpGroup<>'UO' and wSettleInstantTranNo = @sVoidSettleTranNo
						order by RowID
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

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X Update SynRecToOtherParties (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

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
						EXEC spa.SetTransferCentreRollBack @sCompNoMain, @sCageCodeInMain, @pCounter, 'INSTANT', @sVoidRemark, @sVoidGuid, 'N','Y', @pUpdBy, 0,'','N', @sVoidErrCode OUTPUT, @sVoidErrMsg OUTPUT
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
					EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @sVoidRID output ;
					SET @sVoidStartRID = @sVoidRID
					insert into eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType,
								wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID,
								wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid, wTelbSessionID)
						Select @sVoidStartRID +(ROW_NUMBER() OVER (Order by s.RowID)) as RowID, @sVoidSettleTranNo as wSettleTranNo, s.wAgentCodeIn, s.wTranType, s.wSettleCompNo, s.wRollType,
								wTableType, wPlayType,
								s.wChipCode, s.wCurrCode, s.wCardCode, s.wShowType, s.wRolling, s.wComm, s.wCommCutOff, s.wCommDiff, wReferRID,
								'VOID' as wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay,
								@sVoidRtnGuid as wGuid, wTelbSessionID
						FROM
							dbo.eSettleTranInstantDtlSum s
						WHERE
							s.wSettleTranNo =@pSettleTranNo and s.wTranType='TC'
					--------------------------------------------------------------------------------
					/* Trace Time */
					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' Mode X Update SetTransferCentreRollBack TC (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
			end

			-------------------------------------------
			-- Void Chip Tran via Transfer Centre
			-------------------------------------------
			if exists (Select * from dbo.eSettleTranInstantDtlSum (NOLOCK) where wSettleTranNo=@pSettleTranNo and wTranType ='CC')
			begin

					-- RollBack
					declare @sVoidCC_RID bigint
					declare @sVoidCC_Guid varchar(30)
					declare @sVoidCC_ItemCode varchar(20)
					declare @sVoidCC_ErrCode int
					declare @sVoidCC_ErrMsg nvarchar(2000)
					declare @sVoidCC_Remark nvarchar(500)
					declare @sVoidCC_RtnGuid varchar(30)
					declare @sVoidCC_Index INT = 1
                    declare @sVoidCC_Count INT

					Select wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID),
						RowID,
						wGuid,
						wItemCode
					INTO
						#sVoidCCtb
					from
						dbo.eSettleTranInstantDtlSum (NOLOCK)
					where
						wSettleTranNo=@pSettleTranNo and wTranType ='CC'

					SELECT
						@sVoidCC_Index = 1 ,
						@sVoidCC_Count = COUNT(*)
					FROM #sVoidCCtb

					WHILE @sVoidCC_Index <= @sVoidCC_Count
					BEGIN
						SELECT
							@sVoidCC_RID = RowID,
							@sVoidCC_Guid = wGuid,  @sVoidCC_ItemCode = wItemCode
						FROM
							#sVoidCCtb
						WHERE
							wRowNum = @sVoidCC_Index

						set @sVoidCC_Remark=''
						if @sVoidCC_ItemCode='AP'
							set @sVoidCC_Remark=N'即出咭'
						else if @sVoidCC_ItemCode='BP'
							set @sVoidCC_Remark=N'B佣咭'
						else if @sVoidCC_ItemCode='BS'
							set @sVoidCC_Remark=N'B數佣金差額數'
						else if @sVoidCC_ItemCode='BE'
							set @sVoidCC_Remark=N'前消費咭'
						else if @sVoidCC_ItemCode='EX'
							set @sVoidCC_Remark=N'消費咭'

						set @sVoidCC_Remark = N'取消 - ['+@sAgentCode+@sAgentCName+N'於'+@sCompCName+']' +N'即出時的('+@sVoidCC_Remark+ N')轉帳'

						EXEC spa.SetTransferCentreRollBack @sCompNoMain, @sCageCodeInMain, @pCounter, 'INSTANT', @sVoidCC_Remark, @sVoidCC_Guid, 'N','Y', @pUpdBy, 0,'','N', @sVoidCC_ErrCode OUTPUT, @sVoidCC_ErrMsg OUTPUT

						IF @sVoidCC_ErrCode > 0
						BEGIN
							set @sRtnStatus= @sVoidCC_ErrMsg
							raiserror (@sRtnStatus,11,1)
						END
						ELSE IF NOT EXISTS(SELECT * FROM dbo.eTransferCentre where wGuid=@sVoidCC_Guid)
						BEGIN
							set @sRtnStatus='Missing return in spa.SetTransferCentreRollBack'
							raiserror (@sRtnStatus,11,1)
						END

						-- Get Return Guid
						SELECT TOP 1 @sVoidCC_RtnGuid =wRollBackGuid FROM dbo.eTransferCentre where wGuid=@sVoidCC_Guid

						-- add Void Dtl Sum -------------------------------------------------------------------
						set @sVoidRecCount = 1
						EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @sVoidRID output ;
						SET @sVoidStartRID = @sVoidRID
						insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType,
									wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID,
									wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid,
									wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToCurrCode, wCC_ToAmount)
						Select
								@sVoidStartRID +(ROW_NUMBER() OVER (Order by s.RowID)) as RowID, @sVoidSettleTranNo as wSettleTranNo, s.wAgentCodeIn, s.wTranType, s.wSettleCompNo, s.wRollType,
								wTableType, wPlayType,
								s.wChipCode, s.wCurrCode, s.wCardCode, s.wShowType, s.wRolling, s.wComm, s.wCommCutOff, s.wCommDiff, wReferRID,
								'VOID' as wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay,
								@sVoidCC_RtnGuid as wGuid,
								s.wCC_ToAgentCodeIn, s.wCC_ToSettleCompNo, s.wCC_ToCurrCode, s.wCC_ToAmount
						FROM
							dbo.eSettleTranInstantDtlSum s
						WHERE
							s.RowID=@sVoidCC_RID
							and s.wSettleTranNo =@pSettleTranNo and s.wTranType='CC'

						SET @sVoidCC_Index = @sVoidCC_Index + 1
					END
					--------------------------------------------------------------------------------
					/* Trace Time */
					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' Mode X Update SetTransferCentreRollBack CC (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
			end

			-----------------------
			-- Header and detail of Detail Summary
			Select @sVoidRecCount = count(*)+1 	FROM dbo.eSettleTranInstantDtlSum s
														where s.wSettleTranNo =@pSettleTranNo and wTranType in ('H','D')
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @sVoidRID output ;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)

			insert into eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType,
								wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID)
			Select @sVoidStartRID +(ROW_NUMBER() OVER (Order by s.RowID)), @sVoidSettleTranNo as wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType,
							wChipCode, wCurrCode, wCardCode, wShowType, (wRolling *-1), (wComm *-1) as wComm, (wCommCutOff *-1), (wCommDiff *-1), null as wReferRID,
							'VOID' as wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay, wTelbSessionID
			FROM dbo.eSettleTranInstantDtlSum s
			where s.wSettleTranNo =@pSettleTranNo and wTranType in ('H','D')

			-- Void eBPlayTranSettle
			if @sVoidToBPlayAgentCodein<>''
			begin
				update e set wSettleInstantTranNo=null
				from dbo.eBPlayTranSettle e where wSettleInstantTranNo=@pSettleTranNo
			END
			
			UPDATE etts SET etts.wSettleInstantTranNo = ''
			FROM dbo.eTelebetTranSettle etts WHERE etts.wSettleInstantTranNo = @pSettleTranNo

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X Update eSettleTranInstantDtlSum (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

			-----------------------------------------------------------------------
			-- Reset Agent Lock
			------------------------------------------------------------------------
			set @sLock_XMLStr=(Select
			(SELECT
				RowID=(Select Top 1 RowID from #sAgentLockLst)
				,wCompNo =@sCompNoMain
				,wCageCodeIn=@sVoidCageCodeIn
				,wCurDateTime=dbo.fnUTC8Now()
				,wAgentCodeIn=@sVoidAgentCodeIn_Lock
				,wActionCode='INSTANT_PROCESS'
				,wToken=lower(@sLogProcessKey)
				,wExt=0
				,wFailCnt=0
				,wStatus='C'
				,wReqLock=0
				,wUpdBy=@pUpdBy
				,wUpdDt=dbo.fnUTC8Now()
				,wHasIVR=0
				,wIVRInputPwd=null
				,wIVRAgentCodeIn=null
				,wMacAddr=null
				,wExpireDateTime=null
				,wAuthID=null
				,wRemark=''
				,wMachineName=@@SERVERNAME
			 FOR XML RAW('Record'), Type
			)
			FOR XML PATH('DataSet')
			)
			insert into #sAgentLockLst (RowID, wAgentCodeIn, wAgentCode_Display)
				exec spa.SetAgentLock @sLock_XMLStr, 'U', @sCompNoMain  , '',  @sLock_ErrCode Output, @sLock_ErrMsg Output

			if not exists (Select * from #sAgentLockLst) or @sLock_ErrCode>0
			begin
				set @sRtnStatus= 'Cannot Update Agent Lock Record'
				raiserror (@sRtnStatus, 11, 1)
			END
            
			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X insert eAgentLock (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
			---------------------------------------------------------------------------------------------------------------------------------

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
				/* Trace Time */
				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' Mode X Commit (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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
			exec spa.WriteErrorLog @sCompNoMain, @pCompNo,N'spa.SetSettleInstantV2', @vVoidLogInfo, @vVoidApiRtnCode output, @vVoidApiLogRtnErrMsg OUTPUT
            
			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode X Rollback (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
			goto VoidErrorHandle
		END CATCH

VoidErrorHandle:
		insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName,
						wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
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
				0 as wCompNo, '' AS wCageCodeIn, '' AS wCageCName, @pAgentCodeIn as wAgentCodeIn, '' as wDnAgentCodeIn, '' as wCurrCode,  0 as w_TotalRoll, 0 as wC_Roll, 0 as wC_Comm,  0 as wC_Drink,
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
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode X (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		GOTO ResultHandle
	END

	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode V - 即出Process (Preview Mode can select create Record or not)
	Mode '' - For Reporting
	****************************************************/
    --------------------------------------------------------------------------------------
	--SET @pCreateRec ='N'; -- for testing
    --------------------------------------------------------------------------------------
	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' (Start) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

    Declare @sEndDateStr nvarchar(8), @sBase int
    Declare @sNextYearMth nvarchar(6), @sConvertRatio NUMERIC(18,4),  @sDefaultKeeperCodeIn varchar(14), @sCompGrpID nvarchar(50)
	Declare @sCurDateTime datetime2, @sYearMth as nvarchar(6), @sYearMthDay as nvarchar(8)
	Declare @sNotFinished int, @sSettleYearMth varchar(6)
	Declare @sHaveMthEnd varchar(1)
	---
	SET @sCurDateTime =SYSDATETIME()
	SET @sBase = 10000;
	SET @sDeductExpOpt =@pDeductExpOpt
	SET @sCompGrpID = (Select wValue from dbo.mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	set @sEndDateStr=Convert(nvarchar(8), @sCurDateTime, 112)
	SET @sHaveMthEnd = (CASE WHEN (Select Count(*) from dbo.eSettleTran where wAgentCodeIn=@pAgentCodeIn and wYearMth =@sYearMth and wSettleType='M') >0 THEN 'Y' ELSE 'N' END)
	---
	Select @sYear= wYear , @sMonth=wMonth from dbo.mSettlePeriod
			Where wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sCageCodeInMain And @sCurDateTime between wStartDateTime  and wEndDateTime

	Set @sLocationCurrCode = isnull((Select top 1 wCurrCode from dbo.mCompany Where wCompNo=@sDefaultMainCompNo), '')


	-- Adjust Actual transaction by YearMth
	if @pMode != 'V'
	begin
		Select Top 1 @sSettleYearMth=wYear+wMonth from dbo.mSettlePeriod where wCompNo= @pCompNo AND wCageCodeIn = @pCageCodeIn And @pDate between wStartDate and wEndDate

		if ISNULL(@sSettleYearMth,'')=''
		begin
			set @sRtnStatus ='Missing Settle Period Record for transaction Date: ' +convert(varchar(10), @pDate, 105) + ', CompNo=' + cast(@pCompNo as varchar)
			goto ErrorHandle
		end
		else if @sSettleYearMth<>@pYearMth
		begin
			Select Top 1 @pDate=wEndDate from dbo.mSettlePeriod where wCompNo= @pCompNo AND wCageCodeIn = @pCageCodeIn And wYear+wMonth =@pYearMth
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
	Declare @sMainCageCodeIn_Share VARCHAR(14), @sMainCageCodeIn_NonShare VARCHAR(14), @sLastCageCodeIn_Share VARCHAR(14), @sLastCageCodeIn_NonShare VARCHAR(14)
	--- Get Intant Settle Company List And Commission Rate base on Parameter
	insert into #sCompList_Instant (wCompNo, wCommRate, wDrinkRate, wDrinkGrp, wSortSeq, wCommRate_MI)
		Select
			r.wCompNo, max(r.wCommRate), max(r.wDrinkRate),
			max(p.wDrinkGrp), max(p.wSortSeq), max(r.wCommRate_MI)
		from
			#sCompCurrencyLst r
		inner join
			dbo.mCompany p on p.wCompNo =r.wCompNo
		group by
			r.wCompNo

	-- Update showType A to ''
	UPDATE #sCompCurrencyLst
	SET wShowType_Display = ''
	WHERE wShowType_Display = 'A'

	UPDATE #sCompCurrencyLst
	SET wRefNo = ''
	WHERE wRefNo IS NULL

	---------------------------------------------------------------------------------
	Insert into #sRateList (wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wShowType, wSettleCurrCode, wRefNo)
		Select
			wCompNo, 'C' as wRollType, @pAgentCodeIn, @pAgentCodeIn, wCommRate/10000, wDrinkRate/10000, wPlayType, wChipCode, wCurrCode,
			wShowType_Display as wShowType, wSettleCurrCode, ISNULL(wRefNo, '')
		from
			#sCompCurrencyLst
		union all
		Select
			wCompNo, 'MI' as wRollType, @pAgentCodeIn, @pAgentCodeIn, wCommRate_MI/10000, 0 as wDrinkRate, wPlayType, wChipCode, wCurrCode,
			wShowType_Display as wShowType, wSettleCurrCode, ISNULL(wRefNo, '')
		from
			#sCompCurrencyLst

	--------------------------------------------------------------------------------------
	--- Get ShareDrink Comp And Non-ShareDrink Comp
	--SET @sMainCompNo_Share = (SELECT TOP 1 wCompNo From #sLocCompList Where wDrinkGrp=0 And wMain =1 And wStatus='A' And wNotForRolling=0 ORDER BY wCageCodeIn); -- #1
	SELECT TOP 1 @sMainCompNo_Share = wCompNo, @sMainCageCodeIn_Share = wCageCodeIn From #sLocCompList Where wDrinkGrp=0 And wMain =1 And wStatus='A' And wNotForRolling=0 ORDER BY wCageCodeIn -- #1
	if (@sMainCompNo_Share is null) begin
		--SET @sMainCompNo_Share = (Select top 1 wCompNo From #sLocCompList Where wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 Order by wSortSeq, wCageCodeIn); -- #1
		Select top 1 @sMainCompNo_Share = wCompNo, @sMainCageCodeIn_Share = wCageCodeIn From #sLocCompList Where wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 Order by wSortSeq, wCageCodeIn -- #1
	end
	IF (dbo.fnIsOverseaLocation(null, @pLocationGrp)) = 'N' BEGIN
		SET @sMainCompNo_NonShare = 60;
		SET @sMainCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = 60 ORDER BY mc.wCageCodeIn)
	end
	else begin
		--SET @sMainCompNo_NonShare = (Select top 1 wCompNo From #sLocCompList Where wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 Order by wSortSeq, wCageCodeIn); -- #1
		Select top 1 @sMainCompNo_NonShare = wCompNo, @sMainCageCodeIn_NonShare = wCageCodeIn From #sLocCompList Where wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 Order by wSortSeq, wCageCodeIn -- #1
	end
	---
	SET @sLastCompNo_Share = (Select min(wCompNo) From #sLocCompList Where wSortSeq = (Select MAX(wSortSeq) from #sLocCompList Where wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 ))
	SET @sLastCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_Share ORDER BY mc.wCageCodeIn)

	SET @sLastCompNo_NonShare = (Select min(wCompNo) From #sLocCompList Where wSortSeq = (Select MAX(wSortSeq) from #sLocCompList Where wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 ))
	SET @sLastCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_NonShare ORDER BY mc.wCageCodeIn)

	IF (Select count(*) from #sCompList_Instant Where wDrinkGrp = 0) >0 BEGIN
		SET @sLastCompNo_Share = (Select min(wCompNo) From #sCompList_Instant Where wDrinkGrp =0 And wSortSeq = (Select MAX(wSortSeq) from #sCompList_Instant Where wDrinkGrp=0))
		SET @sLastCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_Share ORDER BY mc.wCageCodeIn)

		SET @sMainCompNo_Share = (Select min(wCompNo) From #sCompList_Instant Where wDrinkGrp =0 And wSortSeq = (Select MIN(wSortSeq) from #sCompList_Instant Where wDrinkGrp=0))
		SET @sMainCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sMainCompNo_Share ORDER BY mc.wCageCodeIn)
	END
	IF (Select count(*) from #sCompList_Instant Where wDrinkGrp = 1) >0 BEGIN
		SET @sLastCompNo_NonShare = (Select min(wCompNo) From #sCompList_Instant Where wDrinkGrp =1 And wSortSeq = (Select MAX(wSortSeq) from #sCompList_Instant Where wDrinkGrp=1))
		SET @sLastCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_NonShare ORDER BY mc.wCageCodeIn)

		SET @sMainCompNo_NonShare = (Select min(wCompNo) From #sCompList_Instant Where wDrinkGrp =1 And wSortSeq = (Select MIN(wSortSeq) from #sCompList_Instant Where wDrinkGrp=1))
		SET @sMainCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sMainCompNo_NonShare ORDER BY mc.wCageCodeIn)
	END
	---
	IF @sLastCompNo_Share is null BEGIN
		SET @sLastCompNo_Share = 0
		SET @sLastCageCodeIn_Share = ''
	END
	IF @sLastCompNo_NonShare is null BEGIN
		SET @sLastCompNo_NonShare = 0
		SET @sLastCageCodeIn_NonShare = ''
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

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Setting (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
	--------------------------------------------------------------------------------------
	-- BF Expense
	Insert into #sBFExp (wBFExpRID, wDrinkGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRate, wBFExp, wBFExpSettle, wSettleRID, wLocationGrp,
						 wBFExpShare, wBFExpNonShare, wBFExpShareSettle, wBFExpNonShareSettle, wExpGroup)
		Select e.RowID, lc.wDrinkGrp, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn,  e.wCurrCode, e.wFxRate, (e.wInAmt - isnull(e.wTotSetAmt,0)), 0, 0 as wSettleRID, lc.wLocationGrp,
			(case when lc.wDrinkGrp=0 then (e.wInAmt - isnull(e.wTotSetAmt,0)) else 0 end ) as wBFExpShare,
			(case when lc.wDrinkGrp=1 then (e.wInAmt - isnull(e.wTotSetAmt,0)) else 0 end ) as wBFExpNonShare,
			0 as wBFExpShareSettle, 0 as wBFExpNonShareSettle, isnull(wExpGroup,'')
			From dbo.eBFTran e
				inner join #sLocCompList lc on lc.wCompNo= e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn -- #1
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
				And (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
				And e.wActionType ='' And e.wItemGrp = 'BFEXP' And e.wStatus = 'O'
				And e.wAgentCodeIn=@pAgentCodeIn

	--------------------------------------------
	-- 欠前消費扣減次序: By LocationGrp 韓國 > 柬埔寨 > 澳洲 > 越南 > 馬尼拉 > 澳門
	--------------------------------------
	Update #sBFExp set wDeductPriority = 6 where wLocationGrp ='mac01'
	Update #sBFExp set wDeductPriority = 5 where wLocationGrp in ('philip01', 'philip02')
	Update #sBFExp set wDeductPriority = 4 where wLocationGrp ='viet01'
	UPDATE #sBFExp set wDeductPriority = 3 where wLocationGrp ='aust01'
	Update #sBFExp set wDeductPriority = 2 where wLocationGrp ='camb01'
	Update #sBFExp set wDeductPriority = 1 where wLocationGrp ='kor01'


 --Select * from #sBFExp; return;
/********************/

	-- Expense List (Get All Share, NonShare Expense)
	-- wDeductType = 'X' means use Cash and need not deduct the Drink Quota
	IF @sHaveMthEnd = 'N' BEGIN
		Insert into #sExpList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wCardCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle,
								wExpShareRemain, wExpNonShareRemain, wDrinkGrp, wExpGroup, wSubCard, wFreeExp, wDrinkShareExpirePeriod,
    							wDrinkNonShareExpirePeriod, wAllowToUse,
								wLocationGrp, wCurrCode, wDeductPriority, wRequestAgentCodeIn)
		Select e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, a.wAgentCode, e.wCardCodeIn,
				round(sum((CASE WHEN m.wDrinkGrp = 0 and @pDeductExpOpt in (0,3) THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare,
				round(sum((CASE WHEN m.wDrinkGrp = 1 and @pDeductExpOpt in (1,3) THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare,
				0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wExpShareRemain, 0 as wExpNonShareRemain, m.wDrinkGrp,
				(CASE WHEN e.wExpGroup = 'UO' THEN 'UO'+ wExpType ELSE '' END) as wExpGroup,
				'N' as wSubCard, 'N' as wFreeExp, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,
				'' as wAllowToUse,
				m.wLocationGrp, e.wCurCode, 99, e.wRequestAgentCodeIn
			from dbo.eExpTran e
				inner Join  dbo.mSettlePeriod s on s.wCompNo = e.wCompNo And s.wPeriodCodeIn = e.wPeriodCodeIn
				inner Join #sLocCompList m on m.wCompNo = e.wCompNo AND m.wCageCodeIn = e.wCageCodeIn -- #1
				inner Join mAgent a with (nolock) on a.wAgentCodeIn = e.wAgentCodeIn
				inner join #sCurrList cu on cu.wCurr =e.wCurCode and cu.wToCurr=@sCompCurrCode
			Where e.wAgentCodeIn=@pAgentCodeIn And isnull(e.wDeductType, '') !='X'
				AND s.wYear = @sYear And s.wMonth = @sMonth
				--and e.wAgentCodeIn  not in (Select wAgentCodeIn from dbo.eSettleTran with (nolock) where wAgentCodeIn=@pAgentCodeIn and wLocationGrp=@pLocationGrp and wYearMth =@sYearMth and wSettleType='M')
			Group by e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, a.wAgentCode, e.wCardCodeIn, m.wDrinkGrp,
					(CASE WHEN e.wExpGroup = 'UO' THEN 'UO'+ wExpType ELSE '' END),
					m.wLocationGrp, e.wCurCode, e.wRequestAgentCodeIn

		INSERT INTO #sExpDepositLst	( RowID )
		Select e.RowID
			from dbo.eExpTran e
				inner Join  dbo.mSettlePeriod s on s.wCompNo = e.wCompNo And s.wPeriodCodeIn = e.wPeriodCodeIn
				inner Join #sLocCompList m on m.wCompNo = e.wCompNo AND m.wCageCodeIn = e.wCageCodeIn -- #1
				inner Join mAgent a with (nolock) on a.wAgentCodeIn = e.wAgentCodeIn
				inner join #sCurrList cu on cu.wCurr =e.wCurCode and cu.wToCurr=@sCompCurrCode
			Where e.wAgentCodeIn=@pAgentCodeIn And isnull(e.wDeductType, '') !='X'
				AND s.wYear = @sYear And s.wMonth = @sMonth
				AND e.wIsDeposit = 'Y'
				AND e.wIsDepositDone = 'N'
				AND e.wIsDepositExposed = 'N'
	END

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


	-----------------------------------------------
	-- 消費扣減次序: By LocationGrp 韓國 > 柬埔寨 > 澳洲 > 越南 > 馬尼拉 > 澳門
	--------------------------------------
	Update #sExpList set wDeductPriority = 6 where wLocationGrp ='mac01'
	Update #sExpList set wDeductPriority = 5 where wLocationGrp in ('philip01', 'philip02')
	Update #sExpList set wDeductPriority = 4 where wLocationGrp ='viet01'
	Update #sExpList set wDeductPriority = 3 where wLocationGrp ='aust01'
	Update #sExpList set wDeductPriority = 2 where wLocationGrp ='camb01'
	Update #sExpList set wDeductPriority = 1 where wLocationGrp ='kor01'

	-------------------------------------------------------
	-- Set Rules by LocationGrp (Point)
	-------------------------------------------------------
	;with cteSource as (
		select
			wType,
			wLocationGrp_Source,
				wLocationGrp_Target,
				wCurrCode,
				cast(wPriority	as numeric(18,4)) as wPriority
		from
			dbo.mSettleCurrPrioritySet where wProcessName='INSTANT_SETTLE' and wType ='POINT'
		union all
		select
			wType,
			(case when wLocationGrp_Source='philip02' then 'philip01' else wLocationGrp_Source end ) as wLocationGrp_Source,
			(case when wLocationGrp_Target='philip02' then 'philip01' else wLocationGrp_Target end ) as wLocationGrp_Target,
			wCurrCode,
			cast((wPriority +0.1) as numeric(18,4)) as wPriority
		from
			dbo.mSettleCurrPrioritySet where wProcessName='INSTANT_SETTLE' and wType ='POINT'
					and (wLocationGrp_Source = 'philip02' or wLocationGrp_Target='philip02')
	),ctePrioritySet as (
	select
		wType,
		wLocationGrp_Source,
		wLocationGrp_Target,
		wCurrCode,
		wPriority,
		(case when wLocationGrp_Target='mac01'						then 6
				when wLocationGrp_Target in ('philip01','philip02') then 5
				when wLocationGrp_Target in ('viet01')				then 4
				when wLocationGrp_Target in ('aust01')				then 3
				when wLocationGrp_Target in ('camb01')				then 2
				when wLocationGrp_Target in ('kor01')				then 1
				else 99
			end) as wLocationGrpPriority,
		 --(case when ( (wLocationGrp_Source IN ('mac01', 'viet01', 'philip01', 'philip02') and wLocationGrp_Target IN ('mac01', 'viet01', 'philip01', 'philip02')) or
			--		   wLocationGrp_Source=wLocationGrp_Target ) then 1 else 0.8
			--	end) as wPointRatio
		1 as wPointRatio
	from cteSource
	)
	insert into #sSettleCurrPrioritySet (wType, wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio)
	Select
		wType, wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
	from
		ctePrioritySet order by wLocationGrpPriority, wPriority

	-------------------------------------------------------
	-- Set Rules by LocationGrp (COMM)
	-------------------------------------------------------
	;with cteSource as (
		select
			wType,
			wLocationGrp_Source,
			wLocationGrp_Target,
			wCurrCode,
			cast(wPriority	as numeric(18,4)) as wPriority
		from
			dbo.mSettleCurrPrioritySet where wProcessName='INSTANT_SETTLE' and wType ='COMM'
		union all
		select
			wType,
			(case when wLocationGrp_Source='philip02' then 'philip01' else wLocationGrp_Source end ) as wLocationGrp_Source,
			(case when wLocationGrp_Target='philip02' then 'philip01' else wLocationGrp_Target end ) as wLocationGrp_Target,
			wCurrCode,
			cast((wPriority +0.1) as numeric(18,4)) as wPriority
		from
			dbo.mSettleCurrPrioritySet where wProcessName='INSTANT_SETTLE' and wType ='COMM'
					and (wLocationGrp_Source = 'philip02' or wLocationGrp_Target='philip02')
	),ctePrioritySet as (
	select
		wType,
		wLocationGrp_Source,
		wLocationGrp_Target,
		wCurrCode,
		wPriority,
		(case when wLocationGrp_Target='mac01'						then 6
				when wLocationGrp_Target in ('philip01','philip02') then 5
				when wLocationGrp_Target in ('viet01')				then 4
				when wLocationGrp_Target in ('aust01')				then 3
				when wLocationGrp_Target in ('camb01')				then 2
				when wLocationGrp_Target in ('kor01')				then 1
				else 99
			end) as wLocationGrpPriority,
		1 as wPointRatio
	from cteSource
	)
	insert into #sSettleCurrPrioritySet (wType, wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio)
	Select
		wType, wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
	from
		ctePrioritySet order by wLocationGrpPriority, wPriority

	--select * from #sSettleCurrPrioritySet
	--------------------------------------------------
	-- Preset Rules	for Point
	--------------------------------------------------
	;WITH ctePrioritySet as
		(
		select
			wLocationGrp_Source,
			wLocationGrp_Target,
			wCurrCode,
			wPriority
		from
			dbo.mSettleCurrPrioritySet
		where
			wType='POINT'
			and wProcessName='INSTANT_SETTLE'

		-- Clone Philip01
		union all
		select
			(case when wLocationGrp_Source ='philip02' then 'philip01' else wLocationGrp_Source end) as wLocationGrp_Source,
			(case when wLocationGrp_Target ='philip02' then 'philip01' else wLocationGrp_Target end) as wLocationGrp_Target,
			wCurrCode,
			wPriority
		from
			dbo.mSettleCurrPrioritySet
		where
			wType='POINT'
			and wProcessName='INSTANT_SETTLE'
			and (wLocationGrp_Source ='philip02' or wLocationGrp_Target ='philip02')

		union all
		select
			wLocationGrp_Source, wLocationGrp_Target='philip01',
			wCurrCode,
			wPriority
		from
			dbo.mSettleCurrPrioritySet
		where wProcessName='INSTANT_SETTLE'
			and wLocationGrp_Source='philip02'
			and wLocationGrp_Target='philip02'
			and wtype='POINT'
		union all
		select
			wLocationGrp_Source='philip01', wLocationGrp_Target,
			wCurrCode,
			wPriority
		from
			dbo.mSettleCurrPrioritySet
		where wProcessName='INSTANT_SETTLE'
			and wLocationGrp_Source='philip02'
			and wLocationGrp_Target='philip02'
			and wtype='POINT'

	),
	cteSet as (
		select wLocationGrp_Target as wLocationGrp_Local ,
			wLocationGrp_Source as wLocationGrp_Ext,
			wCurrCode,
			wPriority,
			@sLocationCurrCode as wToCurrCode
		from
			ctePrioritySet
		where
			wLocationGrp_Target =@pLocationGrp
	)
	insert into #sBFDrinkListByLocation (wLocationGrp_Local, wLocationGrp_Ext, wCurrCode, wRatio, wPriority, wToCurrCde)
		Select
			wLocationGrp_Local, wLocationGrp_Ext, wCurrCode, 0.8, wPriority, wToCurrCode
		from
			cteSet


	-- Macau <--> Philipine ratio is 1:1
	update s
		set wRatio = 1
	from
		#sBFDrinkListByLocation s
	where
		(wLocationGrp_Local IN ('mac01', 'viet01', 'philip01', 'philip02', 'camb01') and wLocationGrp_Ext IN ('mac01', 'viet01', 'philip01', 'philip02', 'camb01')) or
		 wLocationGrp_Local=wLocationGrp_Ext



	update b
		set b.wLocation_Ext=c.wLocation
	from
		#sBFDrinkListByLocation b
	inner join
		dbo.mCompany c with (nolock) on c.wLocationGrp=b.wLocationGrp_Ext

	---------------------------------
	-- Preset Rules for Commission
	------------------------------------
		;WITH ctePrioritySet as
		(
		select
			wLocationGrp_Source,
			wLocationGrp_Target,
			wCurrCode,
			wPriority
		from
			dbo.mSettleCurrPrioritySet
		where
			wType='COMM'
			and wProcessName='INSTANT_SETTLE'

		-- Clone Philip01
		union all
		select
			(case when wLocationGrp_Source ='philip02' then 'philip01' else wLocationGrp_Source end) as wLocationGrp_Source,
			(case when wLocationGrp_Target ='philip02' then 'philip01' else wLocationGrp_Target end) as wLocationGrp_Target,
			wCurrCode,
			wPriority
		from
			dbo.mSettleCurrPrioritySet
		where
			wType='COMM'
			and wProcessName='INSTANT_SETTLE'
			and (wLocationGrp_Source ='philip02' or wLocationGrp_Target ='philip02')

		union all
		select
			wLocationGrp_Source, wLocationGrp_Target='philip01',
			wCurrCode,
			wPriority
		from
			dbo.mSettleCurrPrioritySet
		where wProcessName='INSTANT_SETTLE'
			and wLocationGrp_Source='philip02'
			and wLocationGrp_Target='philip02'
			and wtype='COMM'
		union all
		select
			wLocationGrp_Source='philip01', wLocationGrp_Target,
			wCurrCode,
			wPriority
		from
			dbo.mSettleCurrPrioritySet
		where wProcessName='INSTANT_SETTLE'
			and wLocationGrp_Source='philip02'
			and wLocationGrp_Target='philip02'
			and wtype='COMM'
	),
	cteSet as (
		select wLocationGrp_Target as wLocationGrp_Local ,
			wLocationGrp_Source as wLocationGrp_Ext,
			wCurrCode,
			wPriority,
			@sLocationCurrCode as wToCurrCode
		from
			ctePrioritySet
		where
			wLocationGrp_Target =@pLocationGrp
	)
	insert into #sCommListByLocation (wLocationGrp_Local, wLocationGrp_Ext, wCurrCode, wRatio, wPriority, wToCurrCde)
		Select
			wLocationGrp_Local, wLocationGrp_Ext, wCurrCode, 0.8, wPriority, wToCurrCode
		from
			cteSet

	-- Macau <--> Philipine ratio is 1:1
	update s
		set wRatio = 1
	from
		#sCommListByLocation s
	where
		(wLocationGrp_Local IN ('mac01', 'viet01', 'philip01', 'philip02', 'camb01') and wLocationGrp_Ext IN ('mac01', 'viet01', 'philip01', 'philip02', 'camb01')) OR
		 wLocationGrp_Local=wLocationGrp_Ext


	update b
		set b.wLocation_Ext=c.wLocation
	from
		#sCommListByLocation b
	inner join
		dbo.mCompany c with (nolock) on c.wLocationGrp=b.wLocationGrp_Ext

--Test
--select * from #sBFDrinkListByLocation

 --Select * from #sExpList Where wFreeExp='N' Order by wAgentCodeIn, wDrinkGrp; return;
/********************/
	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Get Expense (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	---------------------------------------------------------------------------------
	-- BF Drink
	Insert into #sBFDrinkList (wBFDrinkRID, wLocationGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare,
								wBFDrinkShareSettle, wBFDrinkNonShareSettle,  wBFDRinkShareToCash, wBFDRinkNonShareToCash,
								wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
								wBFDrinkShare_Org, wBFDrinkNonShare_Org, wSettleSeqNo, wCurFxRate, wCurFxRateDivide, wPointType, wPointTypeSeqNo)
		Select e.RowID, (CASE WHEN c.wLocationGrp = 'philip01' THEN 'philip02' ELSE c.wLocationGrp END) AS wLocationGrp,
				(CASE WHEN c.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) as wCompNo,
				(CASE WHEN c.wDrinkGrp = 0 THEN @sMainCageCodeIn_Share ELSE @sMainCageCodeIn_NonShare END) as wCageCodeIn,
				e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
			(((CASE WHEN c.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) ) as wBFShare,
			(((CASE WHEN c.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) ) as wBFNonShare,
			0 ,0, 0,0, c.wDrinkGrp, 0 as wSettleRID,'' as wAllowToUse,
			c.wCurr as wDrinkCurr,
			0 as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio,
			((CASE WHEN c.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
			((CASE WHEN c.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,
			bf.wPriority as wSettleSeqNo,
			cu.wFxRateDaily, cu.wFxRateDivideDaily, isnull(e.wPointType,''),
			(case when e.wPointType ='TELEBET_POINT' then
							1
					when e.wPointType ='MTHINT_POINT' then
							2
				    else
							3
				    end
			)
			from dbo.eBFTran e
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				inner Join #sLocCompList c on c.wCompNo = e.wCompNo	AND c.wCageCodeIn = e.wCageCodeIn -- #1
				inner Join mAgent a with (nolock) on a.wAgentCodeIn = e.wAgentCodeIn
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
				inner join #sCurrList cu on cu.wCurr=e.wCurrCode and cu.wToCurr=@sCompCurrCode
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
				And (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !='' And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
				And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
				And e.wExpirePeriod >= @sYear+@sMonth
				And e.wAgentCodeIn=@pAgentCodeIn
				And c.wLocationSet = @sCurLocationSet

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Get BFTran (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
	----------------------------------------------------------------------------------------------
    -- Rolling
	-- Play A for All Location Group
	IF (@sHaveMthEnd = 'N') BEGIN
		Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRollTypeCode, wTableType , wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType,
							wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wSettleCurrCode)
			Select rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, rd.wTranNo, rr.wRollTypeCode, isnull(t.wTableType,'') as wTableType,
				t.wChipCode,
				t.wCurrCode as wCurr,
				t.wCardCode,
				sum(isnull(rr.wRollRatio,0)) as wRoll, lc.wDrinkGrp,
				0 as wCommRate, 0 as wComm, ISNULL(t.wShowType, ''), isnull(t.wPlayType,''),
				isnull(rd.wIsMthInterestRoll,'N') as wIsMthInterestRoll,
				isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital,
				rd.wFxRate, '' as wRefNoBPlay, rd.wFxRateChip, (case when isnull(t.wTelbSessionID,0)<=0 then null else t.wTranNo end),
				rd.wSettleCurrCode
			From dbo.eRollTranDtl rd WITH (NOLOCK)
				inner join #sLocCompList c on c.wCompNo= rd.wCompNo AND c.wCageCodeIn = rd.wCageCodeIn -- #1
				Left join #sCompList_Instant lc on lc.wCompNo= rd.wCompNo
				inner join  dbo.eRollTran t WITH (NOLOCK) on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
				inner join dbo.eRollTranDtlRatio rr WITH (NOLOCK) on rr.wReferRID = rd.RowID
				inner join #sCompCurrencyLst complst on complst.wCompNo = rd.wCompNo AND complst.wCurrCode = rd.wCurrCode and complst.wPlayType = ISNULL(t.wPlayType,'') 
					AND complst.wChipCode = t.wChipCode AND complst.wShowType_Display = t.wShowType AND complst.wSettleCurrCode = rd.wSettleCurrCode AND complst.wRefNo = ''
			Where rd.wYear = @sYear And rd.wMonth = @sMonth
					And t.wAgentCodeIn = @pAgentCodeIn
					--and st.wAgentCodeIn is null					-- Test skip Month End Checking
					And rr.wRollTypeCode In ('C', 'MI')
					-- 不包括海外 團 轉碼數
					And rd.wTranNo Not in (Select distinct wTranNo from dbo.eRollTranDtlForeign WITH (NOLOCK))
					AND ISNULL(t.wShowType,'') in ('','E')  -- A Play only
					and rd.wCompNo in (Select wCompNo from #sLocCompList)
					and complst.wShowType_Display in ('', 'E')					
				Group by rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''),  t.wCurrCode,
					t.wCardCode, lc.wDrinkGrp, t.wChipCode, ISNULL(t.wShowType, ''), ISNULL(t.wPlayType, ''), isnull(rd.wIsMthInterestRoll,'N'), isnull(rd.wIsLocalCapital,'N'),
					rd.wFxRate, rd.wFxRateChip, (case when isnull(t.wTelbSessionID,0)<=0 then null else t.wTranNo end), rd.wSettleCurrCode
			Having
					sum(isnull(rr.wRollRatio,0)) <>0

			;WITH cteEasy AS (
				SELECT DISTINCT ettieb.wSessionID FROM dbo.eTelebetTranInfo_EasyBet ettieb
				WHERE ettieb.wYearMth = @sYear+@sMonth
			)
			INSERT INTO #sUpdateRollTranLst
					( wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wRollTypeCode, wRolling,
						wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wShowType, wIsEasyBet, wSettleCurrCode )				
			SELECT 
				wCompNo, 
				wCageCodeIn, 
				wTableType, 
				wCardCode, 
				wCurr, 
				wChipCode, 
				wPlayType,
				wRollTypeCode,
				sum(wRolling) as wC_Roll_B_Play,
				wIsMthInterestRoll, 
				wIsLocalCapital, 
				wFxRate, 
				wRefNoBPlay, 
				max(wFxRateChip) as wFxRateChip, 
				wTelbSessionID,
				wShowType,
				CASE WHEN ce.wSessionID IS NULL THEN 'N' ELSE 'Y' END,
				srl.wSettleCurrCode
			FROM #sRollList srl
			LEFT JOIN cteEasy ce
				ON ce.wSessionID = srl.wTelbSessionID
			group by
				wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wRollTypeCode, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wShowType, ce.wSessionID, srl.wSettleCurrCode

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Get Rolltran A (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
	end

	-- Get 好E投 B Play List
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
		AND bps.wSettleCommission > 0

	;WITH cteEasyBetBPlayLst AS (
		SELECT 
			ert.wCompNo, ert.wCageCodeIn, ebpts.wBPlayAgentCodeIn, ertd.wTranNo, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ert.wCardCode, 
			SUM(isnull(ertr.wRollRatio,0)) AS wRolling, lc.wDrinkGrp, sebbpl.wCommRate,	sebbpl.wSettleCommission, ISNULL(ert.wShowType, '') AS wShowType, ISNULL(ert.wPlayType, '') AS wPlayType, isnull(ertd.wIsMthInterestRoll,'N') as wIsMthInterestRoll,
			isnull(ertd.wIsLocalCapital,'N') as wIsLocalCapital, ertd.wFxRate, sebbpl.wRefNo, MAX(ertd.wFxRateChip) AS wFxRateChip, (case when isnull(ert.wTelbSessionID,0)<=0 then null else ert.wTranNo end) AS wTelbSessionID,
			sum((case when ertr.wRollTypeCode='C' then ertr.wRollRatio else 0 end)) as wRoll_C,
			sum((case when ertr.wRollTypeCode='MI' then ertr.wRollRatio else 0 end)) as wRoll_MI,
			ertd.wSettleCurrCode
		FROM #sEasyBetBPlayLst sebbpl
		INNER JOIN dbo.eBPlayTranSettle ebpts WITH (NOLOCK)
			ON ebpts.RowID = sebbpl.RowID
		INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
			ON ert.wTelbSessionID = sebbpl.wSessionID
			AND ert.wCompNo = sebbpl.wCompNo
		INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
			ON ertd.wTranNo = ert.wTranNo
			AND ertd.wYear + ertd.wMonth = @pYearMth
		INNER JOIN dbo.eRollTranDtlRatio ertr WITH (NOLOCK)
			ON ertd.RowID = ertr.wReferRID
		INNER JOIN #sLocCompList lc 
			ON lc.wCompNo= ert.wCompNo 
			AND lc.wCageCodeIn = ert.wCageCodeIn
		Where 
			((ISNULL(ert.wShowType,'') IN ('B') And sebbpl.wSettleCommission<>0) Or ISNULL(ert.wShowType,'')='BX')
		GROUP BY
			ert.wCompNo, ert.wCageCodeIn, ebpts.wBPlayAgentCodeIn, ertd.wTranNo, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ert.wCardCode, 
			lc.wDrinkGrp, sebbpl.wCommRate,	sebbpl.wSettleCommission, ISNULL(ert.wShowType, ''), ISNULL(ert.wPlayType, ''), isnull(ertd.wIsMthInterestRoll,'N'), isnull(ertd.wIsLocalCapital,'N'),
			ertd.wFxRate, sebbpl.wRefNo, (case when isnull(ert.wTelbSessionID,0)<=0 then null else ert.wTranNo end), ertd.wSettleCurrCode
		Having sum(isnull(ertr.wRollRatio,0)) <>0
	)
	INSERT INTO #sEasyBetRollList 
		(wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode, 
		wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, 
		wIsLocalCapital, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wRoll_C, wRoll_MI, wSettleCurrCode)
	SELECT ce.wCompNo, ce.wCageCodeIn, ce.wBPlayAgentCodeIn, ce.wTranNo, ce.wRollTypeCode, ce.wTableType, ce.wChipCode,
			ce.wCurrCode, ce.wCardCode, ce.wRolling, ce.wDrinkGrp, ce.wCommRate, ce.wSettleCommission,
			ce.wShowType, ce.wPlayType, ce.wIsMthInterestRoll, ce.wIsLocalCapital, ce.wFxRate, ce.wRefNo, ce.wFxRateChip,
			ce.wTelbSessionID, ce.wRoll_C, ce.wRoll_MI, ce.wSettleCurrCode
	FROM cteEasyBetBPlayLst ce
	INNER JOIN #sCompCurrencyLst complst 
		ON complst.wCompNo=ce.wCompNo
		AND complst.wCurrCode=ce.wCurrCode 
		AND complst.wPlayType=isnull(ce.wPlayType,'') 
		AND complst.wChipCode=ce.wChipCode 
		AND complst.wShowType_Display=ce.wShowType
		AND complst.wSettleCurrCode = ce.wSettleCurrCode
		AND complst.wRefNo = ''

	-- Get 好E投 Rolling List
	;WITH cteEasyBetBPlayLst AS (
		SELECT 
			ertd.wCompNo, ertd.wCageCodeIn, ebpts.wBPlayAgentCodeIn, ertd.wTranNo, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ert.wCardCode, 
			SUM(isnull(ertr.wRollRatio,0)) AS wRolling, lc.wDrinkGrp, sebbpl.wCommRate,	sebbpl.wSettleCommission, ISNULL(ert.wShowType, '') AS wShowType, ISNULL(ert.wPlayType, '') AS wPlayType, isnull(ertd.wIsMthInterestRoll,'N') as wIsMthInterestRoll,
			isnull(ertd.wIsLocalCapital,'N') as wIsLocalCapital, ertd.wFxRate, sebbpl.wRefNo, MAX(ertd.wFxRateChip) AS wFxRateChip, (case when isnull(ert.wTelbSessionID,0)<=0 then null else ert.wTranNo end) AS wTelbSessionID,
			sum((case when ertr.wRollTypeCode='C' then ertr.wRollRatio else 0 end)) as wRoll_C,
			sum((case when ertr.wRollTypeCode='MI' then ertr.wRollRatio else 0 end)) as wRoll_MI, 
			ertd.wSettleCurrCode
		FROM #sEasyBetBPlayLst sebbpl
		INNER JOIN dbo.eBPlayTranSettle ebpts WITH (NOLOCK)
			ON ebpts.RowID = sebbpl.RowID
		INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
			ON ert.wTelbSessionID = sebbpl.wSessionID
			AND ert.wCompNo = sebbpl.wCompNo
		INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
			ON ertd.wTranNo = ert.wTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertr WITH (NOLOCK)
			ON ertd.RowID = ertr.wReferRID
		INNER JOIN #sLocCompList lc 
			ON lc.wCompNo= ert.wCompNo 
			AND lc.wCageCodeIn = ert.wCageCodeIn
		Where 
			((ISNULL(ert.wShowType,'') IN ('B') And sebbpl.wSettleCommission<>0) Or ISNULL(ert.wShowType,'')='BX')
		GROUP BY
			ertd.wCompNo, ertd.wCageCodeIn, ebpts.wBPlayAgentCodeIn, ertd.wTranNo, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ert.wCardCode, 
			lc.wDrinkGrp, sebbpl.wCommRate,	sebbpl.wSettleCommission, ISNULL(ert.wShowType, ''), ISNULL(ert.wPlayType, ''), isnull(ertd.wIsMthInterestRoll,'N'), isnull(ertd.wIsLocalCapital,'N'),
			ertd.wFxRate, sebbpl.wRefNo, (case when isnull(ert.wTelbSessionID,0)<=0 then null else ert.wTranNo end), ertd.wSettleCurrCode
		Having sum(isnull(ertr.wRollRatio,0)) <>0
	)
	INSERT INTO #sUpdateRollTranLst
					( wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wRollTypeCode, wRolling,
						wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wShowType, wIsEasyBet, wSettleCurrCode )
	SELECT ce.wCompNo, ce.wCageCodeIn, ce.wTableType, ce.wCardCode, ce.wCurrCode, ce.wChipCode, ce.wPlayType,
			ce.wRollTypeCode, ce.wRolling, ce.wIsMthInterestRoll, ce.wIsLocalCapital, ce.wFxRate,
			ce.wRefNo, ce.wFxRateChip, ce.wTelbSessionID, ce.wShowType, 'Y', ce.wSettleCurrCode
	FROM cteEasyBetBPlayLst ce
	INNER JOIN #sCompCurrencyLst complst 
		ON complst.wCompNo=ce.wCompNo
		AND complst.wCurrCode=ce.wCurrCode 
		AND complst.wPlayType=isnull(ce.wPlayType,'') 
		AND complst.wChipCode=ce.wChipCode 
		AND complst.wShowType_Display=ce.wShowType
		AND complst.wSettleCurrCode = ce.wSettleCurrCode
		AND complst.wRefNo = ''

	
	update e set
		e.wCommRate_B_BX=c.wCommRate/10000,
		e.wCommRateMI_B_BX = c.wCommRate_MI/10000
	from
		#sEasyBetRollList e
	inner join
		#sCompCurrencyLst c on
			c.wCompNo =e.wCompNo
			and c.wPlayType=e.wPlayType
			and c.wChipCode =e.wChipCode
			and c.wCurrCode =e.wCurr
			and c.wShowType_Display=e.wShowType
			AND c.wSettleCurrCode = e.wSettleCurrCode
			AND c.wRefNo = ''
	where
		c.wShowType_Display in ('B', 'BG', 'BX')

	update e set wCommission_Agent = wCommRate_B_BX * wRoll_C + wCommRateMI_B_BX * wRoll_MI              -- * wRolling
	from #sEasyBetRollList e

	-- Sum wCommission_Agent by BPlayRefNo, 同一張B單同一個wCommission_Other
	;WITH cteBPlayCommSum AS (
		SELECT
			b.wRefNoBPlay AS wRefNo,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurr,
			b.wChipCode,
			ROUND(SUM(wCommission_Agent), 0) AS wCommission_Agent_Sum
		FROM #sEasyBetRollList b
		GROUP BY 
			b.wRefNoBPlay,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurr,
			b.wChipCode
	)
	update e set wCommission_Other =round(e.wComm - eg.wCommission_Agent_Sum, 0, 1)
	from #sEasyBetRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNoBPlay
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurr = e.wCurr
		AND eg.wChipCode = e.wChipCode
	-----------------------------------------------------


	if isnull((Select count(*) from #sEasyBetRollList where wCommission_Other<0),0)>0
	begin
		set @sRtnStatus=''
		Select @sRtnStatus =COALESCE(@sRtnStatus+',', '') + wRefNoBPlay from #sEasyBetRollList
		set @sRtnStatus=(case when left(@sRtnStatus,1)=',' then right(@sRtnStatus, len(@sRtnStatus)-1) else @sRtnStatus end)
		set @sRtnStatus = N'超過已好E投結算B/BX數佣金: '+ @sRtnStatus
		goto ErrorHandle
	end

	-- Insert into #sRollList after checking
	INSERT INTO #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode, wRolling,
				wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay,
				wRoll_C, wRoll_C_Comm, wRoll_MI, wRoll_MI_Comm, wFxRateChip, wTelbSessionID, wSettleCurrCode )
	SELECT sebrl.wCompNo, sebrl.wCageCodeIn, sebrl.wAgentCodeIn, sebrl.wTranNo, sebrl.wRollTypeCode, sebrl.wTableType,
			sebrl.wChipCode, sebrl.wCurr, sebrl.wCardCode, sebrl.wRolling, sebrl.wDrinkGrp, sebrl.wCommRate, sebrl.wComm,
			sebrl.wShowType, sebrl.wPlayType, sebrl.wIsMthInterestRoll, sebrl.wIsLocalCapital, sebrl.wFxRate,
			sebrl.wRefNoBPlay, sebrl.wRoll_C, sebrl.wRoll_C_Comm, sebrl.wRoll_MI, sebrl.wRoll_MI_Comm, sebrl.wFxRateChip,
			sebrl.wTelbSessionID, sebrl.wSettleCurrCode
	FROM #sEasyBetRollList sebrl


	-- 好E投新Flow Get Rolling (BE)
	;WITH cteEasyBetNewFlowLst AS (
	SELECT e.wCompNo, e.wCageCodeIn, e.wSessionID, e.wYearMth, e.wAgentCodeIn, e.wSettleCurrCode, e.wCommRate, e.wSettleCommission
	FROM eTelebetTranSettle e
	WHERE 
		e.wAgentCodeIn = @pAgentCodeIn
		AND e.wYearMth = @sYear + @sMonth
		AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
		AND ISNULL(e.wSettleInstantTranNo, '') = ''
		AND e.wRollTypeCode IN ('C', 'MI')
	),
	cteRollLst AS (
		SELECT 
			ertd.wCompNo, ertd.wCageCodeIn, ceb.wAgentCodeIn, ertd.wTranNo, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ert.wCardCode, 
			SUM(isnull(ertr.wRollRatio,0)) AS wRolling, lc.wDrinkGrp, ceb.wCommRate, ceb.wSettleCommission, ISNULL(ert.wShowType, '') AS wShowType, ISNULL(ert.wPlayType, '') AS wPlayType, isnull(ertd.wIsMthInterestRoll,'N') as wIsMthInterestRoll,
			isnull(ertd.wIsLocalCapital,'N') as wIsLocalCapital, ertd.wFxRate, '' AS wRefNo, MAX(ertd.wFxRateChip) AS wFxRateChip, ceb.wSessionID AS wTelbSessionID,
			sum((case when ertr.wRollTypeCode='C' then ertr.wRollRatio else 0 end)) as wRoll_C,
			sum((case when ertr.wRollTypeCode='MI' then ertr.wRollRatio else 0 end)) as wRoll_MI,
			ertd.wSettleCurrCode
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
			AND lc.wCageCodeIn = ert.wCageCodeIn
		Where 
			(ISNULL(ert.wShowType,'') = 'BE' And ceb.wSettleCommission<>0)
			AND ertr.wRollTypeCode IN ('C', 'MI')
			AND ertd.wYear + ertd.wMonth = @pYearMth
		GROUP BY
			ertd.wCompNo, ertd.wCageCodeIn, ceb.wAgentCodeIn, ertd.wTranNo, ertr.wRollTypeCode, ert.wTableType, ert.wChipCode, ert.wCurrCode, ert.wCardCode, 
			lc.wDrinkGrp, ceb.wCommRate, ceb.wSettleCommission, ISNULL(ert.wShowType, ''), ISNULL(ert.wPlayType, ''), isnull(ertd.wIsMthInterestRoll,'N'), isnull(ertd.wIsLocalCapital,'N'),
			ertd.wFxRate, ceb.wSessionID, ertd.wSettleCurrCode
		Having sum(isnull(ertr.wRollRatio,0)) <>0
	)
	INSERT INTO #sEasyBetNewFlowList 
		(wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode, 
		wRolling, wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, 
		wIsLocalCapital, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wRoll_C, wRoll_MI, wSettleCurrCode)
	SELECT ce.wCompNo, ce.wCageCodeIn, ce.wAgentCodeIn, ce.wTranNo, ce.wRollTypeCode, ce.wTableType, ce.wChipCode,
			ce.wCurrCode, ce.wCardCode, ce.wRolling, ce.wDrinkGrp, ce.wCommRate, ce.wSettleCommission,
			ce.wShowType, ce.wPlayType, ce.wIsMthInterestRoll, ce.wIsLocalCapital, ce.wFxRate, ce.wRefNo, ce.wFxRateChip,
			ce.wTelbSessionID, ce.wRoll_C, ce.wRoll_MI, ce.wSettleCurrCode
	FROM cteRollLst ce
	INNER JOIN #sCompCurrencyLst complst 
		ON complst.wCompNo=ce.wCompNo
		AND complst.wCurrCode=ce.wCurrCode 
		AND complst.wPlayType=ce.wPlayType
		AND complst.wChipCode=ce.wChipCode 
		AND complst.wShowType_Display=ce.wShowType
		AND complst.wSettleCurrCode = ce.wSettleCurrCode
		AND complst.wRefNo = ''

	update e set
		e.wCommRate_B_BX=c.wCommRate/10000,
		e.wCommRateMI_B_BX = c.wCommRate_MI/10000
	from
		#sEasyBetNewFlowList e
	inner join
		#sCompCurrencyLst c on
			c.wCompNo =e.wCompNo
			and c.wPlayType=e.wPlayType
			and c.wChipCode =e.wChipCode
			and c.wCurrCode =e.wCurr
			and c.wShowType_Display=e.wShowType
			AND c.wSettleCurrCode = e.wSettleCurrCode
			AND c.wRefNo = ''
	where
		c.wShowType_Display in ('BE')

	update e set wCommission_Agent = wCommRate_B_BX * wRoll_C + wCommRateMI_B_BX * wRoll_MI              -- * wRolling
	from #sEasyBetNewFlowList e

	-- Sum wCommission_Agent by wTelbSessionID, 同一個電投no.同一個wCommission_Other
	;WITH cteBPlayCommSum AS (
		SELECT
			b.wTelbSessionID AS wTelbSessionID,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurr,
			b.wChipCode,
			ROUND(SUM(wCommission_Agent), 0) AS wCommission_Agent_Sum
		FROM #sEasyBetNewFlowList b
		GROUP BY 
			b.wTelbSessionID,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurr,
			b.wChipCode
	)
	update e set wCommission_Other =round(e.wComm - eg.wCommission_Agent_Sum, 0, 1)
	from #sEasyBetNewFlowList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wTelbSessionID = e.wTelbSessionID
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurr = e.wCurr
		AND eg.wChipCode = e.wChipCode
	-----------------------------------------------------


	if isnull((Select count(*) from #sEasyBetNewFlowList where wCommission_Other<0),0)>0
	begin
		set @sRtnStatus=''
		Select @sRtnStatus =COALESCE(@sRtnStatus+',', '') + wRefNoBPlay from #sEasyBetRollList
		set @sRtnStatus=(case when left(@sRtnStatus,1)=',' then right(@sRtnStatus, len(@sRtnStatus)-1) else @sRtnStatus end)
		set @sRtnStatus = N'超過已好E投結算佣金: '+ @sRtnStatus
		goto ErrorHandle
	end

	-- Insert into #sRollList after checking
	INSERT INTO #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode, wRolling,
				wDrinkGrp, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay,
				wRoll_C, wRoll_C_Comm, wRoll_MI, wRoll_MI_Comm, wFxRateChip, wTelbSessionID, wSettleCurrCode )
	SELECT sebrl.wCompNo, sebrl.wCageCodeIn, sebrl.wAgentCodeIn, sebrl.wTranNo, sebrl.wRollTypeCode, sebrl.wTableType,
			sebrl.wChipCode, sebrl.wCurr, sebrl.wCardCode, sebrl.wRolling, sebrl.wDrinkGrp, CASE WHEN sebrl.wRoll_C > 0 THEN sebrl.wCommRate_B_BX ELSE sebrl.wCommRateMI_B_BX END AS wCommRate, sebrl.wCommission_Agent,
			sebrl.wShowType, sebrl.wPlayType, sebrl.wIsMthInterestRoll, sebrl.wIsLocalCapital, sebrl.wFxRate,
			sebrl.wRefNoBPlay, sebrl.wRoll_C, sebrl.wRoll_C_Comm, sebrl.wRoll_MI, sebrl.wRoll_MI_Comm, sebrl.wFxRateChip,
			sebrl.wTelbSessionID, sebrl.wSettleCurrCode
	FROM #sEasyBetNewFlowList sebrl

	INSERT INTO #sUpdateRollTranLst
					( wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wRollTypeCode, wRolling,
						wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wShowType, wIsEasyBet, wSettleCurrCode )				
	SELECT 
		wCompNo, 
		wCageCodeIn, 
		wTableType, 
		wCardCode, 
		wCurr, 
		wChipCode, 
		wPlayType,
		wRollTypeCode,
		sum(wRolling) as wC_Roll_B_Play,
		wIsMthInterestRoll, 
		wIsLocalCapital, 
		wFxRate, 
		wRefNoBPlay, 
		max(wFxRateChip) as wFxRateChip, 
		wTelbSessionID,
		wShowType,
		'Y',
		srl.wSettleCurrCode
	FROM #sEasyBetNewFlowList srl
	group by
		wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wRollTypeCode, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wShowType, srl.wSettleCurrCode
	
	-- 好E投新Flow Get Rolling (BE) End


	-- Recal B Play / BX 偷食 Commission
	;with cteBPlaySettle AS
	(
	    SELECT
			bps.RowID, bps.wType
		From eBPlayTranSettle bps
		INNER JOIN dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = bps.wRefNo
		Where bps.wRollTranYearMth = @sYear + @sMonth
			And isnull(bps.wSettleInstantTranNo,'') =''
			AND bps.wType IN ('MTHCOMM', 'POINTPAY')
			AND (ebpt.wAgentCodeIn = @pAgentCodeIn)
	),
	cteBPlaySettleMthComm as (
		Select
			bps.RowID, rt.wTranNo as wRollTranNo, bps.wType, bps.wRefNo
		From eBPlayTranSettle bps
		INNER JOIN cteBPlaySettle cbs
			ON cbs.RowID = bps.RowID
		INNER JOIN eRollTranDtlBPlay rbp WITH (NOLOCK)
			ON rbp.wBPlayTranRefNo = bps.wRefNo
		INNER JOIN eBPlayTranDtl bpd WITH (NOLOCK)
			ON bpd.RowID = rbp.wBPlayTranDtlRID
		inner JOIN eRollTranDtl rd WITH (NOLOCK) on rd.wTranNo = rbp.wTranNo
		inner JOIN eRollTran rt WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
		inner JOIN #sLocCompList lc on lc.wCompNo= rt.wCompNo AND lc.wCageCodeIn = rd.wCageCodeIn
		inner JOIN #sCompCurrencyLst complst on complst.wCompNo=rd.wCompNo and complst.wCurrCode=rd.wCurrCode and complst.wPlayType=isnull(rt.wPlayType,'') 
			AND complst.wChipCode=rt.wChipCode and complst.wShowType_Display=rt.wShowType AND complst.wSettleCurrCode = rt.wSettleCurrCode AND complst.wRefNo = bps.wRefNo
		Left JOIN mAgent m WITH (NOLOCK) on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
		LEFT JOIN #sEasyBetBPlayLst sebbpl ON sebbpl.wRefNo = bps.wRefNo
		Where
			bps.wType IN ('MTHCOMM')
			And isnull(bpd.wCapitalType,'') In ('C','CM')
			And ((ISNULL(rt.wShowType,'') IN ('B', 'BG') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
			And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
			and complst.wShowType_Display in ('B', 'BG','BX')
			AND sebbpl.wRefNo IS NULL
		Group by bps.RowID, rt.wTranNo, bps.wType, bps.wRefNo
	),
	cteBPlaySettle_C_MI as (
		select bps.RowID, rd.wTranNo,
			sum((case when rr.wRollTypeCode='C' then rr.wRollRatio else 0 end)) as wRoll_C,
			sum((case when rr.wRollTypeCode='MI' then rr.wRollRatio else 0 end)) as wRoll_MI
		from
			dbo.eRollTranDtl rd WITH (NOLOCK)
		inner join
			dbo.eRollTranDtlRatio rr WITH (NOLOCK) on rr.wReferRID=rd.RowID
		inner join
			cteBPlaySettleMthComm bps on bps.wRollTranNo=rd.wTranNo
		WHERE
			bps.wType = 'MTHCOMM'
		GROUP by
			bps.RowID, rd.wTranNo
	),
	cteBPlayPointPay AS (
		SELECT
			ebpts.wRefNo, ebpts.wBPlayAgentCodeIn, SUM(ebpts.wSettleDrink) AS wSettleDrink
		FROM dbo.eBPlayTranSettle ebpts
		INNER JOIN cteBPlaySettle bps
			ON bps.RowID = ebpts.RowID
		WHERE
			bps.wType = 'POINTPAY'
		GROUP BY
			ebpts.wRefNo, ebpts.wBPlayAgentCodeIn
	)
	Insert into #sBPlayTranSettle (RowID, wBPlayAgentCodeIn, wSettleCurrCode, wSourceCurrCode, wCommRate, wCapitalCommission, wRefNo,
									wRollTranDtlRID, wRollTranYearMth, wSettleInstantTranNo, wType,
									wCompNo, wCageCodeIn, wLocationGrp, wPlayType, wChipCode, wShowType, wCurrCode, wRolling, wRoll_C, wRoll_MI,
									wCommRate_B_BX, wCommission_Agent, wCommission_Other, wSettleDrink, wAgentCodeIn_Drink)
	Select
		bps.RowID,
		bps.wBPlayAgentCodeIn,
		bps.wSettleCurrCode,
		bp.wSourceCurrCode,
		bp.wCompCommRate,
		bps.wCapitalCommission,
		bps.wRefNo,
		rd.RowID AS wRollTranDtlRID,
		bps.wRollTranYearMth,
		bps.wSettleInstantTranNo,
		bps.wType,
		rt.wCompNo, rt.wCageCodeIn, lc.wLocationGrp, rt.wPlayType, rt.wChipCode, rt.wShowType, rt.wCurrCode, rt.wRolling,
		rr.wRoll_C,
		rr.wRoll_MI,
		0 as wCommRate_B_BX,
		0 as wCommission_Agent,
		0 as wCommission_Other,
		bpp.wSettleDrink,
		(case when rt.wShowType='BX' and isnull(bpp.wSettleDrink,0)>0 then bpp.wBPlayAgentCodeIn else null end)
	From
		eBPlayTranSettle bps
	INNER JOIN eRollTranDtlBPlay rbp WITH (NOLOCK)
		ON rbp.wBPlayTranRefNo = bps.wRefNo
	INNER JOIN eBPlayTran bp WITH (NOLOCK)
		ON bp.wRefNo=bps.wRefNo
	INNER JOIN eRollTranDtl rd WITH (NOLOCK)
		ON rd.wTranNo = rbp.wTranNo
		AND rd.RowID = rbp.wReferRID
	INNER JOIN eRollTran rt WITH (NOLOCK)
		ON rt.wTranNo = rd.wTranNo
	INNER JOIN #sLocCompList lc
		ON lc.wCompNo= rd.wCompNo
		AND lc.wCageCodeIn = rd.wCageCodeIn
	INNER JOIN cteBPlaySettle_C_MI rr
		ON rr.RowID=bps.RowID
		AND rr.wTranNo = rt.wTranNo
	LEFT JOIN cteBPlayPointPay bpp
		ON bpp.wRefNo = bps.wRefNo
	where
		rd.wSettleInstantTranNo = ''
		AND	(rr.wRoll_C<>0 or rr.wRoll_MI<>0)

	update e set
		wAgentCodeIn_Share=(case when e.wShowType='BX' then bpa.wAgentCodeIn else @sInstCardCodeIn end)
		--,wAgentCodeIn_Drink=(case when e.wShowType='BX' and isnull(e.wSettleDrink,0)>0 then bpa.wAgentCodeIn else null end)
	from
		#sBPlayTranSettle e
	inner join eBPlayTran bp
		ON bp.wRefNo=e.wRefNo
	inner join eBPlayTranAgent bpa
		ON bpa.wBPlayTranRID = bp.RowID
	where
		ISNULL(bpa.wAgentCodeIn,'')<>''
		AND bpa.wAgentCodeIn <> e.wBPlayAgentCodeIn


   	update e set
			e.wCommRate_B_BX=c.wCommRate/10000,
			e.wCommRateMI_B_BX = c.wCommRate_MI/10000
		from
			#sBPlayTranSettle e
		inner join
			#sCompCurrencyLst c on
				c.wCompNo =e.wCompNo
				and c.wPlayType=e.wPlayType
				and c.wChipCode =e.wChipCode
				and c.wCurrCode =e.wCurrCode
				and c.wShowType_Display=e.wShowType
				AND c.wSettleCurrCode = e.wSourceCurrCode
				AND c.wRefNo = e.wRefNo
		where
			c.wShowType_Display in ('B', 'BG', 'BX')

	-- Lego Update: 2017-02-15
	-------------------------------------
	update e set wCommission_Agent = wCommRate_B_BX * wRoll_C + wCommRateMI_B_BX * wRoll_MI              -- * wRolling
	from #sBPlayTranSettle e

	-- Sum wCommission_Agent by BPlayRefNo, 同一張B單同一個wCommission_Other
	;WITH cteBPlayCommSum AS (
		SELECT
			wRefNo,
			ROUND(SUM(wCommission_Agent), 0) AS wCommission_Agent_Sum
		FROM #sBPlayTranSettle b
		GROUP BY b.wRefNo
	)
	update e set wCommission_Other =round(e.wCapitalCommission - eg.wCommission_Agent_Sum, 0, 1)
	from #sBPlayTranSettle e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNo
	-----------------------------------------------------


	if isnull((Select count(*) from #sBPlayTranSettle where wCommission_Other<0),0)>0
	begin
		set @sRtnStatus=''
		Select @sRtnStatus =COALESCE(@sRtnStatus+',', '')+wRefNo from #sBPlayTranSettle
		set @sRtnStatus=(case when left(@sRtnStatus,1)=',' then right(@sRtnStatus, len(@sRtnStatus)-1) else @sRtnStatus end)
		set @sRtnStatus = N'超過已結算B/BX數佣金: '+ @sRtnStatus
		goto ErrorHandle
	end

	-- replace the old commission
	update e set
			wCapitalCommission = wCommission_Agent
    from #sBPlayTranSettle e

	-- B Play / BX 偷食
	;With cteBPlayComm as (
	   Select bps.wCompNo, bps.wCageCodeIn, bps.wBPlayAgentCodeIn as wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END) as wRollTypeCode,
		isnull(rt.wTableType,'') as wTableType,
		--isnull(rt.wCustType,'N') as wCustType,
		isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, ebpt.wSourceCurrCode AS wSettleCurrCode, rd.wFxRateChip,
		(bps.wCommRate/100) as wCommRate, SUM(ISNULL(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp,
		isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital,
		rd.wFxRate as wFxRate,
		isnull(rd.wIsMthInterestRoll,'N') as wIsMthInterestRoll,
		isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, isnull(rt.wCardCode,'') as wCardCode,
		rt.wTranNo,
		rt.wRefNoBPlay,
		(case when isnull(rt.wTelbSessionID,0) <=0 then null else rt.wTranNo end) as wTelbSessionID
		From #sBPlayTranSettle bps
			inner join eRollTranDtlBPlay rbp WITH (NOLOCK) on rbp.wBPlayTranRefNo = bps.wRefNo
			inner join eBPlayTranDtl bpd WITH (NOLOCK) on bpd.RowID = rbp.wBPlayTranDtlRID
			INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK) ON ebpt.wRefNo = bps.wRefNo
			inner join eRollTranDtl rd WITH (NOLOCK) on rd.wTranNo = rbp.wTranNo AND rd.RowID = rbp.wReferRID
			INNER join eRollTran rt WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
			inner join #sLocCompList lc on lc.wCompNo= rd.wCompNo AND lc.wCageCodeIn = rd.wCageCodeIn -- #1
			inner join #sCompCurrencyLst complst on complst.wCompNo=rd.wCompNo and complst.wCurrCode=rd.wCurrCode and complst.wPlayType=isnull(rt.wPlayType,'') 
					AND complst.wChipCode=rt.wChipCode and complst.wShowType_Display=rt.wShowType AND complst.wSettleCurrCode = rt.wSettleCurrCode AND complst.wRefNo = rt.wRefNoBPlay
			Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
		Where bps.wRollTranYearMth = @sYear + @sMonth
			And isnull(bps.wSettleInstantTranNo,'') =''
			AND bps.wType='MTHCOMM'
			And ((ISNULL(rt.wShowType,'') IN ('B', 'BG') And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
			And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
			And isnull(bpd.wCapitalType,'') In ('C','CM')
			And complst.wShowType_Display in ('B', 'BG', 'BX')
		Group by bps.wCompNo, bps.wCageCodeIn, bps.wBPlayAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
			isnull(rt.wTableType,''),
			rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, ebpt.wSourceCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp,
			isnull(rd.wIsLocalCapital,'N'), isnull(rd.wIsMthInterestRoll,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
			rt.wTranNo,
			rd.wFxRate,
			rt.wRefNoBPlay,
			(case when isnull(rt.wTelbSessionID,0) <=0 then null else rt.wTranNo end)
	  )
	Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRollTypeCode, wTableType, wPlayType, wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wIsLocalCapital, wIsMthInterestRoll,
								wCommRate, wComm, wShowType, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wSettleCurrCode)
	Select bpc.wCompNo, bpc.wCageCodeIn, bpc.wAgentCodeIn, ertd.wTranNo, bpc.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wCardCode,
			SUM(ertd.wRolling) AS wRollingRollTranDtl,
			bpc.wDrinkGrp, bpc.wIsLocalCapital, bpc.wIsMthInterestRoll,
		 bpc.wCommRate, 0 as wComm, bpc.wShowType, bpc.wFxRate, bpc.wRefNoBPlay, bpc.wFxRateChip, bpc.wTelbSessionID, bpc.wSettleCurrCode
	from cteBPlayComm bpc
	INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK) 
		ON bpc.wTranNo = ertd.wTranNo 
	GROUP BY bpc.wCompNo, bpc.wCageCodeIn, bpc.wAgentCodeIn, ertd.wTranNo, bpc.wRollTypeCode, bpc.wTableType, wPlayType, wChipCode, bpc.wCurr, bpc.wCardCode, bpc.wDrinkGrp,
			bpc.wIsLocalCapital, bpc.wCommRate, bpc.wShowType, bpc.wIsLocalCapital, bpc.wIsMthInterestRoll, bpc.wFxRate, bpc.wRefNoBPlay, bpc.wFxRateChip, bpc.wTelbSessionID, bpc.wSettleCurrCode

	-- Get B數/BX Roll List
	;With cteBPlayComm as (
	   Select rd.wCompNo, rd.wCageCodeIn, bps.wBPlayAgentCodeIn as wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END) as wRollTypeCode,
		isnull(rt.wTableType,'') as wTableType,
		isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, ebpt.wSourceCurrCode AS wSettleCurrCode, rd.wFxRateChip,
		(bps.wCommRate/100) as wCommRate, SUM(ISNULL(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp,
		isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital,
		rd.wFxRate as wFxRate,
		isnull(rd.wIsMthInterestRoll,'N') as wIsMthInterestRoll,
		isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID, isnull(rt.wCardCode,'') as wCardCode,
		rt.wTranNo,
		rt.wRefNoBPlay,
		(case when isnull(rt.wTelbSessionID,0) <=0 then null else rt.wTranNo end) as wTelbSessionID
		From #sBPlayTranSettle bps
			inner join eRollTranDtlBPlay rbp WITH (NOLOCK) on rbp.wBPlayTranRefNo = bps.wRefNo
			inner join eBPlayTranDtl bpd WITH (NOLOCK) on bpd.RowID = rbp.wBPlayTranDtlRID
			INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK) ON ebpt.wRefNo = bps.wRefNo
			inner join eRollTranDtl rd WITH (NOLOCK) on rd.wTranNo = rbp.wTranNo --AND rd.RowID = rbp.wReferRID
			INNER join eRollTran rt WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
			inner join #sLocCompList lc on lc.wCompNo= rd.wCompNo AND lc.wCageCodeIn = rd.wCageCodeIn -- #1
			inner join #sCompCurrencyLst complst on complst.wCompNo=rd.wCompNo and complst.wCurrCode=rd.wCurrCode and complst.wPlayType=isnull(rt.wPlayType,'') 
					AND complst.wChipCode=rt.wChipCode and complst.wShowType_Display=rt.wShowType AND complst.wSettleCurrCode = rt.wSettleCurrCode AND complst.wRefNo = rt.wRefNoBPlay
			Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
		Where bps.wRollTranYearMth = @sYear + @sMonth
			And isnull(bps.wSettleInstantTranNo,'') =''
			AND bps.wType='MTHCOMM'
			And ((ISNULL(rt.wShowType,'') IN ('B', 'BG') And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
			And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
			And isnull(bpd.wCapitalType,'') In ('C','CM')
			And complst.wShowType_Display in ('B', 'BG', 'BX')
		Group by rd.wCompNo, rd.wCageCodeIn, bps.wBPlayAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
			isnull(rt.wTableType,''),
			rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, ebpt.wSourceCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp,
			isnull(rd.wIsLocalCapital,'N'), isnull(rd.wIsMthInterestRoll,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
			rt.wTranNo,
			rd.wFxRate,
			rt.wRefNoBPlay,
			(case when isnull(rt.wTelbSessionID,0) <=0 then null else rt.wTranNo end)
	  )
	INSERT INTO #sUpdateRollTranLst
					( wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wRollTypeCode, wRolling,
						wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wShowType, wIsEasyBet, wSettleCurrCode )
	Select bpc.wCompNo, bpc.wCageCodeIn, bpc.wTableType, bpc.wCardCode, bpc.wCurr, bpc.wChipCode, wPlayType, wRollTypeCode, SUM(ertd.wRolling),
			bpc.wIsMthInterestRoll, bpc.wIsLocalCapital, bpc.wFxRate, bpc.wRefNoBPlay, bpc.wFxRateChip, bpc.wTelbSessionID, bpc.wShowType, 'N', bpc.wSettleCurrCode
	from cteBPlayComm bpc
	INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK) 
		ON bpc.wTranNo = ertd.wTranNo 
		AND ertd.wCompNo = bpc.wCompNo
		AND ertd.wCageCodeIn = bpc.wCageCodeIn
	GROUP BY bpc.wCompNo, bpc.wCageCodeIn, bpc.wTableType, bpc.wCardCode, bpc.wCurr, bpc.wChipCode, wPlayType, wRollTypeCode, 
			bpc.wIsMthInterestRoll, bpc.wIsLocalCapital, bpc.wFxRate, bpc.wRefNoBPlay, bpc.wFxRateChip, bpc.wTelbSessionID, bpc.wShowType, bpc.wSettleCurrCode


	-- 分開B Play Rolling By Roll Type Code
	--  C, MI
	;with cteRollTran as (
		Select
			e.wRefNoBPlay, rt.wTranNo,
			sum((case when rr.wRollTypeCode='C' then  isnull(rr.wRollRatio, 0) else 0 end)) as wRoll_C,
			sum((case when rr.wRollTypeCode='MI' then isnull(rr.wRollRatio, 0) else 0 end)) as wRoll_MI
		from
			#sRollList e
		inner JOIN eRollTran rt WITH (NOLOCK) 
			ON rt.wRefNoBPlay=e.wRefNoBPlay 
			AND rt.wTranNo = e.wTranNo 
			AND rt.wAgentCodeIn=e.wAgentCodeIn
		inner JOIN eRollTranDtl rd WITH (NOLOCK) 
			ON rt.wTranNo=rd.wTranNo 
			AND rd.wAgentCodeIn=e.wAgentCodeIn
		inner JOIN eRollTranDtlRatio rr WITH (NOLOCK) 
		on rr.wReferRID=rd.RowID
		where
			e.wShowType in ('B', 'BG', 'BX')
			and rr.wRollTypeCode in ('C', 'MI')
			AND ISNULL(rd.wSettleInstantTranNo, '') = ''
		group by
			e.wRefNoBPlay, rt.wTranNo
	)
	update e set
		e.wRoll_C=rr.wRoll_C,
		e.wRoll_MI=rr.wRoll_MI
	from
		#sRollList e
	inner join
		cteRollTran rr on rr.wRefNoBPlay=e.wRefNoBPlay AND rr.wTranNo = e.wTranNo

	-- 再更新B Play Commission
	;With cteUpdBPlayComm as (
		Select bps.wCompNo, bps.wCageCodeIn, rd.wTranNo, bps.wBPlayAgentCodeIn as wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END) as wRollTypeCode,
			isnull(rt.wTableType,'') as wTableType,
			isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bps.wSettleCurrCode as wCurr, ebpt.wSourceCurrCode AS wSettleCurrCode, rd.wFxRateChip,
			(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp,
			isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital,
			rd.wFxRate as wFxRate,
			isnull(rd.wIsMthInterestRoll,'N') as wIsMthInterestRoll,
			isnull(rt.wShowType, '') as wShowType, isnull(rt.wCardCode,'') as wCardCode,
			isnull(rt.wRefNoBPlay, '') as wRefNoBPlay
		From #sBPlayTranSettle bps
			inner join eRollTranDtlBPlay rbp WITH (NOLOCK) on rbp.wBPlayTranRefNo = bps.wRefNo AND rbp.wReferRID = bps.wRollTranDtlRID
			inner join eBPlayTranDtl bpd WITH (NOLOCK) on bpd.RowID = rbp.wBPlayTranDtlRID
			INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK) ON ebpt.wRefNo = bps.wRefNo
			inner join eRollTranDtl rd WITH (NOLOCK) on rd.wTranNo = rbp.wTranNo AND rd.RowID = rbp.wReferRID
			inner join eRollTran rt WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
			inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo AND lc.wCageCodeIn = rd.wCageCodeIn -- #1
			inner join #sCompCurrencyLst complst on complst.wCompNo=rd.wCompNo and complst.wCurrCode=rd.wCurrCode and complst.wPlayType=isnull(rt.wPlayType,'') 
					AND complst.wChipCode=rt.wChipCode and complst.wShowType_Display=rt.wShowType AND complst.wSettleCurrCode = rt.wSettleCurrCode AND complst.wRefNo = rt.wRefNoBPlay
			Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
		Where bps.wRollTranYearMth = @sYear + @sMonth
			  And isnull(bps.wSettleInstantTranNo,'') =''
			  AND ISNULL(rd.wSettleInstantTranNo, '') = ''
			  AND bps.wType='MTHCOMM'
			  And ((ISNULL(rt.wShowType,'') IN ('B', 'BG') And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
			  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
			  And isnull(bpd.wCapitalType,'') In ('C','CM')
			  And complst.wShowType_Display in ('B', 'BG', 'BX')
		Group by bps.wCompNo, bps.wCageCodeIn, rd.wTranNo, bps.wBPlayAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
			   isnull(rt.wTableType,''),
			   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, ebpt.wSourceCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp,
			   isnull(rd.wIsLocalCapital,'N'), isnull(rd.wIsMthInterestRoll,'N'), isnull(rt.wShowType, ''), isnull(rt.wCardCode,''), rd.wFxRate, rt.wRefNoBPlay
	)
	update e
		set e.wComm=ROUND(bpc.wComm, 0)
	from #sRollList e
	inner join cteUpdBPlayComm bpc
		ON
				bpc.wCompNo = e.wCompNo
			AND bpc.wCageCodeIn = e.wCageCodeIn
			AND bpc.wTranNo = e.wTranNo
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
			and bpc.wFxRateChip=e.wFxRateChip
			AND bpc.wSettleCurrCode = e.wSettleCurrCode
	where e.wShowType in ('B', 'BG', 'BX')

	-- Calculate each of Type of Rolling by Ratio
	update e set
		e.wRoll_C_Comm= round(((e.wComm * e.wRoll_C)/(e.wRoll_C +e.wRoll_MI)), 4, 0)
	from #sRollList e
	where e.wShowType in ('B', 'BG', 'BX')
			and e.wRolling<>0

	update e set
		e.wRoll_MI_Comm = (e.wComm -  e.wRoll_C_Comm)
	from
		#sRollList e
	where
		e.wShowType in ('B', 'BG', 'BX')
	----------------------------------------------------

	if isnull((Select sum(wComm) from #sRollList where wShowType in ('B', 'BG', 'BX')),0)>0
	begin
		insert into #sBPlaySettleTranRID (wRID)
			Select bps.RowID
				 from #sBPlayTranSettle bps
				 inner join eRollTranDtlBPlay rbp WITH (NOLOCK) on rbp.wBPlayTranRefNo = bps.wRefNo
				 inner join eBPlayTranDtl bpd WITH (NOLOCK) on bpd.RowID = rbp.wBPlayTranDtlRID
				 inner join eRollTranDtl rd WITH (NOLOCK) on rd.wTranNo = rbp.wTranNo
				 inner join eRollTran rt WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
				 inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo AND lc.wCageCodeIn = rd.wCageCodeIn -- #1
				 inner join #sCompCurrencyLst complst on complst.wCompNo=rd.wCompNo and complst.wCurrCode=rd.wCurrCode and complst.wPlayType=rt.wPlayType 
					AND complst.wChipCode=rt.wChipCode and complst.wShowType_Display=rt.wShowType AND complst.wSettleCurrCode = rt.wSettleCurrCode AND complst.wRefNo = bps.wRefNo
				 Left Join mAgent m WITH (NOLOCK) on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
				Where bps.wRollTranYearMth = @sYear + @sMonth
				  And isnull(bps.wSettleInstantTranNo,'') =''
				  AND bps.wType='MTHCOMM'
				  And isnull(bpd.wCapitalType,'') In ('C','CM')
				  And ((ISNULL(rt.wShowType,'') IN ('B', 'BG') And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
				  And ( bps.wBPlayAgentCodeIn = @pAgentCodeIn)
				  And complst.wShowType_Display in ('B', 'BG', 'BX')
				Group by  bps.RowID, bpd.wCageCodeIn, bpd.wCompNo, bps.wBPlayAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
				   isnull(rt.wTableType,''),
				   rt.wChipCode, isnull(rt.wPlayType,'') , bps.wSettleCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp,
				   isnull(rd.wIsLocalCapital,'N'), isnull(rd.wIsMthInterestRoll,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID, isnull(rt.wCardCode,''),
				   rd.wFxRate

		-- Get need update POINTPAY RowID
		;WITH ctePointPayRefNo AS (
			SELECT
				ebpts.wRefNo
			FROM dbo.eBPlayTranSettle ebpts
			INNER JOIN #sBPlaySettleTranRID cm
				ON cm.wRID = ebpts.RowID
		)
		insert into #sBPlaySettleTranRID (wRID)
		SELECT
			ebpts.RowID
		FROM dbo.eBPlayTranSettle ebpts
		INNER JOIN ctePointPayRefNo pprn
			ON pprn.wRefNo = ebpts.wRefNo
		WHERE
			ebpts.wType IN ('POINTPAY', 'LVLMTHCOMM', 'REWARDS')
			AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''

		-- no use ?
		Select @sBPlaySettleRIDLst =COALESCE(@sBPlaySettleRIDLst+ ',', '')+cast(wRID as varchar) from #sBPlaySettleTranRID
		set @sBPlaySettleRIDLst =isnull(@sBPlaySettleRIDLst,'')

		--SELECT '#sBPlaySettleTranRID', * FROM #sBPlaySettleTranRID

		-- 再新重整 Roll Type Code
		update e set
			wRollTypeCode=''
		from
			#sRollList e
		where
			e.wShowType in ('B', 'BG', 'BX')

		-- 分開變為Detail
		Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRollTypeCode, wTableType, wPlayType, wChipCode, wCurr, wCardCode, wRolling, wDrinkGrp, wIsLocalCapital, wIsMthInterestRoll,
								wCommRate, wComm, wShowType, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wSettleCurrCode)
			Select
				wCompNo, wCageCodeIn, wAgentCodeIn, e.wTranNo, 'C' as wRollTypeCode, wTableType, wPlayType, wChipCode, wCurr, wCardCode, e.wRoll_C as wRolling, wDrinkGrp, wIsLocalCapital, wIsMthInterestRoll,
								wCommRate, e.wRoll_C_Comm as wComm, wShowType, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, e.wSettleCurrCode
			from
				#sRollList e
			where
				e.wShowType in ('B', 'BG', 'BX')
				and e.wRoll_C<>0

			union all
			Select
				wCompNo, wCageCodeIn, wAgentCodeIn, e.wTranNo, 'MI' as wRollTypeCode, wTableType, wPlayType, wChipCode, wCurr, wCardCode, e.wRoll_MI as wRolling, wDrinkGrp, wIsLocalCapital, wIsMthInterestRoll,
								wCommRate, e.wRoll_MI_Comm as wComm, wShowType, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, e.wSettleCurrCode
			from
				#sRollList e
			where
				e.wShowType in ('B', 'BG', 'BX')
				and e.wRoll_MI<>0

		-- Remove Old
		delete from #sRollList where wRollTypeCode='' and wShowType in ('B', 'BG', 'BX')
	END
    
	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Get RollTran EasyBet (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
	---------------------------------------------------------------------
	-- Check B Play Instant Card
	if @pCreateRec ='Y' and isnull(@pInstantCardCodeInBPlay,'')=''
			and isnull((Select count(*) from #sRollList where wShowType in ('B', 'BG', 'BX') and wComm<>0),0)>0
	begin
		set @sRtnStatus ='Missing  B Play Instant Card'
		goto ErrorHandle
	end
	--
	--Select * from #sRollList
	-----------------------------------------------------
	update r set wDrinkGrp=c.wDrinkGrp
	from #sRollList r
	inner join #sLocCompList c on c.wCompNo=r.wCompNo AND c.wCageCodeIn = r.wCageCodeIn -- #1

	IF (
		SELECT TOP 1 COUNT(*) OVER () FROM #sRollList srl
		GROUP BY 
			srl.wCompNo, 
			srl.wCageCodeIn,
			srl.wAgentCodeIn, 
			srl.wRollTypeCode, 
			srl.wChipCode, 
			srl.wCurr, 
			srl.wPlayType, 
			srl.wIsMthInterestRoll, 
			srl.wIsLocalCapital, 
			srl.wFxRate, 
			srl.wFxRateChip,
			srl.wSettleCurrCode
		HAVING SUM(srl.wRolling) < 0) > 0 BEGIN
		-- Temp Fix For COD1 COD2 Start
		;WITH cteNeedUpdateRolling AS (
			SELECT srl.wCompNo, 				
				srl.wCageCodeIn,
				srl.wAgentCodeIn, 
				srl.wRollTypeCode, 
				srl.wChipCode, 
				srl.wCurr, 
				srl.wPlayType, 
				srl.wIsMthInterestRoll, 
				srl.wIsLocalCapital, 
				srl.wFxRate, 
				srl.wFxRateChip,
				srl.wSettleCurrCode
			FROM #sRollList srl
			GROUP BY 
				srl.wCompNo, 
				srl.wCageCodeIn,
				srl.wAgentCodeIn, 
				srl.wRollTypeCode, 
				srl.wChipCode, 
				srl.wCurr, 
				srl.wPlayType, 
				srl.wIsMthInterestRoll, 
				srl.wIsLocalCapital, 
				srl.wFxRate, 
				srl.wFxRateChip,
				srl.wSettleCurrCode
			HAVING SUM(srl.wRolling) < 0
		)
		SELECT c.* 
		INTO #sTmpUpdateRollingLst
		FROM #sRollList c
		INNER JOIN cteNeedUpdateRolling cr
			ON cr.wCompNo = c.wCompNo
			AND cr.wCageCodeIn = c.wCageCodeIn
			AND cr.wAgentCodeIn = c.wAgentCodeIn
			AND cr.wRollTypeCode = c.wRollTypeCode
			AND cr.wChipCode = c.wChipCode
			AND cr.wCurr = c.wCurr
			AND cr.wPlayType = c.wPlayType
			AND cr.wIsMthInterestRoll = c.wIsMthInterestRoll
			AND cr.wIsLocalCapital = c.wIsLocalCapital
			AND cr.wFxRate = c.wFxRate
			AND cr.wFxRateChip = c.wFxRateChip
			AND cr.wSettleCurrCode = c.wSettleCurrCode
		WHERE wRolling < 0


		;WITH cteRoll AS (
			SELECT * FROM #sRollList srl
			WHERE srl.wRolling > 0
		)	
		SELECT sturl.* 
		INTO #sTmpUpdateLst
		FROM #sRollList c
		INNER JOIN cteRoll cr
			ON cr.wCompNo = c.wCompNo
			AND cr.wAgentCodeIn = c.wAgentCodeIn
			AND cr.wTranNo = c.wTranNo
			AND cr.wRollTypeCode = c.wRollTypeCode
			AND cr.wChipCode = c.wChipCode
			AND cr.wCurr = c.wCurr
			AND cr.wPlayType = c.wPlayType
			AND cr.wIsMthInterestRoll = c.wIsMthInterestRoll
			AND cr.wIsLocalCapital = c.wIsLocalCapital
			AND cr.wFxRate = c.wFxRate
			AND cr.wFxRateChip = c.wFxRateChip
			AND cr.wRolling = c.wRolling
			AND cr.wSettleCurrCode = c.wSettleCurrCode
		LEFT JOIN #sTmpUpdateRollingLst sturl
			ON sturl.wCompNo = c.wCompNo
			AND sturl.wAgentCodeIn = c.wAgentCodeIn
			AND sturl.wTranNo = c.wTranNo
			AND sturl.wRollTypeCode = c.wRollTypeCode
			AND sturl.wChipCode = c.wChipCode
			AND sturl.wCurr = c.wCurr
			AND sturl.wPlayType = c.wPlayType
			AND sturl.wIsMthInterestRoll = c.wIsMthInterestRoll
			AND sturl.wIsLocalCapital = c.wIsLocalCapital
			AND sturl.wFxRate = c.wFxRate
			AND sturl.wFxRateChip = c.wFxRateChip
			AND sturl.wSettleCurrCode = c.wSettleCurrCode
		WHERE 
			c.wCageCodeIn != sturl.wCageCodeIn

		;WITH cteRoll AS (
			SELECT * FROM #sRollList srl
			WHERE srl.wRolling > 0
		)
		UPDATE c SET c.wRolling = c.wRolling + ISNULL(sturl.wRolling, 0)
		FROM #sRollList c
		INNER JOIN cteRoll cr
			ON cr.wCompNo = c.wCompNo
			AND cr.wAgentCodeIn = c.wAgentCodeIn
			AND cr.wTranNo = c.wTranNo
			AND cr.wRollTypeCode = c.wRollTypeCode
			AND cr.wChipCode = c.wChipCode
			AND cr.wCurr = c.wCurr
			AND cr.wPlayType = c.wPlayType
			AND cr.wIsMthInterestRoll = c.wIsMthInterestRoll
			AND cr.wIsLocalCapital = c.wIsLocalCapital
			AND cr.wFxRate = c.wFxRate
			AND cr.wFxRateChip = c.wFxRateChip
			AND cr.wRolling = c.wRolling
			AND cr.wSettleCurrCode = c.wSettleCurrCode
		LEFT JOIN #sTmpUpdateRollingLst sturl
			ON sturl.wCompNo = c.wCompNo
			AND sturl.wAgentCodeIn = c.wAgentCodeIn
			AND sturl.wTranNo = c.wTranNo
			AND sturl.wRollTypeCode = c.wRollTypeCode
			AND sturl.wChipCode = c.wChipCode
			AND sturl.wCurr = c.wCurr
			AND sturl.wPlayType = c.wPlayType
			AND sturl.wIsMthInterestRoll = c.wIsMthInterestRoll
			AND sturl.wIsLocalCapital = c.wIsLocalCapital
			AND sturl.wFxRate = c.wFxRate
			AND sturl.wFxRateChip = c.wFxRateChip
			AND sturl.wSettleCurrCode = c.wSettleCurrCode
		WHERE 
			c.wCageCodeIn != sturl.wCageCodeIn

		;WITH cteRoll AS (
			SELECT * FROM #sRollList srl
			WHERE srl.wRolling > 0
		)
		UPDATE c SET c.wRolling = c.wRolling - ISNULL(sturl.wRolling, 0)
		FROM #sRollList c
		INNER JOIN #sTmpUpdateLst sturl
			ON sturl.wCompNo = c.wCompNo
			AND sturl.wCageCodeIn = c.wCageCodeIn
			AND sturl.wAgentCodeIn = c.wAgentCodeIn
			AND sturl.wTranNo = c.wTranNo
			AND sturl.wRollTypeCode = c.wRollTypeCode
			AND sturl.wChipCode = c.wChipCode
			AND sturl.wCurr = c.wCurr
			AND sturl.wPlayType = c.wPlayType
			AND sturl.wIsMthInterestRoll = c.wIsMthInterestRoll
			AND sturl.wIsLocalCapital = c.wIsLocalCapital
			AND sturl.wFxRate = c.wFxRate
			AND sturl.wFxRateChip = c.wFxRateChip
			AND sturl.wRolling = c.wRolling
			AND sturl.wSettleCurrCode = c.wSettleCurrCode
		-- End

		--DELETE r 
		--FROM #sRollList r
		--WHERE wRolling = 0
	END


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
							  And v.wType = 'I' And v.wCompNo = @sDefaultMainCompNo AND v.wCageCodeIn = @sCageCodeInMain And v.wRollTypeCode = 'C'
							  And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn
				Group by c.wAgentCodeIn, v.wSettleCurrCode

		-- if oversea, need to find the Real Expense base on Settle CurrCode (no use now, all expense need not calculate using currency ratio)
		Update e Set wSettleCurrCode = v.wSettleCurrCode,
					 wExpShare = e.wExpShare,
					 wExpNonShare = e.wExpNonShare
			From #sExpList e
				inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode from dbo.eSettleItemSetV2 v
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							  And v.wType = 'I' And v.wCompNo = @sDefaultMainCompNo AND v.wCageCodeIn = @sCageCodeInMain And v.wRollTypeCode = 'C'
							  And wSettleCurrCode is not null) v
					on e.wAgentCodeIn = v.wagentCodeIn
	---- if oversea is Y, then Add Macau 共用 drink to list

	END
	/*---------------------------------------------
	  -- 用其他區 BF 積分 去扣減Expense, 但有條件
	*/------------------------------------------------------
	IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') BEGIN
		Insert into #sBFDrinkList (wBFDrinkRID, wLocationGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare,
									wBFDrinkShareSettle, wBFDrinkNonShareSettle,  wBFDRinkShareToCash, wBFDRinkNonShareToCash,
									wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
									wBFDrinkShare_Org, wBFDrinkNonShare_Org, wSettleSeqNo, wCurFxRate, wCurFxRateDivide, wPointType, wPointTypeSeqNo)
			Select e.RowID, lc.wLocationGrp, (CASE WHEN lc.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) as wCompNo,
					(CASE WHEN lc.wDrinkGrp = 0 THEN @sMainCageCodeIn_Share ELSE @sMainCageCodeIn_NonShare END) as wCageCodeIn,
					e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
					round((CASE WHEN lc.wDrinkGrp = 0 THEN (isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0)) ELSE 0 END) , 4, 1) as wBFDrinkShare,
					round((CASE WHEN lc.wDrinkGrp = 1 THEN (isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0)) ELSE 0 END) , 4, 1) as wBFDrinkNonShare,
					0 ,0, 0,0, lc.wDrinkGrp, 0 as wSettleRID,'' as wAllowToUse,
					lc.wCurrCode as wDrinkCurr, 1 as wGlobalUse,
					curr.wFxRateDaily as wPointFxRate, bf.wRatio as wDeductRatio,
					((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
					((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,
					bf.wPriority as wSettleSeqNo,
					1, 1, isnull(e.wPointType,''),
					(case when e.wPointType ='TELEBET_POINT' then
								1
					  when e.wPointType ='MTHINT_POINT' then
								2
				      else
								3
				      end
					)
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
					inner join #sCurrList curr on curr.wCurr = e.wCurrCode and curr.wToCurr=@sCompCurrCode
					inner Join #sLocCompList comp on comp.wCompNo = e.wCompNo AND comp.wCageCodeIn = e.wCageCodeIn -- #1
				Where  
					(m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
					And (isnull(e.wSettleTranNo,'') ='' or (isnull(e.wSettleTranNo,'') !=''And m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
					And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
					And e.wExpirePeriod >= @sYear+@sMonth
					And e.wAgentCodeIn=@pAgentCodeIn
					AND curr.wToCurr=@sCompCurrCode
					and comp.wLocationSet !=@sCurLocationSet    -- 要其他區積分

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
		END


/********************/

-- select * from #sRateList Order by wAgentCodeIn, wCompNo

/********************/
	declare @sCountRateSet int
	-- Commission List Dtl of Normal Rolling

	Insert into #sCommListDtl (wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode,
								wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
								wRolling, wCommRate, wDrinkRate,
								wCommOrg,
								wDrinkShareOrg,
								wDrinkNonShareOrg,
								wComm,
								wDrinkShare,
								wDrinkNonShare,
								wDrinkGrp, wIsBonus, wBonusType, wCondition, wRollTranNo,
								wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wPlayType, wShowType,
								wC_Roll_A_Play, wC_Roll_B_Play, wC_Roll_BX_Play,
								wComm_A_Play, wComm_B_Play, wComm_BX_Play,
								wCommCurrToLocal_Org, wComm_A_Play_Org, wComm_B_Play_Org, wComm_BX_Play_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay,
								wMI_Roll_A_Play, wMI_Roll_B_Play, wMI_Roll_BX_Play, wFxRateChip, wTelbSessionID)
		Select r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode,
				@sLocationCurrCode as wCurrCodeLocal,
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDaily END),0)) as wFxRateCurrToLocal,
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivideDaily END),0)) as wFxRateDivideCurrToLocal,
				sum(r.wRolling), max(isnull(ra.wCommRate,0)), max(isnull(ra.wDrinkRate,0)),
				sum((case when r.wShowType in ('', 'E') then (r.wRolling * r.wFxRateChip * ra.wCommRate) else r.wComm end)) as wCommOrg,
				sum((CASE WHEN m.wDrinkGrp = 0 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling * r.wFxRateChip ELSE 0 END)) as wDrinkShareOrg,
				sum((CASE WHEN m.wDrinkGrp = 1 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling * r.wFxRateChip ELSE 0 END)) as wDrinkNonShareOrg,
				round(sum((case when r.wShowType in ('', 'E') then (r.wRolling * r.wFxRateChip * ra.wCommRate) else r.wComm end))/ 
					CASE WHEN r.wIsLocalCapital = 'Y' THEN isnull(max(cu.wFxRateDivideDaily),1) ELSE isnull(max(cu.wFxRateDivide),1) END,0) as wComm,

				round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling * r.wFxRateChip ELSE 0 END)) * isnull(max(ra.wDrinkRate),0))
						 * isnull(max(cu.wFxRateDaily),1) / isnull(max(cu.wFxRateDivideDaily),1),0) as wDrinkShare,
				round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling * r.wFxRateChip ELSE 0 END)) * isnull(max(ra.wDrinkRate),0))
						 * isnull(max(cu.wFxRateDaily),1) / isnull(max(cu.wFxRateDivideDaily),1),0) as wDrinkNonShare,
				r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
				r.wSettleCurrCode, 
				CASE WHEN r.wIsLocalCapital = 'Y' THEN isnull(max(cu.wFxRateDaily),1) ELSE isnull(max(cu.wFxRate),1) END as wFxRateCurrToHKD, 
				CASE WHEN r.wIsLocalCapital = 'Y' THEN isnull(max(cu.wFxRateDivideDaily),1) ELSE isnull(max(cu.wFxRateDivide),1) END as wFxRateDivideCurrToHKD, 
				r.wPlayType, r.wShowType,
				sum((case when r.wShowType in ('', 'E') and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_A_Play,
				sum((case when r.wShowType IN ('B', 'BG', 'BE') and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_B_Play,
				sum((case when r.wShowType='BX' and r.wRollTypeCode='C' then r.wRolling else 0 end)) as wC_Roll_BX_Play,
				round(sum((case when r.wShowType in ('', 'E') then (r.wRolling * r.wFxRateChip * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_A_Play,
				round(sum((case when r.wShowType IN ('B', 'BG', 'BE') then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_B_Play,
				round(sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1),0) as wComm_BX_Play,
				sum((case when r.wShowType in ('', 'E') then (r.wRolling * r.wFxRateChip * ra.wCommRate) else r.wComm end))/ isnull(max(cu.wFxRateDivideDaily),1) as wCommCurrToLocal_Org,
				sum((case when r.wShowType in ('', 'E') then (r.wRolling * r.wFxRateChip * ra.wCommRate) else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_A_Play_Org,
				sum((case when r.wShowType IN ('B', 'BG', 'BE') then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_B_Play_Org,
				sum((case when r.wShowType='BX' then r.wComm else 0 end))/ isnull(max(cu.wFxRateDivideDaily),1) as wComm_BX_Play_Org,
				r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRate, r.wRefNoBPlay,
				sum((case when r.wShowType in ('', 'E') and r.wRollTypeCode='MI' then r.wRolling else 0 end)) as wMI_Roll_A_Play,
				sum((case when r.wShowType IN ('B', 'BG', 'BE') and r.wRollTypeCode='MI'  then r.wRolling else 0 end)) as wMI_Roll_B_Play,
				sum((case when r.wShowType='BX' and r.wRollTypeCode='MI' then r.wRolling else 0 end)) as wMI_Roll_BX_Play,
				r.wFxRateChip,
				r.wTelbSessionID
			From #sRollList r
			inner  Join #sRateList ra on r.wCompNo=ra.wCompNo										
										And r.wRollTypeCode=ra.wRollTypeCode
										And r.wAgentCodeIn=ra.wAgentCodeIn
										And isnull(ra.wType,'')=''
										and ra.wCurrCode=r.wCurr
										and ra.wChipCode=r.wChipCode
										and ra.wPlayType=r.wPlayType
										and ra.wShowType=r.wShowType
										AND ra.wSettleCurrCode = r.wSettleCurrCode
										AND ra.wRefNo = r.wRefNoBPlay
			inner Join #sLocCompList m on m.wCompNo = r.wCompNo	AND m.wCageCodeIn = r.wCageCodeIn -- #1
			Left Join #sCurrList cu on cu.wCurr = r.wCurr and cu.wToCurr =r.wSettleCurrCode
			Group by r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, r.wCardCode, r.wDrinkGrp, r.wChipCode,
						r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRate, r.wRefNoBPlay, r.wPlayType, r.wShowType, r.wFxRateChip, r.wTelbSessionID, r.wSettleCurrCode

			-- Checking Commission Setting Missing for Rolling
			set @sCountRateSet=isnull((Select count(*)
										from #sRollList r
											left  Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode
														And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')='' AND ra.wSettleCurrCode = r.wSettleCurrCode AND ra.wRefNo = r.wRefNoBPlay
											where ra.wRowId is null),0)
			if @sCountRateSet>0
			begin
				set @sRtnStatus ='Commission Setting Missing for Rolling'
				goto ErrorHandle
			end

	-- Update HKD Settle's FxRate when there is HKD record
	--Update cd Set wSettleCurrCode='HKD', wFxRateCurrToHKD=isnull(cu.wFxRateDaily, 1), wFxRateDivideCurrToHKD=isnull(cu.wFxRateDivideDaily, 1)
	--	From #sCommListDtl cd
	--		Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = cd.wAgentCodeIn
	--		inner Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'


	--IF @sPaidByHKD ='Y'
	--BEGIN
	--	Update cd Set wSettleCurrCode='HKD', wFxRateCurrToHKD=1, wFxRateDivideCurrToHKD=1
	--		From #sCommListDtl cd
	--			Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = cd.wAgentCodeIn
	--		where cd.wCurrCodeLocal=@sLocationCurrCode and cd.wCurr ='HKD'
	--END

	-- Check if any Currcode fxrate Missing

	SET @sMissCurrFxRate = isnull((Select top 1 wCurr from #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0), '')
	IF @sMissCurrFxRate != '' BEGIN
		set @sRtnStatus ='Missing Exchange Rate of Currency'
		goto ErrorHandle
	END

/********************/
	-- Commission List
	Insert into #sCommList (wCompNo, wCageCodeIn, wAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode,
							wRolling,
							wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg,
							wComm, wDrinkShare,wDrinkNonShare,
							wCommExpSettle,	wCommBFExpSettle, wCommPenaltySettle,
    						wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShare_NegativeRemain, wDrinkNonShare_NegativeRemain,
    						wDrinkToCash, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkGrp,
							wAllowToUse,
							wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
							wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommCurrToLocal_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID)
				Select r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode,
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
						sum(r.wCommCurrToLocal_Org) as wCommCurrToLocal_Org, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
						max(r.wFxRateChip) as wFxRateChip,
						r.wTelbSessionID
					From #sCommListDtl r
					Where r.wAgentCodeIn is not null
					Group by r.wCompNo, r.wCageCodeIn, r.wDrinkGrp, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wChipCode, r.wCurr, r.wCardCode, r.wCurrCodeLocal,
							 r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD,
							 r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID


--Select * from #sCommListDtl;
--select * from #sCommList order by wAgentCodeIn;return;
/********************/

	---------------------------------------------------------------------------------
	-- Add Record which have (BF Drink, Exp) but no Rolling
	if (@pMode <>'')
		begin
			Insert into #sCommList (wCompNo, wCageCodeIn, wAgentCodeIn, wRollTypeCode, wTableType, wChipCode, wCurr, wCardCode,
							wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
							wRolling, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg,
							wComm, wDrinkShare,wDrinkNonShare,
							wCommExpSettle,	wCommBFExpSettle, wCommPenaltySettle,
    						wDrinkShareSettle, wDrinkNonShareSettle,
							wDrinkShare_NegativeRemain, wDrinkNonShare_NegativeRemain,
    						wDrinkToCash, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod,
							wDrinkGrp, wAllowToUse,
							wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommCurrToLocal_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID)
				Select b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn , 'C' as wRollTypeCode, '' as wTableType, '' as wChipCode, @sLocationCurrCode as wCurrCode, '' as wCardCode,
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
						'' as wRefNoBPlay,
						1 as wFxRateChip,
						null as wTelbSessionID
				From
					(Select distinct wCompNo, wCageCodeIn, wAgentCodeIn From #sBFDrinkList
						union all
					 Select distinct wCompNo, wCageCodeIn, wAgentCodeIn From #sExpList) as b
					Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = b.wAgentCodeIn
					Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = @sLocationCurrCode And cu.wToCurr = 'HKD'
					Left Join #sCommList r on r.wAgentCodeIn=b.wAgentCodeIn
				Where r.wAgentCodeIn is null
		end

	--Update LocationGrp
	update c set
		c.wLocationGrp =lc.wLocationGrp
	from
		#sCommList c
	inner join
		#sLocCompList lc on lc.wCompNo=c.wCompNo AND lc.wCageCodeIn = c.wCageCodeIn -- #1

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Get Commission (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	----------------------------------------------------------
	-- 地區扣減先後次序:  Macau > Philiplines > Australia > Korea
	---------------------------------------------------------
	declare @slocLocationGrp_Source varchar(15), @slocLocationGrp_Target varchar(15)
	declare @slocCurrCode varchar(3), @slocPriority numeric(18, 4), @slocLocationGrpPriority numeric(18, 4), @slocPointRatio numeric(18, 4)



	--------------------------------------------------------------------------------------
	/***************************************************
	Step 01 -> negative Card Expense Clear positive card Expense
	****************************************************/
	-- Process  negative Card Expense Clear positive card Expense
	Declare @sGExpRid bigint, @sGExpCompNo INT, @sGExpCageCodeIn VARCHAR(14), @sGExpAgentCodeIn varchar(14), @sGExpShare NUMERIC(18,4), @sGExpNonShare NUMERIC(18,4)
	Declare @sExpRid bigint, @sExpCompNo int, @sExpCageCodeIn VARCHAR(14), @sExpAgentCodeIn varchar(14), @sExpShare NUMERIC(18,4)
	Declare @sExpNonShare NUMERIC(18,4), @sExpDrinkGrp int
	Declare @sGExpShareRemain NUMERIC(18,4), @sGExpNonShareRemain NUMERIC(18,4), @sGExpDrinkGrp int
	---
	Declare @sGLocationGrp varchar(15), @sGCurrCode varchar(3), @sGExpLocationGrp varchar(15), @sGExpCurrCode varchar(3)
	Declare @sGFxRate numeric(12,6), @sGDeductRatio numeric(18, 4)

	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE gexp_cursor CURSOR FOR
			with cteExp as (
				SELECT wAgentCodeIn, wDrinkGrp
					From #sExpList
				Where wFreeExp='N' And wExpGroup ='UOE' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					and wLocationGrp= @slocLocationGrp_Target
				Group by wAgentCodeIn, wDrinkGrp
			)
			SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wExpShare - b.wExpShareSettle),
					(b.wExpNonShare - b.wExpNonShareSettle), b.wDrinkGrp, b.wLocationGrp, b.wCurrCode
				From
					#sExpList b
				inner join
					cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp
				Where b.wFreeExp='N' And wExpGroup = 'UOE' And round(b.wExpShare+ b.wExpNonShare- b.wExpShareSettle- b.wExpNonShareSettle,0)<0
					and b.wLocationGrp=@slocLocationGrp_Source

		OPEN gexp_cursor;
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sGExpShareRemain = @sGExpShare * -1;
			Set @sGExpNonShareRemain = @sGExpNonShare * -1;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wExpShare - wExpShareSettle),
						(wExpNonShare - wExpNonShareSettle),
						e.wDrinkGrp, e.wLocationGrp, e.wCurrCode
					From #sExpList e
					Where wFreeExp='N' And wExpGroup = 'UOE' And wAgentCodeIn = @sGExpAgentCodeIn And wDrinkGrp = @sGExpDrinkGrp
						  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
						  and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate =wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sGExpShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sGExpShareRemain >= ((@sExpShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;
						Update #sExpList Set wExpShareSettle = wExpShareSettle + (((@sExpShare * -1) / @sGFxRate)/@sGDeductRatio) Where wRID = @sGExpRid;
						--select 1, @sExpShare, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = @sGExpShareRemain - ((@sExpShare / @sGFxRate)/@sGDeductRatio);
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sGExpShareRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sExpList Set wExpShareSettle = wExpShareSettle +(@sGExpShareRemain * -1) Where wRID = @sGExpRid;
						--select 2, @sGExpShareRemain, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = 0;
					END
				END
				---
				IF (@sGExpNonShareRemain > 0 And @sExpNonShare > 0)
				BEGIN
					IF (@sGExpNonShareRemain >= ((@sExpNonShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (((@sExpNonShare*-1) / @sGFxRate)/@sGDeductRatio) Where wRID = @sGExpRid;
						--Select 3, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = @sGExpNonShareRemain - ((@sExpNonShare / @sGFxRate)/@sGDeductRatio);
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + ((@sGExpNonShareRemain * @sGFxRate) * @sGDeductRatio)  Where wRID = @sExpRid;
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sGExpNonShareRemain*-1) Where wRID = @sGExpRid;
						--Select 4, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = 0;
					END
				END

				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE gexp_cursor;
		DEALLOCATE gexp_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


-- Select * from #sExpList  Order by wAgentCodeIn; return;
/********************/
	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Calc Card Expense (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	--------------------------------------------------------------------------------------
	/***************************************************
	Step 02 -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
	****************************************************/
	-- Process Free Expense (送Expense)	(Settle use negative value)
	-- use negative deduct ExpGroup='' (deduct 飛房)
	---
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE gexp_cursor CURSOR FOR
			WITH cteExp as (
				SELECT wAgentCodeIn, wDrinkGrp
					From #sExpList
				Where wFreeExp='N' And wExpGroup != 'UOE' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					and wLocationGrp= @slocLocationGrp_Target
				Group by wAgentCodeIn, wDrinkGrp
			)
			SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wExpShare - b.wExpShareSettle),
					(b.wExpNonShare - b.wExpNonShareSettle), b.wDrinkGrp, b.wLocationGrp, b.wCurrCode
				From
					#sExpList b
				inner join
					cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp
				Where b.wFreeExp='Y' And round(b.wExpShare+ b.wExpNonShare- b.wExpShareSettle- b.wExpNonShareSettle,0)<0
					and b.wLocationGrp=@slocLocationGrp_Source

		OPEN gexp_cursor;
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sGExpShareRemain = @sGExpShare * -1;
			Set @sGExpNonShareRemain = @sGExpNonShare * -1;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wExpShare - wExpShareSettle),
						(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp , e.wLocationGrp, e.wCurrCode
					From #sExpList e
					Where wFreeExp='N' And wExpGroup != 'UOE' And wAgentCodeIn = @sGExpAgentCodeIn And wDrinkGrp = @sGExpDrinkGrp
						  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
						  and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sGExpShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sGExpShareRemain >= ((@sExpShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sExpShare * -1) / @sGFxRate/@sGDeductRatio) Where wRID = @sGExpRid;
						--select 1, @sExpShare, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = @sGExpShareRemain - ((@sExpShare / @sGFxRate)/@sGDeductRatio);
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sGExpShareRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sExpList Set wExpShareSettle = wExpShareSettle +(@sGExpShareRemain * -1) Where wRID = @sGExpRid;
						--select 2, @sGExpShareRemain, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = 0;
					END
				END
				---
				IF (@sGExpNonShareRemain > 0 And @sExpNonShare > 0)
				BEGIN
					IF (@sGExpNonShareRemain >= ((@sExpNonShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (((@sExpNonShare*-1) / @sGFxRate)/@sGDeductRatio) Where wRID = @sGExpRid;
						--Select 3, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = @sGExpNonShareRemain - ((@sExpNonShare / @sGFxRate)/@sGDeductRatio);
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + ((@sGExpNonShareRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sGExpNonShareRemain*-1) Where wRID = @sGExpRid;
						--Select 4, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = 0;
					END
				END

				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE gexp_cursor;
		DEALLOCATE gexp_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


--Select * from #sExpList Where wExpNonShareSettle <>0 Or wExpShareSettle<>0 Order by wAgentCodeIn; return;
/********************/

	/***************************************************
	-- Step 02.1 -> Use BF Drink - 去扣 >> 前欠消費(Normal BF Expense)
	****************************************************/
	declare @sBfDrinkShareRemain NUMERIC(18,4), @sBFDrinkNonShareRemain NUMERIC(18,4)
	Declare @sBfDrinkShare NUMERIC(18,4), @sBfDrinkNonShare NUMERIC(18,4)
	declare @sBfDrinkAgentCodeIn varchar(14)
	Declare @sBfDrinkGrp int, @sBfDrinkRid bigint
	Declare @sBfDrinkCompNo INT, @sBfDrinkCageCodeIn VARCHAR(14)
	Declare @sBFDrinkFxRate NUMERIC(12, 6), @sBFDrinkDeductRatio NUMERIC(18, 4)

	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE bfdk_cursor CURSOR FOR
			with cteBFExp as (
				SELECT
					wAgentCodeIn, wDrinkGrp
				From
					#sBFExp e
				Where
					round(e.wBFExp - e.wBFExpSettle,0) >0
					and isnull(e.wExpGroup,'')=''
					and wLocationGrp= @slocLocationGrp_Target
				GROUP by wAgentCodeIn, wDrinkGrp
			)
			SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wBFDrinkShare - b.wBFDrinkShareSettle),
					(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), b.wDrinkGrp , b.wPointFxRate, b.wDeductRatio, b.wLocationGrp, b.wCurrCode
			From
				#sBFDrinkList b
			inner join
				cteBFExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where
				round(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) >0
				and b.wLocationGrp=@slocLocationGrp_Source
			Order by
				b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sBfDrinkShareRemain = @sBFDrinkShare;
			Set @sBFDrinkNonShareRemain = @sBFDrinkNonShare;

			DECLARE bfexp_cursor CURSOR FOR

				SELECT
					e.wRID, e.wCompNo, e.wCageCodeIn,
					e.wAgentCodeIn,
					(e.wBFExpShare - e.wBFExpShareSettle),
					(e.wBFExpNonShare -e.wBFExpNonShareSettle),
					e.wDrinkGrp , e.wLocationGrp, e.wCurrCode
				From
					#sBFExp e
				Where
					round(e.wBFExp - e.wBFExpSettle,0) >0
					And isnull(e.wExpGroup,'')=''
					And e.wAgentCodeIn = @sBfDrinkAgentCodeIn And wDrinkGrp = @sBfDrinkGrp
				order by
					wDeductPriority
			OPEN bfexp_cursor;
			FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;

				-- Convert 欠前消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio


				IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sBfDrinkShareRemain >= ((@sExpShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + @sExpShare Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sBfDrinkRid;
						SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - ((@sExpShare / @sGFxRate)/@sGDeductRatio)

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'BFExpDeductByDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, ((@sExpShare / @sGFxRate)/@sGDeductRatio), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sExpShare,  0
					END
					ELSE
					BEGIN
						Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + ((@sBfDrinkShareRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain Where wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'BFExpDeductByDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, @sBfDrinkShareRemain, 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sBfDrinkShareRemain * @sGFxRate) * @sGDeductRatio),0

						SET @sBfDrinkShareRemain = 0;
					END
				END
				---
				IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0)
				BEGIN

					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sBFExp Set wBFExpNonShareSettle = wBFExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + ((@sExpNonShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sBfDrinkRid;
						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain -  ((@sExpNonShare / @sGFxRate)/@sGDeductRatio);
						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'BFExpDeductByDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, 0, ((@sExpNonShare / @sGFxRate)/@sGDeductRatio),
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, 0,  @sExpNonShare
					END
					ELSE
					BEGIN
						Update #sBFExp Set wBFExpNonShareSettle = wBFExpNonShareSettle + ((@sBFDrinkNonShareRemain * @sGFxRate)* @sGDeductRatio) Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sBfDrinkRid;
						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'BFExpDeductByDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, 0, @sBFDrinkNonShareRemain,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, 0,  ((@sBFDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio)
						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE bfexp_cursor;
			DEALLOCATE bfexp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	-- Update Settled Expense
	update #sBFExp set wBFExpSettle=(wBFExpShareSettle+wBFExpNonShareSettle)

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Calc Free Expense (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time


	/***************************************************
	-- Step 02.2 -> Use Free Exp - 去扣 >> 前欠消費(Normal BF Expense)
	****************************************************/
	declare @sNegExpShareRemain NUMERIC(18,4), @sNegExpNonShareRemain NUMERIC(18,4)
	Declare @sNegExpShare NUMERIC(18,4), @sNegExpNonShare NUMERIC(18,4)
	declare @sNegExpAgentCodeIn varchar(14)
	Declare @sNegExpDrinkGrp int, @sNegExpRid bigint
	Declare @sNegExpCompNo INT, @sNegExpCageCodeIn VARCHAR(14)


	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE bfdk_cursor CURSOR FOR
			SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wExpShare - b.wExpShareSettle),
					(b.wExpNonShare - b.wExpNonShareSettle), b.wDrinkGrp, b.wLocationGrp, b.wCurrCode
				From
					#sExpList b				
				Where b.wFreeExp='Y' AND wExpGroup != 'UOE' And round(b.wExpShare+ b.wExpNonShare- b.wExpShareSettle- b.wExpNonShareSettle,0)<0
					and b.wLocationGrp=@slocLocationGrp_Source
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sNegExpRid, @sNegExpCompNo, @sNegExpCageCodeIn, @sNegExpAgentCodeIn, @sNegExpShare, @sNegExpNonShare, @sNegExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sNegExpShareRemain = @sNegExpShare;
			Set @sNegExpNonShareRemain = @sNegExpNonShare;

			DECLARE bfexp_cursor CURSOR FOR

				SELECT
					e.wRID, e.wCompNo, e.wCageCodeIn,
					e.wAgentCodeIn,
					(e.wBFExpShare - e.wBFExpShareSettle),
					(e.wBFExpNonShare -e.wBFExpNonShareSettle),
					e.wDrinkGrp , e.wLocationGrp, e.wCurrCode
				From
					#sBFExp e
				Where
					round(e.wBFExp - e.wBFExpSettle,0) >0
					And isnull(e.wExpGroup,'')=''
					And e.wAgentCodeIn = @sNegExpAgentCodeIn And wDrinkGrp = @sNegExpDrinkGrp
				order by
					wDeductPriority
			OPEN bfexp_cursor;
			FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sNegExpShareRemain + @sNegExpNonShareRemain = 0) BREAK;

				-- Convert 欠前消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode

				IF (@sNegExpShareRemain < 0 And @sExpShare > 0)
				BEGIN
					IF ((@sNegExpShareRemain * -1) >= (@sExpShare / @sGFxRate))
					BEGIN
						Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + @sExpShare Where wRID = @sExpRid;
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sExpShare / @sGFxRate)) Where wRID = @sNegExpRid;
						SET @sNegExpShareRemain = @sNegExpShareRemain - ((@sExpShare / @sGFxRate))

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						Select 'BFExpDeductByExp', @sNegExpRid, @sGLocationGrp, @sGCurrCode, ((@sExpShare / @sGFxRate)), 0,
								@sExpRid, @sGExpLocationGrp, @sGFxRate, 1, @sGExpCurrCode, @sExpShare,  0
					END
					ELSE
					BEGIN
						Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle - ((@sNegExpShareRemain * @sGFxRate)) Where wRID = @sExpRid;
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sNegExpShareRemain Where wRID = @sNegExpRid;

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						Select 'BFExpDeductByExp', @sNegExpRid, @sGLocationGrp, @sGCurrCode, @sNegExpShareRemain * -1, 0,
								@sExpRid, @sGExpLocationGrp, @sGFxRate, 1, @sGExpCurrCode, (@sNegExpShareRemain * @sGFxRate * -1),0

						SET @sNegExpShareRemain = 0;
					END
				END
				---
				IF (@sNegExpNonShareRemain < 0 And @sExpNonShare > 0)
				BEGIN

					IF (@sNegExpNonShareRemain <= (@sExpNonShare / @sGFxRate))
					BEGIN
						Update #sBFExp Set wBFExpNonShareSettle = wBFExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sExpNonShare / @sGFxRate) Where wRID = @sNegExpRid;
						SET @sNegExpNonShareRemain = @sNegExpNonShareRemain - (@sExpNonShare / @sGFxRate);
						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						Select 'BFExpDeductByExp', @sNegExpRid, @sGLocationGrp, @sGCurrCode, 0, (@sExpNonShare / @sGFxRate),
								@sExpRid, @sGExpLocationGrp, @sGFxRate, 1, @sGExpCurrCode, 0, @sExpNonShare
					END
					ELSE
					BEGIN
						Update #sBFExp Set wBFExpNonShareSettle = wBFExpNonShareSettle - (@sNegExpNonShareRemain * @sGFxRate) Where wRID = @sExpRid;
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sNegExpNonShareRemain Where wRID = @sNegExpRid;
						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						Select 'BFExpDeductByExp', @sNegExpRid, @sGLocationGrp, @sGCurrCode, 0, @sNegExpNonShareRemain * -1,
								@sExpRid, @sGExpLocationGrp, @sGFxRate, 1, @sGExpCurrCode, 0, (@sNegExpNonShareRemain * @sGFxRate * -1)

						SET @sNegExpNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE bfexp_cursor;
			DEALLOCATE bfexp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sNegExpRid, @sNegExpCompNo, @sNegExpCageCodeIn, @sNegExpAgentCodeIn, @sNegExpShare, @sNegExpNonShare, @sNegExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	update #sBFExp set wBFExpSettle=(wBFExpShareSettle+wBFExpNonShareSettle)
	--------------------------------------------------------------------------------------
	/***************************************************
	Step 03 -> BF Drink - Current Negative Drink
			-> BF Drink - normal expense
	****************************************************/
	-- Process BF Drink Deduct (deduct 飛房first)


	-- Process BF Drink Deduct (deduct Current Negative Drink base on Negative Rolling)
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp
			From #sCommList b
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn,(b.wBFDrinkShare - b.wBFDrinkShareSettle),
				(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), b.wDrinkGrp
			From #sBFDrinkList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) >0
			Order by b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBfDrinkShareRemain = @sBFDrinkShare;
		Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
		-----
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1,
					(wDrinkNonShare - wDrinkNonShareSettle) * -1, e.wDrinkGrp
				From #sCommList e
				Where e.wAgentCodeIn = @sBfDrinkAgentCodeIn
					  And round(e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle,0)< 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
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

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;

	---------------------------------------------------------------------------------
	--Step 03.1
	-- 用BF 積分扣 當月消費
	-- Process BF Drink Deduct (deduct 飛房first)
	------------------------------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN

		DECLARE bfdk_cursor CURSOR FOR
			with cteExp as (
				SELECT wAgentCodeIn, wDrinkGrp
					From #sExpList
				Where wFreeExp='N' And (wExpGroup != 'UOE') And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					and wLocationGrp= @slocLocationGrp_Target
				Group by wAgentCodeIn, wDrinkGrp
			)
			SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn,(b.wBFDrinkShare - b.wBFDrinkShareSettle),
					(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), b.wDrinkGrp , b.wPointFxRate, b.wDeductRatio, b.wLocationGrp, b.wCurrCode
			From
				#sBFDrinkList b
			inner join
				cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) >0
					and b.wLocationGrp=@slocLocationGrp_Source
			Order by
				b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sBfDrinkShareRemain = @sBFDrinkShare;
			Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wExpShare - wExpShareSettle), (wExpNonShare - wExpNonShareSettle),
						e.wDrinkGrp , e.wLocationGrp, e.wCurrCode
					From
						#sExpList e
					Where
						wFreeExp='N' And (wExpGroup != 'UOE' ) And wAgentCodeIn = @sBfDrinkAgentCodeIn And wDrinkGrp = @sBfDrinkGrp
							And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
							and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;


				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio


				IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sBfDrinkShareRemain >= ((@sExpShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sBfDrinkRid;
						SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - ((@sExpShare / @sGFxRate)/@sGDeductRatio)

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDeductByDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, ((@sExpShare / @sGFxRate)/@sGDeductRatio), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sExpShare,  0
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sBfDrinkShareRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain Where wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDeductByDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, @sBfDrinkShareRemain, 0,
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  ((@sBfDrinkShareRemain * @sGFxRate) * @sGDeductRatio),  0

						SET @sBfDrinkShareRemain = 0;
					END
				END
				---
				IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0)
				BEGIN

					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + ((@sExpNonShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDeductByDrink' , @sBfDrinkRid,  @sGLocationGrp, @sGCurrCode, 0, ((@sExpNonShare / @sGFxRate)/@sGDeductRatio),
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode, 0,  @sExpNonShare

						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - ((@sExpNonShare / @sGFxRate)/@sGDeductRatio);
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + ((@sBFDrinkNonShareRemain * @sGFxRate)* @sGDeductRatio) Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID,wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDeductByDrink' , @sBfDrinkRid,  @sGLocationGrp, @sGCurrCode, 0, @sBFDrinkNonShareRemain,
									@sExpRid, @sGExpLocationGrp, @sGFxRate,  @sGDeductRatio, @sGExpCurrCode, 0, ((@sBFDrinkNonShareRemain * @sGFxRate)* @sGDeductRatio)

						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;



--Test
--Select * from #sCurrList where wCurr in ('HKD','CNY')
--Select * from #sBFDrinkList;
--Select * from #sCommList;
--Select * from #sExpList; -- return

/********************/

	----------------------------------------------
	-- Step 03.2 -> deduct Non-Share Expense by BF Share-Drink if nothing BF Non-Shrink
	-- [如永利積分不足以支付, 永利消費, 會用BF 共用積分扣減 不共用消費]
	-----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE bfdk_cursor CURSOR FOR
			with cteExp as (
				SELECT wAgentCodeIn, wDrinkGrp
					From #sExpList
				Where	wFreeExp='N'
						And (wExpGroup != 'UOE')
						And (wExpNonShare - wExpNonShareSettle) > 0
						And wDrinkGrp=1
						and wLocationGrp= @slocLocationGrp_Target
				Group by wAgentCodeIn, wDrinkGrp
			)
			SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn,
					(b.wBFDrinkShare - b.wBFDrinkShareSettle),
					1 as wDrinkGrp,
					b.wPointFxRate,
					b.wDeductRatio, b.wLocationGrp, b.wCurrCode
				From
					#sBFDrinkList b
				inner join
					cteExp e on e.wAgentCodeIn=b.wAgentCodeIn
				Where
					round(b.wBFDrinkShare - b.wBFDrinkShareSettle, 0) >0
					and b.wDrinkGrp=0    -- Share Grp
					and b.wLocationGrp=@slocLocationGrp_Source
				Order by
					b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wExpNonShare - wExpNonShareSettle),
					   e.wDrinkGrp , e.wLocationGrp, e.wCurrCode
					From #sExpList e
					Where wFreeExp='N' And (wExpGroup != 'UOE' ) And wAgentCodeIn = @sBfDrinkAgentCodeIn And wDrinkGrp = @sBfDrinkGrp
						  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
						  and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sBFDrinkNonShareRemain = 0) BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0)
				BEGIN
					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare / @sGFxRate)/@sGDeductRatio) )
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpNonShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDedByBFShareDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, ((@sExpNonShare / @sGFxRate)/@sGDeductRatio), 0,
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode, 0, @sExpNonShare

						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - ((@sExpNonShare / @sGFxRate)/@sGDeductRatio);
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + ((@sBFDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBFDrinkNonShareRemain Where wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDedByBFShareDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, @sBFDrinkNonShareRemain, 0,
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode, 0,  ((@sBFDrinkNonShareRemain * @sGFxRate)* @sGDeductRatio)


						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	--Test
	--select * from #sBFDrinkList
	--select * from #sExpList
	----------------------------------------------
	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Calc BF Drink (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	---------------------------------------------------------------------------------
	/***************************************************
	step 04
			-> Now It will be set to Zero (不可使用當月食津)
			-> Current Drink - Current Negative Drink
			-> Current Drink - normal expense
	****************************************************/
	Declare @sDrinkRid bigint, @sDrinkCompNo INT, @sDrinkCageCodeIn VARCHAR(14), @sDrinkAgentCodeIn varchar(14), @sDrinkShare NUMERIC(18,4), @sDrinkNonShare NUMERIC(18,4)
	Declare @sDrinkShareRemain NUMERIC(18,4), @sDrinkNonShareRemain NUMERIC(18,4), @sDrinkGrp int
	-- Process Cur Drink Deduct (deduct Current Negative Drink base on Negative Rolling)
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp
			From #sCommList b
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wDrinkShare -b.wDrinkShareSettle),
				(b.wDrinkNonShare - b.wDrinkNonShareSettle), b.wDrinkGrp
			From #sCommList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)>0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkCageCodeIn, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sDrinkShareRemain = @sDrinkShare;
		Set @sDrinkNonShareRemain = @sDrinkNonShare;
		-----
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1,
					(wDrinkNonShare - wDrinkNonShareSettle) * -1, e.wDrinkGrp
				From #sCommList e
				Where e.wAgentCodeIn = @sDrinkAgentCodeIn
					  And round(e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle,0)< 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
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

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		------
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkCageCodeIn, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;

	---------------------------------------------------------------------------------
	-- Process Cur Drink Deduct (deduct 飛房first)
	-- 因mAgent.wElitMember ='Royality' 會在澳門 得到積分
	------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE dk_cursor CURSOR FOR
			with cteExp as (
				SELECT wAgentCodeIn, wDrinkGrp
					From #sExpList
				Where wFreeExp='N' And (wExpGroup != 'UOE' ) And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					and wLocationGrp= @slocLocationGrp_Target
				Group by wAgentCodeIn, wDrinkGrp
			)
			SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wDrinkShare -b.wDrinkShareSettle),
					(b.wDrinkNonShare - b.wDrinkNonShareSettle), b.wDrinkGrp, b.wLocationGrp, b.wCurr
			From
				#sCommList b
			inner join
				cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)>0
				and b.wLocationGrp=@slocLocationGrp_Source
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkCageCodeIn, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare;
			Set @sDrinkNonShareRemain = @sDrinkNonShare;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wExpShare - wExpShareSettle), (wExpNonShare - wExpNonShareSettle),
					   e.wDrinkGrp , e.wLocationGrp, e.wCurrCode
					From #sExpList e
					Where wFreeExp='N' And (wExpGroup != 'UOE') And wAgentCodeIn = @sDrinkAgentCodeIn And wDrinkGrp = @sDrinkGrp
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
						and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain + @sDrinkNonShareRemain = 0) BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sDrinkShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sDrinkShareRemain >= ((@sExpShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;
						Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle+  ((@sExpShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sDrinkRid;
						SET @sDrinkShareRemain = @sDrinkShareRemain - ((@sExpShare / @sGFxRate)/@sGDeductRatio)

						-- add Detail Settlement List (Current Drink)
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDedByCurDrink' , @sDrinkRid, @sGLocationGrp, @sGCurrCode, ((@sExpShare / @sGFxRate)/@sGDeductRatio), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sExpShare,  0
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShareRemain Where wRID = @sDrinkRid;

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDedByCurDrink' , @sDrinkRid, @sGLocationGrp, @sGCurrCode, @sBfDrinkShareRemain, 0,
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  ((@sDrinkShareRemain * @sGFxRate) * @sGDeductRatio),  0

						SET @sDrinkShareRemain = 0;
					END
				END
				---
				IF (@sDrinkNonShareRemain > 0 And @sExpNonShare > 0)
				BEGIN
					IF (@sDrinkNonShareRemain >= (@sExpNonShare / @sGFxRate / @sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + ((@sExpNonShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sDrinkRid;

							-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDedByCurDrink' , @sDrinkRid, @sGLocationGrp, @sGCurrCode, 0, ((@sExpNonShare / @sGFxRate)/@sGDeductRatio),
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode, 0,  @sExpNonShare

						SET @sDrinkNonShareRemain = @sDrinkNonShareRemain - ((@sExpNonShare / @sGFxRate)/@sGDeductRatio);
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + ((@sDrinkNonShareRemain * @sGFxRate)* @sGDeductRatio) Where wRID = @sExpRid;
						Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle  + @sDrinkNonShareRemain Where wRID = @sDrinkRid;

						-- add Detail Settlement List (Curr Drink)
						insert into #sExpSettleDtlList (wType, wRefRID,wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpDedByCurDrink' , @sDrinkRid, @sGLocationGrp, @sGCurrCode, 0, @sDrinkNonShareRemain,
									@sExpRid, @sGExpLocationGrp, @sGFxRate,  @sGDeductRatio, @sGExpCurrCode, 0, ((@sDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio)


						SET @sDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkCageCodeIn, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;
--Select * from #sExpList --Where wExpNonShareSettle > 0 or wExpShareSettle >0
--Select * from #sCommList Where wDrinkNonShareSettle <>0 or wDrinkShareSettle <> 0
/********************/

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;	
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Calc Current Drink (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	---------------------------------------------------------------------------------
	/***************************************************
	step 05 -> Clear Remain Free Drink
	****************************************************/
	----- No Current Drink at Instant Settle
	----- if have free expense then clear (no remain free expense can change to drink at Instant Settle)
	Insert into #sSettleSet
		Select wCompNo, s.wCageCodeIn, '',
			(case when isnull(@sEliteMember,'')='' then 0 else @sEliteDrinkPeriod end) as wDrinkPeriod,
			'O' from dbo.eSettleItemSetV2 s
			Where s.wRollTypeCode ='C' And s.wType='D'
			And (wEffectYearMth <= @sYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @sYearMth))
			And wLineGrp=@pLineGrp


	Update c Set wDrinkShareExpirePeriod = Convert(nvarchar(6), DATEADD(month,
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END),
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo AND c.wCageCodeIn = s.wCageCodeIn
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
			From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo AND c.wCageCodeIn = s.wCageCodeIn -- #1
			Where s.wDrinkStatus = 'O' And c.wAgentCodeIn is not null And c.wDrinkShareExpirePeriod=''
				 And c.wDrinkShare > 0
	Update c Set wDrinkNonShareExpirePeriod = Convert(nvarchar(6), DATEADD(month,
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END),
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo AND c.wCageCodeIn = s.wCageCodeIn -- #1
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

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Clear Remain Drink (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	---------------------------------------------------------------------------------
	/***************************************************
	step 06 -> check (Free Expense + BF Drink + current) > card expense  or not (Create Compare List)
			  Rule 1: if total drink < card expense, then (total drink * 0.8)
			  Rule 2: if total drink >= card expense, then (card expense / 0.8)
			   Create Deduct List of Free Expense, BF Drink, Current Drink, Card expense base on Compare

	--	Remark: card expense = [BF Card Expense + Current Card Expense]
	****************************************************/

	Insert into #sDrinkCompareList (wAgentCodeIn, wFreeExp,	wBFDrink, wCurDrink, wCardExp, wDrinkConvert,
									wCardExpConvert, wConvertDiff, wIsCardExpRule, wDrinkDeduct,
									wCardExpDeduct,	wLocationGrp, wCurrCode)
		Select bfd.wAgentCodeIn, ISNULL(wFreeExp,0), isnull(wBFDrink,0), isnull(wCurDrink,0), (isnull(wCardExp ,0) +isnull(wCardBFExp ,0)),
			---
			round(((isnull(wFreeExp,0)+isnull(wBFDrink,0)+isnull(wCurDrink,0)) *
				(CASE WHEN isnull(wFreeExp,0)+isnull(wBFDrink,0)+isnull(wCurDrink,0) >=(isnull(wCardExp ,0)+isnull(wCardBFExp ,0))
				 THEN 1 ELSE @sConvertRatio END)),0) as wDrinkConvert,
			---
			round(((isnull(wCardExp ,0) +isnull(wCardBFExp ,0))/
				(CASE WHEN isnull(wFreeExp,0)+isnull(wBFDrink,0)+isnull(wCurDrink,0) >=(isnull(wCardExp ,0)+isnull(wCardBFExp ,0))
				 THEN @sConvertRatio ELSE 1 END)),0) as wCardExpConvert,
			0 as wConvertDiff,
			(CASE WHEN isnull(wFreeExp,0)+isnull(wBFDrink,0)+isnull(wCurDrink,0)>=(isnull(wCardExp ,0)+isnull(wCardBFExp ,0))
				 THEN 'Y' ELSE 'N' END) as wIsCardExpRule,
			0 as wDrinkDeduct, 0 as wCardExpDeduct,	@pLocationGrp, @sCompCurrCode
		From
			 -- don't using round(c.wDrinkShare - c.wDrinkShareSettle,0) > 0 And c.wAllowToUse='Y' at where filter, the #sCommlist is need to use all record to join other tran
			 ((Select c.wAgentCodeIn, SUM((CASE WHEN c.wAllowToUse = 'Y' THEN (c.wDrinkShare - c.wDrinkShareSettle) ELSE 0 END)) as wCurDrink
				From #sCommList c
				Group by c.wAgentCodeIn) as bfd
			 Left Join
			 (
				Select c.wAgentCodeIn, round(SUM(((c.wExpShare - c.wExpShareSettle) * curr.wFxRateDaily )* -1), 0) as wFreeExp
				From #sExpList c
				inner join #sCurrList curr on curr.wCurr=c.wCurrCode
				Where c.wFreeExp='Y' And (round((c.wExpShare- c.wExpShareSettle) * curr.wFxRateDaily, 0) * -1) >0 And c.wAllowToUse='Y'  and curr.wToCurr=@sCompCurrCode
				Group by c.wAgentCodeIn
			) as fp on fp.wAgentCodeIn=bfd.wAgentCodeIn

			 Left Join
			 (
				Select c.wAgentCodeIn, round(SUM((c.wBFDrinkShare - c.wBFDrinkShareSettle)* curr.wFxRateDaily),4) as wBFDrink
				From #sBFDrinkList c
				inner join #sCurrList curr on curr.wCurr=c.wCurrCode
				Where ((c.wBFDrinkShare - c.wBFDrinkShareSettle) * curr.wFxRateDaily ) >0 And c.wAllowToUse='Y' and curr.wToCurr=@sCompCurrCode
				Group by c.wAgentCodeIn
			) as cd on cd.wAgentCodeIn=bfd.wAgentCodeIn

			 Left Join
			 (
				Select wAgentCodeIn, round(SUM((wExpShare-wExpShareSettle) * curr.wFxRateDaily),4) as wCardExp
				From #sExpList e
				inner join #sCurrList curr on curr.wCurr=e.wCurrCode
				Where wFreeExp='N' And wExpGroup = 'UOE' And (wExpShare-wExpShareSettle) >0 and curr.wToCurr=@sCompCurrCode
				Group by wAgentCodeIn
			 ) as ex on ex.wAgentCodeIn=bfd.wAgentCodeIn

			 Left Join
			 (
				Select wAgentCodeIn, round(SUM(( wBFExp-wBFExpSettle) * curr.wFxRateDaily),4) as wCardBFExp
				From #sBFExp e
				inner join #sCurrList curr on curr.wCurr=e.wCurrCode
				Where wExpGroup = 'UO' And (wBFExp-wBFExpSettle) >0 and curr.wToCurr=@sCompCurrCode
				Group by wAgentCodeIn
			 ) as bfexp on bfexp.wAgentCodeIn=bfd.wAgentCodeIn
			)

	---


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
	--select 'sDrinkCompareList', * from #sDrinkCompareList
	--select 'sBFDrinkList', * from #sBFDrinkList;
	--select 'sExpList', * from #sExpList

	declare @sRuleApply varchar(1), @sDrinkRatio numeric(12,6), @sCardExpRatio numeric(12,6)

	--Rule 2: if total drink >= card expense, then (card expense / 0.8)
	if exists (Select * from #sDrinkCompareList where (wFreeExp+wBFDrink+wCurDrink)>=wCardExp and wCardExpConvert>wCardExp)
	begin
		set @sRuleApply='2'
		set @sDrinkRatio=1
		set @sCardExpRatio=1.25
	end
	else
	begin
		set @sRuleApply='1'
		set @sDrinkRatio=0.8
		set @sCardExpRatio=1
	end

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Drink /Card Expense Compare Drink (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	/***************************************************
	step 07 -> Apply Deduct to Free Expense, BF Drink, Current Drink, Card expense base on deduct List at step 06
	****************************************************/
	Declare @sSpType varchar(10)
	Declare @sSpAgentCodeIn varchar(14), @sSpDrinkDeduct NUMERIC(18,4), @sSpCardExpDeduct NUMERIC(18,4), @sSpDrinkGrp int
	Declare @sSpDrinkDeductRemain NUMERIC(18,4), @sSpCardExpDeductRemain NUMERIC(18,4)


	----------------------------------------------------
	----- 用 Free Card Expense 去扣減 Card BF Expense
	----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			with cteTran as
			(
				SELECT 'FREECARDEXP' as wType,
					1 as wProcessPriority,  0 as wGloablUse, wDeductPriority as wSettleSeqNo, 0 as wPointTypeSeqNo,
					c.wRID, c.wCompNo, c.wCageCodeIn, c.wAgentCodeIn, ((c.wExpShare- c.wExpShareSettle)  * -1) as wDrinkShare, wLocationGrp, wCurrCode
				From
					#sExpList c
				Where
					c.wDrinkGrp=0 And c.wFreeExp='Y' And ((c.wExpShare- c.wExpShareSettle) * -1)>0 And c.wAllowToUse ='Y'
								and exists (Select * from #sDrinkCompareList)
					and c.wLocationGrp=@slocLocationGrp_Source
				union all
				Select
					'BFDRINK' as wType,
					2 as wProcessPriority, c.wGlobalUse, c.wSettleSeqNo, c.wPointTypeSeqNo,
					c.wRID, c.wCompNo, c.wCageCodeIn, c.wAgentCodeIn, (c.wBFDrinkShare - c.wBFDrinkShareSettle) as wDrinkShare,
					wLocationGrp, wCurrCode
				From
					#sBFDrinkList c
				Where
					(c.wBFDrinkShare - c.wBFDrinkShareSettle) >0 And c.wAllowToUse='Y' and c.wDrinkGrp=0
								and exists (Select * from #sDrinkCompareList)
					and c.wLocationGrp=@slocLocationGrp_Source
			)
			Select
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode
			from
				cteTran
			order by
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare

			DECLARE gexp_cursor CURSOR FOR
				Select wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wBFExpShare-wBFExpShareSettle), e.wLocationGrp, e.wCurrCode
					From #sBFExp e
					Where wExpGroup = 'UO'
						And (wBFExpShare-wBFExpShareSettle) >0
						and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN gexp_cursor;
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain = 0) BREAK;

				-- Get Convert 消費's CurrCode ----> 使用 貨幣 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sDrinkShareRemain > 0 And @sGExpShare > 0)
				BEGIN
					IF ( (@sDrinkShareRemain*@sDrinkRatio)>= (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio) )
					BEGIN
						Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + @sGExpShare Where wRID = @sGExpRid;
						if @sSpType='FREECARDEXP'
						begin
							Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + (@sGExpShare / @sGFxRate*@sGDeductRatio * @sCardExpRatio *-1) Where wRID = @sBfDrinkRid;
							-- add Card BF Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardBFExpByFree' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sGExpShare / @sGFxRate*@sGDeductRatio * @sCardExpRatio *-1), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sGExpShare,  0
						end
						else
						begin
							Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + (@sGExpShare / @sGFxRate*@sGDeductRatio * @sCardExpRatio) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardBFExpByBFDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sGExpShare / @sGFxRate*@sGDeductRatio * @sCardExpRatio), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sGExpShare,  0
						end
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio)

					END
					ELSE
					BEGIN
						Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio)	Where wRID = @sGExpRid;
						if @sSpType='FREECARDEXP'
						begin
							Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + (@sDrinkShareRemain*-1) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardBFExpByFree', @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sDrinkShareRemain*-1), 0,
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio),  0
						end
						else
						begin
							Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + (@sDrinkShareRemain) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardBFExpByBFDrink', @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sDrinkShareRemain), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio),  0
						end

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode
		END;
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	----------------------------------------------------
	----- 用 Free Card Expense 去扣減 Card BF Expense (Current Drink)
	----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			with cteTran as
			(
				SELECT 'FREECARDEXP' as wType,
					1 as wProcessPriority,  0 as wGloablUse, wDeductPriority as wSettleSeqNo, 0 as wPointTypeSeqNo,
					c.wRID, c.wCompNo, c.wCageCodeIn, c.wAgentCodeIn, ((c.wExpShare- c.wExpShareSettle) * -1) as wDrinkShare, wLocationGrp, wCurrCode
				From
					#sExpList c
				Where
					c.wDrinkGrp=0 And c.wFreeExp='Y' And ((c.wExpShare- c.wExpShareSettle) * -1)>0 And c.wAllowToUse ='Y'
								and exists (Select * from #sDrinkCompareList)
					and c.wLocationGrp=@slocLocationGrp_Source
				union all
				Select
					'BFDRINK' as wType,
					2 as wProcessPriority, 0 as wGlobalUse,  0 as  wSettleSeqNo, 0 as wPointTypeSeqNo,
					c.wRID, c.wCompNo, c.wCageCodeIn, c.wAgentCodeIn, (c.wDrinkShare - c.wDrinkShareSettle) as wDrinkShare,
					wLocationGrp, wCurr
				From
					#sCommList c
				Where
					(c.wDrinkShare - c.wDrinkShareSettle) >0 And c.wAllowToUse='Y' and c.wDrinkGrp=0
								and exists (Select * from #sDrinkCompareList)
					and c.wLocationGrp=@slocLocationGrp_Source
			)
			Select
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode
			from
				cteTran
			order by
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare

			DECLARE gexp_cursor CURSOR FOR
				Select wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wBFExpShare-wBFExpShareSettle), e.wLocationGrp, e.wCurrCode
					From #sBFExp e
					Where wExpGroup = 'UO'
						And (wBFExpShare-wBFExpShareSettle) >0
						and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN gexp_cursor;
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain = 0) BREAK;

				-- Get Convert 消費's CurrCode ----> 使用 貨幣 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sDrinkShareRemain > 0 And @sGExpShare > 0)
				BEGIN
					IF ( (@sDrinkShareRemain*@sDrinkRatio)>= (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio) )
					BEGIN
						Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + @sGExpShare Where wRID = @sGExpRid;
						if @sSpType='FREECARDEXP'
						begin
							Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + (@sGExpShare / @sGFxRate*@sGDeductRatio * @sCardExpRatio *-1) Where wRID = @sBfDrinkRid;
							-- add Card BF Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardBFExpByFree' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sGExpShare / @sGFxRate*@sGDeductRatio * @sCardExpRatio *-1), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sGExpShare,  0
						end
						else
						begin
							Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sGExpShare / @sGFxRate*@sGDeductRatio * @sCardExpRatio) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardBFExpByCurDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sGExpShare / @sGFxRate*@sGDeductRatio * @sCardExpRatio), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sGExpShare,  0
						end
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio)

					END
					ELSE
					BEGIN
						Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio)	Where wRID = @sGExpRid;
						if @sSpType='FREECARDEXP'
						begin
							Update #sBFExp Set wBFExpShareSettle = wBFExpShareSettle + (@sDrinkShareRemain*-1) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardBFExpByFree' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sDrinkShareRemain*-1), 0,
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio),  0
						end
						else
						begin
							Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sDrinkShareRemain) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardBFExpByBFDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sDrinkShareRemain), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio),  0
						end

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode
		END;
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	----------------------------------------------------
	----- 用 Free Card Expense 去扣減Card Expense
	----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			with cteTran as
			(
				SELECT 'FREECARDEXP' as wType,
					1 as wProcessPriority,  0 as wGloablUse, wDeductPriority as wSettleSeqNo, 0 as wPointTypeSeqNo,
					c.wRID, c.wCompNo, c.wCageCodeIn, c.wAgentCodeIn, ((c.wExpShare- c.wExpShareSettle)  * -1) as wDrinkShare, wLocationGrp, wCurrCode
				From
					#sExpList c
				Where
					c.wDrinkGrp=0 And c.wFreeExp='Y' And ((c.wExpShare- c.wExpShareSettle) * -1)>0 And c.wAllowToUse ='Y'
								and exists (Select * from #sDrinkCompareList)
					and c.wLocationGrp=@slocLocationGrp_Source
				union all
				Select
					'BFDRINK' as wType,
					2 as wProcessPriority, c.wGlobalUse, c.wSettleSeqNo, c.wPointTypeSeqNo,
					c.wRID, c.wCompNo, c.wCageCodeIn, c.wAgentCodeIn, (c.wBFDrinkShare - c.wBFDrinkShareSettle) as wDrinkShare,
					wLocationGrp, wCurrCode
				From
					#sBFDrinkList c
				Where
					(c.wBFDrinkShare - c.wBFDrinkShareSettle) >0 And c.wAllowToUse='Y' and c.wDrinkGrp=0
								and exists (Select * from #sDrinkCompareList)
					and c.wLocationGrp=@slocLocationGrp_Source
			)
			Select
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode
			from
				cteTran
			order by
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare

			DECLARE gexp_cursor CURSOR FOR
				Select wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wExpShare - wExpShareSettle), e.wLocationGrp, e.wCurrCode
					From #sExpList e
					Where wDrinkGrp=0 and wFreeExp='N' And wExpGroup = 'UOE'
						And (wExpShare-wExpShareSettle) >0
						and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN gexp_cursor;
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain = 0) BREAK;

				-- Get Convert 消費's CurrCode ----> 使用 貨幣 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sDrinkShareRemain > 0 And @sGExpShare > 0)
				BEGIN
					IF ( (@sDrinkShareRemain*@sDrinkRatio)>= (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio) )
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sGExpShare Where wRID = @sGExpRid;
						if @sSpType='FREECARDEXP'
						begin
							Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sGExpShare / @sDrinkRatio / @sGFxRate*@sGDeductRatio * @sCardExpRatio *-1) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardExpDeductByFree' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sGExpShare / @sDrinkRatio / @sGFxRate*@sGDeductRatio * @sCardExpRatio *-1), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sGExpShare,  0
						end
						else
						begin
							Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + (@sGExpShare / @sDrinkRatio / @sGFxRate*@sGDeductRatio * @sCardExpRatio) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardExpDedByBFDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sGExpShare / @sDrinkRatio / @sGFxRate*@sGDeductRatio * @sCardExpRatio), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sGExpShare,  0
						end
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare / @sDrinkRatio /@sGFxRate * @sGDeductRatio * @sCardExpRatio )
					END
					ELSE
					BEGIN					
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio)	Where wRID = @sGExpRid;
						if @sSpType='FREECARDEXP'
						begin
							Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sDrinkShareRemain*-1) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardExpDeductByFree' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sDrinkShareRemain*-1), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio),  0
						end
						else
						begin
							Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + (@sDrinkShareRemain) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardExpDedByBFDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sDrinkShareRemain), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio),  0
						end

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode
		END;
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	----------------------------------------------------
	----- 用 Free Card Expense 去扣減Card Expense (Current Drink)
	----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='POINT'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			with cteTran as
			(
				SELECT 'FREECARDEXP' as wType,
					1 as wProcessPriority,  0 as wGloablUse, wDeductPriority as wSettleSeqNo, 0 as wPointTypeSeqNo,
					c.wRID, c.wCompNo, c.wCageCodeIn, c.wAgentCodeIn, ((c.wExpShare- c.wExpShareSettle)  * -1) as wDrinkShare, wLocationGrp, wCurrCode
				From
					#sExpList c
				Where
					c.wDrinkGrp=0 And c.wFreeExp='Y' And ((c.wExpShare- c.wExpShareSettle) * -1)>0 And c.wAllowToUse ='Y'
								and exists (Select * from #sDrinkCompareList)
					and c.wLocationGrp=@slocLocationGrp_Source
				union all
				Select
					'CURDRINK' as wType,
					2 as wProcessPriority, 0 as wGlobalUse, 0 as wSettleSeqNo, 0 as wPointTypeSeqNo,
					c.wRID, c.wCompNo, c.wCageCodeIn, c.wAgentCodeIn, (c.wDrinkShare - c.wDrinkShareSettle) as wDrinkShare,
					wLocationGrp, wCurr
				From
					#sCommList c
				Where
					(c.wDrinkShare - c.wDrinkShareSettle) >0 And c.wAllowToUse='Y' and c.wDrinkGrp=0
								and exists (Select * from #sDrinkCompareList)
					and c.wLocationGrp=@slocLocationGrp_Source
			)
			Select
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode
			from
				cteTran
			order by
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare

			DECLARE gexp_cursor CURSOR FOR
				Select wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wExpShare - wExpShareSettle), e.wLocationGrp, e.wCurrCode
					From #sExpList e
					Where wDrinkGrp=0 and wFreeExp='N' And wExpGroup = 'UOE'
						And (wExpShare-wExpShareSettle) >0
						and e.wLocationGrp=@slocLocationGrp_Target
					order by
						wDeductPriority
			OPEN gexp_cursor;
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain = 0) BREAK;

				-- Get Convert 消費's CurrCode ----> 使用 貨幣 去比較 是否足夠扣
				Select Top 1 @sGFxRate = wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sDrinkShareRemain > 0 And @sGExpShare > 0)
				BEGIN
					IF ( (@sDrinkShareRemain*@sDrinkRatio)>= (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio) )
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sGExpShare Where wRID = @sGExpRid;
						if @sSpType='FREECARDEXP'
						begin
							Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sGExpShare / @sDrinkRatio / @sGFxRate*@sGDeductRatio * @sCardExpRatio *-1) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardExpDeductByFree' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sGExpShare / @sDrinkRatio / @sGFxRate*@sGDeductRatio * @sCardExpRatio *-1), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sGExpShare,  0
						end
						else
						begin
							Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sGExpShare / @sDrinkRatio / @sGFxRate*@sGDeductRatio * @sCardExpRatio) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardExpDedByCurDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sGExpShare / @sDrinkRatio / @sGFxRate*@sGDeductRatio * @sCardExpRatio), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sGExpShare,  0
						end
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare / @sDrinkRatio /@sGFxRate * @sGDeductRatio * @sCardExpRatio)

					END
					ELSE
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio)	Where wRID = @sGExpRid;
						if @sSpType='FREECARDEXP'
						begin
							Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sDrinkShareRemain*-1) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardExpDeductByFree' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sDrinkShareRemain*-1), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio),  0
						end
						else
						begin
							Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sDrinkShareRemain) Where wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'CardExpDedByCurDrink' , @sBfDrinkRid, @sGLocationGrp, @sGCurrCode, (@sDrinkShareRemain), 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, ((@sDrinkShareRemain*@sDrinkRatio) * @sGFxRate / @sGDeductRatio/@sCardExpRatio),  0
						end

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode
		END;
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

----Test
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

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Deduct Free Card Expense (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	---------------------------------------------------------------------------------
	/***************************************************
	step 08 -> Use Commission to deduct Remain Negative Drink, Remain Expense, BF Expense, Penalty
	****************************************************/
	-- Process Deduct Negative Drink (Use Comm)
	Declare @sCommRid bigint, @sCommCompNo INT, @sCommCageCodeIn VARCHAR(14), @sCommAgentCodeIn varchar(14), @sComm NUMERIC(18,4)
	Declare @sCommRemain NUMERIC(18,4)
	---------
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn
			From #sCommList b
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0
			Group by wAgentCodeIn
		)
		SELECT b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0)
			From #sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
			Where round(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		-----
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1,
					(wDrinkNonShare - wDrinkNonShareSettle) * -1
				From #sCommList e
				Where e.wAgentCodeIn = @sCommAgentCodeIn
					  And round(e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle,0)< 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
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
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;


/********************
Select * from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0 order by wAgentCodeIn
Select * from #sCommList Where wComm >0 And wAgentCodeIn In (Select wAgentCodeIn from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0);return;
********************/

	---------------------------------------
	-- Update Settle Commission Priority No.
	---------------------------------------
	update e set
		e.wSettleSeqNo=cp.wPriority
	from
		#sCommList e
	inner Join
		(  Select c.wCompNo, wLocationGrp
				  from
				  dbo.mCompany c with (nolock)
			inner join
			 	(Select
					wLocation_Ext
				 from
					#sCommListByLocation
				 where
					wLocationGrp_Local=@pLocationGrp
				 group by
					wLocation_Ext
			) b on b.wLocation_Ext=c.wLocation
			Where c.wStatus='A'
		) lc on lc.wCompNo = e.wCompNo
	inner join
		#sCommListByLocation cp on cp.wLocationGrp_Ext=lc.wLocationGrp and cp.wCurrCode=e.wCurr and cp.wLocationGrp_Local=@pLocationGrp
	-----------------------------------------

	---------------------------------------------------------------------------------
	-- Step 08.1
	-- Process Deduct Expense (Use Comm)
	------------------------------------------------------------
	DECLARE @sGSettleCurrCode	VARCHAR(3),
			@sCommRateDiff		NUMERIC(12,6);
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='COMM'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE dk_cursor CURSOR FOR
			with cteExp as (
				SELECT wAgentCodeIn
					From #sExpList e
					Where wFreeExp='N' And (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
						and wLocationGrp= @slocLocationGrp_Target
					Group by wAgentCodeIn
			)
			SELECT
				b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wCommOrg - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle), 
				b.wCurr, b.wSettleCurrCode, lc.wLocationGrp, CASE WHEN b.wIsLocalCapital = 'N' THEN (scl.wFxRateDivide / scl.wFxRate) ELSE 1 END
			From
				#sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
			inner join
				#sLocCompList lc on lc.wCompNo=b.wCompNo AND lc.wCageCodeIn = b.wCageCodeIn -- #1
			INNER JOIN #sCurrList scl
				ON scl.wCurr = b.wCurr AND scl.wToCurr = b.wSettleCurrCode
			Where
				(wCommOrg- wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle) >0
				and lc.wLocationGrp=@slocLocationGrp_Source
			order by
				wSettleSeqNo
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGCurrCode, @sGSettleCurrCode, @sGLocationGrp, @sCommRateDiff
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sCommRemain = @sComm;
			-----

			DECLARE exp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wExpShare-wExpShareSettle), (wExpNonShare-wExpNonShareSettle), e.wCurrCode, e.wLocationGrp
					From #sExpList e
					Where wFreeExp='N' And wAgentCodeIn = @sCommAgentCodeIn And
						 (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
						 and e.wLocationGrp=@slocLocationGrp_Target
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sGExpCurrCode, @sGExpLocationGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sCommRemain = 0) BREAK;
				-- Convert 消費's CurrCode ----> Commission's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate =wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGSettleCurrCode
				set @sGDeductRatio=@slocPointRatio

				IF (@sCommRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;
						Update #sCommList Set wCommExpSettle = wCommExpSettle + ((@sExpShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sCommRid;
						SET @sCommRemain = @sCommRemain - ((@sExpShare / @sGFxRate)/@sGDeductRatio)
						-- add Expense Remain Detail Settlement List
							insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'ExpRemainDedByComm' , @sCommRid, @sGLocationGrp, @sGSettleCurrCode, ((@sExpShare / @sGFxRate)/@sGDeductRatio) , 0,
									@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, @sExpShare,  0
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + ((@sCommRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
						-- add Expense Remain Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						Select  'ExpRemainDedByComm' , @sCommRid, @sGLocationGrp, @sGSettleCurrCode, @sCommRemain , 0,
								@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  ((@sCommRemain * @sGFxRate) * @sGDeductRatio),  0

						SET @sCommRemain = 0;
					END
				END
				----
				IF (@sCommRemain > 0 And @sExpNonShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpNonShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sCommList Set wCommExpSettle = wCommExpSettle + ((@sExpNonShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sCommRid;
						SET @sCommRemain = @sCommRemain - ((@sExpNonShare / @sGFxRate)/@sGDeductRatio);
						-- add Expense Remain Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						Select  'ExpRemainDedByComm' , @sCommRid, @sGLocationGrp, @sGSettleCurrCode, 0 , ((@sExpNonShare /@sGFxRate)/@sGDeductRatio),
								@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, 0, @sExpNonShare
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sCommRemain * @sGFxRate)* @sGDeductRatio Where wRID = @sExpRid;
						Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
						-- add Expense Remain Detail Settlement List
						insert into #sExpSettleDtlList (wType,  wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						Select  'ExpRemainDedByComm' , @sCommRid, @sGLocationGrp, @sGSettleCurrCode, 0 , @sCommRemain,
								@sExpRid, @sGExpLocationGrp,  @sGFxRate, @sGDeductRatio, @sGExpCurrCode, 0, ((@sCommRemain * @sGFxRate)* @sGDeductRatio)

						SET @sCommRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sGExpCurrCode, @sGExpLocationGrp
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGCurrCode, @sGSettleCurrCode, @sGLocationGrp, @sCommRateDiff
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	---------------------------------------------------------------------------------
	-- Step 08.2
	-- Process Deduct BF Expense (Use Comm)  因直接用佣金扣減, 不理會(共用/不共用)
	--------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		Select
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wLocationGrpPriority, wPointRatio
		from
			#sSettleCurrPrioritySet
		where
			wType='COMM'
		order by
			wLocationGrpPriority, wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE dk_cursor CURSOR FOR
			with cteExp as (
				SELECT
					wAgentCodeIn
				From
					#sBFExp e
				where
					e.wLocationGrp= @slocLocationGrp_Target
				Group by
					wAgentCodeIn
			)
			SELECT
				b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle), 
				lc.wLocationGrp, b.wCurr, b.wSettleCurrCode, CASE WHEN b.wIsLocalCapital = 'N' THEN (scl.wFxRate / scl.wFxRateDivide) ELSE 1 END
			From
				#sCommList b
			inner join
				#sLocCompList lc on lc.wCompNo=b.wCompNo AND lc.wCageCodeIn = b.wCageCodeIn -- #1
			INNER JOIN #sCurrList scl
				ON scl.wCurr = b.wCurr AND scl.wToCurr = b.wSettleCurrCode
			Where
				(b.wCommOrg - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle) >0
				and lc.wLocationGrp=@slocLocationGrp_Source
			order by
				b.wSettleSeqNo
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGLocationGrp, @sGCurrCode, @sGSettleCurrCode, @sCommRateDiff
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sCommRemain = @sComm;
			-----
			DECLARE exp_cursor CURSOR FOR
					SELECT
						wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wBFExp - wBFExpSettle), wLocationGrp, wCurrCode
					From
						#sBFExp e
					Where
						wAgentCodeIn = @sCommAgentCodeIn And (wBFExp - wBFExpSettle) > 0
						and e.wLocationGrp=@slocLocationGrp_Target
					order by
						e.wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN

				IF (@sCommRemain = 0) BREAK;
				-- Convert Bf Exp消費's CurrCode ----> Commission's CurrCode 去比較 是否足夠扣
				Select Top 1 @sGFxRate =wFxRateDivideDaily from #sCurrList where wCurr =@sGExpCurrCode and wToCurr = @sGSettleCurrCode

				set @sGDeductRatio=@slocPointRatio

				IF (@sCommRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpShare / @sGFxRate)/@sGDeductRatio))
					BEGIN
						Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sExpShare Where wRID = @sExpRid;
						Update #sCommList Set wCommBFExpSettle = wCommBFExpSettle + ((@sExpShare / @sGFxRate)/@sGDeductRatio) Where wRID = @sCommRid;

						SET @sCommRemain = @sCommRemain - ((@sExpShare / @sGFxRate)/@sGDeductRatio)

						-- add BF Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'BFExpDeductByComm', @sCommRid, @sGLocationGrp, @sGSettleCurrCode, ((@sExpShare / @sGFxRate)/@sGDeductRatio), 0,
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode,  @sExpShare,  0
					END
					ELSE
					BEGIN
						Update #sBFExp Set wBFExpSettle = wBFExpSettle + ((@sCommRemain * @sGFxRate) * @sGDeductRatio) Where wRID = @sExpRid;
						Update #sCommList Set wCommBFExpSettle = wCommBFExpSettle + @sCommRemain Where wRID = @sCommRid;

						-- add Expense Detail Settlement List
						insert into #sExpSettleDtlList (wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
																	wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							Select  'BFExpDeductByComm', @sBfDrinkRid, @sGLocationGrp, @sGSettleCurrCode,  @sCommRemain , 0,
									@sExpRid, @sGExpLocationGrp, @sGFxRate, @sGDeductRatio, @sGExpCurrCode,((@sCommRemain * @sGFxRate) * @sGDeductRatio),  0

						SET @sCommRemain = 0;
					END
				END

				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGLocationGrp, @sGCurrCode, @sGSettleCurrCode, @sCommRateDiff
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocLocationGrpPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

/********************
--Select * from #sCommList --Where wCommBFExpSettle <>0
********************/
	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Deduct Commission (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	-- Expense Remain (用扣佣金後)
	Update #sExpList Set wExpShareRemain = wExpShare - wExpShareSettle,
						 wExpNonShareRemain = wExpNonShare - wExpNonShareSettle
			Where wFreeExp='N'
	-- Negative Drink Remain (用扣佣金後)
	Update #sCommList Set wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle,
						  wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
			Where round(wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle,0)< 0

SkipHdle:
	---------------------------------------------------------------------------------
	-- Add Header
	-- added by Clifford
	Insert into #sAllCompAgent (wCompNo, wCageCodeIn, wAgentCodeIn )
		Select distinct c.wCompNo, c.wCageCodeIn, p.wAgentCodeIn from #sLocCompList c cross join #sCommList p
				 Where c.wStatus ='A' and p.wAgentCodeIn=@pAgentCodeIn
	--
	Insert into #sMthEndLst (wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wTableType, wCardCode,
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
			wBonusType, wCondition, wRollTranNo, wTranType, wCommission_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wTelbSessionID, wShowType)
	Select p.wCompNo, p.wCageCodeIn, p.wAgentCodeIn, '', '' as wTableType, '' as wCardCode,
		max(c.wChipCode) as wChipCode,
		@sLocationCurrCode as wCurrCode, @sLocationCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal,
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
		round(SUM(wComm - wCommPenaltySettle),0) as wCommission,
		max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN c.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
		max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN isnull(c.wFxRateCurrToHKD,1) ELSE null END)) as wFxRateCurrToHKD,
		max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN isnull(c.wFxRateDivideCurrToHKD,1) ELSE null END)) as wFxRateDivideCurrToHKD,
		-- Revert the AUD currency to Rolling Currency then change to HKD
		(CASE WHEN max(isnull(c.wSettleCurrCode, ''))<>'' THEN
				round(SUM((wComm - isnull(wCommBFExpSettle,0)-isnull(wCommPenaltySettle,0))
							* c.wFxRateDivideCurrToLocal / c.wFxRateCurrToLocal		--- reverse Location Currency to Rolling Currency
							* cu.wFxRateDaily / cu.wFxRateDivideDaily), 0)
			ELSE null END) as wCommissionHKD,
		null as wCommissionCutoffHKD,
		'' as wBonusType, '' as wCondition, '' as wRollTranNo, 'H',   -- exclude wCommExpSettle
		SUM(wCommCurrToLocal_Org - wCommBFExpSettle-wCommPenaltySettle) as wCommission_Org,
		'N' as wIsMthInterestRoll, 'N' as wIsLocalCapital, 0 as wFxRateRoll, '' as wRefNoBPlay, null as wTelbSessionID, '' AS wShowType
	From #sAllCompAgent	as p -- modified by Clifford
		Left Join #sCommList c on c.wCompNo = p.wCompNo AND c.wCageCodeIn = p.wCageCodeIn And c.wAgentCodeIn = p.wAgentCodeIn
		Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = c.wSettleCurrCode And cu.wToCurr = 'HKD'
		Group by p.wCompNo, p.wCageCodeIn, p.wAgentCodeIn

--/********************
--select * from #sCommList; return;
--select * from #sMthEndLst Where wAgentCodeIn='1000000000'
--********************/

	---------------------------------------------------------------------------------
	---- update BF drink, BF Remain to Next Month, BF Drink to Cash
	Update m set wBFDrink=isnull(b.wBFDrink,0), wBFDrinkDeduct = isnull(b.wBFDrinkDeduct,0),
					wDrinkToCash = round(isnull(wDrinkToCash,0) + isnull(b.wBFDrinkToCash,0),0)
		From #sMthEndLst m Left Join
				(Select wCompNo, wCageCodeIn, wAgentCodeIn,
				SUM(wBFDrinkShare+wBFDrinkNonShare) as wBFDrink,
				SUM(wBFDrinkShareSettle+wBFDrinkNonShareSettle) as wBFDrinkDeduct,
				SUM(wBFDrinkShareToCash+wBFDRinkNonShareToCash) as wBFDrinkToCash
			From #sBFDrinkList where wGlobalUse = 0 Group by wCompNo, wCageCodeIn, wAgentCodeIn) as b
			on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null
	---- update Drink Remain
	Update m set wDrinkRemain= wDrinkRemain + b.wBFDrink,
					wDrinkToNextMonth= wDrinkToNextMonth + b.wBFDrink
		From
			#sMthEndLst m
		Left Join
				(Select wCompNo, wCageCodeIn, wAgentCodeIn, SUM(wBFDrinkShare + wBFDrinkNonShare - wBFDrinkShareSettle - wBFDrinkNonShareSettle) as wBFDrink
					From
						#sBFDrinkList
					Where
						wExpirePeriod > @sYearMth And wGlobalUse = 0 Group by wCompNo, wCageCodeIn, wAgentCodeIn
				) as b
			on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn And b.wAgentCodeIn=m.wAgentCodeIn
		Where b.wCompNo is not null

	---- update GlobalPoint Use
	Update m set wGlobalPoint_InHKD= wDrinkRemain + b.wGlobalPoint_InHKD,
					wGlobalPoint_InForeignCurr= wDrinkToNextMonth + b.wGlobalPoint_InForeignCurr,
					wGlobalPointFxRateToLocal=0
		From #sMthEndLst m
			Left Join
				(Select @sMainCompNo_Share as wCompNo, @sMainCageCodeIn_Share AS wCageCodeIn, wAgentCodeIn,
						SUM(round(((wBFDrinkShareSettle + wBFDrinkNonShareSettle))* wCurFxRate_InHKD, 4, 1)) as wGlobalPoint_InHKD,
						SUM(round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * wPointFxRate * wDeductRatio, 4, 1)) as wGlobalPoint_InForeignCurr,
						@pGlobalPointFxRate as wGlobalPointFxRateToLocal
					From #sBFDrinkList Where wGlobalUse = 1 Group by wAgentCodeIn) as b
				on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn And b.wAgentCodeIn=m.wAgentCodeIn
		Where b.wCompNo is not null


	---- update Free Expense to Drink
	Update m set wCurTotDrinkRemain_Share = wCurTotDrinkRemain_Share + (CASE WHEN cp.wDrinkGrp=0 THEN b.wFreeExp ELSE 0 END),
					wCurTotDrinkRemain_NonShare = wCurTotDrinkRemain_NonShare + (CASE WHEN cp.wDrinkGrp=1 THEN b.wFreeExp ELSE 0 END),
					wDrinkRemain= wDrinkRemain + b.wFreeExp,
					wDrinkToNextMonth= wDrinkToNextMonth + b.wFreeExp
		From #sMthEndLst m
		Left Join
			(Select wCompNo, wCageCodeIn, wAgentCodeIn, SUM((wExpShare-wExpShareSettle) * -1) as wFreeExp
				From #sExpList Where wFreeExp='Y' And (wExpShare-wExpShareSettle) < 0
				Group by wCompNo, wCageCodeIn, wAgentCodeIn)
			as b on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn And b.wAgentCodeIn=m.wAgentCodeIn
		Left JOIN #sLocCompList cp ON cp.wCompNo=m.wCompNo AND cp.wCageCodeIn = m.wCageCodeIn -- #1
		Where b.wCompNo is not null
	---- update Drink Remain to zero if Negative
	Update #sMthEndLst Set wDrinkRemain = 0 Where wDrinkRemain < 0
	---- update BF Exp
	Update m set wBFExp=b.wBFExp, wBFExpDeduct=b.wBFExpSettle
		From #sMthEndLst m Left Join (Select wCompNo, wCageCodeIn, wAgentCodeIn, SUM(wBFExp) as wBFExp,
				SUM(wBFExpSettle) as wBFExpSettle
			From #sBFExp Group by wCompNo, wCageCodeIn, wAgentCodeIn) as b
			on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null

	---- update Total Normal Expense
	Update m set wCurTotExp=isnull(b.wExp,0) / ISNULL(m.wFxRateDivideCurrToHKD, 1)
	From #sMthEndLst m Left Join
			(
				Select wCompNo, wCageCodeIn, wAgentCodeIn,
					round(SUM((wExpShare+wExpNonShare)* wFxRateDaily),2) as wExp
				From
					#sExpList e
				inner join
					#sCurrList curr on curr.wCurr=e.wCurrCode
				Where
					wFreeExp='N' And wExpGroup!='UOE'
					and curr.wToCurr=@sCompCurrCode
				Group by
					wCompNo, wCageCodeIn, wAgentCodeIn
			) as b
			on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn And b.wAgentCodeIn=m.wAgentCodeIn
	Where b.wCompNo is not null and m.wTranType ='H'

	--- update Total Card Expense
	Update m set wCurTotExp_Card=isnull(b.wExp,0) / ISNULL(m.wFxRateDivideCurrToHKD, 1)
		From #sMthEndLst m Left Join
			(	Select wAgentCodeIn,
					round(SUM((wExpShare+wExpNonShare)* wFxRateDaily),2) as wExp
				From
					#sExpList e
				inner join
					#sCurrList curr on curr.wCurr=e.wCurrCode
				Where
					wFreeExp='N' And wExpGroup='UOE'
					and curr.wToCurr=@sCompCurrCode
				Group by
					wAgentCodeIn
			) as b
			on m.wCompNo=@sMainCompNo_Share AND m.wCageCodeIn = @sMainCageCodeIn_Share And b.wAgentCodeIn=m.wAgentCodeIn
		where m.wTranType ='H'

	--- update ExpRemain (Share, NonShare)
	Update m set wExpRemain= round((isnull(b.wExpRemain,0) + ISNULL(c.wDrink_NegativeRemain,0)+ ISNULL(d.wBFExpRemain,0)) / ISNULL(m.wFxRateDivideCurrToHKD, 1), 0)
		From #sMthEndLst m
		Left Join
			(Select @sLastCompNo_Share as wCompNo, @sLastCageCodeIn_Share AS wCageCodeIn, wAgentCodeIn,
					round(SUM((wExpShareRemain+wExpNonShareRemain)* curr.wFxRateDaily),2) as wExpRemain
				From
					#sExpList e
				inner join
					#sCurrList curr on curr.wCurr=e.wCurrCode
				Where wFreeExp='N' And wCompNo Not In (SELECT TOP 1 wCompNo From #sLocCompList Where wDrinkGrp=1 ORDER BY wCompNo, wCageCodeIn) -- #1
						and curr.wToCurr=@sCompCurrCode
				Group by
					wAgentCodeIn
				union all
				Select @sLastCompNo_NonShare as wCompNo, @sLastCageCodeIn_NonShare AS wCageCodeIn, wAgentCodeIn,
					round(SUM((wExpShareRemain+wExpNonShareRemain)* curr.wFxRateDaily),2) as wExpRemain
				From
					#sExpList e
				inner join
					#sCurrList curr on curr.wCurr=e.wCurrCode
				Where
					wFreeExp='N' And wCompNo In (SELECT TOP 1 wCompNo From #sLocCompList Where wDrinkGrp=1 ORDER BY wCompNo, wCageCodeIn) -- #1
					and curr.wToCurr=@sCompCurrCode
				Group by
					wAgentCodeIn
			) as b
			on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn And b.wAgentCodeIn=m.wAgentCodeIn

		Left Join
			(Select @sLastCompNo_Share as wCompNo, @sLastCageCodeIn_Share AS wCageCodeIn, wAgentCodeIn,
					round(SUM((wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain)* curr.wFxRateDaily),2) as wDrink_NegativeRemain
				From
					#sCommList e
				inner join
					#sCurrList curr on curr.wCurr=e.wCurr
				Where
					wDrinkShare+ wDrinkNonShare < 0
					And wCompNo Not In (SELECT TOP 1 wCompNo From #sLocCompList Where wDrinkGrp=1 ORDER BY wCompNo, wCageCodeIn) -- #1
					and curr.wToCurr=@sCompCurrCode
				Group by
					wAgentCodeIn
				union all
				Select @sLastCompNo_NonShare as wCompNo, @sLastCageCodeIn_NonShare AS wCageCodeIn, wAgentCodeIn,
					round(SUM((wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain)* curr.wFxRateDaily),2) as wDrink_NegativeRemain
				From
					#sCommList e
				inner join
					#sCurrList curr on curr.wCurr=e.wCurr
				Where
					wDrinkShare+ wDrinkNonShare < 0
					And wCompNo In (SELECT TOP 1 wCompNo From #sLocCompList Where wDrinkGrp=1 ORDER BY wCompNo, wCageCodeIn) -- #1
					and curr.wToCurr=@sCompCurrCode
				Group by wAgentCodeIn
			) as c
			on c.wCompNo=m.wCompNo AND c.wCageCodeIn = m.wCageCodeIn And c.wAgentCodeIn=m.wAgentCodeIn
		Left Join
			(Select @sLastCompNo_Share as wCompNo, @sLastCageCodeIn_Share AS wCageCodeIn, wAgentCodeIn,
					round(SUM((wBFExp-wBFExpSettle)* curr.wFxRateDaily),2) as wBFExpRemain
				From
					#sBFExp e
				inner join
					#sCurrList curr on curr.wCurr=e.wCurrCode
				Where
					wCompNo Not In (SELECT TOP 1 wCompNo From #sLocCompList Where wDrinkGrp=1 ORDER BY wCompNo, wCageCodeIn) -- #1
					and curr.wToCurr=@sCompCurrCode
				Group by
					wAgentCodeIn
				union all
				Select @sLastCompNo_NonShare as wCompNo, @sLastCageCodeIn_NonShare, wAgentCodeIn,
					round(SUM((wBFExp-wBFExpSettle)* curr.wFxRateDaily),2) as wBFExpRemain
				From
					#sBFExp e
				inner join
					#sCurrList curr on curr.wCurr=e.wCurrCode
				Where wCompNo In (SELECT TOP 1 wCompNo From #sLocCompList Where wDrinkGrp=1 ORDER BY wCompNo, wCageCodeIn) -- #1
					and curr.wToCurr=@sCompCurrCode
				Group by wAgentCodeIn
			) as d
			on d.wCompNo=m.wCompNo AND d.wCageCodeIn = m.wCageCodeIn And d.wAgentCodeIn=m.wAgentCodeIn

		Where ( b.wCompNo is not null
				or c.wCompNo is not null
				or d.wCompNo is not null
				) and m.wTranType ='H'

	--test
	--Select * from #sExpList
	--Select * from #sBFExp
	--Select * from #sMthEndLst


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
							isnull(wCommissionHKD,0) + ((isnull(e.wExpRemain,0)/@pGlobalPointFxRate)* -1) END),	-- LocationCurr to HKD
				wCommission_Org= isnull(wCommission_Org,0) + isnull(e.wExpRemain,0) * -1
		From #sMthEndLst e
		Where e.wTranType ='H' And e.wExpRemain > 0   /**** wExpRemain > 0 ******/
	-- Sum all commission and use 50 rule (if >50 then 50, if <50 the 0)

	--;WITH cteComp AS (
	--	SELECT Top 1 wCompNo, wCageCodeIn 
	--	FROM #sLocCompList
	--)
	--Update e Set wCommissionCutoff= round(isnull(wCommission,0) + isnull(f.wComm ,0),0),
	--			wCommissionCutoffHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
	--								round(isnull(wCommissionHKD,0) + isnull(f.wCommHKD,0),0) END)
	--	From #sMthEndLst e Left Join
	--		(Select wAgentCodeIn, SUM(wCommission) as wComm, SUM(wCommissionHKD) as wCommHKD From #sMthEndLst
	--			Where wTranType = 'H' And wCompNo !=(Select wCompNo from cteComp) 
	--			GROUP by wAgentCodeIn) as f -- #1
	--			on f.wAgentCodeIn=e.wAgentCodeIn
	--	Where e.wTranType = 'H'  And e.wCompNo =(Select Top 1 wCompNo from #sLocCompList)  -- #1

	------------------------------------------------------------------------------------
	-- Add Detail
	Insert into #sMthEndLst (wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wTableType, wCardCode,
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
			wBonusType, wCondition, wRollTranNo, wTranType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID, wShowType)
		Select cd.wCompNo, cd.wCageCodeIn, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, cd.wCardCode,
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
			cd.wIsMthInterestRoll, cd.wIsLocalCapital, cd.wFxRateRoll, cd.wRefNoBPlay,
			max(wFxRateChip) as wFxRateChip,
			cd.wTelbSessionID, cd.wShowType
		From #sCommListDtl cd
		Group by cd.wCompNo, cd.wCageCodeIn, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, cd.wChipCode, cd.wCurr, cd.wCardCode, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END), cd.wCondition,
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END),
				cd.wFxRateCurrToHKD , cd.wFxRateDivideCurrToHKD , cd.wPlayType, cd.wIsMthInterestRoll, cd.wIsLocalCapital, cd.wFxRateRoll, cd.wRefNoBPlay, cd.wTelbSessionID, cd.wShowType

	------------------------------------------------------------------------------------
	-- Add Detail (BASE, UPLINE, Bonus)
	Insert into #sMthEndLst_Bonus (wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wTableType, wCurrCode, wCardCode, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink ,
			wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink ,
			wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink ,
			wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink ,
			wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm , wMI_Drink ,
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty ,
    		wCurTotComm , wCurTotDrink ,wCurTotExp , wDrinkRemain , wDrinkToNextMonth , wDrinkToCash,
    		wDrinkPeriod, wExpRemain , wCommission, wCommissionCutoff,
			wFxRateCurrToHKD, wFxRateDivideCurrToHKD,
			wBonusType, wCondition, wRollTranNo, wTranType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wTelbSessionID, wShowType)
		Select cd.wCompNo, cd.wCageCodeIn, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, cd.wCurr, cd.wCardCode, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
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
			wBonusType, wCondition, wRollTranNo, 'D', cd.wIsMthInterestRoll, cd.wIsLocalCapital, cd.wFxRateRoll, cd.wRefNoBPlay, cd.wTelbSessionID, cd.wShowType
		From #sCommListDtl cd
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		Where wBonusType != ''
		Group by cd.wCompNo, cd.wCageCodeIn, cd.wAgentCodeIn, cd.wDnAgentCodeIn , cd.wTableType, cd.wCurr, cd.wCardCode, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				 cd.wBonusType, cd.wCondition, cd.wRollTranNo, cu.wFxRateDaily, cu.wFxRateDivideDaily, cd.wIsMthInterestRoll, cd.wIsLocalCapital, cd.wFxRateRoll, cd.wRefNoBPlay, cd.wTelbSessionID, cd.wShowType
				 

	declare @sLocalCommRemain numeric(18,4)
	select
		@sLocalCommRemain=isnull(sum((wCommOrg - e.wCommExpSettle - e.wCommBFExpSettle) * curr.wFxRateDaily),0)
	from
		#sCommList e
	inner join
		#sCurrList curr on curr.wCurr=e.wCurr
	where
		curr.wToCurr=@sCompCurrCode
	group by
		e.wAgentCodeIn

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Insert #sMthEndLst (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	 --test
	 --select * from #
	 --SELECT * FROM #sRollList
	 --select * from #sCommListDtl
	 --select * from #sCurrList
	 --select wCommOrg, e.wCommExpSettle,  e.wCommBFExpSettle from #sCommList e

	-- Checking
	if isnull(@sLocalCommRemain,0)<=0
	begin
		set @sRtnStatus ='NO COMMISSION'
		goto ErrorHandle
	end

	;with cteCommLstDtl as
	(
	    select wCompNo, wCageCodeIn, wTableType, wPlayType, wChipCode, wCurr, wCardCode, wRollTypeCode, (wC_Roll_A_Play + wMI_Roll_A_Play) as wRolling, wFxRateDivideCurrToLocal,
				wComm_A_Play_Org, wShowType, wCommDeductPriority, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID,
				wSettleCurrCode, wFxRateDivideCurrToHKD AS wSettleFxRate
			from #sCommListDtl where wComm_A_Play_Org<>0 AND wShowType IN ('', 'E')
		union
		select wCompNo, wCageCodeIn, wTableType, wPlayType, wChipCode, wCurr, wCardCode, wRollTypeCode, (wC_Roll_B_Play + wMI_Roll_B_Play), wFxRateDivideCurrToLocal,
				wComm_B_Play_Org, wShowType, wCommDeductPriority, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID,
				wSettleCurrCode, wFxRateDivideCurrToHKD AS wSettleFxRate
			from #sCommListDtl where wComm_B_Play_Org<>0 AND wShowType IN ('B', 'BE')
		union
		select wCompNo, wCageCodeIn, wTableType, wPlayType, wChipCode, wCurr, wCardCode, wRollTypeCode, (wC_Roll_BX_Play+ wMI_Roll_BX_Play) as wRolling, wFxRateDivideCurrToLocal,
				wComm_BX_Play_Org, 'BX' as wShowType, wCommDeductPriority, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID,
				wSettleCurrCode, wFxRateDivideCurrToHKD AS wSettleFxRate
			from #sCommListDtl where wComm_BX_Play_Org<>0
	)
	insert into #sCommListDtlSum (wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wTableType, wPlayType,
											wChipCode, wCurrCode, wCardCode, wRollType, wShowType,
											wRolling, wComm, wExpDeduct, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID,
											wSettleCurrCode, wSettleFxRate)
	Select @pAgentCodeIn,'D',
			wCompNo, wCageCodeIn, wTableType, wPlayType, wChipCode, wCurr, wCardCode, wRollTypeCode as wRollType, wShowType,
											wRolling, wCommOrg,
												0 AS wExpDeduct, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID,
												wSettleCurrCode, wSettleFxRate
	from
		cteCommLstDtl

	declare @sGD_SettleRemain numeric(18,4)
	declare @sGD_Rid int, @sGD_CommSettle numeric(18,4), @sGD_CompNo INT, @sGD_CageCodeIn VARCHAR(14)
	declare @sGD_RollTypeCode varchar(10), @sGD_TableType varchar(10), @sGD_ChipCode varchar(10), @sGD_Curr varchar(3), @sGD_CardCode nvarchar(5), @sGD_SettleCurr varchar(3)
	declare	@sGD_IsMthInterestRoll char(1),	@sGD_IsLocalCapital char(1),@sGD_FxRateRoll numeric(12,6), @sGD_RefNoBPlay varchar(200), @sGD_TelbSessionID varchar(14)
	declare @sGDS_Rid int, @sGDS_Comm numeric(18,4)

	-- Apply ExpSettle to detail of #sCommListDtlSum
	DECLARE gComm_cursor CURSOR FOR
		select
			h.wRID, h.wCommExpSettle,
			h.wCompNo, h.wCageCodeIn, h.wRollTypeCode,	h.wTableType,h.wChipCode,
			h.wCurr, h.wCardCode, h.wIsMthInterestRoll, h.wIsLocalCapital,
			h.wFxRateRoll, h.wRefNoBPlay, h.wTelbSessionID, h.wSettleCurrCode
		from
			#sCommList h
		where
			h.wCommExpSettle>0

	OPEN gComm_cursor;
	FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_TableType,@sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_TelbSessionID, @sGD_SettleCurr

	WHILE @@FETCH_STATUS = 0
	BEGIN

		set @sGD_SettleRemain =@sGD_CommSettle

		DECLARE bfexp_cursor CURSOR FOR
			SELECT
				e.wRID, (e.wComm - e.wExpDeduct- e.wBFExpDeduct)
			From
				#sCommListDtlSum e
			Where
				e.wSettleCompNo=@sGD_CompNo
				AND e.wSettleCageCodeIn=@sGD_CageCodeIn
				and e.wRollType=@sGD_RollTypeCode
				and e.wTableType= @sGD_TableType
				and e.wChipCode= @sGD_ChipCode
				and	e.wCurrCode= @sGD_Curr
				and e.wCardCode=@sGD_CardCode
				and e.wIsMthInterestRoll= @sGD_IsMthInterestRoll
				and e.wIsLocalCapital= @sGD_IsLocalCapital
				and e.wFxRateRoll= @sGD_FxRateRoll
				and e.wRefNoBPlay= @sGD_RefNoBPlay
				AND e.wSettleCurrCode = @sGD_SettleCurr
				--and isnull(e.wTelbSessionID,0) = isnull(@sGD_TelbSessionID,0) -- 2018-03-13 nick 扣佣不用睇電投ID
			order by
				e.wShowType

		OPEN bfexp_cursor;
		FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sGD_SettleRemain = 0) BREAK;

			IF (@sGD_SettleRemain > 0 And @sGDS_Comm > 0)
			BEGIN
				IF (@sGD_SettleRemain >=  @sGDS_Comm)
				BEGIN
					Update #sCommListDtlSum Set wExpDeduct= wExpDeduct + @sGDS_Comm Where wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = @sGD_SettleRemain - @sGDS_Comm
				END
				ELSE
				BEGIN
					Update #sCommListDtlSum Set wExpDeduct= wExpDeduct + @sGD_SettleRemain Where wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = 0
				END
			END

			FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		END;
		CLOSE bfexp_cursor;
		DEALLOCATE bfexp_cursor;

	   FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_TableType,@sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_TelbSessionID, @sGD_SettleCurr
	END;
	CLOSE gComm_cursor;
	DEALLOCATE gComm_cursor;

	-- Apply BFExpSettle to detail of #sCommListDtlSum
	DECLARE gComm_cursor CURSOR FOR
		select
			h.wRID, h.wCommBFExpSettle,
			h.wCompNo, h.wCageCodeIn, h.wRollTypeCode,	h.wTableType,h.wChipCode,
			h.wCurr, h.wCardCode, h.wIsMthInterestRoll, h.wIsLocalCapital,
			h.wFxRateRoll, h.wRefNoBPlay, h.wTelbSessionID, h.wSettleCurrCode
		from
			#sCommList h
		where
			h.wCommBFExpSettle>0

	OPEN gComm_cursor;
	FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_TableType,@sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_TelbSessionID, @sGD_SettleCurr

	WHILE @@FETCH_STATUS = 0
	BEGIN

		set @sGD_SettleRemain =@sGD_CommSettle

		DECLARE bfexp_cursor CURSOR FOR
			SELECT
				e.wRID, (e.wComm - e.wExpDeduct- e.wBFExpDeduct)
			From
				#sCommListDtlSum e
			Where
				e.wSettleCompNo=@sGD_CompNo
				AND e.wSettleCageCodeIn = @sGD_CageCodeIn
				and e.wRollType=@sGD_RollTypeCode
				and e.wTableType= @sGD_TableType
				and e.wChipCode= @sGD_ChipCode
				and	e.wCurrCode= @sGD_Curr
				and e.wCardCode=@sGD_CardCode
				and e.wIsMthInterestRoll= @sGD_IsMthInterestRoll
				and e.wIsLocalCapital= @sGD_IsLocalCapital
				and e.wFxRateRoll= @sGD_FxRateRoll
				and e.wRefNoBPlay= @sGD_RefNoBPlay
				AND e.wSettleCurrCode = @sGD_SettleCurr
				--and isnull(e.wTelbSessionID,0)= isnull(@sGD_TelbSessionID,0) -- 2018-03-13 nick 扣佣不用睇電投ID
			order by
				e.wShowType

		OPEN bfexp_cursor;
		FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sGD_SettleRemain = 0) BREAK;

			IF (@sGD_SettleRemain > 0 And @sGDS_Comm > 0)
			BEGIN
				IF (@sGD_SettleRemain >=  @sGDS_Comm)
				BEGIN
					Update #sCommListDtlSum Set wBFExpDeduct= wBFExpDeduct + @sGDS_Comm Where wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = @sGD_SettleRemain - @sGDS_Comm
				END
				ELSE
				BEGIN
					Update #sCommListDtlSum Set wBFExpDeduct= wBFExpDeduct + @sGD_SettleRemain Where wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = 0
				END
			END

			FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		END;
		CLOSE bfexp_cursor;
		DEALLOCATE bfexp_cursor;

	   FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_TableType,@sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_TelbSessionID,@sGD_SettleCurr
	END;
	CLOSE gComm_cursor;
	DEALLOCATE gComm_cursor;

	-- Update Commission Remain (ExpSettle, BFExpSettle)
	-- Clone org commission
	UPDATE #sCommListDtlSum set wCommDtlOrg= wComm

	if exists (Select * from #sCommListDtlSum where wExpDeduct>0 or wBFExpDeduct>0)
	begin
		-- Recal the Difference
		update
			#sCommListDtlSum set wCommDiff=wCommDtlOrg - wComm - wExpDeduct - wBFExpDeduct
		where
			wExpDeduct>0 or wBFExpDeduct>0

		set @sIsDeductExpByComm='Y'
	end

	-- Update Final Logic
	insert into #sCommListDtlSum (wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wComm, wCommOrg, wCommDtlOrg, wExpDeduct, wBFExpDeduct, wShowType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wSettleCurrCode, wSettleFxRate)
		Select
			wAgentCodeIn, 'HD' as wTranType, wSettleCompNo, wSettleCageCodeIn, wCurrCode,  sum(wComm), sum(wCommOrg), sum(wCommDtlOrg), sum(wExpDeduct), sum(wBFExpDeduct),
			(case when wShowType in ('','A') then 'A' else wShowType end) as wShowType, 'N', 'N', wRefNoBPlay, wSettleCurrCode, wSettleFxRate
		from
			#sCommListDtlSum
		where
			wTranType ='D'
		group by
			wAgentCodeIn, wSettleCompNo, wSettleCageCodeIn, wCurrCode, (case when wShowType in ('','A') then 'A' else wShowType end), wRefNoBPlay, wSettleCurrCode, wSettleFxRate

	update h set
		 wComm=round(wComm - ceiling(wExpDeduct*wSettleFxRate) - ceiling(wBFExpDeduct*wSettleFxRate), 0, 1),
		 wExpDeduct=ceiling(wExpDeduct),
		 wBFExpDeduct=ceiling(wBFExpDeduct)
	from
		#sCommListDtlSum h
	where
		wTranType='HD'

	--//-------------------------------------------------------

	--Group Header
	insert into #sCommListDtlSum (wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wTableType, wPlayType, wChipCode, wCurrCode, wCardCode, wRollType, wShowType, wRolling, wComm,
									wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wTelbSessionID, wSettleCurrCode, wSettleFxRate)
		Select wAgentCodeIn,'H',  0, '', '', '', '', wCurrCode, '', '', wShowType, sum(wRolling) as wRolling, sum(wComm) as wComm, '', '', 0, '', NULL, wSettleCurrCode, wSettleFxRate
				from #sCommListDtlSum
				where wTranType='D'
				group by wAgentCodeIn, wCurrCode, wShowType, wSettleCurrCode, wSettleFxRate

	-- Round up the Comm when is decimal place 0.xxxx
	update e set e.wComm=round(e.wComm, 0)
	from #sCommListDtlSum e
	where wTranType='H'


	;with cteInstantCard as
	 (
		select  wAgentCodeIn, wCurr as wCurrCode, wCommOrg, CASE WHEN wShowType = '' THEN 'A' ELSE wShowType END AS wShowType, wSettleCurrCode, wFxRateDivideCurrToHKD AS wSettleFxRate
			from #sCommListDtl where (wComm_A_Play<>0) AND wShowType IN ('', 'E')
		union all
		select  wAgentCodeIn, wCurr as wCurrCode, wCommOrg, CASE WHEN wShowType = 'BX' THEN 'B' ELSE wShowType END as wShowType, wSettleCurrCode, wFxRateDivideCurrToHKD AS wSettleFxRate
			from #sCommListDtl where wComm_B_Play<>0 or wComm_BX_Play<>0 AND wShowType IN ('B', 'BX', 'BE')

	 )
	insert into #sCommListDtlSum (wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wTableType, wPlayType, wChipCode, wCurrCode, wCardCode, wRollType, wShowType, wRolling, wComm,
									wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wTelbSessionID, wSettleCurrCode, wSettleFxRate)
		Select wAgentCodeIn,'CD',  0, '', '', '', '', wCurrCode , '', '', wShowType, 0 as wRolling, sum(wCommOrg) as wComm, '', '', 0, '', NULL, wSettleCurrCode, wSettleFxRate
				from cteInstantCard
				group by wAgentCodeIn, wCurrCode, wShowType, wSettleCurrCode, wSettleFxRate

	-- Round up the Comm when is decimal place 0.xxxx
	update e set
		e.wComm= round(e.wComm,0, 1)
	from #sCommListDtlSum e
	where wTranType='CD'

	-- Cancel ------>>>>> Cut off to 50 /100
	update e set wCommCutOff =wComm
	from #sCommListDtlSum e where wTranType='H'

	update e set wCommDiff =wComm - wCommCutOff
	from #sCommListDtlSum e
	where wTranType='H'

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Insert #sCommListDtlSum (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	------------------------------
	-- Point and Expense List
	------------------------------
	INSERT INTO #sPointExpenseList (wRpt_ItemCode)
		VALUES  ('BFDrinkTeleBetPoint'),--(電投)積分
				('BFDrinkMthIntPoint'),	--(月息)積分
			    ('BFDrink'),			--(前累)積分
				('CurDrink'),			--(即出)積分
				('BFExp'),				--前累欠費
				('BFExpCard'),			--前累卡欠費
				('Exp'),				--消費
				('ExpCard'),			--卡消費
				('PointTransfer'),		--調配積分
				('ExpRemain'),			--積分超額
				('ExpRemainDedByComm')	--調配佣金

	---- Update
	--(月息)積分
	;with cteTran as (
		SELECT  e.wAgentCodeIn, 'RPP' as wTranType, 'BFDrinkMthIntPoint' as wRpt_ItemCode,
			-- Macau
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFDrinkNonShare else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFDrinkNonShare else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='PHP' then wBFDrinkShare else 0 end)) as wRpt_Philip_PHP,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Philip_HKD,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Philip_CNY,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='TWD' then wBFDrinkShare else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then wBFDrinkShare else 0 end)) as wRpt_Aust_AUD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Aust_HKD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then wBFDrinkShare else 0 end)) as wRpt_Korea_KRW,
			sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Korea_CNY,
			--vietnam
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Viet_HKD,
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Camb_HKD,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Camb_CNY,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then wBFDrinkShare else 0 end)) as wRpt_Camb_USD
		FROM
			#sBFDrinkList e
		inner join
			(	Select
					wLocationGrp, wLocationSet
				from
					#sLocCompList
				group by
					wLocationGrp, wLocationSet
			) as lc on lc.wLocationGrp =e.wLocationGrp
		where
			e.wPointType='MTHINT_POINT'
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode

	--(電投)積分
	;with cteTran as (
		SELECT  e.wAgentCodeIn, 'RPP' as wTranType, 'BFDrinkTeleBetPoint' as wRpt_ItemCode,
			-- Macau
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFDrinkNonShare else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFDrinkNonShare else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='PHP' then wBFDrinkShare else 0 end)) as wRpt_Philip_PHP,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Philip_HKD,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Philip_CNY,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='TWD' then wBFDrinkShare else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then wBFDrinkShare else 0 end)) as wRpt_Aust_AUD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Aust_HKD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then wBFDrinkShare else 0 end)) as wRpt_Korea_KRW,
			sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Korea_CNY,
			--vietnam
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Viet_HKD,
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Camb_HKD,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Camb_CNY,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then wBFDrinkShare else 0 end)) as wRpt_Camb_USD
		FROM
			#sBFDrinkList e
		inner join
			(	Select
					wLocationGrp, wLocationSet
				from
					#sLocCompList
				group by
					wLocationGrp, wLocationSet
			) as lc on lc.wLocationGrp =e.wLocationGrp
		where
			e.wPointType='TELEBET_POINT'
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode

	--(前累)積分
	;with cteTran as (
		SELECT  e.wAgentCodeIn, 'RPP' as wTranType, 'BFDrink' as wRpt_ItemCode,
			-- Macau
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFDrinkNonShare else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFDrinkNonShare else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='PHP' then wBFDrinkShare else 0 end)) as wRpt_Philip_PHP,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Philip_HKD,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Philip_CNY,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='TWD' then wBFDrinkShare else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then wBFDrinkShare else 0 end)) as wRpt_Aust_AUD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Aust_HKD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then wBFDrinkShare else 0 end)) as wRpt_Korea_KRW,
			sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Korea_CNY,
			--vietnam
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Viet_HKD,
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then wBFDrinkShare else 0 end)) as wRpt_Camb_HKD,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then wBFDrinkShare else 0 end)) as wRpt_Camb_CNY,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then wBFDrinkShare else 0 end)) as wRpt_Camb_USD
		FROM
			#sBFDrinkList e
		inner join
			(	Select
					wLocationGrp, wLocationSet
				from
					#sLocCompList
				group by
					wLocationGrp, wLocationSet
			) as lc on lc.wLocationGrp =e.wLocationGrp
		where
			e.wPointType not in ('MTHINT_POINT', 'TELEBET_POINT')
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode


	--(即出)積分
	;with cteTran as (
		SELECT  e.wAgentCodeIn, 'RPP' as wTranType, 'CurDrink' as wRpt_ItemCode,
			-- Macau
			sum((case when lc.wLocationSet ='macau' and e.wCurr ='HKD' then wDrinkShare else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when lc.wLocationSet ='macau' and e.wCurr ='CNY' then wDrinkShare else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when lc.wLocationSet ='macau' and e.wCurr ='HKD' then wDrinkNonShare else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when lc.wLocationSet ='macau' and e.wCurr ='CNY' then wDrinkNonShare else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when lc.wLocationSet ='philippines' and e.wCurr ='PHP' then wDrinkShare else 0 end)) as wRpt_Philip_PHP,
			sum((case when lc.wLocationSet ='philippines' and e.wCurr ='HKD' then wDrinkShare else 0 end)) as wRpt_Philip_HKD,
			sum((case when lc.wLocationSet ='philippines' and e.wCurr ='CNY' then wDrinkShare else 0 end)) as wRpt_Philip_CNY,
			sum((case when lc.wLocationSet ='philippines' and e.wCurr ='TWD' then wDrinkShare else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when lc.wLocationSet ='australia' and e.wCurr ='AUD' then wDrinkShare else 0 end)) as wRpt_Aust_AUD,
			sum((case when lc.wLocationSet ='australia' and e.wCurr ='HKD' then wDrinkShare else 0 end)) as wRpt_Aust_HKD,
			sum((case when lc.wLocationSet ='australia' and e.wCurr ='CNY' then wDrinkShare else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when lc.wLocationSet ='korea' and e.wCurr ='KRW' then wDrinkShare else 0 end)) as wRpt_Korea_KRW,
			sum((case when lc.wLocationSet ='korea' and e.wCurr ='CNY' then wDrinkShare else 0 end)) as wRpt_Korea_CNY,
			--Vietnam
			sum((case when lc.wLocationSet ='vietnam' and e.wCurr ='HKD' then wDrinkShare else 0 end)) as wRpt_Viet_HKD,
			sum((case when lc.wLocationSet ='vietnam' and e.wCurr ='CNY' then wDrinkShare else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wLocationSet ='cambodia' and e.wCurr ='HKD' then wDrinkShare else 0 end)) as wRpt_Camb_HKD,
			sum((case when wLocationSet ='cambodia' and e.wCurr ='CNY' then wDrinkShare else 0 end)) as wRpt_Camb_CNY,
			sum((case when wLocationSet ='cambodia' and e.wCurr ='USD' then wDrinkShare else 0 end)) as wRpt_Camb_USD
		FROM
			#sCommList e
		inner join
			#sLocCompList lc on lc.wCompNo=e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn -- #1
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode

	--前累欠費
	;with cteTran as (
		SELECT  e.wAgentCodeIn, 'BFExp' as wRpt_ItemCode,
			-- Macau
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFExpNonShare else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFExpNonShare else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='PHP' then wBFExpShare else 0 end)) as wRpt_Philip_PHP,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Philip_HKD,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Philip_CNY,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='TWD' then wBFExpShare else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then wBFExpShare else 0 end)) as wRpt_Aust_AUD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Aust_HKD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then wBFExpShare else 0 end)) as wRpt_Korea_KRW,
			sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Korea_CNY,
			--Vietnam
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Viet_HKD,
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Camb_HKD,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Camb_CNY,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then wBFExpShare else 0 end)) as wRpt_Camb_USD
		FROM
			#sBFExp e
		inner join
			(	Select
					wLocationGrp, wLocationSet
				from
					#sLocCompList
				group by
					wLocationGrp, wLocationSet
			) as lc on lc.wLocationGrp =e.wLocationGrp
		where
			isnull(e.wExpGroup,'')=''
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode

	--前累卡欠費
	;with cteTran as (
		SELECT  e.wAgentCodeIn, 'BFExpCard' as wRpt_ItemCode,
			-- Macau
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wBFExpNonShare else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wBFExpNonShare else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='PHP' then wBFExpShare else 0 end)) as wRpt_Philip_PHP,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Philip_HKD,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Philip_CNY,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='TWD' then wBFExpShare else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then wBFExpShare else 0 end)) as wRpt_Aust_AUD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Aust_HKD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then wBFExpShare else 0 end)) as wRpt_Korea_KRW,
			sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Korea_CNY,
			--vietnam
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Viet_HKD,
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then wBFExpShare else 0 end)) as wRpt_Camb_HKD,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then wBFExpShare else 0 end)) as wRpt_Camb_CNY,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then wBFExpShare else 0 end)) as wRpt_Camb_USD
		FROM
			#sBFExp e
		inner join
			(	Select
					wLocationGrp, wLocationSet
				from
					#sLocCompList
				group by
					wLocationGrp, wLocationSet
			) as lc on lc.wLocationGrp =e.wLocationGrp
		where
			isnull(e.wExpGroup,'')='UO'
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode


	--消費
	;with cteTran as (
		SELECT  e.wAgentCodeIn, 'Exp' as wRpt_ItemCode,
			-- Macau
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wExpNonShare else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wExpNonShare else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='PHP' then wExpShare else 0 end)) as wRpt_Philip_PHP,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Philip_HKD,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Philip_CNY,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='TWD' then wExpShare else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then wExpShare else 0 end)) as wRpt_Aust_AUD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Aust_HKD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then wExpShare else 0 end)) as wRpt_Korea_KRW,
			sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Korea_CNY,
			--vietnam
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Viet_HKD,
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Camb_HKD,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Camb_CNY,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then wExpShare else 0 end)) as wRpt_Camb_USD
		FROM
			#sExpList e
		inner join
			(	Select
					wLocationGrp, wLocationSet
				from
					#sLocCompList
				group by
					wLocationGrp, wLocationSet
			) as lc on lc.wLocationGrp =e.wLocationGrp
		where wExpGroup !='UOE'
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode


	--卡消費
	;with cteTran as (
		SELECT  e.wAgentCodeIn, 'ExpCard' as wRpt_ItemCode,
			-- Macau
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wExpNonShare else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wExpNonShare else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='PHP' then wExpShare else 0 end)) as wRpt_Philip_PHP,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Philip_HKD,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Philip_CNY,
			sum((case when wLocationSet ='philippines' and e.wCurrCode ='TWD' then wExpShare else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then wExpShare else 0 end)) as wRpt_Aust_AUD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Aust_HKD,
			sum((case when wLocationSet ='australia' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then wExpShare else 0 end)) as wRpt_Korea_KRW,
			sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Korea_CNY,
			--vietnam
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Viet_HKD,
			sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then wExpShare else 0 end)) as wRpt_Camb_HKD,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then wExpShare else 0 end)) as wRpt_Camb_CNY,
			sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then wExpShare else 0 end)) as wRpt_Camb_USD
		FROM
			#sExpList e
		inner join
			(	Select
					wLocationGrp, wLocationSet
				from
					#sLocCompList
				group by
					wLocationGrp, wLocationSet
			) as lc on lc.wLocationGrp =e.wLocationGrp
		where wExpGroup ='UOE'
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode

	---------------------
	;with cteCompLst as (
		Select
			wLocationGrp, wLocationSet
		from
			#sLocCompList
		group by
			wLocationGrp, wLocationSet
	)
	update e set wLocationSet=lc.wLocationSet,
				 wSettleLocationSet=complst.wLocationSet
	from
		#sExpSettleDtlList e
	inner join
		cteCompLst as lc on lc.wLocationGrp =e.wLocationGrp
	inner join
		cteCompLst as complst on complst.wLocationGrp =e.wSettleLocationGrp


	--調配積分
	;with cteMixTran as (
		Select
			'PointTransfer' as wRpt_ItemCode,
			-- Macau
			ROUND(isnull(sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Macau_Share_HKD,
			ROUND(isnull(sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Macau_Share_CNY,
			ROUND(isnull(sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='HKD' then wNonShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Macau_NonShare_HKD,
			ROUND(isnull(sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='CNY' then wNonShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Macau_NonShare_CNY,
			--philippines
			ROUND(isnull(sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='PHP' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Philip_PHP,
			ROUND(isnull(sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='HKD' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Philip_HKD,
			ROUND(isnull(sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='CNY' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Philip_CNY,
			ROUND(isnull(sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='TWD' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Philip_TWD,
			--australia
			ROUND(isnull(sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode ='AUD' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Aust_AUD,
			ROUND(isnull(sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode  ='HKD' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Aust_HKD,
			ROUND(isnull(sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode  ='CNY' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Aust_CNY,
			--korea
			ROUND(isnull(sum((case when wSettleLocationSet ='korea' and e.wSettleCurrCode ='KRW' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Korea_KRW,
			ROUND(isnull(sum((case when wSettleLocationSet ='korea' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Korea_CNY,
			--vietnam
			ROUND(isnull(sum((case when wSettleLocationSet ='vietnam' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Viet_HKD,
			ROUND(isnull(sum((case when wSettleLocationSet ='vietnam' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Viet_CNY,
			--cambodia
			ROUND(isnull(sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Camb_HKD,
			ROUND(isnull(sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Camb_CNY,
			ROUND(isnull(sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='USD' then wShareSettleAmount else 0 end)),0), 0, 1) as wRpt_Camb_USD
		from
			#sExpSettleDtlList e
		where
			wType in ('ExpDeductByDrink','CardExpDedByBFDrink', 'BFExpDeductByDrink', 'CardBFExpByBFDrink', 'ExpDedByCurDrink', 'CardExpDedByCurDrink','CardBFExpByCurDrink','ExpDedByBFShareDrink')
			and (e.wLocationSet<>e.wSettleLocationSet or e.wCurrCode<>e.wSettleCurrCode)
		union
		Select
			'PointTransfer' as wRpt_ItemCode,
			-- Macau
			ROUND(isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Macau_Share_HKD,
			ROUND(isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Macau_Share_CNY,
			ROUND(isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then wNonShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Macau_NonShare_HKD,
			ROUND(isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then wNonShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Macau_NonShare_CNY,
			--philippines
			ROUND(isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='PHP' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Philip_PHP,
			ROUND(isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='HKD' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Philip_HKD,
			ROUND(isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='CNY' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Philip_CNY,
			ROUND(isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='TWD' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Philip_TWD,
			--australia
			ROUND(isnull(sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Aust_AUD,
			ROUND(isnull(sum((case when wLocationSet ='australia' and e.wCurrCode  ='HKD' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Aust_HKD,
			ROUND(isnull(sum((case when wLocationSet ='australia' and e.wCurrCode  ='CNY' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Aust_CNY,
			--korea
			ROUND(isnull(sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Korea_KRW,
			ROUND(isnull(sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Korea_CNY,
			--vietnam
			ROUND(isnull(sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Viet_HKD,
			ROUND(isnull(sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Viet_CNY,
			--cambodia
			ROUND(isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Camb_HKD,
			ROUND(isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Camb_CNY,
			ROUND(isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then wShareAmount *-1 else 0 end)),0), 0, 1) as wRpt_Camb_USD
		from
			#sExpSettleDtlList e
		where
			wType in ('ExpDeductByDrink','CardExpDedByBFDrink', 'BFExpDeductByDrink', 'CardBFExpByBFDrink', 'ExpDedByCurDrink', 'CardExpDedByCurDrink','CardBFExpByCurDrink','ExpDedByBFShareDrink')
			and (e.wLocationSet<>e.wSettleLocationSet or e.wCurrCode<>e.wSettleCurrCode)
	),
	cteTran as (
		Select wRpt_ItemCode,
			sum(wRpt_Macau_Share_HKD) as wRpt_Macau_Share_HKD,
			sum(wRpt_Macau_Share_CNY) as wRpt_Macau_Share_CNY,
			sum(wRpt_Macau_NonShare_HKD) as wRpt_Macau_NonShare_HKD,
			sum(wRpt_Macau_NonShare_CNY) as wRpt_Macau_NonShare_CNY,
			sum(wRpt_Philip_HKD) as wRpt_Philip_HKD,
			sum(wRpt_Philip_CNY) as wRpt_Philip_CNY,
			sum(wRpt_Philip_PHP) as wRpt_Philip_PHP,
			sum(wRpt_Philip_TWD) as wRpt_Philip_TWD,
			sum(wRpt_Aust_AUD) as wRpt_Aust_AUD,
			sum(wRpt_Aust_HKD) as wRpt_Aust_HKD,
			sum(wRpt_Aust_CNY) as wRpt_Aust_CNY,
			sum(wRpt_Korea_KRW) as wRpt_Korea_KRW,
			sum(wRpt_Korea_CNY) as wRpt_Korea_CNY,
			sum(wRpt_Viet_HKD) as wRpt_Viet_HKD,
			sum(wRpt_Viet_CNY) as wRpt_Viet_CNY,
			sum(wRpt_Camb_HKD) as wRpt_Camb_HKD,
			sum(wRpt_Camb_CNY) as wRpt_Camb_CNY,
			sum(wRpt_Camb_USD) as wRpt_Camb_USD
		 from
			cteMixTran
		 group by
			wRpt_ItemCode
	)
	update p set
		wRpt_Macau_Share_HKD=c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY=c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD=c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD=c.wRpt_Philip_HKD,
		wRpt_Philip_CNY=c.wRpt_Philip_CNY,
		wRpt_Philip_PHP=c.wRpt_Philip_PHP,
		wRpt_Philip_TWD=c.wRpt_Philip_TWD,
		wRpt_Aust_AUD=c.wRpt_Aust_AUD,
		wRpt_Aust_HKD=c.wRpt_Aust_HKD,
		wRpt_Aust_CNY=c.wRpt_Aust_CNY,
		wRpt_Korea_KRW=c.wRpt_Korea_KRW,
		wRpt_Korea_CNY=c.wRpt_Korea_CNY,
		wRpt_Viet_HKD=c.wRpt_Viet_HKD,
		wRpt_Viet_CNY=c.wRpt_Viet_CNY,
		wRpt_Camb_HKD=c.wRpt_Camb_HKD,
		wRpt_Camb_CNY=c.wRpt_Camb_CNY,
		wRpt_Camb_USD=c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode

	-----------------------------------------
	-- 積分超額
	-----------------------------------------
	-- BF Expense
	;with cteTran as (
		Select
			e.wAgentCodeIn, 'ExpRemain' as wRpt_ItemCode,
			-- Macau
			isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Macau_Share_HKD,
			isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Macau_Share_CNY,
			isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then (e.wBFExpNonShare - e.wBFExpNonShareSettle) *-1 else 0 end)),0) as wRpt_Macau_NonShare_HKD,
			isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then (e.wBFExpNonShare - e.wBFExpNonShareSettle) *-1 else 0 end)),0) as wRpt_Macau_NonShare_CNY,
			--philippines
			isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='PHP' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Philip_PHP,
			isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='HKD' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Philip_HKD,
			isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='CNY' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Philip_CNY,
			isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='TWD' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Philip_TWD,
			--australia
			isnull(sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then (e.wBFExpShare - e.wBFExpShareSettle) *-1  else 0 end)),0) as wRpt_Aust_AUD,
			isnull(sum((case when wLocationSet ='australia' and e.wCurrCode ='HKD' then (e.wBFExpShare - e.wBFExpShareSettle) *-1  else 0 end)),0) as wRpt_Aust_HKD,
			isnull(sum((case when wLocationSet ='australia' and e.wCurrCode ='CNY' then (e.wBFExpShare - e.wBFExpShareSettle) *-1  else 0 end)),0) as wRpt_Aust_CNY,
			--korea
			isnull(sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then (e.wBFExpShare - e.wBFExpShareSettle) *-1  else 0 end)),0) as wRpt_Korea_KRW,
			isnull(sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then (e.wBFExpShare - e.wBFExpShareSettle) *-1  else 0 end)),0) as wRpt_Korea_CNY,
			--vietnam
			isnull(sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then (e.wBFExpShare - e.wBFExpShareSettle) *-1  else 0 end)),0) as wRpt_Viet_HKD,
			isnull(sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then (e.wBFExpShare - e.wBFExpShareSettle) *-1  else 0 end)),0) as wRpt_Viet_CNY,
			--cambodia
			isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Camb_HKD,
			isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Camb_CNY,
			isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then (e.wBFExpShare - e.wBFExpShareSettle) *-1 else 0 end)),0) as wRpt_Camb_USD
		from
			#sBFExp e
		inner join
			#sLocCompList lc on lc.wCompNo =e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn -- #1
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD= p.wRpt_Macau_Share_HKD+ c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY= p.wRpt_Macau_Share_CNY + c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD= p.wRpt_Macau_NonShare_HKD + c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=p.wRpt_Macau_NonShare_CNY + c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD= p.wRpt_Philip_HKD + c.wRpt_Philip_HKD,
		wRpt_Philip_CNY= p.wRpt_Philip_CNY + c.wRpt_Philip_CNY,
		wRpt_Philip_PHP= p.wRpt_Philip_PHP + c.wRpt_Philip_PHP,
		wRpt_Philip_TWD= p.wRpt_Philip_TWD + c.wRpt_Philip_TWD,
		wRpt_Aust_AUD= p.wRpt_Aust_AUD + c.wRpt_Aust_AUD,
		wRpt_Aust_HKD= p.wRpt_Aust_HKD + c.wRpt_Aust_HKD,
		wRpt_Aust_CNY= p.wRpt_Aust_CNY + c.wRpt_Aust_CNY,
		wRpt_Korea_KRW= p.wRpt_Korea_KRW + c.wRpt_Korea_KRW,
		wRpt_Korea_CNY= p.wRpt_Korea_CNY + c.wRpt_Korea_CNY,
		wRpt_Viet_HKD= p.wRpt_Viet_HKD + c.wRpt_Viet_HKD,
		wRpt_Viet_CNY= p.wRpt_Viet_CNY + c.wRpt_Viet_CNY,
		wRpt_Camb_HKD= p.wRpt_Camb_HKD + c.wRpt_Camb_HKD,
		wRpt_Camb_CNY= p.wRpt_Camb_CNY + c.wRpt_Camb_CNY,
		wRpt_Camb_USD= p.wRpt_Camb_USD + c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode



	-- Current Expense
	;with cteTran as (
		Select
			e.wAgentCodeIn, 'ExpRemain' as wRpt_ItemCode,
			-- Macau
			isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then e.wExpShareRemain *-1 else 0 end)),0) as wRpt_Macau_Share_HKD,
			isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then e.wExpShareRemain *-1 else 0 end)),0) as wRpt_Macau_Share_CNY,
			isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='HKD' then e.wExpNonShareRemain *-1 else 0 end)),0) as wRpt_Macau_NonShare_HKD,
			isnull(sum((case when wLocationSet ='macau' and e.wCurrCode ='CNY' then e.wExpNonShareRemain *-1 else 0 end)),0) as wRpt_Macau_NonShare_CNY,
			--philippines
			isnull(sum((case when wLocationSet='philippines' and e.wCurrCode  ='PHP' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Philip_PHP,
			isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode  ='HKD' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Philip_HKD,
			isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then e.wExpShareRemain *-1 else 0 end)),0) as wRpt_Philip_CNY,
			isnull(sum((case when wLocationSet ='philippines' and e.wCurrCode ='CNY' then e.wExpShareRemain *-1 else 0 end)),0) as wRpt_Philip_TWD,
			--australia
			isnull(sum((case when wLocationSet ='australia' and e.wCurrCode ='AUD' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Aust_AUD,
			isnull(sum((case when wLocationSet ='australia' and e.wCurrCode  ='HKD' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Aust_HKD,
			isnull(sum((case when wLocationSet ='australia' and e.wCurrCode  ='CNY' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Aust_CNY,
			--korea
			isnull(sum((case when wLocationSet ='korea' and e.wCurrCode ='KRW' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Korea_KRW,
			isnull(sum((case when wLocationSet ='korea' and e.wCurrCode ='CNY' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Korea_CNY,
			--vietnam
			isnull(sum((case when wLocationSet ='vietnam' and e.wCurrCode ='HKD' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Viet_HKD,
			isnull(sum((case when wLocationSet ='vietnam' and e.wCurrCode ='CNY' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Viet_CNY,
			--cambodia
			isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='HKD' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Camb_HKD,
			isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='CNY' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Camb_CNY,
			isnull(sum((case when wLocationSet ='cambodia' and e.wCurrCode ='USD' then e.wExpShareRemain *-1  else 0 end)),0) as wRpt_Camb_USD
		from
			#sExpList e
		inner join
			#sLocCompList lc on lc.wCompNo =e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn -- #1
		group by
			e.wAgentCodeIn
	)
	update p set
		wRpt_Macau_Share_HKD= p.wRpt_Macau_Share_HKD+ c.wRpt_Macau_Share_HKD,
		wRpt_Macau_Share_CNY= p.wRpt_Macau_Share_CNY + c.wRpt_Macau_Share_CNY,
		wRpt_Macau_NonShare_HKD= p.wRpt_Macau_NonShare_HKD + c.wRpt_Macau_NonShare_HKD,
		wRpt_Macau_NonShare_CNY=p.wRpt_Macau_NonShare_CNY + c.wRpt_Macau_NonShare_CNY,
		wRpt_Philip_HKD= p.wRpt_Philip_HKD + c.wRpt_Philip_HKD,
		wRpt_Philip_CNY= p.wRpt_Philip_CNY + c.wRpt_Philip_CNY,
		wRpt_Philip_PHP= p.wRpt_Philip_PHP + c.wRpt_Philip_PHP,
		wRpt_Philip_TWD= p.wRpt_Philip_TWD + c.wRpt_Philip_TWD,
		wRpt_Aust_AUD= p.wRpt_Aust_AUD + c.wRpt_Aust_AUD,
		wRpt_Aust_HKD= p.wRpt_Aust_HKD + c.wRpt_Aust_HKD,
		wRpt_Aust_CNY= p.wRpt_Aust_CNY + c.wRpt_Aust_CNY,
		wRpt_Korea_KRW= p.wRpt_Korea_KRW + c.wRpt_Korea_KRW,
		wRpt_Korea_CNY= p.wRpt_Korea_CNY + c.wRpt_Korea_CNY,
		wRpt_Viet_HKD= p.wRpt_Viet_HKD + c.wRpt_Viet_HKD,
		wRpt_Viet_CNY= p.wRpt_Viet_CNY + c.wRpt_Viet_CNY,
		wRpt_Camb_HKD= p.wRpt_Camb_HKD + c.wRpt_Camb_HKD,
		wRpt_Camb_CNY= p.wRpt_Camb_CNY + c.wRpt_Camb_CNY,
		wRpt_Camb_USD= p.wRpt_Camb_USD + c.wRpt_Camb_USD
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Insert Other 1 #TempTable (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	-----------------------------------------
	-- 調配佣金
	-----------------------------------------

	-- Deduct BF Expense By Commission
	;with cteTran as (
		Select
			'ExpRemainDedByComm' as wRpt_ItemCode,
			-- Macau
			sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='HKD' then wNonShareSettleAmount else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='CNY' then wNonShareSettleAmount else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wSettleLocationSet='philippines' and e.wSettleCurrCode  ='PHP' then wShareSettleAmount else 0 end)) as wRpt_Philip_PHP,
			sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Philip_HKD,
			sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Philip_CNY,
			sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='TWD' then wShareSettleAmount else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode ='AUD' then wShareSettleAmount else 0 end)) as wRpt_Aust_AUD,
			sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode  ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Aust_HKD,
			sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode  ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wSettleLocationSet ='korea' and e.wSettleCurrCode ='KRW' then wShareSettleAmount else 0 end)) as wRpt_Korea_KRW,
			sum((case when wSettleLocationSet ='korea' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Korea_CNY,
			--vietnam
			sum((case when wSettleLocationSet ='vietnam' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Viet_HKD,
			sum((case when wSettleLocationSet ='vietnam' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Camb_HKD,
			sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Camb_CNY,
			sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='USD' then wShareSettleAmount else 0 end)) as wRpt_Camb_USD
		from
			#sExpSettleDtlList e
		where
			wType in ('BFExpDeductByComm')
	)
	update p set
		wRpt_Macau_Share_HKD=isnull(p.wRpt_Macau_Share_HKD,0) + isnull(c.wRpt_Macau_Share_HKD,0),
		wRpt_Macau_Share_CNY=isnull(p.wRpt_Macau_Share_CNY,0) + isnull(c.wRpt_Macau_Share_CNY,0),
		wRpt_Macau_NonShare_HKD=isnull(p.wRpt_Macau_NonShare_HKD,0) + isnull(c.wRpt_Macau_NonShare_HKD,0),
		wRpt_Macau_NonShare_CNY=isnull(p.wRpt_Macau_NonShare_CNY,0) + isnull(c.wRpt_Macau_NonShare_CNY,0),
		wRpt_Philip_HKD=isnull(p.wRpt_Philip_HKD,0) + isnull(c.wRpt_Philip_HKD,0),
		wRpt_Philip_CNY= isnull(p.wRpt_Philip_CNY,0) + isnull(c.wRpt_Philip_CNY,0),
		wRpt_Philip_PHP=isnull(p.wRpt_Philip_PHP,0) + isnull(c.wRpt_Philip_PHP,0),
		wRpt_Philip_TWD=isnull(p.wRpt_Philip_TWD,0) + isnull(c.wRpt_Philip_TWD,0),
		wRpt_Aust_AUD=isnull(p.wRpt_Aust_AUD,0) + isnull(c.wRpt_Aust_AUD,0),
		wRpt_Aust_HKD=isnull(p.wRpt_Aust_HKD,0) + isnull(c.wRpt_Aust_HKD,0),
		wRpt_Aust_CNY=isnull(p.wRpt_Aust_CNY,0) + isnull(c.wRpt_Aust_CNY,0),
		wRpt_Korea_KRW=isnull(p.wRpt_Korea_KRW,0) + isnull(c.wRpt_Korea_KRW,0),
		wRpt_Korea_CNY=isnull(p.wRpt_Korea_CNY,0) + isnull(c.wRpt_Korea_CNY,0),
		wRpt_Viet_HKD=isnull(p.wRpt_Viet_HKD,0) + isnull(c.wRpt_Viet_HKD,0),
		wRpt_Viet_CNY=isnull(p.wRpt_Viet_CNY,0) + isnull(c.wRpt_Viet_CNY,0),
		wRpt_Camb_HKD=isnull(p.wRpt_Camb_HKD,0) + isnull(c.wRpt_Camb_HKD,0),
		wRpt_Camb_CNY=isnull(p.wRpt_Camb_CNY,0) + isnull(c.wRpt_Camb_CNY,0),
		wRpt_Camb_USD=isnull(p.wRpt_Camb_USD,0) + isnull(c.wRpt_Camb_USD,0)
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode

	-- Deduct Current Expense By Commission
	;with cteTran as (
		Select
			'ExpRemainDedByComm' as wRpt_ItemCode,
			-- Macau
			sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Macau_Share_HKD,
			sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Macau_Share_CNY,
			sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='HKD' then wNonShareSettleAmount else 0 end)) as wRpt_Macau_NonShare_HKD,
			sum((case when wSettleLocationSet ='macau' and e.wSettleCurrCode ='CNY' then wNonShareSettleAmount else 0 end)) as wRpt_Macau_NonShare_CNY,
			--philippines
			sum((case when wSettleLocationSet='philippines' and e.wSettleCurrCode  ='PHP' then wShareSettleAmount else 0 end)) as wRpt_Philip_PHP,
			sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Philip_HKD,
			sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Philip_CNY,
			sum((case when wSettleLocationSet ='philippines' and e.wSettleCurrCode  ='TWD' then wShareSettleAmount else 0 end)) as wRpt_Philip_TWD,
			--australia
			sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode ='AUD' then wShareSettleAmount else 0 end)) as wRpt_Aust_AUD,
			sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode  ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Aust_HKD,
			sum((case when wSettleLocationSet ='australia' and e.wSettleCurrCode  ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Aust_CNY,
			--korea
			sum((case when wSettleLocationSet ='korea' and e.wSettleCurrCode ='KRW' then wShareSettleAmount else 0 end)) as wRpt_Korea_KRW,
			sum((case when wSettleLocationSet ='korea' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Korea_CNY,
			--vietnam
			sum((case when wSettleLocationSet ='vietnam' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Viet_HKD,
			sum((case when wSettleLocationSet ='vietnam' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Viet_CNY,
			--cambodia
			sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='HKD' then wShareSettleAmount else 0 end)) as wRpt_Camb_HKD,
			sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='CNY' then wShareSettleAmount else 0 end)) as wRpt_Camb_CNY,
			sum((case when wSettleLocationSet ='cambodia' and e.wSettleCurrCode ='USD' then wShareSettleAmount else 0 end)) as wRpt_Camb_USD
		from
			#sExpSettleDtlList e
		where
			wType in ('ExpRemainDedByComm')
	)
	update p set
		wRpt_Macau_Share_HKD=isnull(p.wRpt_Macau_Share_HKD,0) + isnull(c.wRpt_Macau_Share_HKD,0),
		wRpt_Macau_Share_CNY=isnull(p.wRpt_Macau_Share_CNY,0) + isnull(c.wRpt_Macau_Share_CNY,0),
		wRpt_Macau_NonShare_HKD=isnull(p.wRpt_Macau_NonShare_HKD,0) + isnull(c.wRpt_Macau_NonShare_HKD,0),
		wRpt_Macau_NonShare_CNY=isnull(p.wRpt_Macau_NonShare_CNY,0) + isnull(c.wRpt_Macau_NonShare_CNY,0),
		wRpt_Philip_HKD=isnull(p.wRpt_Philip_HKD,0) + isnull(c.wRpt_Philip_HKD,0),
		wRpt_Philip_CNY= isnull(p.wRpt_Philip_CNY,0) + isnull(c.wRpt_Philip_CNY,0),
		wRpt_Philip_PHP=isnull(p.wRpt_Philip_PHP,0) + isnull(c.wRpt_Philip_PHP,0),
		wRpt_Philip_TWD=isnull(p.wRpt_Philip_TWD,0) + isnull(c.wRpt_Philip_TWD,0),
		wRpt_Aust_AUD=isnull(p.wRpt_Aust_AUD,0) + isnull(c.wRpt_Aust_AUD,0),
		wRpt_Aust_HKD=isnull(p.wRpt_Aust_HKD,0) + isnull(c.wRpt_Aust_HKD,0),
		wRpt_Aust_CNY=isnull(p.wRpt_Aust_CNY,0) + isnull(c.wRpt_Aust_CNY,0),
		wRpt_Korea_KRW=isnull(p.wRpt_Korea_KRW,0) + isnull(c.wRpt_Korea_KRW,0),
		wRpt_Korea_CNY=isnull(p.wRpt_Korea_CNY,0) + isnull(c.wRpt_Korea_CNY,0),
		wRpt_Viet_HKD=isnull(p.wRpt_Viet_HKD,0) + isnull(c.wRpt_Viet_HKD,0),
		wRpt_Viet_CNY=isnull(p.wRpt_Viet_CNY,0) + isnull(c.wRpt_Viet_CNY,0),
		wRpt_Camb_HKD=isnull(p.wRpt_Camb_HKD,0) + isnull(c.wRpt_Camb_HKD,0),
		wRpt_Camb_CNY=isnull(p.wRpt_Camb_CNY,0) + isnull(c.wRpt_Camb_CNY,0),
		wRpt_Camb_USD=isnull(p.wRpt_Camb_USD,0) + isnull(c.wRpt_Camb_USD,0)
	from
		cteTran c
	inner join
		#sPointExpenseList p on p.wRpt_ItemCode=c.wRpt_ItemCode


	update p set
		wRpt_Macau_Share_HKD=(case when  wRpt_Macau_Share_HKD		<0 then ceiling(wRpt_Macau_Share_HKD	*-1) *-1 else ceiling(wRpt_Macau_Share_HKD) end),
		wRpt_Macau_Share_CNY=(case when  wRpt_Macau_Share_CNY		<0 then ceiling(wRpt_Macau_Share_CNY	*-1) *-1 else ceiling(wRpt_Macau_Share_CNY)   end),
		wRpt_Macau_NonShare_HKD=(case when wRpt_Macau_NonShare_HKD	<0 then ceiling(wRpt_Macau_NonShare_HKD	*-1) *-1 else ceiling(wRpt_Macau_NonShare_HKD) end),
		wRpt_Macau_NonShare_CNY=(case when wRpt_Macau_NonShare_CNY	<0 then ceiling(wRpt_Macau_NonShare_CNY	*-1) *-1 else ceiling(wRpt_Macau_NonShare_CNY) end),
		wRpt_Philip_HKD=(case when	wRpt_Philip_HKD					<0 then ceiling(wRpt_Philip_HKD			*-1) *-1 else ceiling(wRpt_Philip_HKD   ) end),
		wRpt_Philip_CNY= (case when	wRpt_Philip_CNY					<0 then ceiling(wRpt_Philip_CNY			*-1) *-1 else ceiling(wRpt_Philip_CNY   ) end),
		wRpt_Philip_PHP= (case when	wRpt_Philip_PHP					<0 then ceiling(wRpt_Philip_PHP			*-1) *-1 else ceiling(wRpt_Philip_PHP   ) end),
		wRpt_Philip_TWD= (case when	wRpt_Philip_TWD					<0 then ceiling(wRpt_Philip_TWD			*-1) *-1 else ceiling(wRpt_Philip_TWD   ) end),
		wRpt_Aust_AUD=(case when wRpt_Aust_AUD						<0 then ceiling(wRpt_Aust_AUD			*-1) *-1 else ceiling(wRpt_Aust_AUD   ) end),
		wRpt_Aust_HKD=(case when wRpt_Aust_HKD						<0 then ceiling(wRpt_Aust_HKD			*-1) *-1 else ceiling(wRpt_Aust_HKD   ) end),
		wRpt_Aust_CNY= (case when wRpt_Aust_CNY						<0 then ceiling(wRpt_Aust_CNY			*-1) *-1 else ceiling(wRpt_Aust_CNY   ) end),
		wRpt_Korea_KRW=(case when wRpt_Korea_KRW					<0 then ceiling(wRpt_Korea_KRW			*-1) *-1 else ceiling(wRpt_Korea_KRW   ) end),
		wRpt_Korea_CNY=(case when wRpt_Korea_CNY					<0 then ceiling(wRpt_Korea_CNY			*-1) *-1 else ceiling(wRpt_Korea_CNY   ) end),
		wRpt_Viet_HKD=(case when wRpt_Viet_HKD						<0 then ceiling(wRpt_Viet_HKD			*-1) *-1 else ceiling(wRpt_Viet_HKD   ) end),
		wRpt_Viet_CNY=(case when wRpt_Viet_CNY						<0 then ceiling(wRpt_Viet_CNY			*-1) *-1 else ceiling(wRpt_Viet_CNY   ) end),
		wRpt_Camb_HKD=(case when wRpt_Camb_HKD						<0 then ceiling(wRpt_Camb_HKD			*-1) *-1 else ceiling(wRpt_Camb_HKD   ) end),
		wRpt_Camb_CNY=(case when wRpt_Camb_CNY						<0 then ceiling(wRpt_Camb_CNY			*-1) *-1 else ceiling(wRpt_Camb_CNY   ) end),
		wRpt_Camb_USD=(case when wRpt_Camb_USD						<0 then ceiling(wRpt_Camb_USD			*-1) *-1 else ceiling(wRpt_Camb_USD   ) end)
	from #sPointExpenseList p
	where p.wRpt_ItemCode in ('ExpRemain', 'ExpRemainDedByComm','Exp', 'ExpCard')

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


		-- 計算現時需要提取現金(Total In HKD)
		Select @sCurTotComm=sum(wComm/s.wSettleFxRate/c.wFxRateDivide)
		from #sCommListDtlSum s
		left join dbo.fnGetCurrListByDate('','HKD', @pDate) c on c.wCurr =s.wSettleCurrCode
		where s.wTranType='CD' and s.wShowType IN ('A', 'E')

		-- 計算現時可提取現金(各種貨幣By wCompNo, wCurrCode)
		INSERT INTO #sInstCardDepositeLst (wCompNo, wCageCodeIn, wCurrCode, wCashChip , wSettleChip, wCashChipHKD)
		select m.wCompNo, m.wCageCodeIn, wCurrCode, sum(m.wStoreCashChip - m.wHoldChipAmt) as wCashChip, 0 as wSettleChip,
				sum((m.wStoreCashChip - m.wHoldChipAmt)/c.wFxRateDivide) as wCashChipHKD
		from mAgentBal m with (nolock)
		left join dbo.fnGetCurrListByDate('','HKD', @pDate) c on c.wCurr =m.wCurrCode
		where wAgentCodeIn=@sInstCardCodeIn
		group by m.wCompNo, m.wCageCodeIn, m.wCurrCode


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
			where s.wTranType='CD' and s.wShowType IN ('B', 'BG', 'BE')

			-- 計算現時可提取現金(各種貨幣By wCompNo, wCurrCode)
			INSERT INTO #sBPlayCardDepositeLst (wCompNo, wCageCodeIn, wCurrCode, wCashChip , wSettleChip, wCashChipHKD)
			select m.wCompNo, m.wCageCodeIn, wCurrCode, sum(m.wStoreCashChip - m.wHoldChipAmt) as wCashChip, 0 as wSettleChip,
					sum((m.wStoreCashChip - m.wHoldChipAmt)/c.wFxRateDivide) as wCashChipHKD
			from mAgentBal m with (nolock)
			left join dbo.fnGetCurrListByDate('','HKD', @pDate) c on c.wCurr =m.wCurrCode
			where wAgentCodeIn=@pInstantCardCodeInBPlay
			group by m.wCompNo, m.wCageCodeIn, m.wCurrCode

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
		END

		Select @sIsInternalUse=wInternalUse from dbo.mAgent with (nolock) where wAgentCodeIn=@sInstCardCodeIn and wStoreNegative ='Y' and wInternalUse ='Y'
		set @sIsInternalUse=isnull(@sIsInternalUse,'')
	END

	--Test
	--Select * From #sBFDrinkLst
	--Test

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Insert Other 2 #TempTable (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

	IF (@pCreateRec = 'Y')
	BEGIN
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Create Record (START) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		-------------------------------------------------------------------------------------
		--- Get RowID
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint, @sCageCodeIn nvarchar(10)
		Declare @sSettleDate datetime, @sSettleTranNo varchar(20), @sSettleSeqNo as nvarchar(6)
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
							(Select s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn from #sMthEndLst s where wC_Roll + wS_Roll +wI_Roll +wCI_Roll+wMI_Roll >0 and wTranType ='H' group by s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn) as s
			if @sRecCount >0
			 begin
				--------------------------------------
			    -- Rolling Header
				/*
				-- The process will handled by spa.eRollTranRecordInsertXML
				*/

		--print 'Step 7/Rollin A play: ' +cast (sysdatetime() as varchar)
		-- A Play Rolling
		--Select '#sMthEndLst', * from #sMthEndLst


		if isnull((Select count(*) from #sRollList where isnull(wShowType,'') IN ('', 'E')), 0)>0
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
									wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID, wSettleCurrCode)

				-- A Play RollTypeCode= C 轉碼轉入 即出咭
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType as wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'C' as wRollTypeCode,
						s.wRolling,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
						N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
						N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
						N'轉碼轉入' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@sInstCardCodeIn,
						@sInstCardCName,  @sInstCardLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn =s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, s.wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll,0)) as wRolling,
						max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
						max(r.wFxRateChip) as wFxRateChip,
						r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
						from #sMthEndLst r
						left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, SUM(wRolling) as wC_Roll,
											wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
									from
										#sUpdateRollTranLst
									where
										wRollTypeCode='C'
										AND wShowType IN ('', 'E')
									group by
										wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
									) as s on s.wCompNo =r.wCompNo
											AND s.wCageCodeIn = r.wCageCodeIn
											and s.wTableType =r.wTableType 
											AND s.wCardCode =r.wCardCode
											and s.wCurr=r.wCurrCode 
											AND s.wChipCode =r.wChipCode
											AND s.wPlayType = r.wPlayType
											and s.wIsMthInterestRoll =r.wIsMthInterestRoll
											and s.wIsLocalCapital =r.wIsLocalCapital
											and s.wFxRate=r.wFxRateRoll
											and s.wRefNoBPlay=r.wRefNoBPlay
											and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID,0)
											AND s.wShowType = r.wShowType
											AND s.wSettleCurrCode = r.wSettleCurrCode
						LEFT JOIN dbo.mSettlePeriod msp
							ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
						where isnull(s.wC_Roll,0)<>0 and wTranType ='D'
						group by 
							s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
							r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s

				union
				-- A Play RollTypeCode= MI  轉碼轉入 即出咭
				select  s.wCompNo,
						s.wCageCodeIn as wCageCodeIn,
						'' as wTranNo,
						s.wTableType as wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'MI' as wRollTypeCode,
						s.wRolling,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
						N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
						N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
						N'轉碼轉入' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@sInstCardCodeIn,
						@sInstCardCName,  @sInstCardLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, s.wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll,0)) as wRolling,
							max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
							max(r.wFxRateChip) as wFxRateChip,
							r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
							from #sMthEndLst r
							left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, SUM(wRolling) as wC_Roll,
											wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
										from
											#sUpdateRollTranLst
										where
											wRollTypeCode='MI'
											AND wShowType IN ('', 'E')
										group by
											wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
									) as s on s.wCompNo =r.wCompNo
												AND s.wCageCodeIn = r.wCageCodeIn
												and s.wTableType =r.wTableType 
												AND s.wCardCode =r.wCardCode
												and s.wCurr=r.wCurrCode 
												AND s.wChipCode =r.wChipCode
												AND s.wPlayType = r.wPlayType
												and s.wIsMthInterestRoll =r.wIsMthInterestRoll
												and s.wIsLocalCapital =r.wIsLocalCapital
												and s.wFxRate=r.wFxRateRoll
												and s.wRefNoBPlay=r.wRefNoBPlay
												and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID,0)
												AND s.wShowType = r.wShowType
												AND s.wSettleCurrCode = r.wSettleCurrCode
							LEFT JOIN dbo.mSettlePeriod msp
								ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
							where
								isnull(s.wC_Roll,0)<>0 
								and wTranType ='D'
							group by
								s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
								r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- A Play RollTypeCode= C    扣代理 轉碼
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'C' as wRollTypeCode,
						s.wRolling*-1,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
										N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
										N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@pAgentCodeIn,
						@sAgentCName,
						@sLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, s.wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll,0)) as wRolling,
							max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
							max(r.wFxRateChip) as wFxRateChip,
							r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
							from #sMthEndLst r
							left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, SUM(wRolling) as wC_Roll,
											wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
									from
										#sUpdateRollTranLst
									where
										wRollTypeCode='C'
										AND wShowType IN ('', 'E')
									group by
										wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
									) as s on s.wCompNo =r.wCompNo
													AND s.wCageCodeIn = r.wCageCodeIn
													and s.wTableType =r.wTableType
													and s.wCardCode =r.wCardCode
													and s.wCurr=r.wCurrCode
													and s.wChipCode =r.wChipCode
													AND s.wPlayType = r.wPlayType
													and s.wIsMthInterestRoll =r.wIsMthInterestRoll
													and s.wIsLocalCapital =r.wIsLocalCapital
													and s.wFxRate=r.wFxRateRoll
													and s.wRefNoBPlay=r.wRefNoBPlay
													and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
													AND s.wShowType = r.wShowType
													AND s.wSettleCurrCode = r.wSettleCurrCode
							LEFT JOIN dbo.mSettlePeriod msp
								ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
							where isnull(s.wC_Roll,0)<>0 and wTranType ='D'
							group by 
								s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
								r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- A Play RollTypeCode= MI    扣代理 轉碼
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'MI' as wRollTypeCode,
						s.wRolling*-1,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
										N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
										N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@pAgentCodeIn,
						@sAgentCName,
						@sLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, s.wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll,0)) as wRolling,
							max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
							max(r.wFxRateChip) as wFxRateChip,
							r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
							from #sMthEndLst r
							left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, SUM(wRolling) as wC_Roll,
											wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
										from
											#sUpdateRollTranLst
										where
											wRollTypeCode='MI'
											AND wShowType IN ('', 'E')
										group by
											wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
									) as s on s.wCompNo =r.wCompNo
													AND s.wCageCodeIn = r.wCageCodeIn
													and s.wTableType =r.wTableType
													and s.wCardCode =r.wCardCode
													and s.wCurr=r.wCurrCode
													and s.wChipCode =r.wChipCode
													AND s.wPlayType = r.wPlayType
													and s.wIsMthInterestRoll =r.wIsMthInterestRoll
													and s.wIsLocalCapital =r.wIsLocalCapital
													and s.wFxRate=r.wFxRateRoll
													and s.wRefNoBPlay=r.wRefNoBPlay
													and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
													AND s.wShowType = r.wShowType
													AND s.wSettleCurrCode = r.wSettleCurrCode
							LEFT JOIN dbo.mSettlePeriod msp
								ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
							where isnull(s.wC_Roll,0)<>0 and wTranType ='D'
							group by 
								s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
								r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
		END   
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;		     
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Create A #sRollTranDtl (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		--Test
		--Select '#sRollList', * from #sRollList
		--Select '#sMthEndLst', * from #sMthEndLst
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
									wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID, wSettleCurrCode)
				-- B Play, RollTypeCode=C
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'C' as wRollTypeCode,
						s.wRolling,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
						N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
						N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
						N'轉碼(' + s.wShowType + N'數)轉入' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						CASE WHEN s.wIsEasyBet = 'Y' THEN @sEasyBetBPlayCodeIn ELSE @sInstCardCodeIn END,
						@sInstCardCName,  @sInstCardLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, s.wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll_B_Play,0)) as wRolling,
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
								max(r.wFxRateChip) as wFxRateChip,
								r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
								from #sMthEndLst r
								left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, sum(wRolling) as wC_Roll_B_Play,
													wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
											from
												#sUpdateRollTranLst
											where
												wRollTypeCode='C'
												AND wShowType IN ('B', 'BE')
											group by
												wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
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
													and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
													AND s.wShowType = r.wShowType
													AND s.wSettleCurrCode = r.wSettleCurrCode
								LEFT JOIN dbo.mSettlePeriod msp
									ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
								where isnull(s.wC_Roll_B_Play,0) <> 0 and wTranType ='D'
								group by 
									s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
									r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- B Play, RollTypeCode=MI
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'MI' as wRollTypeCode,
						s.wRolling,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
						N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
						N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
						N'轉碼(' + s.wShowType + N'數)轉入' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						CASE WHEN s.wIsEasyBet = 'Y' THEN @sEasyBetBPlayCodeIn ELSE @sInstCardCodeIn END,
						@sInstCardCName,  @sInstCardLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, s.wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, wTelbSessionID, wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wMI_Roll_B_Play,0)) as wRolling,
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
								max(r.wFxRateChip) as wFxRateChip,
								r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
								from #sMthEndLst r
								left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, sum(wRolling) as wMI_Roll_B_Play,
													wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
											from
												#sUpdateRollTranLst
											where
												wRollTypeCode='MI'
												AND wShowType IN ('B', 'BE')
											group by
												wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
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
													and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
													AND s.wShowType = r.wShowType
													AND s.wSettleCurrCode = r.wSettleCurrCode
								LEFT JOIN dbo.mSettlePeriod msp
									ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
								where isnull(s.wMI_Roll_B_Play,0) <> 0 and wTranType ='D'
								group by 
									s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
									r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- 即出咭 BX Play, RollTypeCode=C
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'C' as wRollTypeCode,
						s.wRolling,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
						N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
						N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
						N'轉碼(BX數)轉入' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@sInstCardCodeIn,
						@sInstCardCName,  @sInstCardLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, 'BX' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll_BX_Play,0)) as wRolling,
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
								max(r.wFxRateChip) as wFxRateChip,
								r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
								from #sMthEndLst r
								left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, sum(wRolling) as wC_Roll_BX_Play,
													wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
											from
												#sUpdateRollTranLst
											where
												wRollTypeCode='C'
												AND wShowType IN ('BX')
											group by
												wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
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
													and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
													AND s.wShowType = r.wShowType
													AND s.wSettleCurrCode = r.wSettleCurrCode
								LEFT JOIN dbo.mSettlePeriod msp
									ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
								where isnull(s.wC_Roll_BX_Play,0) <> 0 and wTranType ='D'
								group by 
									s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
									r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- 即出咭 BX Play, RollTypeCode=MI
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'MI' as wRollTypeCode,
						s.wRolling,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
						N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
						N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬]'+
						N'轉碼(BX數)轉入' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@sInstCardCodeIn,
						@sInstCardCName,  @sInstCardLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, 'BX' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wMI_Roll_BX_Play,0)) as wRolling,
								max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
								max(r.wFxRateChip) as wFxRateChip,
								r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
								from #sMthEndLst r
								left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, sum(wRolling) as wMI_Roll_BX_Play,
													wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
											from
												#sUpdateRollTranLst
											where
												wRollTypeCode='MI'
												AND wShowType IN ('BX')
											group by
												wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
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
													and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
													AND s.wShowType = r.wShowType
													AND s.wSettleCurrCode = r.wSettleCurrCode
								LEFT JOIN dbo.mSettlePeriod msp
									ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
								where isnull(s.wMI_Roll_BX_Play,0) <> 0 and wTranType ='D'
								group by 
									s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
									r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- 代理 B Play, RollTypeCode=C
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'C' as wRollTypeCode,
						s.wRolling*-1,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
										N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
										N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬](' + s.wShowType + N'數)' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@pAgentCodeIn,
						@sAgentCName,
						@sLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, s.wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll_B_Play,0)) as wRolling,
							max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
							max(r.wFxRateChip) as wFxRateChip,
							r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
							from #sMthEndLst r
							left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, SUM(wRolling) as wC_Roll_B_Play,
													wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
										from
											#sUpdateRollTranLst
										where
											wRollTypeCode='C'
											AND wShowType IN ('B', 'BE')
										group by
											wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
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
													and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
													AND s.wShowType = r.wShowType
													AND s.wSettleCurrCode = r.wSettleCurrCode
							LEFT JOIN dbo.mSettlePeriod msp
								ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
							where isnull(s.wC_Roll_B_Play,0) <> 0 and wTranType ='D'
							group by 
								s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
								r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- 代理 B Play, RollTypeCode=MI
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'MI' as wRollTypeCode,
						s.wRolling*-1,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
										N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
										N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬](' + s.wShowType + N'數)' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@pAgentCodeIn,
						@sAgentCName,
						@sLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, s.wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wMI_Roll_B_Play,0)) as wRolling,
							max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
							max(r.wFxRateChip) as wFxRateChip,
							r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
							from #sMthEndLst r
							left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, sum(wRolling) as wMI_Roll_B_Play,
													wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
										from
											#sUpdateRollTranLst
										where
											wRollTypeCode='MI'
											AND wShowType IN ('B', 'BE')
										group by
											wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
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
												and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
												AND s.wShowType = r.wShowType
												AND s.wSettleCurrCode = r.wSettleCurrCode
							LEFT JOIN dbo.mSettlePeriod msp
								ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
							where isnull(s.wMI_Roll_B_Play,0) <> 0 and wTranType ='D'
							group by 
								s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
								r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- 代理 BX Play, RollTypeCode=C
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'C' as wRollTypeCode,
						s.wRolling*-1,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
										N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
										N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬](BX數)' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@pAgentCodeIn,
						@sAgentCName,
						@sLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, 'BX' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wC_Roll_BX_Play,0)) as wRolling,
							max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
							max(r.wFxRateChip) as wFxRateChip,
							r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
							from #sMthEndLst r
							left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, sum(wRolling) as wC_Roll_BX_Play,
													wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
											from
												#sUpdateRollTranLst
											where
												wRollTypeCode='C'
												AND wShowType IN ('BX')
											group by
												wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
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
													and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
													AND s.wShowType = r.wShowType
													AND s.wSettleCurrCode = r.wSettleCurrCode
							LEFT JOIN dbo.mSettlePeriod msp
								ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
							where isnull(s.wC_Roll_BX_Play,0) <> 0 and wTranType ='D'
							group by 
								s.wCompNo, s.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
								r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s
				union
				-- 代理 BX Play, RollTypeCode=MI
				select  s.wCompNo,
						s.wCageCodeIn,
						'' as wTranNo,
						s.wTableType,
						s.wChipCode,
						s.wCurrCode,
						s.wCardCode as wCardCode,
						'MI' as wRollTypeCode,
						s.wRolling*-1,
						CASE WHEN s.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +
										N' 日期:'+convert(nvarchar(16), @sCurDateTime,120)+
										N' 即出:'+dbo.FormatNumber (cast(s.wRolling as decimal (38, 4))/10000,4,1)+N'萬](BX數)' as wRemark,
						'KEY' as wSetType,
						ISNULL(wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00') as wPeriodCodeIn,
						@pAgentCodeIn,
						@sAgentCName,
						@sLineGrp,
						(Select Top 1 wCName from dbo.mCage where wCageCodeIn = s.wCageCodeIn) as wCageName,
						wFxRateCurrToLocal as wFxRate, 'BX' as wShowType, s.wPlayType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRateRoll, s.wRefNoBPlay, s.wFxRateChip, s.wTelbSessionID, s.wSettleCurrCode
				from (Select r.wCompNo, r.wCageCodeIn, r.wTableType, r.wCardCode, r.wChipCode, r.wCurrCode, sum(isnull(s.wMI_Roll_BX_Play,0)) as wRolling,
							max(r.wFxRateCurrToLocal) as wFxRateCurrToLocal, r.wPlayType, r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay,
							max(r.wFxRateChip) as wFxRateChip,
							r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode
							from #sMthEndLst r
							left join (Select wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, sum(wRolling) as wMI_Roll_BX_Play,
													wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, max(wFxRateChip) as wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode
										from
											#sUpdateRollTranLst
										where
											wRollTypeCode='MI'
											AND wShowType IN ('BX')
										group by
											wCompNo, wCageCodeIn, wTableType, wCardCode, wCurr, wChipCode, wPlayType, wShowType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID, wIsEasyBet, wSettleCurrCode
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
												and isnull(s.wTelbSessionID,0)=isnull(r.wTelbSessionID ,0)
												AND s.wShowType = r.wShowType
												AND s.wSettleCurrCode = r.wSettleCurrCode
							LEFT JOIN dbo.mSettlePeriod msp
								ON msp.wCompNo = r.wCompNo AND msp.wCageCodeIn = r.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
							where isnull(s.wMI_Roll_BX_Play,0) <> 0 and wTranType ='D'
							group by 
								r.wCompNo, r.wCageCodeIn, r.wTableType, r.wCardCode, r.wCurrCode, r.wChipCode, r.wPlayType, 
								r.wIsMthInterestRoll, r.wIsLocalCapital, r.wFxRateRoll, r.wRefNoBPlay, r.wTelbSessionID, msp.wPeriodCodeIn, s.wIsEasyBet, s.wShowType, s.wSettleCurrCode) as s

		END

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Create B #sRollTranDtl (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		-- Get B /BX TranNo by RefNo B /BX 數 要入番原本條Tran. No 否則當Void 即出時找不到
		update e set
			e.wTranNo=rt.wTranNo
		from
			#sRollTranDtl e
		inner join
			eRollTran rt WITH (NOLOCK) on rt.wRefNoBPlay =e.wRefNoBPlay
		where
			e.wAgentCodeIn =@pAgentCodeIn
			and isnull(e.wShowType, '') in ('B', 'BE', 'BX') and isnull(e.wRefNoBPlay,'')<>''


		-- Update Tran No by TelbSession ID
		update e set
			e.wTranNo=rt.wTranNo
		from
			#sRollTranDtl e
		inner join
			eRollTran rt WITH (NOLOCK) on rt.wTranNo =e.wTelbSessionID
		where
			e.wAgentCodeIn =@pAgentCodeIn
			and isnull(e.wTelbSessionID,'')<>''


		-- use wTranNo to find real TelBSessionID
		-- 代理
		update e set
			e.wTelbSessionID =rt.wTelbSessionID
		from
			#sRollTranDtl e
		inner join
			eRollTran rt WITH (NOLOCK) on rt.wTranNo =e.wTelbSessionID
		where
			e.wAgentCodeIn =@pAgentCodeIn
			and isnull(e.wTelbSessionID,'')<>''

		-- 即出咭
		update e set
			e.wTranNo='',
			e.wTelbSessionID ='9999999999'
		from
			#sRollTranDtl e
		inner join
			eRollTran rt WITH (NOLOCK) on rt.wTranNo =e.wTelbSessionID
		where
			e.wAgentCodeIn != @pAgentCodeIn
			and isnull(e.wTelbSessionID,'')<>''

		-- skip left join is null case
		update e set
			e.wFxRateChip=1
		from
			#sRollTranDtl e
		where wFxRateChip is null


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
			isnull(e.wShowType,'') IN ('', 'E')
			and isnull(e.wTranNo,'') =''


		-- 如果, 有Roling 未離場Status='O', 先處理相對同類先
		;with cteOpenRoll as (
			Select
				d.wAgentCodeIn, d.wCompNo, d.wCageCodeIn, h.wCardCode, h.wChipCode, d.wCurrCode, isnull(h.wPlayType,'') as wPlayType, max(d.wIsLocalCapital) as wIsLocalCapital
			from
				dbo.eRollTran h WITH (NOLOCK)
			inner join
				dbo.eRollTranDtl d WITH (NOLOCK) on d.wTranNo =h.wTranNo
			where
				h.wStatus='O' and isnull(h.wShowType ,'') in ('', 'E')
				and d.wAgentCodeIn in (Select wAgentCodeIn from #sRollTranDtl)
				and d.wYear +d.wMonth = @sYearMth
			group by
				d.wAgentCodeIn, d.wCompNo, d.wCageCodeIn, h.wCardCode, h.wChipCode, d.wCurrCode, isnull(h.wPlayType,'')
		)
		update s
			set s.wSortKey =0
		from
			#sRollTranDtl s
		inner join
			cteOpenRoll r on r.wAgentCodeIn=s.wAgentCodeIn
							and r.wCompNo=s.wCompNo AND r.wCageCodeIn = s.wCageCodeIn and r.wCardCode =s.wCardCode
							and r.wChipCode=s.wChipCode and r.wCurrCode=s.wCurrCode
							and r.wPlayType=isnull(s.wPlayType,'') and r.wIsLocalCapital=s.wIsLocalCapital

		END
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;        
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Update #sRollTranDtl (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time


		BEGIN TRAN InstantTran
			Declare @cuCurr varchar(3)
			Declare @cuComm numeric(18,4)

			-- using Transfer Center
			DECLARE @sXMLStr nvarchar(max)
			DECLARE @sGuid varchar(30)
			DECLARE @sTransferCtrRtnCode int
			DECLARE @sTransferCtrErrMessage nvarchar(2000)

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceBeginTranTime = @sLogTraceCurTime;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Begin Tran (START) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
			--------------------------------------------------------------------
			-- Create Agent Lock for preventing duplicated process By Same Agent
			------------------------------------------------------------
			if exists (Select *
						from
							dbo.eAgentLock with (nolock)
						where
							wActionCode ='INSTANT_PROCESS' and wStatus ='O'
							--and wCurDateTime >=DATEADD (MINUTE,-5, dbo.fnUTC8Now())
							and wAgentCodeIn  =@pAgentCodeIn
					   )
			begin
				set @sRtnStatus= 'Duplicated Process By Same Agent'
				raiserror (@sRtnStatus, 11, 1)
			end
			else
			begin
				set @sLock_XMLStr=(Select
				(SELECT
					RowID=0
					,wCompNo =@pCompNo
					,wCageCodeIn=@pCageCodeIn
					,wCurDateTime=dbo.fnUTC8Now()
					,wAgentCodeIn=@pAgentCodeIn
					,wActionCode='INSTANT_PROCESS'
					,wToken=lower(@sLogProcessKey)
					,wExt=0
					,wFailCnt=0
					,wStatus='O'
					,wReqLock=1
					,wUpdBy=@pUpdBy
					,wUpdDt=dbo.fnUTC8Now()
					,wHasIVR=0
					,wIVRInputPwd=null
					,wIVRAgentCodeIn=null
					,wMacAddr=null
					,wExpireDateTime=dateadd(minute, 5, dbo.fnUTC8Now())
					,wAuthID=null
					,wRemark=''
					,wMachineName=@@SERVERNAME
				 FOR XML RAW('Record'), Type
				 )
				FOR XML PATH('DataSet')
				)
				insert into #sAgentLockLst (RowID, wAgentCodeIn, wAgentCode_Display)
					exec spa.SetAgentLock @sLock_XMLStr, 'I', @sCompNoMain  , '',  @sLock_ErrCode Output, @sLock_ErrMsg Output

				if not exists (Select * from #sAgentLockLst) or @sLock_ErrCode>0
				begin
					set @sRtnStatus= 'Cannot Create Agent Lock Record'
					raiserror (@sRtnStatus, 11, 1)
				end
			end


		Select @sCheckAmt =sum(isnull(wCurTotComm,0)-isnull(wExpRemain,0))
			From #sMthEndLst e
			Where wTranType ='H'

		---
		if (isnull(@sCheckAmt,0)<=0)
		begin
			set @sRtnStatus ='NO COMMISSION'
			set @sSettleTranNo =''
			raiserror (@sRtnStatus, 11, 1)
		END
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;        
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process AgentLock (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		-------------------------------------------------------------------------------------
		set @sSettleDate = @pDate
		--Select @sCageCodeIn = wCageCodeIn From #sLocCompList Where wCompNo= @sCompNoMain;
		-- #1
		Select @sCageCodeIn = wCageCodeIn From #sLocCompList Where wCompNo= @sCompNoMain AND wCageCodeIn = @sCageCodeInMain; -- #1
		if isnull(@sCageCodeIn,'')=''
		begin
			Select Top 1 @sCageCodeIn=wCageCodeIn From #sLocCompList
		end

		EXEC spaGetInstantRefer  @sCompNoMain, @rtn = @sSettleSeqNo output;
		Set @sSettleTranNo = CAST(@sCompNoMain as varchar(2)) + '_' + @sYearMthDay + '_' + @sSettleSeqNo;

		--print 'Step 2:' +cast (sysdatetime() as varchar)
		-- Get Customer Code In if exist else create new in mCustomer
		declare @sCustomerRid VARCHAR(14)
		set @sCustomerRid=''
		Select Top 1 @sCustomerRid=RowID from dbo.mCustomer c where wAgentCodeIn=@sExpCard2CodeIn and wCustCName =@sExpCard2CName and c.wStatus='A' and isnull(c.wGroup,'')=''
		if @sCustomerRid=''
		begin
			Set @sRecCount = 2
			EXEC spa.GetRowID_Mut @sCompNoMain, 'mCustomer', @sRecCount, @sRID output ;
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
		Select Top 1 @sCustomerRid=RowID from dbo.mCustomer where wStatus='A' and wAgentCodeIn=@sDiffCardCodeIn and wCustCName = @sDiffCardCName
		if @sCustomerRid=''
		begin
			Set @sRecCount = 2
			EXEC spa.GetRowID_Mut @sCompNoMain, 'mCustomer', @sRecCount, @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)


			insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
									wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
					SELECT @sStartRID as RowID, @pCompNo, @sCageCodeIn, @sDiffCardCodeIn,  @sDiffCardCName , null as wCustEName, null as wNickName,
									null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, @pUpdBy as wUpdBy, getdate() as wUpdDt,
									null as wIDNo, null as wEliteCodeIn
			set  @sCustomerRid=@sStartRID
		end
		insert into #sCardList (wType , wAgentCodeIn )
			Select 'DiffCardCust', @sCustomerRid

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process mCustomer (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		-------------------------------------------------------------------------------------
		--- Create eSettleTranInstantDtl
		Select @sRecCount = count(*)+1 from #sMthEndLst;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtl', @sRecCount, @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)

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
				 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID)
			Select @sStartRID +wRowId,
				 @sCompNoMain, @sCageCodeIn, @sSettleTranNo, @sYearMth, @sSettleDate, @sCurDateTime, @pShift, @pSettleType, e.wCompNo, e.wAgentCodeIn, wDnAgentCodeIn, e.wSettleCurrCode,
				 wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate,
				 wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink,
				 wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink,
				 wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wBFPenalty,
				 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wCurTotDrinkRemain_Share + wCurTotDrinkRemain_NonShare,
				 wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, 0, null as wSettleLevel, wTranType, 'O', @pLineGrp, wBonusType, wCondition, @pUpdBy, @sCurDateTime,
				 wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, @pLocationGrp,
				 wTableType, wCardCode, wCurrCodeLocal, wFxRateCurrToLocal,wFxRateDivideCurrToLocal,
				 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wPlayType, e.wIsMthInterestRoll , e.wIsLocalCapital, e.wFxRateRoll, e.wRefNoBPlay, e.wFxRateChip, e.wTelbSessionID
			From #sMthEndLst e
				Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
			Where m.wAgentCodeIn Not In
				(select wAgentCodeIn from #sAgentUnShowList) and
				((wC_Roll+wI_Roll+wS_Roll+wCI_Roll+wMI_Roll)<>0 or
				 (wCurTotExp + wCurTotExp_Card)<>0 or wExpRemain <>0)
				 and e.wTranType in ('H','D')

		------- Update Drink Group
		Update eSettleTranInstantDtl Set wDrinkGrp=c.wDrinkGrp from dbo.eSettleTranInstantDtl s
			inner join mCompany c on c.wCompNo = s.wSettleCompNo
			Where wSettleTranNo = @sSettleTranNo and wTranType='H'
		------- Update Level (99 - 其他戶口, 98-獎金)
		Update eSettleTranInstantDtl Set wSettleLevel=0
			Where wSettleTranNo = @sSettleTranNo And wTranType='D' And wAgentCodeIn=wDnAgentCodeIn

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
		left join (Select wAgentCodeIn, wCompNo, wCageCodeIn, wCurr, wCardCode, wPlayType,
						-- C
						sum((case when wShowType IN ('', 'E')  and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
						0 as wC_Comm_A_Play,
						sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
						sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_B_Play,
						sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
						sum((case when wShowType='BX' and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_B_BX_Play,
						-- MI
						sum((case when wShowType IN ('', 'E')  and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
						0 as wMI_Comm_A_Play,
						sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
						sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_B_Play,
						sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
						sum((case when wShowType='BX' and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_B_BX_Play,

						wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay
					from
						#sRollList
					group by
						wAgentCodeIn, wCompNo, wCageCodeIn, wCurr, wCardCode, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay) as r
						on r.wAgentCodeIn =e.wAgentCodeIn and r.wCompNo=e.wSettleCompNo AND r.wCageCodeIn = e.wCageCodeIn and r.wCurr =e.wCurrCode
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
		left join (Select roll.wAgentCodeIn, roll.wCompNo, roll.wCageCodeIn,
						-- C
						sum((case when wShowType IN ('', 'E') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
						0 as wC_Comm_A_Play,
						sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
						sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_B_Play,
						sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
						sum((case when wShowType='BX' and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='C' then wComm else 0 end)) as wC_Comm_B_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='C' then round(wComm/cu.wFxRateDivideDaily,0,0) else 0 end)) as wC_CommCurLocal_B_BX_Play,
						-- MI
						sum((case when wShowType IN ('', 'E') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
						0 as wMI_Comm_A_Play,
						sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
						sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_B_Play,
						sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
						sum((case when wShowType='BX' and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='MI' then wComm else 0 end)) as wMI_Comm_B_BX_Play,
						sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='MI' then round(wComm/cu.wFxRateDivideDaily,0,0) else 0 end)) as wMI_CommCurLocal_B_BX_Play
					from #sRollList roll
						Left Join #sCurrList cu on cu.wCurr = roll.wCurr and cu.wToCurr = roll.wSettleCurrCode
					group by roll.wAgentCodeIn, roll.wCompNo, roll.wCageCodeIn) as r
						on r.wAgentCodeIn =e.wAgentCodeIn and r.wCompNo=e.wSettleCompNo
		Where wSettleTranNo = @sSettleTranNo And wTranType='H' And e.wAgentCodeIn<>e.wDnAgentCodeIn

		-- Move Expense Amount But no rolling to Highest Commission CompNo
		select Top 1 @sMaxComm_CompNo = wSettleCompNo, @sMaxComm_CageCodeIn = wCageCodeIn
		from dbo.eSettleTranInstantDtl
		where wCommission >0 and wSettleTranNo = @sSettleTranNo and wTranType ='H'
		order by wCommission desc

		if @sMaxComm_CompNo >0 begin
			update eSettleTranInstantDtl set wCommission =wCommission +
															isnull(
															(Select sum(wCommission) from  eSettleTranInstantDtl
																where wCommission < 0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo!=@sMaxComm_CompNo ), 0)
			where wCommission >0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo=@sMaxComm_CompNo AND wCageCodeIn = @sMaxComm_CageCodeIn


			-- Reset to Zero when Commission is -ve
			update eSettleTranInstantDtl set wCommission =0
				where wCommission < 0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo!=@sMaxComm_CompNo

			-- For HKD
			update eSettleTranInstantDtl set wCommissionHKD =wCommissionHKD +
															isnull(
															(Select sum(wCommissionHKD) from  eSettleTranInstantDtl
																where wCommissionHKD < 0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo!=@sMaxComm_CompNo ), 0)
			where wCommissionHKD >0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo=@sMaxComm_CompNo AND wCageCodeIn = @sMaxComm_CageCodeIn

			-- Reset to Zero when Commission is -ve
			update eSettleTranInstantDtl set wCommissionHKD =0
				where wCommissionHKD < 0 and wSettleTranNo = @sSettleTranNo and wTranType ='H' and wSettleCompNo !=@sMaxComm_CompNo

		end

		-------
		--個位數
		update eSettleTranInstantDtl set wCommissionCutoff =wCommission
				    where wSettleTranNo = @sSettleTranNo and wTranType ='H'


		-------For HKD
		update eSettleTranInstantDtl set wCommissionCutoffHKD =wCommissionHKD
				    where wSettleTranNo = @sSettleTranNo and wTranType ='H' and wCommissionHKD is not null

		-------
		--select * from eSettleTranInstantDtl where wSettleTranNo =@sSettleTranNo		
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process eSettleTranInstantDtl (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		-------------------------------------------------------------------------------------
		--- 獎金類: 轉C 及 獎金
		declare @sCompFinalDescLst nvarchar(100)
		declare @sfinalCompNo INT, @sfinalCName nvarchar(30)
		declare @sRoll nvarchar(30)
		set @sCompFinalDescLst=''
		DECLARE gComp_cursor CURSOR FOR
			Select f.wCompNo, m.wCName from #sCompList_Instant f
			LEFT join mCompany m on m.wCompNo=f.wCompNo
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
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstant', @sRecCount, @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)

		--print 'Step 3:' +cast (sysdatetime() as varchar)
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
			  wSettleCurrCode, wSettleFxRate,
			  wGlobalPointFxRateToLocal, wCommissionHKD, wCommissionCutoffHKD, wCustomerRid, wRemark, wEliteMember,
			  wToBPlayAgentCodeIn, wBPlaySettleRidLst,
			  wC_Roll_A_Play,   wC_Comm_A_Play,  wC_Roll_B_Play,  wC_Comm_B_Play,  wC_Roll_BX_Play,  wC_Comm_BX_Play,  wC_Roll_B_BX_Play,  wC_Comm_B_BX_Play,
			  wMI_Roll_A_Play, wMI_Comm_A_Play, wMI_Roll_B_Play, wMI_Comm_B_Play, wMI_Roll_BX_Play, wMI_Comm_BX_Play, wMI_Roll_B_BX_Play, wMI_Comm_B_BX_Play,
			  wAuthBy, wUpLvlAgentCodeIn, wToEasyBetAgentCodeIn)
			select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)),
					@sCompNoMain, @sCageCodeIn, @sSettleTranNo, @sYearMth, @sSettleDate, @sCurDateTime, @pShift,@pSettleType,
					e.wAgentCodeIn, MAX(wCurrCode), Max(wFxRate), SUM(isnull(wC_Roll,0)), SUM(isnull(wC_Comm,0)), SUM(isnull(wC_Drink,0)),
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
					MAX(e.wUpdBy), MAX(e.wUpdDt), @pLineGrp, MAX(e.wUpdBy), MAX(e.wUpdDt), @sInstCard, @sExpCard1 , @sExpCard2, @sBFExpCard, 'NORMAL', @sAgentHistRID,
					@sDeductExpOpt, @sRefChipMoveTranNo, @pLocationGrp,
					e.wCurrCode, MAX(e.wFxRateDivideCurrToHKD),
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
					SUM(isnull(wMI_Roll_B_BX_Play,0)), SUM(isnull(wMI_Comm_B_BX_Play,0)),
					@pAuthby, @sUpLvlAgentCodeIn, @sEasyBetBPlayCodeIn
				from dbo.eSettleTranInstantDtl e
				Where wTranType='H' And wSettleTranNo=@sSettleTranNo
				Group by wAgentCodeIn, e.wCurrCode

		update h set	h.wBFDrink=s.wBFDrink,
						h.wBFExp=s.wBFExp,
						h.wBFExpDeduct=s.wBFExpDeduct,
						h.wPenaltyDeduct=s.wPenaltyDeduct,
						h.wPenalty=s.wPenalty,
						h.wGlobalPoint_InHKD=s.wGlobalPoint_InHKD,
						h.wGlobalPoint_InForeignCurr=s.wGlobalPoint_InForeignCurr						
		  from dbo.eSettleTranInstant h
		  left join (Select @pAgentCodeIn as wAgentCodeIn,
				sum(e.wBFDrink) as wBFDrink,
				sum(e.wBFExp) as wBFExp,
				sum(e.wBFExpDeduct) as wBFExpDeduct,
				sum(e.wPenaltyDeduct) as wPenaltyDeduct,
				sum(e.wPenalty) as wPenalty,
				sum(e.wGlobalPoint_InHKD) as wGlobalPoint_InHKD,
				sum(e.wGlobalPoint_InForeignCurr) as wGlobalPoint_InForeignCurr
			from #sMthEndLst e where e.wTranType='H' ) as s on s.wAgentCodeIn=h.wAgentCodeIn
			where wSettleTranNo =@sSettleTranNo

		 update eSettleTranInstant set wCommissionCutoff= wCommission,
									   wCommissionCutoffHKD = wCommissionHKD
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

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process eSettleTranInstant (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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
				EXEC spa.GetRowID_Mut @sCompNoMain, 'mCustomer', @sRecCount, @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)

				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
									   wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @pAgentCodeIn,  @sCustCName , null as wCustEName, null as wNickName,
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, cast(@pUpdBy as bigint) as wUpdBy, getdate() as wUpdDt,
										null as wIDNo, null as wEliteCodeIn

				set  @sInstCustCodeIn=@sStartRID
			end
		end

		if @pInstantCardCodeInBPlay<>'' and isnull((Select count(*) from #sRollList where wShowType in ('B', 'BG', 'BX')), 0)>0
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
				EXEC spa.GetRowID_Mut @sCompNoMain, 'mCustomer', @sRecCount, @sRID output ;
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
			END

			IF (SELECT COUNT(RowID) FROM #sEasyBetBPlayLst) > 0
			BEGIN
				update e set wSettleInstantTranNo=@sSettleTranNo
				from dbo.eBPlayTranSettle e where e.RowID in (Select RowID from #sEasyBetBPlayLst)
			END
		end

		if @sEasyBetBPlayCodeIn<>'' and isnull((Select count(*) from #sRollList where wShowType in ('BE')), 0)>0
		begin
			declare @sEasyBetCustCName nvarchar(30)
			set @sEasyBetCustCodeIn=''
			Select Top 1 @sEasyBetCustCodeIn=c.RowID, @sEasyBetCustCName=c.wCustCName from dbo.mCustomer c
					left join mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn and m.wCName =c.wCustCName
					where m.wAgentCodeIn =@sEasyBetBPlayCodeIn and c.wStatus='A'

			-- Create a new record at Customer Master
			if isnull(@sEasyBetCustCodeIn,'')=''
			begin

				Set @sRecCount = 2
				EXEC spa.GetRowID_Mut @sCompNoMain, 'mCustomer', @sRecCount, @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)

				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
									   wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @sEasyBetBPlayCodeIn,  @sEasyBetCustCName , null as wCustEName, null as wNickName,
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, cast(@pUpdBy as bigint) as wUpdBy, getdate() as wUpdDt,
										null as wIDNo, null as wEliteCodeIn

				set  @sEasyBetCustCodeIn=@sStartRID
			END
			
		IF (SELECT COUNT(*) FROM #sRollList srl WHERE srl.wShowType = 'BE') > 0 BEGIN
			UPDATE e SET e.wSettleInstantTranNo = @sSettleTranNo
			FROM eTelebetTranSettle e
			INNER JOIN #sRollList srl
				ON srl.wAgentCodeIn = e.wAgentCodeIn
				AND srl.wCompNo = e.wCompNo
				AND srl.wCageCodeIn = e.wCageCodeIn
				AND srl.wShowType = 'BE'
				AND srl.wTelbSessionID = e.wSessionID
			WHERE 
				e.wAgentCodeIn = @pAgentCodeIn
				AND e.wYearMth = @sYear + @sMonth
				AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
				AND ISNULL(e.wSettleInstantTranNo, '') = ''
				AND e.wRollTypeCode IN ('C', 'MI')
		END

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process Special case (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
	END 

		-------------------------------------------------------------------------------------
		;with cteCommDtlSum as (
		-- 更新即出時的地區, 結算貨幣同貨幣有唔同, 就去晒澳門中央		
			Select
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END AS wSettleCompNo,
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END as wSettleCageCodeIn,
				c.wSettleCurrCode AS wCurrCode,
				sum(c.wComm / c.wSettleFxRate) as wComm
			from #sCommListDtlSum c
					where
					wTranType='HD'
					and wShowType IN ('A', 'E')
			GROUP BY
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END,
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END,
				c.wSettleCurrCode
		)
		insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                        wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                        wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                        wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                        wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark)
			Select
					c.wSettleCompNo, c.wSettleCageCodeIn , @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR',
					@sInstCardCodeIn, @sInstCardCName , null, 'HKD', c.wCurrCode, cu.wFxRateDaily as wFxRate, round(c.wComm,0,1), 0, 0, 0,
					'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼', 'O', null,
					0, 0, ISNULL(msp.wPeriodCodeIn, CAST(c.wSettleCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
					0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
					null, null, null, null, @sInstCustCodeIn, @sSettleTranNo, 'AP' as wKey,
					'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',存('+lc.wCName+N')轉碼佣金'
			from
				cteCommDtlSum c
			inner join
				#sLocCompList lc on lc.wCompNo=c.wSettleCompNo AND lc.wCageCodeIn = c.wSettleCageCodeIn -- #1
			left join
				#sCurrList cu on cu.wCurr =c.wCurrCode and cu.wToCurr ='HKD'
			LEFT JOIN
				dbo.mSettlePeriod msp ON msp.wCompNo = c.wSettleCompNo AND msp.wCageCodeIn = c.wSettleCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
			where
			round(c.wComm,0,1)<>0				

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Insert 1 #sChipTran (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		-------------------------------------------------------------------------------------------------------------------------------
		-- reused Date: 2015-10-27
		------------------------------------------------------------------------------------------------------------------------

		-- B Play Commission
		if @pInstantCardCodeInBPlay<>'' and  exists (Select wCurrCode from #sCommListDtlSum where wTranType='CD' and wShowType IN ('B'))
		BEGIN
			-- 好e投唔用B佣卡
			;with cteEasyBetBPlayLst AS (
				SELECT DISTINCT sebbpl.wRefNo
				FROM #sEasyBetBPlayLst sebbpl
			),			
			cteCommDtlSum as (
			-- 更新即出時的地區, 結算貨幣同貨幣有唔同, 就去晒澳門中央	
				Select
					CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END AS wSettleCompNo,
					CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END as wSettleCageCodeIn,
					c.wSettleCurrCode AS wCurrCode,
					sum(c.wComm / c.wSettleFxRate) as wComm,
					CASE WHEN sebbpl.wRefNo IS NULL THEN @pInstantCardCodeInBPlay ELSE @sEasyBetBPlayCodeIn END AS wAgentCodeIn,
					CASE WHEN sebbpl.wRefNo IS NULL THEN @sBPlayCardCName ELSE @sEasyBetCardCName END as wDepositor
				from
					#sCommListDtlSum c
				LEFT JOIN cteEasyBetBPlayLst sebbpl
					ON c.wRefNoBPlay = sebbpl.wRefNo
				where
					wTranType='HD'
					and wShowType in ('B', 'BX')
				group by
					CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END,
					CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END, 
					c.wSettleCurrCode, 
					sebbpl.wRefNo
			)
			insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark)
			Select
						c.wSettleCompNo, c.wSettleCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR',
						c.wAgentCodeIn, c.wDepositor , null, 'HKD', c.wCurrCode, cu.wFxRateDaily as wFxRate, round(c.wComm,0,1), 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼', 'O', null,
						0, 0, ISNULL(msp.wPeriodCodeIn, CAST(c.wSettleCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
						null, null, null, null, @sBPlayCardCustCodeIn, @sSettleTranNo+'B', 'BP' as wKey,		-- B Play
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',存('+lc.wCName+N')轉碼佣金'
			from
				cteCommDtlSum c
			inner join
				#sLocCompList lc on lc.wCompNo =c.wSettleCompNo AND lc.wCageCodeIn = c.wSettleCageCodeIn -- #1
			left join
				#sCurrList cu on cu.wCurr=c.wCurrCode  and cu.wToCurr ='HKD'
			LEFT JOIN
				dbo.mSettlePeriod msp ON msp.wCompNo = c.wSettleCompNo AND msp.wCageCodeIn = c.wSettleCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
			where
				round(c.wComm,0,1)<>0

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Insert 2 #sChipTran (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		END
		
		-- BE Comm
		if @pInstantCardCodeInBPlay<>'' and  exists (Select wCurrCode from #sCommListDtlSum where wTranType='CD' and wShowType IN ('BE'))
		BEGIN
			-- 好e投唔用B佣卡
			;with cteCommDtlSum as (
			-- 更新即出時的地區, 結算貨幣同貨幣有唔同, 就去晒澳門中央	
				Select
					CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END AS wSettleCompNo,
					CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END as wSettleCageCodeIn,
					c.wSettleCurrCode AS wCurrCode,
					sum(c.wComm / c.wSettleFxRate) as wComm,
					@sEasyBetBPlayCodeIn AS wAgentCodeIn,
					@sEasyBetCardCName as wDepositor
				from
					#sCommListDtlSum c
				
				where
					wTranType='HD'
					and wShowType in ('BE')
				group by
					CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END,
					CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END, 
					c.wSettleCurrCode
			)
			insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark)
			Select
						c.wSettleCompNo, c.wSettleCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR',
						c.wAgentCodeIn, c.wDepositor , null, 'HKD', c.wCurrCode, cu.wFxRateDaily as wFxRate, round(c.wComm,0,1), 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',勾取客戶('+@sCompFinalDescLst+N')轉碼', 'O', null,
						0, 0, ISNULL(msp.wPeriodCodeIn, CAST(c.wSettleCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
						null, null, null, null, @sEasyBetCustCodeIn, @sSettleTranNo+'B', 'BP' as wKey,		-- B Play
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N',存('+lc.wCName+N')轉碼佣金'
			from
				cteCommDtlSum c
			inner join
				#sLocCompList lc on lc.wCompNo =c.wSettleCompNo AND lc.wCageCodeIn = c.wSettleCageCodeIn -- #1
			left join
				#sCurrList cu on cu.wCurr=c.wCurrCode  and cu.wToCurr ='HKD'
			LEFT JOIN
				dbo.mSettlePeriod msp ON msp.wCompNo = c.wSettleCompNo AND msp.wCageCodeIn = c.wSettleCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
			where
				round(c.wComm,0,1)<>0

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Insert 3 #sChipTran (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		END
        
		-------------------------------------------------------------------------------------------------------------

		-- Insert to eSettleTranInstantDtlSum
		SELECT @sRecCount =  count(*)+1 from #sCommListDtlSum
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)

		insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
											wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
											wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct, wCommOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID, wPt_CurrCode, wPt_SettleCurrCode, wPt_FxRateDaily)
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), @sSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
			wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, 'NORMAL' as wType, wIsMthInterestRoll, wIsLocalCapital,
			wFxRateRoll, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct, wCommDtlOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID, 
			CASE WHEN wTranType = 'HD' THEN wCurrCode ELSE '' END,
			CASE WHEN wTranType = 'HD' THEN wSettleCurrCode ELSE '' END,
			CASE WHEN wTranType = 'HD' THEN wSettleFxRate ELSE 0 END
		from #sCommListDtlSum

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process 1 eSettleTranInstantDtlSum (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		-- B 數/BX 數 給與有關股東/公司
		DECLARE @sBPlayAgentCodeIn varchar(14)
		DECLARE @sBPlayRefNo varchar(20)
		DECLARE @sBPlayCompNo INT
		DECLARE @sBPlayCageCodeIn VARCHAR(14)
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
		DECLARE @sBPlayRefChipTranRID BIGINT

		DECLARE @sBPlayPeriodCodeIn varchar(14)
		-------------------------------------------------------------------------------------------------------------------
		DECLARE gBPlay_cursor CURSOR FOR
			SELECT
				e.wAgentCodeIn_Share,
				e.wRefNo,
				e.wCompNo,
				e.wCageCodeIn,
				e.wCurrCode,
				e.wShowType,
				SUM(e.wRolling) AS wRolling,
				round(e.wCommission_Other,0,1),
				m.wAgentCode,
				m.wCName,
				cu.wFxRate
			From #sBPlayTranSettle e
			inner join mAgent m with (nolock) on m.wAgentCodeIn =e.wAgentCodeIn_Share
			left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=e.wCurrCode
			where
				round(e.wCommission_Other,0,1)<>0
			GROUP BY
				e.wAgentCodeIn_Share,
				e.wRefNo,
				e.wCompNo,
				e.wCageCodeIn,
				e.wCurrCode,
				e.wShowType,
				round(e.wCommission_Other,0,1),
				m.wAgentCode,
				m.wCName,
				cu.wFxRate
		OPEN gBPlay_cursor;
		FETCH NEXT FROM gBPlay_cursor INTO @sBPlayAgentCodeIn, @sBPlayRefNo, @sBPlayCompNo, @sBPlayCageCodeIn, @sBPlayCurrCode, @sBPlayShowType, @sBPlayRolling, @sBPlayCommission, @sBPlayAgentCode, @sBPlayAgentCName, @sBPlayFxRate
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

			SET @sBPlayPeriodCodeIn = (SELECT msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = @sBPlayCompNo AND msp.wCageCodeIn = @sBPlayCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth)

			-- Create a new record at Customer Master
			if isnull(@sBPlayCustCodeIn,'')=''
			begin
				set @sBPlayCustCName=@sBPlayAgentCName
				Set @sRecCount = 1
				EXEC spa.GetRowID_Mut @sCompNoMain, 'mCustomer', @sRecCount, @sRID output ;
				SET @sStartRID = @sRID
				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
									   wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @sBPlayCustCodeIn,  @sBPlayCustCName , null as wCustEName, null as wNickName,
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, cast(@pUpdBy as bigint) as wUpdBy, getdate() as wUpdDt,
										null as wIDNo, null as wEliteCodeIn

				set  @sBPlayCustCodeIn=@sStartRID
			end
			set @sBPlayCommDesc=@sBPlayCurrCode +':'+ dbo.FormatNumber(@sBPlayCommission, 4,1)

			insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wKeyRefNo)
			Select
						@sBPlayCompNo, @sBPlayCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR',
						@pInstantCardCodeInBPlay, @sBPlayCardCName, null, 'HKD', @sBPlayCurrCode, @sBPlayFxRate as wFxRate, @sBPlayCommission, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'B數單:'+ @sBPlayRefNo +N' - 勾取客戶('+@sBPlayCommDesc+N')佣金差額, 給予['+ @sBPlayAgentCode+']',
						'O', null,
						0, 0, ISNULL(@sBPlayPeriodCodeIn, CAST(@sBPlayCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
						null, null, null, null, @sBPlayCardCustCodeIn, @sSettleTranNo+'S',
						 -- B Play with Share
						'BS' as wKey,
						-- B Ref No
						@sBPlayRefNo as wKeyRefNo


			set @sBPlayRefChipTranRID =0

			-- Insert to eSettleTranInstantDtlSum
			Set @sRecCount = 1
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
			SET @sStartRID = @sRID
			insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select  @sStartRID as RowID,
					@sSettleTranNo as wSettleTranNo,
					@pInstantCardCodeInBPlay as wAgentCodeIn,
					'S' as wTranType,
					@sBPlayCompNo as wSettleCompNo,
					@sBPlayCageCodeIn AS wSettleCageCodeIn,
					'' as wRollType,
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


			insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wKeyRefNo)
			Select
					   @sBPlayCompNo, @sBPlayCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS',
						@sBPlayAgentCodeIn, @sBPlayAgentCName , null, 'HKD', @sBPlayCurrCode, @sBPlayFxRate as wFxRate, @sBPlayCommission, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'B數單:'+ @sBPlayRefNo +N' - 勾取客戶('+@sBPlayCommDesc+N')佣金差額, 由['+@sBPlayCardCName+ N']存入',
						'O', null,
						0, 0, ISNULL(@sBPlayPeriodCodeIn, CAST(@sBPlayCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
						null, null, null, null, @sBPlayCustCodeIn, @sSettleTranNo+'S',
						'BS' as wKey,
						-- B Ref No
						@sBPlayRefNo as wKeyRefNo

			set @sBPlayRefChipTranRID =0

			-- Insert to eSettleTranInstantDtlSum
			Set @sRecCount = 1
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
			SET @sStartRID = @sRID
			insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select  @sStartRID as RowID,
					@sSettleTranNo as wSettleTranNo,
					@sBPlayAgentCodeIn as wAgentCodeIn,
					'S' as wTranType,
					@sBPlayCompNo as wSettleCompNo, @sBPlayCageCodeIn AS wSettleCageCodeIn, '' as wRollType,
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

			FETCH NEXT FROM gBPlay_cursor INTO @sBPlayAgentCodeIn, @sBPlayRefNo, @sBPlayCompNo, @sBPlayCageCodeIn, @sBPlayCurrCode, @sBPlayShowType, @sBPlayRolling, @sBPlayCommission, @sBPlayAgentCode, @sBPlayAgentCName, @sBPlayFxRate

		END
		CLOSE gBPlay_cursor
		DEALLOCATE gBPlay_cursor

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process BPlay eSettleTranInstantDtlSum (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		-- BX數產生的積分 給與有關股東/公司
		DECLARE @sBPlayPointAgentCodeIn varchar(14)
		DECLARE @sBPlayPointRefNo varchar(20)
		DECLARE @sBPlayPointCompNo INT
		DECLARE @sBPlayPointCageCodeIn VARCHAR(14)
		DECLARE @sBPlayPointCurrCode varchar(3)
		DECLARE @sBPlayPointShowType varchar(3)
		DECLARE @sBPlayPointRolling numeric(18,4)
		DECLARE @sBPlayPointCommission numeric(18,4)
		DECLARE @sBPlayPointAgentCode nvarchar(20)
		DECLARE @sBPlayPointAgentCName nvarchar(30)
		DECLARE @sBPlayPointFxRate numeric(12,6)
		DECLARE @sBPlayPointDesc nvarchar(100)
		DECLARE @sBPlayPointCustCodeIn varchar(14)
		DECLARE @sBPlayPointCustCName nvarchar(30)
		DECLARE @sBPlayPointRefChipTranRID bigint
		DECLARE @sBPlayPointSettleDrink	numeric(18,4)

		DECLARE @sBPlayPointPeriodCodeIn VARCHAR(14)
		-------------------------------------------------------------------------------------------------------------------
		DECLARE gBPlay_cursor CURSOR FOR
			SELECT	e.wAgentCodeIn_Drink,
					e.wRefNo,
					e.wCompNo,
					e.wCageCodeIn,
					e.wCurrCode,
					e.wShowType,
					e.wRolling,
					m.wAgentCode,
					m.wCName,
					cu.wFxRate,
					round(e.wSettleDrink,0,1) as wSettleDrnk
			From #sBPlayTranSettle e
			inner join mAgent m with (nolock) on m.wAgentCodeIn =e.wAgentCodeIn_Drink
			left join dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') as cu on cu.wCurr=e.wCurrCode
			where
				round(e.wSettleDrink,0,1)<>0
				and e.wShowType='BX'

		OPEN gBPlay_cursor;
		FETCH NEXT FROM gBPlay_cursor INTO @sBPlayPointAgentCodeIn, @sBPlayPointRefNo, @sBPlayPointCompNo, @sBPlayPointCageCodeIn, @sBPlayPointCurrCode, @sBPlayPointShowType, @sBPlayPointRolling,
											@sBPlayPointAgentCode, @sBPlayPointAgentCName, @sBPlayPointFxRate, @sBPlayPointSettleDrink

		WHILE @@FETCH_STATUS = 0
		BEGIN
			set @sBPlayPointCustCodeIn=''
			set @sBPlayPointCustCName=''
			Select Top 1 @sBPlayPointCustCodeIn=c.RowID, @sBPlayPointCustCName=c.wCustCName
					from
						dbo.mCustomer c
					left join
						mAgent m with (nolock) on m.wAgentCodeIn=c.wAgentCodeIn and m.wCName =c.wCustCName
					where
						m.wAgentCodeIn =@sBPlayPointAgentCodeIn and c.wStatus='A'

			-- Create a new record at Customer Master
			if isnull(@sBPlayPointCustCodeIn,'')=''
			begin
				set @sBPlayPointCustCName=@sBPlayPointAgentCName
				Set @sRecCount = 1
				EXEC spa.GetRowID_Mut @sCompNoMain, 'mCustomer', @sRecCount, @sRID output ;
				SET @sStartRID = @sRID
				insert into mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
									   wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
						SELECT @sStartRID as RowID, @pCompNo ,  @sCageCodeIn, @sBPlayPointAgentCodeIn,  @sBPlayPointCustCName , null as wCustEName, null as wNickName,
										null as wFeatureRemark, null as wLikeRemark, 'A' as wStatus, 'CHIP' as wType, cast(@pUpdBy as bigint) as wUpdBy, getdate() as wUpdDt,
										null as wIDNo, null as wEliteCodeIn

				set  @sBPlayPointCustCodeIn=@sStartRID
			end
			set @sBPlayPointDesc=@sBPlayPointCurrCode +':'+ dbo.FormatNumber(@sBPlayPointSettleDrink, 4,1)
			SET @sBPlayPeriodCodeIn = (SELECT msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = @sBPlayCompNo AND msp.wCageCodeIn = @sBPlayCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth)

			insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wKeyRefNo)
			Select
						@sBPlayPointCompNo, @sBPlayPointCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CR',
						@sPointPayAgentCodeIn, @sPointPayCardCName, null, 'HKD', @sBPlayPointCurrCode, @sBPlayPointFxRate as wFxRate, @sBPlayPointSettleDrink, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'BX數單:'+ @sBPlayPointRefNo +N' - '+  @sBPlayPointDesc+ N'積分, 給予['+ @sBPlayPointAgentCode+']',
						'O', null,
						0, 0, ISNULL(@sBPlayPeriodCodeIn, CAST(@sBPlayPointCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
						null, null, null, null, @sBPlayPointCustCodeIn, @sSettleTranNo+'S',
						 -- BX Play Drink
						'BD' as wKey,
						-- BX Ref No
						@sBPlayPointRefNo as wKeyRefNo


			set @sBPlayRefChipTranRID =0

			-- Insert to eSettleTranInstantDtlSum
			Set @sRecCount = 1
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
			SET @sStartRID = @sRID
			insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select  @sStartRID as RowID,
					@sSettleTranNo as wSettleTranNo,
					@sPointPayAgentCodeIn as wAgentCodeIn,
					'BD' as wTranType,
					@sBPlayPointCompNo as wSettleCompNo, @sBPlayPointCageCodeIn AS wSettleCageCodeIn, '' as wRollType,
					'' as wTableType,
					'' as wPlayType, '' as wChipCode,
					@sBPlayCurrCode as wCurrCode, '' as wCardCode,
					@sBPlayShowType as wShowType,
					@sBPlayRolling as wRolling,
					(@sBPlayPointSettleDrink * -1) as wComm,
					0 as wCommCutOff, 0 as wCommDiff,
					@sBPlayRefChipTranRID as wReferRID,
					'NORMAL' as wType, '' as wIsMthInterestRoll, '' as wIsLocalCapital, 0 as wFxRate,
					@sBPlayPointRefNo as wRefNoBPlay


			insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wKeyRefNo)
			Select
					   @sBPlayPointCompNo, @sBPlayPointCageCodeIn, @pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS',
						@sBPlayPointAgentCodeIn, @sBPlayPointAgentCName , null, 'HKD', @sBPlayPointCurrCode, @sBPlayFxRate as wFxRate, @sBPlayPointSettleDrink, 0, 0, 0,
						'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'BX數單:'+ @sBPlayPointRefNo +N' -'+@sBPlayPointDesc+ N'積分, 由['+@sPointPayCardCName+ N']存入',
						'O', null,
						0, 0, ISNULL(@sBPlayPeriodCodeIn, CAST(@sBPlayPointCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
						0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
						null, null, null, null, @sBPlayPointCustCodeIn, @sSettleTranNo+'S',
						'BD' as wKey,
						-- B Ref No
						@sBPlayPointRefNo as wKeyRefNo

			set @sBPlayRefChipTranRID =0

			-- Insert to eSettleTranInstantDtlSum
			Set @sRecCount = 1
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
			SET @sStartRID = @sRID
			insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
			Select  @sStartRID as RowID,
					@sSettleTranNo as wSettleTranNo,
					@sBPlayPointAgentCodeIn as wAgentCodeIn,
					'BD' as wTranType,
					@sBPlayPointCompNo as wSettleCompNo, @sBPlayPointCageCodeIn AS wSettleCageCodeIn, '' as wRollType,
					'' as wTableType,
					'' as wPlayType, '' as wChipCode,
					@sBPlayPointCurrCode as wCurrCode, '' as wCardCode,
					@sBPlayPointShowType as wShowType,
					@sBPlayPointRolling as wRolling,
					@sBPlayPointSettleDrink as wComm,
					0 as wCommCutOff, 0 as wCommDiff,
					@sBPlayRefChipTranRID as wReferRID,
					'NORMAL' as wType, '' as wIsMthInterestRoll, '' as wIsLocalCapital, 0 as wFxRate,
					@sBPlayPointRefNo as wRefNoBPlay

			FETCH NEXT FROM gBPlay_cursor INTO @sBPlayPointAgentCodeIn, @sBPlayPointRefNo, @sBPlayPointCompNo, @sBPlayPointCageCodeIn, @sBPlayPointCurrCode, @sBPlayPointShowType, @sBPlayPointRolling,
												@sBPlayPointAgentCode, @sBPlayPointAgentCName, @sBPlayPointFxRate, @sBPlayPointSettleDrink

		END
		CLOSE gBPlay_cursor
		DEALLOCATE gBPlay_cursor
		
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process BPlay Point eSettleTranInstantDtlSum (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		----------------------------------------
		-- add Point and Expense List
		SELECT @sRecCount =  count(*)+1 from #sPointExpenseList
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)

		insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
												wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
												wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct,
												wItemCode,
												wRpt_Macau_Share_HKD,
												wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_TWD,
												wRpt_Philip_PHP, wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
												wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD)
			Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wRpt_ItemCode)), @sSettleTranNo, @pAgentCodeIn, 'RPT',  0 as wSettleCompNo, '' AS wSettleCageCodeIn, '' as wRollType, '' as wTableType	, '' as wPlayType,
				'' as wChipCode, '' as wCurrCode, '' as wCardCode, '' as wShowType, 0 as wRolling, 0 as wComm, 0 as wCommCutOff, 0 as wCommDiff, 0 as wReferRID,
				'NORMAL' as wType, 'N' as wIsMthInterestRoll, 'N' as wIsLocalCapital,
				0 as wFxRateRoll, '' as wRefNoBPlay, '' as wGuid, 0 as wExpDeduct, 0 as wBFExpDeduct,
				-- Report Fields
				wRpt_ItemCode,
				wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_TWD,
                wRpt_Philip_PHP, wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
				wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD
			from #sPointExpenseList

		-- add Point and Expense List
		SELECT @sRecCount =  count(*)+1 from #sExpSettleDtlList
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)

		insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
												wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
												wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct,
												wItemCode,
												wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount,
												wPt_NonShareAmount, wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount)
			Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wType)), @sSettleTranNo, @pAgentCodeIn, 'PT',  0 as wSettleCompNo, '' AS wSettleCageCodeIn, '' as wRollType, '' as wTableType	, '' as wPlayType,
				'' as wChipCode, '' as wCurrCode, '' as wCardCode, '' as wShowType, 0 as wRolling, 0 as wComm, 0 as wCommCutOff, 0 as wCommDiff, 0 as wReferRID,
				'NORMAL' as wType, 'N' as wIsMthInterestRoll, 'N' as wIsLocalCapital,
				0 as wFxRateRoll, '' as wRefNoBPlay, '' as wGuid, 0 as wExpDeduct, 0 as wBFExpDeduct,
				-- Point Movment List
				wType as wItemCode,
				wLocationGrp, wCurrCode, wShareAmount,
                wNonShareAmount, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount
			from
				#sExpSettleDtlList

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process Point/Exp eSettleTranInstantDtlSum (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
	
		---------------------------------------------------------------------------------------------------------------------------
		--print 'Step 4:' +cast (sysdatetime() as varchar)
		--Test
		--select * from dbo.eSettleTranInstantDtlSum
		--select * from eSettleTranInstantDtl d where d.wSettleTranNo =@sSettleTranNo
		--select * from eChipTran where (wSettleInstantTranNo=@sSettleTranNo or wSettleInstantTranNo=@sSettleTranNo+'B')
		-------------------------------------------------------------------------------------
		--- Create BF Expense (eBFTran - wItemGrp='BFEXP')
		Select @sRecCount = count(distinct wagentcodein)+1 From #sMthEndLst Where wCommissionCutoff <0
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount)

		DECLARE @sPeriodCodeIn VARCHAR(14), @sNextPeriodCodeIn VARCHAR(14)

		SELECT @sPeriodCodeIn = msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp
		WHERE msp.wCompNo = @sCompNoMain AND msp.wCageCodeIn = @sCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth

		SELECT @sNextPeriodCodeIn = msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp
		WHERE msp.wCompNo = @sCompNoMain AND msp.wCageCodeIn = @sCageCodeIn AND msp.wYear + msp.wMonth = @sNextYearMth

		---
		Insert into eBFTran
				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn,
				  wFrAgentCodeIn, wCurrCode, wFxRate , wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,
				  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, wUpdBy, wUpdDt, wSettleInstantTranNo,
				  wInAmtHKD,
				  wOutAmtHKD, wTotSetAmtHKD)
		Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)),
				@sCompNoMain, @sCageCodeIn, ISNULL(@sPeriodCodeIn, CAST(@sCompNoMain as varchar(2)) +'_' + @sYearMth + '_00'), @sSettleDate, @pShift,
				@sCurDateTime, '', wAgentCodeIn, '',  @sLocationCurrCode,
				max((CASE WHEN @pGlobalPointFxRate is null THEN isnull(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) as wFxRate,
				ROUND(sum(wCommissionCutoff)*-1,0),
				0, '' as wExpirePeriod, '' as wActionType, 'BFEXP', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' as wRemark,'', 0,
				null as wLastSettleDate, ISNULL(@sNextPeriodCodeIn, CAST(@sCompNoMain as varchar(2)) +'_' + @sNextYearMth + '_00'),
				'O' as wStatus, @pUpdBy, @sCurDateTime, @sSettleTranNo,
				max((CASE WHEN @pGlobalPointFxRate is null THEN isnull(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) * ROUND(sum(wCommissionCutoff)*-1,0) as wInAmtHKD,
				0 as wOutAmtHKD, 0 as wTotSetAmtHKD
		From #sMthEndLst m
		WHERE wCommissionCutoff <0
				and wTranType ='H'
				Group by wAgentCodeIn

		Update eBFTran set wTranNo = RowID Where wCompNo=@sCompNoMain AND wCageCodeIn = @sCageCodeInMain And SUBSTRING(wPeriodCodeIn,4,6)= @sYearMth
						And wTranNo='' And wActionType ='' And wItemGrp='BFEXP' and wSettleInstantTranNo=@sSettleTranNo;
								
		-------------------------------------------------------------------------------------
		--- Create BF Expense Settle (eBFTran - wItemGrp='BFEXP')
		--- Create eBFTranSettle Record
		Select @sRecCount = count(*)+1 From #sBFExp Where wBFExpSettle >0;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTranSettle', @sRecCount, @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)

		---
		Insert into eBFTranSettle
				(RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wSettleInstantTranNo,
					wCurrCode, wFxRate, wAmountHKD)
		Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
				e.wCompNo, cg.wCageCodeIn, wBFExpRID,  wSettleRID, wBFExpSettle, @pUpdBy, @sCurDateTime, @sSettleTranNo,
				e.wCurrCode, e.wFxRate, (e.wBFExpSettle * e.wFxRate) as wAmountHKD
		From #sBFExp e
		LEFT Join #sLocCompList cg on cg.wCompNo = e.wCompNo AND cg.wCageCodeIn = e.wCageCodeIn -- #1
		Where wBFExpSettle >0;


		--- Update Header base on wBFExpRID
		Update e Set wTotSetAmt = wTotSetAmt + b.wBFExpSettle, wLastSettleDate = @sSettleDate,
					 wStatus = (CASE WHEN wTotSetAmt + b.wBFExpSettle = wInAmt THEN 'C' ELSE 'O' END)
			from dbo.eBFTran e Left Join #sBFExp b on b.wBFExpRID = e.RowID
			Where b.wBFExpRID is not null
		-------------------------------------------------------------------------------------
		Select @sRecCount = count(*)+1 From #sBFExp Where wBFExpSettle >0;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID output;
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
				e.wCompNo, cg.wCageCodeIn, ISNULL(msp.wPeriodCodeIn, CAST(e.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'), @sSettleDate, @pShift,
				@sCurDateTime, '', wAgentCodeIn, '', wCurrCode, wFxRate, 0 as wInAmt, wBFExpSettle as wOutAmt,
				'' as wExpirePeriod, 'ADJ' as wActionType, 'BFEXP', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'- 回'+ @sBFExpCardCName  as wRemark, @sSettleTranNo,
				0, null as wLastSettleDate, ISNULL(msp.wPeriodCodeIn, CAST(e.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
				'O', @pUpdBy, @sCurDateTime	,
				0 as wInAmtHKD, (wBFExpSettle * wFxRate) as wOutAmtHKD, 0 as wTotSetAmtHKD
		From #sBFExp e
		LEFT Join #sLocCompList cg on cg.wCompNo = e.wCompNo AND cg.wCageCodeIn = e.wCageCodeIn -- #1
		LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = e.wCompNo AND msp.wCageCodeIn = e.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
		Where wBFExpSettle >0
		---
		Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo=''
							And wActionType ='ADJ' And wItemGrp='BFEXP'
		---
		Update s set wSettleRID =b.RowID
			from dbo.eBFTranSettle s left join eBFTran b on b.wCompNo =s.wCompNo AND b.wCageCodeIn = s.wCageCodeIn and b.wSettleInstantTranNo =s.wSettleInstantTranNo
			where s.wSettleInstantTranNo =@sSettleTranNo and b.wAgentCodeIn =@pAgentCodeIn

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process 1 eBFTran (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		-------------------------------------------------------------------------------------

		;with cteTran as (
			Select c.wSettleCompNo as wCompNo, c.wSettleCageCodeIn AS wCageCodeIn, c.wSettleCurrCode AS wCurrCode,
				sum(wBFExpDeduct) as wTotalBFExp,
				(case when wShowType in ('','A','E') then 'A' else 'B' end) as wShowTypeGrp
			from
				#sCommListDtlSum c
			where
				wTranType='HD'
				and wBFExpDeduct<>0
			group by
				wSettleCompNo, wSettleCageCodeIn, wSettleCurrCode, (case when wShowType in ('','A','E') then 'A' else 'B' end)
		)
		insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark, wShowTypeGrp)
		Select
					e.wCompNo, e.wCageCodeIn,
					@pDate , SYSDATETIME(), @pShift , @pDate, 1, 'CS',
					@sBFExpCardCodeIn, @sBFExpCardCName , null, e.wCurrCode, e.wCurrCode, curr.wFxRateDaily, round(e.wTotalBFExp, 0, 1), 	0, 0, 0,
					'STORE_C', 'B',  N'找前消費從['+@sAgentCode+@sAgentCName+N'於'+lc.wCName +N'即出轉入]', 'O', null, 0, 0, ISNULL(msp.wPeriodCodeIn, CAST(e.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
					0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
					null, null, null, null, @sBFExpCust, @sSettleTranNo, 'BE' as wKey,
					N'支付前消費['+@sAgentCode+@sAgentCName+N'於'+lc.wCName +N'即出]' ,
					e.wShowTypeGrp
			from
				cteTran e
			inner join
				#sLocCompList lc on lc.wCompNo =e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn -- #1
			inner join
				#sCurrList curr on curr.wCurr =e.wCurrCode
			LEFT JOIN
				dbo.mSettlePeriod msp ON msp.wCompNo = e.wCompNo AND msp.wCageCodeIn = e.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
			where
				curr.wToCurr='HKD'

		-------------------------------------------------------------------------------------
		--- Create BF Drink (eBFTran - wItemGrp='DRINK')
		Select @sRecCount = count(*)+1 From
						(Select distinct wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
						  From #sCommList
						 Where (wDrinkShareExpirePeriod > @sYearMth or wDrinkNonShareExpirePeriod > @sYearMth)
							And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0) a;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID output ;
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
				c.wCompNo, cg.wCageCodeIn, ISNULL(msp.wPeriodCodeIn ,CAST(c.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'), @sSettleDate, @pShift,
				@sCurDateTime, '', wAgentCodeIn,
				'', c.wCurr as wCurrCode, max(isnull(curr.wFxRateDaily, 1)) as wFxRate ,
				ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) as wInAmt, 0 as wOutAmt,
				(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod,
				'' as wActionType, 'DRINK', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' as wRemark, @sSettleTranNo, 0,
				null as wLastSettleDate, ISNULL(msp2.wPeriodCodeIn ,CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00'),
				'O' as wStatus,
				ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) * max(isnull(curr.wFxRateDaily, 1)) as wInAmtHKD,
				0 as wOutAmtHKD, 0 as wTotSetAmtHKD,
				@pUpdBy, @sCurDateTime
		From #sCommList c
		Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo AND cg.wCageCodeIn = c.wCageCodeIn -- #1
		left join #sCurrList curr on curr.wCurr =c.wCurr and curr.wToCurr ='HKD'
		LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = c.wCompNo AND msp.wCageCodeIn = c.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
		LEFT JOIN dbo.mSettlePeriod msp2 ON msp2.wCompNo = c.wCompNo AND msp2.wCageCodeIn = c.wCageCodeIn AND msp2.wYear + msp2.wMonth = @sNextYearMth
		Where (wDrinkShareExpirePeriod > @sYearMth or wDrinkNonShareExpirePeriod > @sYearMth)
				And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0
		Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, c.wCurr, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, msp.wPeriodCodeIn, msp2.wPeriodCodeIn
		---
		Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo=''
									And wActionType ='' And wItemGrp='DRINK';


		-------------------------------------------------------------------------------------
		--- Create BF Drink (Free Expense) (eBFTran - wItemGrp='DRINK')
		Select @sRecCount = count(*)+1 From
						(Select distinct wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
						  From #sExpList Where wFreeExp='Y' And round(wExpShare - wExpShareSettle,0) < 0
								And (wDrinkShareExpirePeriod > @sYearMth or wDrinkNonShareExpirePeriod > @sYearMth)) a;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)


		---
		Insert into eBFTran
				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn,
				  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,
				  wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus,
				  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD,
				  wUpdBy, wUpdDt)
		Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)),
				c.wCompNo, cg.wCageCodeIn, ISNULL(msp.wPeriodCodeIn ,CAST(c.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'), @sSettleDate, @pShift,
				@sCurDateTime, '', c.wAgentCodeIn, '', @sLocationCurrCode as wCurrCode, max(isnull(cu.wFxRateDaily,1)) as wFxRate,
				ROUND(sum(wExpShare - wExpShareSettle)* -1,0), 0,
				(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod,
				'' as wActionType, 'DRINK', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' as wRemark, @sSettleTranNo, 0,
				null as wLastSettleDate, ISNULL(msp2.wPeriodCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00'),
				'O' as wStatus,
				ROUND(sum(wExpShare - wExpShareSettle)* -1,0) * max(isnull(cu.wFxRateDaily,1)) as wInAmt,
				0 as wOutAmtHKD, 0 as wTotSetAmtHKD,
				@pUpdBy, @sCurDateTime
		From #sExpList c
		LEFT Join #sLocCompList cg on cg.wCompNo = c.wCompNo AND cg.wCageCodeIn = c.wCageCodeIn -- #1
		LEFT Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = @sLocationCurrCode And cu.wToCurr = 'HKD'
		LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = c.wCompNo AND msp.wCageCodeIn = c.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
		LEFT JOIN dbo.mSettlePeriod msp2 ON msp2.wCompNo = c.wCompNo AND msp2.wCageCodeIn = c.wCageCodeIn AND msp2.wYear + msp2.wMonth = @sNextYearMth
		Where wFreeExp='Y' And round(c.wExpShare - c.wExpShareSettle,0) < 0
			And (wDrinkShareExpirePeriod > @sYearMth or wDrinkNonShareExpirePeriod > @sYearMth)
		Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, msp.wPeriodCodeIn, msp2.wPeriodCodeIn

		---
		Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo=''
											And wActionType ='' And wItemGrp='DRINK';


		-------------------------------------------------------------------------------------
		--- Create BF Drink Settle (eBFTran - wItemGrp='BFEXP')
		Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Update s set wSettleRID = s1.wRecRID
			From #sBFDrinkList s Left Join
				(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
				 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0) as s1 on s1.wRID = s.wRID;


		--print 'Step 5:' +cast (sysdatetime() as varchar)
		---
		Insert into eBFTran
				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn,
				  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,
				  wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus,
				   wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
		Select wSettleRID,
				d.wCompNo, cg.wCageCodeIn, ISNULL(msp.wPeriodCodeIn, CAST(d.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'), @sSettleDate, @pShift,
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
					else
						''
					end) as wRemark,
					@sSettleTranNo,
				0, null as wLastSettleDate, ISNULL(msp.wPeriodCodeIn, CAST(d.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
				'O',
				0 as wInAmtHKD, (round(((wBFDrinkShareSettle + wBFDrinkNonShareSettle)), 4, 1) * d.wCurFxRate_InHKD) as wOutAmtHKD,
				0 as wTotSetAmtHKD,
				@pUpdBy, @sCurDateTime
		From #sBFDrinkList d
		LEFT Join #sLocCompList cg on cg.wCompNo = d.wCompNo AND cg.wCageCodeIn = d.wCageCodeIn -- #1
		LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = d.wCompNo AND msp.wCageCodeIn = d.wCageCodeIn AND msp.wYear + msp.wMonth = @pYearMth
		Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0

		---
		Update eBFTran set wTranNo = RowID Where wSettleInstantTranNo=@sSettleTranNo And wTranNo=''
								And wActionType ='ADJ' And wItemGrp='DRINK';


		--- Create eBFTranSettle Record
		Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTranSettle', @sRecCount, @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)



		---
		Insert into eBFTranSettle
				(RowID, wCompNo, wCageCodeIn, wBFRID,  wCurrCode,  wFxRate,  wSettleRID, wAmount, wAmountHKD, wUpdBy, wUpdDt,wSettleInstantTranNo)
			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
					d.wCompNo, cg.wCageCodeIn, wBFDrinkRID,  d.wCurrCode, d.wFxRate , wSettleRID,
					round((((wBFDrinkShareSettle + wBFDrinkNonShareSettle))), 4, 1),
					round((((wBFDrinkShareSettle + wBFDrinkNonShareSettle))) * d.wCurFxRate_InHKD, 4, 1),
					@pUpdBy, @sCurDateTime, @sSettleTranNo
			From #sBFDrinkList d
			LEFT Join #sLocCompList cg on cg.wCompNo = d.wCompNo AND cg.wCageCodeIn = d.wCageCodeIn -- #1
			Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;


		Update e Set wTotSetAmt = wTotSetAmt + (round(((isnull(b.wBFDrinkShareSettle,0) + isnull(b.wBFDrinkNonShareSettle,0))), 4, 1)),
						wTotSetAmtHKD = (wTotSetAmt + (round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wCurFxRate_InHKD * b.wDeductRatio, 4, 1))),
						wLastSettleDate = @sSettleDate,  wStatus = (CASE WHEN wTotSetAmt +
							round(((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle)), 4, 1) = wInAmt THEN 'C' ELSE 'O' END)
		from
			dbo.eBFTran e
		inner join
			#sBFDrinkList b on b.wBFDrinkRID = e.RowID


		-- Checking wTotSetAmt is null or not
		if exists (Select RowID from dbo.eBFTran e where e.RowID in (Select wBFDrinkRID from #sBFDrinkList) and e.wTotSetAmt is null)
		begin
			--Not accepted case
			set @sRtnStatus='Error in eBFTran==>wTotSetAmt is null==>#sBFDrinkList==>' + cast((Select * from #sBFDrinkList FOR XML AUTO) as nvarchar(max))
			raiserror (@sRtnStatus, 11, 1)
		END
        
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process BFExp/Drink (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		-------------------------------------------------------------------------------------
		-- Add (-)ve Transactions at eExpTran
		-- Settle 卡消費 (外External)


		Select @sRecCount = count(*)+1 from (Select s.wCompNo, s.wCageCodeIn from #sMthEndLst s where wCurTotExp_Card <>0 and s.wTranType='H' group by s.wCompNo, s.wCageCodeIn) as s
		if @sRecCount >0
		begin
			-- External for UO
			Select @sRecCount =count(*)+1 from #sExpList where wExpGroup ='UOE' and (wExpShareSettle +wExpNonShareSettle)<>0
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eExpTran', @sRecCount, @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)

			INSERT INTO #sExpTranLst
			(
			    RowID,
			    wCompNo,
			    wCageCodeIn,
			    wTranNo,
			    wDate,
			    wCurDateTime,
			    wShift,
			    wAgentCodeIn,
			    wCardCodeIn,
			    wCurrCode,
			    wPrice,
			    wAmount,
			    wRemark,
			    wPeriodCodeIn,
			    wExpType,
			    wExpGroup,
			    wDeductType,
			    wSettleInstantTranNo,
			    wIsAdj,
			    wRequestAgentCodeIn
			)			
			Select	
				@sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				s.wCompNo,	
				s.wCageCodeIn,
				@sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, 
				@sSettleDate, 
				@sCurDateTime,	
				@pShift,
				s.wAgentCodeIn, 
				s.wCardCodeIn,
				s.wCurrCode,				
				ISNULL(SUM(s.wExpShareSettle +s.wExpNonShareSettle), 0) * -1,
				isnull(sum(s.wExpShareSettle +s.wExpNonShareSettle), 0) * -1,
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N' 卡消費支',
				ISNULL(msp.wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) + '_' + @sYearMth + '_001'),
				'E',
				'UO',
				'DC',
				@sSettleTranNo, 
				'Y', 
				s.wRequestAgentCodeIn
			from
				#sExpList s
			LEFT JOIN
				dbo.mSettlePeriod msp ON msp.wCompNo = s.wCompNo AND msp.wCageCodeIn = s.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
			where
				s.wExpGroup ='UOE'
				and (s.wExpShareSettle +s.wExpNonShareSettle)<>0
			group by
				s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, s.wCardCodeIn, s.wCurrCode, msp.wPeriodCodeIn, s.wRequestAgentCodeIn

			-- Internal for UO
			Select @sRecCount =count(*)+1 from #sExpList where wExpGroup  ='UOI' and (wExpShareSettle+wExpNonShareSettle)<>0
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eExpTran', @sRecCount, @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)

			INSERT INTO #sExpTranLst
			(
			    RowID,
			    wCompNo,
			    wCageCodeIn,
			    wTranNo,
			    wDate,
			    wCurDateTime,
			    wShift,
			    wAgentCodeIn,
			    wCardCodeIn,
			    wCurrCode,
			    wPrice,
			    wAmount,
			    wRemark,
			    wPeriodCodeIn,
			    wExpType,
			    wExpGroup,
			    wDeductType,
			    wSettleInstantTranNo,
			    wIsAdj,
			    wRequestAgentCodeIn
			)	
			Select  
				@sStartRID + (ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				s.wCompNo, 
				s.wCageCodeIn,
				@sStartRID + (ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, 
				@sSettleDate, 
				@sCurDateTime,	
				@pShift,
				s.wAgentCodeIn, 
				s.wCardCodeIn, 
				s.wCurrCode,
				ISNULL(SUM(s.wExpShareSettle +s.wExpNonShareSettle),0) * -1,
				ISNULL(SUM(s.wExpShareSettle +s.wExpNonShareSettle),0) * -1,
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N' 卡消費支',
				ISNULL(msp.wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
				'I',
				'UO',
				'DC', 
				@sSettleTranNo, 
				'Y', 
				s.wRequestAgentCodeIn
			from
				#sExpList s
			LEFT JOIN
				dbo.mSettlePeriod msp ON msp.wCompNo = s.wCompNo AND msp.wCageCodeIn = s.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
			where s.wExpGroup  ='UOI'
				and (s.wExpShareSettle +s.wExpNonShareSettle)<>0
			group by
				s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, s.wCardCodeIn, s.wCurrCode, msp.wPeriodCodeIn, s.wRequestAgentCodeIn

		end
		-----------------------------
		-- Settle 內消費 (內Internal)
		Select  @sRecCount = count(*)+1 from (Select wCompNo, s.wCageCodeIn from #sMthEndLst s where wCurTotExp <>0 and s.wTranType='H' group by s.wCompNo, s.wCageCodeIn) as s
		if @sRecCount >0
		begin
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eExpTran', @sRecCount, @sRID output;
			SET @sStartRID = @sRID - (@sRecCount-1)

			INSERT INTO #sExpTranLst
			(
			    RowID,
			    wCompNo,
			    wCageCodeIn,
			    wTranNo,
			    wDate,
			    wCurDateTime,
			    wShift,
			    wAgentCodeIn,
			    wCardCodeIn,
			    wCurrCode,
			    wPrice,
			    wAmount,
			    wRemark,
			    wPeriodCodeIn,
			    wExpType,
			    wExpGroup,
			    wDeductType,
			    wSettleInstantTranNo,
			    wIsAdj,
			    wRequestAgentCodeIn
			)	
			SELECT
				@sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as RowID,
				s.wCompNo,
				s.wCageCodeIn,
				@sStartRID +(ROW_NUMBER() OVER (Order by s.wCompNo)) as wTranNo, 
				@sSettleDate, 
				@sCurDateTime,
				@pShift,
				s.wAgentCodeIn, 
				'', 
				s.wCurrCode,
				SUM(s.wExpShareSettle +s.wExpNonShareSettle) * -1,
				SUM(s.wExpShareSettle +s.wExpNonShareSettle) * -1,
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出己付]-轉扣 '+@sExpCard2CName+N'卡消費支' as wRemark,
				ISNULL(msp.wPeriodCodeIn, CAST(s.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
				'I',
				'RCRM',
				'',
				@sSettleTranNo, 
				'Y', 
				s.wRequestAgentCodeIn
			FROM
				#sExpList s
			LEFT JOIN
				dbo.mSettlePeriod msp ON msp.wCompNo = s.wCompNo AND msp.wCageCodeIn = s.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
			where
				s.wExpGroup =''
				and (s.wExpShareSettle +s.wExpNonShareSettle)<>0
			group by
				s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, wCurrCode, msp.wPeriodCodeIn, s.wRequestAgentCodeIn

		END

		IF (SELECT COUNT(1) FROM #sExpTranLst setl) > 0
		BEGIN
			Insert into eExpTran(
				RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift,
				wAgentCodeIn, wCardCodeIn, wCustName, wShopName,
				wExpTypeCode, wExpTargetCode, wExpCode,	wExpSubCode1, wCurCode,
				wRoomNo, wRoomCfmCode, wRoomBookDt, wRoomCheckInDt,	wRoomDeptDt, wNight, wUnit,
				wPrice,	wRoomExpAmt, wAmount, wExpLocation, wVoucherNo,	wVoucherDt,	wRemark,
				wPeriodCodeIn, wExpType, wExpGroup, wDeductType, wPrtPage, wPrtRow, wTotSetAmt, wUpdBy, wUpdDt,
				wRefRid, wReferId, wExpSite, wReferUpdBy, wSettleInstantTranNo,	wEliteCodeIn, wIsAdj, wRequestAgentCodeIn)
			SELECT 
				setl.RowID, setl.wCompNo, setl.wCageCodeIn, setl.wTranNo, setl.wDate, setl.wCurDateTime, setl.wShift,
                setl.wAgentCodeIn, setl.wCardCodeIn, '', '', NULL, NULL, NULL, NULL, setl.wCurrCode,
                '', '', NULL, NULL, NULL, 0, 1,
				setl.wPrice, 0, setl.wAmount, '', '', setl.wDate, setl.wRemark,
                setl.wPeriodCodeIn, setl.wExpType, setl.wExpGroup, setl.wDeductType, 0, 0, 0, @pUpdBy, @sCurDateTime,
				NULL, NULL, '', NULL, setl.wSettleInstantTranNo, NULL, setl.wIsAdj, setl.wRequestAgentCodeIn 
			FROM #sExpTranLst setl
		END

		IF (SELECT COUNT(1) FROM #sExpTranLst setl WHERE setl.wExpGroup = 'RCRM') > 0
		BEGIN
			DECLARE @eXML	XML;
            
			SELECT @eXML= ( 
				SELECT 
                       setl.wCompNo,
                       setl.wDate,
                       setl.wAgentCodeIn,
                       setl.RowID AS wExpTranRid,
					   setl.wCurrCode,
                       setl.wAmount,
                       setl.wRemark 
				FROM #sExpTranLst setl
				WHERE setl.wExpGroup = 'RCRM'
			FOR XML RAW('Record'), ROOT('DataSet'))

			DECLARE @pErrCode INT,
			        @pErrMsg NVARCHAR(200);
			EXEC spa.SetQueProcsSettleInstantSyncExp @pXML = @eXML,                 -- xml
			                                         @pErrCode = @pErrCode OUTPUT, -- int
			                                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		END
		
		Select @sRecCount = count(*) from (Select s.wCompNo, s.wCageCodeIn from #sMthEndLst s where (wCurTotExp_Card <>0 OR wCurTotExp <>0) and s.wTranType='H' group by s.wCompNo, s.wCageCodeIn) as s
		if @sRecCount >0
		BEGIN		
			-- update 消費按金	
			UPDATE eet
			SET eet.wIsDepositExposed = 'Y', eet.wUpdBy = @pUpdBy, eet.wUpdDt = @sCurDateTime
			FROM #sExpDepositLst sedl
			INNER JOIN dbo.eExpTran eet 
				ON eet.RowID = sedl.RowID
		END

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process Card Expense (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		-------------------------------------------------------------------------------------
		-- Move to eChipTran by Expense Type
		--  Edit by Mark 2015/07/19
		/*
		SELECT sRecCount = count(*)
		FROM #sCommListDtlSum clds
		WHERE clds.wExpDeduct <> 0;
		*/
		if @sRecCount >0
		BEGIN

			-- 好e投唔用B佣卡
			;with cteEasyBetBPlayLst AS (
				SELECT DISTINCT sebbpl.wRefNo
				FROM #sEasyBetBPlayLst sebbpl
			),	
			cteTran as (
				Select
					c.wSettleCompNo as wCompNo,
					c.wSettleCageCodeIn AS wCageCodeIn,
					c.wSettleCurrCode AS wCurrCode,
					sum(wExpDeduct) as wExpDeduct,
					CASE WHEN sebbpl.wRefNo IS NULL THEN (case when wShowType in ('','A','E') then 'A' else wShowType end) ELSE 'E' END as wShowTypeGrp
				from
					#sCommListDtlSum c
				LEFT JOIN cteEasyBetBPlayLst sebbpl
					ON c.wRefNoBPlay = sebbpl.wRefNo
				where
					--wTranType='D'
					wTranType='HD'
					and wExpDeduct<>0
				group by
					wSettleCompNo, wSettleCageCodeIn, wSettleCurrCode, (case when wShowType in ('','A','E') then 'A' else wShowType end), sebbpl.wRefNo
			)

			insert into #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark, wShowTypeGrp)
			SELECT
				clds.wCompNo, clds.wCageCodeIn, @pDate, SYSDATETIME(), @pShift, @pDate, 1, 'CS',
				@sExpCard2CodeIn, @sExpCard2CName, null, clds.wCurrCode, clds.wCurrCode , cu.wFxRateDaily, round(clds.wExpDeduct,0,1), 0, 0, 0,
				'STORE_C', 'B',  N'找消費從['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]轉入', 'O', null, 0, 0, ISNULL(msp.wPeriodCodeIn, CAST(clds.wCompNo as varchar(2)) +'_' + @sYearMth + '_00'),
				0 as wPrgPage, 0 as wPrtRow, null, null, @pUpdBy , GETDATE(), 0, 'N', 'N',
				null, null, null, null, (Select wAgentCodeIn from #sCardList where wType='ExpCard2Cust') as wCustomerRid, @sSettleTranNo, 'EX' as wKey,
				 N'支付消費['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]',
				 clds.wShowTypeGrp
			from
				cteTran clds
			inner join
				#sLocCompList lc on lc.wCompNo =clds.wCompNo AND lc.wCageCodeIn = clds.wCageCodeIn -- #1
			inner join
				#sCurrList cu on cu.wCurr =clds.wCurrCode
			LEFT JOIN
				dbo.mSettlePeriod msp ON msp.wCompNo = clds.wCompNo AND msp.wCageCodeIn = clds.wCageCodeIn AND msp.wYear + msp.wMonth = @sYearMth
			where
				cu.wToCurr='HKD'

		END

		--print 'Step 6/Rolling: ' +cast (sysdatetime() as varchar)

		/*-----------------------------------
		-- Call Transfer Centre for Commission
		-- wKey:  AP  = A Play Commission (即出咭 (Out), To Agent's 存咭 O
		--		  BP  = B Play Commission (B佣咭(Out), To
		--		  BS  = B Play's Share Commission
		--		  BE  = Instant Card (Out), to BF Expense Card (In)
		--        EX  = Instant Card (Out), to Expense Card (In)
		-- ----------------------------------------------
		*/

			declare @sLastGuidRowNo int
			set @sLastGuidRowNo=1

			insert into #sChipTranFromTo (wKey, wSettleInstantTranNo, wCompNo, wCageCodeIn, wCurrCode, wDepositor, wAmount, wAgentCodeIn,  wRemark, wCustomerRid,
											wToCompNo, wToCageCodeIn, wToCurrCode, wToDepositor, wToAmount,  wToAgentCodeIn, wToRemark, wToCustomerRID, wGrpKey)
			-- A Play , B Play
			select
				wKey, wSettleInstantTranNo, wCompNo, wCageCodeIn, wCurrCode, wDepositor, wCashChip as wAmount, wAgentCodeIn, wRemark, wCustomerRid,
				wCompNo as wToCompNo, wCageCodeIn AS wToCageCodeIn, wCurrCode as wToCurrCode, wDepositor as wToDepositor, wCashChip as wToAmount, @pAgentCodeIn as wToAgentCodeIn, wToRemark, @pCustomerRid as wToCustomerRID,
				wKey
			from
				#sChipTran
			where
				wKey in ('AP', 'BP')
			union all
			-- BF Expense, Current Expense
			-- 好e投唔用B佣卡, wGrpKey不變
			select
				wKey, wSettleInstantTranNo, wCompNo, wCageCodeIn, wCurrCode,
				(case when wShowTypeGrp IN ('A') then @sInstCardCName ELSE CASE WHEN wShowTypeGrp IN ('E', 'BE') THEN @sEasyBetCardCName ELSE @sBPlayCardCName END END) as wDepositor,
				wCashChip as wAmount,
				(case when wShowTypeGrp IN ('A') then @sInstCardCodeIn ELSE CASE WHEN wShowTypeGrp IN ('E', 'BE') THEN @sEasyBetBPlayCodeIn ELSE @pInstantCardCodeInBPlay END END) as wAgentCodeIn,
				wToRemark as wRemark,
				cast((case when wShowTypeGrp IN ('A') then @sInstCustCodeIn ELSE CASE WHEN wShowTypeGrp IN ('E', 'BE') THEN @sEasyBetCustCodeIn ELSE @sBPlayCardCustCodeIn END END) as bigint) as wCustomerRID,
				wCompNo as wToCompNo, wCageCodeIn AS wToCageCodeIn, wCurrCode as wToCurrCode, wDepositor as wToDepositor, wCashChip as wToAmount,  wAgentCodeIn as wToAgentCodeIn, wRemark as wToRemark, wCustomerRid as wToCustomerRID,
				(case when wShowTypeGrp='A' then 'AP' else 'BP' end)
			from
				#sChipTran
			where
				wKey in ('BE', 'EX')
			union all
			-- B Play with Share
			select
				-- From
				cr.wKey, cr.wSettleInstantTranNo, cr.wCompNo, cr.wCageCodeIn, cr.wCurrCode, cr.wDepositor, cr.wCashChip as wAmount, cr.wAgentCodeIn, cr.wRemark, cr.wCustomerRid,
				-- To
				cs.wCompNo as wToCompNo, cs.wCageCodeIn AS wToCageCodeIn, cs.wCurrCode as wToCurrCode, cs.wDepositor as wToDepositor,
					cs.wCashChip as wToAmount, cs.wAgentCodeIn as wToAgentCodeIn, cs.wRemark  as wToRemark, cs.wCustomerRid as wToCustomerRID,
				'BP' as wGrpKey
			from
				#sChipTran cr
			inner join
				#sChipTran cs on cr.wKeyRefNo=cs.wKeyRefNo
			where
				cs.wKey='BS' and cr.wKey='BS'
				and cs.wTranType='CS' and cr.wTranType='CR'
			union all
			-- BX Play Share Drink
			select
				-- From
				cr.wKey, cr.wSettleInstantTranNo, cr.wCompNo, cr.wCageCodeIn, cr.wCurrCode, cr.wDepositor, cr.wCashChip as wAmount, cr.wAgentCodeIn, cr.wRemark, cr.wCustomerRid,
				-- To
				cs.wCompNo as wToCompNo, cs.wCageCodeIn AS wToCageCodeIn, cs.wCurrCode as wToCurrCode, cs.wDepositor as wToDepositor,
					cs.wCashChip as wToAmount, cs.wAgentCodeIn as wToAgentCodeIn, cs.wRemark  as wToRemark, cs.wCustomerRid as wToCustomerRID,
				'BP' as wGrpKey
			from
				#sChipTran cr
			inner join
				#sChipTran cs on cr.wKeyRefNo=cs.wKeyRefNo
			where
				cs.wKey='BD' and cr.wKey='BD'
				and cs.wTranType='CS' and cr.wTranType='CR'

			;with cteTran as (
				select *,
					row_number() over (order by wCompNo) as wRowNo
				from #sChipTranFromTo
			)
			update r set r.wGuidDateTime =dateadd(ms, r.wRowNo+@sLastGuidRowNo, @sRollXMLDateTime)
			from cteTran r


			Select @sLastGuidRowNo =count(*)+1 from #sChipTranFromTo


			-- Set Guid Format
			update
				c set c.wGUID=FORMAT(DATEADD(HOUR, 8, wGuidDateTime), 'yyyyMMddHHmmssfff') + '_' + cast(@sCompNoMain as varchar(2))+'00_INS'
			from
				#sChipTranFromTo c

			---------------------------------------------------------------------------------------------
			--- Group Source to more than on targets
			---------------------------------------------
			insert into #sChipTranFromToGrp (wTransferTranType, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wDepositor, wCustomerRid, wAmount)
				Select
					'FROM' as wTransferTranType, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn,  wDepositor, wCustomerRID, sum(wAmount)
				from
					#sChipTranFromTo
				group by
					wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wDepositor, wCustomerRID

				if exists (Select * from #sChipTranFromTo where wGrpKey='BP')
				begin
					update g set
						g.wGuid=d.wGuid,
						g.wGuidDateTime=d.wGuidDateTime,
						g.wSettleInstantTranNo=d.wSettleInstantTranNo,
						g.wKey='BP'
					from
						#sChipTranFromToGrp g
					inner join
						#sChipTranFromTo d on d.wCompNo =g.wCompNo AND d.wCageCodeIn = g.wCageCodeIn and d.wCurrCode=g.wCurrCode and d.wAgentCodeIn=g.wAgentCodeIn and d.wDepositor=g.wDepositor
						and d.wCustomerRid = g.wCustomerRid
						and d.wGrpKey='BP'
				end
				if exists (Select * from #sChipTranFromTo where wGrpKey='AP')
				begin
					update g set
						g.wGuid=d.wGuid,
						g.wGuidDateTime=d.wGuidDateTime,
						g.wSettleInstantTranNo=d.wSettleInstantTranNo,
						g.wKey='AP'
					from
						#sChipTranFromToGrp g
					inner join
						#sChipTranFromTo d on d.wCompNo =g.wCompNo AND d.wCageCodeIn = g.wCageCodeIn and d.wCurrCode=g.wCurrCode and d.wAgentCodeIn=g.wAgentCodeIn and d.wDepositor=g.wDepositor
						and d.wCustomerRid = g.wCustomerRid
						and d.wGrpKey='AP'
				end


				declare @sCC_Remark nvarchar(max)
				Declare @sCC_RID int, @sCC_CompNo INT, @sCC_CageCodeIn VARCHAR(14), @sCC_CurrCode varchar(3), @sCC_AgentCodeIn varchar(14),
						@sCC_Despositor nvarchar(60), @sCC_CustomerRId bigint, @sCC_Total numeric(18,4), @sCC_Guid  varchar(30)
				declare @sCCDtl_Remark nvarchar(2000), @sCC_ToCompNo INT, @sCC_ToCageCodeIn VARCHAR(14), @sCC_ToCurrCode varchar(3), @sCC_ToAgentCodeIn varchar(14),
						@sCC_ToDespositor nvarchar(60), @sCC_ToCustomerRId bigint, @sCC_ToAmount numeric(18,4), @sCC_ToRemark nvarchar(2000),
						@sCC_Key varchar(10)

				DECLARE gCC_cursor CURSOR FOR
					Select
						RID, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn,  wDepositor, wCustomerRID , wGuid
					from
						#sChipTranFromToGrp
					where
						wTransferTranType='FROM'

				OPEN gCC_cursor ;
				FETCH NEXT FROM gCC_cursor INTO @sCC_RID, @sCC_CompNo, @sCC_CageCodeIn, @sCC_CurrCode, @sCC_AgentCodeIn, @sCC_Despositor, @sCC_CustomerRId, @sCC_Guid
				WHILE @@FETCH_STATUS = 0
				BEGIN

						set @sCC_Remark=''
						DECLARE gCCDtl_cursor CURSOR FOR
							Select
								wRemark, wToCompNo, wToCageCodeIn, wToCurrCode, wToAgentCodeIn, wToDepositor, wToCustomerRID, wToAmount, wToRemark, wKey
							from
								#sChipTranFromTo
							where
								wCompNo=@sCC_CompNo AND wCageCodeIn = @sCC_CageCodeIn and wCurrCode=@sCC_CurrCode and wAgentCodeIn=@sCC_AgentCodeIn and wDepositor=@sCC_Despositor and wCustomerRID=@sCC_CustomerRID
						OPEN gCCDtl_cursor ;
						FETCH NEXT FROM gCCDtl_cursor INTO @sCCDtl_Remark, @sCC_ToCompNo, @sCC_ToCageCodeIn, @sCC_ToCurrCode, @sCC_ToAgentCodeIn,
															@sCC_ToDespositor, @sCC_ToCustomerRId, @sCC_ToAmount,  @sCC_ToRemark, @sCC_Key
						WHILE @@FETCH_STATUS = 0
						BEGIN

							set @sCC_Remark =@sCC_Remark +@sCCDtl_Remark+ (case when @sCC_Key<>'BS' then N' 金額: ('+ @sCC_ToCurrCode+':'+ dbo.FormatNumber(@sCC_ToAmount,4,1) +')' else '' end) +char(10)
							FETCH NEXT FROM gCCDtl_cursor INTO @sCCDtl_Remark, @sCC_ToCompNo, @sCC_ToCageCodeIn, @sCC_ToCurrCode, @sCC_ToAgentCodeIn,
															@sCC_ToDespositor, @sCC_ToCustomerRId, @sCC_ToAmount,  @sCC_ToRemark, @sCC_Key
						END
						CLOSE gCCDtl_cursor
						DEALLOCATE gCCDtl_cursor

						update t set
							wRemark=@sCC_Remark
						from
							#sChipTranFromToGrp t where RID=@sCC_RID

						-- add Detail (To)
						insert into #sChipTranFromToGrp (wTransferTranType, wGuid, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wDepositor, wCustomerRid, wAmount, wRemark)
							Select
								'TO' as wTransferTranType, @sCC_Guid, wToCompNo, wToCageCodeIn, wToCurrCode, wToAgentCodeIn,  wToDepositor, wToCustomerRID, wToAmount, wToRemark
							from
								#sChipTranFromTo
							where
								wCompNo=@sCC_CompNo AND wCageCodeIn = @sCC_CageCodeIn and wCurrCode=@sCC_CurrCode and wAgentCodeIn=@sCC_AgentCodeIn and wDepositor=@sCC_Despositor and wCustomerRID=@sCC_CustomerRID

					FETCH NEXT FROM gCC_cursor INTO @sCC_RID, @sCC_CompNo, @sCC_CageCodeIn, @sCC_CurrCode, @sCC_AgentCodeIn, @sCC_Despositor, @sCC_CustomerRId, @sCC_Guid
				END
				CLOSE gCC_cursor
				DEALLOCATE gCC_cursor


			------------------------------------------------------------------------------------------------------------------

			-- add Point and Expense List
			SELECT @sRecCount =  count(*)+1 from #sChipTranFromTo
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)

			insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
												  wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct,
												  wItemCode,
												  wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToSettleCageCodeIn, wCC_ToCurrcode, wCC_ToAmount)

			 Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wKey)),  @sSettleTranNo, c.wAgentCodeIn,
					'CCD' as wTranType,  c.wCompNo as wSettleCompNo, c.wCageCodeIn AS wSettleCageCodeIn, '' as wRollType, '' as wTableType	, '' as wPlayType,
					'' as wChipCode, c.wCurrCode as wCurrCode, '' as wCardCode, '' as wShowType, 0 as wRolling, c.wAmount as wComm, 0 as wCommCutOff, 0 as wCommDiff, 0 as wReferRID,
					'NORMAL' as wType, 'N' as wIsMthInterestRoll, 'N' as wIsLocalCapital,
					0 as wFxRateRoll, '' as wRefNoBPlay, c.wGuid as wGuid, 0 as wExpDeduct, 0 as wBFExpDeduct,
					-- Point Movment List
					wKey as wItemCode,
					wToAgentCodeIn, wToCompNo, c.wToCageCodeIn, wToCurrCode, wToAmount
			  from
				 #sChipTranFromTo c

			-- add Point and Expense List (Summary)
			SELECT @sRecCount =  count(*)+1 from #sChipTranFromToGrp
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID output ;
			SET @sStartRID = @sRID - (@sRecCount-1)

			insert into dbo.eSettleTranInstantDtlSum (RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wTableType, wPlayType,
												  wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
												  wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct,
												  wItemCode,
												  wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToSettleCageCodeIn, wCC_ToCurrcode, wCC_ToAmount)

			 Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wKey)),  @sSettleTranNo, c.wAgentCodeIn,
					'CC' as wTranType,  c.wCompNo as wSettleCompNo, c.wCageCodeIn AS wSettleCageCodeIn, '' as wRollType, '' as wTableType	, '' as wPlayType,
					'' as wChipCode, c.wCurrCode as wCurrCode, '' as wCardCode, '' as wShowType, 0 as wRolling, c.wAmount as wComm, 0 as wCommCutOff, 0 as wCommDiff, 0 as wReferRID,
					'NORMAL' as wType, 'N' as wIsMthInterestRoll, 'N' as wIsLocalCapital,
					0 as wFxRateRoll, '' as wRefNoBPlay, c.wGuid as wGuid, 0 as wExpDeduct, 0 as wBFExpDeduct,
					-- Point Movment List
					wKey as wItemCode,
					'' as wToAgentCodeIn, 0 as wToCompNo, '' as wToCageCodeIn, '' as wToCurrCode, 0 as wToAmount
			  from
				 #sChipTranFromToGrp c
			  where
				wTransferTranType='FROM'

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process Deduct Expense (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		
		----------------------------------------------------------------------------------------------------
		declare	@cuChip_Key	varchar(2), @cuChip_CompNo BIGINT, @cuChip_CageCodeIn VARCHAR(14), @cuChip_CurrCode varchar(3)
		declare @cuChip_Depositor nvarchar(50), @cuChip_Amount numeric(18,4),  @cuChip_AgentCodeIn	varchar(14)
		declare @cuChip_Remark nvarchar(1500),	@cuChip_CustomerRid	bigint
		declare @cuChip_ToCompNo int, @cuChip_ToCurrCode varchar(3), @cuChip_ToDepositor nvarchar(50),	@cuChip_ToAmount numeric(18,4)
		declare @cuChip_ToAgentCodeIn varchar(14),	@cuChip_ToRemark nvarchar(1500), @cuChip_ToCustomerRID bigint
		declare @cuChip_InstantTranNo varchar(20), @cuChip_Guid varchar(30)

		-- Temp Fix
		--SELECT
		--	mc.wCompNo,
		--	MIN(mc2.wCageCodeIn) AS wCageCodeIn
		--INTO #sCompCage
		--FROM dbo.mCompany mc
		--INNER JOIN dbo.mCage mc2
		--	ON mc2.wCompNo = mc.wCompNo
		--GROUP BY
		--	mc.wCompNo


		UPDATE sctftg SET sctftg.wCageCodeIn = @pCageCodeIn
		FROM #sChipTranFromToGrp sctftg
		WHERE sctftg.wTransferTranType = 'TO'
		AND sctftg.wCompNo = @pCompNo

		DECLARE @sTransferCentreInfo NVARCHAR(max);
		DECLARE cuChipTran CURSOR local static read_only
			FOR
				Select
					wGuid, wKey, wSettleInstantTranNo, wCompNo, wCageCodeIn, wCurrCode, wDepositor, wAmount, wAgentCodeIn, wRemark, wCustomerRid
				from
					#sChipTranFromToGrp
				where
					wTransferTranType='FROM'

			OPEN cuChipTran
			FETCH NEXT FROM cuChipTran INTO @cuChip_Guid, @cuChip_Key, @cuChip_InstantTranNo, @cuChip_CompNo, @cuChip_CageCodeIn, @cuChip_CurrCode, @cuChip_Depositor, @cuChip_Amount, @cuChip_AgentCodeIn, @cuChip_Remark, @cuChip_CustomerRid

			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				SET @sXMLStr = '';
				--SELECT @cuChip_CageCodeIn = MIN(mc.wCageCodeIn) FROM dbo.mCage mc WHERE mc.wCompNo = @cuChip_CompNo

				SET @sXMLStr = (SELECT
				(SELECT
				wMainCompNo	= @sCompNoMain
				,wMainCageCodeIn = @sCageCodeInMain
				,wMainCounter = '1'
				,wCompNo = @cuChip_CompNo
				,wCageCodeIn = CASE WHEN @cuChip_CompNo = @pCompNo THEN @pCageCodeIn ELSE @cuChip_CageCodeIn END
				,wCounter = '1'
				,wUpdBy	= @pUpdBy
				,wAuthBy = 0
				,wDepositor = ''
				,wWithStore = 'Y'
				,wSearchOverSea = 'Y'
				,wCustomerRid = 0
				,wIDNo = ''
				,wFuncCd = 'spa.SetSettleInstantV2'
				FOR XML RAW('TransferModel'), TYPE) ,

				(  SELECT
						RunData = 'Y'
						,TranID = '1'
						,DtlID = RID
						,wTranSeq = RID
						,RowID = RID
						,wAgentCodeIn = wAgentCodeIn
						,wTransferTranType = CASE WHEN cft.wAmount >= 0 THEN wTransferTranType ELSE 
												CASE WHEN wTransferTranType = 'TO' THEN 
													'FROM'
												ELSE 
													'TO'
												END
											END
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = CASE WHEN cft.wAmount >= 0 THEN 
										CASE when wTransferTranType='FROM' then 0 else cft.wCompNo end 
									ELSE 
										CASE WHEN wTransferTranType = 'TO' THEN 
											0
										ELSE 
											cft.wCompNo
										END
									END	
						,wCageCodeIn = CASE WHEN cft.wAmount >= 0 THEN 
											CASE when wTransferTranType='FROM' then '' else cft.wCageCodeIn end 
										ELSE 
											CASE WHEN wTransferTranType = 'TO' THEN 
												''
											ELSE 
												cft.wCageCodeIn
											END
										END	
						,wCounter = CASE WHEN cft.wAmount >= 0 THEN 
											CASE when wTransferTranType='FROM' then '' else '1' end 
										ELSE 
											CASE WHEN wTransferTranType = 'TO' THEN 
												''
											ELSE 
												'1'
											END
										END	
						,wAmount = ABS(wAmount)
						,wCurrCode = wCurrCode
						,wFxRate = 1
						,wRefNo = ''
						,wRemark = wRemark
						,wSysRemark = wRemark
					FROM
						#sChipTranFromToGrp	cft
					--INNER JOIN #sCompCage scc
					--	ON scc.wCompNo = cft.wCompNo
					where
						wGUID=@cuChip_Guid

					FOR XML RAW('TransferModelDtl'), TYPE),

				 (SELECT
					DtlID = RID
					,wStoreType = 'WIN'
					,wSettleInstantTranNo =@cuChip_InstantTranNo
					From
						#sChipTranFromToGrp
					where
						wGUID=@cuChip_Guid
					FOR XML RAW('ChipTranDtl'), TYPE)

				FOR XML PATH('DataSet')
				)
				
				SELECT @sLogXML = (
					SELECT 
						@pCompNo AS wCompNo,
						@pCageCodeIn AS wCageCodeIn,
						'SetSettleInstantV2' AS wPage,
						CONVERT(DATE, @pDate) AS wDate,
						dbo.fnUTC8Now() AS wCurDateTime,
						CONVERT(VARCHAR(1), @pShift) AS wShift,
						@pYearMth AS wYearMth,
						@pAgentCodeIn AS wAgentCodeIn,
						@pLineGrp AS wLineGrp,
						@pSettleType AS wSettleType,
						'N' AS wHavePoint,
						@pShowType AS wShowType,
						@pCreateRec AS wCreateRec,
						@pMode AS wMode,
						@sSettleTranNo AS wSettleTranNo,
						@pUpdBy AS wUpdBy,
						@pDeductExpOpt AS wDeductExpOpt,
						@pInstantCardCodeIn AS wInstantCardCodeIn,
						@pLocationGrp AS wLocationGrp,
						@pGlobalPointFxRate AS wGlobalPointFxRate,
						@pCustomerRid AS wCustomerRid,
						ISNULL(@pRemark, '') AS wRemark,
						@pCounter AS wCounter,
						CAST(@pCurrLst AS NVARCHAR(MAX)) AS wCurrLst,
						CAST(@pCompCurrencyLst AS NVARCHAR(MAX)) AS wCommLst,
						CAST(@sXMLStr AS NVARCHAR(MAX)) AS wTransferCentreDataSet,
						'' AS wGuid	
				FOR XML RAW('Record'), ROOT('DataSet'));
	 
				IF (@sInsertLog = 'Y') BEGIN
					EXEC spa.SetSettleInstantLog @pXML = @sLogXML, @pActionType = 'I', @pMainCompNo = 10, @pNonceToken = NULL, @pErrCode = 0, @pErrMsg = N''
				END

				exec spa.SetTransferCentre @sXMLStr,'N','', 'N', @cuChip_Guid output, @sTransferCtrRtnCode output, @sTransferCtrErrMessage OUTPUT

				IF @sTransferCtrRtnCode > 0 BEGIN
					set @sRtnStatus= cast(@sTransferCtrRtnCode as varchar) +':'+ @sTransferCtrErrMessage
					RAISERROR (@sTransferCtrErrMessage, 16, 1);
				END

				FETCH NEXT FROM cuChipTran INTO  @cuChip_Guid, @cuChip_Key, @cuChip_InstantTranNo, @cuChip_CompNo, @cuChip_CageCodeIn, @cuChip_CurrCode, @cuChip_Depositor, @cuChip_Amount, @cuChip_AgentCodeIn, @cuChip_Remark, @cuChip_CustomerRid

			END
			CLOSE cuChipTran
			DEALLOCATE cuChipTran

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process SetTransferCentre (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15))  
									+ ' , Record Count : ' + CONVERT(VARCHAR(3), ISNULL((SELECT COUNT(*) FROM #sChipTranFromToGrp WHERE wTransferTranType='FROM'),0))
									+ char(13) + char(10) -- trace time

-- 'TH'
--raiserror ('Test Handle', 11,1)


	--test
	--select '#sRollTranDt', * from #sRollTranDtl
		-------------------------------
		-- Rolling - Add (-ve) Rolling Trans
		---------------------------------

			-- Pass Guid into RollInsertXML
			;with cteRoll as (
				select *,
					row_number() over (order by wCompNo) as wRowNo
				from #sRollTranDtl
			)
			update r set r.wGuidDateTime =dateadd(ms, r.wRowNo+@sLastGuidRowNo, @sRollXMLDateTime)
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
											' wFxRateChip='+ dbo.fnDq(wFxRateChip)+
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
											' wTelbSessionID='+ dbo.fnDq(wTelbSessionID)+
											' wSettleCurrCode='+dbo.fnDq(wSettleCurrCode)+
											'/></DataSet>'

			--Test
			--select 'test', * from #sRollTranDtl

			--print 'Step 8.1:Start Insert Rolling ' +cast (sysdatetime() as varchar)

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
					wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode,wChipCode, wCurrCode, wPlayType, wSortKey, wIsLocalCapital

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
						dbo.eRollTran e WITH (NOLOCK)
					where
						e.wTranNo=@sNewRollTranNo
				end

				set @sRollDtlRtnCode = 0
				set @sRollDtlErrMsg = ''
				SET @sRollTranDtlRID = 0
				SET @sRollTranRID = 0
				set @sRollDtlXML=convert(xml, replace(@cuXML,'wTelbSessionID=""', ''))
				--insert into @sTmpTable (RowID)
				exec spa.eRollTranRecordInsertXML '', @sRollDtlRtnCode output, @sRollDtlErrMsg output, 'N',  @sCompNoMain, @sRollDtlXML
				-- #2 spa.eRollTranRecordInsertXML Change to spa.SetRolling 
				--INSERT INTO #sRtnRollTranDtl ( wRollTranDtlRid )
				--EXEC spa.SetRolling @sCompNoMain, @sRollDtlXML, NULL, @sRollDtlRtnCode OUTPUT, @sRollDtlErrMsg OUTPUT, @sRollTranDtlRID OUTPUT, @sRollTranRID OUTPUT

				if (@sRollDtlErrMsg <> 'OK') begin
					--ROLLBACK TRAN
					set @sRtnStatus=@sRollDtlErrMsg + ', Fail in Insert eRollTranDtl:' + @sRollDtlErrMsg + CHAR(10) + CHAR(13) + @cuXML
					raiserror (@sRtnStatus, 11, 1)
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
					dbo.eRollTranDtl e WITH (NOLOCK)
				where
					e.RowID=@sNewRollRowID
					and e.wAgentCodeIn=@cuAgentCodeIn
					and	e.wSettleInstantTranNo=@sSettleTranNo



				FETCH NEXT FROM cuTran INTO @cuAgentCodeIn, @cuXML, @sKeyNo, @sIsLocalCapital
			END
			CLOSE cuTran
			DEALLOCATE cuTran

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Process eRollTranRecordInsertXML (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) 
									+ ' , Record Count : ' + CONVERT(VARCHAR(3), ISNULL((SELECT COUNT(*) FROM #sRollTranDtl),0))
									+ char(13) + char(10) -- trace time

		-----------------------------------------------------------------------
		-- Reset Agent Lock
		------------------------------------------------------------------------
		set @sLock_XMLStr=(Select
			(SELECT
				RowID=(Select Top 1 RowID from #sAgentLockLst)
				,wCompNo =@pCompNo
				,wCageCodeIn=@pCageCodeIn
				,wCurDateTime=dbo.fnUTC8Now()
				,wAgentCodeIn=@pAgentCodeIn
				,wActionCode='INSTANT_PROCESS'
				,wToken=lower(@sLogProcessKey)
				,wExt=0
				,wFailCnt=0
				,wStatus='C'
				,wReqLock=0
				,wUpdBy=@pUpdBy
				,wUpdDt=dbo.fnUTC8Now()
				,wHasIVR=0
				,wIVRInputPwd=null
				,wIVRAgentCodeIn=null
				,wMacAddr=null
				,wExpireDateTime=null
				,wAuthID=null
				,wRemark=''
				,wMachineName=@@SERVERNAME
			 FOR XML RAW('Record'), Type
			 )
			FOR XML PATH('DataSet')
			)
			insert into #sAgentLockLst (RowID, wAgentCodeIn, wAgentCode_Display)
				exec spa.SetAgentLock @sLock_XMLStr, 'U', @sCompNoMain  , '',  @sLock_ErrCode Output, @sLock_ErrMsg Output

			if not exists (Select * from #sAgentLockLst) or @sLock_ErrCode>0
			begin
				set @sRtnStatus= 'Cannot Update Agent Lock Record'
				raiserror (@sRtnStatus, 11, 1)
			end

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Insert SetAgentLock (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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
			
			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Commit (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		end
		else
			raiserror ('Unexpected Error', 11,1)
		-----------------------------------------------------------

	END TRY
		BEGIN CATCH
			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Rollback (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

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
						wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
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
		Select  0 as wCompNoMain, @pYearMth as wYearMth, 0 as wConfirm, '' as wCompCName, '' as wAgentCode, '' as wAgentCName, '' as wDnAgentCode, '' as wDnAgentCName,
				0 as wCompNo, '' AS wCageCodeIn, '' AS wCageCName, @pAgentCodeIn as wAgentCodeIn, '' as wDnAgentCodeIn, '' as wCurrCode, 0 as w_TotalRoll, 0 as wC_Roll, 0 as wC_Comm, 0 as wC_Drink,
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

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Return Result (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		goto ResultHandle
		--return
	END
	ELSE IF @pMode ='V'
	BEGIN
		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode V (START) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		Select @sCheckAmt =sum(wCurTotComm - wExpRemain)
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
					wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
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
			Select  0 as wCompNoMain, '' as wYearMth, 0 as wConfirm, '' as wCompCName, '' as wAgentCode, '' as wAgentCName, '' as wDnAgentCode, '' as wDnAgentCName,
					0 as wCompNo, '' AS wCageCodeIn, '' AS wCageCName, @pAgentCodeIn as wAgentCodeIn, '' as wDnAgentCodeIn, '' as wCurrCode, 0 as w_TotalRoll, 0 as wC_Roll, 0 as wC_Comm, 0 as wC_Drink,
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
			
			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode V Return Result (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
			GOTO ResultHandle
		END
	END
	-----------------------------------------
	-- Display Currency Rate List
	------------------------------------------
		set @sCurrRateLst=''
		;with cteRateCurrLst as (
			Select
				wSettleCurrCode, wCurrCode,  max(wFxRateDaily) as wFxRateDaily
			from
				#sExpSettleDtlList
			where
				wFxRateDaily<>1
			group by
				wSettleCurrCode, wCurrCode
		),
		cteCurrLst as
		(	Select
				(wSettleCurrCode+'-->'+wCurrCode +': '+ convert(varchar(30), Round(wFxRateDaily, 6, 1))) as wItems
			from
				cteRateCurrLst
		)

		Select @sCurrRateLst =COALESCE(@sCurrRateLst+ char(13), '')+wItems from cteCurrLst

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Show cteCurrLst (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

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
					inner Join #sMthEndLst e on c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn -- #1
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
								left join #sLocCompList c on s.wCompNo=c.wCompNo AND c.wCageCodeIn = s.wCageCodeIn -- #1
								where c.wDrinkGrp =0 and s.wTranType ='H')  d on e.wCompNo =d.wCompNo
				where e.wCompNo =@sFirstCompNo_Share and e.wTranType ='H'
			end

			set @sFirstCompNo_NonShare=0
			Select Top 1 @sFirstCompNo_NonShare =e.wCompNo
			from #sMthEndLst e
			left Join #sLocCompList c on c.wCompNo = e.wCompNo AND c.wCageCodeIn = e.wCageCodeIn -- #1
			where c.wDrinkGrp =1 and (e.wC_Roll<>0 or e.wMI_Roll<>0) and e.wTranType ='H'
			order by wSortSeq


			if isnull(@sFirstCompNo_NonShare,0)=0 begin
				Select Top 1 @sFirstCompNo_NonShare =e.wCompNo from #sLocCompList c
					inner Join #sMthEndLst e on c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn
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
								left join #sLocCompList c on s.wCompNo=c.wCompNo AND c.wCageCodeIn = s.wCageCodeIn -- #1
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

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Update #sMthEndLst (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		---------------------------------------------------------------------------------
		set @sRollByCurrLst=''
			;with cteCurrLst as (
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
			;with cteCurrLstByCurrCode as (
				Select
					wSettleCurrCode AS wCurrCode,
					ROUND(SUM(wComm / wSettleFxRate), 0, 1) as wComm
				from  #sCommListDtlSum
				where wTranType='HD'
				group by
					wSettleCurrCode
			),
			cteCurrLst as (
				Select (wCurrCode+': '+  dbo.FormatNumber(wComm,0,0)) as wItems
				from  cteCurrLstByCurrCode
			)
		Select @sCommByCurrLst =COALESCE(@sCommByCurrLst+ char(13), '')+wItems from cteCurrLst
		set @sCommByCurrLst=(case when left(@sCommByCurrLst,1)=char(13) then right(@sCommByCurrLst, len(@sCommByCurrLst)-1) else @sCommByCurrLst end)

		Update #sInstantResult
				set wCommDtl_Display =@sCommByCurrLst


		if (isnull(@pMode,'')='' and  @pShowType='D')			-- 初次Load 數時, 要顯示個埸Detail, e.g. Currency (要 group by wCompNo, wCurr)
		begin
			if	isnull((Select sum(wRolling) from #sRollList where wShowType in ('B', 'BG', 'BX')),0)=0  -- Check 有冇B 數
			begin
				set @pInstantCardCodeInBPlay=''
			end

			;with cteMthEnd as (
			   Select
				 wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCodeIn as wDnAgentCodeIn, wCurrCode,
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
				group by wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode
			)
			insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,
						wDnAgentCode, wDnAgentCName, wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode,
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
						wRollDtl_Display, wCommDtl_Display, wInstantCardCodeInBPlay, wCurrRateLst_Display)
			Select  @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, 0 as wConfirm, c.wCName as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
			 	m1.wAgentCode as wDnAgentCode, m1.wCName as wDnAgentCName, e.wCompNo, e.wCageCodeIn, mc.wCName AS wCageCName, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode,
				(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll) as w_TotalRoll,
				e.wC_Roll, e.wC_Comm , e.wC_Drink ,
				e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , e.wCI_Roll , e.wCI_Comm ,	e.wCI_Drink ,
				e.wMI_Roll, e.wMI_Comm , e.wMI_Drink ,
				e.wBFDrink ,
				e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , (e.wBFPenalty+@sTmpBFPenalty) as wBFPenalty,
				e.wCurTotComm , e.wCurTotDrink , e.wCurTotExp, e.wCurTotExp_Card,
				e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, e.wDrinkRemain, e.wDrinkToNextMonth , e.wDrinkToCash, e.wDrinkPeriod,
				e.wExpRemain , e.wCommission ,
				0 as wCommissionCutoff,
				'H' as wTranType, 0 as wCommRate, 0 as wDrinkRate,
				isnull(@sInstCard,'') as wInstCardCodeIn, isnull(@sInstCardCode,'') as wInstCardCode, isnull(@sInstCardCName,'') as wInstCardCName,
				isnull(@sExpCard1,'') as wExpCard1CodeIn, isnull(@sExpCard1Code,'')	as wExpCard1Code, isnull(@sExpCard1CName,'') as wExpCard1CName,
				isnull(@sExpCard2,'') as wExpCard2CodeIn, isnull(@sExpCard2Code,'')	as wExpCard2Code, isnull(@sExpCard2CName,'') as wExpCard2CName,
				isnull(@sBFExpCard,'') as wBFExpCardCodeIn,	isnull(@sBFExpCardCode,'') as wBFExpCardCode, isnull(@sBFExpCardCName,'') as wBFExpCardCName,
				'OK' as wRtnStatus, cast(@sProcessType as nvarchar(100)) as wRtnSettleTran,
				0  as wDrinkGrp, 0  as wSettleLevel, @sCurDateTime as wCurDateTime, @sDeductExpOpt as wDeductExpOpt, @sMinRolling as wMinRolling,
				@sLastCompShiftYearMth as wLastCompShiftYearMth,
				e.wTableType, e.wCurrCodeLocal,
				@pGlobalPointFxRate, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr, @pLocationGrp,
				isnull(e.wFxRateCurrToHKD,0) as wFxRateCurrToHKD, isnull(e.wFxRateDivideCurrToHKD,0) as wFxRateDivideCurrToHKD,
				0 as wSortSeq,
				e.wCommissionHKD,
				0 as wCommissionCutoffHKD,
				e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD,
				r.wC_Roll_A_Play , r.wC_Roll_B_Play, r.wC_Roll_BX_Play, r.wC_Roll_B_BX_Play ,
				r.wMI_Roll_A_Play , r.wMI_Roll_B_Play, r.wMI_Roll_BX_Play, r.wMI_Roll_B_BX_Play ,
				isnull(@sRollByCurrLst,''), isnull(@sCommByCurrLst,''), @pInstantCardCodeInBPlay, isnull(@sCurrRateLst,'')
			from #sLocCompList c
			Left Join cteMthEnd e on c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn -- #1
			Left join (Select wCompNo, wCageCodeIn, wAgentCodeIn, wCurr,
							 sum((case when wShowType IN ('','E') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
							 sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
							 sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
							 sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
							 sum((case when wShowType in ('', 'E') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
							 sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
							 sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
							 sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play
						from
							#sRollList
						group by
							wCompNo, wCageCodeIn, wAgentCodeIn, wCurr) as  r on  r.wCompNo =e.wCompNo AND r.wCageCodeIn = e.wCageCodeIn and r.wAgentCodeIn=e.wAgentCodeIn and r.wCurr=e.wCurrCode -- #1
			Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
			Left Join mAgent m1 with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn
			LEFT JOIN dbo.mCage mc with (nolock) ON mc.wCompNo = e.wCompNo AND mc.wCageCodeIn = e.wCageCodeIn
			Where
				c.wStatus ='A'  and e.wTranType ='D' and
				  ((e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll)<>0 or
						(e.wCurTotExp + e.wCurTotExp_Card)<>0 or e.wExpRemain <>0)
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

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Update #sInstantResult (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		end
		else
		begin
			insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,
						wDnAgentCode, wDnAgentCName, wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode,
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
						wRollDtl_Display, wCommDtl_Display, wInstantCardCodeInBPlay, wCurrRateLst_Display)
				Select  @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, 0 as wConfirm, c.wCName as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
			 		m1.wAgentCode as wDnAgentCode, m1.wCName as wDnAgentCName, e.wCompNo, e.wCageCodeIn, mc.wCName AS wCageCName, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode,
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
					'H' as wTranType, 0 as wCommRate, 0 as wDrinkRate,
					isnull(@sInstCard,'') as wInstCardCodeIn, isnull(@sInstCardCode,'') as wInstCardCode, isnull(@sInstCardCName,'') as wInstCardCName,
					isnull(@sExpCard1,'') as wExpCard1CodeIn, isnull(@sExpCard1Code,'')	as wExpCard1Code, isnull(@sExpCard1CName,'') as wExpCard1CName,
					isnull(@sExpCard2,'') as wExpCard2CodeIn, isnull(@sExpCard2Code,'')	as wExpCard2Code, isnull(@sExpCard2CName,'') as wExpCard2CName,
					isnull(@sBFExpCard,'') as wBFExpCardCodeIn,	isnull(@sBFExpCardCode,'') as wBFExpCardCode, isnull(@sBFExpCardCName,'') as wBFExpCardCName,
					'OK' as wRtnStatus, cast(@sProcessType as nvarchar(100)) as wRtnSettleTran,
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
					isnull(@sRollByCurrLst,''), isnull(@sCommByCurrLst,''), @pInstantCardCodeInBPlay, isnull(@sCurrRateLst,'')
				from #sLocCompList c
				Left Join #sMthEndLst e on c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn -- #1
				Left join (Select wCompNo, wCageCodeIn, wAgentCodeIn,
								 sum((case when wShowType IN ('', 'E') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
								 sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
								 sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
								 sum((case when wShowType in ('B', 'BE', 'BX')  and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
								 sum((case when wShowType IN ('', 'E') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
								 sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
								 sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
								 sum((case when wShowType in ('B', 'BE','BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play
							from #sRollList group by wCompNo, wCageCodeIn, wAgentCodeIn) as  r on  r.wCompNo =e.wCompNo AND r.wCageCodeIn = e.wCageCodeIn and r.wAgentCodeIn=e.wAgentCodeIn -- #1
				Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join mAgent m1 with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn
				LEFT JOIN dbo.mCage mc WITH (NOLOCK) ON mc.wCompNo = e.wCompNo AND mc.wCageCodeIn = e.wCageCodeIn
				Where c.wStatus ='A'  and wTranType ='H' and
					  ((e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll)<>0 or
							(e.wCurTotExp + e.wCurTotExp_Card)<>0 or e.wExpRemain <>0)
				Order by e.wTranType desc, e.wBonusType, m.wSort1, m.wSort2, m.wSort3, m1.wSort1, m1.wSort2, m1.wSort3, c.wDrinkGrp, c.wSortSeq
	
			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Update #sInstantResult (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
		end
		if @pMode='V'
		begin
			--
			;with cteCommList as (
				Select @sCurDateTime as wCurDateTime, 0 as wCompNoMain, @pAgentCodeIn as wAgentCodeIn, @sAgentCode as wAgentCode,
					@sAgentCName as wAgentCName, c.wCompNo as wCompNo, c.wCageCodeIn, MAX(mc.wCName) AS wCageCName, 'RPD' as wTranType, 'Rolling' as wRpt_ItemCode,
					max(lc.wCName) as wCompCName,
					c.wCurr as wCurrCode,
					sum(wRolling) as w_TotalRoll,
					sum(wCommOrg) as wCommission,
					sum(case when c.wRollTypeCode='C' then wRolling * wFxRateChip else 0 end ) as wC_Roll,
					sum(case when c.wRollTypeCode='MI' then wRolling * wFxRateChip else 0 end ) as wMI_Roll,
					sum(case when c.wRollTypeCode='C' then c.wCommOrg else 0 end ) as wC_Comm,
					sum(case when c.wRollTypeCode='MI' then c.wCommOrg else 0 end ) as wMI_Comm,
					max(lc.wSortSeq) as wSortSeq
				from
					#sCommList c
				inner join
					#sLocCompList lc on lc.wCompNo=c.wCompNo AND lc.wCageCodeIn = c.wCageCodeIn -- #1
				LEFT JOIN 
					dbo.mCage mc ON mc.wCompNo = c.wCompNo AND mc.wCageCodeIn = c.wCageCodeIn
				group by
					c.wCompNo, c.wCageCodeIn, c.wCurr, c.wRollTypeCode
			)
			insert into #sInstantResult (wCurDateTime, wCompNoMain, wAgentCodeIn, wAgentCode, wAgentCName, wCompNo, wCageCodeIn, wCageCName, wTranType, wRpt_ItemCode,
										wCompCName, wCurrCode, w_TotalRoll, wCommission, wC_Roll, wMI_Roll, wC_Comm, wMI_Comm, wSortSeq)
			Select
				wCurDateTime, wCompNoMain, wAgentCodeIn, wAgentCode, wAgentCName, wCompNo, wCageCodeIn, wCageCName, wTranType, wRpt_ItemCode,
				wCompCName, wCurrCode, 	w_TotalRoll,
				round(wCommission, 0, (case when @sIsDeductExpByComm ='Y' then 0 else 1 end)), wC_Roll, wMI_Roll,
				round(wC_Comm,     0, (case when @sIsDeductExpByComm ='Y' then 0 else 1 end)),
				round(wMI_Comm,    0, (case when @sIsDeductExpByComm ='Y' then 0 else 1 end)),
				wSortSeq
			from
			cteCommList

			insert into #sInstantResult ( wCurDateTime, wAgentCodeIn, wAgentCode, wAgentCName, wCompNoMain, wTranType, wRpt_ItemCode,
										 wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
										 wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,
										 wRpt_Aust_AUD,	wRpt_Aust_HKD, wRpt_Aust_CNY,
										 wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
										 wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD)
				Select @sCurDateTime, @pAgentCodeIn, @sAgentCode, @sAgentCName, 0, 'RPP', wRpt_ItemCode,
						wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
						wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,
						wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
						wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
						wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD
				from
					#sPointExpenseList


			--Test
			--select * from #sPointExpenseList
			--SELECT * FROM #sBFDrinkList
			--SELECT * FROM #sExpSettleDtlList
			--SELECT * FROM #sBFExp
			--SELECT * FROM #sExpList
			--SELECT * FROM #sCommList
			--SELECT * FROM #sCommListDtl
			--SELECT * FROM #sCommListDtlSum

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Update #sInstantResult (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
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
				Select
					(wCurrCode+': '+  dbo.FormatNumber(sum(wC_Roll * wFxRateChip)/10000, 2,1))  +N'萬(現金)' as wItems
				from  #sMthEndLst
				where wTranType='D'
					and wC_Roll<>0
				group
					by wCurrCode
				union
				Select
					(wCurrCode+': '+  dbo.FormatNumber(sum(wMI_Roll * wFxRateChip)/10000, 2,1))  +N'萬(月息)' as wItems
				from  #sMthEndLst
				where wTranType='D'
					and wMI_Roll<>0
				group by
					wCurrCode
			)
		Select @sRollByCurrLst =COALESCE(@sRollByCurrLst+ char(13), '')+wItems from cteCurrLst

		set @sCommByCurrLst=''
			;with cteCurrLstByCurrCode as (
				Select
					wSettleCurrCode AS wCurrCode,
					ROUND(sum(wComm / wSettleFxRate), 0, 1) as wComm
				from  #sCommListDtlSum
				where wTranType='HD'
				group by
					wSettleCurrCode
			) ,cteCurrLst as (
				Select (wCurrCode+': '+  dbo.FormatNumber(wComm,0,0)) as wItems
				from  cteCurrLstByCurrCode
			)
		Select @sCommByCurrLst =COALESCE(@sCommByCurrLst+ char(13), '')+wItems from cteCurrLst
		set @sCommByCurrLst=(case when left(@sCommByCurrLst,1)=char(13) then right(@sCommByCurrLst, len(@sCommByCurrLst)-1) else @sCommByCurrLst end)



		insert into #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,
					wDnAgentCode, wDnAgentCName, wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode,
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
					wRollDtl_Display, wCommDtl_Display, wInstantCardCodeInBPlay, wCurrRateLst_Display)
		 Select @sCompNoMain as wCompNoMain, @pYearMth as wYearMth, 0 as wConfirm, '' as wCompCName, m.wAgentCode as wAgentCode, m.wCName as wAgentCName,
				'' as wDnAgentCode, '' as wDnAgentCName, 0 as wCompNo, '' AS wCageCodeIn, '' AS wCageCName, e.wAgentCodeIn, '' as wDnAgentCodeIn, max(e.wCurrCode) as wCurrCode,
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
				sum(e.wCommissionCutoff) as wCommissionCutoff,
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
				sum(e.wCommissionCutoffHKD) as wCommissionCutoffHKD,
				max(e.wFxRateCurrToHKD), max(e.wFxRateDivideCurrToHKD),
				max(r.wC_Roll_A_Play) , max(r.wC_Roll_B_Play), max(r.wC_Roll_BX_Play), max(r.wC_Roll_B_BX_Play),
				max(r.wMI_Roll_A_Play) , max(r.wMI_Roll_B_Play), max(r.wMI_Roll_BX_Play), max(r.wMI_Roll_B_BX_Play),
				@sRollByCurrLst, @sCommByCurrLst , @pInstantCardCodeInBPlay, @sCurrRateLst
			from #sLocCompList c
			Left Join #sMthEndLst e on c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn -- #1
			Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
			Left Join mAgent m1 with (nolock) on m1.wAgentCodeIn = e.wDnAgentCodeIn
			Left join (Select wAgentCodeIn,
							 sum((case when wShowType IN ('', 'E') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_A_Play,
							 sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_Play,
							 sum((case when wShowType='BX' and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_BX_Play,
							 sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='C' then wRolling else 0 end)) as wC_Roll_B_BX_Play,
							 sum((case when wShowType IN ('', 'E') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_A_Play,
							 sum((case when wShowType IN ('B', 'BE') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_Play,
							 sum((case when wShowType='BX' and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_BX_Play,
							 sum((case when wShowType in ('B', 'BE', 'BX') and wRollTypeCode='MI' then wRolling else 0 end)) as wMI_Roll_B_BX_Play
						from #sRollList group by wAgentCodeIn) as  r on  r.wAgentCodeIn=e.wAgentCodeIn
			Where c.wStatus ='A' and e.wTranType='H'
			group by e.wAgentCodeIn, m.wAgentCode, m.wCName

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Mode' + @pMode + ' Update #sInstantResult (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time
			goto ResultHandle
	end

ResultHandle:
	/* Trace Time */
	SET @sLogTracePrevTime = @sLogStartTime;
	SET @sLogTraceCurTime = getdate();
	SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = 'Total Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15))
							+ (CASE WHEN @sLogTraceBeginTranTime IS NOT NULL THEN ' , Update Duration (s):' + CAST((DATEDIFF(ms, @sLogTraceBeginTranTime, @sLogTraceCurTime) * 0.001) AS VARCHAR(15)) ELSE '' END) + char(13) + char(10)
							+ @sLogTraceTime +' resultHandle : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) -- trace time

	exec spa.WriteErrorLog @sCompNoMain, @pCompNo,N'spa.SetSettleInstantV2_Time', @sLogTraceTime, @sLogRtnCode output, @sLogErrMsg output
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
				wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll,
				wC_Roll, wC_Comm, wC_Drink,
				wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink,
				wMI_Roll, wMI_Comm, wMI_Drink,
				wBFDrink,
				wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty,wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
				wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod,
				wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn, wInstCardCode,
				wInstCardCName, wExpCard1CodeIn, wExpCard1Code,	wExpCard1CName, wExpCard2CodeIn, wExpCard2Code, wExpCard2CName,
				wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, wDrinkGrp,  wSettleLevel,
				wCurDateTime, wDeductExpOpt, wMinRolling, wLastCompShiftYearMth,
				wTableType,	wCurrCodeLocal, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD,
				wGlobalPoint_InForeignCurr, wLocationGrp,
				wCommissionHKD, wCommissionCutoffHKD,
				wFxRateCurrToHKD, wFxRateDivideCurrToHKD, '' AS wCustomerCName, null as wUpdDt, cast(1000000000 as bigint ) as wUpdBy, '' AS wIDNo,
				wC_Roll_A_Play, wC_Roll_B_Play, wC_Roll_BX_Play, wC_Roll_B_BX_Play,
				wMI_Roll_A_Play, wMI_Roll_B_Play, wMI_Roll_BX_Play, wMI_Roll_B_BX_Play,
				wRollDtl_Display, wCommDtl_Display, wLocationGrpLst, wInstantCardCodeInBPlay,
				--For Commission Bills 佣金單 (消費及積分表) Preview
				wRpt_ItemCode,
				wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
	   			wRpt_Philip_HKD, wRpt_Philip_CNY,  wRpt_Philip_PHP, wRpt_Philip_TWD,
				wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
				wRpt_Korea_KRW, wRpt_Korea_CNY, wCurrRateLst_Display, wRpt_Viet_HKD, wRpt_Viet_CNY,
				wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD
	From #sInstantResult
	Order by wTranType, wAgentCode, wDnAgentCode, wDrinkGrp, wSortSeq


	IF OBJECT_ID('tempdb..#sDrinkCompareList') IS NOT NULL
		DROP TABLE #sDrinkCompareList
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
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
	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sRollTranOpenStatusList') IS NOT NULL
		DROP TABLE #sRollTranOpenStatusList
	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
		DROP TABLE #sRollTranDtl
	IF OBJECT_ID('tempdb..#sInstCardDepositeLst') IS NOT NULL
		DROP TABLE #sInstCardDepositeLst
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
	IF OBJECT_ID('tempdb..#sCommListDtlSum') IS NOT NULL
		DROP TABLE #sCommListDtlSum
	IF OBJECT_ID('tempdb..#sCompCurrencyLst') IS NOT NULL
		DROP TABLE #sCompCurrencyLst
	IF OBJECT_ID('tempdb..#sBPlaySettleTranRID') IS NOT NULL
		DROP TABLE #sBPlaySettleTranRID
	IF OBJECT_ID('tempdb..#sBPlayTranSettle') IS NOT NULL
		DROP TABLE #sBPlayTranSettle
	IF OBJECT_ID('tempdb..#sBFDrinkListByLocation') IS NOT NULL
		DROP TABLE #sBFDrinkListByLocation
	IF OBJECT_ID('tempdb..#sExpSettleDtlList') IS NOT NULL
		DROP TABLE #sExpSettleDtlList
	IF OBJECT_ID('tempdb..#sPointExpenseList') IS NOT NULL
		DROP TABLE #sPointExpenseList
	IF OBJECT_ID('tempdb..#sCommListByLocation') IS NOT NULL
		DROP TABLE #sCommListByLocation
	IF OBJECT_ID('tempdb..#sChipTran') IS NOT NULL
		DROP TABLE #sChipTran
	IF OBJECT_ID('tempdb..#sChipTranFromTo') IS NOT NULL
		DROP TABLE #sChipTranFromTo
	IF OBJECT_ID('tempdb..#sSettleCurrPrioritySet') IS NOT NULL
		DROP TABLE #sSettleCurrPrioritySet
	IF OBJECT_ID('tempdb..#sVoidCCtb') IS NOT NULL
		DROP TABLE #sVoidCCtb
	IF OBJECT_ID('tempdb..#sAgentLockLst') IS NOT NULL
		DROP TABLE #sAgentLockLst
	IF OBJECT_ID('tempdb..#sChipTranFromToGrp') IS NOT NULL
		DROP TABLE #sChipTranFromToGrp

	IF OBJECT_ID('tempdb..#sBPlayCardDepositeLst') IS NOT NULL
		DROP TABLE #sBPlayCardDepositeLst
	IF OBJECT_ID('tempdb..#sInstantResult') IS NOT NULL
		DROP TABLE #sInstantResult
	IF OBJECT_ID('tempdb..#sCompList_Fill') IS NOT NULL
		DROP TABLE #sCompList_Fill
	IF OBJECT_ID('tempdb..#sExpList') IS NOT NULL
		DROP TABLE #sExpList
	IF OBJECT_ID('tempdb..#sBFDrinkList') IS NOT NULL
		DROP TABLE #sBFDrinkList
	IF OBJECT_ID('tempdb..#sBFExp') IS NOT NULL
		DROP TABLE #sBFExp
	IF OBJECT_ID('tempdb..#sSettleSet') IS NOT NULL
		DROP TABLE #sSettleSet
	IF OBJECT_ID('tempdb..#sCompCage') IS NOT NULL
		DROP TABLE #sCompCage
	IF OBJECT_ID('tempdb..#sRtnRollTranDtl') IS NOT NULL
		DROP TABLE #sRtnRollTranDtl
	IF OBJECT_ID('tempdb..#sEasyBetBPlayLst') IS NOT NULL
		DROP TABLE #sEasyBetBPlayLst
	IF OBJECT_ID('tempdb..#sEasyBetRollList') IS NOT NULL
		DROP TABLE #sEasyBetRollList
	IF OBJECT_ID('tempdb..#sEasyBetNewFlowList') IS NOT NULL
		DROP TABLE #sEasyBetNewFlowList	
	IF OBJECT_ID('tempdb..#sUpdateRollTranLst') IS NOT NULL
		DROP TABLE #sUpdateRollTranLst
	IF OBJECT_ID('tempdb..#sTmpUpdateRollingLst') IS NOT NULL
		DROP TABLE #sTmpUpdateRollingLst
	IF OBJECT_ID('tempdb..#sTmpUpdateLst') IS NOT NULL
		DROP TABLE #sTmpUpdateLst
	IF OBJECT_ID('tempdb..#sExpTranLst') IS NOT NULL
		DROP TABLE #sExpTranLst
	IF OBJECT_ID('tempdb..#sExpDepositLst') IS NOT NULL
		DROP TABLE #sExpDepositLst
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
