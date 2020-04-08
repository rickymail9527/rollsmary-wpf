SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptOperateWinLossCust_Dtl]
(
	/*
		exec dbo.spqGetRptOperateWinLossCust_Dtl '', '03/20/2014', '03/21/2014', 'S', 1
	*/
	@pAgentCodeIn varchar(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowType		AS		varchar(1),		-- O - 未結算, S - 已結算
	@pIntroduceMode AS		int					-- 0 - All, 1 - Main Introduce, 2 - Other Introduce (no use now)
)
AS
BEGIN
	SET NOCOUNT ON
	--DECLARE @OperateList TABLE
	Create table #OperateList
	(	
		wOperateTranRID			bigint,
		wOperateTranDtlRID		bigint,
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
		wCustCommRate			numeric(18, 4) default 0
	);
	--DECLARE @sWinLossList TABLE
    Create table #sWinLossList
    (
		--RowID					bigint,
		wRptType				char(1),
		wSort					smallint,
		wOperateTranRID			bigint,
		wType					varchar(30),
		wRefNo varchar(15),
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
		wStatisticRemark		nvarchar(500)
    );
	/* FOR edmx */
	/*
	Declare @sAfterRtnList Table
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
			wStatisticRemark		nvarchar(500)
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
	;With cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wStartDate, eot.wEndDate, eot.wCurDateTime, eot.wIsMainIntroduce, eot.wLastSeqNo, eot.wIntroducer, eot.wStatus FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wStartDate, vot.wEndDate, vot.wCurDateTime, vot.wIsMainIntroduce, vot.wLastSeqNo, vot.wIntroducer, vot.wStatus FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranComp AS (
	   SELECT eotc.wOperateTranRID FROM dbo.eOperateTranComp AS eotc
	--    UNION ALL
	--    SELECT votc.wOperateTranRID FROM arch.vwOperateTranComp AS votc
     ),
	cteAllOperateTranDtl AS (
	   SELECT eotd.RowID, eotd.wExternalAgentCodeName, eotd.wCapitalCurrCode, eotd.wCapitalFxRate, eotd.wCapitalFxRateDiv, eotd.wCustFxRate, eotd.wCustFxRateDiv, eotd.wGameSite, eotd.wCapital,
	   eotd.wMutiplyPercentage, eotd.wCommRate, eotd.wOperateTranRID, eotd.wStatusOperate, eotd.wSeqNo, eotd.wRolling, eotd.wWinLoss, eotd.wPlayType, eotd.wStatusPlace 
	   FROM dbo.eOperateTranDtl AS eotd
	--    UNION ALL
	--    SELECT votd.RowID, votd.wExternalAgentCodeName, votd.wCapitalCurrCode, votd.wCapitalFxRate, votd.wCapitalFxRateDiv, votd.wCustFxRate, votd.wCustFxRateDiv, votd.wGameSite, votd.wCapital,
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
				And ((@pShowType = 'O' And p.wStatus In ('2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
	)
	,cteOperate_TranNeed as (
		Select distinct c.wOperateTranRID 
			From cteOperate c
				Left Join cteAllOperateTranComp tc on tc.wOperateTranRID = c.wOperateTranRID
			Where (@sIsMainIntroduce='' Or (c.wIsMainIntroduce = @sIsMainIntroduce))
	)
	,cteOperate_MainComp as (
		Select o.* from cteOperate o
				Where o.wOperateTranRID In (Select cteOperate_TranNeed.wOperateTranRID From cteOperate_TranNeed)			
	)
	INSERT INTO #OperateList
		SELECT t.wOperateTranRID, td.RowID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wExternalAgentCodeName, t.wCapitalCurrCode, t.wFxRate, 
				t.wGameSite, t.wGameSiteName, t.wCapital, td.wRolling, td.wWinLoss, t.wRatio, t.wCommRate
			FROM cteOperate_MainComp t
				Left Join cteAllOperateTranDtl td on td.wOperateTranRID = t.wOperateTranRID
			Where 
				((@pShowType = 'O' And Not ((td.wStatusOperate ='4' And td.wStatusPlace ='2') Or td.wStatusOperate ='9')) Or
				 (@pShowType = 'S' And td.wStatusOperate = '11'));  -- 已結算
			---GROUP BY t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName
 
	WITH cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wRefNo, eot.wAgentCodeIn, eot.wIntroducer FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wRefNo, vot.wAgentCodeIn, vot.wIntroducer FROM arch.vwOperateTran AS vot
		),
     cteAllOperateTranDtl AS (
		  SELECT eotd.RowID, eotd.wSeqNo, eotd.wCurDateTime, eotd.wAgentCodeIn, eotd.wExternalAgentCodeName, eotd.wCapital, eotd.wRolling, eotd.wWinLoss, eotd.wStartBy, eotd.wEndBy, eotd.wUpdBy, eotd.wGameSite 
		  FROM dbo.eOperateTranDtl AS eotd
		--   UNION ALL
		--   SELECT votd.RowID, votd.wSeqNo, votd.wCurDateTime, votd.wAgentCodeIn, votd.wExternalAgentCodeName, votd.wCapital, votd.wRolling, votd.wWinLoss, votd.wStartBy, votd.wEndBy, votd.wUpdBy, votd.wGameSite 
		--   FROM arch.vwOperateTranDtl AS votd
	)
	Select t1.wRefNo as N'營運單號', td.wSeqNo as N'局號' , td.wCurDateTime as N'建立日期', l.wTitle as N'場地', 
			(CASE WHEN td.wAgentCodeIn is null THEN td.wExternalAgentCodeName ELSE m.wAgentCode END) as N'戶口號碼',
			(CASE WHEN td.wAgentCodeIn is null THEN td.wExternalAgentCodeName ELSE m.wAgentCode END) as N'戶口', m1.wCName as N'來貨人',
			t.wRatio as N'拖數(%)', td.wCapital/10000 as N'本金(萬)', td.wRolling/10000 as N'轉碼(萬)', td.wWinLoss/10000 as N'上下數(萬)',
			u1.wCName +' ('+u1.wUsrId+')' as N'開場經手人', u2.wCName +' ('+u2.wUsrId+')' as N'離場經手人', 
			u3.wCName +' ('+u3.wUsrId+')' as N'最後更新經手人', u3.wUpdDt as N'最後更近日期'
		from #OperateList t		
		Left Join cteAllOperateTran t1 on t1.RowID = t.wOperateTranRID
		Left Join cteAllOperateTranDtl td on td.RowID = t.wOperateTranDtlRID
		Left Join dbo.mAgent m on m.wAgentCodeIn = t1.wAgentCodeIn
		Left Join dbo.mAgent m1 on m1.wAgentCodeIn = t1.wIntroducer
		Left Join dbo.mUsr u1 on u1.RowID = td.wStartBy
		Left Join dbo.mUsr u2 on u2.RowID = td.wEndBy
		Left Join dbo.mUsr u3 on u3.RowID = td.wUpdBy
		LEFT JOIN (Select * from  dbo.mLookUp l WHERE l.wType = 'OPERATESITE') l ON td.wGameSite = l.wCode
		Order by t1.wRefNo, td.wSeqNo;
	return;
	-------------------------------------------------------------------------------------------------------- 	
	-- Customer Win/Loss
	--INSERT INTO #sWinLossList
	--	SELECT
	--		'D', 1 as wSortType, 
	--		tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime, null as wOperateCompRID, '' as wCompCName,
	--		t.wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
	--		(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
	--		tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, tmp.wRatio, tmp.wGameSite, tmp.wGameSiteName,
	--		tmp.wCapital, tmp.wRolling, tmp.wWinLoss, isnull((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) as wRealWinLossHKD, 0 as wRealWinLossHKD_Comp,
	--		0 as wCommissionDiffHKD, 0 as wExchangeDiffHKD, tmp.wCustCommRate, '' as wRemark, '' as wStatisticRemark
	--	FROM #OperateList tmp
	--		Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 
	--		Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType = 'CUST'				
	--		Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
	--		Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
	--		LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
	--		Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
	--END

	--SELECT * from #sWinLossList ORDER BY wIntroducerCodeIn, wRptType, wEndDate, wStartDateTime, wRefNo, wSort, wType

	IF OBJECT_ID('tempdb..#OperateList') IS NOT NULL
		DROP TABLE #OperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList
END
GO
