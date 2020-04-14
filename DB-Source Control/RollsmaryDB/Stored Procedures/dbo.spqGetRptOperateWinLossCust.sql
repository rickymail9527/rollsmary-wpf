SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[spqGetRptOperateWinLossCust]
(
	/*
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'S', 2, 0
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 0
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 9
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'O', 1, 0
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2015', 'Y', 'S', 0, 0			
		exec dbo.spqGetRptOperateWinLossCust '7000015206', '01/01/2013', '12/30/2013', 'Y','S', 0, 0
	*/
	@pAgentCodeIn	AS		VARCHAR(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowCompWinLoss as	varchar(1),		-- Y/N
	@pShowType		AS		varchar(1),		-- O - 未結算, S - 已結算
	@pIntroduceMode AS		int,				-- 0 - All, 1 - Main Introduce, 2 - Other Introduce (no use now)
	@pOperateCompRID	AS		BIGINT
)
AS
BEGIN
	SET NOCOUNT ON		
	Create table #OperateList
	(	
		wOperateTranRID			bigint,
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
		wExternalAgentCodeName  nvarchar(100),
		wCapitalCurrCode		varchar(3),
		wFxRate					NUMERIC(12,6),
		wGameSite				varchar(30),
		wGameSiteName			nvarchar(30),
        wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,	
		wRatio					numeric(18, 4) default 0,
		wCustCommRate			numeric(18, 4) default 0,
		wPlayType				varchar(10)
	);
    Create table #sWinLossList
    (
		--RowID					bigint,
		wRptType				char(1),
		wSort					smallint,
		wOperateTranRID			bigint,
		wType					varchar(30),
		wRefNo					varchar(20),
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
		wOperateCompRID			bigint,
		wCompCName				nvarchar(30),
		wIntroducerCodeIn			VARCHAR(14),
		wIntroducerCode_Display		nvarchar(40),
		wIntroducerCName			nvarchar(30),
		wAgentCodeIn			VARCHAR(14),
		wAgentCode_Display		nvarchar(40),
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),
		wCapitalCurrCode		varchar(3),
        wCapitalCurrCName		nvarchar(20),
		wFxRate					NUMERIC(12,6),
        wRatio					numeric(18, 4) default 0,
        wGameSite				varchar(30),
		wGameSiteName			nvarchar(30),
		wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wSettleCurrCode			VARCHAR(3),
		wSettleRealWinLoss		numeric(18, 4) default 0,
		wSettleRealWinLoss_Comp	numeric(18, 4) default 0,
		wSettleCommissionDiff_Comp	numeric(18, 4) default 0,
		wSettleExchangeDiff_Comp	numeric(18, 4) default 0,
		wCommRate				numeric(18, 4) default 0,
		wRemark					nvarchar(200),
		wStatisticRemark		nvarchar(500),
		wPlayType				varchar(10)
    );
	/* FOR edmx */
	/*
	Declare @sAfterRtnList Table
		(
			wRptType				char(1),
			wSort					smallint,
			wOperateTranRID			bigint,
			wType					nvarchar(30),
			wRefNo					nvarchar(20),
			wStartDate				datetime,
			wEndDate				datetime,
			wStartDateTime			datetime,
			wOperateCompRID			bigint,
			wCompCName				nvarchar(30),
			wIntroducerCodeIn			VARCHAR(18),
			wIntroducerCode_Display		nvarchar(30),
			wIntroducerCName			nvarchar(30),
			wAgentCodeIn			VARCHAR(18),
			wAgentCode_Display		nvarchar(30),
			wAgentCName				nvarchar(100),
			wCustCName				nvarchar(30),
			wCapitalCurrCode		nvarchar(5),
			wCapitalCurrCName		nvarchar(20),
			wFxRate					NUMERIC(18, 4),
			wRatio					numeric(18, 4) default 0,
			wGameSite				varchar(30),
			wGameSiteName			nvarchar(30),
			wCapital				numeric(18, 4) default 0,
			wRolling				numeric(18, 4) default 0,
			wWinLoss				numeric(18, 4) default 0,
			wSettleCurrCode			VARCHAR(3),
			wSettleRealWinLoss		numeric(18, 4) default 0,
			wSettleRealWinLoss_Comp	numeric(18, 4) default 0,
			wSettleCommissionDiff_Comp	numeric(18, 4) default 0,
			wSettleExchangeDiff_Comp	numeric(18, 4) default 0,
			wCommRate				numeric(18, 4) default 0,
			wRemark					nvarchar(200),
			wStatisticRemark		nvarchar(500),
			wPlayType				nvarchar(50)
	);
	SELECT * from @sAfterRtnList;
	*/
	----
	--Declare @sMainCompRID bigint
	--SET @sMainCompRID = isnull((Select RowID from mOperateComp Where wMain =1),-1)
	declare @sIsMainIntroduce varchar(1)
	SET @sIsMainIntroduce = (CASE WHEN @pIntroduceMode = 0 THEN '' WHEN @pIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = convert(date, @pTDate);
	--------------------------------------------------------------------------------
	/* 	OperateTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		OperateTranDtl wOperateStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */		
	;With cteOperate as (
		Select p.RowID as wOperateTranRID, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, p.wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				pd.wGameSite, l.wTitle as wGameSiteName, pde.wCapital, pd.wMutiplyPercentage as wRatio, pd.wCommRate
			From eOperateTran p
				Left Join eOperateTranDtl pd on pd.wOperateTranRID = p.RowID And pd.wStatusOperate <> '9' And pd.wSeqNo = 1				-- first Tran
				Left Join eOperateTranDtl pde on pde.wOperateTranRID = p.RowID And pde.wStatusOperate <> '9' And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
				LEFT JOIN (Select * from  mLookUp l WHERE l.wType = 'OPERATESITE') l ON pd.wGameSite = l.wCode
			Where (@pAgentCodeIn = '' OR @pAgentCodeIn = p.wIntroducer)
				And ((@pShowType = 'O' And 
						((p.wStatus In ('2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate) Or
						 (p.wStatus In ('4') And p.wStartDate BETWEEN @pFDate AND @pTDate And p.wEndDate > @pTDate)))
					 Or 
					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate)
					)
	)
	,cteOperate_TranNeed as (
		Select distinct c.wOperateTranRID 
			From cteOperate c
				Left Join eOperateTranComp tc on tc.wOperateTranRID = c.wOperateTranRID
			Where (@pOperateCompRID = 0 Or tc.wOperateCompRID = @pOperateCompRID)
				And (@sIsMainIntroduce='' Or (c.wIsMainIntroduce = @sIsMainIntroduce))
	)
	,cteOperate_MainComp as (
		Select o.* from cteOperate o
				Where o.wOperateTranRID In (Select wOperateTranRID From cteOperate_TranNeed)			
	)
	INSERT INTO #OperateList
		SELECT t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
				t.wGameSite, t.wGameSiteName, max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), max(t.wRatio), max(t.wCommRate), wPlayType
			FROM cteOperate_MainComp t
				Left Join eOperateTranDtl td on td.wOperateTranRID = t.wOperateTranRID
			Where 
				((@pShowType = 'O' And Not ((td.wStatusOperate ='4' And td.wStatusPlace ='2') Or td.wStatusOperate ='9')) Or
				 (@pShowType = 'S' And td.wStatusOperate = '11'))  -- 已結算
			GROUP BY t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName, wPlayType
 --Select * from #OperateList;return;
	--------------------------------------------------------------------------------------------------------  
	--- Customer Statistic Info	
	;With cteOperateTran as (
		Select distinct ot.RowID as wOperateTranRID from eOperateTran ot
			Where (@sIsMainIntroduce='' Or (ot.wIsMainIntroduce = @sIsMainIntroduce)) And ot.wStatus != 1
	)
	,cteDayPlaySeqCount as (
		Select count(*) as wDayPlaySeqCount from eOperateTranDtl od
			Where Not (od.wStatusOperate In (1,9) or (od.wStatusOperate=2 and od.wStatusPlace=1)) and od.wDate = @pTDate 
				AND od.wOperateTranRID In (Select wOperateTranRID From cteOperateTran)
	)
	,cteAgentPlayCount as (
		Select 
			isnull(Sum((CASE WHEN ot.wStartDate = @pTDate THEN 1 ELSE 0 END)),0) as wDayPlayCount,
			isnull(Max(cteSeq.wDayPlaySeqCount), 0) as wDayPlaySeqCount,
			isnull(Sum((CASE WHEN (ot.wEndDate is null or ot.wEndDate > @pTDate) and ot.wStartDate = @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wDayPlayNonSettleCount,
			isnull(Sum((CASE WHEN ot.wStartDate = @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDaySettleCount,
			isnull(Sum((CASE WHEN ot.wStartDate < @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDaySettlePrevCount,
			isnull(Sum((CASE WHEN ot.wStartDate <= @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDayTotSettleCount,
			isnull(Sum((CASE WHEN (ot.wEndDate is null or ot.wEndDate > @pTDate) And ot.wStartDate <= @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wTotNonSettleCount,
			--isnull(Sum((CASE WHEN ot.wStartDate <= @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wTotPlayCount,			
			isnull(Sum((CASE WHEN ot.wEndDate = @pTDate And isnull(s.wRealWinLossHKD,0) >= 0 THEN 1 ELSE 0 END)),0) as wDaySettleWin,
			isnull(Sum((CASE WHEN ot.wEndDate = @pTDate And isnull(s.wRealWinLossHKD,0) <0 THEN 1 ELSE 0 END)),0) as wDaySettleLoss,
			isnull(Sum((CASE WHEN (ot.wEndDate between @pFDate And @pTDate) And isnull(s.wRealWinLossHKD,0) >= 0 THEN 1 ELSE 0 END)),0) as wPeriodSettleWin,
			isnull(Sum((CASE WHEN (ot.wEndDate between @pFDate And @pTDate) And isnull(s.wRealWinLossHKD,0) <0 THEN 1 ELSE 0 END)),0) as wPeriodSettleLoss	
		From eOperateTran ot
			Left Join cteDayPlaySeqCount cteSeq on 1=1
			Left join eOperateTranSettle s on s.wOperateTranRID=ot.RowID and s.wtype ='CUST'
		Where ot.RowID In (Select wOperateTranRID From cteOperateTran)
			And ot.wStatus != 1
	)
	--Select wAgentCodeIn, wDayPlayCount, (wDaySettleCount+wDayPlayNonSettleCount) as wDayPlayCount_A,
	--	   wTotPlayCount, (wTotSettleCount+wTotNonSettleCount) as wTotPlayCount_A,
	--	   wDaySettleCount, (wDaySettleWin+wDaySettleLoss) as wDaySettleCount_A
	--from cteAgentPlayCount
	----------
	--- **** the 累積未結單數 not correct if some record cancelled but have not update header, header status still 4 ****
	Insert into #sWinLossList (wRptType, wSort, wStatisticRemark)
		Select '0', 0 as wSort,
				 wStatisticRemark = (
				--'來貨: ' + (CASE WHEN m.wAgentCodeIn is null THEN '其他' ELSE m.wAgentCode + ' ('+m.wCName +')' END) + ', '+
				N'是日交易單數: ' + convert(nvarchar(15), pc.wDayPlayCount) + N'單' + N' (場次: ' + convert(nvarchar(15), pc.wDayPlaySeqCount) + N'場), ' +
				N'是日結帳單數: ' + convert(nvarchar(15), pc.wDaySettleCount) + N'單, ' +
				N'是日結帳前單數: ' + convert(nvarchar(15), pc.wDaySettlePrevCount) + N'單, ' +
				N'是日總結帳單數: ' + convert(nvarchar(15), pc.wDayTotSettleCount) + N'單, ' +
				--'總交易單數: ' + convert(nvarchar(15), pc.wTotPlayCount) + '單, ' +
				N'沒結帳單數: ' + convert(nvarchar(15), pc.wDayPlayNonSettleCount) + N'單, ' +
				N'累積未結單數: ' + convert(nvarchar(15), pc.wTotNonSettleCount) + N'單, ' +
				N'客戶贏單數: ' + convert(nvarchar(15), pc.wDaySettleWin) + N'單, ' +
				N'客戶輸單數: ' + convert(nvarchar(15), pc.wDaySettleLoss) + N'單, ' +
				N'週期客戶贏單數: ' + convert(nvarchar(15), pc.wPeriodSettleWin) + N'單, ' +
				N'週期客戶輸單數: ' + convert(nvarchar(15), pc.wPeriodSettleLoss) + N'單')
		From cteAgentPlayCount pc
		-- Left Join mAgent m on m.wAgentCodeIn = pc.wAgentCodeIn
		-- Order by m.wSort1, m.wSort2, m.wSort3
--select * from #sWinLossList;return;
	--------------------------------------------------------------------------------	
	-- Company Win/Loss
	IF (@pShowCompWinLoss = 'Y') BEGIN	
		--- Company Win/Loos
		IF @pShowType = 'S' BEGIN
		
		INSERT INTO #sWinLossList
			SELECT
				'D', 2 as wSortType, 
				tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime , cp.RowID as wOperateCompRID, cp.wCompCName as wCompCName,
				t.wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
				(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
				tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, oc.wRatio, tmp.wGameSite, tmp.wGameSiteName,
				tmp.wCapital, tmp.wRolling, tmp.wWinLoss, ISNULL(ts.wSettleCurrCode,tsc.wSettleCurrCode),0 as wSettleRealWinLoss, (tsc.wSettleRealWinLoss + tsc.wSettleRealWinLossDiff) as wSettleRealWinLoss_Comp,
				tsc.wSettleCommissionDiff, tsc.wSettleExchangeDiff, isnull(tsc.wCommRate, t.wCompCommRate), '' as wRemark, '' as wStatisticRemark, tmp.wPlayType
			FROM #OperateList tmp
				Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 				
				Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
				Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
				Left Join eOperateTranComp oc on oc.wOperateTranRID = tsc.wOperateTranRID And oc.wOperateCompRID = tsc.wOperateCompRID						
				Left Join vwOperateComp cp on cp.RowID = tsc.wOperateCompRID
				Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
				Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
				Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		END 
		ELSE BEGIN 
		
		INSERT INTO #sWinLossList
			SELECT
				'D', 2 as wSortType, 
				tmp.wOperateTranRID,  NULL, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime , cp.RowID as wOperateCompRID, cp.wCompCName as wCompCName,
				t.wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
				(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
				tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, oc.wRatio, tmp.wGameSite, tmp.wGameSiteName,
				tmp.wCapital, tmp.wRolling, tmp.wWinLoss,'HKD', 0 as wSettleRealWinLoss, 0 as wSettleRealWinLoss_Comp,
				0 ,0 ,  t.wCompCommRate, '' as wRemark, '' as wStatisticRemark, tmp.wPlayType
			FROM #OperateList tmp
				Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 				
				--Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
				--Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
				Left Join eOperateTranComp oc on oc.wOperateTranRID = t.RowID
				Left Join vwOperateComp cp on cp.RowID = oc.wOperateCompRID
				Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
				Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
				Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		END
			--SELECT
			--	'D', 2 as wSortType, 
			--	tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime , cp.RowID as wOperateCompRID, cp.wCompCName as wCompCName,
			--	t.wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			--	(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
			--	tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, oc.wRatio, tmp.wGameSite, tmp.wGameSiteName,
			--	tmp.wCapital, tmp.wRolling, tmp.wWinLoss, 0 as wRealWinLossHKD, (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) as wRealWinLossHKD_Comp,
			--	tsc.wCommissionDiffHKD, tsc.wExchangeDiffHKD, isnull(tsc.wCommRate, t.wCompCommRate), '' as wRemark, '' as wStatisticRemark
			--FROM #OperateList tmp
			--	Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 				
			--	Left Join eOperateTranComp oc on oc.wOperateTranRID = tmp.wOperateTranRID 					
			--	Left Join vwOperateComp cp on cp.RowID = oc.wOperateCompRID
			--	Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wOperateCompRID = oc.wOperateCompRID	 And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
			--	Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
			--	Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			--	Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			--	LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			--	Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
	END
	-------
	-- Customer Win/Loss
	INSERT INTO #sWinLossList
		SELECT
			'D', 1 as wSortType, 
			tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, null as wOperateCompRID,  '' as wCompCName,
			t.wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, tmp.wRatio, tmp.wGameSite, tmp.wGameSiteName,
			tmp.wCapital, tmp.wRolling, tmp.wWinLoss,tsc.wSettleCurrCode, isnull((tsc.wSettleRealWinLoss + tsc.wSettleRealWinLossDiff),0) as wSettleRealWinLoss, 0 as wSettleRealWinLoss_Comp,
			0 as wSettleCommissionDiff, 0 as wSettleExchangeDiff, tmp.wCustCommRate, '' as wRemark, '' as wStatisticRemark, tmp.wPlayType
		FROM #OperateList tmp
			Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 
			Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType = 'CUST'				
			Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			--Left Join vwOperateComp cp on cp.RowID = tsc.wOperateCompRID


-- Select Sum(wRealWinLossHKD) from #sWinLossList
 -- Select * from #sWinLossList;return;
	IF (Select count(*) From #sWinLossList) > 0 BEGIN
		---------------------------------------------------------------------------------------------------
		Insert into #sWinLossList (wRptType, wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName)
			select distinct 'B', m.wIntroducerCodeIn, m.wIntroducerCode_Display, m.wIntroducerCName
				from #sWinLossList m 
				where wRptType = 'D'			
				GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName
		-----------------------------------------------------------------------------------------------------
		INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName, wSettleCurrCode,wSettleRealWinLoss, wCapital, wRolling, wWinLoss, 
									wSettleRealWinLoss_Comp, wSettleCommissionDiff_Comp, wSettleExchangeDiff_Comp)
			SELECT 'S', m.wIntroducerCodeIn, m.wIntroducerCode_Display, m.wIntroducerCName, m.wSettleCurrCode,
					isnull(SUM(m.wSettleRealWinLoss),0), isnull(SUM(tmp.wCapital),0), isnull(SUM(tmp.wRolling),0), isnull(SUM(tmp.wWinLoss),0), isnull(sum(m.wSettleRealWinLoss_Comp),0), 
					isnull(sum(m.wSettleCommissionDiff_Comp),0), isnull(Sum(m.wSettleExchangeDiff_Comp),0)
				FROM #sWinLossList m 
				INNER JOIN #OperateList tmp ON m.wOperateTranRID = tmp.wOperateTranRID
				GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName,wSettleCurrCode
		-----------------------------------------------------------------------------------------------------
		INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn,wSettleCurrCode, wSettleRealWinLoss, wCapital, wRolling, wWinLoss, 
						wSettleRealWinLoss_Comp, wSettleCommissionDiff_Comp, wSettleExchangeDiff_Comp)
			SELECT 'Z', 'Z', wSettleCurrCode,ISNULL(SUM(m.wSettleRealWinLoss),0), isnull(SUM(m.wCapital),0), isnull(SUM(m.wRolling),0), isnull(SUM(m.wWinLoss),0), isnull(sum(m.wSettleRealWinLoss_Comp),0), 
					isnull(sum(m.wSettleCommissionDiff_Comp),0), isnull(sum(m.wSettleExchangeDiff_Comp),0)
				FROM #sWinLossList m 
				Where wRptType ='D'
				GROUP BY wSettleCurrCode
	END

	SELECT * from #sWinLossList ORDER BY wIntroducerCodeIn, wRptType, wEndDate, wStartDateTime, wRefNo, wSort, wType

	IF OBJECT_ID('tempdb..#OperateList') IS NOT NULL
		DROP TABLE #OperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList
END



GO
