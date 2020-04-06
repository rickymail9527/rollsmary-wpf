SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[eForeignSettleProcess]
	/*
		客人上/下數= (((上下數 * (100-回贈))+ (轉碼*佣金率1.8/100)) * 成數)+ 現金 +消費 (if calculate WinLoss, expense is zero)
		客人現金差額= 現金 * ExchangeRate Diff
		公司上/下數= (((上下數 * (100-回贈))+ (轉碼*佣金率2.4/100)) * 成數)+ 現金 +消費 (if calculate WinLoss, expense is zero)		
		消費= 消費 * ExchangeRate
		** 如有匯率 或政府稅
			真正上/下數 =  (上/下數 – (上/下數 * (政府稅率/100))) * 匯率
		** 可用坡幣玩, 客收用人民幣結算, 食貨公司用港幣結算
		---------------------------------------------------------
		/*
			select * from eForeignTran where wForeignTourNo In ('FR000023')
			select * from eForeignTranAgent Where wForeignTranRID In (select rowid from eForeignTran where wForeignTourNo In ('FR000023'))
			select * from eForeignTrandtl Where wForeignTranRID In (select rowid from eForeignTran where wForeignTourNo In ('FR000023'))
			select * from eForeignTranDtlInOut Where wForeignTranDtlRID In 
				(select RowID from eForeignTrandtl Where wForeignTranRID In (select rowid from eForeignTran where wForeignTourNo In ('FR000023')))
			select * from eForeignTranSettle Where wForeignTourNo In ('FR000023')
		*/
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		--exec spa.eForeignSettleProcess 10, 'FR000007#', null, 'Y', 'N', 'Y', 0, @sRtnCode output , @sErrMessage output	-- Is Delete
		exec spa.eForeignSettleProcess 10, 'FR000007#', null, 'Y', 'N', 'N', 0, @sRtnCode output , @sErrMessage output		-- Is Re-Gen
		Select @sRtnCode, @sErrMessage
	*/
	@pCompNo int,
	@pForeignTourNo nvarchar(20),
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
		wType varchar(10),		--- CUST 客, CUST_CASH, CUST_DRINK, CUST_EXP, COMP_ALL 公司大數, COMP 公司/代理, COMP_DRINK, COMP_EXP	, OVERSEA	
		wForeignTourNo varchar(20),
		wForeignTranRID bigint,
		wRefNo varchar(20),
		wTranDate datetime2(7),
		wAgentCodeIn varchar(14),
		wForeignAgentCodeIn varchar(14),
		wParticipantName nvarchar(40),
		wCommRate numeric(18,4) default 0,
		wDrinkRate numeric(18,4) default 0,
		wFxRate numeric(12,6) default 0,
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
	Create table #sForeignTranDtl
    (
		wForeignTourNo varchar(20),
		wForeignTranRID bigint,
		wRefNo varchar(15),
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
		wStatusPlace varchar(5),
		wStatusForeign varchar(5), 
		wRatio numeric(18,4) default 0
	);
	Create table #sSpecialIOUUpdate
    (
		wForeignTourNo varchar(20),
		wForeignTranRID bigint,
		wRefNo varchar(15),
		wSettleCurrCode varchar(3), 	
		wCustRealWinLoss numeric(18,4) default 0,
		wIOUAdjustAmt numeric(18,4) default 0,
		wHoldAjustAmt numeric(18,4) default 0,
		wMarkerDays numeric(18,4) default 0
	)
	Create table #sForeignCapitalCurrTran
    (
		wSeqNo int,
		wForeignTourNo varchar(20),
		wForeignTranRID bigint,
		wRefNo varchar(15),
		wTranDate datetime2(7),
		wType varchar(10),
		wAgentCodeIn varchar(14),
		wForeignAgentCodeIn varchar(14),
		wParticipantName nvarchar(40),
		wGameSiteTax numeric(18,4) default 0, 
		wCommRate numeric(18,4) default 0,
		wDrinkRate numeric(18,4) default 0,
		wDiscountRebateRate numeric(18,4) default 0,
		wAirTicketRebate numeric(18,4) default 0,
		wRatio numeric(18,4) default 0,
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
	IF (Select count(*) From eForeignTranSettle Where wForeignTourNo = @pForeignTourNo) > 0 And (@pIsReGen = 'N' And @pIsDelete = 'N') BEGIN		
		set @pRtnCode = 0
		set @pErrMessage = 'OK'		
		RETURN;		
	END	
	----------------------------------------------------------------------------------------
	Declare @sMutiplyPercentage numeric(18,4), @sForeignTourRID bigint
	Declare @sDefaultMainCompNo int, @sCurrentDt datetime2
	Declare @sSettleDate datetime, @sSettleShift varchar(1), @sUpdBy bigint,	@sSettleDateTime datetime2
	Declare @sProc nvarchar(50) = 'eForeignSettleProcess'
	Set @sMutiplyPercentage = 100 --??
	SET @sCurrentDt = GETDATE();
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	
	-- Get Current Date And Shift
	SELECT @sSettleDate = cs.wDate, @sSettleShift = cs.wShift From eCompShift cs Where cs.wCompNo = @pCompNo And wcomplete =0
	SET @sSettleDateTime = @sCurrentDt;
	SET @sUpdBy = @pUpdBy;
	SELECT @sForeignTourRID = RowID From mForeignTour Where wForeignTourNo = @pForeignTourNo

	-- If settle existed, it is re-generate, and get the old settledatetime, updby, date, shift
	IF (Select count(*) From eForeignTranSettle Where wForeignTourNo = @pForeignTourNo) > 0 BEGIN
		Select @sSettleDateTime = wSettleDateTime, @sSettleDate = wDate, @sSettleShift = wShift, @sUpdBy = wUpdBy
			From eForeignTranSettle Where wForeignTourNo = @pForeignTourNo And wType = 'COMP_ALL'
	END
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
		IF (@pIsDelete = 'Y') BEGIN
			BEGIN TRANSACTION
				Delete From eForeignTranSettle Where wForeignTourNo = @pForeignTourNo
				--- Update wStatusForeign, wStatusPlace of eForeignTranDtl to (10, 2)
				Update eForeignTranDtl Set wStatusForeign = '10', wStatusPlace = '2'
					Where wForeignTranRID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo) 
						  And wStatusForeign = '11'
				--- Update wEndDate of eForeignTran
				Update eForeignTran Set wEndDate = null
					Where RowID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo And wStatus= 4) 
				---
				;WITH cteForeignTranSeqNo AS (
					SELECT
    					wForeignTranRID,
						wLastSeqNo = COUNT(wSeqNo)
					FROM
    					eForeignTranDtl
	    			WHERE
    					wStatusForeign != '9' AND wForeignTranRID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo And wStatus= 4) 
					GROUP BY
    					wForeignTranRID
				),
				cteUpdateHeader AS (
					SELECT
						otd.wForeignTranRID, ls.wLastSeqNo,						
						wLastStatusForeign = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusForeign ELSE '' END),
						wLastStatusPlace = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusPlace ELSE '' END)
					FROM
						eForeignTranDtl otd
					LEFT JOIN
            			cteForeignTranSeqNo ls ON otd.wForeignTranRID = ls.wForeignTranRID
					WHERE
						otd.wForeignTranRID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo And wStatus= 4) 
					AND
						otd.wStatusForeign NOT IN ('9')
					GROUP BY
						otd.wForeignTranRID, ls.wLastSeqNo
				)
				UPDATE
					ot
				SET
					wStatus = CASE 
								WHEN wLastStatusForeign = '1' OR (wLastStatusForeign ='6' AND wLastStatusPlace='2') OR wLastStatusForeign = '9' THEN '1' 
								WHEN wLastStatusForeign BETWEEN 2 AND 5 OR (wLastStatusForeign ='6' AND wLastStatusPlace='1') THEN '2'
								WHEN wLastStatusForeign = '10' THEN '3'
								WHEN wLastStatusForeign = '11' THEN '4' 
								ELSE '1' END
				FROM
					eForeignTran ot
				LEFT JOIN
					cteUpdateHeader otd ON ot.RowID = otd.wForeignTranRID
				-----
				SET @sContentNew = 'pForeignTourNo:' + fns.ToString(@pForeignTourNo) + ',' + 
								   'pIsSettle:' + fns.ToString(@pIsSettle)  + ','  + 
								   'pIsReGen:' + fns.ToString(@pIsReGen)  + ','  + 
								   'pIsDelete:' + fns.ToString(@pIsDelete)  + ','  + 
								   'pSettleDate:' + fns.ToString(@pSettleDate)  + ','  + 
								   'sDate:' + fns.ToString(@sSettleDate)  + ','  + 
								   'sShift:' + fns.ToString(@sSettleShift)
        		EXEC spa.writeTableLog 10, N'1000000001', N'', @sForeignTourRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow
			COMMIT
		END

