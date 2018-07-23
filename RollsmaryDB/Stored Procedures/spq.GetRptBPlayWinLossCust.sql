SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptBPlayWinLossCust]
(
	/*
		版面:報表-->上下數報表-->B數上下數報表
		exec spq.GetRptBPlayWinLossCust 0, '', '01/01/2013', '12/30/2013', 'N', 'S', 2, 0,'','',''
		exec spq.GetRptBPlayWinLossCust 0, '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 0,'','',''
		exec spq.GetRptBPlayWinLossCust 0, '', '01/01/2013', '12/30/2013', 'Y', 'O', 0, 0,'','',''
		exec spq.GetRptBPlayWinLossCust 0, '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 9,'','',''
		exec spq.GetRptBPlayWinLossCust 0, '', '01/01/2013', '12/30/2013', 'N', 'O', 1, 0,'','',''
		exec spq.GetRptBPlayWinLossCust 0, '', '01/01/2013', '12/30/2014', 'Y', 'O', 1, 0,'','',''			
		exec spq.GetRptBPlayWinLossCust 0, '7000015206', '01/01/2013', '12/30/2013', 'Y','S', 0, 0,'','',''
		exec spq.GetRptBPlayWinLossCust 0, '', '09/30/2014', '10/30/2014', 'Y', 'O', 0, 0, 'N','',''
		exec spq.GetRptBPlayWinLossCust 33, '', '2000-01-11 10:50:04', '2016-03-15 18:09:20', 'Y', 'S', 0, 0, 'N','','',''
	*/
	@pCompNo        AS		INT,
	@pAgentCodeIn VARCHAR(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowCompWinLoss AS	VARCHAR(1),		-- Y/N
	@pShowType		AS		VARCHAR(1),		-- O - 未結算, S - 已結算
	@pIntroduceMode AS		INT,				-- 0 - All, 1 - Main Introduce, 2 - Other Introduce (no use now)
	@pBPlayCompRID	AS		BIGINT,
	@pShowCustWinLoss AS    VARCHAR(1) = 'Y',			--Y/N
	@pIsCompSummary AS		VARCHAR(1)='N',
	@pRollTranYearMth AS    VARCHAR(6), -- 新增'月結結算週期'(R#16736 OP#69)
	@pLineGrp       AS      NVARCHAR(10), --2017-05-22 R#30577 加上wLineGrp處理
	@pShowEasyBetBOnly AS		VARCHAR(1) = 'N' -- OP#8377 , B數上下數報表要Exclude 好易投b 
)
AS
BEGIN
	SET NOCOUNT ON		
	Create table #BPlayList
	(	
		wBPlayTranRID			bigint,
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
		wExternalAgentCodeName  nvarchar(100),
		wCapitalCurrCode varchar(3),
		wFxRate					NUMERIC(12,6),
		wGameSite				INT,
		wGameSiteName			nvarchar(30),
		wTableCheckOutAmt		numeric(18, 4) default 0,
        wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,	
		wRatio					numeric(18, 4) default 0,
		wCustCommRate			numeric(18, 4) default 0,
		wExpense				numeric(18, 4) default 0,
		wCashOut				numeric(18, 4) default 0,
		wCapitalType			varchar(15)
	);
    Create table #sWinLossList
    (
		--RowID					bigint,
		wRptType				char(1),
		wSort					smallint,
		wBPlayTranRID			bigint,
		wType					varchar(30),
		wRefNo varchar(20),
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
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
        wCapitalCurrCName		nvarchar(20),
		wFxRate					NUMERIC(12,6),
        wRatio					numeric(18, 4) default 0,
        wGameSite				INT,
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
		wTips					numeric(18, 4) default 0,			--水錢
		wDrinkRate				numeric(18, 4) default 0,			--積分%
		wCustDrink				numeric(18, 4) default 0,			--積分 	
		wSettleCashOut			numeric(18, 4) default 0,			--現金
		wSettleCurrCode varchar(3),						--貨幣
		wSettleFxRate			numeric(12,6) default 0,			--匯率
		wCapitalRealWinLoss		numeric(18, 4) default 0,			--原貨幣客人
		wCapitalRealWinLoss_Comp	numeric(18, 4) default 0,		--原貨幣公司
		wSettleRealWinLoss		numeric(18, 4) default 0,			--客人
		wSettleRealWinLoss_Comp	numeric(18, 4) default 0,			--公司
		wSettleCommission		numeric(18, 4) default 0,			--碼佣
		wSettleCurrCName		nvarchar(20),   --貨幣名稱
		wCapitalType			varchar(15),
		wBPlayAgentCodeIn varchar(14),
		wShareRatio				numeric(18, 4) default 0,
		wMarkerRefNo			nvarchar(max) DEFAULT'',
		wDiffAmt				numeric(18, 4) default 0,			--差額
		wExchangeStatus			CHAR(1),
		wRollTranYearMth        VARCHAR(6)  -- 新增'月結結算週期'(R#16736 OP#69)

    );
	/* FOR edmx */
	/*--
	Declare @sAfterRtnList Table
		(
			wRptType				char(1),
			wSort					smallint,
			wBPlayTranRID			bigint,
			wType					nvarchar(30),
			wRefNo varchar(15),
			wStartDate				datetime,
			wEndDate				datetime,
			wStartDateTime			datetime,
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
			wCapitalCurrCName		nvarchar(20),
			wFxRate					NUMERIC(18, 4),
			wRatio					numeric(18, 4) default 0,
			wGameSite				int,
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
			wSettleCurrCode varchar(3),							--貨幣
			wSettleFxRate			numeric(18, 4) default 0,				--匯率
			wCapitalRealWinLoss		numeric(18, 4) default 0,			--原貨幣客人
			wCapitalRealWinLoss_Comp	numeric(18, 4) default 0,		--原貨幣公司
			wSettleRealWinLoss		numeric(18, 4) default 0,				--客人
			wSettleRealWinLoss_Comp	numeric(18, 4) default 0,				--公司
			wSettleCommission		numeric(18, 4) default 0,				--碼佣
			wSettleCurrCName		nvarchar(20), --貨幣名稱			
			wCapitalType			nvarchar(15),
			wBPlayAgentCodeIn varchar(14),
			wShareRatio				numeric(18, 4) default 0,
			wMarkerRefNo			nvarchar(max) DEFAULT'',
			wDiffAmt				numeric(18, 4) default 0,			--差額
			wExchangeStatus			CHAR(1),
			wRollTranYearMth        VARCHAR(6)  -- 新增'月結結算週期'(R#16736 OP#69)
	);
	SELECT * from @sAfterRtnList;
	return
	*/
	----
	--Declare @sMainCompRID bigint
	--SET @sMainCompRID = isnull((Select RowID from mBPlayComp Where wMain =1),-1)
	--即差咭 Agent
	
	DECLARE @sDiffAgent VARCHAR(50)	
	SELECT @sDiffAgent = msis.wValue FROM dbo.mSettleInstantSet msis WHERE  msis.wType = 'DIFF_CARD'

	declare @sIsMainIntroduce varchar(1)
	SET @sIsMainIntroduce =  ''   -- (CASE WHEN @pIntroduceMode = 0 THEN '' WHEN @pIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = convert(date, @pTDate);
	--------------------------------------------------------------------------------
	/* 	BPlayTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		BPlayTranDtl wBPlayStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */		
	IF ISNULL(@pShowEasyBetBOnly,'N') = 'Y' BEGIN -- OP#8377 , B數上下數報表要Exclude 好易投b
		;With cteAllTelebetTranDtl AS (
			SELECT RowID, wBPlayRefNo, wType FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
			UNION ALL
			SELECT RowID, wBPlayRefNo, wType FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
		)
		, cteAllBPlayTran AS (
		  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus FROM arch.vwBPlayTran AS vbpt
	     )	
		, cteAllBPlayTranDtl AS (
			 SELECT wExternalAgentCodeName, wCapitalCurrCode,wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, 
			 wTableCheckOutAmt, wCommRate, wExpense, wCashOut , wCapitalType, wGameSite, wCapital, wBPlayTranRID, wSeqNo,
			 wStatusPlace, wStatusBPlay, wRolling, wWinLoss FROM dbo.eBPlayTranDtl AS ebptd
			 UNION ALL
			 SELECT wExternalAgentCodeName, wCapitalCurrCode,wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, 
			 wTableCheckOutAmt, wCommRate, wExpense, wCashOut , wCapitalType, wGameSite, wCapital, wBPlayTranRID, wSeqNo,
			 wStatusPlace, wStatusBPlay, wRolling, wWinLoss FROM arch.vwBPlayTranDtl AS vbptd
	     )	
		, cteTelBPlay as 
		(
			Select DISTINCT ttd.wBPlayRefNo
				From cteAllTelebetTranDtl ttd
				Where ttd.wType = 'FUND_IN'
					AND ISNULL(ttd.wBPlayRefNo,'') != ''
		)
		, cteBPlay as (
			Select p.RowID as wBPlayTranRID, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, '' as wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
					dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
					pd.wGameSite, l.wTitle as wGameSiteName, pde.wTableCheckOutAmt, pde.wCapital, 0 as wRatio, pd.wCommRate, pd.wExpense, pd.wCashOut , pd.wCapitalType
				From cteAllBPlayTran p
					INNER JOIN cteTelBPlay tb ON tb.wBPlayRefNo = p.wRefNo
					Left Join cteAllBPlayTranDtl pd on pd.wBPlayTranRID= p.RowID And pd.wSeqNo = 1				-- first Tran
					Left Join cteAllBPlayTranDtl pde on pde.wBPlayTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
					LEFT JOIN (Select * from dbo.vwOperateGameSite) l ON pd.wGameSite = CAST(l.wCode AS INT)
					LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = p.wAgentCodeIn
				Where (@pAgentCodeIn = '' OR @pAgentCodeIn = p.wAgentCodeIn)
					AND (p.wCompNo = @pCompNo OR @pCompNo = 0)				
					And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
						 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
					AND (@pLineGrp = ''  OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-22 R#30577 加上wLineGrp處理
		)
		,cteBPlay_TranNeed as (
			Select distinct c.wBPlayTranRID 
				From cteBPlay c
					Left Join dbo.vwOperateGameSite tc on tc.wCode = c.wGameSite
				Where (@pBPlayCompRID = 0 Or tc.RowID  = @pBPlayCompRID)
					And (@sIsMainIntroduce='' Or (c.wIsMainIntroduce = @sIsMainIntroduce))
		)
		,cteBPlay_MainComp as (
			Select o.* from cteBPlay o
					Where o.wBPlayTranRID In (Select cteBPlay_TranNeed.wBPlayTranRID From cteBPlay_TranNeed)			
		)
		INSERT INTO #BPlayList
			SELECT t.wBPlayTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
					t.wGameSite, t.wGameSiteName,max(isnull(t.wTableCheckOutAmt,0)), max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), max(t.wRatio), max(t.wCommRate), SUM(td.wExpense), SUM(td.wCashOut), t.wCapitalType
				FROM cteBPlay_MainComp t
					Left Join cteAllBPlayTranDtl td on td.wBPlayTranRID  = t.wBPlayTranRID
				Where 
					((@pShowType = 'O' And Not ((td.wStatusBPlay  ='4' And td.wStatusPlace ='2') Or td.wStatusBPlay ='9')) Or
					 (@pShowType = 'S' And td.wStatusBPlay = '11'))  -- 已結算
				GROUP BY t.wBPlayTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName, t.wCapitalType
	END
	ELSE IF ISNULL(@pShowEasyBetBOnly,'N') = 'N' BEGIN
		;With cteAllTelebetTranDtl AS (
			SELECT RowID, wBPlayRefNo, wType FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
			UNION ALL
			SELECT RowID, wBPlayRefNo, wType FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
		), cteAllBPlayTran AS (
		  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus FROM arch.vwBPlayTran AS vbpt
	     )	
		, cteAllBPlayTranDtl AS (
			 SELECT wExternalAgentCodeName, wCapitalCurrCode,wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, 
			 wTableCheckOutAmt, wCommRate, wExpense, wCashOut , wCapitalType, wGameSite, wCapital, wBPlayTranRID, wSeqNo,
			 wStatusPlace, wStatusBPlay, wRolling, wWinLoss FROM dbo.eBPlayTranDtl AS ebptd
			 UNION ALL
			 SELECT wExternalAgentCodeName, wCapitalCurrCode,wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, 
			 wTableCheckOutAmt, wCommRate, wExpense, wCashOut , wCapitalType, wGameSite, wCapital, wBPlayTranRID, wSeqNo,
			 wStatusPlace, wStatusBPlay, wRolling, wWinLoss FROM arch.vwBPlayTranDtl AS vbptd
	     )
		, cteTelBPlay as
		(
			Select DISTINCT ttd.wBPlayRefNo
				From cteAllTelebetTranDtl ttd
				Where ttd.wType = 'FUND_IN'
					AND ISNULL(ttd.wBPlayRefNo,'') != ''
		)
		, cteBPlay as (
			Select p.RowID as wBPlayTranRID, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, '' as wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
					dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
					pd.wGameSite, l.wTitle as wGameSiteName, pde.wTableCheckOutAmt, pde.wCapital, 0 as wRatio, pd.wCommRate, pd.wExpense, pd.wCashOut , pd.wCapitalType
				From cteAllBPlayTran p
					Left Join cteAllBPlayTranDtl pd on pd.wBPlayTranRID= p.RowID And pd.wSeqNo = 1				-- first Tran
					Left Join cteAllBPlayTranDtl pde on pde.wBPlayTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
					LEFT JOIN (Select * from dbo.vwOperateGameSite) l ON pd.wGameSite = CAST(l.wCode AS INT)
					LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = p.wAgentCodeIn
				Where (@pAgentCodeIn = '' OR @pAgentCodeIn = p.wAgentCodeIn)
					AND (p.wCompNo = @pCompNo OR @pCompNo = 0)				
					And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
						 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
					AND (@pLineGrp = ''  OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-22 R#30577 加上wLineGrp處理
					AND NOT EXISTS (SELECT 1 from cteTelBPlay tb where tb.wBPlayRefNo = p.wRefNo)
		)
		,cteBPlay_TranNeed as (
			Select distinct c.wBPlayTranRID 
				From cteBPlay c
					Left Join dbo.vwOperateGameSite tc on tc.wCode = c.wGameSite
				Where (@pBPlayCompRID = 0 Or tc.RowID  = @pBPlayCompRID)
					And (@sIsMainIntroduce='' Or (c.wIsMainIntroduce = @sIsMainIntroduce))
		)
		,cteBPlay_MainComp as (
			Select o.* from cteBPlay o
					Where o.wBPlayTranRID In (Select cteBPlay_TranNeed.wBPlayTranRID From cteBPlay_TranNeed)			
		)
		INSERT INTO #BPlayList
			SELECT t.wBPlayTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
					t.wGameSite, t.wGameSiteName,max(isnull(t.wTableCheckOutAmt,0)), max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), max(t.wRatio), max(t.wCommRate), SUM(td.wExpense), SUM(td.wCashOut), t.wCapitalType
				FROM cteBPlay_MainComp t
					Left Join cteAllBPlayTranDtl td on td.wBPlayTranRID  = t.wBPlayTranRID
				Where 
					((@pShowType = 'O' And Not ((td.wStatusBPlay  ='4' And td.wStatusPlace ='2') Or td.wStatusBPlay ='9')) Or
					 (@pShowType = 'S' And td.wStatusBPlay = '11'))  -- 已結算
				GROUP BY t.wBPlayTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName, t.wCapitalType
	END
 --Select * from #BPlayList;return;
	--------------------------------------------------------------------------------	
		;With cteAllBPlayTran AS (
		  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus FROM arch.vwBPlayTran AS vbpt
	     ),
		cteAllIOUTran AS (
		  SELECT wBPlayRefNo, wRefNo, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wBPlayRefNo, wRefNo, wTranType FROM arch.vwIOUTran AS vit
		)
		SELECT iou.wBPlayRefNo,iou.wRefNo
		INTO #iou
		FROM #BPlayList bl
		INNER JOIN cteAllBPlayTran ebt ON bl.wBPlayTranRID = ebt.RowID
		INNER JOIN (SELECT wBPlayRefNo,wRefNo FROM cteAllIOUTran cait WHERE wTranType IN ('CIO','IO','SO') AND ISNULL(wBPlayRefNo,'')!='' GROUP BY wBPlayRefNo,wRefNo)
		iou ON iou.wBPlayRefNo = ebt.wRefNo
		GROUP BY iou.wBPlayRefNo,iou.wRefNo

	-- Company Win/Loss
	IF (@pShowCompWinLoss = 'Y') BEGIN	
		--- Company Win/Loos
		With cteAllBPlayTran AS (
		  SELECT wRefNo, wAgentCodeIn, RowID, wCustomerRID FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT wRefNo, wAgentCodeIn, RowID, wCustomerRID FROM arch.vwBPlayTran AS vbpt
	     ),
		cteAllBPlayTranSettle AS (
		  SELECT wType, wParticipantName, wCommissionDiffHKD, wCapitalCommission, wRealWinLossHKD, wRealWinLossDiffHKD, wExchangeDiffHKD, 
		  wCommRate, wCapitalCashOut, wCapitalTips, wDrinkRate, wCustDrink, wSettleCashOut, wSettleCurrCode, wCapitalRealWinLoss, wSettleRealWinLoss, 
		  wSettleCommission, wBPlayAgentCodeIn, wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT wType, wParticipantName, wCommissionDiffHKD, wCapitalCommission, wRealWinLossHKD, wRealWinLossDiffHKD, wExchangeDiffHKD, 
		  wCommRate, wCapitalCashOut, wCapitalTips, wDrinkRate, wCustDrink, wSettleCashOut, wSettleCurrCode, wCapitalRealWinLoss, wSettleRealWinLoss, 
		  wSettleCommission, wBPlayAgentCodeIn, wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID FROM arch.vwBPlayTranSettle AS vbpts
		),
		cteAllBPlayTranAgent
	     AS (
		  SELECT wRatio, wShareRatio, wBPlayTranRID, wAgentCodeIn, wParticipantName FROM dbo.eBPlayTranAgent AS ebpta
		  UNION ALL
		  SELECT wRatio, wShareRatio, wBPlayTranRID, wAgentCodeIn, wParticipantName FROM arch.vwBPlayTranAgent AS vbpta
	     ),
		cteAllChipTran AS (
			SELECT RowID, wAgentCodeIn, wRefNo, wTranType, wCashChip FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wRefNo, wTranType, wCashChip FROM arch.vwChipTran AS vct WITH (nolock) 
		)
		INSERT INTO #sWinLossList
			SELECT
				'D', 2 as wSortType, 
				tmp.wBPlayTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime ,@pBPlayCompRID as wBPlayCompRID, 
				CASE WHEN tsc.wParticipantName = '' THEN a2.wAgentCode_Display ELSE tsc.wParticipantName END as wCompCName,
				'' as wIntroducer, a1.wAgentCode_Display, a1.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
				(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
				tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, 
				isnull(bpa.wRatio,0) as wRatio,	
				tmp.wGameSite, tmp.wGameSiteName,
				tmp.wTableCheckOutAmt, tmp.wCapital, tmp.wRolling, tmp.wWinLoss,ISNULL(tsce.wCapitalCommission,tsc.wCapitalCommission) as wCommission, 0 as wRealWinLossHKD, (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) as wRealWinLossHKD_Comp,
				tsc.wCommissionDiffHKD, tsc.wExchangeDiffHKD, tsc.wCommRate, '' as wRemark, '' as wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut,	tsc.wCapitalTips,			
				tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
				0 as wSettleFxRate, 
				0 as wCapitalRealWinLoss,
				tsc.wCapitalRealWinLoss as wCapitalRealWinLoss_Comp,
				0 as wSettleRealWinLoss,
				tsc.wSettleRealWinLoss as wSettleRealWinLoss_Comp, 
				--(tsc.wSettleRealWinLoss+ tsc.wSettleRealWinLossDiff) as wSettleRealWinLoss_Comp, 
				tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName, tmp.wCapitalType, tsc.wBPlayAgentCodeIn,
				isnull(bpa.wShareRatio,0) as wShareRatio,	
				ISNULL((SELECT marker.wRefNo + ',' From
								(Select Bl2.wRefNo as wRefNo
									FROM #iou  Bl2
									WHERE Bl2.wBPlayRefNo= t.wRefNo
								
								) as marker
								GROUP BY marker.wRefNo
								ORDER BY marker.wRefNo
								FOR XML PATH('')), '') AS wMarkerRefNo,
				isnull(ect.wDiffAmt,0) as wDiffAmt,
				CASE WHEN tsce.wSettleInstantTranNo IS NULL THEN 'N' ELSE 'Y' END AS wExchangeStatus,
				tsce.wRollTranYearMth 	 	 
			FROM #BPlayList tmp
				Inner Join cteAllBPlayTran t ON t.RowID = tmp.wBPlayTranRID 				
				Left Join cteAllBPlayTranSettle tsc ON tsc.wBPlayTranRID  = t.RowID And tsc.wType In ('COMP','OVERSEA')
				LEFT JOIN cteAllBPlayTranSettle tsce ON tsce.wBPlayTranRID = t.RowID AND tsce.wType = 'MTHCOMM' and tsce.wBPlayAgentCodeIn = t.wAgentCodeIn --原AGENT
				Left JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				Left JOIN dbo.mAgent a2 ON a2.wAgentCodeIn = tsc.wBPlayAgentCodeIn
				LEFT JOIN dbo.mCustomer mc on mc.RowID = t.wCustomerRID
				Left JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
				Left JOIN dbo.mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
				Left JOIN cteAllBPlayTranAgent bpa ON t.RowID = bpa.wBPlayTranRID And tsc.wBPlayAgentCodeIn = bpa.wAgentCodeIn And tsc.wParticipantName = bpa.wParticipantName
				LEFT JOIN (SELECT ect.wRefNo,sum(ect.wCashChip * CASE WHEN ect.wTranType = 'CS' THEN 1 ELSE -1 END) AS wDiffAmt FROM cteAllChipTran ect WHERE ect.wAgentCodeIn  = @sDiffAgent AND ISNULL(ect.wRefNo,'') != '' GROUP BY ect.wRefNo) AS ect ON t.wRefNo = ect.wRefNo
			WHERE (tsce.wRollTranYearMth = @pRollTranYearMth OR ISNULL(@pRollTranYearMth, '') = '')

		--上線佣差AGENT-------------------------------------------------------
		;With cteAllBPlayTran AS (
		  SELECT wRefNo, wAgentCodeIn, RowID, wCustomerRID FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT wRefNo, wAgentCodeIn, RowID, wCustomerRID FROM arch.vwBPlayTran AS vbpt
	     ),
		cteAllBPlayTranSettle AS (
		  SELECT wType, wCapitalCommission, wCommissionDiffHKD, wExchangeDiffHKD, wCommRate, wDrinkRate, wCustDrink, wSettleCashOut, 
		  wSettleCurrCode, wCapitalCashOut, wCapitalTips, wCapitalRealWinLoss, wSettleRealWinLoss, wSettleCommission, wBPlayAgentCodeIn,
		  wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT wType, wCapitalCommission, wCommissionDiffHKD, wExchangeDiffHKD, wCommRate, wDrinkRate, wCustDrink, wSettleCashOut, 
		  wSettleCurrCode, wCapitalCashOut, wCapitalTips, wCapitalRealWinLoss, wSettleRealWinLoss, wSettleCommission, wBPlayAgentCodeIn,
		  wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID FROM arch.vwBPlayTranSettle AS vbpts
		)
		INSERT INTO #sWinLossList
			SELECT
				'E', 2 as wSortType, 
				tmp.wBPlayTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime ,@pBPlayCompRID as wBPlayCompRID, 
				a1.wAgentCode_Display as wCompCName,
				'' as wIntroducer, a2.wAgentCode_Display, a2.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
				(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
				tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, 
				0 as wRatio,	
				tmp.wGameSite, tmp.wGameSiteName,
				0 AS wTableCheckOutAmt, 0 AS wCapital, 0 AS wRolling, 0 AS wWinLoss, tsc.wCapitalCommission AS wCommission, 0 as wRealWinLossHKD, 0 AS wRealWinLossHKD_Comp,
				tsc.wCommissionDiffHKD, tsc.wExchangeDiffHKD, tsc.wCommRate, '' as wRemark, '' as wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut,	tsc.wCapitalTips,			
				tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
				0 as wSettleFxRate, 
				0 as wCapitalRealWinLoss,
				tsc.wCapitalRealWinLoss * -1 as wCapitalRealWinLoss_Comp,
				0 as wSettleRealWinLoss,
				tsc.wSettleRealWinLoss * -1 as wSettleRealWinLoss_Comp, 
				--(tsc.wSettleRealWinLoss+ tsc.wSettleRealWinLossDiff) as wSettleRealWinLoss_Comp, 
				tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName, tmp.wCapitalType, tsc.wBPlayAgentCodeIn,
				0 wShareRatio,	
				'' AS wMarkerRefNo,
				0 as wDiffAmt,
				CASE WHEN tsc.wSettleInstantTranNo IS NULL THEN 'N' ELSE 'Y' END AS wExchangeStatus,
				tsc.wRollTranYearMth 	 	 
			FROM #BPlayList tmp
				Inner Join cteAllBPlayTran t ON t.RowID = tmp.wBPlayTranRID 				
				LEFT JOIN cteAllBPlayTranSettle tsc ON tsc.wBPlayTranRID = t.RowID AND tsc.wType = 'MTHCOMM' and tsc.wBPlayAgentCodeIn != t.wAgentCodeIn 
				Left JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = tsc.wBPlayAgentCodeIn
				Left JOIN dbo.mAgent a2 ON a2.wAgentCodeIn = t.wAgentCodeIn
				LEFT JOIN dbo.mCustomer mc on mc.RowID = t.wCustomerRID
				Left JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
				Left JOIN dbo.mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
			WHERE (tsc.wRollTranYearMth = @pRollTranYearMth OR ISNULL(@pRollTranYearMth, '') = '')

			IF @pIsCompSummary ='Y'
			BEGIN 
				DELETE FROM #sWinLossList WHERE wAgentCodeIn<>wBPlayAgentCodeIn
			END
	END
	-------	

	-- Customer Win/Loss
	if @pIsCompSummary ='N'
	BEGIN
	With cteAllBPlayTran AS (
		  SELECT wRefNo, wAgentCodeIn, wCustomerRID, wCustExtName, RowID FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT wRefNo, wAgentCodeIn, wCustomerRID, wCustExtName, RowID FROM arch.vwBPlayTran AS vbpt
	     ),
		cteAllBPlayTranSettle AS (
		  SELECT wType, wCapitalCommission, wCommissionDiffHKD, wExchangeDiffHKD, wCommRate, wDrinkRate, wCustDrink, wSettleCashOut, 
		  wSettleCurrCode, wCapitalCashOut, wCapitalTips, wCapitalRealWinLoss, wSettleRealWinLoss, wSettleCommission, wBPlayAgentCodeIn,
		  wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID, wRatio, wRealWinLossHKD, wRealWinLossDiffHKD, wRemark, wFxRate FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT wType, wCapitalCommission, wCommissionDiffHKD, wExchangeDiffHKD, wCommRate, wDrinkRate, wCustDrink, wSettleCashOut, 
		  wSettleCurrCode, wCapitalCashOut, wCapitalTips, wCapitalRealWinLoss, wSettleRealWinLoss, wSettleCommission, wBPlayAgentCodeIn,
		  wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID, wRatio, wRealWinLossHKD, wRealWinLossDiffHKD, wRemark, wFxRate FROM arch.vwBPlayTranSettle AS vbpts
		),
		cteAllChipTran AS (
			SELECT RowID, wAgentCodeIn, wRefNo, wCashChip, wTranType FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wRefNo, wCashChip, wTranType FROM arch.vwChipTran AS vct WITH (nolock) 
		)
	INSERT INTO #sWinLossList
		SELECT
			'D', 1 as wSortType, 
			tmp.wBPlayTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, null as wBPlayCompRID, '' as wCompCName,
			'' as wIntroducer, a1.wAgentCode_Display, a1.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, 
			(CASE WHEN t.wCustomerRID is null or t.wCustomerRID =0 THEN t.wCustExtName ELSE mc.wCustCName END) as wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate,
			CASE WHEN tsc.wType = 'CUST' THEN tsc.wRatio ELSE 0 END as wRatio, 
			tmp.wGameSite, tmp.wGameSiteName,
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wTableCheckOutAmt END, 
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wCapital END,  
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wRolling END, 
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wWinLoss END,
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE ISNULL(tsce.wCapitalCommission,tsc.wCapitalCommission) END,			
			isnull((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) as wRealWinLossHKD, 0 as wRealWinLossHKD_Comp,
			0 as wCommissionDiffHKD, 0 as wExchangeDiffHKD, 
			CASE WHEN tsc.wType in ('CUST_CASH','CUST_TIPS') THEN 0 ELSE tmp.wCustCommRate END,
			tsc.wRemark as wRemark, '' as wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut, tsc.wCapitalTips,
			tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
			abs(tsc.wFxRate) as wSettleFxRate, 
			CASE WHEN tsc.wType in ('CUST_TIPS','CUST_CASH') THEN 0 ELSE tsc.wCapitalRealWinLoss END as wCapitalRealWinLoss,
			0 as wCapitalRealWinLoss_Comp,
			CASE WHEN tsc.wType in ('CUST_TIPS') THEN 0 ELSE tsc.wSettleRealWinLoss * CASE WHEN tsc.wType in ('CUST_CASH') THEN -1 ELSE 1 END END as wSettleRealWinLoss,
			CASE WHEN tsc.wType not in ('CUST_CASH') THEN 0 ELSE tsc.wSettleRealWinLoss END as wSettleRealWinLoss_Comp,
			tsc.wSettleCommission, cuSettle.wCName as wSettleCurrCName, tmp.wCapitalType, tsc.wBPlayAgentCodeIn,
			0 as wShareRatio,
			ISNULL((SELECT marker.wRefNo + ',' From
								(Select Bl2.wRefNo as wRefNo
									FROM #iou  Bl2
									WHERE Bl2.wBPlayRefNo= t.wRefNo
								
								) as marker
								GROUP BY marker.wRefNo
								ORDER BY marker.wRefNo
								FOR XML PATH('')), '') AS wMarkerRefNo,
			isnull(ect.wDiffAmt,0) as wDiffAmt	,
			CASE WHEN tsce.wSettleInstantTranNo IS NULL THEN 'N' ELSE 'Y' END AS wExchangeStatus,
			tsce.wRollTranYearMth	 
		FROM #BPlayList tmp
			Inner Join cteAllBPlayTran t ON t.RowID = tmp.wBPlayTranRID 
			Left Join cteAllBPlayTranSettle tsc ON tsc.wBPlayTranRID  = t.RowID  --And tsc.wType in ('CUST', 'CUST_CASH') 
			LEFT JOIN cteAllBPlayTranSettle tsce ON tsce.wBPlayTranRID = t.RowID AND tsce.wType = 'MTHCOMM' and tsce.wBPlayAgentCodeIn = t.wAgentCodeIn --原AGENT
			Left JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN dbo.mCustomer mc on mc.RowID = t.wCustomerRID
			Left JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			Left JOIN dbo.mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
			LEFT JOIN (SELECT ect.wRefNo,sum(ect.wCashChip * CASE WHEN ect.wTranType = 'CS' THEN 1 ELSE -1 END) AS wDiffAmt FROM cteAllChipTran ect WHERE ect.wAgentCodeIn  = @sDiffAgent AND ISNULL(ect.wRefNo,'') != '' GROUP BY ect.wRefNo) AS ect ON t.wRefNo = ect.wRefNo
			where ( (@pShowCustWinLoss = 'Y') AND tsc.wType in ('CUST', 'CUST_CASH') ) OR ( (@pShowCustWinLoss = 'N') AND tsc.wType in ('CUST_CASH') ) AND
			      (tsce.wRollTranYearMth = @pRollTranYearMth OR ISNULL(@pRollTranYearMth, '') = '')
	
	-- Add Bal. of Expense in Settle Tran
	;With cteAllBPlayTran AS (
		  SELECT wRefNo, wAgentCodeIn, RowID, wCustomerRID FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT wRefNo, wAgentCodeIn, RowID, wCustomerRID FROM arch.vwBPlayTran AS vbpt
	     ),
		cteAllBPlayTranSettle AS (
		  SELECT wType, wRealWinLossHKD, wRealWinLossDiffHKD, wRemark, wCapitalCashOut, wCapitalTips, wDrinkRate, wCustDrink, wSettleCashOut,
		  wSettleCurrCode, wFxRate, wCapitalRealWinLoss, wSettleRealWinLoss, wSettleCommission, wBPlayAgentCodeIn, wSettleInstantTranNo, wRollTranYearMth
		  wRefNo, wRollTranYearMth FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT wType, wRealWinLossHKD, wRealWinLossDiffHKD, wRemark, wCapitalCashOut, wCapitalTips, wDrinkRate, wCustDrink, wSettleCashOut,
		  wSettleCurrCode, wFxRate, wCapitalRealWinLoss, wSettleRealWinLoss, wSettleCommission, wBPlayAgentCodeIn, wSettleInstantTranNo, wRollTranYearMth
		  wRefNo, wRollTranYearMth FROM arch.vwBPlayTranSettle AS vbpts
		)
	INSERT INTO #sWinLossList 
		SELECT
			'D', 1 AS wSortType, 
			tmp.wBPlayTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, NULL AS wBPlayCompRID, '' AS wCompCName,
			'' AS wIntroducer, a1.wAgentCode_Display, a1.wCName AS wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn IS NULL THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) AS wAgentCName, mc.wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, tmp.wRatio, tmp.wGameSite, tmp.wGameSiteName,
			tmp.wTableCheckOutAmt, tmp.wCapital, tmp.wRolling, tmp.wWinLoss,0 AS wCommission, ISNULL((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) AS wRealWinLossHKD, 0 AS wRealWinLossHKD_Comp,
			0 AS wCommissionDiffHKD, 0 AS wExchangeDiffHKD, tmp.wCustCommRate, tsc.wRemark AS wRemark, '' AS wStatisticRemark, tmp.wExpense, tsc.wCapitalCashOut, tsc.wCapitalTips,
			tsc.wDrinkRate,	tsc.wCustDrink,	tsc.wSettleCashOut,	tsc.wSettleCurrCode, 
			ABS(tsc.wFxRate) AS wSettleFxRate,
			tsc.wCapitalRealWinLoss,
			tsc.wCapitalRealWinLoss * -1 AS wCapitalRealWinLoss_Comp, 
			tsc.wSettleRealWinLoss,
			tsc.wSettleRealWinLoss AS wSettleRealWinLoss_Comp, tsc.wSettleCommission, cuSettle.wCName AS wSettleCurrCName, tmp.wCapitalType	, tsc.wBPlayAgentCodeIn,
			0 AS wShareRatio,
			'' AS wMarkerRefNo,
			0 AS wDiffAmt,
			CASE WHEN tsce.wSettleInstantTranNo IS NULL THEN 'N' ELSE 'Y' END AS wExchangeStatus,
			tsce.wRollTranYearMth	 	 
		FROM #BPlayList tmp
			INNER JOIN cteAllBPlayTran t ON t.RowID = tmp.wBPlayTranRID 
			LEFT JOIN cteAllBPlayTranSettle tsc ON tsc.wRefNo = t.wRefNo AND tsc.wType='CUST_EXP'
			LEFT JOIN cteAllBPlayTranSettle tsce ON tsce.wRefNo = t.wRefNo AND tsce.wType = 'MTHCOMM' and tsce.wBPlayAgentCodeIn = t.wAgentCodeIn --原AGENT
			LEFT JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN dbo.mCustomer mc ON mc.RowID = t.wCustomerRID
			LEFT JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			LEFT JOIN dbo.mCurrency cuSettle ON cuSettle.wCurrCode = tsc.wSettleCurrCode 
		WHERE tsc.wType='CUST_EXP' 
			AND CAST(tmp.wBPlayTranRID AS VARCHAR) IN
					(SELECT CAST(MAX(wBPlayTranRID) AS VARCHAR) FROM #BPlayList  )
			AND (tsce.wRollTranYearMth = @pRollTranYearMth OR ISNULL(@pRollTranYearMth, '') = '')
	END
--------------Summary--------------
-- Select Sum(wRealWinLossHKD) from #sWinLossList
--  Select * from #sWinLossList;return;
	IF (SELECT COUNT(*) FROM #sWinLossList) > 0 BEGIN
		---------------------------------------------------------------------------------------------------
		------Header
		if @pIsCompSummary ='N'
		begin
		Insert into #sWinLossList (wRefNo,wRptType, wCustCName, wBPlayTranRID, wIntroducerCode_Display, wIntroducerCName, wGameSite, wGameSiteName  )
			select distinct m.wRefNo,'B', '', min(m.wBPlayTranRID), m.wIntroducerCode_Display, m.wIntroducerCName, m.wGameSite , m.wGameSiteName 
				from #sWinLossList m
				INNER JOIN #BPlayList f on f.wBPlayTranRID =m.wBPlayTranRID  
				where m.wRptType = 'D'			
				GROUP BY m.wIntroducerCode_Display, m.wIntroducerCName , m.wGameSite , m.wGameSiteName, m.wRefNo
				--GROUP BY wBPlayTranRID, wIntroducerCode_Display, wIntroducerCName , wGameSite , wGameSiteName 
				--GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName, wBPlayTranRID 
		end
		ELSE
		BEGIN
		  INSERT INTO #sWinLossList (wRefNo,wRptType, wCustCName, wBPlayTranRID, wIntroducerCode_Display, wIntroducerCName, wGameSite, wGameSiteName, wAgentCodeIn  )
			SELECT '' AS wRefNo,'B', '', MIN(m.wBPlayTranRID), m.wIntroducerCode_Display, m.wIntroducerCName, NULL AS wGameSite , '' AS wGameSiteName, MAX(m.wAgentCodeIn) 
				FROM #sWinLossList m
				INNER JOIN #BPlayList f ON f.wBPlayTranRID =m.wBPlayTranRID  
				WHERE m.wRptType = 'D'			
				GROUP BY m.wIntroducerCode_Display, m.wIntroducerCName

		END

		update #sWinLossList set wCustCName=null where wRptType ='B'
		-----------------------------------------------------------------------------------------------------
		--------RefNo Summary
		IF @pIsCompSummary ='N'
		begin
		INSERT INTO #sWinLossList (wRptType, wCustCName, wBPlayTranRID, wIntroducerCode_Display, wIntroducerCName, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
									wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wExpense,
									wSettleCurrCode,  
									wCapitalRealWinLoss, wCapitalRealWinLoss_Comp, 									
									wSettleRealWinLoss,	wSettleRealWinLoss_Comp)
			SELECT 'S', '', max(m.wBPlayTranRID), m.wIntroducerCode_Display, m.wIntroducerCName, 
					isnull(SUM(m.wRealWinLossHKD),0), isnull(tmp.wCapital,0), isnull(tmp.wRolling,0), isnull(tmp.wWinLoss,0), isnull(sum(m.wRealWinLossHKD_Comp),0), 
					isnull(sum(m.wCommissionDiffHKD_Comp),0), isnull(Sum(m.wExchangeDiffHKD_Comp),0), isnull(SUM(tmp.wExpense),0),
					max(m.wSettleCurrCode), 
					isnull(sum(m.wCapitalRealWinLoss),0), isnull(sum(m.wCapitalRealWinLoss_Comp),0),
					isnull(sum(m.wSettleRealWinLoss),0), isnull(sum(m.wSettleRealWinLoss_Comp),0)
				FROM #sWinLossList m 
				INNER JOIN #BPlayList tmp ON m.wBPlayTranRID = tmp.wBPlayTranRID
				GROUP BY m.wIntroducerCode_Display, m.wIntroducerCName,tmp.wCapital, tmp.wRolling, tmp.wWinLoss
				--GROUP BY m.wBPlayTranRID, wIntroducerCode_Display, wIntroducerCName
				--GROUP BY wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName
		end
		ELSE
		BEGIN
			INSERT INTO #sWinLossList (wRptType, wCustCName, wBPlayTranRID, wIntroducerCode_Display, wIntroducerCName, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
									wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wExpense,
									wSettleCurrCode,  
									wCapitalRealWinLoss, wCapitalRealWinLoss_Comp, 									
									wSettleRealWinLoss,	wSettleRealWinLoss_Comp, wCommission, wAgentCodeIn)
			SELECT 'S', '', MAX(m.wBPlayTranRID), m.wIntroducerCode_Display, m.wIntroducerCName, 
					ISNULL(SUM(m.wRealWinLossHKD),0), ISNULL(SUM(m.wCapital),0) AS wCapital, ISNULL(SUM(m.wRolling),0) AS wRolling , ISNULL(SUM(m.wWinLoss),0) AS wWinLoss, 
					ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
					ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0), ISNULL(SUM(tmp.wExpense),0),
					MAX(m.wSettleCurrCode), 
					ISNULL(SUM(m.wCapitalRealWinLoss),0), ISNULL(SUM(m.wCapitalRealWinLoss_Comp),0),
					ISNULL(SUM(m.wSettleRealWinLoss),0), ISNULL(SUM(m.wSettleRealWinLoss_Comp),0), ISNULL(SUM(m.wCommission),0), MAX(m.wAgentCodeIn)
				FROM #sWinLossList m 
				INNER JOIN #BPlayList tmp ON m.wBPlayTranRID = tmp.wBPlayTranRID	
				GROUP BY m.wIntroducerCode_Display, m.wIntroducerCName
		END
		UPDATE #sWinLossList SET wCustCName=NULL WHERE wRptType ='S'
		-----------------------------------------------------------------------------------------------------
		-------Total Summary
		INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
						wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wExpense, wCashOut,
						wDrinkRate,	wCustDrink,	wSettleCashOut, wSettleCurrCode, wSettleFxRate, 
						wCapitalRealWinLoss, wCapitalRealWinLoss_Comp,
						wSettleRealWinLoss,	wSettleRealWinLoss_Comp, wSettleCommission)
			SELECT 'Z', 'Z', ISNULL(SUM(m.wRealWinLossHKD),0), ISNULL(SUM(m.wCapital),0), ISNULL(SUM(m.wRolling),0), ISNULL(SUM(m.wWinLoss),0), ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
					ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0), ISNULL(SUM(m.wExpense),0),ISNULL(SUM(m.wCashOut),0),
					ISNULL(SUM(m.wDrinkRate),0), ISNULL(SUM(m.wCustDrink),0),	ISNULL(SUM(m.wSettleCashOut),0), NULL AS wSettleCurrCode, NULL AS wSettleFxRate,
					ISNULL(SUM(m.wCapitalRealWinLoss),0), ISNULL(SUM(m.wCapitalRealWinLoss_Comp),0), 
					ISNULL(SUM(m.wSettleRealWinLoss),0), ISNULL(SUM(m.wSettleRealWinLoss_Comp),0), ISNULL(SUM(m.wSettleCommission),0)
				FROM #sWinLossList m 
				WHERE m.wRptType ='S'
	END
	UPDATE  #sWinLossList SET wIntroducerCodeIn =NULL WHERE wIntroducerCodeIn <>'Z'
	
	--Update 上線佣差----------------------------------------------------
	UPDATE #sWinLossList SET wRptType = 'D' WHERE wRptType = 'E'
	------------------------------------------------------

	IF @pIsCompSummary='N'	  
		SELECT * FROM #sWinLossList ORDER BY wIntroducerCodeIn, wBPlayTranRID, wRptType, wEndDate, wStartDateTime, wRefNo, wSort, wType	
	ELSE
		SELECT * FROM #sWinLossList ORDER BY wIntroducerCodeIn, wAgentCodein,  wRptType, wBPlayTranRID, wEndDate, wStartDateTime, wRefNo, wSort, wType	
	
	IF OBJECT_ID('tempdb..#BPlayList') IS NOT NULL
    DROP TABLE #BPlayList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
    DROP TABLE #sWinLossList
	IF OBJECT_ID('tempdb..#iou') IS NOT NULL
	DROP TABLE #iou

	--IF EXISTS(SELECT 1 FROM #BPlayList)
	--	DROP TABLE #BPlayList
	--IF EXISTS(SELECT 1 FROM #sWinLossList)
	--	DROP TABLE #sWinLossList
END

GO
