SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptOperateWinLossComp]
(
	/*
		版面:	報表->營運系統-->上/下數報表  報表->營運系統-->股東上/下數報表
		Remark:  @ExportExcelReport  @ExportPDFReport function

		exec  [dbo].[spqGetRptOperateWinLossComp] 'COMP', '0', '', '2014-04-30', '2014-05-30', 'O'
		exec  [dbo].[spqGetRptOperateWinLossComp] 'COMP', '0', '', '2014-04-30', '2014-05-30', 'S'
		exec  [dbo].[spqGetRptOperateWinLossComp] 'COMP', '99999', '', '2013-05-01', '2014-05-30', 'S'
	*/
	@pType			AS		VARCHAR(10),  -- COMP=Company, CUST=Customer, SHARE=ShareHolder(*IS NOT USED*)
	@pOperateCompRID	AS		BIGINT,
	@pAgentCodeIn  AS varchar(14),
	@pFDate			AS		DATETIME2,
	@pTDate			AS		DATETIME2,
	@pShowType		AS		varchar(1)		-- O - 未結算, S - 已結算
)
AS
BEGIN
	SET NOCOUNT ON
	--/*
	Create table #OperateList
	(
		wOperateTranRID			bigint,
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
		wPlayType				varchar(10)		
	);
	Create table #sWinLossList
    (
		--RowID					bigint,
		wRptType				VARCHAR(1) NOT NULL,
		wOperateTranRID			bigint,
		wType					varchar(30),
		wRefNo varchar(15),
		wStartDate				datetime,
		wEndDate				datetime,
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
		wPlayType				varchar(10)
	);
	--/* FOR edmx */
