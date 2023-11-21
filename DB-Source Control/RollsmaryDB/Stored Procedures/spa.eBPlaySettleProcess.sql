SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[eBPlaySettleProcess]
	/*
		海外VERSION---

		客人上/下數= (((上下數 * (100-回贈))+ (轉碼*佣金率1.8/100)) * 成數)+ 現金 +消費 (if calculate WinLoss, expense is zero)
		客人現金差額= 現金 * ExchangeRate Diff
		公司上/下數= (((上下數 * (100-回贈))+ (轉碼*佣金率2.4/100)) * 成數)+ 現金 +消費 (if calculate WinLoss, expense is zero)		
		消費= 消費 * ExchangeRate
		** 如有匯率 或政府稅
			真正上/下數 =  (上/下數 – (上/下數 * (政府稅率/100))) * 匯率
		** 可用坡幣玩, 客收用人民幣結算, 食貨公司用港幣結算
		---------------------------------------------------------

		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		--exec spa.eBPlaySettleProcess 10, 'BTA00088', null, 'Y', 'N', 'Y', 0, @sRtnCode output , @sErrMessage output	-- Is Delete
		exec spa.eBPlaySettleProcess 10, 'BTA00088', null, 'Y', 'Y', 'N', 0, @sRtnCode output , @sErrMessage output		-- Is Re-Gen
		Select @sRtnCode, @sErrMessage
	*/
	@pCompNo int,
	@pRefNo varchar(20),
	@pSettleDate datetime,
	@pIsSettle varchar(1) = 'N',
	@pIsReGen varchar(1)='N',
	@pIsDelete varchar(1)='N',
	@pUpdBy bigint	,
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	----------------------------------------------------------------------------------------
	Create table #sSettleTran
    (
		wRowId int identity(1,1) primary key,
		wSeqNo int,
		wType nvarchar(10),		--- CUST 客, CUST_CASH, CUST_EXP, CUST_TIPS, COMP_ALL 公司大數, COMP 公司/代理
		wBPlayTranRID bigint,
		wRefNo varchar(20),
		wTranDate datetime2(7),
		wAgentCodeIn varchar(14),
		wBPlayAgentCodeIn varchar(14),
		wParticipantName nvarchar(40),
		wCommRate numeric(18,4) default 0,
		wDrinkRate numeric(18,4) default 0,
		wFxRate numeric(18,4) default 0,
		wDiscountRebateRate numeric(18,4) default 0,
		wAirTicketRebate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
		---
		wCapitalCurrCode varchar(3), 
		wCapitalCommission numeric(18,4) default 0,
		wCapitalDrink numeric(18,4) default 0,
		wCapitalExpense numeric(18,4) default 0,
		wCapitalCashOut numeric(18,4) default 0,
		wCapitalDiscountRebate numeric(18,4) default 0,
		wCapitalAirTicketRebate numeric(18,4) default 0,
		wCapitalRealWinLoss numeric(18,4) default 0,
		wCapitalTips numeric(18,4) default 0,
		---
		wCustCurrCode varchar(3), 
		wCustCommission numeric(18,4) default 0,
		wCustDrink numeric(18,4) default 0,
		wCustDiscountRebate numeric(18,4) default 0,
		wCustAirTicketRebate numeric(18,4) default 0,
		wCustRealWinLoss numeric(18,4) default 0,
		---
		wSettleCurrCode varchar(3), 		
		wSettleCommission numeric(18,4) default 0,
		wSettleDrink numeric(18,4) default 0,
		wSettleExpense numeric(18,4) default 0,
		wSettleCashOut numeric(18,4) default 0,
		wSettleDiscountRebate numeric(18,4) default 0,
		wSettleAirTicketRebate numeric(18,4) default 0,
		wSettleRealWinLoss numeric(18,4) default 0,
		wSettleRealWinLoss_Fin numeric(18,4) default 0,
		wSettleRealWinLossDiff numeric(18,4) default 0,
		wSettleCommissionDiff numeric(18,4) default 0,
		wSettleDrinkDiff numeric(18,4) default 0,
		wSettleExchangeDiff numeric(18,4) default 0
		---
		--wCommissionHKD numeric(18,4) default 0,
		--wDrinkHKD numeric(18,4) default 0,
		--wRealWinLossHKD numeric(18,4) default 0,
		--wRealWinLossDiffHKD numeric(18,4) default 0,
		--wCommissionDiffHKD numeric(18,4) default 0,
		--wDrinkDiffHKD numeric(18,4) default 0,
		--wExchangeDiffHKD numeric(18,4) default 0		
    );	
	Create table #sBPlayTranDtl
    (
		wBPlayTranRID bigint,
		wRefNo varchar(20),
		wTranDate datetime2(7),
		wAgentCodeIn varchar(14),
		wCustomerRID bigint,
		wCustExtID nvarchar(50),
		wGameSiteTax numeric(18,4) default 0,
		wCustCommRate numeric(18,4) default 0,
		wCustDrinkRate numeric(18,4) default 0,
		wCustDiscountRebateRate numeric(18,4) default 0,
		wCustAirTicketRebate numeric(18,4) default 0,
		wCompCommRate numeric(18,4) default 0,
		wCompDrinkRate numeric(18,4) default 0,
		wCompDiscountRebateRate numeric(18,4) default 0,		
		wCapitalCurrCode varchar(3),
		wCapitalFxRate numeric(12,6) default 0,
		wCustCurrCode varchar(3),
		wCustFxRate numeric(12,6) default 0,
		wStatusPlace nvarchar(5),
		wStatusBPlay nvarchar(5), 
		wRatio numeric(18,4) default 0,
		wCapitalType nvarchar(30),
		wGameSite int,
		wCurDateTime datetime2(7),
		wCustType nvarchar(2),
		wForeignCommRate numeric(18,4),
		wForeignType char(1),
		wAgentPaySettle char(1)
	);
	Create table #sSpecialIOUUpdate
    (
		wBPlayTranRID bigint,
		wRefNo varchar(15),
		wSettleCurrCode varchar(3), 	
		wCustRealWinLoss numeric(18,4) default 0,
		wIOUAdjustAmt numeric(18,4) default 0,
		wHoldAjustAmt numeric(18,4) default 0,
		wMarkerDays numeric(18,4) default 0
	)
	Create table #sBPlayCapitalCurrTran
    (
		wSeqNo int,
		wBPlayTranRID bigint,
		wRefNo varchar(15),
		wTranDate datetime2(7),
		wType nvarchar(10),
		wAgentCodeIn varchar(14),
		wBPlayAgentCodeIn varchar(14),
		wParticipantName nvarchar(40),
		wGameSiteTax numeric(18,4) default 0, 
		wCommRate numeric(18,4) default 0,
		wDrinkRate numeric(18,4) default 0,
		wDiscountRebateRate numeric(18,4) default 0,
		wAirTicketRebate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
		wCommRatio numeric(18,4) default 0,
		wSign int,
		wRolling numeric(18,4) default 0,
		wWinLoss numeric(18,4) default 0,
		wCapitalCurrCode varchar(3), 	
		wCapitalFxRate numeric(12,6) default 0,
		wCapitalFxRateDiv numeric(12,6) default 0,
		wCapitalFxRateDivRatio numeric(12,6) default 0,
		wCapitalCurr_Comm numeric(18,4) default 0,
		wCapitalCurr_Drink numeric(18,4) default 0,
		wCapitalCurr_Exp numeric(18,4) default 0,
		wCapitalCurr_CashOut numeric(18,4) default 0,
		wCapitalCurr_WinLossDiscountRebate numeric(18,4) default 0,
		wCapitalCurr_WinLossAfterDiscount numeric(18,4) default 0,
		wCapitalCurr_RealWinLoss numeric(18,4) default 0,
		wCapitalCurr_AirTicketRebate numeric(18,4) default 0,
		wCapitalCurr_Tips numeric(18,4) default 0,
		wCustCurrCode varchar(3),
		wCustFxRate numeric(12,6) default 0,
		wCustFxRateDiv numeric(12,6) default 0,
		wCustFxRateDivRatio numeric(12,6) default 0,
		wSettleCurrCode varchar(3),
		wFxRate numeric(12,6) default 0
	)
	----------------------------------------------------------------------------------------
	IF @pIsSettle = 'N' BEGIN   -- 暫時無用		
		set @pRtnCode = 0
		set @pErrMessage = 'OK'		
		RETURN;		
	END

	----------------------------------------------------------------------------------------
	Declare @sBPlayTranRID bigint 
	Declare @sDefaultMainCompNo int, @sCurrentDt datetime2
	Declare @sSettleDate datetime, @sSettleShift varchar(1), @sUpdBy bigint,	@sSettleDateTime datetime2
	Declare @sProc nvarchar(50) = 'eBPlaySettleProcess'

	--Special for hold capital tran	
	DECLARE @sPeriodCodeIn varchar(14), @sShiftDate DATETIME2, @sShift NVARCHAR(2), @sVoidRid NVARCHAR(20), @sSettleRealWinLoss NUMERIC(18,4)

	SET @sCurrentDt = DATEADD(HOUR,8,GETUTCDATE());
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	

	-- Get Current Date And Shift
	SELECT @sSettleDate = cs.wDate, @sSettleShift = cs.wShift From eCompShift cs Where cs.wCompNo = @pCompNo And wcomplete =0
	SET @sSettleDateTime = @sCurrentDt;
	SET @sUpdBy = @pUpdBy;
	
	
	SELECT @sBPlayTranRID = RowID From eBPlayTran where wRefNo = @pRefNo

	-- If settle existed, it is re-generate, and get the old settledatetime, updby, date, shift

	-- if parameter have settle Date, use it
	IF (@pSettleDate is not null) BEGIN
		SET @sSettleDate = @pSettleDate;
		SET @sSettleShift = '3';
	END
	-----------------------------------------------------------------------------------------------------------
	DECLARE
		@sNow			DATETIME2 = GETDATE(),
		@sContentNew	NVARCHAR(MAX)
    BEGIN TRY	
		--- Delete Settlement
		IF (@pIsDelete = 'Y' OR @pIsReGen = 'Y') BEGIN
			BEGIN TRANSACTION

				--Checking --------------------------------------------------------------------------------------------------------
  				DECLARE @sBPlayRefNo VARCHAR(20), @sSettleYearMth VARCHAR(6)
				SELECT @sSettleYearMth = wRollTranYearMth FROM dbo.eBPlayTranSettle bts WHERE wRefNo = @pRefNo AND ISNULL(wRollTranYearMth,'') != ''
					
				-- In case null value
				IF (ISNULL(@sSettleYearMth,'') = '')
				BEGIN
					SELECT @sSettleYearMth = FORMAT(wDate,'yyyyMM') FROM dbo.eBPlayTran WHERE wRefNo = @sBPlayRefNo
				END                 

				IF ((SELECT COUNT(*) FROM dbo.eBPlayTranSettle bts WHERE wRefNo = @pRefNo AND ISNULL(wSettleInstantTranNo,'') != '') > 0)
				BEGIN
					SET @pRtnCode = '667'
					SET @pErrMessage = N'記錄已被即出,不能刪除'
					RAISERROR (@pErrMessage, 16, 1);          
				END    

				IF ((SELECT COUNT(*) FROM dbo.eSettleTran st WHERE wYearMth = @sSettleYearMth AND wSettleLineGrp = '') > 0)
				BEGIN
					SET @pRtnCode = '668'
					SET @pErrMessage = N'已生成月結數據,不能刪除'
					RAISERROR (@pErrMessage, 16, 1);          
				END  

				----------------------------------------------------------------------------------------------------------

				Delete From eBPlayTranSettle Where wRefNo = @pRefNo

				--- Update wStatusOperate, wStatusPlace of eOperateTranDtl to (10, 2)
				Update eBPlayTranDtl Set wStatusBPlay = '10', wStatusPlace = '2'
				WHERE wStatusBPlay = '11' and wBPlayTranRID = @sBPlayTranRID
				
				--- Update wEndDate of eOperateTran
				Update eBPlayTran Set wEndDate = null, wStatus = '3'
				WHERE wRefNo = @pRefNo
					 
				
				UPDATE
					ep
				SET
					wStatus = CASE 
								WHEN wStatusBPlay = '1' OR (wStatusBPlay ='6' AND wStatusPlace='2') OR wStatusBPlay = '9' THEN '1' 
								WHEN wStatusBPlay BETWEEN 2 AND 5 OR (wStatusBPlay ='6' AND wStatusPlace='1') THEN '2'
								WHEN wStatusBPlay = '10' THEN '3'
								WHEN wStatusBPlay = '11' THEN '4' 
								ELSE '1' END
				FROM
					eBPlayTran ep
					LEFT JOIN eBPlayTranDtl epd on ep.RowID = epd.wBPlayTranRID
				WHERE ep.wRefNo = @pRefNo

				-----
				SET @sContentNew = 'pRefNo:' + fns.ToString(@pRefNo) + ',' + 
								   'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
								   'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
								   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  + 
								   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								   'sShift:' + fns.ToString(@sSettleShift)
        		EXEC spa.writeTableLog 10, N'1000000001', N'', @sBPlayTranRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow

				-- 還原凍結 Pass to Exchange
				--IF	(SELECT COUNT(*) FROM eCapitalTran 
				--	WHERE wBPlayRefNo = @pRefNo
				--	AND wTranType = 'CS'
				--	AND wStatus = 'O') = 0
				--BEGIN				

				--	-- Void
				--	;WITH cteCt as (
				--		SELECT TOP 1 * FROM eCapitalTran 
				--		WHERE wBPlayRefNo = @pRefNo
				--		AND wTranType = 'CR'
				--		AND wType = 'H'
				--		ORDER BY RowID desc
				--	)
				--	UPDATE cteCt SET 
				--		@sVoidRid = RowID,
				--		wIsVoid = 'Y',
				--		wUpdBy = @pUpdBy,
				--		wUpdDt = DATEADD(HOUR,8,GETUTCDATE())
				--	------------------------------------------------------
				--	-- Insert Void record

				--	SELECT 
				--	@sPeriodCodeIn = isnull(sp.wPeriodCodeIn, '')
				--	, @sShiftDate=cs.wDate
				--	, @sShift = cs.wShift 
				--		From mSettlePeriod sp
				--	  inner Join eCompShift cs on cs.wCompNo=sp.wCompNo
				--	  Where cs.wCompno = (SELECT TOP 1 wCompNo FROM eCapitalTran WHERE wBPlayRefNo = @pRefNo AND wTranType = 'CS' AND wType = 'H' ORDER BY RowID DESC) and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate  

				--	INSERT INTO eCapitalTran
				--	(wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo)
				--	SELECT TOP 1
				--	wCompNo
				--	,wCageCodeIn
				--	,@sShiftDate AS wDate
				--	,DATEADD(HOUR, 8, GETUTCDATE()) AS wCurDateTime
				--	,@sShift AS wShift
				--	,DATEADD(HOUR, 8, GETUTCDATE()) AS wOrgDate
				--	,'CR'
				--	,wAgentCodeIn
				--	,wDepositor
				--	,wRefNo
				--	,wChipCode
				--	,wAmount * - 1 AS wAmount
				--	,wAmount_ToNew * - 1 AS wAmount_ToNew
				--	,wDayIssueInterest
				--	,wType
				--	,'[系統修改' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20) + ' 取消結算' AS wRemark
				--	,wStatus
				--	,wLastSettleDate
				--	,wTotSetAmt * - 1 AS wTotSetAmt
				--	,@sPeriodCodeIn AS wPeriodCodeIn
				--	,wPrtPage
				--	,wPrtRow
				--	,wLinkRefNo
				--	,wGuid
				--	,wUpdBy
				--	,wUpdDt
				--	,wIsInternal
				--	,wIsInterest
				--	,wInterestYearMth
				--	,wAuthBy
				--	,wCustomerRid
				--	,wRate
				--	,wIsIncludeCredit
				--	,@sVoidRid AS wVoidRid
				--	,'Y' ASwIsVoid
				--	,wIOURid
				--	,wIOUType
				--	,wIOURefNo
				--	,wFreezeType
				--	,wOperateRefNo
				--	,wForeignRefNo
				--	,wForeignTourNo
				--	,wCurrCode
				--	,wFxRate
				--	,wAmountHKD * -1 AS wAmountHKD
				--	,wAmount_ToNewHKD * -1 AS wAmount_ToNewHKD
				--	,wTotSetAmtHKD * -1 AS wTotSetAmtHKD
				--	,wMType
				--	,wBPlayRefNo
				--	FROM eCapitalTran
				--	WHERE wBPlayRefNo = @pRefNo
				--		AND wTranType = 'CS'
				--		AND wType = 'H'
				--	ORDER BY RowID desc


				--	------------------------------------------------
				--	-- update back status
				--	;WITH cteCt as (
				--		SELECT TOP 1 * FROM eCapitalTran 
				--		WHERE wBPlayRefNo = @pRefNo
				--		AND wTranType = 'CS'
				--		AND wType = 'H'
				--		ORDER BY RowID desc
				--	)
				--	UPDATE cteCt SET 
				--	wStatus = 'O'
				--	,wAmount_ToNew = 0
				--	,wAmount_ToNewHKD = 0
				--	,wTotSetAmt = 0
				--	,wTotSetAmtHKD = 0
				--	,wUpdBy = @pUpdBy
				--	,wUpdDt = DATEADD(HOUR,8,GETUTCDATE())


				--END
					
			COMMIT
		END

		IF (@pIsDelete = 'N')
		BEGIN

		----------------------------------------------Start----------------------------------------------------

			--- Get Default Company commission Rate
				--Select @sCompCommRate = isnull(wValue, 2.4) from mSysTable Where wItemCode='BPlay_COMPCOMMRATE'			
			--- Get Customer Commission Rate, Capital CurrCode, Cust CurrCode and FxRate
			Insert into #sBPlayTranDtl (wBPlayTranRID, wRefNo, wTranDate, wAgentCodeIn, wCustomerRID, wCustExtID, wGameSiteTax, 
									   wCustCommRate, wCustDrinkRate, wCustDiscountRebateRate, wCustAirTicketRebate,
									   wCompCommRate, wCompDrinkRate, wCompDiscountRebateRate,
									   wCapitalCurrCode, wCapitalFxRate, wCustCurrCode, wCustFxRate, wStatusPlace, wStatusBPlay, wRatio, wCapitalType, wGameSite, wCurDateTime,wCustType,wForeignCommRate,wForeignType,wAgentPaySettle)
			Select fd.wBPlayTranRID, f.wRefNo, fd.wDate, fd.wAgentCodeIn, f.wCustomerRID, f.wCustExtID, isnull(fd.wGameSiteTax,0) as wGameSiteTax,
				   isnull(fd.wCommRate, 0) as wCustCommRate, isnull(fd.wDrinkRate, 0) as wCustDrinkRate, isnull(fd.wDiscountRebateRate, 0) as wCustDiscountRebateRate, isnull(fd.wAirTicketRebate, 0) as wCustAirTicketRebate, 
				   isnull(f.wCompCommRate, 0) as wCompCommRate, isnull(f.wCompDrinkRate, 0) as wCompDrinkRate, isnull(f.wCompDiscountRebateRate, 0) as wCompDiscountRebateRate, 
				   isnull(fd.wCapitalCurrCode, 'HKD') as wCapitalCurrCode,  isnull(fd.wCapitalFxRate,1) as wCapitalFxRate, 
				   isnull(fd.wCustCurrCode, 'HKD') as wCustCurrCode, isnull(fd.wCustFxRate, 1) as wCustFxRate,
				   fd.wStatusPlace, fd.wStatusBPlay,
				   (Select isnull(sum(fa.wRatio + fa.wShareRatio),0) From eBPlayTranAgent fa Where fa.wBPlayTranRID = fd.wBPlayTranRID) as wRatio, 
				   wCapitalType, fd.wGameSite, f.wCurDateTime,fd.wCustType, isnull(f.wForeignCommRate,0),isnull(f.wForeignType,'N'),isnull(fd.wAgentPaySettle,'N')
				From eBPlayTranDtl fd 
				inner Join
				eBPlayTran f on f.RowID = fd.wBPlayTranRID
				Where  fd.wStatusBPlay In ('10','11') And fd.wStatusPlace = '2' And fd.wSeqNo = 1 and f.wRefNo = @pRefNo
				-- need to check status in 10 & 11, Because Bplay will update statusbplay to 11 before settle.......... 

