SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[spqGetRptForeignWinLossCust]
(
	/*
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'S', 2, 0
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2015', 'Y', 'S', 0, 0
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'O', 0, 0
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 9
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'O', 1, 0
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'O', 1, 0			
		exec dbo.spqGetRptForeignWinLossCust '7000015206', '01/01/2013', '12/30/2013', 'Y','S', 0, 0
	*/
	@pAgentCodeIn varchar(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowCompWinLoss as	varchar(1),		-- Y/N
	@pShowType		AS		varchar(1),		-- O - 未結算, S - 已結算
	@pIntroduceMode AS		int,				-- 0 - All, 1 - Main Introduce, 2 - Other Introduce (no use now)
	@pForeignCompRID	AS		BIGINT,
	@pShowCustWinLoss as    varchar(1) = 'Y'			--Y/N
)
AS
BEGIN
	SET NOCOUNT ON		
	Create table #ForeignList
	(	
		wForeignTranRID			bigint,
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
		wExternalAgentCodeName  nvarchar(100),
		wCapitalCurrCode 		varchar(3),
		wFxRate					NUMERIC(12,6),
		wGameSite				varchar(30),
		wGameSiteName			nvarchar(30),
        wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,	
		wRatio					numeric(18, 4) default 0,
		wCustCommRate			numeric(18, 4) default 0,
		wExpense				numeric(18, 4) default 0,
		--wCashOut				numeric(18, 4) default 0,
		wForeignTourNo			varchar(20)
	);
    Create table #sWinLossList
    (
		--RowID					bigint,
		wRptType				char(1),
		wSort					smallint,
		wForeignTranRID			bigint,
		wType					varchar(30),
		wRefNo 					varchar(20),
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
		wForeignCompRID			bigint,
		wCompCName				nvarchar(30),
		wIntroducerCodeIn			VARCHAR(14),
		wIntroducerCode_Display		nvarchar(30),
		wIntroducerCName			nvarchar(30),
		wAgentCodeIn varchar(14),
		wAgentCode_Display		nvarchar(30),
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),
		wCapitalCurrCode 		varchar(3),
        wCapitalCurrCName		nvarchar(20),
		wFxRate					NUMERIC(12,6),
        wRatio					numeric(18, 4) default 0,
        wGameSite				varchar(30),
		wGameSiteName			nvarchar(30),
		wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wRealWinLossHKD			numeric(18, 4) default 0,
		wRealWinLossHKD_Comp	numeric(18, 4) default 0,
		wCommissionDiffHKD_Comp	numeric(18, 4) default 0,
		wExchangeDiffHKD_Comp	numeric(18, 4) default 0,
		wCommRate				numeric(18, 4) default 0,
		wRemark					nvarchar(200),
		wStatisticRemark		nvarchar(500), 
		wExpense				numeric(18, 4) default 0,
		wCashOut				numeric(18, 4) default 0,
		wTips					numeric(18, 4) default 0,			--水錢
		wDiscountRebateRate		numeric(18, 4) default 0,			--下數回贈%
		wDrinkRate				numeric(18, 4) default 0,			--積分%
		wCustDrink				numeric(18, 4) default 0,			--積分 	
		wSettleCashOut			numeric(18, 4) default 0,			--現金
		wSettleCurrCode 		varchar(3),						--貨幣
		wSettleFxRate			numeric(12,6) default 0,			--匯率
		wCapitalRealWinLoss		numeric(18, 4) default 0,			--原貨幣客人
		wCapitalRealWinLoss_Comp	numeric(18, 4) default 0,		--原貨幣公司
		wSettleRealWinLoss		numeric(18, 4) default 0,			--客人
		wSettleRealWinLoss_Comp	numeric(18, 4) default 0,			--公司
		wSettleCommission		numeric(18, 4) default 0,			--碼佣
		wSettleCurrCName		nvarchar(20)   						--貨幣名稱

    );
	/* FOR edmx */
	/*
	Declare @sAfterRtnList Table
		(
			wRptType				char(1),
			wSort					smallint,
			wForeignTranRID			bigint,
			wType					nvarchar(30),
			wRefNo varchar(15),
			wStartDate				datetime,
			wEndDate				datetime,
			wStartDateTime			datetime,
			wForeignCompRID			bigint,
			wCompCName				nvarchar(30),
			wIntroducerCodeIn			VARCHAR(18),
			wIntroducerCode_Display		nvarchar(30),
			wIntroducerCName			nvarchar(30),
			wAgentCodeIn varchar(14),
			wAgentCode_Display		nvarchar(30),
			wAgentCName				nvarchar(100),
			wCustCName				nvarchar(30),
			wCapitalCurrCode varchar(3),
			wCapitalCurrCName		nvarchar(20),
			wFxRate					NUMERIC(18, 4),
			wRatio					numeric(18, 4) default 0,
			wGameSite				varchar(30),
			wGameSiteName			nvarchar(30),
			wCapital				numeric(18, 4) default 0,
			wRolling				numeric(18, 4) default 0,
			wWinLoss				numeric(18, 4) default 0,
			wRealWinLossHKD			numeric(18, 4) default 0,
			wRealWinLossHKD_Comp	numeric(18, 4) default 0,
			wCommissionDiffHKD_Comp	numeric(18, 4) default 0,
			wExchangeDiffHKD_Comp	numeric(18, 4) default 0,
			wCommRate				numeric(18, 4) default 0,
			wRemark					nvarchar(200),
			wStatisticRemark		nvarchar(500),
			wExpense				numeric(18, 4) default 0,
			wCashOut				numeric(18, 4) default 0,
			wTips					numeric(18, 4) default 0,			--水錢
			wDiscountRebateRate		numeric(18, 4) default 0,			--下數回贈%
			wDrinkRate				numeric(18, 4) default 0,				--積分%
			wCustDrink				numeric(18, 4) default 0,				--積分 		
			wSettleCashOut			numeric(18, 4) default 0,				--現金
			wSettleCurrCode varchar(3),							--貨幣
			wSettleFxRate			numeric(18, 4) default 0,				--匯率
			wCapitalRealWinLoss		numeric(18, 4) default 0,			--原貨幣客人
			wCapitalRealWinLoss_Comp	numeric(18, 4) default 0,		--原貨幣公司
			wSettleRealWinLoss		numeric(18, 4) default 0,				--客人
			wSettleRealWinLoss_Comp	numeric(18, 4) default 0,				--公司
			wSettleCommission		numeric(18, 4) default 0,				--碼佣
			wSettleCurrCName		nvarchar(20) --貨幣名稱			
	);
	SELECT * from @sAfterRtnList;
	return
	*/
	----
	--Declare @sMainCompRID bigint
	--SET @sMainCompRID = isnull((Select RowID from mForeignComp Where wMain =1),-1)
	declare @sIsMainIntroduce varchar(1)
	SET @sIsMainIntroduce =  ''   -- (CASE WHEN @pIntroduceMode = 0 THEN '' WHEN @pIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = convert(date, @pTDate);
	--------------------------------------------------------------------------------
	/* 	ForeignTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		ForeignTranDtl wForeignStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */		
	;With cteForeign as (
		Select p.RowID as wForeignTranRID, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, '' as wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				pd.wGameSite, l.wTitle as wGameSiteName, pde.wCapital, 0 as wRatio, pd.wCommRate, pd.wExpense, pd.wCashOut 
			From eForeignTran p
				Left Join eForeignTranDtl pd on pd.wForeignTranRID= p.RowID And pd.wSeqNo = 1				-- first Tran
				Left Join eForeignTranDtl pde on pde.wForeignTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- first Tran
				LEFT JOIN (Select * from  mLookUp l WHERE l.wType = 'F_GAMESITE') l ON pd.wGameSite = CAST(l.wCode AS INT)
			Where (@pAgentCodeIn = '' OR @pAgentCodeIn = p.wAgentCodeIn)				
				And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
	)
	,cteForeign_TranNeed as (
		Select distinct c.wForeignTranRID 
			From cteForeign c
				Left Join vwForeignGameSite tc on tc.wGameSiteCode = c.wGameSite
			Where (@pForeignCompRID = 0 Or tc.RowID  = @pForeignCompRID)
				And (@sIsMainIntroduce='' Or (c.wIsMainIntroduce = @sIsMainIntroduce))
	)
	,cteForeign_MainComp as (
		Select o.* from cteForeign o
				Where o.wForeignTranRID In (Select wForeignTranRID From cteForeign_TranNeed)			
	)
	INSERT INTO #ForeignList
		SELECT t.wForeignTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
				t.wGameSite, t.wGameSiteName, max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), max(t.wRatio), max(t.wCommRate), SUM(td.wExpense), --td.wCashOut,
				null as wForeignTourNo				
			FROM cteForeign_MainComp t
				Left Join eForeignTranDtl td on td.wForeignTranRID  = t.wForeignTranRID
			Where 
				((@pShowType = 'O' And Not ((td.wStatusForeign  ='4' And td.wStatusPlace ='2') Or td.wStatusForeign ='9')) Or
				 (@pShowType = 'S' And td.wStatusForeign = '11'))  -- 已結算
			GROUP BY t.wForeignTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName --, td.wCashOut
 
	update t set wForeignTourNo =e.wForeignTourNo 
	from #ForeignList t 
	left join eForeignTran e on e.RowID =t.wForeignTranRID 

 --Select * from #ForeignList;return;
	--------------------------------------------------------------------------------------------------------  
	--- Customer Statistic Info	

	--;With cteForeignTran as (
	--	Select distinct ot.RowID as wForeignTranRID from eForeignTran ot
	--		Where (@sIsMainIntroduce='' ) And ot.wStatus != 1
	--)
	--,cteDayPlaySeqCount as (
	--	Select count(*) as wDayPlaySeqCount from eForeignTranDtl od
	--		Where Not (od.wStatusForeign  In (1,9) or (od.wStatusForeign=2 and od.wStatusPlace=1)) and od.wDate = @pTDate 
	--			AND od.wForeignTranRID In (Select wForeignTranRID From cteForeignTran)
	--)
	--,cteAgentPlayCount as (
	--	Select 
	--		isnull(Sum((CASE WHEN ot.wStartDate = @pTDate THEN 1 ELSE 0 END)),0) as wDayPlayCount,
	--		isnull(Max(cteSeq.wDayPlaySeqCount), 0) as wDayPlaySeqCount,
	--		isnull(Sum((CASE WHEN (ot.wEndDate is null or ot.wEndDate > @pTDate) and ot.wStartDate = @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wDayPlayNonSettleCount,
	--		isnull(Sum((CASE WHEN ot.wStartDate = @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDaySettleCount,
	--		isnull(Sum((CASE WHEN ot.wStartDate < @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDaySettlePrevCount,
	--		isnull(Sum((CASE WHEN ot.wStartDate <= @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDayTotSettleCount,
	--		isnull(Sum((CASE WHEN (ot.wEndDate is null or ot.wEndDate > @pTDate) And ot.wStartDate <= @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wTotNonSettleCount,
	--		--isnull(Sum((CASE WHEN ot.wStartDate <= @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wTotPlayCount,			
	--		isnull(Sum((CASE WHEN ot.wEndDate = @pTDate And isnull(s.wRealWinLossHKD,0) >= 0 THEN 1 ELSE 0 END)),0) as wDaySettleWin,
	--		isnull(Sum((CASE WHEN ot.wEndDate = @pTDate And isnull(s.wRealWinLossHKD,0) <0 THEN 1 ELSE 0 END)),0) as wDaySettleLoss,
	--		isnull(Sum((CASE WHEN (ot.wEndDate between @pFDate And @pTDate) And isnull(s.wRealWinLossHKD,0) >= 0 THEN 1 ELSE 0 END)),0) as wPeriodSettleWin,
	--		isnull(Sum((CASE WHEN (ot.wEndDate between @pFDate And @pTDate) And isnull(s.wRealWinLossHKD,0) <0 THEN 1 ELSE 0 END)),0) as wPeriodSettleLoss	
	--	From eForeignTran ot
	--		Left Join cteDayPlaySeqCount cteSeq on 1=1
	--		Left join eForeignTranSettle s on s.wForeignTranRID=ot.RowID and s.wtype in ('CUST', 'CUST_CASH')
	--	Where ot.RowID In (Select wForeignTranRID From cteForeignTran)
	--		And ot.wStatus != 1  
	--)
	--Select wAgentCodeIn, wDayPlayCount, (wDaySettleCount+wDayPlayNonSettleCount) as wDayPlayCount_A,
	--	   wTotPlayCount, (wTotSettleCount+wTotNonSettleCount) as wTotPlayCount_A,
	--	   wDaySettleCount, (wDaySettleWin+wDaySettleLoss) as wDaySettleCount_A
	--from cteAgentPlayCount

	----------

	--Insert into #sWinLossList (wRptType, wSort, wStatisticRemark)
	--	Select '0', 0 as wSort,
	--			 wStatisticRemark = (
	--			--'來貨: ' + (CASE WHEN m.wAgentCodeIn is null THEN '其他' ELSE m.wAgentCode + ' ('+m.wCName +')' END) + ', '+
	--			'是日交易單數: ' + convert(nvarchar(15), pc.wDayPlayCount) + '單' + ' (場次: ' + convert(nvarchar(15), pc.wDayPlaySeqCount) + '場), ' +
	--			'是日結帳單數: ' + convert(nvarchar(15), pc.wDaySettleCount) + '單, ' +
	--			'是日結帳前單數: ' + convert(nvarchar(15), pc.wDaySettlePrevCount) + '單, ' +
	--			'是日總結帳單數: ' + convert(nvarchar(15), pc.wDayTotSettleCount) + '單, ' +
	--			--'總交易單數: ' + convert(nvarchar(15), pc.wTotPlayCount) + '單, ' +
	--			'沒結帳單數: ' + convert(nvarchar(15), pc.wDayPlayNonSettleCount) + '單, ' +
	--			'累積未結單數: ' + convert(nvarchar(15), pc.wTotNonSettleCount) + '單, ' +
	--			'客戶贏單數: ' + convert(nvarchar(15), pc.wDaySettleWin) + '單, ' +
	--			'客戶輸單數: ' + convert(nvarchar(15), pc.wDaySettleLoss) + '單, ' +
	--			'週期客戶贏單數: ' + convert(nvarchar(15), pc.wPeriodSettleWin) + '單, ' +
	--			'週期客戶輸單數: ' + convert(nvarchar(15), pc.wPeriodSettleLoss) + '單')
	--	From cteAgentPlayCount pc

		-- Left Join mAgent m on m.wAgentCodeIn = pc.wAgentCodeIn
		-- Order by m.wSort1, m.wSort2, m.wSort3
--select * from #sWinLossList;return;

	--------------------------------------------------------------------------------	
	-- Company Win/Loss
	IF (@pShowCompWinLoss = 'Y') BEGIN	
		--- Company Win/Loos
		INSERT INTO #sWinLossList
			SELECT
				'D', 2 as wSortType, 
				tmp.wForeignTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime , cp.RowID as wForeignCompRID, 
				CASE WHEN tsc.wParticipantName = '' THEN a2.wAgentCode_Display ELSE tsc.wParticipantName END as wCompCName,
				'' as wIntroducer, a1.wAgentCode_Display, a1.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
				(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
				tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate,
				tsc.wRatio as wRatio,	
				tmp.wGameSite, tmp.wGameSiteName,
				tmp.wCapital, tmp.wRolling, tmp.wWinLoss, 0 as wRealWinLossHKD, (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) as wRealWinLossHKD_Comp,
				tsc.wCommissionDiffHKD, tsc.wExchangeDiffHKD, tsc.wCommRate, '' as wRemark, '' as wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut,tsc.wCapitalTips, tsc.wDiscountRebateRate,				
				tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
				0 as wSettleFxRate, 
				0 as wCapitalRealWinLoss,
				tsc.wCapitalRealWinLoss as wCapitalRealWinLoss_Comp,
				0 as wSettleRealWinLoss,
				(tsc.wSettleRealWinLoss+ tsc.wSettleRealWinLossDiff) as wSettleRealWinLoss_Comp, tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName	 						 
			FROM #ForeignList tmp
				Inner Join eForeignTran t ON t.RowID = tmp.wForeignTranRID 				
				Left Join eForeignTranSettle tsc ON tsc.wForeignTranRID  = t.RowID And tsc.wType In ('COMP','OVERSEA') and tsc.wRatio > 0
				Left Join eForeignTranSettle ts ON ts.wForeignTranRID = t.RowID  And ts.wType = 'COMP_ALL'
				--Left Join eForeignTranComp oc on oc.wForeignTranRID = tsc.wForeignTranRID And oc.wForeignCompRID = tsc.wForeignTranRID					
				Left Join vwForeignGameSite cp on cp.wGameSiteCode = t.wGameSiteCode 
			--	Left JOIN mAgent a ON a.wAgentCodeIn = t.wAgentCodeIn
				Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
				Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
				Left JOIN mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
				LEFT JOIN mAgent a2 ON a2.wAgentCodeIn = tsc.wForeignAgentCodeIn
	END
	-------
--select * from #sWinLossList;return;	

	-- Customer Win/Loss
	INSERT INTO #sWinLossList
		SELECT
			'D', 1 as wSortType, 
			tmp.wForeignTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, null as wForeignCompRID, '' as wCompCName,
			'' as wIntroducer, a1.wAgentCode_Display, a1.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, 
			(CASE WHEN t.wCustomerRID is null or t.wCustomerRID =0 THEN t.wCustExtName ELSE mc.wCustCName END) as wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, 
			CASE WHEN tsc.wType = 'CUST' THEN 100 ELSE 0 END as wRatio, 
			tmp.wGameSite, tmp.wGameSiteName,
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wCapital END,  
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wRolling END, 
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wWinLoss END,
			isnull((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) as wRealWinLossHKD, 0 as wRealWinLossHKD_Comp,
			0 as wCommissionDiffHKD, 0 as wExchangeDiffHKD, 
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wCustCommRate END,
			tsc.wRemark as wRemark, '' as wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut,tsc.wCapitalTips, tsc.wDiscountRebateRate,
			tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
			abs(tsc.wFxRate) as wSettleFxRate, 
			CASE WHEN tsc.wType in ('CUST_TIPS','CUST_CASH') THEN 0 ELSE tsc.wCapitalRealWinLoss END as wCapitalRealWinLoss,
			0 as wCapitalRealWinLoss_Comp,
			CASE WHEN tsc.wType in ('CUST_TIPS') THEN 0 ELSE tsc.wSettleRealWinLoss * CASE WHEN tsc.wType in ('CUST_CASH') THEN -1 ELSE 1 END END as wSettleRealWinLoss,
			CASE WHEN tsc.wType not in ('CUST_CASH') THEN 0 ELSE tsc.wSettleRealWinLoss END as wSettleRealWinLoss_Comp,
			tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName	 
		FROM #ForeignList tmp
			Inner Join eForeignTran t ON t.RowID = tmp.wForeignTranRID 
			Left Join eForeignTranSettle tsc ON tsc.wForeignTranRID  = t.RowID  --And ( ( (@pShowCustWinLoss = 'Y') AND tsc.wType in ('CUST', 'CUST_CASH') ) OR ( (@pShowCustWinLoss = 'N') AND tsc.wType in ('CUST_CASH') ) )
		--	Left JOIN mAgent a ON a.wAgentCodeIn = t.wAgentCodeIn 
			Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			Left JOIN mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
			where ( (@pShowCustWinLoss = 'Y') AND (tsc.wType in ('CUST', 'CUST_CASH') or tsc.wType is null) ) OR ( (@pShowCustWinLoss = 'N') AND (tsc.wType in ('CUST_CASH') or tsc.wType is null))
	
	-- Add Bal. of Expense in Settle Tran
	INSERT INTO #sWinLossList 
		SELECT
			'D', 1 as wSortType, 
			tmp.wForeignTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, null as wForeignCompRID, '' as wCompCName,
			'' as wIntroducer, a1.wAgentCode_Display, a1.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, tmp.wRatio, tmp.wGameSite, tmp.wGameSiteName,
			0 as wCapital, 0 as wRolling, tmp.wWinLoss, isnull((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) as wRealWinLossHKD, 0 as wRealWinLossHKD_Comp,
			0 as wCommissionDiffHKD, 0 as wExchangeDiffHKD, 0 as wCustCommRate, tsc.wRemark as wRemark, '' as wStatisticRemark, tsc.wCapitalExpense, 0 as wCashOut, tsc.wCapitalTips, tsc.wDiscountRebateRate,
			tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
			abs(tsc.wFxRate) as wSettleFxRate, 
			tsc.wCapitalRealWinLoss,
			tsc.wCapitalRealWinLoss * -1 as wCapitalRealWinLoss_Comp, 
			tsc.wSettleRealWinLoss,
			tsc.wSettleRealWinLoss * -1 as wSettleRealWinLoss_Comp, 
			tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName		 
		FROM #ForeignList tmp
			Inner Join eForeignTran t ON t.RowID = tmp.wForeignTranRID 
			Left Join eForeignTranSettle tsc ON tsc.wForeignTourNo = t.wForeignTourNo And tsc.wType='CUST_EXP'
			Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			Left JOIN mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
		WHERE tsc.wType='CUST_EXP' 
			and tmp.wForeignTourNo + cast(tmp.wForeignTranRID as varchar) in
					(Select wForeignTourNo +cast(max(wForeignTranRID) as varchar) from #ForeignList group by wForeignTourNo )


 --Select Sum(wRealWinLossHKD) from #sWinLossList
 -- Select * from #sWinLossList;return;
	IF (Select count(*) From #sWinLossList) > 0 BEGIN
		---------------------------------------------------------------------------------------------------
		Insert into #sWinLossList (wRefNo,wRptType, wCustCName, wForeignTranRID, wIntroducerCode_Display, wIntroducerCName, wGameSite, wGameSiteName  )
			select distinct wRefNo,'B', wForeignTourNo, min(m.wForeignTranRID), m.wIntroducerCode_Display, m.wIntroducerCName, m.wGameSite , m.wGameSiteName 
				from #sWinLossList m
				INNER JOIN #ForeignList f on f.wForeignTranRID =m.wForeignTranRID  
				where wRptType = 'D'			
				GROUP BY f.wForeignTourNo, wIntroducerCode_Display, wIntroducerCName , m.wGameSite , m.wGameSiteName,m.wRefNo
				--GROUP BY wForeignTranRID, wIntroducerCode_Display, wIntroducerCName , wGameSite , wGameSiteName 
				--GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName, wForeignTranRID 
		update #sWinLossList set wCustCName=null where wRptType ='B'
		-----------------------------------------------------------------------------------------------------
		INSERT INTO #sWinLossList (wRptType, wCustCName, wForeignTranRID, wIntroducerCode_Display, wIntroducerCName, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
									wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wExpense, 
									wSettleCurrCode,  
									wCapitalRealWinLoss,wCapitalRealWinLoss_Comp,
									wSettleRealWinLoss,	wSettleRealWinLoss_Comp)
			SELECT 'S', tmp.wForeignTourNo, max(m.wForeignTranRID), m.wIntroducerCode_Display, m.wIntroducerCName, 
					isnull(SUM(m.wRealWinLossHKD),0), isnull(tmp.wCapital,0), isnull(tmp.wRolling,0), isnull(tmp.wWinLoss,0), isnull(sum(m.wRealWinLossHKD_Comp),0), 
					isnull(sum(m.wCommissionDiffHKD_Comp),0), isnull(Sum(m.wExchangeDiffHKD_Comp),0), isnull(SUM(tmp.wExpense),0),
					max(m.wSettleCurrCode),
					isnull(sum(wCapitalRealWinLoss),0), isnull(sum(wCapitalRealWinLoss_Comp) * -1,0),
					isnull(sum(m.wSettleRealWinLoss),0), isnull(sum(m.wSettleRealWinLoss_Comp),0) 
				FROM #sWinLossList m 
				INNER JOIN #ForeignList tmp ON m.wForeignTranRID = tmp.wForeignTranRID
				GROUP BY tmp.wForeignTourNo, wIntroducerCode_Display, wIntroducerCName, tmp.wCapital, tmp.wRolling, tmp.wWinLoss
				--GROUP BY m.wForeignTranRID, wIntroducerCode_Display, wIntroducerCName
				--GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName
		
		update #sWinLossList set wCustCName=null where wRptType ='S'
		-----------------------------------------------------------------------------------------------------
		INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
						wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wExpense, wCashOut,
						wDrinkRate,	wCustDrink,	wSettleCashOut, wSettleCurrCode, wSettleFxRate, 
						wCapitalRealWinLoss,wCapitalRealWinLoss_Comp,
						wSettleRealWinLoss,wSettleRealWinLoss_Comp, 
						wSettleCommission)
			SELECT 'Z', 'Z', isnull(SUM(m.wRealWinLossHKD),0), isnull(SUM(m.wCapital),0), isnull(SUM(m.wRolling),0), isnull(SUM(m.wWinLoss),0), isnull(sum(m.wRealWinLossHKD_Comp),0), 
					isnull(sum(m.wCommissionDiffHKD_Comp),0), isnull(sum(m.wExchangeDiffHKD_Comp),0), isnull(SUM(m.wExpense),0),isnull(SUM(m.wCashOut),0),
					isnull(sum(m.wDrinkRate),0), isnull(sum(wCustDrink),0),	isnull(sum(wSettleCashOut),0), null as wSettleCurrCode, null as wSettleFxRate,
					isnull(sum(wCapitalRealWinLoss),0), isnull(sum(wCapitalRealWinLoss_Comp),0), 
					isnull(sum(wSettleRealWinLoss),0), isnull(sum(wSettleRealWinLoss_Comp),0), 
					isnull(sum(wSettleCommission),0)
				FROM #sWinLossList m 
				Where wRptType ='S'
	END
	update  #sWinLossList set wIntroducerCodeIn =null where wIntroducerCodeIn <>'Z'

	SELECT * from #sWinLossList ORDER BY wIntroducerCodeIn, wForeignTranRID, wRptType, wEndDate, wStartDateTime, wRefNo, wSort, wType

	if object_id('tempdb..#ForeignList') is not null
    drop table #ForeignList
	if object_id('tempdb..#sWinLossList') is not null
    drop table #sWinLossList

	--IF EXISTS(SELECT 1 FROM #ForeignList)
	--	DROP TABLE #ForeignList
	--IF EXISTS(SELECT 1 FROM #sWinLossList)
	--	DROP TABLE #sWinLossList

END



GO