/*
	Declare @sWinLossList table
    (
		RowID					bigint, 
		wRptType				NVARCHAR(1) NOT NULL,
		wOperateTranRID			bigint,
		wType					nvarchar(30),
		wRefNo varchar(15),
		wStartDate				datetime,
		wEndDate				datetime,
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
        wCapitalCurrCName		nvarchar(30),
		wFxRate					NUMERIC(18, 4),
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
		wPlayType				nvarchar(10)
	);
	Select * from @sWinLossList
	return;
*/
	----
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = convert(date, @pTDate);
	--------------------------------------------------------------------------------------------------------
	Declare @sBase int	
	set @sBase = 10000;
	------
	/* 	OperateTran wStatus: 1.設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		OperateTranDtl wOperateStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */	
	With cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wStartDate, eot.wEndDate, eot.wIntroducer, eot.wStatus, eot.wLastSeqNo FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wStartDate, vot.wEndDate, vot.wIntroducer, vot.wStatus, vot.wLastSeqNo FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranDtl AS (
		  SELECT eotd.wExternalAgentCodeName, eotd.wCapitalCurrCode, eotd.wCapitalFxRate, eotd.wCapitalFxRateDiv, eotd.wCustFxRate,
		  eotd.wGameSite, eotd.wCapital, eotd.wCustFxRateDiv, eotd.wPlayType, eotd.wOperateTranRID, eotd.wStatusOperate, eotd.wSeqNo, eotd.wRolling, eotd.wWinLoss, eotd.wStatusPlace
		  FROM dbo.eOperateTranDtl AS eotd
		--   UNION ALL
		--   SELECT votd.wExternalAgentCodeName, votd.wCapitalCurrCode, votd.wCapitalFxRate, votd.wCapitalFxRateDiv, votd.wCustFxRate,
		--   votd.wGameSite, votd.wCapital, votd.wCustFxRateDiv, votd.wPlayType, votd.wOperateTranRID, votd.wStatusOperate, votd.wSeqNo, votd.wRolling, votd.wWinLoss, votd.wStatusPlace
		--   FROM arch.vwOperateTranDtl AS votd
	),
	cteOperate as (
		Select p.RowID as wOperateTranRID, p.wStartDate, p.wEndDate, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				pd.wGameSite, l.wTitle as wGameSiteName, pde.wCapital, pd.wPlayType
			From cteAllOperateTran p
				Left Join cteAllOperateTranDtl pd on pd.wOperateTranRID = p.RowID And pd.wStatusOperate <> '9' And pd.wSeqNo = 1				-- first Tran
				Left Join cteAllOperateTranDtl pde on pde.wOperateTranRID = p.RowID And pde.wStatusOperate <> '9' And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
				LEFT JOIN (Select * from  dbo.mLookUp l WHERE l.wType = 'OPERATESITE') l ON pd.wGameSite = l.wCode
			Where (@pAgentCodeIn = '' OR p.wIntroducer = @pAgentCodeIn)
				And ((@pShowType = 'O' And p.wStatus In ('2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
	)
	INSERT INTO #OperateList
		SELECT t.wOperateTranRID, t.wStartDate, t.wEndDate, max(t.wExternalAgentCodeName), t.wCapitalCurrCode, t.wFxRate, 
				t.wGameSite, t.wGameSiteName, max(isnull(t.wCapital,0)), SUM(td.wRolling), SUM(td.wWinLoss), t.wPlayType
			FROM cteOperate t
				Left Join cteAllOperateTranDtl td on td.wOperateTranRID = t.wOperateTranRID
			Where 
				((@pShowType = 'O' And Not ((td.wStatusOperate ='4' And td.wStatusPlace ='2') Or td.wStatusOperate ='9')) Or
				 (@pShowType = 'S' And td.wStatusOperate = '11'))  -- 已結算
			GROUP BY t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wCapitalCurrCode, t.wFxRate, t.wGameSite, t.wGameSiteName, t.wPlayType					
 --Select * from #OperateList;return;
	--------------------------------------------------------------------------------------------------------  
	--- Company Info
	Declare @sCompStatisticRemark nvarchar(500) = ''
	if (@pTDate <='12/30/2013') BEGIN
		With cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wStartDate, eot.wEndDate, eot.wStatus FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wStartDate, vot.wEndDate, vot.wStatus FROM arch.vwOperateTran AS vot
		),
		cteAllOperateTranDtl AS (
			 SELECT eotd.wStatusOperate, eotd.wStatusPlace, eotd.wDate FROM dbo.eOperateTranDtl AS eotd
			--  UNION ALL
			--  SELECT votd.wStatusOperate, votd.wStatusPlace, votd.wDate FROM arch.vwOperateTranDtl AS votd
		),
		cteAllOperateTranSettle AS (
			SELECT eots.wOperateTranRID, eots.wType, eots.wRealWinLossHKD FROM dbo.eOperateTranSettle AS eots
			-- UNION ALL
			-- SELECT vots.wOperateTranRID, vots.wType, vots.wRealWinLossHKD FROM arch.vwOperateTranSettle AS vots
		)
		Select @sCompStatisticRemark=(
				(Select N'太股: 是日交易單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran Where cteAllOperateTran.wStartDate = @pTDate And cteAllOperateTran.wStatus !=1) + N'單' + 
					N' (場次: ' + (Select convert(nvarchar(15), count(*)) from cteAllOperateTranDtl Where Not (cteAllOperateTranDtl.wStatusOperate In (1,9) or (cteAllOperateTranDtl.wStatusOperate=2 and cteAllOperateTranDtl.wStatusPlace=1)) and cteAllOperateTranDtl.wDate = @pTDate) + N'場), ' +
				(Select N'是日結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran Where cteAllOperateTran.wEndDate = @pTDate) + N'單, ' +
				(Select N'是日結帳前單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran Where cteAllOperateTran.wStartDate < @pTDate And cteAllOperateTran.wEndDate = @pTDate) + N'單, ' +
				(Select N'總結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran 
					Where cteAllOperateTran.wEndDate is not null And cteAllOperateTran.wEndDate <= @pTDate) + N'單, ' +
				(Select N'總交易單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran Where cteAllOperateTran.wStartDate <= @pTDate And cteAllOperateTran.wStatus !=1) + N'單, ' +
				(Select N'沒結帳單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran 
					Where (cteAllOperateTran.wEndDate is null or cteAllOperateTran.wEndDate > @pTDate) and cteAllOperateTran.wStartDate = @pTDate And cteAllOperateTran.wStatus !=1) + N'單, ' +
				(Select N'累積未結單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran
					Where (cteAllOperateTran.wEndDate is null or cteAllOperateTran.wEndDate > @pTDate) And cteAllOperateTran.wStartDate <= @pTDate And cteAllOperateTran.wStatus !=1) + N'單, '  +
				(Select N'客戶贏單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran t
					inner join cteAllOperateTranSettle s on s.wOperateTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD >= 0) + N'單,' +
				(Select N'客戶輸單數: ' + convert(nvarchar(15), count(*)) from cteAllOperateTran t
					inner join cteAllOperateTranSettle s on s.wOperateTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD < 0)
			)
	end
	else begin
		;With cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wStartDate, eot.wStatus, eot.wEndDate FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wStartDate, vot.wStatus, vot.wEndDate FROM arch.vwOperateTran AS vot
		),
		cteAllOperateTranComp AS (
		  SELECT eotc.wOperateTranRID, eotc.wOperateCompRID FROM dbo.eOperateTranComp AS eotc
		--   UNION ALL
		--   SELECT votc.wOperateTranRID, votc.wOperateCompRID FROM arch.vwOperateTranComp AS votc
	     ),
		cteAllOperateTranDtl AS (
			 SELECT eotd.wMainDailySeqNo, eotd.wOperateTranRID, eotd.wDate, eotd.wStatusOperate, eotd.wStatusPlace FROM dbo.eOperateTranDtl AS eotd
			--  UNION ALL
			--  SELECT votd.wMainDailySeqNo, votd.wOperateTranRID, votd.wDate, votd.wStatusOperate, votd.wStatusPlace FROM arch.vwOperateTranDtl AS votd
		),
		cteOperateTran as (
			Select *, (Select isnull(Max(cteAllOperateTranDtl.wMainDailySeqNo),0) from cteAllOperateTranDtl Where cteAllOperateTranDtl.wDate=@pTDate) as wMainDailySeqNoMax
				From cteAllOperateTran tt
				Where tt.RowID In 
					(Select td.wOperateTranRID
						From cteAllOperateTranDtl td
						inner join (Select distinct cteAllOperateTranComp.wOperateTranRID from cteAllOperateTranComp Where cteAllOperateTranComp.wOperateCompRID=(Select RowID from dbo.mOperateComp Where wMain=1)) tc on tc.wOperateTranRID = td.wOperateTranRID
						Group by td.wOperateTranRID)
		),
		cteAllOperateTranSettle AS (
			SELECT eots.wOperateTranRID, eots.wType, eots.wRealWinLossHKD FROM dbo.eOperateTranSettle AS eots
			-- UNION ALL
			-- SELECT vots.wOperateTranRID, vots.wType, vots.wRealWinLossHKD FROM arch.vwOperateTranSettle AS vots
		)
		Select @sCompStatisticRemark=(
				(Select N'太股: 是日交易單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran 
					Where cteOperateTran.wStartDate = @pTDate And cteOperateTran.wStatus !=1) + N'單' + 
						--' (場次: ' + (Select top 1 convert(nvarchar(15), wMainDailySeqNoMax) from cteOperateTran) + N'場), ' +
						N' (場次: ' + (Select convert(nvarchar(15), count(*)) from cteAllOperateTranDtl td
							inner join (Select distinct cteAllOperateTranComp.wOperateTranRID from cteAllOperateTranComp Where cteAllOperateTranComp.wOperateCompRID=(Select RowID from dbo.mOperateComp Where wMain=1)) tc on tc.wOperateTranRID = td.wOperateTranRID
							Where Not (td.wStatusOperate In (1,9) or (td.wStatusOperate=2 and td.wStatusPlace=1)) and td.wDate = @pTDate) + N'場), ' +
				--(Select '是日取消單數: ' + convert(nvarchar(15), count(*)) from eOperateTranDtl Where isnull(wMainDailySeqNo,0) != 0 
				--		And (wStatusOperate In (1,9) or (wStatusOperate=2 and wStatusPlace=1)) and wDate = @pTDate) + N'單, ' +
				(Select N'是日結帳單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran Where cteOperateTran.wEndDate = @pTDate) + N'單, ' +
				(Select N'是日結帳前單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran Where cteOperateTran.wStartDate < @pTDate And cteOperateTran.wEndDate = @pTDate) + N'單, ' +
				(Select N'總結帳單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran
					Where cteOperateTran.wEndDate is not null And cteOperateTran.wEndDate <= @pTDate) + N'單, ' +
				(Select N'總交易單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran Where cteOperateTran.wStartDate <= @pTDate And cteOperateTran.wStatus !=1) + N'單, ' +
				(Select N'沒結帳單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran 
					Where (cteOperateTran.wEndDate is null or cteOperateTran.wEndDate > @pTDate) and cteOperateTran.wStartDate = @pTDate And cteOperateTran.wStatus !=1) + N'單, ' +
				(Select N'累積未結單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran
					Where (cteOperateTran.wEndDate is null or cteOperateTran.wEndDate > @pTDate) And cteOperateTran.wStartDate <= @pTDate And cteOperateTran.wStatus !=1) + N'單, '  +
				(Select N'客戶贏單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran t
					inner join cteAllOperateTranSettle s on s.wOperateTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD >= 0) + N'單,' +
				(Select N'客戶輸單數: ' + convert(nvarchar(15), count(*)) from cteOperateTran t
					inner join cteAllOperateTranSettle s on s.wOperateTranRID=t.RowID and s.wType ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD < 0)
			)
	end
	Insert into #sWinLossList (wRptType, wCompStatisticRemark)
		Select '0', @sCompStatisticRemark	
	--SELECT * FROM #sWinLossList RETURN;
	--------------------------------------------------------------------------------------------------------
	IF @pShowType = 'S' BEGIN
	WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wIntroducer, eot.wAgentCodeIn, eot.wCapitalHKD, eot.wRollingHKD, eot.wWinLossHKD, eot.RowID, eot.wCustomerRID FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wIntroducer, vot.wAgentCodeIn, vot.wCapitalHKD, vot.wRollingHKD, vot.wWinLossHKD, vot.RowID, vot.wCustomerRID FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranComp AS (
	   SELECT eotc.wRatio, eotc.wCommRate, eotc.wOperateTranRID, eotc.wOperateCompRID FROM dbo.eOperateTranComp AS eotc
	--    UNION ALL
	--    SELECT votc.wRatio, votc.wCommRate, votc.wOperateTranRID, votc.wOperateCompRID FROM arch.vwOperateTranComp AS votc
     ),
	cteAllOperateTranSettle AS (
			SELECT eots.wOperateTranRID, eots.wType, eots.wRealWinLossHKD, eots.wRealWinLossDiffHKD, eots.wCommissionDiffHKD, eots.wCommRate, eots.wOperateCompRID FROM dbo.eOperateTranSettle AS eots
			-- UNION ALL
			-- SELECT vots.wOperateTranRID, vots.wType, vots.wRealWinLossHKD, vots.wRealWinLossDiffHKD, vots.wCommissionDiffHKD, vots.wCommRate, vots.wOperateCompRID FROM arch.vwOperateTranSettle AS vots
	)
	INSERT INTO #sWinLossList
		SELECT
			'D', tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wStartDate, isnull(tmp.wEndDate, tmp.wStartDate), cp.RowID as wOperateCompRID, cp.wCompCName as wCompCName,
			t.wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, isnull(oc.wRatio,0), tmp.wGameSite, tmp.wGameSiteName,
			tmp.wCapital, tmp.wRolling, tmp.wWinLoss, t.wCapitalHKD, t.wRollingHKD, t.wWinLossHKD, 
			(ts.wRealWinLossHKD + ts.wRealWinLossDiffHKD) AS wRealWinLossHKD_CompAll,
			tsc.wRealWinLossHKD, tsc.wRealWinLossDiffHKD, (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) as wRealWinLossHKD_Final,
			tsc.wCommissionDiffHKD, isnull(tsc.wCommRate, oc.wCommRate), '' as wRemark, '' as wCompStatisticRemark, tmp.wPlayType
		FROM #OperateList tmp
			Inner Join cteAllOperateTran t ON t.RowID = tmp.wOperateTranRID 		
			Left Join cteAllOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
			Left Join cteAllOperateTranComp oc on oc.wOperateTranRID = t.RowID And oc.wOperateCompRID = tsc.wOperateCompRID
			Left Join cteAllOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
			Left Join dbo.vwOperateComp cp on cp.RowID = tsc.wOperateCompRID
			Left JOIN dbo.mAgent a ON a.wAgentCodeIn = t.wIntroducer
			Left JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN dbo.mCustomer mc on mc.RowID = t.wCustomerRID
			Left JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		Where 
			(@pOperateCompRID = 0 Or tsc.wOperateCompRID = @pOperateCompRID)
			--(@pOperateCompRID = 0 Or oc.wOperateCompRID = @pOperateCompRID)
	END 
	ELSE BEGIN 
	WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wIntroducer, eot.wAgentCodeIn, eot.wCapitalHKD, eot.wRollingHKD, eot.wWinLossHKD, eot.RowID, eot.wCustomerRID FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wIntroducer, vot.wAgentCodeIn, vot.wCapitalHKD, vot.wRollingHKD, vot.wWinLossHKD, vot.RowID, vot.wCustomerRID FROM arch.vwOperateTran AS vot
	),
	cteAllOperateTranComp AS (
	   SELECT eotc.wRatio, eotc.wCommRate, eotc.wOperateTranRID, eotc.wOperateCompRID FROM dbo.eOperateTranComp AS eotc
	--    UNION ALL
	--    SELECT votc.wRatio, votc.wCommRate, votc.wOperateTranRID, votc.wOperateCompRID FROM arch.vwOperateTranComp AS votc
     )
	INSERT INTO #sWinLossList
		SELECT
			'D', tmp.wOperateTranRID, NULL, t.wRefNo, tmp.wStartDate, isnull(tmp.wEndDate, tmp.wStartDate), cp.RowID as wOperateCompRID, cp.wCompCName as wCompCName,
			t.wIntroducer, a.wAgentCode_Display, a.wCName as wAgentCName, t.wAgentCodeIn, a1.wAgentCode_Display, 
			(CASE WHEN t.wAgentCodeIn is null THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) as wAgentCName, mc.wCustCName, 
			tmp.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tmp.wFxRate, isnull(oc.wRatio,0), tmp.wGameSite, tmp.wGameSiteName,
			tmp.wCapital, tmp.wRolling, tmp.wWinLoss, t.wCapitalHKD, t.wRollingHKD, t.wWinLossHKD, 
			0 AS wRealWinLossHKD_CompAll,
			0 AS wRealWinLossHKD, 0 AS wRealWinLossDiffHKD, 0 as wRealWinLossHKD_Final,
			0 AS wCommissionDiffHKD, oc.wCommRate, '' as wRemark, '' as wCompStatisticRemark, tmp.wPlayType
		FROM #OperateList tmp
			Inner Join cteAllOperateTran t ON t.RowID = tmp.wOperateTranRID 		
			Left Join cteAllOperateTranComp oc on oc.wOperateTranRID = t.RowID 
			Left Join dbo.vwOperateComp cp on cp.RowID = oc.wOperateCompRID
			Left JOIN dbo.mAgent a ON a.wAgentCodeIn = t.wIntroducer
			Left JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN dbo.mCustomer mc on mc.RowID = t.wCustomerRID
			Left JOIN dbo.mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		Where 
			(@pOperateCompRID = 0 Or oc.wOperateCompRID = @pOperateCompRID)
	END
-- select * from #OperateList
-- Select Sum(wRealWinLossHKD) from #sWinLossList;return
 --Select * from #sWinLossList;return;

	IF (Select count(*) From #sWinLossList) > 0 BEGIN
		--------------------------------------------------------------------------------------------------------  
		Insert into #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD)
			Select 'S', 0, '', '', wOperateCompRID, wCompCName,	
				sum(wRealWinLossHKD_CompAll) as wRealWinLossHKD_CompAll, sum(wRealWinLossHKD) as wRealWinLossHKD,
				sum(wRealWinLossDiffHKD) as wRealWinLossDiffHKD, sum(wRealWinLossHKD_Final) as wRealWinLossHKD_Final,
				sum(wCommissionDiffHKD) as wCommissionDiffHKD
			from #sWinLossList 
			Where wRptType = 'D'
			group by wOperateCompRID, wCompCName
		--------------------------------------------------------------------------------------------------------  
		Insert into #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD)
			Select 'B', 0, '', '', wOperateCompRID, wCompCName,			
				0 as wRealWinLossHKD_CompAll, 0 as wRealWinLossHKD,
				0 as wRealWinLossDiffHKD, 0 as wRealWinLossHKD_Final, 0 as wCommissionDiffHKD
			from #sWinLossList Where wOperateCompRID is not null
			group by wOperateCompRID, wCompCName
		--------------------------------------------------------------------------------------------------------  
		Insert into #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
					wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD)
			Select 'Z', 0, '', '',  9999999, '',			
				sum(wRealWinLossHKD_CompAll) as wRealWinLossHKD_CompAll, sum(wRealWinLossHKD) as wRealWinLossHKD,
				sum(wRealWinLossDiffHKD) as wRealWinLossDiffHKD, sum(wRealWinLossHKD_Final) as wRealWinLossHKD_Final,
				sum(wCommissionDiffHKD) as wCommissionDiffHKD
			from #sWinLossList 
			Where wRptType ='D'
	END	
	--------------------------------------------------------------------------------------------------------  
	Select ROW_NUMBER() OVER (ORDER BY wOperateCompRID,wRptType) as RowID, * 
		From #sWinLossList
		Order by wOperateCompRID, wRptType, wEndDate, wRefNo
	--	*/


	IF OBJECT_ID('tempdb..#OperateList') IS NOT NULL
		DROP TABLE #OperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList
END


GO