---------------------------------------Start-----------------------------------------------------
		ELSE BEGIN
			--- Get Default Company commission Rate
				--Select @sCompCommRate = isnull(wValue, 2.4) from mSysTable Where wItemCode='FOREIGN_COMPCOMMRATE'	
						
--- Get Customer Commission Rate, Capital CurrCode, Cust CurrCode and FxRate-------------------------------------------------------------
			Insert into #sForeignTranDtl (wForeignTourNo, wForeignTranRID, wRefNo, wTranDate, wAgentCodeIn, wCustomerRID, wCustExtID, wGameSiteTax, 
									   wCustCommRate, wCustDrinkRate, wCustDiscountRebateRate, wCustAirTicketRebate,
									   wCompCommRate, wCompDrinkRate, wCompDiscountRebateRate,
									   wCapitalCurrCode, wCapitalFxRate, wCustCurrCode, wCustFxRate, wStatusPlace, wStatusForeign, wRatio)
			Select @pForeignTourNo, fd.wForeignTranRID, f.wRefNo, fd.wDate, fd.wAgentCodeIn, f.wCustomerRID, f.wCustExtID, isnull(fd.wGameSiteTax,0) as wGameSiteTax,
				   isnull(fd.wCommRate, 0) as wCustCommRate, isnull(fd.wDrinkRate, 0) as wCustDrinkRate, isnull(fd.wDiscountRebateRate, 0) as wCustDiscountRebateRate, isnull(fd.wAirTicketRebate, 0) as wCustAirTicketRebate, 
				   isnull(f.wCompCommRate, 0) as wCompCommRate, isnull(f.wCompDrinkRate, 0) as wCompDrinkRate, isnull(f.wCompDiscountRebateRate, 0) as wCompDiscountRebateRate, 
				   isnull(fd.wCapitalCurrCode, 'HKD') as wCapitalCurrCode,  isnull(fd.wCapitalFxRate,1) as wCapitalFxRate, 
				   isnull(fd.wCustCurrCode, 'HKD') as wCustCurrCode, isnull(fd.wCustFxRate, 1) as wCustFxRate,
				   fd.wStatusPlace, fd.wStatusForeign,
				   (Select isnull(sum(fa.wRatio),0) From eForeignTranAgent fa Where fa.wForeignTranRID = fd.wForeignTranRID) as wRatio
				From eForeignTranDtl fd inner Join eForeignTran f on f.RowID = fd.wForeignTranRID
				Where fd.wForeignTranRID In (Select RowID From eForeignTran Where wForeignTourNo= @pForeignTourNo) 
					  And fd.wStatusForeign In ('10','11') And fd.wStatusPlace = '2' And fd.wSeqNo = 1		 -- need to check status in 10 & 11, something wcf already update to 11
				Order by wSeqNo