--select t.wRefNo, td.* from #sBPlayTranDtl td inner join eBPlayTran t on t.RowID = td.wBPlayTranRID;return;
							
			--- Checking
			IF (Select count(*) From #sBPlayTranDtl Where wCapitalCurrCode is null Or wCustCurrCode is null) > 0 BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Currency Info Not Find'
				raiserror (@pErrMessage, 11, 1)
			END
						
						
			--- Calculate the Real WinLose
			;With TmpBPlay as (
				Select '' as wLinkType, t.wGameSiteTax, fd.wBPlayTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, 
						sum(isnull(fd.wRolling,0)) as wRolling, sum(isnull(fd.wWinLoss,0)) as wWinLoss, 0 as wExpense,
						--(Select isnull(sum(fe.wAmount),0) * -1 From eBPlayTranDtlInOut fe
						--		inner join eBPlayTranDtl fd1 on fd1.RowID=fe.wBPlayTranDtlRID 
						--	Where fe.wInOutType = 'CASH' And fd1.wBPlayTranRID = fd.wBPlayTranRID) 							
						0 as wCashOut,
						(Select isnull(sum(fe.wAmount),0) From eBPlayTranDtlInOut fe
								inner join eBPlayTranDtl fd1 on fd1.RowID=fe.wBPlayTranDtlRID 
							Where fe.wInOutType = 'TIPS' And fd1.wBPlayTranRID = fd.wBPlayTranRID) as wTips,
						t.wCustAirTicketRebate as wAirTicketRebate,
						fd.wCapitalCurrCode, fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustCurrCode, fd.wCustFxRate, fd.wCustFxRateDiv, fd.wSettleCurrCode,
						-- CapitalToComp, CustToComp
						isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate) as wCapitalToCompFxRate, 
						isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv) as wCapitalToCompFxRateDiv,
						isnull(fd.wCustToCompFxRate, fd.wCustFxRate) as wCustToCompFxRate, 
						isnull(fd.wCustToCompFxRateDiv, fd.wCustFxRateDiv) as wCustToCompFxRateDiv,
						-- check CapitalToComp have exchange diff or not  (比海外部食, eg. FxRate 對 Cust is 8, then 公司 is 7, 海外部 is 1)			
						(CASE WHEN fd.wCapitalFxRate <> isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate) Or 
								   fd.wCapitalFxRateDiv <> isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv) THEN 'Y' ELSE 'N' END) as wHaveCapitalToCompExchangeDiff,						
						-- if CapitalToComp have exchange diff, then CustToComp no need to check, because can't have two exchange different
						(CASE WHEN fd.wCapitalFxRate <> isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate) Or 
								   fd.wCapitalFxRateDiv <> isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv) THEN 'N' ELSE 
								   (CASE WHEN fd.wCustFxRate <> isnull(fd.wCustToCompFxRate, fd.wCustFxRate) Or
											 fd.wCustFxRateDiv <> isnull(fd.wCustToCompFxRateDiv, fd.wCustFxRateDiv) THEN 'Y' ELSE 'N' END)
							END) as wHaveCustToCompExchangeDiff,
						-- CapitalToBPlaySite, CustToBPlaySite
						fd.wCapitalFxRate as wCapitalToBPlaySiteFxRate, 
						fd.wCapitalFxRateDiv as wCapitalToBPlaySiteFxRateDiv,
						fd.wCustFxRate as wCustToBPlaySiteFxRate, 
						fd.wCustFxRateDiv as wCustToBPlaySiteFxRateDiv,
						-- check CustToBPlaySite have exchange diff or not (Cash與海外賭場差額, eg. 太陽城對客 is 8, but 賭場當日對客　is 7.2, then 要補回差額 0.8 比客)			
						'N' as wHaveCapitalToBPlaySiteExchangeDiff, 'N' as wHaveCustToBPlaySiteExchangeDiff,
						max(dbo.fnCalcFxRate(fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustFxRate, fd.wCustFxRateDiv)) as wFxRate
					From eBPlayTranDtl fd
						 inner join #sBPlayTranDtl t on t.wBPlayTranRID = fd.wBPlayTranRID
					Group by  t.wGameSiteTax, fd.wBPlayTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, t.wCustAirTicketRebate, 
						fd.wCapitalCurrCode, fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustCurrCode, fd.wCustFxRate, fd.wCustFxRateDiv, fd.wSettleCurrCode,
						isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate), isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv),
						isnull(fd.wCustToCompFxRate, fd.wCustFxRate),	isnull(fd.wCustToCompFxRateDiv, fd.wCustFxRateDiv)

				-----For Cash and Exp and Tips

				union all
				Select (fe.wInOutType) as wLinkType,  t.wGameSiteTax, fd.wBPlayTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn,
						(CASE WHEN fe.wInOutType = 'EXP' THEN null ELSE t.wCustomerRID END) as wCustomerRID,
						(CASE WHEN fe.wInOutType = 'EXP' THEN '' ELSE t.wCustExtID END) as wCustExtID, 
						0 as wRolling, 0 as wWinLoss, 
						sum(isnull((CASE WHEN fe.wInOutType = 'EXP' THEN fe.wAmount ELSE 0 END),0)) * -1 as wExpense,
						sum(isnull((CASE WHEN fe.wInOutType = 'CASH' THEN fe.wAmount ELSE 0 END),0)) as wCashOut,
						sum(isnull((CASE WHEN fe.wInOutType in ('TIPS') THEN fe.wAmount ELSE 0 END),0)) as wTips,
						0 as wAirTicketRebate,
						fd.wCapitalCurrCode, 1 as wCapitalFxRate, 1 as wCapitalFxRateDiv, fd.wCustCurrCode, fe.wCustFxRate, fe.wCustFxRateDiv, fd.wSettleCurrCode,
						-- CapitalToComp, CustToComp
						1 as wCapitalToCompFxRate, 
						1 as wCapitalToCompFxRateDiv,
						fe.wCustFxRate as wCustToCompFxRate, 
						fe.wCustFxRateDiv as wCustToCompFxRateDiv,
						-- check CapitalToComp have exchange diff or not (比海外部食, eg. FxRate 對 Cust is 8, then 公司 is 7, 海外部 is 1)			
						'N' as wHaveCapitalToCompExchangeDiff, 'N' as wHaveCustToCompExchangeDiff,						
						-- CapitalToBPlaySite, CustToBPlaySite
						1 as wCapitalToBPlaySiteFxRate, 
						1 as wCapitalToBPlaySiteFxRateDiv,
						isnull(fe.wCustToBPlaySiteFxRate, fe.wCustFxRate) as wCustToBPlaySiteFxRate, 
						isnull(fe.wCustToBPlaySiteFxRateDiv, fe.wCustFxRateDiv) as wCustToBPlaySiteFxRateDiv,
						-- check CustToBPlaySite have exchange diff or not (Cash與海外賭場差額, eg. 太陽城對客 is 8, but 賭場當日對客　is 7.2, then 要補回差額 0.8 比客)			
						'N' as wHaveCapitalToBPlaySiteExchangeDiff,
						(CASE WHEN fe.wCustFxRate <> isnull(fe.wCustToBPlaySiteFxRate, fe.wCustFxRate) Or
								   fe.wCustFxRateDiv <> isnull(fe.wCustToBPlaySiteFxRateDiv, fe.wCustFxRateDiv) THEN 'Y' ELSE 'N' END)
							as wHaveCustToBPlaySiteExchangeDiff,
						max(dbo.fnCalcFxRate(fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustFxRate, fd.wCustFxRateDiv)) as wFxRate
					From eBPlayTranDtlInOut fe
						inner join eBPlayTranDtl fd on fd.RowID=fe.wBPlayTranDtlRID 
						inner join #sBPlayTranDtl t on t.wBPlayTranRID = fd. wBPlayTranRID
					Where (fe.wInOutType in ('EXP' , 'TIPS') Or 
								(fe.wInOutType not in ('EXP','TIPS') And fe.wCustFxRate <> isnull(fe.wCustToBPlaySiteFxRate, fe.wCustFxRate) Or
								 fe.wCustFxRateDiv <> isnull(fe.wCustToBPlaySiteFxRateDiv, fe.wCustFxRateDiv)))
					Group by t.wGameSiteTax, fd.wBPlayTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, fe.wInOutType, 
						fd.wCapitalCurrCode, fd.wCustCurrCode, fd.wSettleCurrCode,
						fe.wCustFxRate, fe.wCustFxRateDiv, isnull(fe.wCustToCompFxRate, fe.wCustFxRate), isnull(fe.wCustToCompFxRateDiv, fe.wCustFxRateDiv),
						isnull(fe.wCustToBPlaySiteFxRate, fe.wCustFxRate), isnull(fe.wCustToBPlaySiteFxRateDiv, fe.wCustFxRateDiv)
			)
			
 --Select * from TmpBPlay;return;	  

			,TmpBPlayAgent as (		
				Select 1 as wSeqNo, wBPlayTranRID, '' as wLinkType, 'CUST' as wType, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
						wCustCommRate as wCommRate, wCompDrinkRate as wDrinkRate, wCustDiscountRebateRate as wDiscountRebateRate, wCustAirTicketRebate as wAirTicketRebate,
						wRatio,100 as wCommRatio, 1 as wSign
					From #sBPlayTranDtl
				--Union All
				--Select 2 as wSeqNo, wBPlayTranRID, wLinkType, 'CUST_CASH' as wType, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
				--		null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
				--		100 as wRatio, 1 as wSign
				--	From TmpBPlay Where wLinkType In ('CASH')
				Union ALL
				Select 2 as wSeqNo, wBPlayTranRID, wLinkType, 'CUST_TIPS' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio,100 as wCommRatio, 1 as wSign
					From TmpBPlay Where wLinkType = 'TIPS'
				--Union All
				--Select 4 as wSeqNo, wBPlayTranRID, wLinkType, 'CUST_EXP' as wType, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
				--		null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
				--		100, 1 as wSign
				--	From TmpBPlay Where wLinkType In ('EXP')
				Union All
				Select 5 as wSeqNo, wBPlayTranRID, '' as wLinkType, 'COMP_ALL' as wType, '' as wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
						wCompCommRate as wCommRate, wCompDrinkRate as wDrinkRate, wCompDiscountRebateRate as wDiscountRebateRate, wCustAirTicketRebate as wAirTicketRebate, 
						wRatio as wRatio,100 as wCommRatio, -1 as wSign
					From #sBPlayTranDtl
				--Union All
				--Select 6 as wSeqNo, fd.wBPlayTranRID, (CASE WHEN wLinkType In ('EXP','CASH') THEN 'CUST_'+wLinkType ELSE '' END) as wLinkType, 
				--		'OVERSEA' as wType, '' as wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
				--		fd.wCompCommRate as wCommRate, fd.wCompDrinkRate as wDrinkRate, fd.wCompDiscountRebateRate as wDiscountRebateRate, fd.wCustAirTicketRebate as wAirTicketRebate, 
				--		fd.wRatio as wRatio, -1 as wSign
				--	From TmpBPlay t 
				--		inner join #sBPlayTranDtl fd on fd.wBPlayTranRID = t.wBPlayTranRID
				--	Where (t.wHaveCapitalToCompExchangeDiff = 'Y' Or t.wHaveCustToCompExchangeDiff = 'Y')


				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'COMP', '' as wAgentCodeIn, fa.wAgentCodeIn as wBPlayAgentCodeIn, fa.wParticipantName as wParticipantName,
						--fd.wCompCommRate as wCommRate, 
						
						--Special for 月結 - AGENT 
						--馬尼拉 佣金月結  
						CASE WHEN fd.wAgentCodeIn = fa.wAgentCodeIn and fd.wGameSite in ('30','33','34','36','37') THEN 0 ELSE 
						CASE WHEN fa.wParticipantName = N'公司' and wAgnetTtlRatio = 0 and fd.wGameSite in ('30','33','34','36','37') THEN fd.wCompCommRate ELSE 
						-- 馬尼拉公司, 偷食50%
						CASE WHEN fa.wParticipantName = N'公司' and wAgnetTtlRatio = 50 and wCompDiffCompRatio = 0 and fd.wGameSite in ('30','33','34','36','37') then fd.wCompCommRate ELSE
						--Special for 雙重身份 另加如果營運/公司佔
						CASE WHEN fa.wRatio + fa.wShareRatio = 0 and fd.wAgentCodeIn != fa.wAgentCodeIn THEN 0 ELSE 
						CASE WHEN fd.wCustType = 'N' AND fd.wForeignType = 'Y'  THEN fd.wCompCommRate - fd.wForeignCommRate ELSE 
						fd.wCompCommRate 
						END END	END END END as wCommRate, 

						--食津 只會係公司比
						case when fd.wAgentCodeIn = fa.wAgentCodeIn or fa.wParticipantName in (N'公司',N'營運') then fd.wCompDrinkRate 
						else 0 end 
						as wDrinkRate, 						
						
						fd.wCompDiscountRebateRate as wDiscountRebateRate, fd.wCustAirTicketRebate as wAirTicketRebate, 
						fa.wRatio + fa.wShareRatio as wRatio,
						Case 
							-- Agent 一定收足 100%
							when fd.wAgentCodeIn = fa.wAgentCodeIn then 100 

							-- 馬尼拉公司
							WHEN fa.wParticipantName = N'公司' and wAgnetTtlRatio = 0 and fd.wGameSite in ('30','33','34','36','37') then 100

							-- 馬尼拉公司, 偷食50%
							WHEN fa.wParticipantName = N'公司' and wAgnetTtlRatio = 50 and wCompDiffCompRatio = 0 and fd.wGameSite in ('30','33','34','36','37') then 50

							-- 公司 
							when fa.wParticipantName in (N'公司',N'營運') then 
							(fa.wRatio 
							+ CASE WHEN wCompTtlRatio = 0 THEN 0 ELSE wCompDiffCompRatio END
							+ CASE WHEN wAgnetTtlRatio = 0 THEN fa.wShareRatio ELSE 0 END) / --加入股東佔成 + 如果冇股東食
							case when wTtlRatio = 0 then 1 else -- Agent 食哂 所以除1 如果唔係會除零 							
							wTtlRatio end * 100 -- 佔成除以公司加股東佔成數
							--股東
							else (fa.wRatio 
							+ CASE WHEN wAgnetTtlRatio = 0 THEN 0 ELSE wAgentDiffCompRatio END
							+ CASE WHEN wCompTtlRatio = 0 THEN fa.wShareRatio ELSE 0 END) / -- 加入公司佔成 + 如果冇公司食
							case when wTtlRatio = 0 then 1 else -- Agent 食哂 所以除1 如果唔係會除零
							wTtlRatio  end  * 100 End -- 佔成除以公司加股東佔成數
							as wCommRatio,
						-1 as wSign
					From #sBPlayTranDtl fd
					Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
					Left Join mAgent a on a.RowID = fa.wAgentCodeIn
					Left Join 		
					-----Cal ShareRatio
					(Select 
					fd.wBPlayTranRID,
					Sum(fa.wRatio + fa.wShareRatio) as wTtlRatio,
					Sum(Case when fa.wParticipantName in (N'公司',N'營運') then fa.wShareRatio else 0 End) as wAgentDiffCompRatio,
					Sum(Case when fa.wParticipantName = '' then fa.wShareRatio else 0 End) as wCompDiffCompRatio,
					Sum(Case when fa.wParticipantName in (N'公司',N'營運') then fa.wRatio + fa.wShareRatio else 0 End) as wCompTtlRatio,		--special 如果冇AGENT 食而公司又有免佣
					Sum(Case when fa.wParticipantName = '' then fa.wRatio + fa.wShareRatio else 0 End) as wAgnetTtlRatio		--special 如果公司冇食而AGENT又有免佣
					from #sBPlayTranDtl fd 
					Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID and fd.wAgentCodeIn != fa.wAgentCodeIn
					group by fd.wBPlayTranRID
					) as cr on cr.wBPlayTranRID = fd.wBPlayTranRID

				-----Special for SunCity Member 
				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'COMP', '' as wAgentCodeIn, '' as wFBPlayAgentCodeIn, N'海外廳' as wParticipantName,
						fd.wForeignCommRate as wCommRate, 0 as wDrinkRate, 0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						-1 as wSign
					From #sBPlayTranDtl fd
					WHERE fd.wCustType = 'N' AND fd.wForeignType = 'Y'
				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'MTHCOMM', '' as wAgentCodeIn, wAgentCodeIn as wFBPlayAgentCodeIn, N'海外廳' as wParticipantName,
						fd.wForeignCommRate as wCommRate, 0 as wDrinkRate, 0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						1 as wSign
					From #sBPlayTranDtl fd
					WHERE fd.wCustType = 'N' AND fd.wForeignType = 'Y'
				--Special for 月結 - AGENT ---------------------------------------------------------------------
				--馬尼拉 佣金月結  				
				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'MTHCOMM', '' as wAgentCodeIn, fd.wAgentCodeIn as wFBPlayAgentCodeIn, N'公司' as wParticipantName,
						fd.wCompCommRate as wCommRate, 
						case when fd.wAgentCodeIn = fa.wAgentCodeIn or fa.wParticipantName in (N'公司',N'營運') then fd.wCompDrinkRate 
						else 0 end 
						as wDrinkRate, 
						0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						100	as wCommRatio,
						1 as wSign
				From #sBPlayTranDtl fd
				Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
				Left Join mAgent a on a.RowID = fa.wAgentCodeIn
				Left Join 		
				-----Cal ShareRatio
				(Select 
				fd.wBPlayTranRID,
				Sum(fa.wRatio + fa.wShareRatio) as wTtlRatio,
				Sum(Case when fa.wParticipantName in (N'公司',N'營運') then fa.wShareRatio else 0 End) as wAgentDiffCompRatio,
				Sum(Case when fa.wParticipantName = '' then fa.wShareRatio else 0 End) as wCompDiffCompRatio,
				Sum(Case when fa.wParticipantName in (N'公司',N'營運') then fa.wRatio + fa.wShareRatio else 0 End) as wCompTtlRatio,		--special 如果冇AGENT 食而公司又有免佣
				Sum(Case when fa.wParticipantName = '' then fa.wRatio + fa.wShareRatio else 0 End) as wAgnetTtlRatio		--special 如果公司冇食而AGENT又有免佣
				from #sBPlayTranDtl fd 
				Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID and fd.wAgentCodeIn != fa.wAgentCodeIn
				group by fd.wBPlayTranRID
				) as cr on cr.wBPlayTranRID = fd.wBPlayTranRID
				WHERE fd.wAgentCodeIn = fa.wAgentCodeIn and fa.wParticipantName = '' AND fd.wCompCommRate > 0 and fd.wGameSite in ('30','33','34','36','37') 
			
				--Special for 月結 - 偷食 ---------------------------------------------------------------------
				--馬尼拉 佣金月結  				
				Union All
				Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'MTHCOMM', '' as wAgentCodeIn, fa.wAgentCodeIn as wFBPlayAgentCodeIn, N'公司' as wParticipantName,
						fd.wCompCommRate as wCommRate, 
						case when fd.wAgentCodeIn = fa.wAgentCodeIn or fa.wParticipantName in (N'公司',N'營運') then fd.wCompDrinkRate 
						else 0 end 
						as wDrinkRate, 
						0 as wDiscountRebateRate, 0 as wAirTicketRebate, 
						0 as wRatio,
						50	as wCommRatio,
						1 as wSign
				From #sBPlayTranDtl fd
				Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
				Left Join mAgent a on a.RowID = fa.wAgentCodeIn
				WHERE fd.wAgentCodeIn != fa.wAgentCodeIn and fa.wParticipantName = '' AND fd.wCompCommRate > 0 and fd.wGameSite in ('30','33','34','36','37')
				AND fa.wRatio = 50
				
									

				------------------------Special For ShareRatio in Setting Table-----------------
				--Union All
				--Select 7 as wSeqNo, fd.wBPlayTranRID, '' as wLinkType, 'COMP', '' as wAgentCodeIn, fa.wAgentCodeIn as wBPlayAgentCodeIn, fa.wParticipantName as wParticipantName,
				--		fd.wCompCommRate as wCommRate, fd.wCompDrinkRate as wDrinkRate, fd.wCompDiscountRebateRate as wDiscountRebateRate, fd.wCustAirTicketRebate as wAirTicketRebate, 
				--		fa.wRatio as wRatio,
				--		Case when fd.wAgentCodeIn = fa.wAgentCodeIn then 100 
				--			 when fa.wParticipantName = '公司' then (fa.wRatio + wDiffCompRatio) / case when wTtlCompRatio = 0 then 1 else wTtlCompRatio end * 100
				--			 --else Case When fd.wCapitalType = 'C' then fa.wRatio Else Case When cr.wShareRatio >= fa.wRatio Then 0 else (fa.wRatio - cr.wShareRatio)  End End / isnull(wTtlCompRatio,1) * 100 End
				--			 else Case When cr.wShareRatio >= fa.wRatio Then 0 else (fa.wRatio - cr.wShareRatio)  End / case when wTtlCompRatio = 0 then 1 else wTtlCompRatio end  * 100 End
				--			 as wCommRatio,
				--		-1 as wSign
				--	From #sBPlayTranDtl fd
				--	Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
				--	Left Join mAgent a on a.RowID = fa.wAgentCodeIn
				--	Left Join 				
					
				--	(Select fd.wGameSite, 
				--	Sum(fa.wRatio) as wTtlCompRatio,
				--	--Sum(Case when fd.wCapitalType = 'C' OR fa.wParticipantName = '公司' then 0 else case when bs.wShareRatio > fa.wRatio then bs.wShareRatio - fa.wRatio Else bs.wShareRatio End End) as wDiffCompRatio,
				--	Sum(Case when fa.wParticipantName = '公司' then 0 else case when bs.wShareRatio > fa.wRatio then bs.wShareRatio - fa.wRatio Else bs.wShareRatio End End) as wDiffCompRatio,
				--	isnull(bs.wShareRatio,0) as wShareRatio from #sBPlayTranDtl fd 
				--	Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID
				--	Left Join 					
				--	(Select isnull(wShareRatio,0) as wShareRatio, wCompNo
				--	From #sBPlayTranDtl fd
				--	Left Join eBPlayTranAgent fa on fa.wBPlayTranRID = fd.wBPlayTranRID and fd.wAgentCodeIn = fa.wAgentCodeIn
				--	Left Join mBPlaySet bs on fd.wGameSite = bs.wCompNo and fd.wCurDateTime >= bs.wEffectDate and fd.wCurDateTime <= isnull(bs.wExpireDate,dateadd(hour,8,getutcdate()))
				--	and fa.wRatio = bs.wAgentRatio and fd.wCompCommRate = bs.wCommRate
				--	) as bs on fd.wGameSite = bs.wCompNo
				--	where fd.wAgentCodeIn != fa.wAgentCodeIn --and fa.wParticipantName != '公司'
				--	group by fd.wGameSite,bs.wShareRatio) as cr on fd.wGameSite = cr.wGameSite
				------------------------END------- Special For ShareRatio in Setting Table-----------------


				--Union All
				--Select 10 as wSeqNo, wBPlayTranRID, wLinkType, 'COMP_EXP' as wType, '' as wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,
				--		null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
				--		100, -1 as wSign
				--	From TmpBPlay Where wLinkType In ('EXP')			
			)


