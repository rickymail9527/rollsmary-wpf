SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetRptOperateWinLossCust]
(
	/*		
		版面:	77. 營運系統-->客人上/下數報表,營運客人上/下數報表
		Remark: 		@ExportPDFReport,@ExportExcelReport  function

		exec spq.GetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'S', 2, 0
		exec spq.GetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 0
		exec spq.GetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 9
		exec spq.GetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'O', 1, 0
		exec spq.GetRptOperateWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'O', 1, 0			
		exec spq.GetRptOperateWinLossCust '',  '01/01/2013', '12/30/2017', 'Y','O','A', 0, 0
	*/
	@pAgentCodeIn AS VARCHAR(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowCompWinLoss AS	VARCHAR(1),		-- Y/N
	@pShowType		AS		VARCHAR(1),		-- O - 未結算, S - 已結算
	@pCurrCodeType	AS		VARCHAR(1),		-- A--不分類; C:按出碼貨幣分類; S:按結算貨幣分類
	@pIntroduceMode AS		INT,				-- 0 - All, 1 - Main Introduce, 2 - Other Introduce (no use now)
	@pOperateCompRID	AS		BIGINT

)
AS
BEGIN
	SET NOCOUNT ON;
	IF @@TRANCOUNT = 0 
		 SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 

	Create table #OperateList
	(	
		wOperateTranRID			bigint,
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
		wExternalAgentCodeName  nvarchar(100),
		wCapitalCurrCode		VARCHAR(3),
		wSettleCurrCode			VARCHAR(3),
		wFxRate					NUMERIC(12,6),
		wGameSite				varchar(30),
		--wGameSiteName			nvarchar(30),
        wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,	
		wRatio					numeric(18, 4) default 0,
		wCustCommRate			numeric(18, 4) default 0,
		wPlayType				varchar(10),
		wSectionNo              INT,
		wOperateTranDtlRID      BIGINT,
		wSeqNo                  INT		
	);
    Create table #sWinLossList
    (
		--RowID					bigint,
		wRptType				char(1),
		wSort					smallint,
		wOperateTranRID			bigint,
		wType					varchar(30),
		wRefNo        varchar(15),
		wSeqNo					INT,
		wSectionNo				INT,
		wStartDate				datetime,
		wEndDate				datetime,
		wStartDateTime			datetime,
		wOperateCompRID			bigint,
		wCompCName				nvarchar(30),
		wIntroducerCodeIn			varchar(14),
		--wIntroducerCode_Display		nvarchar(30),
		--wIntroducerCName			nvarchar(30),
		wAgentCodeIn      varchar(14),
		--wAgentCode_Display		nvarchar(30),
		--wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),
		wCustomerRid            bigint,
		wExternalAgentCodeName  nvarchar(100),
		wCapitalCurrCode        varchar(3),
		wSettleCurrCode			VARCHAR(3),
		 --wSettleCurrCName		nvarchar(20),
        --wCapitalCurrCName		nvarchar(20),		
		wFxRate					NUMERIC(12,6),
        wRatio					numeric(18, 4) default 0,
        wGameSite				varchar(30),
		--wGameSiteName			nvarchar(30),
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
	/*	
	Declare @sAfterRtnList Table
		(
			wRptType				char(1),
			wSort					smallint,
			wOperateTranRID			bigint,
			wType					nvarchar(30),
			wRefNo varchar(15),
			wSeqNo					INT,
			wSectionNo				INT,
			wStartDate				datetime,
			wEndDate				datetime,
			wStartDateTime			datetime,
			wOperateCompRID			bigint,
			wCompCName				nvarchar(30),
			wIntroducerCodeIn			varchar(14),
			--wIntroducerCode_Display		nvarchar(30),
			--wIntroducerCName			nvarchar(30),
			wAgentCodeIn varchar(14),
			--wAgentCode_Display		nvarchar(30),
			--wAgentCName				nvarchar(100),
			wCustCName				nvarchar(30),
			wCustomerRid            bigint,
			wExternalAgentCodeName  nvarchar(100),
			wCapitalCurrCode		varchar(3),
			wSettleCurrCode			VARCHAR(3),
			--wSettleCurrCName		nvarchar(20),
			--wCapitalCurrCName		nvarchar(20),
			wFxRate					NUMERIC(18, 4),
			wRatio					numeric(18, 4) default 0,
			wGameSite				varchar(30),
			--wGameSiteName			nvarchar(30),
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
	SELECT * from @sAfterRtnList;
	RETURN;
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
	--;WITH cteMaxStep AS( --2017-04-13改为显示来货人本金
	--	SELECT otdc.wOperateTranRID,otdc.wSeqNo,otdc.wSectionNo,MAX(otdc.wStep) AS wStep
	--	FROM dbo.eOperateTranDtlCapital otdc
	--	WHERE wType <> 'WINLOSS' --算加彩后的本金
	--	GROUP BY otdc.wOperateTranRID,otdc.wSeqNo,otdc.wSectionNo
	--),cteCapital AS(
	--	SELECT otdc.wOperateTranRID,otdc.wOperateTranDtlRID,otdc.wSeqNo,otdc.wSectionNo,otdc.wCurCapital
	--	FROM dbo.eOperateTranDtlCapital otdc
	--	INNER JOIN cteMaxStep ms ON ms.wOperateTranRID = otdc.wOperateTranRID AND ms.wSeqNo = otdc.wSeqNo AND ms.wSectionNo = otdc.wSectionNo AND ms.wStep = otdc.wStep
	--),
	  --2017-07-15改为显示来货人本金(不算上下數)
	  WITH cteCapital AS(
		SELECT otds.wOperateTranRID,otds.wOperateTranDtlRID,otd.wSeqNo,otds.wSectionNo,otds.wOrgCapital
		FROM dbo.eOperateTranDtlSection otds
		LEFT JOIN dbo.eOperateTranDtl otd ON otds.wOperateTranDtlRID = otd.RowID
      ),cteOperate as (
		Select p.RowID as wOperateTranRID, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, p.wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,pd.wSettleCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				--2017-4-13 OP#8261 凡開左YTA單的營運數, 除左已結算同已取消的,都要在未結算報表出現
				pd.wGameSite, ISNULL(oc.wOrgCapital,pd.wCapital) AS wCapital, pd.wMutiplyPercentage as wRatio, pd.wCommRate, ISNULL(oc.wSectionNo,pd.wLastSectionNo) as wSectionNo, ISNULL(oc.wOperateTranDtlRID,pd.RowID) AS wOperateTranDtlRID, ISNULL(oc.wSeqNo,pd.wSeqNo) AS wSeqNo
				--pd.wGameSite, oc.wCapital AS wCapital, pd.wMutiplyPercentage as wRatio, pd.wCommRate, oc.wSectionNo, oc.wOperateTranDtlRID, oc.wSeqNo
			From eOperateTran p
				Left Join eOperateTranDtl pd on pd.wOperateTranRID = p.RowID And pd.wStatusOperate <> '9' And pd.wSeqNo = 1				-- first Tran
				Left Join cteCapital oc on oc.wOperateTranRID = p.RowID
				--Left Join eOperateTranDtl pde on pde.wOperateTranRID = p.RowID And pde.wStatusOperate <> '9' And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
				--LEFT JOIN (Select * from  mLookUp l WHERE l.wType = 'OPERATESITE') l ON pd.wGameSite = l.wCode
			Where (@pAgentCodeIn = '' OR @pAgentCodeIn = p.wIntroducer)
				And ((@pShowType = 'O' And 
					    --2017-4-13 OP#8261 凡開左YTA單的營運數, 除左已結算同已取消的,都要在未結算報表出現
						((p.wStatus In ('1','2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate) Or
						 (p.wStatus In ('4') And p.wStartDate BETWEEN @pFDate AND @pTDate And p.wEndDate > @pTDate)))
					 Or 
					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate)
					)
	)
	,cteOperate_TranNeed as (
		Select c.wOperateTranRID 
			From cteOperate c
				Left Join eOperateTranComp tc on tc.wOperateTranRID = c.wOperateTranRID
			Where (@pOperateCompRID = 0 Or tc.wOperateCompRID = @pOperateCompRID)
				And (@sIsMainIntroduce='' Or (c.wIsMainIntroduce = @sIsMainIntroduce))
			GROUP BY
				c.wOperateTranRID 
	)
	,cteOperate_MainComp as (
		Select o.* from cteOperate o
				Where o.wOperateTranRID In (Select wOperateTranRID From cteOperate_TranNeed)			
	)
	INSERT INTO #OperateList
		SELECT t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, max(t.wExternalAgentCodeName), t.wCapitalCurrCode,t.wSettleCurrCode, t.wFxRate, 
				t.wGameSite, isnull(t.wCapital,0), ISNULL(otds.wRolling,0), ISNULL(otds.wWinLoss,0), max(t.wRatio), max(t.wCommRate), otd.wPlayType, t.wSectionNo, t.wOperateTranDtlRID, t.wSeqNo
			FROM cteOperate_MainComp t
				LEFT JOIN dbo.eOperateTranDtl otd ON otd.RowID = t.wOperateTranDtlRID
				Left Join dbo.eOperateTranDtlSection otds on otds.wOperateTranRID = t.wOperateTranRID AND otds.wOperateTranDtlRID = t.wOperateTranDtlRID AND otds.wSectionNo = t.wSectionNo
			Where 
				((@pShowType = 'O' And Not ((otd.wStatusOperate ='4' And otd.wStatusPlace ='2') Or otd.wStatusOperate ='9')) Or
				 (@pShowType = 'S' And otd.wStatusOperate = '11'))  -- 已結算
			GROUP BY t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wStartDateTime, t.wCapitalCurrCode,t.wSettleCurrCode, t.wFxRate, t.wGameSite, t.wCapital, 
					 otds.wRolling, otds.wWinLoss, otd.wPlayType, t.wSectionNo, t.wOperateTranDtlRID, t.wSeqNo
 --Select * from #OperateList;return;
	--------------------------------------------------------------------------------------------------------  
	--- Customer Statistic Info	
	;With cteOperateTran as (
		Select 
			ot.RowID as wOperateTranRID 
		FROM eOperateTran ot
		Where (@sIsMainIntroduce='' Or (ot.wIsMainIntroduce = @sIsMainIntroduce)) And ot.wStatus != 1
		GROUP BY
			ot.RowID
	)
	,cteDayPlaySeqCount as (
		Select count(*) as wDayPlaySeqCount,SUM(od.wLastSectionNo) AS wDayPlaySectionCount from eOperateTranDtl od
			Where Not (od.wStatusOperate In (1,9) or (od.wStatusOperate=2 and od.wStatusPlace=1)) and od.wDate = @pTDate 
				AND od.wOperateTranRID In (Select wOperateTranRID From cteOperateTran)
	)
	--,cteOperateList AS (   --2017-07-24 去掉cteOperateList 的原因：fixed 已結算的時候需要看到未結算的單數
	--	SELECT ol.wOperateTranRID FROM #OperateList ol GROUP BY ol.wOperateTranRID
	--)
	,cteAgentPlayCount as (
		Select 
			isnull(Sum((CASE WHEN ot.wStartDate = @pTDate THEN 1 ELSE 0 END)),0) as wDayPlayCount,
			isnull(Max(cteSeq.wDayPlaySeqCount), 0) as wDayPlaySeqCount,
			isnull(Max(cteSeq.wDayPlaySectionCount), 0) as wDayPlaySectionCount,
			isnull(Sum((CASE WHEN (ot.wEndDate is null or ot.wEndDate > @pTDate) and ot.wStartDate = @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wDayPlayNonSettleCount,
			isnull(Sum((CASE WHEN ot.wStartDate = @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDaySettleCount,
			isnull(Sum((CASE WHEN ot.wStartDate < @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDaySettlePrevCount,
			isnull(Sum((CASE WHEN ot.wStartDate <= @pTDate And ot.wEndDate = @pTDate THEN 1 ELSE 0 END)),0) as wDayTotSettleCount,
			isnull(Sum((CASE WHEN (ot.wEndDate is null or ot.wEndDate > @pTDate) And ot.wStartDate <= @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wTotNonSettleCount, --2017-07-24 去掉col.wOperateTranRID IS NOT NULL 的原因：fixed 已結算的時候需要看到未結算的單數
			--isnull(Sum((CASE WHEN ot.wStartDate <= @pTDate And ot.wStatus !=1 THEN 1 ELSE 0 END)),0) as wTotPlayCount,			
			isnull(Sum((CASE WHEN ot.wEndDate = @pTDate And isnull(s.wRealWinLossHKD,0) >= 0 THEN 1 ELSE 0 END)),0) as wDaySettleWin,
			isnull(Sum((CASE WHEN ot.wEndDate = @pTDate And isnull(s.wRealWinLossHKD,0) <0 THEN 1 ELSE 0 END)),0) as wDaySettleLoss,
			isnull(Sum((CASE WHEN (ot.wEndDate between @pFDate And @pTDate) And isnull(s.wRealWinLossHKD,0) >= 0 THEN 1 ELSE 0 END)),0) as wPeriodSettleWin,
			isnull(Sum((CASE WHEN (ot.wEndDate between @pFDate And @pTDate) And isnull(s.wRealWinLossHKD,0) <0 THEN 1 ELSE 0 END)),0) as wPeriodSettleLoss	
		From eOperateTran ot
			INNER JOIN cteOperateTran fil ON ot.RowID = fil.wOperateTranRID
			Left Join cteDayPlaySeqCount cteSeq on 1=1
			Left join eOperateTranSettle s on s.wOperateTranRID=ot.RowID and s.wtype ='CUST'
			--LEFT JOIN cteOperateList col ON col.wOperateTranRID = ot.RowID
		Where 
			-- Jay Comment, this where seems overlap with cteOperateTran
			ot.wStatus != 1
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
				N'是日交易單數: ' + convert(nvarchar(15), pc.wDayPlayCount) + N'單' + N' (場次: ' + convert(nvarchar(15), pc.wDayPlaySeqCount) + N'場, ' + N'局數: ' + convert(nvarchar(15), pc.wDayPlaySectionCount) + N'局), ' +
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
		OPTION (RECOMPILE);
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
				tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wSeqNo, tmp.wSectionNo , tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime , cp.RowID as wOperateCompRID, cp.wCName as wCompCName,
				t.wIntroducer, t.wAgentCodeIn, ((ISNULL(mc.wCustCName,t.wCustCName)) + (CASE WHEN (tmp.wPlayType = 'TEL') THEN N'(CTM)' ELSE '' END)), t.wCustomerRID, tmp.wExternalAgentCodeName, tmp.wCapitalCurrCode,tmp.wSettleCurrCode, tmp.wFxRate, oc.wRatio, tmp.wGameSite, --2017-07-24 R#34841 這裡如果在mCustomer裡面沒找到，就用eOperateTran裡面的wCustCName
				tmp.wCapital, tmp.wRolling, tmp.wWinLoss, 0 as wRealWinLossHKD, (otsd.wRealWinLossHKD + otsd.wRealWinLossDiffHKD) as wRealWinLossHKD_Comp,
				otsd.wCommissionDiffHKD, otsd.wExchangeDiffHKD, isnull(oc.wCommRate, t.wCompCommRate), '' as wRemark, '' as wStatisticRemark, tmp.wPlayType
			FROM #OperateList tmp
				Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 	
				Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
				Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
				Left Join eOperateTranComp oc on oc.wOperateTranRID = t.RowID And oc.wOperateCompRID = tsc.wOperateCompRID AND oc.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND oc.wSectionNo = tmp.wSectionNo					
				Left Join mOperateComp cp on cp.RowID = tsc.wOperateCompRID
				LEFT JOIN eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND otsd.wSectionNo = tmp.wSectionNo AND otsd.wOperateCompRID = tsc.wOperateCompRID
				LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid		--20170526 Task #32100 營運客人可以都儲存到Rollsmary_operate db
				--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
				--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
				--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			WHERE oc.RowID IS NOT NULL OR tsc.wType = 'OVERSEA'; --2017-3-11 此行 For Fix 股東佔成為NULL,但是需要顯示海外部的
		END 
		ELSE BEGIN 
		
		INSERT INTO #sWinLossList
			SELECT
				'D', 2 AS wSortType, 
				tmp.wOperateTranRID,  NULL, t.wRefNo, tmp.wSeqNo, tmp.wSectionNo, tmp.wStartDate, tmp.wEndDate, tmp.wStartDateTime , cp.RowID AS wOperateCompRID, cp.wCName AS wCompCName,
				t.wIntroducer, t.wAgentCodeIn, ((ISNULL(mc.wCustCName,t.wCustCName)) + (CASE WHEN (tmp.wPlayType = 'TEL') THEN N'(CTM)' ELSE '' END)),t.wCustomerRID, tmp.wExternalAgentCodeName, tmp.wCapitalCurrCode,tmp.wSettleCurrCode,  tmp.wFxRate, oc.wRatio, tmp.wGameSite, --2017-07-24 R#34841 這裡如果在mCustomer裡面沒找到，就用eOperateTran裡面的wCustCName
				tmp.wCapital, tmp.wRolling, tmp.wWinLoss, 0 AS wRealWinLossHKD, 0 AS wRealWinLossHKD_Comp,
				0 ,0 ,  oc.wCommRate, '' AS wRemark, '' AS wStatisticRemark, tmp.wPlayType
			FROM #OperateList tmp
				INNER JOIN eOperateTran t ON t.RowID = tmp.wOperateTranRID 		
				--Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
				--Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
				LEFT JOIN eOperateTranComp oc ON oc.wOperateTranRID = t.RowID AND oc.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND oc.wSectionNo = tmp.wSectionNo
				LEFT JOIN mOperateComp cp ON cp.RowID = oc.wOperateCompRID
				LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid		--20170526 Task #32100 營運客人可以都儲存到Rollsmary_operate db
				--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
				--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
				--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			WHERE oc.RowID IS NOT NULL;  --2017-3-11 此行 For Fix 股東佔成為NULL 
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
	;WITH cteOperateTranAmt AS(
		SELECT 
			otd.wOperateTranRID,
			wCapital = MAX(otds.wOrgCapital), --2017-07-21 客人的本金用最後一場最後一局的本金
			wRolling = SUM(otd.wRolling),
			wWinLoss = SUM(otd.wWinLoss)
		FROM [dbo].[eOperateTranDtl] otd
		LEFT JOIN [dbo].[eOperateTranDtlSection] otds ON otds.wOperateTranDtlRID = otd.RowID AND otds.wSectionNo = otd.wLastSectionNo
		WHERE otd.wStatusOperate != '9'		
		GROUP BY otd.wOperateTranRID
	)

	INSERT INTO #sWinLossList
		SELECT
			'D', 1 AS wSortType, 
			tmp.wOperateTranRID, tsc.wType, t.wRefNo,NULL,NULL, t.wStartDate, t.wEndDate, t.wCurDateTime AS wStartDateTime, NULL AS wOperateCompRID,  '' AS wCompCName,
			t.wIntroducer, t.wAgentCodeIn,((ISNULL(mc.wCustCName,t.wCustCName)) + (CASE WHEN (tmp.wPlayType = 'TEL') THEN N'(CTM)' ELSE '' END)),t.wCustomerRID, tmp.wExternalAgentCodeName, tmp.wCapitalCurrCode,tmp.wSettleCurrCode,  tmp.wFxRate, tmp.wRatio, tmp.wGameSite, --2017-07-24 R#34841 這裡如果在mCustomer裡面沒找到，就用eOperateTran裡面的wCustCName
			ota.wCapital AS wCapital, ota.wRolling AS wRolling, ota.wWinLoss AS wWinLoss, ISNULL((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0) AS wRealWinLossHKD, 0 AS wRealWinLossHKD_Comp,
			0 AS wCommissionDiffHKD, 0 AS wExchangeDiffHKD, tmp.wCustCommRate, '' AS wRemark, '' AS wStatisticRemark, tmp.wPlayType
		FROM #OperateList tmp
			INNER JOIN eOperateTran t ON t.RowID = tmp.wOperateTranRID 
			LEFT JOIN eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID AND tsc.wType = 'CUST'
			LEFT JOIN cteOperateTranAmt ota ON ota.wOperateTranRID = t.RowID 	
			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid			--20170526 Task #32100 營運客人可以都儲存到Rollsmary_operate db
			--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		GROUP BY tmp.wOperateTranRID, tsc.wType, t.wRefNo, t.wStartDate, t.wEndDate, t.wCurDateTime,
				 t.wIntroducer, t.wAgentCodeIn,((ISNULL(mc.wCustCName,t.wCustCName)) + (CASE WHEN (tmp.wPlayType = 'TEL') THEN N'(CTM)' ELSE '' END)), t.wCustomerRID,tmp.wExternalAgentCodeName, tmp.wCapitalCurrCode, tmp.wSettleCurrCode, 
				 tmp.wFxRate, tmp.wRatio, tmp.wGameSite, ota.wCapital, ota.wRolling, ota.wWinLoss, 
				 ISNULL((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD),0), tmp.wCustCommRate, tmp.wPlayType
	
	IF @pShowCompWinLoss = 'Y' AND @pShowType = 'S' --即找數各公司交收數和客人交收數應一致,如有幾百蚊差額,需要另外開一條主太營嘅數,承擔差額 2017-08-24
	BEGIN
		;WITH cteDiffAmt AS( 
			SELECT wOperateTranRID,(ROUND(SUM(- ISNULL(wRealWinLossHKD,0) - ROUND(ISNULL(wRealWinLossHKD_Comp,0)/10000,2) * 10000 - ROUND(ISNULL(wCommissionDiffHKD_Comp,0)/10000,2) * 10000)/10000,2) * 10000) AS wRealWinLossHKD_Comp 
			FROM #sWinLossList
			WHERE wRptType = 'D' --AND wSort = 2    2017-08-24
			GROUP BY wOperateTranRID
		)

		INSERT INTO #sWinLossList(wRptType,wSort,wOperateTranRID,wType,wRefNo,wSeqNo,wSectionNo,wStartDate,wEndDate,wStartDateTime,
			   wOperateCompRID,wCompCName,wIntroducerCodeIn,wAgentCodeIn,wCustomerRid,wCustCName,wExternalAgentCodeName,
			   wCapitalCurrCode,wSettleCurrCode,wFxRate,wRatio,wGameSite,wCapital,wRolling,wWinLoss,wRealWinLossHKD,
			   wRealWinLossHKD_Comp,wCommissionDiffHKD_Comp,wExchangeDiffHKD_Comp,wCommRate,wRemark,wStatisticRemark,wPlayType)
		SELECT wl.wRptType,3 AS wSort,wl.wOperateTranRID,wl.wType,wl.wRefNo,NULL AS wSeqNo,NULL AS wSectionNo,wl.wStartDate,wl.wEndDate,wl.wStartDateTime,
			   wl.wOperateCompRID,N'主太營' AS wCompCName,wl.wIntroducerCodeIn,wl.wAgentCodeIn,wl.wCustomerRid,wl.wCustCName,wl.wExternalAgentCodeName,
			   wl.wCapitalCurrCode,wl.wSettleCurrCode,wl.wFxRate,0 AS wRatio,wl.wGameSite,wl.wCapital,wl.wRolling,wl.wWinLoss,0 AS wRealWinLossHKD,
			   da.wRealWinLossHKD_Comp,0 AS wCommissionDiffHKD_Comp,0 AS wExchangeDiffHKD_Comp,0 AS wCommRate,wl.wRemark,wl.wStatisticRemark,wl.wPlayType --2017-07-24 主太營的碼佣顯示0即可
		FROM #sWinLossList wl
		LEFT JOIN cteDiffAmt da ON da.wOperateTranRID = wl.wOperateTranRID
		WHERE wRptType = 'D' AND wSort = 1 AND da.wRealWinLossHKD_Comp <> 0 --有差額才需要顯示

		--公司的金額要顯示小數點后兩位
		UPDATE #sWinLossList
		SET wRealWinLossHKD_Comp = ROUND(ISNULL(wRealWinLossHKD_Comp,0)/10000,2) * 10000
		WHERE wRptType = 'D' AND wSort = 2

		;WITH cteTotalCommissionDiffHKD_Comp AS(
			SELECT wOperateTranRID, SUM(ROUND(ISNULL(wCommissionDiffHKD_Comp,0)/10000,2) * 10000) AS wTotalCommissionDiffHKD_Comp
			FROM #sWinLossList
			WHERE wRptType = 'D' AND wSort = 2
			GROUP BY wOperateTranRID
		)
		UPDATE wl
		SET wl.wCommissionDiffHKD_Comp = tcdhc.wTotalCommissionDiffHKD_Comp
		FROM #sWinLossList wl
		INNER JOIN cteTotalCommissionDiffHKD_Comp tcdhc ON tcdhc.wOperateTranRID = wl.wOperateTranRID
		WHERE wRptType = 'D' AND wSort = 1

		UPDATE #sWinLossList
		SET wCommissionDiffHKD_Comp = 0
		WHERE wRptType = 'D' AND wSort = 2
	END
		--UPDATE  s  SET s.wSeqNo = otdl.wSeqNo, s.wSectionNo = (CASE WHEN ISNULL(s.wSectionNo,'')='' THEN otdls.wSectionNo ELSE s.wSectionNo END) 
		-- FROM #sWinLossList AS s
		-- LEFT JOIN dbo.eOperateTranDtl AS otdl ON s.wOperateTranRID = otdl.wOperateTranRID 
		-- LEFT JOIN eOperateTranDtlSection AS otdls ON otdls.wOperateTranDtlRID = otdl.RowID 


-- Select Sum(wRealWinLossHKD) from #sWinLossList
 -- Select * from #sWinLossList;return;
	IF (SELECT COUNT(*) FROM #sWinLossList) > 0 BEGIN
		
		IF @pCurrCodeType = 'A' BEGIN
		---------------------------------------------------------------------------------------------------
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn)
				SELECT DISTINCT 'B', m.wIntroducerCodeIn
					FROM #sWinLossList m 
					WHERE wRptType = 'D'			
					GROUP BY wIntroducerCodeIn
		-----------------------------------------------------------------------------------------------------
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, --wCapital, wRolling, wWinLoss, 
										wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp)
				SELECT 'S', m.wIntroducerCodeIn,
						ISNULL(SUM(m.wRealWinLossHKD),0), --ISNULL(SUM(tmp.wCapital),0), ISNULL(SUM(tmp.wRolling),0), ISNULL(SUM(tmp.wWinLoss),0), 
						ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
						ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0)
					FROM #sWinLossList m 
					WHERE wRptType ='D'
					GROUP BY wIntroducerCodeIn
		-----------------------------------------------------------------------------------------------------
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, --wCapital, wRolling, wWinLoss, 
							wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp)
				SELECT 'Z', 'Z', ISNULL(SUM(m.wRealWinLossHKD),0), --ISNULL(SUM(m.wCapital),0), ISNULL(SUM(m.wRolling),0), ISNULL(SUM(m.wWinLoss),0),
						ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
						ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0)
					FROM #sWinLossList m 
					WHERE wRptType ='D';

		END

		ELSE IF @pCurrCodeType = 'C' BEGIN
		---------------------------------------------------------------------------------------------------
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wCapitalCurrCode)
			SELECT DISTINCT 'B', m.wIntroducerCodeIn, wCapitalCurrCode
				FROM #sWinLossList m 
				WHERE wRptType = 'D'			
				GROUP BY wIntroducerCodeIn, wCapitalCurrCode
		-----------------------------------------------------------------------------------------------------
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, --wCapital, wRolling, wWinLoss, 
									wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wCapitalCurrCode)
			SELECT 'S', m.wIntroducerCodeIn,
					ISNULL(SUM(m.wRealWinLossHKD),0), --ISNULL(SUM(tmp.wCapital),0), ISNULL(SUM(tmp.wRolling),0), ISNULL(SUM(tmp.wWinLoss),0), 
					ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
					ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0), wCapitalCurrCode
				FROM #sWinLossList m 
				WHERE wRptType ='D'
				GROUP BY wIntroducerCodeIn, wCapitalCurrCode
		-----------------------------------------------------------------------------------------------------
		--INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, --wCapital, wRolling, wWinLoss, 
		--			wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp)
		--SELECT 'Z', 'Z', ISNULL(SUM(m.wRealWinLossHKD),0), --ISNULL(SUM(m.wCapital),0), ISNULL(SUM(m.wRolling),0), ISNULL(SUM(m.wWinLoss),0), 
		--		ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
		--		ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0)
		--	FROM #sWinLossList m 
		--	WHERE wRptType ='D';
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, --wCapital, wRolling, wWinLoss, 
						wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp,wCapitalCurrCode)
			SELECT 'Z', 'Z', ISNULL(SUM(m.wRealWinLossHKD),0), --ISNULL(SUM(m.wCapital),0), ISNULL(SUM(m.wRolling),0), ISNULL(SUM(m.wWinLoss),0),
			        ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
					ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0),wCapitalCurrCode
				FROM #sWinLossList m 
				WHERE wRptType ='D'
				GROUP BY wCapitalCurrCode;
		END

		ELSE IF @pCurrCodeType  = 'S' BEGIN
		-----------------------------------------------------------------------------------------------------
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wSettleCurrCode)
				SELECT DISTINCT 'B', m.wIntroducerCodeIn, wSettleCurrCode
					FROM #sWinLossList m 
					WHERE wRptType = 'D'			
					GROUP BY wIntroducerCodeIn, wSettleCurrCode
		-----------------------------------------------------------------------------------------------------
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, --wCapital, wRolling, wWinLoss, 
										wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp, wSettleCurrCode)
				SELECT 'S', m.wIntroducerCodeIn,
						ISNULL(SUM(m.wRealWinLossHKD),0), --ISNULL(SUM(tmp.wCapital),0), ISNULL(SUM(tmp.wRolling),0), ISNULL(SUM(tmp.wWinLoss),0), 
						ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
						ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0), wSettleCurrCode
					FROM #sWinLossList m 
					WHERE wRptType ='D'
					GROUP BY wIntroducerCodeIn, wSettleCurrCode
		-----------------------------------------------------------------------------------------------------
			INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, --wCapital, wRolling, wWinLoss, 
							wRealWinLossHKD_Comp, wCommissionDiffHKD_Comp, wExchangeDiffHKD_Comp,wSettleCurrCode)
				SELECT 'Z', 'Z', ISNULL(SUM(m.wRealWinLossHKD),0), --ISNULL(SUM(m.wCapital),0), ISNULL(SUM(m.wRolling),0), ISNULL(SUM(m.wWinLoss),0),
						ISNULL(SUM(m.wRealWinLossHKD_Comp),0), 
						ISNULL(SUM(m.wCommissionDiffHKD_Comp),0), ISNULL(SUM(m.wExchangeDiffHKD_Comp),0),wSettleCurrCode
					FROM #sWinLossList m 
					WHERE wRptType ='D'
					GROUP BY wSettleCurrCode;			

		END

	END

	SELECT * FROM #sWinLossList ORDER BY wIntroducerCodeIn, wRptType, wEndDate, wStartDateTime, wRefNo, wSort, wType, wSeqNo, wSectionNo

	IF OBJECT_ID('tempdb..#OperateList') IS NOT NULL
		DROP TABLE #OperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList
END
GO