--select t.wForeignTourNo, t.wRefNo, td.* from #sForeignTranDtl td inner join eForeignTran t on t.RowID = td.wForeignTranRID;--return;
							
			--- Checking
			IF (Select count(*) From #sForeignTranDtl Where wCapitalCurrCode is null Or wCustCurrCode is null) > 0 BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Currency Info Not Find'
				raiserror (@pErrMessage, 11, 1)
			END
			
			--Seems useless - Jacky 2014-10-10
			IF (@sMutiplyPercentage = 0) BEGIN 
				set @pRtnCode = 1
				set @pErrMessage = 'Mulitiple Percentage must be greater than zero'
				raiserror (@pErrMessage, 11, 1)
			END
						
			--- Calculate the Real WinLose
			;With TmpForeign as (
				Select '' as wLinkType, t.wForeignTourNo, t.wGameSiteTax, fd.wForeignTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, 
						sum(isnull(fd.wRolling,0)) as wRolling, sum(isnull(fd.wWinLoss,0)) as wWinLoss, 0 as wExpense,
						(Select isnull(sum(fe.wAmount),0) * -1 From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('CASH') And fd1.wForeignTranRID = fd.wForeignTranRID) as wCashOut,
							(Select isnull(sum(fe.wAmount),0) From eForeignTranDtlInOut fe
								inner join eForeignTranDtl fd1 on fd1.RowID=fe.wForeignTranDtlRID 
							Where fe.wInOutType in ('TIPS') And fd1.wForeignTranRID = fd.wForeignTranRID) as wTips,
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
						-- CapitalToForeignSite, CustToForeignSite
						fd.wCapitalFxRate as wCapitalToForeignSiteFxRate, 
						fd.wCapitalFxRateDiv as wCapitalToForeignSiteFxRateDiv,
						fd.wCustFxRate as wCustToForeignSiteFxRate, 
						fd.wCustFxRateDiv as wCustToForeignSiteFxRateDiv,
						-- check CustToForeignSite have exchange diff or not (Cash與海外賭場差額, eg. 太陽城對客 is 8, but 賭場當日對客　is 7.2, then 要補回差額 0.8 比客)			
						'N' as wHaveCapitalToForeignSiteExchangeDiff, 'N' as wHaveCustToForeignSiteExchangeDiff,
						max(dbo.fnCalcFxRate(fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustFxRate, fd.wCustFxRateDiv)) as wFxRate
					From eForeignTranDtl fd
						 inner join #sForeignTranDtl t on t.wForeignTranRID = fd.wForeignTranRID
					Group by t.wForeignTourNo, t.wGameSiteTax, fd.wForeignTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, t.wCustAirTicketRebate, 
						fd.wCapitalCurrCode, fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustCurrCode, fd.wCustFxRate, fd.wCustFxRateDiv, fd.wSettleCurrCode,
						isnull(fd.wCapitalToCompFxRate, fd.wCapitalFxRate), isnull(fd.wCapitalToCompFxRateDiv, fd.wCapitalFxRateDiv),
						isnull(fd.wCustToCompFxRate, fd.wCustFxRate),	isnull(fd.wCustToCompFxRateDiv, fd.wCustFxRateDiv)
				union all
---------------------------------Plus EXP , TIPS , CASH (SPECIAL when have DIFF)-------------------------------
				Select (fe.wInOutType) as wLinkType,  t.wForeignTourNo, t.wGameSiteTax, fd.wForeignTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn,
						(CASE WHEN fe.wInOutType = 'EXP' THEN null ELSE t.wCustomerRID END) as wCustomerRID,
						(CASE WHEN fe.wInOutType = 'EXP' THEN '' ELSE t.wCustExtID END) as wCustExtID, 
						0 as wRolling, 0 as wWinLoss, 
						sum(isnull((CASE WHEN fe.wInOutType = 'EXP' THEN fe.wAmount ELSE 0 END),0)) * -1 as wExpense,
						sum(isnull((CASE WHEN fe.wInOutType in ('CASH') THEN fe.wAmount ELSE 0 END),0)) as wCashOut,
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
						-- CapitalToForeignSite, CustToForeignSite
						1 as wCapitalToForeignSiteFxRate, 
						1 as wCapitalToForeignSiteFxRateDiv,
						isnull(fe.wCustToForeignSiteFxRate, fe.wCustFxRate) as wCustToForeignSiteFxRate, 
						isnull(fe.wCustToForeignSiteFxRateDiv, fe.wCustFxRateDiv) as wCustToForeignSiteFxRateDiv,
						-- check CustToForeignSite have exchange diff or not (Cash與海外賭場差額, eg. 太陽城對客 is 8, but 賭場當日對客　is 7.2, then 要補回差額 0.8 比客)			
						'N' as wHaveCapitalToForeignSiteExchangeDiff,
						(CASE WHEN fe.wCustFxRate <> isnull(fe.wCustToForeignSiteFxRate, fe.wCustFxRate) Or
								   fe.wCustFxRateDiv <> isnull(fe.wCustToForeignSiteFxRateDiv, fe.wCustFxRateDiv) THEN 'Y' ELSE 'N' END)
							as wHaveCustToForeignSiteExchangeDiff,
						--max(dbo.fnCalcFxRate(fd.wCapitalFxRate, fd.wCapitalFxRateDiv, fd.wCustFxRate, fd.wCustFxRateDiv)) as wFxRate
						max(dbo.fnCalcFxRate(1, 1, fe.wCustToForeignSiteFxRate, fe.wCustToForeignSiteFxRateDiv)) as wFxRate
					From eForeignTranDtlInOut fe
						inner join eForeignTranDtl fd on fd.RowID=fe.wForeignTranDtlRID 
						inner join #sForeignTranDtl t on t.wForeignTranRID = fd. wForeignTranRID

------------------------------------Check Diff when CASH-----------------------------
					Where (fe.wInOutType in ('EXP' ,'TIPS') Or 
								(fe.wInOutType not in ('EXP','TIPS' ) And fe.wCustFxRate <> isnull(fe.wCustToForeignSiteFxRate, fe.wCustFxRate) Or
								 fe.wCustFxRateDiv <> isnull(fe.wCustToForeignSiteFxRateDiv, fe.wCustFxRateDiv)))
					Group by t.wForeignTourNo, t.wGameSiteTax, fd.wForeignTranRID, t.wRefNo, t.wTranDate, t.wAgentCodeIn, t.wCustomerRID, t.wCustExtID, fe.wInOutType, 
						fd.wCapitalCurrCode, fd.wCustCurrCode, fd.wSettleCurrCode,
						fe.wCustFxRate, fe.wCustFxRateDiv, isnull(fe.wCustToCompFxRate, fe.wCustFxRate), isnull(fe.wCustToCompFxRateDiv, fe.wCustFxRateDiv),
						isnull(fe.wCustToForeignSiteFxRate, fe.wCustFxRate), isnull(fe.wCustToForeignSiteFxRateDiv, fe.wCustFxRateDiv)
			)

 --Select * from TmpForeign;return;	  

			,TmpForeignAgent as (		
				Select 1 as wSeqNo, wForeignTourNo, wForeignTranRID, '' as wLinkType, 'CUST' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCustCommRate as wCommRate, wCustDrinkRate as wDrinkRate, wCustDiscountRebateRate as wDiscountRebateRate, wCustAirTicketRebate as wAirTicketRebate,
						wRatio, 1 as wSign
					From #sForeignTranDtl
				Union All
				Select 2 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_CASH' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio, 1 as wSign
					From TmpForeign Where wLinkType = 'CASH'
				Union ALL
				Select 2 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_TIPS' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100 as wRatio, 1 as wSign
					From TmpForeign Where wLinkType = 'TIPS'
				Union All
				Select 4 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'CUST_EXP' as wType, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100, 1 as wSign
					From TmpForeign Where wLinkType In ('EXP')
				Union All
				Select 5 as wSeqNo, wForeignTourNo, wForeignTranRID, '' as wLinkType, 'COMP_ALL' as wType, '' as wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						wCompCommRate as wCommRate, wCompDrinkRate as wDrinkRate, wCompDiscountRebateRate as wDiscountRebateRate, wCustAirTicketRebate as wAirTicketRebate, 
						wRatio as wRatio, -1 as wSign
					From #sForeignTranDtl
				Union All
				Select 6 as wSeqNo, fd.wForeignTourNo, fd.wForeignTranRID, (CASE WHEN wLinkType In ('EXP','CASH','TIPS') THEN 'CUST_'+wLinkType ELSE '' END) as wLinkType, 
						'OVERSEA' as wType, '' as wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						fd.wCompCommRate as wCommRate, fd.wCompDrinkRate as wDrinkRate, fd.wCompDiscountRebateRate as wDiscountRebateRate, fd.wCustAirTicketRebate as wAirTicketRebate, 
						fd.wRatio as wRatio, -1 as wSign
					From TmpForeign t 
						inner join #sForeignTranDtl fd on fd.wForeignTranRID = t.wForeignTranRID
					Where (t.wHaveCapitalToCompExchangeDiff = 'Y' Or t.wHaveCustToCompExchangeDiff = 'Y')
				Union All
				Select 7 as wSeqNo, fd.wForeignTourNo, fd.wForeignTranRID, '' as wLinkType, 'COMP', '' as wAgentCodeIn, fa.wAgentCodeIn as wForeignAgentCodeIn, fa.wParticipantName as wParticipantName,
						fd.wCompCommRate as wCommRate, fd.wCompDrinkRate as wDrinkRate, fd.wCompDiscountRebateRate as wDiscountRebateRate, fd.wCustAirTicketRebate as wAirTicketRebate, 
						fa.wRatio as wRatio, -1 as wSign
					From #sForeignTranDtl fd
					Left Join eForeignTranAgent fa on fa.wForeignTranRID = fd.wForeignTranRID
					Left Join mAgent a on a.RowID = fa.wAgentCodeIn
				Union All
				Select 10 as wSeqNo, wForeignTourNo, wForeignTranRID, wLinkType, 'COMP_EXP' as wType, '' as wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,
						null as wCommRate, null as wDrinkRate, null as wDiscountRebateRate, null as wAirTicketRebate,
						100, -1 as wSign
					From TmpForeign Where wLinkType In ('EXP')			
			)

--Select * from TmpForeignAgent; return;

			Insert into #sForeignCapitalCurrTran
				(wSeqNo, wForeignTourNo, wForeignTranRID, wRefNo, wTranDate, wType, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wGameSiteTax, 
						 wCommRate, wDrinkRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wSign, wRolling, wWinLoss, 
						 wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalFxRateDivRatio,
						 wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut, wCapitalCurr_Tips, wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_WinLossAfterDiscount,
						 wCapitalCurr_RealWinLoss, wCapitalCurr_AirTicketRebate, 
						 wCustCurrCode, wCustFxRate, wCustFxRateDiv, wCustFxRateDivRatio, wSettleCurrCode, wFxRate)
				Select oc.wSeqNo, oc.wForeignTourNo, 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN null ELSE oc.wForeignTranRID END) as wForeignTranRID, 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN '' ELSE t.wRefNo END) as wRefNo,
					t.wTranDate, oc.wType, oc.wAgentCodeIn, oc.wForeignAgentCodeIn, oc.wParticipantName, t.wGameSiteTax, 
					oc.wCommRate, oc.wDrinkRate, oc.wDiscountRebateRate, oc.wAirTicketRebate, oc.wRatio, oc.wSign,
					t.wRolling, wWinLoss, 
					---------------------------------------
					wCapitalCurrCode as wCapitalCurrCode,					
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','CUST_CASH','CUST_TIPS','COMP_EXP') THEN 
								t.wCapitalFxRate 
						  WHEN oc.wType='OVERSEA' THEN 
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' Or (t.wCapitalFxRate = t.wCapitalToCompFxRate) THEN t.wCapitalToCompFxRate
								ELSE (t.wCapitalFxRate - t.wCapitalToCompFxRate) END) 
						  WHEN oc.wType='COMP' THEN
								t.wCapitalToCompFxRate 
						  END) as wCapitalFxRate,			
					---
					t.wCapitalFxRateDiv,
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','CUST_CASH','CUST_TIPS','COMP_EXP') THEN 1
						  WHEN oc.wType='OVERSEA' THEN
								(CASE WHEN wHaveCapitalToCompExchangeDiff = 'N' Or (t.wCapitalFxRateDiv = t.wCapitalToCompFxRateDiv) THEN 1
								ELSE 1 - Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) END)
						  WHEN oc.wType='COMP' THEN
								Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) 
						  END) as wCapitalFxRateDivRatio,		   
					---
					Round((t.wRolling * (oc.wCommRate/100)) * (oc.wRatio/100),0) as wCapitalCurr_Comm,
					Round((t.wRolling * (oc.wDrinkRate/100)) * (oc.wRatio/100),0) as wCapitalCurr_Drink,
					isnull(t.wExpense,0) as wCapitalCurr_Exp,

					--- Jacky EDIT Cash out 20141010 

					-- by Ratio 
					--(CASE WHEN oc.wType In ('CUST','CUST_CASH','COMP_ALL') THEN 
					--			isnull(t.wCashOut,0)
					--	  WHEN oc.wType = 'COMP' THEN
					--			isnull(t.wCashOut,0) * (oc.wRatio/100)
					--			ELSE 0 END) as wCapitalCurr_CashOut,

					-- All Company
					(CASE WHEN oc.wType In ('CUST','CUST_CASH','COMP_ALL') OR (oc.wType = 'COMP' AND oc.wForeignAgentCodeIn='' AND oc.wParticipantName = N'海外賭場') THEN 
								isnull(t.wCashOut,0)
								ELSE 0 END) as wCapitalCurr_CashOut,
					(CASE WHEN oc.wType In ('CUST','CUST_TIPS','COMP_ALL','COMP') OR (oc.wType = 'COMP' AND oc.wForeignAgentCodeIn='' AND oc.wParticipantName = N'海外賭場') THEN 
								isnull(t.wTips,0)
								ELSE 0 END) as wCapitalCurr_Tips,
					--------------------------------------------------------------

					Round(t.wWinLoss * (isnull(oc.wDiscountRebateRate,0)/100),0) as wCapitalCurr_WinLossDiscountRebate,
					Round(t.wWinLoss * (1- (isnull(oc.wDiscountRebateRate,0)/100)),0) as wCapitalCurr_WinLossAfterDiscount,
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
						  WHEN oc.wType='COMP' THEN
								t.wCustToCompFxRate 
						  WHEN oc.wType In ('CUST_CASH','CUST_TIPS') THEN
								(CASE WHEN wHaveCustToForeignSiteExchangeDiff = 'N' Or (t.wCustFxRate = t.wCustToForeignSiteFxRate) THEN t.wCustToForeignSiteFxRate
								ELSE (t.wCustFxRate - t.wCustToForeignSiteFxRate) END) 
						  END) as wCustFxRate,
					---
					t.wCustFxRateDiv,
					(CASE WHEN oc.wType In ('CUST','COMP_ALL','CUST_EXP','COMP_EXP') THEN 1
						  WHEN oc.wType='OVERSEA' THEN
								(CASE WHEN wHaveCustToCompExchangeDiff = 'N' Or (t.wCustFxRateDiv = t.wCustToCompFxRateDiv) THEN 1
								ELSE 1 - Round(t.wCustToCompFxRateDiv/t.wCustFxRateDiv,5) END)
						  WHEN oc.wType='COMP' THEN
								Round(t.wCapitalToCompFxRateDiv/t.wCapitalFxRateDiv,5) 
						  WHEN oc.wType In ('CUST_CASH','CUST_TIPS') THEN
								(CASE WHEN wHaveCustToForeignSiteExchangeDiff = 'N' Or (t.wCustFxRateDiv = t.wCustToForeignSiteFxRateDiv) THEN 1
								ELSE CASE WHEN t.wCustFxRateDiv = t.wCustToForeignSiteFxRateDiv then 0 else 1 / Round(1/t.wCustFxRateDiv - 1/t.wCustToForeignSiteFxRateDiv,5) END END) 
						  END) as wCustFxRateDivRatio,
					---
					t.wSettleCurrCode as wSettleCurrCode,

					--- Jacky EDIT Rate for ""display ONLY"" 20141010 
					(CASE WHEN oc.wType In ('CUST_EXP','COMP_EXP') THEN
							CASE WHEN t.wCustFxRate != 1 THEN t.wCustFxRate ELSE t.wCustFxRateDiv END
						  WHEN oc.wType In ('CUST_CASH','CUST_TIPS') THEN
							0 -- update by Marco 2015/04/14
							--CASE WHEN t.wCustFxRate != 1 THEN t.wFxRate - t.wCustFxRate ELSE 
							--CASE WHEN t.wCustFxRateDiv = t.wCustToForeignSiteFxRateDiv then 0 ELSE 1 / Round(1/t.wCustFxRateDiv - 1/t.wCustToForeignSiteFxRateDiv,5) END
							-- END --Update By Jacky						
						  ELSE t.wFxRate END)
					 as wFxRate
					--t.wFxRate as wFxRate
					-------------------------------------------------
				From TmpForeignAgent oc
					Left Join TmpForeign t on t.wForeignTranRID = oc.wForeignTranRID AND oc.wLinkType = t.wLinkType								

