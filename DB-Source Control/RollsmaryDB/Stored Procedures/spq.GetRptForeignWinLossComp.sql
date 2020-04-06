SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptForeignWinLossComp]
(
	/*
		exec  [dbo].[spqGetRptForeignWinLossComp] 'COMP', '0', '', '2013-01-01', '2013-12-26', 'O'
		exec  [dbo].[spqGetRptForeignWinLossComp] 'COMP', '0', '', '2013-01-01', '2013-02-06', 'S'
	*/
	@pType			AS		VARCHAR(10),  -- COMP=Company, CUST=Customer, SHARE=ShareHolder(*IS NOT USED*)
	@pForeignCompRID	AS		BIGINT,
	@pAgentCodeIn VARCHAR(14),
	@pFDate			AS		DATETIME2,
	@pTDate			AS		DATETIME2,
	@pShowType		AS		VARCHAR(1),		-- O - 未結算, S - 已結算
	@pLineGrp		AS		NVARCHAR(10)=''	--20170516 R#30577 加上wLineGrp處理
)
AS
BEGIN
	SET NOCOUNT ON
	
	Create table #ForeignList
	(
		wForeignTranRID			bigint,
		wStartDate				datetime,
		wEndDate				datetime,
		wExternalAgentCodeName  nvarchar(100),
		wCapitalCurrCode varchar(3),
		wFxRate					NUMERIC(12,6),
		wGameSite				varchar(30),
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
		wRptType				NVARCHAR(1) NOT NULL,
		wForeignTranRID			bigint,
		wType					varchar(30),
		wRefNo varchar(15),
		wStartDate				datetime,
		wEndDate				datetime,
		wForeignCompRID			bigint,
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
		wGameSite				varchar(30),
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
		wSettleCurCode			varchar(3),
		wSettleCurCName			nvarchar(30),
		wSettleFxRate			NUMERIC(12,6),
		wSettleRealWinLoss_CompAll	numeric(18, 4) default 0, 
		wSettleRealWinLoss			numeric(18, 4) default 0,
		wSettleRealWinLoss_Final	numeric(18, 4) default 0,
	);
	----
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = convert(date, @pTDate);
	--------------------------------------------------------------------------------------------------------
	Declare @sBase int	
	set @sBase = 10000;
	
	------
	/* 	ForeignTran wStatus: 1.設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		ForeignTranDtl wForeignStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */	
	With cteAllForeignTran AS (
	   SELECT eft.RowID, eft.wStartDate, eft.wEndDate, eft.wLastSeqNo, eft.wAgentCodeIn, eft.wStatus FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT vft.RowID, vft.wStartDate, vft.wEndDate, vft.wLastSeqNo, vft.wAgentCodeIn, vft.wStatus FROM arch.vwForeignTran AS vft
	),
	cteAllForeignTranDtl AS (
		  SELECT wExternalAgentCodeName, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, wGameSite, wCapital
		  wForeignTranRID, wCapital, wSeqNo, wRolling, wWinLoss, wExpense, wCashOut, wStatusForeign, wStatusPlace FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT wExternalAgentCodeName, wCapitalCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, wGameSite, wCapital
		  wForeignTranRID, wCapital, wSeqNo, wRolling, wWinLoss, wExpense, wCashOut, wStatusForeign, wStatusPlace FROM arch.vwForeignTranDtl AS vftd
	),
	cteForeign as (
		Select p.RowID as wForeignTranRID, p.wStartDate, p.wEndDate, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				pd.wGameSite, l.wTitle as wGameSiteName, pde.wCapital
			From cteAllForeignTran p
				Left Join cteAllForeignTranDtl pd on pd.wForeignTranRID = p.RowID And pd.wSeqNo = 1				-- first Tran
				Left Join cteAllForeignTranDtl pde on pde.wForeignTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- first Tran
				LEFT JOIN (Select * from  dbo.mLookUp l WHERE l.wType = 'F_GAMESITE') l ON pd.wGameSite = l.wCode
			Where (@pAgentCodeIn = '' OR p.wAgentCodeIn = @pAgentCodeIn)
				And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
	)
	INSERT INTO #ForeignList
		SELECT t.wForeignTranRID, t.wStartDate, t.wEndDate, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
				t.wGameSite, t.wGameSiteName, max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), SUM(td.wExpense), SUM(td.wCashOut)
			FROM cteForeign t
				Left Join cteAllForeignTranDtl td on td.wForeignTranRID = t.wForeignTranRID
			Where 
				((@pShowType = 'O' And Not ((td.wStatusForeign ='4' And td.wStatusPlace ='2') Or td.wStatusForeign ='9')) Or
				 (@pShowType = 'S' And td.wStatusForeign = '11'))  -- 已結算
			GROUP BY t.wForeignTranRID, t.wStartDate, t.wEndDate, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName						
 --Select * from #ForeignList;return;
	--------------------------------------------------------------------------------------------------------  
	--- Company Info
	Declare @sCompStatisticRemark nvarchar(500) = ''
	if (@pTDate <='12/30/2013') BEGIN
		WITH cteAllForeignTran AS (
		  SELECT eft.RowID, eft.wStartDate, eft.wEndDate, eft.wStatus FROM dbo.eForeignTran AS eft
		  UNION ALL
		  SELECT vft.RowID, vft.wStartDate, vft.wEndDate, vft.wStatus FROM arch.vwForeignTran AS vft
	     ),
		cteAllForeignTranDtl AS (
		  SELECT wStatusForeign, wStatusPlace, wDate FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT wStatusForeign, wStatusPlace, wDate FROM arch.vwForeignTranDtl AS vftd
	     ),
		cteAllForeignTranSettle AS (
		  SELECT wForeignTranRID, wType, wRealWinLossHKD FROM dbo.eForeignTranSettle AS efts
		  UNION ALL
		  SELECT wForeignTranRID, wType, wRealWinLossHKD FROM arch.vwForeignTranSettle AS vfts
	     )
		Select @sCompStatisticRemark=(
				(Select N'太股: 是日交易單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran Where cteAllForeignTran.wStartDate = @pTDate And cteAllForeignTran.wStatus !=1) + N'單' + 
					N' (場次: ' + (Select convert(nvarchar(15), count(*)) from cteAllForeignTranDtl Where Not (wStatusForeign In (1,9) or (wStatusForeign=2 and wStatusPlace=1)) and wDate = @pTDate) + N'場), ' +
				(Select N'是日結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran Where cteAllForeignTran.wEndDate = @pTDate) + N'單, ' +
				(Select N'是日結帳前單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran Where cteAllForeignTran.wStartDate < @pTDate And cteAllForeignTran.wEndDate = @pTDate) + N'單, ' +
				(Select N'總結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran 
					Where cteAllForeignTran.wEndDate is not null And cteAllForeignTran.wEndDate <= @pTDate) + N'單, ' +
				(Select N'總交易單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran Where cteAllForeignTran.wStartDate <= @pTDate And cteAllForeignTran.wStatus !=1) + N'單, ' +
				(Select N'沒結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran 
					Where (cteAllForeignTran.wEndDate is null or cteAllForeignTran.wEndDate > @pTDate) and cteAllForeignTran.wStartDate = @pTDate And cteAllForeignTran.wStatus !=1) + N'單, ' +
				(Select N'累積未結單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran
					Where (cteAllForeignTran.wEndDate is null or cteAllForeignTran.wEndDate > @pTDate) And cteAllForeignTran.wStartDate <= @pTDate And cteAllForeignTran.wStatus !=1) + N'單, '  +
				(Select N'客戶贏單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran t
					inner join cteAllForeignTranSettle s on s.wForeignTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD >= 0) + N'單,' +
				(Select N'客戶輸單數: ' + convert(nvarchar(15), count(*)) from cteAllForeignTran t
					inner join cteAllForeignTranSettle s on s.wForeignTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD < 0)
			)
	end
	ELSE BEGIN
		;WITH cteAllForeignTran AS (
		  SELECT eft.RowID, eft.wStartDate, eft.wEndDate, eft.wStatus FROM dbo.eForeignTran AS eft
		  UNION ALL
		  SELECT vft.RowID, vft.wStartDate, vft.wEndDate, vft.wStatus FROM arch.vwForeignTran AS vft
	     ),
		cteAllForeignTranDtl AS (
		  SELECT wMainDailySeqNo, wDate, wForeignTranRID, wStatusForeign, wStatusPlace FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT wMainDailySeqNo, wDate, wForeignTranRID, wStatusForeign, wStatusPlace FROM arch.vwForeignTranDtl AS vftd
	     ),
		cteAllForeignTranSettle AS (
		  SELECT wForeignTranRID, wType, wRealWinLossHKD FROM dbo.eForeignTranSettle AS efts
		  UNION ALL
		  SELECT wForeignTranRID, wType, wRealWinLossHKD FROM arch.vwForeignTranSettle AS vfts
	     ),
		cteForeignTran AS (
			SELECT *, (SELECT ISNULL(MAX(wMainDailySeqNo),0) FROM cteAllForeignTranDtl WHERE wDate=@pTDate) AS wMainDailySeqNoMax
				FROM cteAllForeignTran tt
				WHERE tt.RowID IN 
					(SELECT td.wForeignTranRID
						FROM cteAllForeignTranDtl td
					--	inner join (Select distinct wForeignTranRID from eForeignTranComp Where wForeignCompRID=(Select RowID from mForeignComp Where wMain=1)) tc on tc.wForeignTranRID = td.wForeignTranRID
						GROUP BY td.wForeignTranRID)
		)
		SELECT @sCompStatisticRemark=(
				(SELECT N'太股: 是日交易單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran 
					WHERE cteForeignTran.wStartDate = @pTDate AND cteForeignTran.wStatus !=1) + N'單' + 
						--' (場次: ' + (Select top 1 convert(nvarchar(15), wMainDailySeqNoMax) from cteForeignTran) + '場), ' +
						N' (場次: ' + (SELECT CONVERT(NVARCHAR(15), COUNT(*)) FROM cteAllForeignTranDtl td
					--		inner join (Select distinct wForeignTranRID from eForeignTranComp Where wForeignCompRID=(Select RowID from mForeignComp Where wMain=1)) tc on tc.wForeignTranRID = td.wForeignTranRID
							WHERE NOT (td.wStatusForeign IN (1,9) OR (td.wStatusForeign=2 AND td.wStatusPlace=1)) AND td.wDate = @pTDate) + N'場), ' +
				--(Select '是日取消單數: ' + convert(nvarchar(15), count(*)) from eForeignTranDtl Where isnull(wMainDailySeqNo,0) != 0 
				--		And (wStatusForeign In (1,9) or (wStatusForeign=2 and wStatusPlace=1)) and wDate = @pTDate) + '單, ' +
				(SELECT N'是日結帳單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran WHERE cteForeignTran.wEndDate = @pTDate) + N'單, ' +
				(SELECT N'是日結帳前單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran WHERE cteForeignTran.wStartDate < @pTDate AND cteForeignTran.wEndDate = @pTDate) + N'單, ' +
				(SELECT N'總結帳單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran
					WHERE cteForeignTran.wEndDate IS NOT NULL AND cteForeignTran.wEndDate <= @pTDate) + '單, ' +
				(SELECT N'總交易單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran WHERE cteForeignTran.wStartDate <= @pTDate AND cteForeignTran.wStatus !=1) + N'單, ' +
				(SELECT N'沒結帳單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran 
					WHERE (cteForeignTran.wEndDate IS NULL OR cteForeignTran.wEndDate > @pTDate) AND cteForeignTran.wStartDate = @pTDate AND cteForeignTran.wStatus !=1) + N'單, ' +
				(SELECT N'累積未結單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran
					WHERE (cteForeignTran.wEndDate IS NULL OR cteForeignTran.wEndDate > @pTDate) AND cteForeignTran.wStartDate <= @pTDate AND cteForeignTran.wStatus !=1) + N'單, '  +
				(SELECT N'客戶贏單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran t
					INNER JOIN cteAllForeignTranSettle s ON s.wForeignTranRID=t.RowID AND s.wType ='CUST'
					WHERE t.wEndDate IS NOT NULL AND t.wEndDate = @pTDate AND s.wRealWinLossHKD >= 0) + N'單,' +
				(SELECT N'客戶輸單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteForeignTran t
					INNER JOIN cteAllForeignTranSettle s ON s.wForeignTranRID=t.RowID AND s.wType ='CUST'
					WHERE t.wEndDate IS NOT NULL AND t.wEndDate = @pTDate AND s.wRealWinLossHKD < 0)
			)
	END
	Insert into #sWinLossList (wRptType, wCompStatisticRemark)
		Select '0', @sCompStatisticRemark	
	--------------------------------------------------------------------------------------------------------  	
	
	;WITH cteAllForeignTran AS (
		  SELECT RowID, wRefNo, wAgentCodeIn, wCapital, wRolling, wWinLoss, wGameSiteCode, wCustomerRID FROM dbo.eForeignTran AS eft
		  UNION ALL
		  SELECT RowID, wRefNo, wAgentCodeIn, wCapital, wRolling, wWinLoss, wGameSiteCode, wCustomerRID FROM arch.vwForeignTran AS vft
	),
	cteAllForeignTranSettle AS (
	   SELECT wType, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wCommRate, wSettleExpense, wSettleCashOut, wCustDrink, wSettleCommission,
	   wSettleCurrCode, wFxRate, wSettleRealWinLoss, wSettleRealWinLossDiff, wForeignTranRID FROM dbo.eForeignTranSettle AS efts
	   UNION ALL
	   SELECT wType, wRealWinLossHKD, wRealWinLossDiffHKD, wCommissionDiffHKD, wCommRate, wSettleExpense, wSettleCashOut, wCustDrink, wSettleCommission,
	   wSettleCurrCode, wFxRate, wSettleRealWinLoss, wSettleRealWinLossDiff, wForeignTranRID FROM arch.vwForeignTranSettle AS vfts
	)
	INSERT INTO #sWinLossList
		SELECT
			'D', tmp.wForeignTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, isnull(tmp.wEndDate, tmp.wStartDate), cp.RowID as wForeignCompRID, cp.wGameSiteCName as wCompCName,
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
		FROM #ForeignList tmp
			Inner Join cteAllForeignTran t ON t.RowID = tmp.wForeignTranRID 		
			--Left Join eForeignTranComp oc on oc.wForeignTranRID = t.RowID
			Left Join cteAllForeignTranSettle tsc ON tsc.wForeignTranRID = t.RowID 
				--And tsc.wForeignCompRID = oc.wForeignCompRID 
				And tsc.wType In ('COMP','OVERSEA')
			Left Join cteAllForeignTranSettle ts ON ts.wForeignTranRID = t.RowID   And ts.wType in ('COMP_ALL')
			Left Join dbo.vwForeignGameSite cp on cp.wGameSiteCode = t.wGameSiteCode
			Left JOIN dbo.mAgent a ON a.wAgentCodeIn = t.wAgentCodeIn
			Left JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN dbo.mCustomer mc on mc.RowID = t.wCustomerRID
			Left JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			Left JOIN dbo.mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
		Where 
			(@pForeignCompRID = 0 Or cp.RowID = @pForeignCompRID)
			
-- Select Sum(wRealWinLossHKD) from #sWinLossList;return
-- Select * from #sWinLossList;return;
	IF (Select count(*) From #sWinLossList) > 0 BEGIN
		--------------------------------------------------------------------------------------------------------  
	
		Insert into #sWinLossList (wRptType, wForeignTranRID, wType, wRefNo, wForeignCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD, wExpense, wCashOut,
					wSettleExpense, wSettleCashOut, wCustDrink, wSettleCommission, wSettleFxRate,
					wSettleRealWinLoss_CompAll, wSettleRealWinLoss, wSettleRealWinLoss_Final)
			Select 'S', 0, '', '', wForeignCompRID, wCompCName,			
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
			group by wForeignCompRID, wCompCName
			
		--------------------------------------------------------------------------------------------------------  
		Insert into #sWinLossList (wRptType, wForeignTranRID, wType, wRefNo, wForeignCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD, wExpense, wCashOut,
					wSettleExpense, wSettleCashOut, wCustDrink, wSettleCommission, wSettleFxRate , 
					wSettleRealWinLoss_CompAll, wSettleRealWinLoss, wSettleRealWinLoss_Final)
			Select 'B', 0, '', '', wForeignCompRID, wCompCName,			
				0 as wRealWinLossHKD_CompAll, 0 as wRealWinLossHKD,
				0 as wRealWinLossDiffHKD, 0 as wRealWinLossHKD_Final, 0 as wCommissionDiffHKD, 0 as wExpense, 0 as wCashOut,
				0 as wSettleExpense, 0 as wSettleCashOut, 0 as wCustDrink, 0 as wSettleCommission, 
				0 as wSettleFxRate,
				0 aswSettleRealWinLoss_CompAll, 0 as wSettleRealWinLoss, 0 as wSettleRealWinLoss_Final
			from #sWinLossList Where wForeignCompRID is not null
			group by wForeignCompRID, wCompCName
		--------------------------------------------------------------------------------------------------------  
		INSERT INTO #sWinLossList (wRptType, wForeignTranRID, wType, wRefNo, wForeignCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD, wExpense, wCashOut,
					wSettleExpense, wSettleCashOut, wCustDrink, wSettleCommission, 
					wSettleFxRate ,
					wSettleRealWinLoss_CompAll, wSettleRealWinLoss, wSettleRealWinLoss_Final)
			SELECT 'Z', 0, '', '',  9999999999, '',			
				SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
				SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
				SUM(wCommissionDiffHKD) AS wCommissionDiffHKD, SUM(wExpense) AS wExpense, SUM(wCashOut) AS wCashOut,
				SUM(wSettleExpense) AS wSettleExpense, SUM(wSettleCashOut) AS wSettleCashOut,
				SUM(wCustDrink) AS wCustDrink, SUM(wSettleCommission) AS wSettleCommission,
				MAX(wSettleFxRate) AS wSettleFxRate,
				SUM(wSettleRealWinLoss_CompAll) AS wSettleRealWinLoss_CompAll,
				SUM(wSettleRealWinLoss) AS wSettleRealWinLoss,
				SUM(wSettleRealWinLoss_Final) AS wSettleRealWinLoss_Final
			FROM #sWinLossList 
			WHERE wRptType ='D'
	END	
	--------------------------------------------------------------------------------------------------------  
	SELECT ROW_NUMBER() OVER (ORDER BY w.wForeignCompRID,w.wRptType) AS RowID, * 
		FROM #sWinLossList AS w
		LEFT JOIN dbo.mAgent  AS ma ON w.wAgentCodeIn = ma.wAgentCodeIn
		WHERE @pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp	--20170516 R#30577 加上wLineGrp處理
		ORDER BY w.wForeignCompRID, w.wRptType, w.wEndDate, w.wRefNo

--/* FOR edmx */
/*
	Declare @sWinLossList table
    (
		RowID					bigint, 
		wRptType				NVARCHAR(1) NOT NULL,
		wForeignTranRID			bigint,
		wType					nvarchar(30),
		wRefNo varchar(15),
		wStartDate				datetime,
		wEndDate				datetime,
		wForeignCompRID			bigint,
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

	IF OBJECT_ID('tempdb..#Foreignlist') IS NOT NULL
		DROP TABLE #Foreignlist
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList

END



GO