--Select * from TmpBPlayAgent;
--Select * from #sBPlayTranDtl;return;

			Insert into #sBPlayCapitalCurrTran
				(wSeqNo, wBPlayTranRID, wRefNo, wTranDate, wType, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wGameSiteTax, 
						 wCommRate, wDrinkRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wCommRatio, wSign, wRolling, wWinLoss, 
						 wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
						 wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut,wCapitalCurr_Tips, wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_WinLossAfterDiscount,
						 wCapitalCurr_RealWinLoss, wCapitalCurr_AirTicketRebate, 
						 wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wSettleCurrCode, wFxRate)
				Select oc.wSeqNo, 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN null ELSE oc.wBPlayTranRID END) as wBPlayTranRID, 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN '' ELSE t.wRefNo END) as wRefNo,
					t.wTranDate, oc.wType, oc.wAgentCodeIn, oc.wBPlayAgentCodeIn, oc.wParticipantName, t.wGameSiteTax, 
					oc.wCommRate, oc.wDrinkRate, oc.wDiscountRebateRate, oc.wAirTicketRebate, oc.wRatio, oc.wCommRatio, oc.wSign,
					t.wRolling, 
					
					(CASE WHEN (oc.wParticipantName != N'海外廳') THEN 
								wWinLoss
								ELSE 0 END) as wWinLoss,

					---------------------------------------
					wCapitalCurrCode as wCapitalCurrCode,					
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','CUST_CASH','CUST_TIPS','COMP_EXP') THEN 
								t.wCapitalFxRate 
						  WHEN oc.wType='OVERSEA' THEN 
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' Or (t.wCapitalFxRate = t.wCapitalToCompFxRate) THEN t.wCapitalToCompFxRate
								ELSE (t.wCapitalFxRate - t.wCapitalToCompFxRate) END) 
						  WHEN oc.wType IN ('COMP','MTHCOMM') THEN
								t.wCapitalToCompFxRate 
						  END) as wCapitalFxRate,			
					---
					t.wCapitalFxRateDiv,
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','CUST_CASH','CUST_TIPS','COMP_EXP') THEN 1
						  WHEN oc.wType='OVERSEA' THEN
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' Or (t.wCapitalFxRateDiv = t.wCapitalToCompFxRateDiv) THEN 1
								ELSE 1 - Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END)
						  WHEN oc.wType IN ('COMP','MTHCOMM') THEN
								Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) 
						  END) as wCapitalFxRateDivRatio,		   
					---
					--Round((t.wRolling * (oc.wCommRate/100)) * (oc.wRatio/100),0) as wCapitalCurr_Comm,
					Round((t.wRolling * (oc.wCommRate/100)) * (oc.wCommRatio/100),0) as wCapitalCurr_Comm,
					Round((t.wRolling * (oc.wDrinkRate/100)) * (oc.wCommRatio/100),0) as wCapitalCurr_Drink,
					isnull(t.wExpense,0) as wCapitalCurr_Exp,
					--isnull(t.wCashOut,0) as wCapitalCurr_CashOut,

					-- All Company
					(CASE WHEN oc.wType In ('CUST','CUST_CASH','COMP_ALL','MTHCOMM') AND (oc.wParticipantName != N'海外廳')  THEN 
								isnull(t.wCashOut,0)
								ELSE 0 END) as wCapitalCurr_CashOut,
					(CASE WHEN oc.wType In ('CUST','CUST_TIPS','COMP_ALL','COMP','MTHCOMM') AND (oc.wParticipantName != N'海外廳')  THEN 
								isnull(t.wTips,0)
								ELSE 0 END) as wCapitalCurr_Tips,
					------------------------------------------------------------------------------

					Round(t.wWinLoss * (isnull(oc.wDiscountRebateRate,0)/100),0) as wCapitalCurr_WinLossDiscountRebate,

					--Round(t.wWinLoss * (1- (isnull(oc.wDiscountRebateRate,0)/100)),0) as wCapitalCurr_WinLossAfterDiscount,
					(CASE WHEN (oc.wParticipantName != N'海外廳') THEN 
								Round(t.wWinLoss * (1- (isnull(oc.wDiscountRebateRate,0)/100)),0)
								ELSE 0 END) as wCapitalCurr_WinLossAfterDiscount,

					0 as wCapitalCurr_RealWinLoss,
					t.wAirTicketRebate as wCapitalCurr_AirTicketRebate,
					---------------------------------------
					wCustCurrCode as wCustCurrCode,
					---
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','COMP_EXP') THEN 
								t.wCustFxRate
						  WHEN oc.wType='OVERSEA' THEN 
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' Or (t.wCustFxRate = t.wCustToCompFxRate) THEN t.wCustToCompFxRate
								ELSE (t.wCustFxRate - t.wCustToCompFxRate) END) 
						  WHEN oc.wType IN ('COMP','MTHCOMM') THEN
								t.wCustToCompFxRate 
						  WHEN oc.wType in ('CUST_CASH','CUST_TIPS') THEN
								(CASE WHEN wHaveCustToBPlaySiteExchangeDiff = 'N' Or (t.wCustFxRate = t.wCustToBPlaySiteFxRate) THEN t.wCustToBPlaySiteFxRate
								ELSE (t.wCustFxRate - t.wCustToBPlaySiteFxRate) END) 
						  END) as wCustFxRate,
					---
					t.wCustFxRateDiv,
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','COMP_EXP') THEN 1
						  WHEN oc.wType='OVERSEA' THEN
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' Or (t.wCustFxRateDiv = t.wCustToCompFxRateDiv) THEN 1
								ELSE 1 - Round(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END)
						  WHEN oc.wType IN ('COMP','MTHCOMM') THEN
								Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) 
						  WHEN oc.wType in ('CUST_CASH','CUST_TIPS') THEN
								(CASE WHEN wHaveCustToBPlaySiteExchangeDiff = 'N' Or (t.wCustFxRateDiv = t.wCustToBPlaySiteFxRateDiv) THEN 1
								ELSE CASE WHEN t.wCustFxRateDiv = t.wCustToBPlaySiteFxRateDiv then 0 else 1 / Round(1/t.wCustFxRateDiv - 1/t.wCustToBPlaySiteFxRateDiv,5) END END) 
						  END) as wCustFxRateDivRatio,
					---
					t.wSettleCurrCode as wSettleCurrCode,
					
					--- Jacky EDIT Rate for ""display ONLY"" 20141010 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN
							CASE WHEN t.wCustFxRate != 1 THEN t.wCustFxRate ELSE t.wCustFxRateDiv END
						  WHEN oc.wType In ('CUST_CASH','CUST_TIPS') THEN
							CASE WHEN t.wCustFxRate != 1 THEN t.wFxRate - t.wCustFxRate ELSE 
							CASE WHEN t.wCustFxRateDiv = t.wCustToBPlaySiteFxRateDiv then 0 ELSE 1 / Round(1/t.wCustFxRateDiv - 1/t.wCustToBPlaySiteFxRateDiv,5) END
							--CASE WHEN t.wCustFxRateDiv = t.wCustToForeignSiteFxRateDiv then 0 ELSE Round(t.wCustFxRateDiv - t.wCustToForeignSiteFxRateDiv,5) END
							 END --Update By Jacky						
						  ELSE t.wFxRate END)
					 as wFxRate
					
					--t.wFxRate as wFxRate
				From TmpBPlayAgent oc
					Left Join TmpBPlay t on t.wBPlayTranRID = oc.wBPlayTranRID AND oc.wLinkType = t.wLinkType								

--Select * from #sBPlayCapitalCurrTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn;return;
			-------------------------------------------------------------------------------------------------------------------------
			--- Update Drink to Expense Tran
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_Drink = isnull((Select sum(wCapitalCurr_Drink) From #sBPlayCapitalCurrTran Where wType = 'CUST'),0)
					Where wType = 'CUST_EXP'
			---
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_Drink = isnull((Select sum(wCapitalCurr_Drink) From #sBPlayCapitalCurrTran Where wType = 'COMP'),0)
					Where wType = 'COMP_EXP'
			--------------------------------------------------------
			--- Update WinLoss of All Tran except Exp Tran
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) * (wRatio/100) + ((isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100))) 
													+ isnull(wCapitalCurr_CashOut,0) + isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType Not In ('CUST_EXP', 'COMP_EXP', 'CUST','COMP_ALL')

			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) * (wRatio/100) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100))) 
													((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) * (wRatio/100) )
													+ isnull(wCapitalCurr_CashOut,0) + isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType In ( 'CUST','COMP_ALL')


			---Special For Update WinLoss of Agent
			Update  scomp	
					Set wCapitalCurr_RealWinLoss = Round((
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													((scomp.wWinLoss * (1- (isnull(scomp.wDiscountRebateRate,0)/100)) + isnull(scomp.wCapitalCurr_Tips,0)) * (scomp.wRatio/100) - ((isnull(scomp.wRolling,0) * (isnull(scomp.wCommRate,0)/100)) * (scomp.wCommRatio/100))) 
													+ isnull(scomp.wCapitalCurr_CashOut,0) + isnull(scomp.wCapitalCurr_Exp,0)) * scomp.wSign, 0)
					from #sBPlayCapitalCurrTran scomp
					Left Join  #sBPlayCapitalCurrTran scust on scomp.wBPlayAgentCodeIn = scust.wAgentCodeIn and scust.wType = 'CUST'
					Where scomp.wType In ('Comp') and scomp.wBPlayAgentCodeIn = scust.wAgentCodeIn


			---- Update WinLoss of COMP, CUST, COMP_ALL Tran for TIPS
			--if (Select Count(*) from #sBPlayCapitalCurrTran where wBPlayAgentCodeIn='' And wParticipantName='賭場') = 1 
			--BEGIN
			--Update #sBPlayCapitalCurrTran	
			--		Set wCapitalCurr_RealWinLoss = Round(wCapitalCurr_RealWinLoss + wCapitalCurr_Tips, 0)
			--		Where wType In ('COMP_ALL') OR  (wType In ('COMP') AND wBPlayAgentCodeIn='' And wParticipantName='賭場')

			--Update #sBPlayCapitalCurrTran	
			--		Set wCapitalCurr_RealWinLoss = Round(wCapitalCurr_RealWinLoss - wCapitalCurr_Tips, 0)
			--		Where wType In ('CUST')
			--END
			------------------------------------------------------------------

			--- Update WinLoss of Expense Tran (Exp - Drink)
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													--(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100))) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100))) * (wRatio/100) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100)) * (wCommRatio/100)))
													+ isnull(wCapitalCurr_Drink,0) + isnull(wCapitalCurr_CashOut,0) + isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType In ('CUST_EXP', 'COMP_EXP')
			---
			Update #sBPlayCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = (CASE WHEN wCapitalCurr_RealWinLoss > 0 THEN 0 ELSE wCapitalCurr_RealWinLoss END)
					Where wType In ('CUST_EXP', 'COMP_EXP')

--Select * from #sBPlayCapitalCurrTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn return

			-------------------------------------------------------------------------------------------------------------------------
			-- Calculate WinLoss of CustCurr, SettleCurr
			;With TmpBPlayWinLoss as (
				Select wSeqNo, wBPlayTranRID, wRefNo, wType, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wDiscountRebateRate, wAirTicketRebate, 
						wRatio, wSign, 
						wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut, wCapitalCurr_Tips,
						wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_RealWinLoss, wCapitalCurr_AirTicketRebate,
						wCustCurrCode, wCustFxRate, wCustFxRateDiv,
						Round(wCapitalCurr_Comm * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_Comm,
						Round(wCapitalCurr_Drink * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_Drink,
						Round(wCapitalCurr_WinLossDiscountRebate * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_WinLossDiscountRebate,
						Round(wCapitalCurr_AirTicketRebate * 
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_AirTicketRebate,
						Round(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (wGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv)) *
									wCapitalFxRateDivRatio
									,0) as wCustCurr_RealWinLoss,
						---
						wSettleCurrCode,
						Round(wCapitalCurr_Comm *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_Comm,
						Round(wCapitalCurr_Drink *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_Drink,
						Round(wCapitalCurr_Exp *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_Exp,

						CASE WHEN wType IN ('CUST_CASH','CUST_TIPS') THEN 
						Round(wCapitalCurr_CashOut *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									--dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio / wCustFxRateDivRatio
									,0)
									ELSE
						Round(wCapitalCurr_CashOut *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) END as wSettleCurr_CashOut,

						Round(wCapitalCurr_WinLossDiscountRebate *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_WinLossDiscountRebate,
						Round(wCapitalCurr_AirTicketRebate *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) as wSettleCurr_AirTicketRebate,

						CASE WHEN wType IN ('CUST_CASH','CUST_TIPS') THEN 
						Round((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (wGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									--dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) *
									wCapitalFxRateDivRatio / wCustFxRateDivRatio
									,0)
						ELSE
						Round(((wCapitalCurr_RealWinLoss - (wCapitalCurr_RealWinLoss * (wGameSiteTax /100))) *
									dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
									dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) *
									wCapitalFxRateDivRatio * wCustFxRateDivRatio
									,0) END as wSettleCurr_RealWinLoss,
						wFxRate
				From #sBPlayCapitalCurrTran 
			)

			Insert into #sSettleTran (
					wSeqNo, wType, wBPlayTranRID, wRefNo, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss)
			Select wSeqNo, wType, wBPlayTranRID, wRefNo, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut, wCapitalCurr_Tips,
					wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_AirTicketRebate, wCapitalCurr_RealWinLoss,
					wCustCurrCode, wCustCurr_Comm, wCustCurr_Drink, wCustCurr_WinLossDiscountRebate, wCustCurr_AirTicketRebate, wCustCurr_RealWinLoss,
					wSettleCurrCode, wSettleCurr_Comm, wSettleCurr_Drink, wSettleCurr_Exp, wSettleCurr_CashOut, wSettleCurr_WinLossDiscountRebate, 
					wSettleCurr_AirTicketRebate, wSettleCurr_RealWinLoss
			from TmpBPlayWinLoss



			--- Round WinLose to Hundred Base
			Update s Set wSettleRealWinLoss_Fin = Round(wSettleRealWinLoss/100,0,0) * 100 From #sSettleTran s

			--- Add Customer Drink Tran to SettleTran if Drink >0 to balance the Expense
			Declare @sExpAmt numeric(18,4)
			SET @sExpAmt = isnull((Select sum(wSettleRealWinLoss_Fin) from #sSettleTran Where wType = 'CUST_EXP'), 0)
			IF (@sExpAmt <> 0) BEGIN
				Insert into #sSettleTran (
					wSeqNo, wType, wBPlayTranRID, wRefNo, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate, 
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLoss_Fin)
				Select 3 as wSeqNo, 'CUST_DRINK' as wType, null as wBPlayTranRID, '' as wRefNo, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,	
					null as wCommRate, null as wDrinkRate, null as wFxRate, null as wDiscountRebateRate, null as wAirTicketRebate, 100 as wRatio,
					max(wCapitalCurrCode) as wCapitalCurrCode, null as wCapitalCurr_Comm, isnull(sum(wCapitalDrink),0) as wCapitalCurr_Drink, null as wCapitalCurr_Exp, null as wCapitalCurr_CashOut, 
					null as wCapitalCurr_WinLossDiscountRebate, null as wCapitalCurr_AirTicketRebate, null as wCapitalCurr_RealWinLoss,
					max(wCustCurrCode) as wCustCurrCode, null as wCustCurr_Comm, null as wCustCurr_Drink, null as wCustCurr_WinLossDiscountRebate,
					null as wCustCurr_AirTicketRebate, null as wCustCurr_RealWinLoss,
					max(wSettleCurrCode) as wSettleCurrCode, null as wSettleCurr_Comm, null as wSettleCurr_Drink, null as wSettleCurr_Exp, null as wSettleCurr_CashOut,
					null as wSettleCurr_WinLossDiscountRebate, null as wSettleCurr_AirTicketRebate, 
					0 as wSettleCurr_RealWinLoss, 0 as wSettleCurr_RealWinLoss_Fin
					--(CASE WHEN Round(sum(wSettleDrink)/100,0,0) * 100 > @sExpAmt * -1 THEN @sExpAmt ELSE Round(sum(wSettleDrink)/100,0,0) * 100 END) as wSettleCurr_RealWinLoss,
					--(CASE WHEN Round(sum(wSettleDrink)/100,0,0) * 100 > @sExpAmt * -1 THEN @sExpAmt ELSE Round(sum(wSettleDrink)/100,0,0) * 100 END) as wSettleCurr_RealWinLoss_Fin
				From #sSettleTran Where wType='CUST' And wSettleDrink <>0
					Group by wAgentCodeIn
			END

			--- Add Company Drink Tran to SettleTran if Drink >0 to balance the Expense
			IF (@sExpAmt <> 0) BEGIN
				Insert into #sSettleTran (
					wSeqNo, wType, wBPlayTranRID, wRefNo, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLoss_Fin)
				Select 9 as wSeqNo, 'COMP_DRINK' as wType, null as wBPlayTranRID, '' as wRefNo, wAgentCodeIn, '' as wBPlayAgentCodeIn, '' as wParticipantName,	
					null as wCommRate, null as wDrinkRate, null as wFxRate, null as wDiscountRebateRate, null as wAirTicketRebate, 100 as wRatio,
					max(wCapitalCurrCode) as wCapitalCurrCode, null as wCapitalCurr_Comm, isnull(sum(wCapitalDrink),0) as wCapitalCurr_Drink, null as wCapitalCurr_Exp, null as wCapitalCurr_CashOut, 
					null as wCapitalCurr_WinLossDiscountRebate, null as wCapitalCurr_AirTicketRebate, null as wCapitalCurr_RealWinLoss,
					max(wCustCurrCode) as wCustCurrCode, null as wCustCurr_Comm, null as wCustCurr_Drink, null as wCustCurr_WinLossDiscountRebate,
					null as wCustCurr_AirTicketRebate, null as wCustCurr_RealWinLoss,
					max(wSettleCurrCode) as wSettleCurrCode, null as wSettleCurr_Comm, null as wSettleCurr_Drink, null as wSettleCurr_Exp, null as wSettleCurr_CashOut,
					null as wSettleCurr_WinLossDiscountRebate, null as wSettleCurr_AirTicketRebate, 
					0 as wSettleCurr_RealWinLoss, 0 as wSettleCurr_RealWinLoss_Fin
					--(CASE WHEN Round(sum(wSettleDrink)/100,0,0) * 100 > @sExpAmt * -1 THEN @sExpAmt ELSE Round(sum(wSettleDrink)/100,0,0) * 100 END) * -1 as wSettleCurr_RealWinLoss,
					--(CASE WHEN Round(sum(wSettleDrink)/100,0,0) * 100 > @sExpAmt * -1 THEN @sExpAmt ELSE Round(sum(wSettleDrink)/100,0,0) * 100 END) * -1 as wSettleCurr_RealWinLoss_Fin
				From #sSettleTran Where wType='COMP' And wSettleDrink <>0
					Group by wAgentCodeIn
			END
--Select * from #sSettleTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn;	
			--------------------------------------------------------------------------------------------------------------------------------
			--- Calculate the Commission Diff And RealWinLoss Diff
			Update s Set wSettleCommissionDiff = (Select abs(sum(wSettleRealWinLoss_Fin)) 
													From #sSettleTran t Where t.wType In ('CUST','COMP_ALL') And t.wBPlayTranRID=s.wBPlayTranRID),
						 wSettleDrinkDiff = (Select abs(sum(t.wSettleDrink * (CASE WHEN t.wType = 'CUST' THEN -1 ELSE 1 END))) 
												From #sSettleTran t Where wSettleDrink <>0  And t.wType In ('CUST','COMP_ALL') And t.wBPlayTranRID=s.wBPlayTranRID),
						 wSettleRealWinLossDiff = (Select sum(t.wSettleRealWinLoss_Fin * (CASE WHEN t.wType IN ('OVERSEA','COMP') THEN -1 ELSE 1 END)) 
													From #sSettleTran t Where t.wType In ('OVERSEA', 'COMP' ,'COMP_ALL') And t.wBPlayTranRID=s.wBPlayTranRID),
						 wSettleExchangeDiff = 0
			   From #sSettleTran s Where wType ='COMP' And wBPlayAgentCodeIn='' And wParticipantName= N'公司'

--Select * from #sSettleTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn;	return;

	   
			--- Calculate when Agent have Ratio then """charge""" him commission
			--Declare @sRatio numeric(18,4) = 1
			--Select @sRatio = wRatio From #sSettleTran where wType = 'COMP_ALL' 

			--Update s Set
			--wRatio = @sRatio - s2.wRatio,
			--wCapitalCommission = s.wCapitalCommission * (@sRatio-s2.wRatio)/@sRatio,
			--wCapitalRealWinLoss = s.wCapitalRealWinLoss - (s.wCapitalCommission * (s2.wRatio)/@sRatio),
			--wCustCommission = s.wCustCommission * (@sRatio-s2.wRatio)/@sRatio,
			--wCustRealWinLoss = s.wCustRealWinLoss - (s.wCustCommission * (s2.wRatio)/@sRatio),
			--wSettleCommission = s.wSettleCommission * (@sRatio-s2.wRatio)/@sRatio,
			--wSettleRealWinLoss = s.wSettleRealWinLoss - (s.wSettleCommission * (s2.wRatio)/@sRatio)
			--From #sSettleTran s
			--Left Join #sSettleTran s2 on s.wAgentCodeIn = s2.wBPlayAgentCodeIn 
			--where s.wType ='CUST'  and s2.wType = 'COMP'
			------------------------------------------------------------
					


--Select * from #sSettleTran Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn;return
			--------------------------------------------------------------------------------------------------------------------------------
			Declare @sRollTranDtlRID bigint, @sRollTranYearMth varchar(6)
			--- Find Last RollTranNo and Rolling YearMth
			;With cteRollTranMax as (
				Select rdb.wBPlayTranRefNo, max(rd.wYear+rd.wMonth+ Convert(varchar(30),rd.wRollDateTime,126)) as wMaxRollKey
					from eRollTranDtlBPlay rdb
					inner join eRollTranDtl rd on rd.RowID = rdb.wReferRID
					Where rdb.wBPlayTranRefNo=@pRefNo
				Group by rdb.wBPlayTranRefNo
			)
			,cteRollTranBPlay as (
				Select rdb.wBPlayTranRefNo, rdb.wBPlayTranDtlRID, rd.RowID as wRollTranDtlRID, rd.wRollDateTime, (rd.wYear+ rd.wMonth) as wYearMth 
					from eRollTranDtlBPlay rdb
					inner join cteRollTranMax rmax on rmax.wBPlayTranRefNo = rdb.wBPlayTranRefNo
					inner join eRollTranDtl rd on rd.RowID = rdb.wReferRID And (rd.wYear+rd.wMonth+ Convert(varchar(30),rd.wRollDateTime,126)) =  rmax.wMaxRollKey
			)
			Select @sRollTranDtlRID = rb.wRollTranDtlRID,
				   @sRollTranYearMth = rb.wYearMth
			From cteRollTranBPlay rb
				
			--- Insert Transaction
			BEGIN TRANSACTION

				--- Add Settle Record to Table eBPlayTranSettle				
				Insert into eBPlayTranSettle 
						(wRefNo, wBPlayTranRID, wCompNo, wCurDateTime, wDate, wShift, wTranDate, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, 
                         wCommRate, wDrinkRate, wFxRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, 
                         wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, 
                         wCustAirTicketRebate, wCustRealWinLoss, wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, 
                         wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLossDiff, wSettleCommissionDiff, wSettleDrinkDiff, wSettleExchangeDiff, wCommissionHKD, 
                         wDrinkHKD, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wDrinkDiffHKD, wExchangeDiffHKD, wSettleDateTime, wType, wRollTranDtlRID, wRollTranYearMth, wUpdBy, wUpdDt)
					Select @pRefNo, wBPlayTranRID, @pCompNo, @sSettleDateTime, @sSettleDate, @sSettleShift, wTranDate, wAgentCodeIn, wBPlayAgentCodeIn, wParticipantName, 
                         wCommRate, wDrinkRate, wFxRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, 
                         wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, 
                         wCustAirTicketRebate, wCustRealWinLoss, wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, 
                         wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLossDiff, wSettleCommissionDiff, wSettleDrinkDiff, wSettleExchangeDiff, 0 as wCommissionHKD, 
                         0 as wDrinkHKD, 0 as wRealWinLossHKD, 0 as wRealWinLossDiffHKD, 0 as wCommissionDiffHKD, 0 as wDrinkDiffHKD, 0 as wExchangeDiffHKD, 
						 @sSettleDateTime, wType, @sRollTranDtlRID, @sRollTranYearMth, @sUpdBy, @sCurrentDt
					From #sSettleTran
					Order by wSeqNo, wBPlayTranRID, wAgentCodeIn, wBPlayAgentCodeIn
								
				--- Update wEndDate of eOperateTran
				Update eBPlayTran Set wEndDate = Convert(Date, @sSettleDate), wStatus = '4'
					Where wRefNo = @pRefNo And (wStatus = '3' or wStatus = '4') 

				--- Update wStatusOperate, wStatusPlace of eOperateTranDtl to (11, 2)
				Update eBPlayTranDtl Set wStatusBPlay = '11', wStatusPlace = '2'
					Where wBPlayTranRID In (Select wBPlayTranRID From #sSettleTran Where wBPlayTranRID is not null) And wStatusBPlay = '10'					

				--/*
				--- 營運單 [use credit & 現金〕
				--- 營運單暫存 [負數, if customer need return but not know which 單,need to add 暫存 and account will settle at morning〕
				--- 凍結單 [hold 存卡]
				--Insert into #sSpecialIOUUpdate 
				--		(wBPlayTranRID, wRefNo, wSettleCurrCode, wCustRealWinLoss, wIOUAdjustAmt, wHoldAjustAmt, wMarkerDays)
				--	Select s.wBPlayTranRID, s.wRefNo, s.wSettleCurrCode,
				--		   wCustRealWinLoss = s.wSettleRealWinLoss_Fin,
				--		   wIOUAdjustAmt = s.wSettleRealWinLoss_Fin * -1,	-- if wIOUAdjustAmt less than zero, mean 客人未取 otherwise 客人借貸
				--		   wHoldAjustAmt = (CASE WHEN s.wSettleRealWinLoss_Fin > 0 THEN 0 ELSE s.wSettleRealWinLoss_Fin * -1 END), -- if wHoldAjustAmt =0, mean 客人win otherwise 客人lose
				--		   wMarkerDays = isnull(fd.wCreditDay,0)
				--		From #sSettleTran s 
				--			Left join (Select fd.wBPlayTranRID, max(wCreditDay) as wCreditDay from eBPlayTranDtl fd 
				--						Where wBPlayTranRID In (Select wBPlayTranRID From #sSettleTran Where wBPlayTranRID is not null)
				--						Group by fd.wBPlayTranRID) fd on fd.wBPlayTranRID = s.wBPlayTranRID
				--		Where s.wType = 'CUST'

--select * from #sSpecialIOUUpdate; return;

				
				-----------------------------------------------------
				--- 凍結存單 Pass to Exchange
				--Declare @sCapitalCount int = 0
				--SET @sCapitalCount = ISNULL((SELECT COUNT (*) FROM eCapitalTran WHERE wBPlayRefNo = @pRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O'),0)

				--IF (@sCapitalCount > 0 AND (SELECT TOP 1 wSettleRealWinLoss FROM #sSettleTran WHERE wType = 'CUST') < 0) BEGIN



				--	SET @sSettleRealWinLoss = (SELECT TOP 1 wSettleRealWinLoss FROM #sSettleTran WHERE wType = 'CUST')

				--	SELECT 
				--	@sPeriodCodeIn = isnull(sp.wPeriodCodeIn, '')
				--	, @sShiftDate=cs.wDate
				--	, @sShift = cs.wShift 
				--		From mSettlePeriod sp
				--	  inner Join eCompShift cs on cs.wCompNo=sp.wCompNo
				--	  Where cs.wCompno = (SELECT TOP 1 wCompNo FROM eCapitalTran WHERE wBPlayRefNo = @pRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O') and cs.wComplete=0 And cs.wDate between sp.wStartDate And sp.wEndDate  

				--	INSERT INTO eCapitalTran
				--	(wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo)
				--	SELECT
				--	wCompNo,wCageCodeIn
				--	,@sShiftDate as wDate
				--	,DATEADD(HOUR,8,GETUTCDATE()) as wCurDateTime
				--	,@sShift as wShift
				--	,DATEADD(HOUR,8,GETUTCDATE()) as wOrgDate
				--	,'CR'
				--	,wAgentCodeIn,wDepositor,wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,wType
				--	,'[系統修改' + CONVERT(VARCHAR(50), DATEADD(HOUR,8,GETUTCDATE()), 20) + ' 結算金額:' + 
				--				  (CASE WHEN @sSettleRealWinLoss <0 THEN '客下' ELSE '客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@sSettleRealWinLoss/10000)) AS VARCHAR(50)) + '萬]' as wRemark
				--	,wStatus
				--	,wLastSettleDate
				--	,wTotSetAmt
				--	,@sPeriodCodeIn as wPeriodCodeIn
				--	,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wMType,wBPlayRefNo
				--	FROM eCapitalTran WHERE wBPlayRefNo = @pRefNo AND wTranType = 'CS' AND wType = 'H' AND wStatus = 'O'



				--	UPDATE eCapitalTran SET 
				--	wTotSetAmt = wAmount
				--	,wTotSetAmtHKD = wAmountHKD
				--	,wStatus = 'C' 
				--	,wLastSettleDate = DATEADD(HOUR,8,GETUTCDATE())
				--	WHERE wBPlayRefNo = @pRefNo AND wStatus = 'O'

				--END
				
				-----------------------------------------------------
				--*/
				--- Write Log
				SET @sContentNew = 'pRefNo:' + fns.ToString(@pRefNo) + ','  + 
								   'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
								   'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
								   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  +								    
								   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								   'sShift:' + fns.ToString(@sSettleShift)  + ',' 
								   --'sCustRealWinLossHKD:' + fns.ToString(@sCustRealWinLossHKD)  + ','  + 
								   --'sCompRealWinLossHKD:' + fns.ToString(@sCompRealWinLossHKD)  + ','  + 
								   --'sCommissionDiffHKD:' + fns.ToString(@sCommissionDiffHKD)  + ','  + 
								   --'sRealWinLossDiffHKD:' + fns.ToString(@sRealWinLossDiffHKD)  + ','  + 
								   --'sExchangeDiffHKD:' + fns.ToString(@sExchangeDiffHKD) + ','  + 
								   --'sIOUAdjustAmt:' + fns.ToString(@sIOUAdjustAmt) + ','  + 
								   --'sHoldAjustAmt:' + fns.ToString(@sHoldAjustAmt) 
				EXEC spa.writeTableLog 10, N'1000000001', N'', @sBPlayTranRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow			
			COMMIT
		END
		/************************************************/
		/* RESULT */
		-- Select * from #sSettleTran
		
		----------------------------------------------------
	

		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		
		if object_id('tempdb..#sSettleTran') is not null
		drop table #sSettleTran
		if object_id('tempdb..#sBPlayTranDtl') is not null
		drop table #sBPlayTranDtl
		if object_id('tempdb..#sSpecialIOUUpdate') is not null
		drop table #sSpecialIOUUpdate
		if object_id('tempdb..#sBPlayCapitalCurrTran') is not null
		drop table #sBPlayCapitalCurrTran


		--if exists(select 1 from #sSettleTran)
		--drop table #sSettleTran
		--if exists(select 1 from #sBPlayTranDtl)
		--drop table #sBPlayTranDtl
		--if exists(select 1 from #sSpecialIOUUpdate)
		--drop table #sSpecialIOUUpdate
		--if exists(select 1 from #sBPlayCapitalCurrTran)
		--drop table #sBPlayCapitalCurrTran

		RETURN 0      		
	END TRY

	BEGIN CATCH
		If @@trancount <> 0 rollback tran
			
		set @pRtnCode = -1
		set @pErrMessage = ERROR_MESSAGE();
	
		--- Write Error Log
		declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		set @vLogInfo = '<RefNo:' + fns.ToString(@pRefNo) + '>'  + 
						'<IsSettle:' + fns.ToString(@pIsSettle) +'>' +
						'<IsReGen:' + fns.ToString(@pIsReGen) +'>' +
						'<IsDelete:' + fns.ToString(@pIsDelete) +'>'
		
		exec spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @pRtnCode output--, @pErrMessage output
	
		RETURN -1
	END CATCH

	




END




GO