--Select * from #sForeignCapitalCurrTran Order by wSeqNo, wForeignTranRID, wAgentCodeIn, wForeignAgentCodeIn;--return;
			-------------------------------------------------------------------------------------------------------------------------
			--- Update FxRate
			Update #sForeignCapitalCurrTran	
					Set wFxRate = wCustFxRate
					Where wType In ('CUST_CASH','CUST_TIPS')

			--- Update Drink to Expense Tran
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_Drink = isnull((Select sum(wCapitalCurr_Drink) From #sForeignCapitalCurrTran Where wType = 'CUST'),0)
					Where wType = 'CUST_EXP'
			---
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_Drink = isnull((Select sum(wCapitalCurr_Drink) From #sForeignCapitalCurrTran Where wType = 'COMP'),0)
					Where wType = 'COMP_EXP'
			--------------------------------------------------------
			--- Update WinLoss of All Tran except Exp Tran
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100)) + isnull(wCapitalCurr_Tips,0)) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													+ isnull(wCapitalCurr_CashOut,0) + isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType Not In ('CUST_EXP', 'COMP_EXP')

			--- Update WinLoss of COMP, CUST, COMP_ALL Tran for TIPS
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round(wCapitalCurr_RealWinLoss + wCapitalCurr_Tips, 0)
					Where wType In ('COMP_ALL') OR  (wType In ('COMP') AND wForeignAgentCodeIn='' And wParticipantName = N'海外賭場')

			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round(wCapitalCurr_RealWinLoss - wCapitalCurr_Tips, 0)
					Where wType In ('CUST')
			------------------------------------------------------------------

			--- Update WinLoss of Expense Tran (Exp - Drink)
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = Round((
													(((wWinLoss * (1- (isnull(wDiscountRebateRate,0)/100))) + (isnull(wRolling,0) * (isnull(wCommRate,0)/100))) * (wRatio/100)) 
													+ isnull(wCapitalCurr_Drink,0) + isnull(wCapitalCurr_CashOut,0) + isnull(wCapitalCurr_Exp,0)) * wSign, 0)
					Where wType In ('CUST_EXP', 'COMP_EXP')
			---
			Update #sForeignCapitalCurrTran	
					Set wCapitalCurr_RealWinLoss = (CASE WHEN wCapitalCurr_RealWinLoss > 0 THEN 0 ELSE wCapitalCurr_RealWinLoss END)
					Where wType In ('CUST_EXP', 'COMP_EXP')

--Select * from #sForeignCapitalCurrTran Order by wSeqNo, wForeignTranRID, wAgentCodeIn, wForeignAgentCodeIn;--return;

			-------------------------------------------------------------------------------------------------------------------------
			-- Calculate WinLoss of CustCurr, SettleCurr
			;With TmpForeignWinLoss as (
				Select wSeqNo, wForeignTourNo, wForeignTranRID, wRefNo, wType, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wDiscountRebateRate, wAirTicketRebate, 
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
				From #sForeignCapitalCurrTran 
			)
			Insert into #sSettleTran (
					wSeqNo, wType, wForeignTourNo, wForeignTranRID, wRefNo, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss)
			Select wSeqNo, wType, wForeignTourNo, wForeignTranRID, wRefNo, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCurr_Comm, wCapitalCurr_Drink, wCapitalCurr_Exp, wCapitalCurr_CashOut, wCapitalCurr_Tips, 
					wCapitalCurr_WinLossDiscountRebate, wCapitalCurr_AirTicketRebate, wCapitalCurr_RealWinLoss,
					wCustCurrCode, wCustCurr_Comm, wCustCurr_Drink, wCustCurr_WinLossDiscountRebate, wCustCurr_AirTicketRebate, wCustCurr_RealWinLoss,
					wSettleCurrCode, wSettleCurr_Comm, wSettleCurr_Drink, wSettleCurr_Exp, wSettleCurr_CashOut, wSettleCurr_WinLossDiscountRebate, 
					wSettleCurr_AirTicketRebate, wSettleCurr_RealWinLoss
			from TmpForeignWinLoss

			--- Round WinLose to Hundred Base
			Update s Set wSettleRealWinLoss_Fin = Round(wSettleRealWinLoss/100,0,0) * 100 From #sSettleTran s

			--- Add Customer Drink Tran to SettleTran if Drink >0 to balance the Expense
			Declare @sExpAmt numeric(18,4)
			SET @sExpAmt = isnull((Select sum(wSettleRealWinLoss_Fin) from #sSettleTran Where wType = 'CUST_EXP'), 0)
			IF (@sExpAmt <> 0) BEGIN
				Insert into #sSettleTran (
					wSeqNo, wType, wForeignTourNo, wForeignTranRID, wRefNo, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate, 
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLoss_Fin)
				Select 3 as wSeqNo, 'CUST_DRINK' as wType, wForeignTourNo, null as wForeignTranRID, '' as wRefNo, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,	
					null as wCommRate, null as wDrinkRate, null as wFxRate, null as wDiscountRebateRate, null as wAirTicketRebate, 100 as wRatio,
					max(wCapitalCurrCode) as wCapitalCurrCode, null as wCapitalCurr_Comm, isnull(sum(wCapitalDrink),0) as wCapitalCurr_Drink, null as wCapitalCurr_Exp, null as wCapitalCurr_CashOut, null as wCapitalCurr_Tips,
					null as wCapitalCurr_WinLossDiscountRebate, null as wCapitalCurr_AirTicketRebate, null as wCapitalCurr_RealWinLoss,
					max(wCustCurrCode) as wCustCurrCode, null as wCustCurr_Comm, null as wCustCurr_Drink, null as wCustCurr_WinLossDiscountRebate,
					null as wCustCurr_AirTicketRebate, null as wCustCurr_RealWinLoss,
					max(wSettleCurrCode) as wSettleCurrCode, null as wSettleCurr_Comm, null as wSettleCurr_Drink, null as wSettleCurr_Exp, null as wSettleCurr_CashOut, 
					null as wSettleCurr_WinLossDiscountRebate, null as wSettleCurr_AirTicketRebate, 
					0 as wSettleCurr_RealWinLoss, 0 as wSettleCurr_RealWinLoss_Fin
					--(CASE WHEN Round(sum(wSettleDrink)/100,0,0) * 100 > @sExpAmt * -1 THEN @sExpAmt ELSE Round(sum(wSettleDrink)/100,0,0) * 100 END) as wSettleCurr_RealWinLoss,
					--(CASE WHEN Round(sum(wSettleDrink)/100,0,0) * 100 > @sExpAmt * -1 THEN @sExpAmt ELSE Round(sum(wSettleDrink)/100,0,0) * 100 END) as wSettleCurr_RealWinLoss_Fin
				From #sSettleTran Where wType='CUST' And wSettleDrink <>0
					Group by wForeignTourNo, wAgentCodeIn
			END

			--- Add Company Drink Tran to SettleTran if Drink >0 to balance the Expense
			IF (@sExpAmt <> 0) BEGIN
				Insert into #sSettleTran (
					wSeqNo, wType, wForeignTourNo, wForeignTranRID, wRefNo, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, wCommRate, wDrinkRate, wFxRate,
					wDiscountRebateRate, wAirTicketRebate, wRatio,
					wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, 
					wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, wCustAirTicketRebate, wCustRealWinLoss,                     
					wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLoss_Fin)
				Select 9 as wSeqNo, 'COMP_DRINK' as wType, wForeignTourNo, null as wForeignTranRID, '' as wRefNo, wAgentCodeIn, '' as wForeignAgentCodeIn, '' as wParticipantName,	
					null as wCommRate, null as wDrinkRate, null as wFxRate, null as wDiscountRebateRate, null as wAirTicketRebate, 100 as wRatio,
					max(wCapitalCurrCode) as wCapitalCurrCode, null as wCapitalCurr_Comm, isnull(sum(wCapitalDrink),0) as wCapitalCurr_Drink, null as wCapitalCurr_Exp, null as wCapitalCurr_CashOut, null as wCapitalCurr_Tips,
					null as wCapitalCurr_WinLossDiscountRebate, null as wCapitalCurr_AirTicketRebate, null as wCapitalCurr_RealWinLoss,
					max(wCustCurrCode) as wCustCurrCode, null as wCustCurr_Comm, null as wCustCurr_Drink, null as wCustCurr_WinLossDiscountRebate,
					null as wCustCurr_AirTicketRebate, null as wCustCurr_RealWinLoss,
					max(wSettleCurrCode) as wSettleCurrCode, null as wSettleCurr_Comm, null as wSettleCurr_Drink, null as wSettleCurr_Exp, null as wSettleCurr_CashOut,
					null as wSettleCurr_WinLossDiscountRebate, null as wSettleCurr_AirTicketRebate, 
					0 as wSettleCurr_RealWinLoss, 0 as wSettleCurr_RealWinLoss_Fin
					--(CASE WHEN Round(sum(wSettleDrink)/100,0,0) * 100 > @sExpAmt * -1 THEN @sExpAmt ELSE Round(sum(wSettleDrink)/100,0,0) * 100 END) * -1 as wSettleCurr_RealWinLoss,
					--(CASE WHEN Round(sum(wSettleDrink)/100,0,0) * 100 > @sExpAmt * -1 THEN @sExpAmt ELSE Round(sum(wSettleDrink)/100,0,0) * 100 END) * -1 as wSettleCurr_RealWinLoss_Fin
				From #sSettleTran Where wType='COMP' And wSettleDrink <>0
					Group by wForeignTourNo, wAgentCodeIn
			END

			--------------------------------------------------------------------------------------------------------------------------------
			--- Calculate the Commission Diff And RealWinLoss Diff
			Update s Set 
						--wSettleCommissionDiff = (Select abs(sum(wSettleRealWinLoss_Fin)) 
						--							From #sSettleTran t Where t.wType In ('CUST','COMP_ALL') And t.wForeignTranRID=s.wForeignTranRID),
						wSettleCommissionDiff = (Select abs(sum(wSettleCommission * CASE WHEN t.wType = 'CUST' THEN -1 ELSE 1 END)) 
													From #sSettleTran t Where t.wType In ('CUST','COMP_ALL') And t.wForeignTranRID=s.wForeignTranRID),

						 wSettleDrinkDiff = (Select abs(sum(t.wSettleDrink * (CASE WHEN t.wType = 'CUST' THEN -1 ELSE 1 END))) 
												From #sSettleTran t Where wSettleDrink <>0  And t.wType In ('CUST','COMP_ALL') And t.wForeignTranRID=s.wForeignTranRID),
						 wSettleRealWinLossDiff = (Select sum(t.wSettleRealWinLoss_Fin * (CASE WHEN t.wType IN ('OVERSEA','COMP') THEN -1 ELSE 1 END)) 
													From #sSettleTran t Where t.wType In ('OVERSEA', 'COMP' ,'COMP_ALL') And t.wForeignTranRID=s.wForeignTranRID),
						 wSettleExchangeDiff = 0
			   From #sSettleTran s Where wType ='COMP' And wForeignAgentCodeIn='' And wParticipantName = N'公司'

--Select * from #sSettleTran Order by wForeignTranRID,wSeqNo,  wAgentCodeIn, wForeignAgentCodeIn;return
			--------------------------------------------------------------------------------------------------------------------------------						
			--- Insert Transaction
			BEGIN TRANSACTION					
				Delete From eForeignTranSettle Where wForeignTourNo = @pForeignTourNo

				--- Add Settle Record to Table eForeignTranSettle				
				Insert into eForeignTranSettle 
						(wForeignTourNo, wForeignTranRID, wCompNo, wCurDateTime, wDate, wShift, wTranDate, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, 
                         wCommRate, wDrinkRate, wFxRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, 
                         wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, 
                         wCustAirTicketRebate, wCustRealWinLoss, wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, 
                         wSettleAirTicketRebate, wSettleRealWinLoss, wSettleRealWinLossDiff, wSettleCommissionDiff, wSettleDrinkDiff, wSettleExchangeDiff, wCommissionHKD, 
                         wDrinkHKD, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wDrinkDiffHKD, wExchangeDiffHKD, wSettleDateTime, wType, wUpdBy, wUpdDt, wStatus)
					Select wForeignTourNo, wForeignTranRID, @pCompNo, @sSettleDateTime, @sSettleDate, @sSettleShift, wTranDate, wAgentCodeIn, wForeignAgentCodeIn, wParticipantName, 
                         wCommRate, wDrinkRate, wFxRate, wDiscountRebateRate, wAirTicketRebate, wRatio, wCapitalCurrCode, wCapitalCommission, wCapitalDrink, wCapitalExpense, 
                         wCapitalCashOut, wCapitalTips, wCapitalDiscountRebate, wCapitalAirTicketRebate, wCapitalRealWinLoss, wCustCurrCode, wCustCommission, wCustDrink, wCustDiscountRebate, 
                         wCustAirTicketRebate, wCustRealWinLoss, wSettleCurrCode, wSettleCommission, wSettleDrink, wSettleExpense, wSettleCashOut, wSettleDiscountRebate, 
                         wSettleAirTicketRebate, wSettleRealWinLoss_Fin, wSettleRealWinLossDiff, wSettleCommissionDiff, wSettleDrinkDiff, wSettleExchangeDiff, 0 as wCommissionHKD, 
                         0 as wDrinkHKD, 0 as wRealWinLossHKD, 0 as wRealWinLossDiffHKD, 0 as wCommissionDiffHKD, 0 as wDrinkDiffHKD, 0 as wExchangeDiffHKD, 
						 @sSettleDateTime, wType, @sUpdBy, @sCurrentDt, 'A'
					From #sSettleTran
					Order by wSeqNo, wForeignTranRID, wAgentCodeIn, wForeignAgentCodeIn					

				--- Update wEndDate of eForeignTran
				Update eForeignTran Set wEndDate = Convert(Date, @sSettleDate), wStatus = '4'
					Where wForeignTourNo = @pForeignTourNo And (wStatus = '3' or wStatus = '4')

				--- Update wStatusForeign, wStatusPlace of eForeignTranDtl to (11, 2)
				Update eForeignTranDtl Set wStatusForeign = '11', wStatusPlace = '2'
					Where wForeignTranRID In (Select wForeignTranRID From #sSettleTran Where wForeignTranRID is not null) And wStatusForeign = '10'


				--/*
				--- 營運單 [use credit & 現金〕
				--- 營運單暫存 [負數, if customer need return but not know which 單,need to add 暫存 and account will settle at morning〕
				--- 凍結單 [hold 存卡]
				Insert into #sSpecialIOUUpdate 
						(wForeignTourNo, wForeignTranRID, wRefNo, wSettleCurrCode, wCustRealWinLoss, wIOUAdjustAmt, wHoldAjustAmt, wMarkerDays)
					Select s.wForeignTourNo, s.wForeignTranRID, s.wRefNo, s.wSettleCurrCode,
						   wCustRealWinLoss = s.wSettleRealWinLoss_Fin,
						   wIOUAdjustAmt = s.wSettleRealWinLoss_Fin * -1,	-- if wIOUAdjustAmt less than zero, mean 客人未取 otherwise 客人借貸
						   wHoldAjustAmt = (CASE WHEN s.wSettleRealWinLoss_Fin > 0 THEN 0 ELSE s.wSettleRealWinLoss_Fin * -1 END), -- if wHoldAjustAmt =0, mean 客人win otherwise 客人lose
						   wMarkerDays = isnull(fd.wCreditDay,0)
						From #sSettleTran s 
							Left join (Select fd.wForeignTranRID, max(wCreditDay) as wCreditDay from eForeignTranDtl fd 
										Where wForeignTranRID In (Select wForeignTranRID From #sSettleTran Where wForeignTranRID is not null)
										Group by fd.wForeignTranRID) fd on fd.wForeignTranRID = s.wForeignTranRID
						Where s.wType = 'CUST'

--select * from #sSpecialIOUUpdate; return;
				-----------------------------------------------------
				--- Update 營運單
				Declare @sSpecialIOUCount int = 0
				--SET @sSpecialIOUCount = isnull((SELECT Count(*) FROM eSpecialIOUTran siou inner join #sSpecialIOUUpdate s on s.wRefNo = siou.wForeignRefNo
				--									Where RIGHT(wTranType, 1) = 'O' AND wTranType !='TSO'),0)
				IF (@sSpecialIOUCount >0) BEGIN
					--Select * from especialiouTran
					-----
					UPDATE siou 
					SET
						wCurrCode = wSettleCurrCode,
						wAmountForeign = wIOUAdjustAmt,
						wFxRate = isnull((CASE WHEN wSettleCurrCode != 'HKD' THEN 
										(Select wFxRate from dbo.fnGetCurrList(wSettleCurrCode, 'HKD', Convert(varchar(6), @sSettleDate, 112), '', '')) ELSE 1 END), 1),
						wSettleCurrCode = wSettleCurrCode,
						wAmount = wIOUAdjustAmt,
						wFxRateHKD = isnull((CASE WHEN wSettleCurrCode != 'HKD' THEN 
										(Select wFxRate from dbo.fnGetCurrList(wSettleCurrCode, 'HKD', Convert(varchar(6), @sSettleDate, 112), '', '')) ELSE 1 END), 1),
						wAmountHKD = isnull((CASE WHEN wSettleCurrCode != 'HKD' THEN 
										(Select wFxRate from dbo.fnGetCurrList(wSettleCurrCode, 'HKD', Convert(varchar(6), @sSettleDate, 112), '', '')) ELSE 1 END), 1)
										* wIOUAdjustAmt,						
						wRemark = (CASE WHEN isnull(wRemark,'') != '' THEN wRemark + CHAR(13) ELSE isnull(wRemark,'') END) + 
								  N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
								  (CASE WHEN wCustRealWinLoss <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),wCustRealWinLoss/10000)) AS VARCHAR(50)) + N'萬]',
						wCheckOutDateTime = @sSettleDate,
						wCreditDay = (CASE WHEN wIOUAdjustAmt < 0 THEN 0 ELSE wMarkerDays END),
						wPenaltyRate = (CASE WHEN wIOUAdjustAmt < 0 THEN 0 ELSE 1 END),
						wStatus = (CASE WHEN wIOUAdjustAmt = 0 THEN 'C' ELSE 'O' END),
						wTranType = (CASE WHEN wIOUAdjustAmt < 0 THEN 'CWO' ELSE (CASE WHEN wTranType In ('CWO') THEN 'IOU' ELSE wTranType END) END)
					From eSpecialIOUTran siou
						inner join #sSpecialIOUUpdate s on s.wRefNo = siou.wForeignRefNo
					WHERE
						RIGHT(siou.wTranType, 1) = 'O' AND siou.wTranType !='TSO' And siou.wType ='F' AND siou.wStatus = 'O'
				END
				
				-----------------------------------------------------
				--- 凍結存單
				Declare @sCapitalCount int = 0
				--SET @sCapitalCount = isnull((SELECT Count(*) FROM eCapitalTran ct inner join #sSpecialIOUUpdate s on s.wRefNo = ct.wForeignRefNo
				--									Where wTranType like '%S%'),0)
				IF (@sCapitalCount >0) BEGIN
					-- Select * from eCapitalTran
					UPDATE
						ct
					SET
						wCurrCode = wSettleCurrCode,
						wAmount = wHoldAjustAmt,
						wFxRate = isnull((CASE WHEN wSettleCurrCode != 'HKD' THEN 
										(Select wFxRate from fnGetCurrList(wSettleCurrCode, 'HKD', Convert(varchar(6), @sSettleDate, 112), '', '')) ELSE 1 END), 1),
						wAmountHKD = isnull((CASE WHEN wSettleCurrCode != 'HKD' THEN 
										(Select wFxRate from fnGetCurrList(wSettleCurrCode, 'HKD', Convert(varchar(6), @sSettleDate, 112), '', '')) ELSE 1 END), 1)
										* wHoldAjustAmt,
						wRemark = (CASE WHEN isnull(wRemark,'') != '' THEN wRemark + CHAR(13) ELSE isnull(wRemark,'') END) + 
								  N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
								  (CASE WHEN wCustRealWinLossHKD <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),wCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]',
						wStatus = (CASE WHEN wHoldAjustAmt = 0 THEN 'C' ELSE 'O' END)
					From eCapitalTran ct
						inner join #sSpecialIOUUpdate s on s.wRefNo = ct.wForeignRefNo
					WHERE
						wTranType like '%S%' And wStatus = 'O'
				END
							
				-----------------------------------------------------
				--*/
				--- Write Log
				SET @sContentNew = 'pForeignTourNo:' + fns.ToString(@pForeignTourNo) + ','  + 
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
				EXEC spa.writeTableLog 10, N'1000000001', N'', @sForeignTourRID, @sProc, NULL, @sContentNew, 'i', 0, @sNow			
			COMMIT
		END
		/************************************************/
		/* RESULT */
		-- Select * from #sSettleTran
		
		----------------------------------------------------
	
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		RETURN 0        		
	END TRY

	BEGIN CATCH
		If @@trancount <> 0 rollback tran
			
		set @pRtnCode = -1
		set @pErrMessage = ERROR_MESSAGE();
	
		--- Write Error Log
		declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		set @vLogInfo = '<ForeignTourNo:' + fns.ToString(@pForeignTourNo) + '>'  + 
						'<IsSettle:' + fns.ToString(@pIsSettle) +'>' +
						'<IsReGen:' + fns.ToString(@pIsReGen) +'>' +
						'<IsDelete:' + fns.ToString(@pIsDelete) +'>'
		
		exec spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @pRtnCode output--, @pErrMessage output
	
		RETURN -1
	END CATCH
END





GO
