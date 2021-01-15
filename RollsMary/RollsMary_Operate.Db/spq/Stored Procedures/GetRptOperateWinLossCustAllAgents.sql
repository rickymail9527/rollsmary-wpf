CREATE PROCEDURE [spq].[GetRptOperateWinLossCustAllAgents]
(
	/*		
		版面:	77. 營運系統-->客人上/下數報表,營運客人上/下數報表
		Remark: 	20170517 R#30577 加上wLineGrp處理 獲取所有wAgentCodeIn,用以過濾外線	@ExportPDFReport,@ExportExcelReport  function

		EXEC  [spq].[GetRptOperateWinLossCustAllAgents] '','2011-05-01','2011-05-01','Y','O',0,0
	*/
	@pAgentCodeIn AS VARCHAR(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowCompWinLoss AS	VARCHAR(1),		-- Y/N
	@pShowType		AS		VARCHAR(1),		-- O - 未結算, S - 已結算
	@pIntroduceMode AS		INT,				-- 0 - All, 1 - Main Introduce, 2 - Other Introduce (no use now)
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
   	
	CREATE TABLE #sAgentList(
		wAgentCodeIn	VARCHAR(14)
	)
	
	/* FOR edmx */
	/*
	DECLARE @sAgentList AS TABLE(
		wAgentCodeIn	VARCHAR(14)
	)
	SELECT wAgentCodeIn FROM @sAgentList RETURN;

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
	  --2017-04-13改为显示来货人本金
	  WITH cteCapital AS(
		SELECT otds.wOperateTranRID,otds.wOperateTranDtlRID,otd.wSeqNo,otds.wSectionNo,otds.wCapital
		FROM dbo.eOperateTranDtlSection otds
		LEFT JOIN dbo.eOperateTranDtl otd ON otds.wOperateTranDtlRID = otd.RowID
      ),cteOperate as (
		Select p.RowID as wOperateTranRID, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, p.wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,pd.wSettleCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				--2017-4-13 OP#8261 凡開左YTA單的營運數, 除左已結算同已取消的,都要在未結算報表出現
				pd.wGameSite, ISNULL(oc.wCapital,pd.wCapital) AS wCapital, pd.wMutiplyPercentage as wRatio, pd.wCommRate, ISNULL(oc.wSectionNo,pd.wLastSectionNo) as wSectionNo, ISNULL(oc.wOperateTranDtlRID,pd.RowID) AS wOperateTranDtlRID, ISNULL(oc.wSeqNo,pd.wSeqNo) AS wSeqNo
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
 
	--------------------------------------------------------------------------------	
	-- Company Win/Loss
	IF (@pShowCompWinLoss = 'Y') BEGIN	
		--- Company Win/Loos
		IF @pShowType = 'S' BEGIN
		
		INSERT INTO #sAgentList
		        ( wAgentCodeIn )
			SELECT
				 t.wAgentCodeIn
			FROM #OperateList tmp
				Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 				
				Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
				Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
				Left Join eOperateTranComp oc on oc.wOperateTranRID = t.RowID And oc.wOperateCompRID = tsc.wOperateCompRID AND oc.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND oc.wSectionNo = tmp.wSectionNo					
				Left Join mOperateComp cp on cp.RowID = tsc.wOperateCompRID
				LEFT JOIN eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND otsd.wSectionNo = tmp.wSectionNo AND otsd.wOperateCompRID = tsc.wOperateCompRID
				--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
				--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
				--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			WHERE oc.RowID IS NOT NULL OR tsc.wType = 'OVERSEA' --2017-3-11 此行 For Fix 股東佔成為NULL,但是需要顯示海外部的
			GROUP BY t.wAgentCodeIn;
		END 
		ELSE BEGIN 
		
		INSERT INTO #sAgentList
		        ( wAgentCodeIn )
			SELECT
				 t.wAgentCodeIn
			FROM #OperateList tmp
				INNER JOIN eOperateTran t ON t.RowID = tmp.wOperateTranRID 				
				--Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
				--Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
				LEFT JOIN eOperateTranComp oc ON oc.wOperateTranRID = t.RowID AND oc.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND oc.wSectionNo = tmp.wSectionNo
				LEFT JOIN mOperateComp cp ON cp.RowID = oc.wOperateCompRID
				--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
				--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
				--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
				--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
			WHERE oc.RowID IS NOT NULL --2017-3-11 此行 For Fix 股東佔成為NULL 
			GROUP BY t.wAgentCodeIn;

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
	;WITH cteOperateTranSeqNo AS(
		SELECT 
				wOperateTranRID,
				wLastSeqNo = MAX(wSeqNo)
			FROM [dbo].[eOperateTranDtl]
			WHERE wStatusOperate != '9'		
			GROUP BY wOperateTranRID
	),cteOperateTranCapital AS(
		SELECT ots.wOperateTranRID,otd.wCapital
		FROM cteOperateTranSeqNo ots
		LEFT JOIN dbo.eOperateTranDtl otd ON otd.wOperateTranRID = ots.wOperateTranRID AND otd.wSeqNo = ots.wLastSeqNo
	),cteOperateTranAmt AS(
		SELECT 
				otc.wOperateTranRID,
				wCapital = MAX(otc.wCapital),
				wRolling = SUM(wRolling),
				wWinLoss = SUM(wWinLoss)
			FROM cteOperateTranCapital otc
			LEFT JOIN [dbo].[eOperateTranDtl] otd ON otd.wOperateTranRID = otc.wOperateTranRID
			WHERE otd.wStatusOperate != '9'		
			GROUP BY otc.wOperateTranRID
	)

	INSERT INTO #sAgentList
	        ( wAgentCodeIn )
		SELECT
			t.wAgentCodeIn
		FROM #OperateList tmp
			INNER JOIN eOperateTran t ON t.RowID = tmp.wOperateTranRID 
			LEFT JOIN eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID AND tsc.wType = 'CUST'
			LEFT JOIN cteOperateTranAmt ota ON ota.wOperateTranRID = t.RowID 				
			--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		GROUP BY t.wAgentCodeIn
	
	SELECT wAgentCodeIn FROM #sAgentList WHERE ISNULL(wAgentCodeIn,'') <> '' GROUP BY wAgentCodeIn;



	IF OBJECT_ID('tempdb..#OperateList') IS NOT NULL
		DROP TABLE #OperateList
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
END