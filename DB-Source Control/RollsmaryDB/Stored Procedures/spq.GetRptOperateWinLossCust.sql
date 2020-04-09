SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptOperateWinLossCust]
(
	/*
		版面:		股東個人交貨月報表,營運客人上下數報表
		Remark:			@ExportExcelReport @ExportPDFReport function

		exec [spq].[GetRptOperateWinLossCust] '7000015206', '01/01/2013', '12/30/2013', 'Y','S', 0,''

		exec [spq].[GetRptOperateWinLossCust] '7000015206', '01/01/2013', '12/30/2013', 'Y','S', 0, 0,''

		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'S', 2, 0,'N'
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 0,'N'
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 9,'N'
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'O', 1, 0,'N'
		exec dbo.spqGetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'O', 1, 0,'N'		
		exec dbo.spqGetRptOperateWinLossCust '7000015206', '01/01/2013', '12/30/2013', 'Y','S', 0, 0,'N'
	*/
	@pAgentCodeIn AS VARCHAR(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowCompWinLoss AS	VARCHAR(1),		-- Y/N
	@pShowType		AS		VARCHAR(1),		-- O - 未結算, S - 已結算
	@pIntroduceMode AS		INT,				-- 0 - All, 1 - Main Introduce, 2 - Other Introduce (no use now)
	@pOperateCompRID	AS		BIGINT,
	@pIncludeInactiveAccount AS			VARCHAR(1)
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
		wCapitalCurrCode varchar(3),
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
		wRefNo        varchar(15),
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
		wOperateCompRID			bigint,
		wCompCName				nvarchar(30),
		wIntroducerCodeIn			varchar(14),
		wIntroducerCode_Display		nvarchar(30),
		wIntroducerCName			nvarchar(30),
		wAgentCodeIn      varchar(14),
		wAgentCode_Display		nvarchar(30),
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),
		wCapitalCurrCode varchar(3),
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
		wPlayType				varchar(10)
    );
	/* FOR edmx */
	
	/*Declare @sAfterRtnList Table
		(
			wRptType				char(1),
			wSort					smallint,
			wOperateTranRID			bigint,
			wType					nvarchar(30),
			wRefNo varchar(15),
			wStartDate				datetime,
			wEndDate				datetime,
			wStartDateTime			datetime,
			wOperateCompRID			bigint,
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
			wPlayType				varchar(10)
	);
	SELECT * from @sAfterRtnList; RETURN;
	--*/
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
	;With cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wStartDate, eot.wEndDate, eot.wCurDateTime, eot.wIsMainIntroduce, eot.wLastSeqNo, eot.wIntroducer, eot.wStatus FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wStartDate, vot.wEndDate, vot.wCurDateTime, vot.wIsMainIntroduce, vot.wLastSeqNo, vot.wIntroducer, vot.wStatus FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranComp AS (
	   SELECT eotc.wOperateTranRID, eotc.wOperateCompRID FROM dbo.eOperateTranComp AS eotc
	--    UNION ALL
	--    SELECT votc.wOperateTranRID, votc.wOperateCompRID FROM arch.vwOperateTranComp AS votc
     ),
	cteAllOperateTranDtl AS (
	   SELECT eotd.wExternalAgentCodeName, eotd.wCapitalCurrCode, eotd.wCapitalFxRate, eotd.wCapitalFxRateDiv, eotd.wCustFxRate, eotd.wCustFxRateDiv, eotd.wGameSite, eotd.wCapital,
	   eotd.wMutiplyPercentage, eotd.wCommRate, eotd.wOperateTranRID, eotd.wStatusOperate, eotd.wSeqNo, eotd.wRolling, eotd.wWinLoss, eotd.wPlayType, eotd.wStatusPlace 
	   FROM dbo.eOperateTranDtl AS eotd
	--    UNION ALL
	--    SELECT votd.wExternalAgentCodeName, votd.wCapitalCurrCode, votd.wCapitalFxRate, votd.wCapitalFxRateDiv, votd.wCustFxRate, votd.wCustFxRateDiv, votd.wGameSite, votd.wCapital,
	--    votd.wMutiplyPercentage, votd.wCommRate, votd.wOperateTranRID, votd.wStatusOperate, votd.wSeqNo, votd.wRolling, votd.wWinLoss, votd.wPlayType, votd.wStatusPlace 
	--    FROM arch.vwOperateTranDtl AS votd
	),
	cteOperate as (
		Select p.RowID as wOperateTranRID, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, p.wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				pd.wGameSite, l.wTitle as wGameSiteName, pde.wCapital, pd.wMutiplyPercentage as wRatio, pd.wCommRate
			From cteAllOperateTran p
				Left Join cteAllOperateTranDtl pd on pd.wOperateTranRID = p.RowID And pd.wStatusOperate <> '9' And pd.wSeqNo = 1				-- first Tran
				Left Join cteAllOperateTranDtl pde on pde.wOperateTranRID = p.RowID And pde.wStatusOperate <> '9' And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
				LEFT JOIN (Select * from  dbo.mLookUp l WHERE l.wType = 'OPERATESITE') l ON pd.wGameSite = l.wCode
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
				Left Join cteAllOperateTranComp tc on tc.wOperateTranRID = c.wOperateTranRID
			Where (@pOperateCompRID = 0 Or tc.wOperateCompRID = @pOperateCompRID)
				And (@sIsMainIntroduce='' Or (c.wIsMainIntroduce = @sIsMainIntroduce))
	)
	,cteOperate_MainComp as (
		Select o.* from cteOperate o
				Where o.wOperateTranRID In (Select cteOperate_TranNeed.wOperateTranRID From cteOperate_TranNeed)			
	)
	INSERT INTO #OperateList
		SELECT t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
				t.wGameSite, t.wGameSiteName, max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), max(t.wRatio), max(t.wCommRate), td.wPlayType
			FROM cteOperate_MainComp t
				Left Join cteAllOperateTranDtl td on td.wOperateTranRID = t.wOperateTranRID
			Where 
				((@pShowType = 'O' And Not ((td.wStatusOperate ='4' And td.wStatusPlace ='2') Or td.wStatusOperate ='9')) Or
				 (@pShowType = 'S' And td.wStatusOperate = '11'))  -- 已結算
			GROUP BY t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName, td.wPlayType
 --Select * from #OperateList;return;
	--------------------------------------------------------------------------------------------------------  
	--- Customer Statistic Info	
	;With cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wStartDate, eot.wEndDate, eot.wLastSeqNo, eot.wIntroducer, eot.wStatus, eot.wIsMainIntroduce FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wStartDate, vot.wEndDate, vot.wLastSeqNo, vot.wIntroducer, vot.wStatus, vot.wIsMainIntroduce FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranDtl AS (
		  SELECT eotd.wStatusOperate, eotd.wStatusPlace, eotd.wDate, eotd.wOperateTranRID FROM dbo.eOperateTranDtl AS eotd
		--   UNION ALL
		--   SELECT votd.wStatusOperate, votd.wStatusPlace, votd.wDate, votd.wOperateTranRID FROM arch.vwOperateTranDtl AS votd
	),
	cteOperateTran as (
		Select distinct ot.RowID as wOperateTranRID from cteAllOperateTran ot
			Where (@sIsMainIntroduce='' Or (ot.wIsMainIntroduce = @sIsMainIntroduce)) And ot.wStatus != 1
	)
	,cteDayPlaySeqCount as (
		Select count(*) as wDayPlaySeqCount from cteAllOperateTranDtl od
			Where Not (od.wStatusOperate In (1,9) or (od.wStatusOperate=2 and od.wStatusPlace=1)) and od.wDate = @pTDate 
				AND od.wOperateTranRID In (Select cteOperateTran.wOperateTranRID From cteOperateTran)
	),
	cteAllOperateTranSettle AS (
	     SELECT eots.wRealWinLossHKD, eots.wOperateTranRID, eots.wType FROM dbo.eOperateTranSettle AS eots
	    --  UNION ALL
	    --  SELECT vots.wRealWinLossHKD, vots.wOperateTranRID, vots.wType FROM arch.vwOperateTranSettle AS vots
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
		From cteAllOperateTran ot
			Left Join cteDayPlaySeqCount cteSeq on 1=1
			Left join cteAllOperateTranSettle s on s.wOperateTranRID=ot.RowID and s.wType ='CUST'
		Where ot.RowID In (Select cteOperateTran.wOperateTranRID From cteOperateTran)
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
				--'總交易單數: ' + convert(nvarchar(15), pc.wTotPlayCount) + N'單, ' +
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
		WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wIntroducer, eot.wAgentCodeIn, eot.wCompCommRate, eot.RowID, eot.wCustomerRID FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wIntroducer, vot.wAgentCodeIn, vot.wCompCommRate, vot.RowID, vot.wCustomerRID FROM arch.vwOperateTran AS vot
		),
		cteAllOperateTranComp AS (
		  SELECT eotc.wRatio, eotc.wOperateTranRID, eotc.wOperateCompRID FROM dbo.eOperateTranComp AS eotc
		--   UNION ALL
		--   SELECT votc.wRatio, votc.wOperateTranRID, votc.wOperateCompRID FROM arch.vwOperateTranComp AS votc
	     ),
		cteAllOperateTranSettle AS (
		    SELECT eots.wRealWinLossHKD, eots.wOperateTranRID, eots.wType, eots.wRealWinLossDiffHKD, eots.wCommissionDiffHKD, eots.wExchangeDiffHKD, eots.wCommRate, eots.wOperateCompRID 
		    FROM dbo.eOperateTranSettle AS eots
		    -- UNION ALL
		    -- SELECT vots.wRealWinLossHKD, vots.wOperateTranRID, vots.wType, vots.wRealWinLossDiffHKD, vots.wCommissionDiffHKD, vots.wExchangeDiffHKD, vots.wCommRate, vots.wOperateCompRID 
		    -- FROM arch.vwOperateTranSettle AS vots
	     )
		INSERT INTO #sWinLossList
			SELECT
				'D', 2 as wSortType, 
				tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime , cp.RowID as wOperateCompRID, cp.wCompCName as wCompCName,
				t.wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
				(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
				tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, oc.wRatio, tmp.wGameSite, tmp.wGameSiteName,
				tmp.wCapital, tmp.wRolling, tmp.wWinLoss, 0 as wRealWinLossHKD, (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) as wRealWinLossHKD_Comp,
				tsc.wCommissionDiffHKD, tsc.wExchangeDiffHKD, isnull(tsc.wCommRate, t.wCompCommRate), '' as wRemark, '' as wStatisticRemark, tmp.wPlayType
			FROM #OperateList tmp
				Inner Join cteAllOperateTran t ON t.RowID = tmp.wOperateTranRID 				
				Left Join cteAllOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
				Left Join cteAllOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
				Left Join cteAllOperateTranComp oc on oc.wOperateTranRID = tsc.wOperateTranRID And oc.wOperateCompRID = tsc.wOperateCompRID						
				Left Join dbo.vwOperateComp cp on cp.RowID = tsc.wOperateCompRID
				Left JOIN dbo.mAgent a ON a.wAgentCodeIn = t.wIntroducer
				Left JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				LEFT JOIN dbo.mCustomer mc on mc.RowID = t.wCustomerRID
				Left JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			WHERE a.wAgentCodeIn IS NOT NULL and (a.wStatus='A' OR @pIncludeInactiveAccount='Y')
			
		END 
		ELSE BEGIN 
		
		WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wIntroducer, eot.wAgentCodeIn, eot.wCompCommRate, eot.RowID, eot.wCustomerRID FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wIntroducer, vot.wAgentCodeIn, vot.wCompCommRate, vot.RowID, vot.wCustomerRID FROM arch.vwOperateTran AS vot
		),
		cteAllOperateTranComp AS (
		  SELECT eotc.wRatio, eotc.wOperateTranRID, eotc.wOperateCompRID FROM dbo.eOperateTranComp AS eotc
		--   UNION ALL
		--   SELECT votc.wRatio, votc.wOperateTranRID, votc.wOperateCompRID FROM arch.vwOperateTranComp AS votc
	     )
		INSERT INTO #sWinLossList
			SELECT
				'D', 2 AS wSortType, 
				tmp.wOperateTranRID,  NULL, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime , cp.RowID AS wOperateCompRID, cp.wCompCName AS wCompCName,
				t.wIntroducer, a.wAgentCode_Display, a.wCName AS wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
				(CASE WHEN t.wAgentCodeIn IS NULL THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) AS wAgentCName, mc.wCustCName, 
				tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, oc.wRatio, tmp.wGameSite, tmp.wGameSiteName,
				tmp.wCapital, tmp.wRolling, tmp.wWinLoss, 0 AS wRealWinLossHKD, 0 AS wRealWinLossHKD_Comp,
				0 ,0 ,  t.wCompCommRate, '' AS wRemark, '' AS wStatisticRemark, tmp.wPlayType
			FROM #OperateList tmp
				INNER JOIN cteAllOperateTran t ON t.RowID = tmp.wOperateTranRID 				
				--Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
				--Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
				LEFT JOIN cteAllOperateTranComp oc ON oc.wOperateTranRID = t.RowID
				LEFT JOIN dbo.vwOperateComp cp ON cp.RowID = oc.wOperateCompRID
				LEFT JOIN dbo.mAgent a ON a.wAgentCodeIn = t.wIntroducer
				LEFT JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				LEFT JOIN dbo.mCustomer mc ON mc.RowID = t.wCustomerRID
				LEFT JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			WHERE a.wAgentCodeIn IS NOT NULL and (a.wStatus='A' OR @pIncludeInactiveAccount='Y')
			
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
	END;
	-------
	-- Customer Win/Loss
	WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wIntroducer, eot.wAgentCodeIn, eot.RowID, eot.wCustomerRID FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wIntroducer, vot.wAgentCodeIn, vot.RowID, vot.wCustomerRID FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranSettle AS (
		  SELECT eots.wRealWinLossHKD, eots.wOperateTranRID, eots.wType, eots.wRealWinLossDiffHKD FROM dbo.eOperateTranSettle AS eots
		--   UNION ALL
		--   SELECT vots.wRealWinLossHKD, vots.wOperateTranRID, vots.wType, vots.wRealWinLossDiffHKD FROM arch.vwOperateTranSettle AS vots
	)
	INSERT INTO #sWinLossList
		SELECT
			'D', 1 AS wSortType, 
			tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, NULL AS wOperateCompRID,  '' AS wCompCName,
			t.wIntroducer, a.wAgentCode_Display, a.wCName AS wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn IS NULL THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) AS wAgentCName, mc.wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, tmp.wRatio, tmp.wGameSite, tmp.wGameSiteName,
			tmp.wCapital, tmp.wRolling, tmp.wWinLoss, ISNULL((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) AS wRealWinLossHKD, 0 AS wRealWinLossHKD_Comp,
			0 AS wCommissionDiffHKD, 0 AS wExchangeDiffHKD, tmp.wCustCommRate, '' AS wRemark, '' AS wStatisticRemark, tmp.wPlayType
		FROM #OperateList tmp
			INNER JOIN cteAllOperateTran t ON t.RowID = tmp.wOperateTranRID 
			LEFT JOIN cteAllOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID AND tsc.wType = 'CUST'				
			LEFT JOIN dbo.mAgent a ON a.wAgentCodeIn = t.wIntroducer
			LEFT JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN dbo.mCustomer mc ON mc.RowID = t.wCustomerRID
			LEFT JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		WHERE a.wAgentCodeIn IS NOT NULL and (a.wStatus='A' OR @pIncludeInactiveAccount='Y')
			--Left Join vwOperateComp cp on cp.RowID = tsc.wOperateCompRID
		

-- Select Sum(wRealWinLossHKD) from #sWinLossList
 -- Select * from #sWinLossList;return;
	IF (SELECT COUNT(*) FROM #sWinLossList) > 0 BEGIN
		---------------------------------------------------------------------------------------------------
		INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName)
			SELECT DISTINCT 'B', m.wIntroducerCodeIn, m.wIntroducerCode_Display, m.wIntroducerCName
				FROM #sWinLossList m 
				WHERE m.wRptType = 'D'			
				GROUP BY m.wIntroducerCodeIn, m.wIntroducerCode_Display, m.wIntroducerCName
		-----------------------------------------------------------------------------------------------------
		INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wIntroducerCode_Display, wIntroducerCName, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
									wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp)
			SELECT 'S', m.wIntroducerCodeIn, m.wIntroducerCode_Display, m.wIntroducerCName, 
					ISNULL(SUM(m.wRealWinLossHKD),0), ISNULL(SUM(tmp.wCapital),0), ISNULL(SUM(tmp.wRolling),0), ISNULL(SUM(tmp.wWinLoss),0), ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
					ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0)
				FROM #sWinLossList m 
				INNER JOIN #OperateList tmp ON m.wOperateTranRID = tmp.wOperateTranRID
				GROUP BY m.wIntroducerCodeIn, m.wIntroducerCode_Display, m.wIntroducerCName
		-----------------------------------------------------------------------------------------------------
		INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, wCapital, wRolling, wWinLoss, 
						wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp)
			SELECT 'Z', 'Z', ISNULL(SUM(m.wRealWinLossHKD),0), ISNULL(SUM(m.wCapital),0), ISNULL(SUM(m.wRolling),0), ISNULL(SUM(m.wWinLoss),0), ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
					ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0)
				FROM #sWinLossList m 
				WHERE m.wRptType ='D'
	END

	SELECT * FROM #sWinLossList ORDER BY wIntroducerCodeIn, wRptType, wEndDate, wStartDateTime, wRefNo, wSort, wType

	IF OBJECT_ID('tempdb..#OperateList') IS NOT NULL
		DROP TABLE #OperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList
END



GO
