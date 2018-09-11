SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptBPlayWinLossComp]
(
	/*
		exec  [dbo].[spqGetRptBPlayWinLossComp] 'COMP', '0', '', '2013-01-01', '2013-12-26', 'O'
		exec  [dbo].[spqGetRptBPlayWinLossComp] 'COMP', '0', '', '2013-01-01', '2013-02-06', 'S'
	*/
	@pType			AS		VARCHAR(10),  -- COMP=Company, CUST=Customer, SHARE=ShareHolder(*IS NOT USED*)
	@pBPlayCompRID	AS		BIGINT,
	@pAgentCodeIn 	AS 		varchar(14),
	@pFDate			AS		DATETIME2,
	@pTDate			AS		DATETIME2,
	@pShowType		AS		varchar(1)		-- O - 未結算, S - 已結算
)
AS
BEGIN
	SET NOCOUNT ON
	SET @pBPlayCompRID = 0
	Create table #BPlayList
	(
		wBPlayTranRID			bigint,
		wStartDate				datetime,
		wEndDate				datetime,
		wExternalAgentCodeName  nvarchar(100),
		wCapitalCurrCode 		varchar(3),
		wFxRate					NUMERIC(12,6),
		wGameSite				INT,
		wGameSiteName			nvarchar(30),
        wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wExpense				numeric(18, 4) default 0,
		wCashOut				numeric(18, 4) default 0
	);
	Create table #sWinLossList
    (
		--RowID					bigint,
		wRptType				VARCHAR(1) NOT NULL,
		wBPlayTranRID			bigint,
		wType					nvarchar(30),
		wRefNo varchar(15),
		wStartDate				datetime,
		wEndDate				datetime,
		wBPlayCompRID			bigint,
		wCompCName				nvarchar(30),
		wIntroducerCodeIn			varchar(14),
		wIntroducerCode_Display		nvarchar(30),
		wIntroducerCName			nvarchar(30),
		wAgentCodeIn varchar(14),
		wAgentCode_Display		nvarchar(30),
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),		
		wCapitalCurrCode varchar(3),
        wCapitalCurrCName		nvarchar(30),
		wFxRate					NUMERIC(12,6),
        wRatio					numeric(18, 4) default 0,
		wGameSite				INT,
		wGameSiteName			nvarchar(30),
		wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss	 			numeric(18, 4) default 0,
        wCapitalHKD				numeric(18, 4) default 0,
        wRollingHKD				numeric(18, 4) default 0,
        wWinLossHKD 			numeric(18, 4) default 0,
		wRealWinLossHKD_CompAll	numeric(18, 4) default 0,
		wRealWinLossHKD			numeric(18, 4) default 0,
		wRealWinLossDiffHKD		numeric(18, 4) default 0,
		wRealWinLossHKD_Final	numeric(18, 4) default 0,
		wCommissionDiffHKD		numeric(18, 4) default 0,
		wCommRate				numeric(18, 4) default 0,
		wRemark					nvarchar(200),
		wCompStatisticRemark	nvarchar(500),
		wExpense				numeric(18, 4) default 0,
		wCashOut				numeric(18, 4) default 0,
		wSettleExpense			numeric(18, 4) default 0,
		wSettleCashOut			numeric(18, 4) default 0,
		wCustDrink				numeric(18, 4) default 0,
		wSettleCommission		numeric(18, 4) default 0,
		wSettleCurCode			nvarchar(5),
		wSettleCurCName			nvarchar(30),
		wSettleFxRate			NUMERIC(12,6),
		wSettleRealWinLoss_CompAll	numeric(18, 4) default 0, 
		wSettleRealWinLoss			numeric(18, 4) default 0,
		wSettleRealWinLoss_Final	numeric(18, 4) default 0	
	);
	----
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = convert(date, @pTDate);
	--------------------------------------------------------------------------------------------------------
	Declare @sBase int	
	set @sBase = 10000;
	
	------
	/* 	BPlayTran wStatus: 1.設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		BPlayTranDtl wBPlayStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */	
	With cteAllBPlayTran AS (
	   SELECT RowID, wStartDate, wEndDate, wLastSeqNo, wAgentCodeIn, wStatus FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT RowID, wStartDate, wEndDate, wLastSeqNo, wAgentCodeIn, wStatus FROM arch.vwBPlayTran AS vbpt
	),
	cteAllBPlayTranDtl AS (
	   SELECT wExternalAgentCodeName, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv,
	   wGameSite, wCapital, wBPlayTranRID, wSeqNo, wRolling, wWinLoss, wExpense, wCashOut, wStatusBPlay, wStatusPlace FROM dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT wExternalAgentCodeName, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv,
	   wGameSite, wCapital, wBPlayTranRID, wSeqNo, wRolling, wWinLoss, wExpense, wCashOut, wStatusBPlay, wStatusPlace FROM arch.vwBPlayTranDtl AS vbptd
	),
	cteBPlay as (
		Select p.RowID as wBPlayTranRID, p.wStartDate, p.wEndDate, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				pd.wGameSite, l.wTitle as wGameSiteName, pde.wCapital
			From cteAllBPlayTran p
				Left Join cteAllBPlayTranDtl pd on pd.wBPlayTranRID = p.RowID And pd.wSeqNo = 1				-- first Tran
				Left Join cteAllBPlayTranDtl pde on pde.wBPlayTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- first Tran
				LEFT JOIN (Select * from  dbo.mLookUp l WHERE l.wType = 'F_GAMESITE') l ON pd.wGameSite = l.wCode
			Where (@pAgentCodeIn = '' OR p.wAgentCodeIn = @pAgentCodeIn)
				And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
	)
	INSERT INTO #BPlayList
		SELECT t.wBPlayTranRID, t.wStartDate, t.wEndDate, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
				t.wGameSite, t.wGameSiteName, max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), SUM(td.wExpense), SUM(td.wCashOut)
			FROM cteBPlay t
				Left Join cteAllBPlayTranDtl td on td.wBPlayTranRID = t.wBPlayTranRID
			Where 
				((@pShowType = 'O' And Not ((td.wStatusBPlay ='4' And td.wStatusPlace ='2') Or td.wStatusBPlay ='9')) Or
				 (@pShowType = 'S' And td.wStatusBPlay = '11'))  -- 已結算
			GROUP BY t.wBPlayTranRID, t.wStartDate, t.wEndDate, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName						
 --Select * from #BPlayList;return;
	--------------------------------------------------------------------------------------------------------  
	--- Company Info
	Declare @sCompStatisticRemark nvarchar(500) = ''
	if (@pTDate <='12/30/2013') BEGIN
	
	     WITH cteAllBPlayTran AS (
		  SELECT wStartDate, wStatus, wEndDate, RowID FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT wStartDate, wStatus, wEndDate, RowID FROM arch.vwBPlayTran AS vbpt
	     ),
	     cteAllBPlayTranDtl AS (
		  SELECT wStatusBPlay, wStatusPlace, wDate FROM dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT wStatusBPlay, wStatusPlace, wDate FROM arch.vwBPlayTranDtl AS vbptd
	     ),
		cteAllBPlayTranSettle AS (
		  SELECT wBPlayTranRID, wType, wRealWinLossHKD FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT wBPlayTranRID, wType, wRealWinLossHKD FROM arch.vwBPlayTranSettle AS vfpts
	     )
		Select @sCompStatisticRemark=(
				(Select '太股: 是日交易單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran Where wStartDate = @pTDate And wStatus !=1) + '單' + 
					' (場次: ' + (Select convert(nvarchar(15), count(*)) from cteAllBPlayTranDtl Where Not (wStatusBPlay In (1,9) or (wStatusBPlay=2 and wStatusPlace=1)) and wDate = @pTDate) + '場), ' +
				(Select '是日結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran Where wEndDate = @pTDate) + '單, ' +
				(Select '是日結帳前單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran Where wStartDate < @pTDate And wEndDate = @pTDate) + '單, ' +
				(Select '總結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran 
					Where wEndDate is not null And wEndDate <= @pTDate) + '單, ' +
				(Select '總交易單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran Where wStartDate <= @pTDate And wStatus !=1) + '單, ' +
				(Select '沒結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran 
					Where (wEndDate is null or wEndDate > @pTDate) and wStartDate = @pTDate And wStatus !=1) + '單, ' +
				(Select '累積未結單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran
					Where (wEndDate is null or wEndDate > @pTDate) And wStartDate <= @pTDate And wStatus !=1) + '單, '  +
				(Select '客戶贏單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran t
					inner join cteAllBPlayTranSettle s on s.wBPlayTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD >= 0) + '單,' +
				(Select '客戶輸單數: ' + convert(nvarchar(15), count(*)) from cteAllBPlayTran t
					inner join cteAllBPlayTranSettle s on s.wBPlayTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD < 0)
			)
	end
	else begin
		;With cteAllBPlayTran AS (
		  SELECT RowID, wStartDate, wStatus, wEndDate FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT RowID, wStartDate, wStatus, wEndDate FROM arch.vwBPlayTran AS vbpt
	     ),
	     cteAllBPlayTranDtl AS (
		  SELECT wMainDailySeqNo, wDate, wBPlayTranRID, wStatusBPlay, wStatusPlace FROM dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT wMainDailySeqNo, wDate, wBPlayTranRID, wStatusBPlay, wStatusPlace FROM arch.vwBPlayTranDtl AS vbptd
	     ),		
		cteBPlayTran as (
			Select *, (Select isnull(Max(wMainDailySeqNo),0) from cteAllBPlayTranDtl Where wDate=@pTDate) as wMainDailySeqNoMax
				From cteAllBPlayTran tt
				Where tt.RowID In 
					(Select td.wBPlayTranRID
						From cteAllBPlayTranDtl td
					--	inner join (Select distinct wBPlayTranRID from eBPlayTranComp Where wBPlayCompRID=(Select RowID from mBPlayComp Where wMain=1)) tc on tc.wBPlayTranRID = td.wBPlayTranRID
						Group by td.wBPlayTranRID)
		),
		cteAllBPlayTranSettle AS (
		  SELECT wBPlayTranRID, wRealWinLossHKD, wType FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT wBPlayTranRID, wRealWinLossHKD, wType FROM arch.vwBPlayTranSettle AS vfpts
	     )
		Select @sCompStatisticRemark=(
				(Select '太股: 是日交易單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran 
					Where cteBPlayTran.wStartDate = @pTDate And cteBPlayTran.wStatus !=1) + '單' + 
						--' (場次: ' + (Select top 1 convert(nvarchar(15), wMainDailySeqNoMax) from cteBPlayTran) + '場), ' +
						' (場次: ' + (Select convert(nvarchar(15), count(*)) from cteAllBPlayTranDtl td
					--		inner join (Select distinct wBPlayTranRID from eBPlayTranComp Where wBPlayCompRID=(Select RowID from mBPlayComp Where wMain=1)) tc on tc.wBPlayTranRID = td.wBPlayTranRID
							Where Not (td.wStatusBPlay In (1,9) or (td.wStatusBPlay=2 and td.wStatusPlace=1)) and td.wDate = @pTDate) + '場), ' +
				--(Select '是日取消單數: ' + convert(nvarchar(15), count(*)) from eBPlayTranDtl Where isnull(wMainDailySeqNo,0) != 0 
				--		And (wStatusBPlay In (1,9) or (wStatusBPlay=2 and wStatusPlace=1)) and wDate = @pTDate) + '單, ' +
				(Select '是日結帳單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran Where cteBPlayTran.wEndDate = @pTDate) + '單, ' +
				(Select '是日結帳前單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran Where cteBPlayTran.wStartDate < @pTDate And cteBPlayTran.wEndDate = @pTDate) + '單, ' +
				(Select '總結帳單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran
					Where cteBPlayTran.wEndDate is not null And cteBPlayTran.wEndDate <= @pTDate) + '單, ' +
				(Select '總交易單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran Where cteBPlayTran.wStartDate <= @pTDate And cteBPlayTran.wStatus !=1) + '單, ' +
				(Select '沒結帳單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran 
					Where (cteBPlayTran.wEndDate is null or cteBPlayTran.wEndDate > @pTDate) and cteBPlayTran.wStartDate = @pTDate And cteBPlayTran.wStatus !=1) + '單, ' +
				(Select '累積未結單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran
					Where (cteBPlayTran.wEndDate is null or cteBPlayTran.wEndDate > @pTDate) And cteBPlayTran.wStartDate <= @pTDate And cteBPlayTran.wStatus !=1) + '單, '  +
				(Select '客戶贏單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran t
					inner join cteAllBPlayTranSettle s on s.wBPlayTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD >= 0) + '單,' +
				(Select '客戶輸單數: ' + convert(nvarchar(15), count(*)) from cteBPlayTran t
					inner join cteAllBPlayTranSettle s on s.wBPlayTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD < 0)
			)
	end
	Insert into #sWinLossList (wRptType, wCompStatisticRemark)
		Select '0', @sCompStatisticRemark	
	--------------------------------------------------------------------------------------------------------  	
	
	;With cteAllBPlayTran AS (
		  SELECT wRefNo, wAgentCodeIn, wCapital, wRolling, wWinLoss, RowID, wCustomerRID FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT wRefNo, wAgentCodeIn, wCapital, wRolling, wWinLoss, RowID, wCustomerRID FROM arch.vwBPlayTran AS vbpt
	),
	cteAllBPlayTranSettle AS (
		  SELECT wType, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wCommRate, wSettleExpense, wSettleCashOut, wCustDrink, 
		  wSettleCommission, wSettleCurrCode, wFxRate, wSettleRealWinLoss, wSettleRealWinLossDiff, wBPlayTranRID FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT wType, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wCommRate, wSettleExpense, wSettleCashOut, wCustDrink, 
		  wSettleCommission, wSettleCurrCode, wFxRate, wSettleRealWinLoss, wSettleRealWinLossDiff, wBPlayTranRID FROM arch.vwBPlayTranSettle AS vfpts
	)
	INSERT INTO #sWinLossList
		SELECT
			'D', tmp.wBPlayTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, isnull(tmp.wEndDate, tmp.wStartDate), 0 as wBPlayCompRID, '' as wCompCName,
			'' as wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, 0 as wRatio, tmp.wGameSite, tmp.wGameSiteName,
			tmp.wCapital, tmp.wRolling, tmp.wWinLoss, t.wCapital, t.wRolling, t.wWinLoss, 
			(ts.wRealWinLossHKD + ts.wRealWinLossDiffHKD) AS wRealWinLossHKD_CompAll,
			tsc.wRealWinLossHKD, tsc.wRealWinLossDiffHKD, (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) as wRealWinLossHKD_Final,
			tsc.wCommissionDiffHKD, tsc.wCommRate, '' as wRemark, '' as wCompStatisticRemark, tmp.wExpense, tmp.wCashOut,
			tsc.wSettleExpense, tsc.wSettleCashOut, tsc.wCustDrink, tsc.wSettleCommission, tsc.wSettleCurrCode, cuSettle.wCName as  wSettleCurCName,
			tsc.wFxRate as wSettleFxRate,
			(ts.wSettleRealWinLoss + ts.wSettleRealWinLossDiff) AS wSettleRealWinLoss_CompAll, 
			tsc.wSettleRealWinLoss,   (tsc.wSettleRealWinLoss + tsc.wSettleRealWinLossDiff) as wSettleRealWinLoss_Final	
		FROM #BPlayList tmp
			Inner Join cteAllBPlayTran t ON t.RowID = tmp.wBPlayTranRID 		
			--Left Join eBPlayTranComp oc on oc.wBPlayTranRID = t.RowID
			Left Join cteAllBPlayTranSettle tsc ON tsc.wBPlayTranRID = t.RowID 
				--And tsc.wBPlayCompRID = oc.wBPlayCompRID 
				And tsc.wType In ('COMP','OVERSEA')
			Left Join cteAllBPlayTranSettle ts ON ts.wBPlayTranRID = t.RowID   And ts.wType in ('COMP_ALL')
			--Left Join vwOperateGameSite cp on cp.wGameSiteCode = t.wGameSiteCode
			Left JOIN dbo.mAgent a ON a.wAgentCodeIn = t.wAgentCodeIn
			Left JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN dbo.mCustomer mc on mc.RowID = t.wCustomerRID
			Left JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			Left JOIN dbo.mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
		Where 
			(@pBPlayCompRID = 0 )
			
-- Select Sum(wRealWinLossHKD) from #sWinLossList;return
-- Select * from #sWinLossList;return;
	IF (Select count(*) From #sWinLossList) > 0 BEGIN
		--------------------------------------------------------------------------------------------------------  
	
		Insert into #sWinLossList (wRptType, wBPlayTranRID, wType, wRefNo, wBPlayCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD, wExpense, wCashOut,
					wSettleExpense, wSettleCashOut, wCustDrink, wSettleCommission, wSettleFxRate,
					wSettleRealWinLoss_CompAll, wSettleRealWinLoss, wSettleRealWinLoss_Final)
			Select 'S', 0, '', '', wBPlayCompRID, wCompCName,			
				sum(wRealWinLossHKD_CompAll) as wRealWinLossHKD_CompAll, sum(wRealWinLossHKD) as wRealWinLossHKD,
				sum(wRealWinLossDiffHKD) as wRealWinLossDiffHKD, sum(wRealWinLossHKD_Final) as wRealWinLossHKD_Final,
				sum(wCommissionDiffHKD) as wCommissionDiffHKD, sum(wExpense) as wExpense, sum(wCashOut) as wCashOut,
				sum(wSettleExpense) as wSettleExpense, sum(wSettleCashOut) as wSettleCashOut, 
				sum(wCustDrink) as wCustDrink, sum(wSettleCommission) as wSettleCommission, 
				max(wSettleFxRate) as wSettleFxRate,
				sum(wSettleRealWinLoss_CompAll) AS wSettleRealWinLoss_CompAll,
				sum(wSettleRealWinLoss) AS wSettleRealWinLoss,
				sum(wSettleRealWinLoss_Final) AS wSettleRealWinLoss_Final		
			from #sWinLossList 
			Where wRptType = 'D'
			group by wBPlayCompRID, wCompCName
			
		--------------------------------------------------------------------------------------------------------  
		Insert into #sWinLossList (wRptType, wBPlayTranRID, wType, wRefNo, wBPlayCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD, wExpense, wCashOut,
					wSettleExpense, wSettleCashOut, wCustDrink, wSettleCommission, wSettleFxRate , 
					wSettleRealWinLoss_CompAll, wSettleRealWinLoss, wSettleRealWinLoss_Final)
			Select 'B', 0, '', '', wBPlayCompRID, wCompCName,			
				0 as wRealWinLossHKD_CompAll, 0 as wRealWinLossHKD,
				0 as wRealWinLossDiffHKD, 0 as wRealWinLossHKD_Final, 0 as wCommissionDiffHKD, 0 as wExpense, 0 as wCashOut,
				0 as wSettleExpense, 0 as wSettleCashOut, 0 as wCustDrink, 0 as wSettleCommission, 
				0 as wSettleFxRate,
				0 aswSettleRealWinLoss_CompAll, 0 as wSettleRealWinLoss, 0 as wSettleRealWinLoss_Final
			from #sWinLossList Where wBPlayCompRID is not null
			group by wBPlayCompRID, wCompCName
		--------------------------------------------------------------------------------------------------------  
		Insert into #sWinLossList (wRptType, wBPlayTranRID, wType, wRefNo, wBPlayCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD, wExpense, wCashOut,
					wSettleExpense, wSettleCashOut, wCustDrink, wSettleCommission, 
					wSettleFxRate ,
					wSettleRealWinLoss_CompAll, wSettleRealWinLoss, wSettleRealWinLoss_Final)
			Select 'Z', 0, '', '',  9999999999, '',			
				sum(wRealWinLossHKD_CompAll) as wRealWinLossHKD_CompAll, sum(wRealWinLossHKD) as wRealWinLossHKD,
				sum(wRealWinLossDiffHKD) as wRealWinLossDiffHKD, sum(wRealWinLossHKD_Final) as wRealWinLossHKD_Final,
				sum(wCommissionDiffHKD) as wCommissionDiffHKD, sum(wExpense) as wExpense, sum(wCashOut) as wCashOut,
				sum(wSettleExpense) as wSettleExpense, sum(wSettleCashOut) as wSettleCashOut,
				sum(wCustDrink) as wCustDrink, sum(wSettleCommission) as wSettleCommission,
				max(wSettleFxRate) as wSettleFxRate,
				sum(wSettleRealWinLoss_CompAll) AS wSettleRealWinLoss_CompAll,
				sum(wSettleRealWinLoss) AS wSettleRealWinLoss,
				sum(wSettleRealWinLoss_Final) AS wSettleRealWinLoss_Final
			from #sWinLossList 
			Where wRptType ='D'
	END	
	--------------------------------------------------------------------------------------------------------  
	Select ROW_NUMBER() OVER (ORDER BY wBPlayCompRID,wRptType) as RowID, * 
		From #sWinLossList
		Order by wBPlayCompRID, wRptType, wEndDate, wRefNo

--/* FOR edmx */
/*
	Declare @sWinLossList table
    (
		RowID					bigint, 
		wRptType				NVARCHAR(1) NOT NULL,
		wBPlayTranRID			bigint,
		wType					nvarchar(30),
		wRefNo varchar(15),
		wStartDate				datetime,
		wEndDate				datetime,
		wBPlayCompRID			bigint,
		wCompCName				nvarchar(30),
		wIntroducerCodeIn			varchar(18),
		wIntroducerCode_Display		nvarchar(30),
		wIntroducerCName			nvarchar(30),
		wAgentCodeIn varchar(14),
		wAgentCode_Display		nvarchar(30),
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),		
		wCapitalCurrCode varchar(3),
        wCapitalCurrCName		nvarchar(30),
		wFxRate					NUMERIC(18, 4),
        wRatio					numeric(18, 4) default 0,
		wGameSite				nvarchar(30),
		wGameSiteName			nvarchar(30),
		wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss	 			numeric(18, 4) default 0,
        wCapitalHKD				numeric(18, 4) default 0,
        wRollingHKD				numeric(18, 4) default 0,
        wWinLossHKD 			numeric(18, 4) default 0,
		wRealWinLossHKD_CompAll	numeric(18, 4) default 0,
		wRealWinLossHKD			numeric(18, 4) default 0,
		wRealWinLossDiffHKD		numeric(18, 4) default 0,
		wRealWinLossHKD_Final	numeric(18, 4) default 0,
		wCommissionDiffHKD		numeric(18, 4) default 0,
		wCommRate				numeric(18, 4) default 0,
		wRemark					nvarchar(200),
		wCompStatisticRemark	nvarchar(500),
		wExpense				numeric(18, 4) default 0,
		wCashOut				numeric(18, 4) default 0,
		wSettleExpense			numeric(18, 4) default 0,
		wSettleCashOut			numeric(18, 4) default 0,
		wCustDrink				numeric(18, 4) default 0,
		wSettleCommission		numeric(18, 4) default 0,
		wSettleCurCode			nvarchar(5),
		wSettleCurCName			nvarchar(30),
		wSettleFxRate			numeric(18, 4) default 0,
		wSettleRealWinLoss_CompAll	numeric(18, 4) default 0, 
		wSettleRealWinLoss			numeric(18, 4) default 0,
		wSettleRealWinLoss_Final	numeric(18, 4) default 0	
	);
	Select * from @sWinLossList
	*/

	IF OBJECT_ID('tempdb..#BPlayList') IS NOT NULL
		DROP TABLE #BPlayList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList
END



GO
