SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptFBPlayWinLossComp]
(
	/*
		exec dbo.spqGetRptFBPlayWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'S', 2, 0
		exec dbo.spqGetRptFBPlayWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 0
		exec dbo.spqGetRptFBPlayWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'O', 0, 0
		exec dbo.spqGetRptFBPlayWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 9
		exec dbo.spqGetRptFBPlayWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'O', 1, 0
		exec dbo.spqGetRptFBPlayWinLossCust '', '01/01/2013', '12/30/2014', 'Y', 'O', 1, 0			
		exec dbo.spqGetRptFBPlayWinLossCust '7000015206', '01/01/2013', '12/30/2013', 'Y','S', 0, 0
	*/
	@pAgentCodeIn	AS		VARCHAR(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowCompWinLoss as	varchar(1),		-- Y/N
	@pShowType		AS		varchar(1),		-- O - 未結算, S - 已結算
	@pIntroduceMode AS		int,				-- 0 - All, 1 - Main Introduce, 2 - Other Introduce (no use now)
	@pFBPlayCompRID	AS		BIGINT,
	@pShowCustWinLoss as    varchar(1) = 'Y'			--Y/N
)
AS
BEGIN
	SET NOCOUNT ON		
	--Create table #FBPlayList
	--(	
	--	wFBPlayTranRID			bigint,
	--	wStartDate				datetime,
	--	wEndDate				datetime,
	--	wStartDateTime			datetime,
	--	wExternalAgentCodeName  nvarchar(100),
	--	wCapitalCurrCode		varchar(3),
	--	wFxRate					NUMERIC(18, 4),
	--	wGameSite				INT,
	--	wGameSiteName			nvarchar(30),
	--	wTableCheckOutAmt		numeric(18, 4) default 0,
 --       wCapital				numeric(18, 4) default 0,
 --       wRolling				numeric(18, 4) default 0,
 --       wWinLoss				numeric(18, 4) default 0,	
	--	wRatio					numeric(18, 4) default 0,
	--	wCustCommRate			numeric(18, 4) default 0,
	--	wExpense				numeric(18, 4) default 0,
	--	wCashOut				numeric(18, 4) default 0,
	--	wCapitalType			varchar(15)
	--);
 --   Create table #sWinLossList
 --   (
	--	--RowID					bigint,
	--	wRptType				char(1),
	--	wSort					smallint,
	--	wFBPlayTranRID			bigint,
	--	wType					nvarchar(30),
	--	wRefNo					varchar(20),
	--	wStartDate				datetime,
	--	wEndDate				datetime,
	--	wStartDateTime			datetime,
	--	wFBPlayCompRID			bigint,
	--	wCompCName				nvarchar(30),
	--	wIntroducerCodeIn			VARCHAR(14),
	--	wIntroducerCode_Display		nvarchar(30),
	--	wIntroducerCName			nvarchar(30),
	--	wAgentCodeIn			VARCHAR(14),
	--	wAgentCode_Display		nvarchar(30),
	--	wAgentCName				nvarchar(100),
	--	wCustCName				nvarchar(30),
	--	wCapitalCurrCode		varchar(3),
 --       wCapitalCurrCName		nvarchar(20),
	--	wFxRate					NUMERIC(18, 4),
 --       wRatio					numeric(18, 4) default 0,
 --       wGameSite				INT,
	--	wGameSiteName			nvarchar(30),
	--	wTableCheckOutAmt		numeric(18, 4) default 0,
	--	wCapital				numeric(18, 4) default 0,
 --       wRolling				numeric(18, 4) default 0,
 --       wWinLoss				numeric(18, 4) default 0,
	--	wCommission				numeric(18, 4) default 0,
	--	wRealWinLossHKD			numeric(18, 4) default 0,
	--	wRealWinLossHKD_Comp	numeric(18, 4) default 0,
	--	wCommissionDiffHKD_Comp	numeric(18, 4) default 0,
	--	wExchangeDiffHKD_Comp	numeric(18, 4) default 0,
	--	wCommRate				numeric(18, 4) default 0,
	--	wRemark					nvarchar(200),
	--	wStatisticRemark		nvarchar(500), 
	--	wExpense				numeric(18, 4) default 0,
	--	wCashOut				numeric(18, 4) default 0,
	--	wTips					numeric(18, 4) default 0,			--水錢
	--	wDrinkRate				numeric(18, 4) default 0,			--積分%
	--	wCustDrink				numeric(18, 4) default 0,			--積分 	
	--	wSettleCashOut			numeric(18, 4) default 0,			--現金
	--	wSettleCurrCode			varchar(3),						--貨幣
	--	wSettleFxRate			numeric(18, 4) default 0,			--匯率
	--	wCapitalRealWinLoss		numeric(18, 4) default 0,			--原貨幣客人
	--	wCapitalRealWinLoss_Comp	numeric(18, 4) default 0,		--原貨幣公司
	--	wSettleRealWinLoss		numeric(18, 4) default 0,			--客人
	--	wSettleRealWinLoss_Comp	numeric(18, 4) default 0,			--公司
	--	wSettleCommission		numeric(18, 4) default 0,			--碼佣
	--	wSettleCurrCName		nvarchar(20),   --貨幣名稱
	--	wCapitalType			nvarchar(15),
	--	wFBPlayAgentCodeIn		VARCHAR(18),
	--	wShareRatio				numeric(18, 4) default 0

 --   );
	/* FOR edmx */
	
	Declare @sAfterRtnList Table
		(
			wRptType				char(1),
			wSort					smallint,
			wFBPlayTranRID			bigint,
			wType					nvarchar(30),
			wRefNo					nvarchar(20),
			wStartDate				datetime,
			wEndDate				datetime,
			wStartDateTime			datetime,
			wFBPlayCompRID			bigint,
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
			wFxRate					NUMERIC(12,6),
			wRatio					numeric(18, 4) default 0,
			wGameSite				nvarchar(30),
			wGameSiteName			nvarchar(30),
			wTableCheckOutAmt		numeric(18, 4) default 0,
			wCapital				numeric(18, 4) default 0,
			wRolling				numeric(18, 4) default 0,
			wWinLoss				numeric(18, 4) default 0,
			wCommission				numeric(18, 4) default 0,
			wRealWinLossHKD			numeric(18, 4) default 0,
			wRealWinLossHKD_Comp	numeric(18, 4) default 0,
			wCommissionDiffHKD_Comp	numeric(18, 4) default 0,
			wExchangeDiffHKD_Comp	numeric(18, 4) default 0,
			wCommRate				numeric(18, 4) default 0,
			wRemark					nvarchar(200),
			wStatisticRemark		nvarchar(500),
			wExpense				numeric(18, 4) default 0,
			wCashOut				numeric(18, 4) default 0,
			wTips					numeric(18, 4) default 0,				--水錢
			wDrinkRate				numeric(18, 4) default 0,				--積分%
			wCustDrink				numeric(18, 4) default 0,				--積分 		
			wSettleCashOut			numeric(18, 4) default 0,				--現金
			wSettleCurrCode			nvarchar(5),							--貨幣
			wSettleFxRate			numeric(12,6) default 0,				--匯率
			wCapitalRealWinLoss		numeric(18, 4) default 0,			--原貨幣客人
			wCapitalRealWinLoss_Comp	numeric(18, 4) default 0,		--原貨幣公司
			wSettleRealWinLoss		numeric(18, 4) default 0,				--客人
			wSettleRealWinLoss_Comp	numeric(18, 4) default 0,				--公司
			wSettleCommission		numeric(18, 4) default 0,				--碼佣
			wSettleCurrCName		nvarchar(20), --貨幣名稱			
			wCapitalType			nvarchar(15),
			wFBPlayAgentCodeIn		VARCHAR(18),
			wShareRatio				numeric(18, 4) default 0
	);
	SELECT * from @sAfterRtnList;
	return
	
	----
	--Declare @sMainCompRID bigint
	--SET @sMainCompRID = isnull((Select RowID from mFBPlayComp Where wMain =1),-1)
--	declare @sIsMainIntroduce varchar(1)
--	SET @sIsMainIntroduce =  ''   -- (CASE WHEN @pIntroduceMode = 0 THEN '' WHEN @pIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
--	SET @pFDate = convert(date, @pFDate);
--	SET @pTDate = convert(date, @pTDate);
--	--------------------------------------------------------------------------------
--	/* 	FBPlayTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
--		FBPlayTranDtl wFBPlayStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */		
--	;With cteFBPlay as (
--		Select p.RowID as wFBPlayTranRID, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, '' as wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
--				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
--				pd.wGameSite, l.wTitle as wGameSiteName, pde.wTableCheckOutAmt, pde.wCapital, 0 as wRatio, pd.wCommRate, pd.wExpense, pd.wCashOut , pd.wCapitalType
--			From eFBPlayTran p
--				Left Join eFBPlayTranDtl pd on pd.wFBPlayTranRID= p.RowID And pd.wSeqNo = 1				-- first Tran
--				Left Join eFBPlayTranDtl pde on pde.wFBPlayTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
--				LEFT JOIN (Select * from vwOperateGameSite) l ON pd.wGameSite = l.wCode
--			Where (@pAgentCodeIn = '' OR @pAgentCodeIn = p.wAgentCodeIn)				
--				And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
--					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
--	)
--	,cteFBPlay_TranNeed as (
--		Select distinct c.wFBPlayTranRID 
--			From cteFBPlay c
--				Left Join vwOperateGameSite tc on tc.wCode = CAST(c.wGameSite AS VARCHAR(4))
--			Where (@pFBPlayCompRID = 0 Or tc.RowID  = @pFBPlayCompRID)
--				And (@sIsMainIntroduce='' Or (c.wIsMainIntroduce = @sIsMainIntroduce))
--	)
--	,cteFBPlay_MainComp as (
--		Select o.* from cteFBPlay o
--				Where o.wFBPlayTranRID In (Select wFBPlayTranRID From cteFBPlay_TranNeed)			
--	)
--	INSERT INTO #FBPlayList
--		SELECT t.wFBPlayTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
--				t.wGameSite, t.wGameSiteName,max(isnull(t.wTableCheckOutAmt,0)), max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), max(t.wRatio), max(t.wCommRate), SUM(td.wExpense), SUM(td.wCashOut), t.wCapitalType
--			FROM cteFBPlay_MainComp t
--				Left Join eFBPlayTranDtl td on td.wFBPlayTranRID  = t.wFBPlayTranRID
--			Where 
--				((@pShowType = 'O' And Not ((td.wStatusFBPlay  ='4' And td.wStatusPlace ='2') Or td.wStatusFBPlay ='9')) Or
--				 (@pShowType = 'S' And td.wStatusFBPlay = '11'))  -- 已結算
--			GROUP BY t.wFBPlayTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName, t.wCapitalType

-- --Select * from #FBPlayList;return;
--	--------------------------------------------------------------------------------	
--	-- Company Win/Loss
--	IF (@pShowCompWinLoss = 'Y') BEGIN	
--		--- Company Win/Loos
--		INSERT INTO #sWinLossList
--			SELECT
--				'D', 2 as wSortType, 
--				tmp.wFBPlayTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime ,@pFBPlayCompRID as wFBPlayCompRID, 
--				CASE WHEN tsc.wParticipantName = '' OR tsc.wType = 'MTHCOMM' THEN a2.wAgentCode_Display ELSE tsc.wParticipantName END as wCompCName,
--				'' as wIntroducer, a1.wAgentCode_Display, a1.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
--				(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
--				tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, 
--				isnull(bpa.wRatio,0) as wRatio,	
--				tmp.wGameSite, tmp.wGameSiteName,
--				tmp.wTableCheckOutAmt, tmp.wCapital, tmp.wRolling, 
				
--				CASE WHEN tsc.wParticipantName = N'海外廳' THEN 0 ELSE tmp.wWinLoss END AS wWinLoss,
				
--				tsc.wCapitalCommission as wCommission, 0 as wRealWinLossHKD, (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) as wRealWinLossHKD_Comp,
--				tsc.wCommissionDiffHKD, tsc.wExchangeDiffHKD, tsc.wCommRate, '' as wRemark, '' as wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut,	tsc.wCapitalTips,			
--				tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
--				0 as wSettleFxRate, 
--				0 as wCapitalRealWinLoss,
--				tsc.wCapitalRealWinLoss as wCapitalRealWinLoss_Comp,
--				0 as wSettleRealWinLoss,
--				tsc.wSettleRealWinLoss as wSettleRealWinLoss_Comp, 
--				--(tsc.wSettleRealWinLoss+ tsc.wSettleRealWinLossDiff) as wSettleRealWinLoss_Comp, 
--				tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName, tmp.wCapitalType, tsc.wFBPlayAgentCodeIn,
--				isnull(bpa.wShareRatio,0) as wShareRatio	 						 
--			FROM #FBPlayList tmp
--				Inner Join eFBPlayTran t ON t.RowID = tmp.wFBPlayTranRID 				
--				Left Join eFBPlayTranSettle tsc ON tsc.wFBPlayTranRID  = t.RowID And tsc.wType In ('COMP','OVERSEA','MTHCOMM')
--				Left Join eFBPlayTranSettle ts ON ts.wFBPlayTranRID = t.RowID  And ts.wType = 'COMP_ALL'
--				Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
--				Left JOIN mAgent a2 ON a2.wAgentCodeIn = tsc.wFBPlayAgentCodeIn
--				LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
--				Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
--				Left JOIN mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
--				Left JOIN eFBPlayTranAgent bpa ON t.RowID = bpa.wFBPlayTranRID And tsc.wFBPlayAgentCodeIn = bpa.wAgentCodeIn And tsc.wParticipantName = bpa.wParticipantName

--	END
--	-------	

--	-- Customer Win/Loss
--	INSERT INTO #sWinLossList
--		SELECT
--			'D', 1 as wSortType, 
--			tmp.wFBPlayTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, null as wFBPlayCompRID, '' as wCompCName,
--			'' as wIntroducer, a1.wAgentCode_Display, a1.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
--			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, 
--			(CASE WHEN t.wCustomerRID is null or t.wCustomerRID =0 THEN t.wCustExtName ELSE mc.wCustCName END) as wCustCName, 
--			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate,
--			CASE WHEN tsc.wType = 'CUST' THEN tsc.wRatio ELSE 0 END as wRatio, 
--			tmp.wGameSite, tmp.wGameSiteName,
--			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wTableCheckOutAmt END, 
--			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wCapital END,  
--			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wRolling END, 
--			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wWinLoss END,
--			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tsc.wCapitalCommission END,			
--			isnull((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) as wRealWinLossHKD, 0 as wRealWinLossHKD_Comp,
--			0 as wCommissionDiffHKD, 0 as wExchangeDiffHKD, 
--			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wCustCommRate END,
--			tsc.wRemark as wRemark, '' as wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut, tsc.wCapitalTips,
--			tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
--			abs(tsc.wFxRate) as wSettleFxRate, 
--			CASE WHEN tsc.wType in ('CUST_TIPS','CUST_CASH') THEN 0 ELSE tsc.wCapitalRealWinLoss END as wCapitalRealWinLoss,
--			0 as wCapitalRealWinLoss_Comp,
--			CASE WHEN tsc.wType in ('CUST_TIPS') THEN 0 ELSE tsc.wSettleRealWinLoss * CASE WHEN tsc.wType in ('CUST_CASH') THEN -1 ELSE 1 END END as wSettleRealWinLoss,
--			CASE WHEN tsc.wType not in ('CUST_CASH') THEN 0 ELSE tsc.wSettleRealWinLoss END as wSettleRealWinLoss_Comp,
--			tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName, tmp.wCapitalType, tsc.wFBPlayAgentCodeIn,
--			0 as wShareRatio	 
--		FROM #FBPlayList tmp
--			Inner Join eFBPlayTran t ON t.RowID = tmp.wFBPlayTranRID 
--			Left Join eFBPlayTranSettle tsc ON tsc.wFBPlayTranRID  = t.RowID  --And tsc.wType in ('CUST', 'CUST_CASH') 
--			Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
--			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
--			Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
--			Left JOIN mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
--			where ( (@pShowCustWinLoss = 'Y') AND tsc.wType in ('CUST', 'CUST_CASH') ) OR ( (@pShowCustWinLoss = 'N') AND tsc.wType in ('CUST_CASH') )
	
--	-- Add Bal. of Expense in Settle Tran
--	INSERT INTO #sWinLossList 
--		SELECT
--			'D', 1 as wSortType, 
--			tmp.wFBPlayTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, null as wFBPlayCompRID, '' as wCompCName,
--			'' as wIntroducer, a1.wAgentCode_Display, a1.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
--			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
--			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, tmp.wRatio, tmp.wGameSite, tmp.wGameSiteName,
--			tmp.wTableCheckOutAmt, tmp.wCapital, tmp.wRolling, tmp.wWinLoss,0 as wCommission, isnull((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) as wRealWinLossHKD, 0 as wRealWinLossHKD_Comp,
--			0 as wCommissionDiffHKD, 0 as wExchangeDiffHKD, tmp.wCustCommRate, tsc.wRemark as wRemark, '' as wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut, tsc.wCapitalTips,
--			tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
--			abs(tsc.wFxRate) as wSettleFxRate,
--			tsc.wCapitalRealWinLoss,
--			tsc.wCapitalRealWinLoss * -1 as wCapitalRealWinLoss_Comp, 
--			tsc.wSettleRealWinLoss,
--			tsc.wSettleRealWinLoss as wSettleRealWinLoss_Comp, tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName, tmp.wCapitalType	, tsc.wFBPlayAgentCodeIn,
--			0 as wShareRatio	 
--		FROM #FBPlayList tmp
--			Inner Join eFBPlayTran t ON t.RowID = tmp.wFBPlayTranRID 
--			Left Join eFBPlayTranSettle tsc ON tsc.wRefNo = t.wRefNo And tsc.wType='CUST_EXP'
--			Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
--			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
--			Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
--			Left JOIN mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
--		WHERE tsc.wType='CUST_EXP' 
--			and cast(tmp.wFBPlayTranRID as nvarchar) in
--					(Select cast(max(wFBPlayTranRID) as nvarchar) from #FBPlayList  )

----------------Summary--------------
---- Select Sum(wRealWinLossHKD) from #sWinLossList
----  Select * from #sWinLossList;return;
--	IF (Select count(*) From #sWinLossList) > 0 BEGIN
--		---------------------------------------------------------------------------------------------------
--		------Header
--		Insert into #sWinLossList (wRefNo,wRptType, wCustCName, wFBPlayTranRID, wIntroducerCode_Display, wIntroducerCName, wGameSite, wGameSiteName  )
--			select distinct wRefNo,'B', '', min(m.wFBPlayTranRID), m.wIntroducerCode_Display, m.wIntroducerCName, m.wGameSite , m.wGameSiteName 
--				from #sWinLossList m
--				INNER JOIN #FBPlayList f on f.wFBPlayTranRID =m.wFBPlayTranRID  
--				where wRptType = 'D'			
--				GROUP BY wIntroducerCode_Display, wIntroducerCName , m.wGameSite , m.wGameSiteName, m.wRefNo
--				--GROUP BY wFBPlayTranRID, wIntroducerCode_Display, wIntroducerCName , wGameSite , wGameSiteName 
--				--GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName, wFBPlayTranRID 
--		update #sWinLossList set wCustCName=null where wRptType ='B'
--		-----------------------------------------------------------------------------------------------------
--		--------RefNo Summary
--		INSERT INTO #sWinLossList (wRptType, wCustCName, wFBPlayTranRID, wIntroducerCode_Display, wIntroducerCName, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
--									wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wExpense,
--									wSettleCurrCode,  
--									wCapitalRealWinLoss, wCapitalRealWinLoss_Comp, 									
--									wSettleRealWinLoss,	wSettleRealWinLoss_Comp)
--			SELECT 'S', '', max(m.wFBPlayTranRID), m.wIntroducerCode_Display, m.wIntroducerCName, 
--					isnull(SUM(m.wRealWinLossHKD),0), isnull(tmp.wCapital,0), isnull(tmp.wRolling,0), isnull(tmp.wWinLoss,0), isnull(sum(m.wRealWinLossHKD_Comp),0), 
--					isnull(sum(m.wCommissionDiffHKD_Comp),0), isnull(Sum(m.wExchangeDiffHKD_Comp),0), isnull(SUM(tmp.wExpense),0),
--					max(m.wSettleCurrCode), 
--					isnull(sum(m.wCapitalRealWinLoss),0), isnull(sum(m.wCapitalRealWinLoss_Comp),0),
--					isnull(sum(m.wSettleRealWinLoss),0), isnull(sum(m.wSettleRealWinLoss_Comp),0)
--				FROM #sWinLossList m 
--				INNER JOIN #FBPlayList tmp ON m.wFBPlayTranRID = tmp.wFBPlayTranRID
--				GROUP BY wIntroducerCode_Display, wIntroducerCName,tmp.wCapital, tmp.wRolling, tmp.wWinLoss
--				--GROUP BY m.wFBPlayTranRID, wIntroducerCode_Display, wIntroducerCName
--				--GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName
		
--		update #sWinLossList set wCustCName=null where wRptType ='S'
--		-----------------------------------------------------------------------------------------------------
--		-------Total Summary
--		INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
--						wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wExpense, wCashOut,
--						wDrinkRate,	wCustDrink,	wSettleCashOut, wSettleCurrCode, wSettleFxRate, 
--						wCapitalRealWinLoss, wCapitalRealWinLoss_Comp,
--						wSettleRealWinLoss,	wSettleRealWinLoss_Comp, wSettleCommission)
--			SELECT 'Z', 'Z', isnull(SUM(m.wRealWinLossHKD),0), isnull(SUM(m.wCapital),0), isnull(SUM(m.wRolling),0), isnull(SUM(m.wWinLoss),0), isnull(sum(m.wRealWinLossHKD_Comp),0), 
--					isnull(sum(m.wCommissionDiffHKD_Comp),0), isnull(sum(m.wExchangeDiffHKD_Comp),0), isnull(SUM(m.wExpense),0),isnull(SUM(m.wCashOut),0),
--					isnull(sum(m.wDrinkRate),0), isnull(sum(wCustDrink),0),	isnull(sum(wSettleCashOut),0), null as wSettleCurrCode, null as wSettleFxRate,
--					isnull(sum(m.wCapitalRealWinLoss),0), isnull(sum(m.wCapitalRealWinLoss_Comp),0), 
--					isnull(sum(wSettleRealWinLoss),0), isnull(sum(wSettleRealWinLoss_Comp),0), isnull(sum(wSettleCommission),0)
--				FROM #sWinLossList m 
--				Where wRptType ='S'
--	END
--	update  #sWinLossList set wIntroducerCodeIn =null where wIntroducerCodeIn <>'Z'

--	SELECT * from #sWinLossList ORDER BY wIntroducerCodeIn, wFBPlayTranRID, wRptType, wEndDate, wStartDateTime, wRefNo, wSort, wType

--	if object_id('tempdb..#FBPlayList') is not null
--    drop table #FBPlayList
--	if object_id('tempdb..#sWinLossList') is not null
--    drop table #sWinLossList

	--IF EXISTS(SELECT 1 FROM #FBPlayList)
	--	DROP TABLE #FBPlayList
	--IF EXISTS(SELECT 1 FROM #sWinLossList)
	--	DROP TABLE #sWinLossList
END
GO
