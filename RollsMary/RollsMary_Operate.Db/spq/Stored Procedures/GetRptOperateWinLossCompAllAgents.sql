CREATE PROCEDURE [spq].[GetRptOperateWinLossCompAllAgents]
(
	/*
		版面:	78. 營運系統-->股東上/下數報表 & 營運系統-->公司上/下數報表
		Remark: 	20170517 R#30577 加上wLineGrp處理 獲取報表中所有wAgentCodeIn,用以過濾外線 
		exec  [spq].[GetRptOperateWinLossCompAllAgents]  '0', '', '2014-04-30', '2014-05-30', 'O'
	*/	
	@pOperateCompRID	AS		BIGINT,
	@pAgentCodeIn  AS VARCHAR(14),
	@pFDate			AS		DATETIME2,
	@pTDate			AS		DATETIME2,
	@pShowType		AS		VARCHAR(1)		-- O - 未結算, S - 已結算

)
AS
BEGIN
	SET NOCOUNT ON
	--/*
	CREATE TABLE #OperateList
	(
		wOperateTranRID			BIGINT,
		wStartDate				DATETIME,
		wEndDate				DATETIME,
		wExternalAgentCodeName  NVARCHAR(100),
		wCapitalCurrCode VARCHAR(3),
		wSettleCurrCode			VARCHAR(3),
		wFxRate					NUMERIC(12,6),
		wGameSite				VARCHAR(30),
		--wGameSiteName			nvarchar(30),
        wCapital				NUMERIC(18, 4) DEFAULT 0,
        wRolling				NUMERIC(18, 4) DEFAULT 0,
        wWinLoss				NUMERIC(18, 4) DEFAULT 0,
		wPlayType				VARCHAR(10),
		wSectionNo              INT,
		wOperateTranDtlRID      BIGINT,
		wSeqNo                  INT		
	);
		
	CREATE TABLE #sAgentLst (
		wAgentCodeIn	varchar(14)
	
	)

	--/* FOR edmx */
	/*	
		DECLARE @sAgentLst AS TABLE(
		wAgentCodeIn	varchar(14)
	)
	Select * from @sAgentLst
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
	--WITH cteMaxStep AS(
	--	SELECT otdc.wOperateTranRID,otdc.wSeqNo,otdc.wSectionNo,MAX(otdc.wStep) AS wStep
	--	FROM dbo.eOperateTranDtlCapital otdc
	--	WHERE wType <> 'WINLOSS' --算加彩后的本金
	--	GROUP BY otdc.wOperateTranRID,otdc.wSeqNo,otdc.wSectionNo
	--),cteCapital AS(
	--	SELECT otdc.wOperateTranRID,otdc.wOperateTranDtlRID,otdc.wSeqNo,otdc.wSectionNo,otdc.wCurCapital
	--	FROM dbo.eOperateTranDtlCapital otdc
	--	INNER JOIN cteMaxStep ms ON ms.wOperateTranRID = otdc.wOperateTranRID AND ms.wSeqNo = otdc.wSeqNo AND ms.wSectionNo = otdc.wSectionNo AND ms.wStep = otdc.wStep
	--2017-04-13改为显示来货人本金
	WITH cteCapital AS(
		SELECT otds.wOperateTranRID,otds.wOperateTranDtlRID,otd.wSeqNo,otds.wSectionNo,otds.wCapital
		FROM dbo.eOperateTranDtlSection otds
		LEFT JOIN dbo.eOperateTranDtl otd ON otds.wOperateTranDtlRID = otd.RowID
	),cteOperate as (
		Select p.RowID as wOperateTranRID, p.wStartDate, p.wEndDate, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,pd.wSettleCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				--2017-4-13 OP#8261 凡開左YTA單的營運數, 除左已結算同已取消的,都要在未結算報表出現
				pd.wGameSite, ISNULL(oc.wCapital,pd.wCapital) AS wCapital, pd.wPlayType, ISNULL(oc.wSectionNo,pd.wLastSectionNo) as wSectionNo, ISNULL(oc.wOperateTranDtlRID,pd.RowID) AS wOperateTranDtlRID, ISNULL(oc.wSeqNo,pd.wSeqNo) AS wSeqNo
				--pd.wGameSite, oc.wCurCapital AS wCapital, pd.wPlayType, oc.wSectionNo, oc.wOperateTranDtlRID, oc.wSeqNo
			From eOperateTran p
				Left Join eOperateTranDtl pd on pd.wOperateTranRID = p.RowID And pd.wStatusOperate <> '9' And pd.wSeqNo = 1				-- first Tran
				Left Join cteCapital oc on oc.wOperateTranRID = p.RowID
				--LEFT JOIN (Select * from  mLookUp l WHERE l.wType = 'OPERATESITE') l ON pd.wGameSite = l.wCode
			Where (@pAgentCodeIn = '' OR p.wIntroducer = @pAgentCodeIn)
			         --2017-4-13 OP#8261 凡開左YTA單的營運數, 除左已結算同已取消的,都要在未結算報表出現
				And ((@pShowType = 'O' And p.wStatus In ('1','2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
					 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
	)

	INSERT INTO #OperateList
		SELECT t.wOperateTranRID, t.wStartDate, t.wEndDate, max(t.wExternalAgentCodeName), t.wCapitalCurrCode,t.wSettleCurrCode, t.wFxRate, 
				t.wGameSite, isnull(t.wCapital,0), ISNULL(otds.wRolling,0), ISNULL(otds.wWinLoss,0), t.wPlayType, t.wSectionNo, t.wOperateTranDtlRID, t.wSeqNo
			FROM cteOperate t
			LEFT JOIN dbo.eOperateTranDtl otd ON otd.RowID = t.wOperateTranDtlRID
				Left Join dbo.eOperateTranDtlSection otds on otds.wOperateTranRID = t.wOperateTranRID AND otds.wOperateTranDtlRID = t.wOperateTranDtlRID AND otds.wSectionNo = t.wSectionNo
			Where 
				((@pShowType = 'O' And Not ((otd.wStatusOperate ='4' And otd.wStatusPlace ='2') Or otd.wStatusOperate ='9')) Or
				 (@pShowType = 'S' And otd.wStatusOperate = '11'))  -- 已結算
			GROUP BY t.wOperateTranRID, t.wStartDate, t.wEndDate, t.wCapitalCurrCode,t.wSettleCurrCode, t.wFxRate, t.wGameSite, t.wCapital, otds.wRolling, otds.wWinLoss, t.wPlayType, t.wSectionNo, t.wOperateTranDtlRID, t.wSeqNo				
 --Select * from #OperateList;return;
	--------------------------------------------------------------------------------------------------------
	IF @pShowType = 'S' BEGIN
		INSERT INTO #sAgentLst
		        ( wAgentCodeIn )
		SELECT
			t.wAgentCodeIn
			FROM #OperateList tmp
			Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 		
			Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
			Left Join eOperateTranComp oc on oc.wOperateTranRID = t.RowID And oc.wOperateCompRID = tsc.wOperateCompRID AND oc.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND oc.wSectionNo = tmp.wSectionNo
			--Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
			--Left Join mOperateComp cp on cp.RowID = tsc.wOperateCompRID
			--LEFT JOIN eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND otsd.wSectionNo = tmp.wSectionNo AND otsd.wOperateCompRID = tsc.wOperateCompRID
			--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		Where 
			(@pOperateCompRID = 0 Or tsc.wOperateCompRID = @pOperateCompRID)
			AND oc.RowID IS NOT NULL OR tsc.wType = 'OVERSEA'  --2017-3-11 此行 For Fix 股東佔成為NULL,但是需要顯示海外部的
		GROUP BY  t.wAgentCodeIn
	END 
	ELSE BEGIN 
		INSERT INTO #sAgentLst
		        ( wAgentCodeIn )
		SELECT
			t.wAgentCodeIn
		FROM #OperateList tmp
			INNER JOIN eOperateTran t ON t.RowID = tmp.wOperateTranRID 		
			LEFT JOIN eOperateTranComp oc ON oc.wOperateTranRID = t.RowID AND oc.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND oc.wSectionNo = tmp.wSectionNo
			--LEFT JOIN mOperateComp cp ON cp.RowID = oc.wOperateCompRID
			--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		WHERE 
			(@pOperateCompRID = 0 OR oc.wOperateCompRID = @pOperateCompRID)
			AND oc.RowID IS NOT NULL  --2017-3-11 此行 For Fix 股東佔成為NULL 
		GROUP BY  t.wAgentCodeIn;

	END



	SELECT * FROM #sAgentLst WHERE ISNULL(wAgentCodeIn,'') <> '' GROUP BY wAgentCodeIn;

	IF OBJECT_ID('tempdb..#OperateList') IS NOT NULL
		DROP TABLE #OperateList
	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst

END