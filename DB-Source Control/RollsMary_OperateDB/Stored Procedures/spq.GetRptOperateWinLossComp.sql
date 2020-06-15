SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE   PROCEDURE [spq].[GetRptOperateWinLossComp]
(
	/*
		版面:	78. 營運系統-->股東上/下數報表 & 營運系統-->公司上/下數報表
		Remark: 		@ExportPDFReport,  function
		exec  [spq].[GetRptOperateWinLossComp] 'COMP', '0', '', '2014-04-30', '2014-05-30', 'O'
		exec  [spq].[GetRptOperateWinLossComp] 'COMP', '0', '', '2014-04-30', '2014-05-30', 'S'
		exec  [spq].[GetRptOperateWinLossComp] 'COMP', '0', '', '2013-05-01', '2017-05-30', 'S','a'
	*/
	@pType			AS		VARCHAR(10),  -- COMP=Company, CUST=Customer, SHARE=ShareHolder(*IS NOT USED*)
	@pOperateCompRID	AS		BIGINT,
	@pAgentCodeIn  AS VARCHAR(14),
	@pFDate			AS		DATETIME2,
	@pTDate			AS		DATETIME2,
	@pShowType		AS		VARCHAR(1),		-- O - 未結算, S - 已結算
	@pCurrCodeType	AS		VARCHAR(1)		-- A--不分類; C:按出碼貨幣分類; S:按結算貨幣分類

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
	Create table #sWinLossList
    (
		--RowID					bigint,
		wRptType				VARCHAR(1) NOT NULL,
		wOperateTranRID			bigint,
		wType					varchar(30),
		wRefNo varchar(15),
		wSeqNo					INT,
		wSectionNo				INT,
		wStartDate				datetime,
		wEndDate				datetime,
		wOperateCompRID			bigint,
		wCompCName				nvarchar(30),
		wIntroducerCodeIn			varchar(14),
		--wIntroducerCode_Display		nvarchar(30),
		--wIntroducerCName			nvarchar(30),
		wAgentCodeIn varchar(14),
		--wAgentCode_Display		nvarchar(30),
		--wAgentCName				nvarchar(100),
		wCustomerRid            bigint,
		wCustCName				nvarchar(30),
		wExternalAgentCodeName  nvarchar(100),		
		wCapitalCurrCode        varchar(3),
		wSettleCurrCode			VARCHAR(3),
		 --wSettleCurrCName		nvarchar(20),
        --wCapitalCurrCName		nvarchar(30),
		wFxRate					NUMERIC(12,6),
        wRatio					numeric(18, 4) default 0,
		wGameSite				varchar(30),
		--wGameSiteName			nvarchar(30),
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
		wRptType				VARCHAR(1) NOT NULL,
		wOperateTranRID			bigint,
		wType					varchar(30),
		wRefNo varchar(15),
		wSeqNo					INT,
		wSectionNo				INT,
		wStartDate				datetime,
		wEndDate				datetime,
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
		wCapitalCurrCode        varchar(3),
		wSettleCurrCode			VARCHAR(3),
		 --wSettleCurrCName		nvarchar(20),
        --wCapitalCurrCName		nvarchar(30),
		wFxRate					NUMERIC(12,6),
        wRatio					numeric(18, 4) default 0,
		wGameSite				varchar(30),
		--wGameSiteName			nvarchar(30),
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
	--WITH cteMaxStep AS(
	--	SELECT otdc.wOperateTranRID,otdc.wSeqNo,otdc.wSectionNo,MAX(otdc.wStep) AS wStep
	--	FROM dbo.eOperateTranDtlCapital otdc
	--	WHERE wType <> 'WINLOSS' --算加彩后的本金
	--	GROUP BY otdc.wOperateTranRID,otdc.wSeqNo,otdc.wSectionNo
	--),cteCapital AS(
	--	SELECT otdc.wOperateTranRID,otdc.wOperateTranDtlRID,otdc.wSeqNo,otdc.wSectionNo,otdc.wCurCapital
	--	FROM dbo.eOperateTranDtlCapital otdc
	--	INNER JOIN cteMaxStep ms ON ms.wOperateTranRID = otdc.wOperateTranRID AND ms.wSeqNo = otdc.wSeqNo AND ms.wSectionNo = otdc.wSectionNo AND ms.wStep = otdc.wStep
	--2017-07-15改为显示来货人本金(不算上下數)
	WITH cteCapital AS(
		SELECT otds.wOperateTranRID,otds.wOperateTranDtlRID,otd.wSeqNo,otds.wSectionNo,otds.wOrgCapital
		FROM dbo.eOperateTranDtlSection otds
		LEFT JOIN dbo.eOperateTranDtl otd ON otds.wOperateTranDtlRID = otd.RowID
	),cteOperate as (
		Select p.RowID as wOperateTranRID, p.wStartDate, p.wEndDate, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,pd.wSettleCurrCode,
				dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
				--2017-4-13 OP#8261 凡開左YTA單的營運數, 除左已結算同已取消的,都要在未結算報表出現
				pd.wGameSite, ISNULL(oc.wOrgCapital,pd.wCapital) AS wCapital, pd.wPlayType, ISNULL(oc.wSectionNo,pd.wLastSectionNo) as wSectionNo, ISNULL(oc.wOperateTranDtlRID,pd.RowID) AS wOperateTranDtlRID, ISNULL(oc.wSeqNo,pd.wSeqNo) AS wSeqNo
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
	--- Company Info
	Declare @sCompStatisticRemark nvarchar(500) = ''
	if (@pTDate <='12/30/2013') Begin
		Select @sCompStatisticRemark=(
				(Select N'太股: 是日交易單數: ' + convert(nvarchar(15), count(*)) from eOperateTran Where wStartDate = @pTDate And wStatus !=1) + N'單' + 
					N' (場次: ' + (Select convert(nvarchar(15), count(*)) from eOperateTranDtl Where Not (wStatusOperate In (1,9) or (wStatusOperate=2 and wStatusPlace=1)) and wDate = @pTDate) + N'場, ' +
					N'局數: ' + (Select convert(nvarchar(15), SUM(wLastSectionNo)) from eOperateTranDtl Where Not (wStatusOperate In (1,9) or (wStatusOperate=2 and wStatusPlace=1)) and wDate = @pTDate) + N'局), ' + -- 要顯示局數
				(Select N'是日結帳單數: ' + convert(nvarchar(15), count(*)) from eOperateTran Where wEndDate = @pTDate) + N'單, ' +
				(Select N'是日結帳前單數: ' + convert(nvarchar(15), count(*)) from eOperateTran Where wStartDate < @pTDate And wEndDate = @pTDate) + N'單, ' +
				(Select N'總結帳單數: ' + convert(nvarchar(15), count(*)) from eOperateTran 
					Where wEndDate is not null And wEndDate <= @pTDate) + N'單, ' +
				(Select N'總交易單數: ' + convert(nvarchar(15), count(*)) from eOperateTran Where wStartDate <= @pTDate And wStatus !=1) + N'單, ' +
				(Select N'沒結帳單數: ' + convert(nvarchar(15), count(*)) from eOperateTran 
					Where (wEndDate is null or wEndDate > @pTDate) and wStartDate = @pTDate And wStatus !=1) + N'單, ' +
				(Select N'累積未結單數: ' + convert(nvarchar(15), count(*)) from eOperateTran
					Where (wEndDate is null or wEndDate > @pTDate) And wStartDate <= @pTDate And wStatus !=1) + N'單, '  +
				(Select N'客戶贏單數: ' + convert(nvarchar(15), count(*)) from eOperateTran t
					inner join eOperateTranSettle s on s.wOperateTranRID=t.RowID and s.wtype ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD >= 0) + N'單,' +
				(Select N'客戶輸單數: ' + convert(nvarchar(15), count(*)) from eOperateTran t
					inner join eOperateTranSettle s on s.wOperateTranRID=t.RowID and s.wtype ='CUST'
					Where t.wEndDate is not null And t.wEndDate = @pTDate And s.wRealWinLossHKD < 0)
			)
	end
	ELSE BEGIN
		DECLARE @sMainDailySeqNo INT

		SELECT @sMainDailySeqNo = ISNULL(MAX(wMainDailySeqNo), 0)
		FROM eOperateTranDtl
		WHERE wDate = @pTDate

		;WITH cteOperateTranComp
		AS (
			SELECT eotc.wOperateTranRID
			FROM dbo.eOperateTranComp eotc
			INNER JOIN dbo.mOperateComp moc
				ON eotc.wOperateCompRID = moc.RowID
			WHERE moc.wMain = 1
				AND moc.wIsSystem <> 'Y'
			),
		cteOperateTranDtl
		AS (
			SELECT eotd.wOperateTranRID
			FROM dbo.eOperateTranDtl eotd
			INNER JOIN cteOperateTranComp cotc
				ON cotc.wOperateTranRID = eotd.wOperateTranRID
			GROUP BY eotd.wOperateTranRID
			),
		cteOperateTran AS (
			SELECT *, @sMainDailySeqNo AS wMainDailySeqNoMax
			FROM dbo.eOperateTran eot
			INNER JOIN cteOperateTranDtl cotd
				ON cotd.wOperateTranRID = eot.RowID
		)
		--;WITH cteOperateTran AS (
		--	SELECT *, (SELECT ISNULL(MAX(wMainDailySeqNo),0) FROM eOperateTranDtl WHERE wDate=@pTDate) AS wMainDailySeqNoMax
		--		FROM eOperateTran tt
		--		WHERE RowID IN 
		--			(SELECT td.wOperateTranRID
		--				FROM eOperateTranDtl td
		--				INNER JOIN (SELECT DISTINCT wOperateTranRID FROM eOperateTranComp WHERE wOperateCompRID=(SELECT RowID FROM mOperateComp WHERE wMain=1 AND wIsSystem <> 'Y')) tc ON tc.wOperateTranRID = td.wOperateTranRID
		--				GROUP BY td.wOperateTranRID)
		--)
		SELECT @sCompStatisticRemark=(
				(SELECT N'太股: 是日交易單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran 
					WHERE wStartDate = @pTDate AND wStatus !=1) + N'單' + 
						--' (場次: ' + (Select top 1 convert(nvarchar(15), wMainDailySeqNoMax) from cteOperateTran) + N'場), ' +
						N' (場次: ' + (SELECT CONVERT(NVARCHAR(15), COUNT(*)) FROM eOperateTranDtl td
							INNER JOIN (SELECT DISTINCT wOperateTranRID FROM eOperateTranComp WHERE wOperateCompRID=(SELECT RowID FROM mOperateComp WHERE wMain=1 AND wIsSystem <> 'Y')) tc ON tc.wOperateTranRID = td.wOperateTranRID
							WHERE NOT (wStatusOperate IN (1,9) OR (wStatusOperate=2 AND wStatusPlace=1)) AND wDate = @pTDate) + N'場, ' +
						N'局數: ' + (SELECT CONVERT(NVARCHAR(15), SUM(td.wLastSectionNo)) FROM eOperateTranDtl td
							INNER JOIN (SELECT DISTINCT wOperateTranRID FROM eOperateTranComp WHERE wOperateCompRID=(SELECT RowID FROM mOperateComp WHERE wMain=1 AND wIsSystem <> 'Y')) tc ON tc.wOperateTranRID = td.wOperateTranRID
							WHERE NOT (wStatusOperate IN (1,9) OR (wStatusOperate=2 AND wStatusPlace=1)) AND wDate = @pTDate) + N'局), ' +
				--(Select '是日取消單數: ' + convert(nvarchar(15), count(*)) from eOperateTranDtl Where isnull(wMainDailySeqNo,0) != 0 
				--		And (wStatusOperate In (1,9) or (wStatusOperate=2 and wStatusPlace=1)) and wDate = @pTDate) + N'單, ' +
				(SELECT N'是日結帳單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran WHERE wEndDate = @pTDate) + N'單, ' +
				(SELECT N'是日結帳前單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran WHERE wStartDate < @pTDate AND wEndDate = @pTDate) + N'單, ' +
				(SELECT N'總結帳單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran
					WHERE wEndDate IS NOT NULL AND wEndDate <= @pTDate) + N'單, ' +
				(SELECT N'總交易單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran WHERE wStartDate <= @pTDate AND wStatus !=1) + N'單, ' +
				(SELECT N'沒結帳單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran 
					WHERE (wEndDate IS NULL OR wEndDate > @pTDate) AND wStartDate = @pTDate AND wStatus !=1) + N'單, ' +
				(SELECT N'累積未結單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran
					WHERE (wEndDate IS NULL OR wEndDate > @pTDate) AND wStartDate <= @pTDate AND wStatus !=1) + N'單, '  +
				(SELECT N'客戶贏單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran t
					INNER JOIN eOperateTranSettle s ON s.wOperateTranRID=t.RowID AND s.wtype ='CUST'
					WHERE t.wEndDate IS NOT NULL AND t.wEndDate = @pTDate AND s.wRealWinLossHKD >= 0) + N'單,' +
				(SELECT N'客戶輸單數: ' + CONVERT(NVARCHAR(15), COUNT(*)) FROM cteOperateTran t
					INNER JOIN eOperateTranSettle s ON s.wOperateTranRID=t.RowID AND s.wtype ='CUST'
					WHERE t.wEndDate IS NOT NULL AND t.wEndDate = @pTDate AND s.wRealWinLossHKD < 0)
			)
	END
	Insert into #sWinLossList (wRptType, wCompStatisticRemark)
		Select '0', @sCompStatisticRemark	
	--SELECT * FROM #sWinLossList RETURN;
	--------------------------------------------------------------------------------------------------------
	IF @pShowType = 'S' BEGIN
	INSERT INTO #sWinLossList
		SELECT
			'D', tmp.wOperateTranRID, tsc.wType, t.wRefNo, tmp.wSeqNo, tmp.wSectionNo, tmp.wStartDate, isnull(tmp.wEndDate, tmp.wStartDate), cp.RowID as wOperateCompRID, cp.wCName as wCompCName,
			t.wIntroducer, t.wAgentCodeIn, t.wCustomerRID, ISNULL(mc.wCustCName,t.wCustCName),tmp.wExternalAgentCodeName, ISNULL(tmp.wCapitalCurrCode,'HKD') AS wCapitalCurrCode ,tmp.wSettleCurrCode, tmp.wFxRate, isnull(oc.wRatio,0), tmp.wGameSite, --2017-07-24 R#34841 這裡如果在mCustomer裡面沒找到，就用eOperateTran裡面的wCustCName
			tmp.wCapital, tmp.wRolling, tmp.wWinLoss, t.wCapitalHKD, t.wRollingHKD, t.wWinLossHKD, 
			(ts.wRealWinLossHKD + ts.wRealWinLossDiffHKD) AS wRealWinLossHKD_CompAll,
			otsd.wRealWinLossHKD, otsd.wRealWinLossDiffHKD, (ROUND((ISNULL(otsd.wRealWinLossHKD,0) + ISNULL(otsd.wRealWinLossDiffHKD,0))/10000,2) * 10000) as wRealWinLossHKD_Final, --公司的交收數要round到2位數 --2017-01-13 
			otsd.wCommissionDiffHKD, isnull(oc.wCommRate, t.wCompCommRate), '' as wRemark, '' as wCompStatisticRemark, tmp.wPlayType
		FROM #OperateList tmp
			Inner Join eOperateTran t ON t.RowID = tmp.wOperateTranRID 	
			Left Join eOperateTranSettle tsc ON tsc.wOperateTranRID = t.RowID And tsc.wType In ('COMP', 'COMP_OPERATE', 'OVERSEA')
			Left Join eOperateTranComp oc on oc.wOperateTranRID = t.RowID And oc.wOperateCompRID = tsc.wOperateCompRID AND oc.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND oc.wSectionNo = tmp.wSectionNo
			Left Join eOperateTranSettle ts ON ts.wOperateTranRID = t.RowID And ts.wType = 'COMP_ALL'
			Left Join mOperateComp cp on cp.RowID = tsc.wOperateCompRID
			LEFT JOIN eOperateTranSettleDtl otsd ON otsd.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND otsd.wSectionNo = tmp.wSectionNo AND otsd.wOperateCompRID = tsc.wOperateCompRID
			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid   --20170526 Task #32100 營運客人可以都儲存到Rollsmary_operate db
			--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		Where 
			(@pOperateCompRID = 0 Or tsc.wOperateCompRID = @pOperateCompRID)
			AND oc.RowID IS NOT NULL OR tsc.wType = 'OVERSEA';  --2017-3-11 此行 For Fix 股東佔成為NULL,但是需要顯示海外部的
	END 
	ELSE BEGIN 
	INSERT INTO #sWinLossList
		SELECT
			'D', tmp.wOperateTranRID, NULL, t.wRefNo, tmp.wSeqNo, tmp.wSectionNo, tmp.wStartDate, ISNULL(tmp.wEndDate, tmp.wStartDate), cp.RowID AS wOperateCompRID, cp.wCName AS wCompCName,
			t.wIntroducer, t.wAgentCodeIn, t.wCustomerRID,ISNULL(mc.wCustCName,t.wCustCName), tmp.wExternalAgentCodeName,ISNULL(tmp.wCapitalCurrCode,'HKD') AS wCapitalCurrCode, tmp.wSettleCurrCode,tmp.wFxRate, ISNULL(oc.wRatio,0), tmp.wGameSite, --2017-07-24 R#34841 這裡如果在mCustomer裡面沒找到，就用eOperateTran裡面的wCustCName
			tmp.wCapital, tmp.wRolling, tmp.wWinLoss, t.wCapitalHKD, t.wRollingHKD, t.wWinLossHKD, 
			0 AS wRealWinLossHKD_CompAll,
			0 AS wRealWinLossHKD, 0 AS wRealWinLossDiffHKD, 0 AS wRealWinLossHKD_Final,
			0 AS wCommissionDiffHKD, oc.wCommRate, '' AS wRemark, '' AS wCompStatisticRemark, tmp.wPlayType
		FROM #OperateList tmp
			INNER JOIN eOperateTran t ON t.RowID = tmp.wOperateTranRID 	
			LEFT JOIN eOperateTranComp oc ON oc.wOperateTranRID = t.RowID AND oc.wOperateTranDtlRID = tmp.wOperateTranDtlRID AND oc.wSectionNo = tmp.wSectionNo
			LEFT JOIN mOperateComp cp ON cp.RowID = oc.wOperateCompRID
			LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid			--20170526 Task #32100 營運客人可以都儲存到Rollsmary_operate db
			--Left JOIN mAgent a ON a.wAgentCodeIn = t.wIntroducer
			--Left JOIN mAgent a1 ON a1.wAgentCodeIn = t.wAgentCodeIn
			--LEFT JOIN mCustomer mc on mc.RowID = t.wCustomerRid
			--Left JOIN mCurrency cu ON cu.wCurrCode = tmp.wCapitalCurrCode
		WHERE 
			(@pOperateCompRID = 0 OR oc.wOperateCompRID = @pOperateCompRID)
			AND oc.RowID IS NOT NULL;  --2017-3-11 此行 For Fix 股東佔成為NULL 
	END
-- select * from #OperateList
-- Select Sum(wRealWinLossHKD) from #sWinLossList;return
 --Select * from #sWinLossList;return;
	
	--UPDATE s SET s.wSeqNo = odtl.wSeqNo
	--	FROM #sWinLossList AS s
	--		LEFT JOIN dbo.eOperateTranDtl AS odtl ON s.wOperateTranRID = odtl.wOperateTranRID
	--		WHERE ISNULL(s.wOperateTranRID,'')<>''

	IF (SELECT COUNT(*) FROM #sWinLossList) > 0 BEGIN

		IF @pCurrCodeType = 'A' BEGIN
			--------------------------------------------------------------------------------------------------------  
			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD)
				SELECT 'S', 0, '', '', wOperateCompRID, wCompCName,	
					SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
					SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
					SUM(wCommissionDiffHKD) AS wCommissionDiffHKD
				FROM #sWinLossList 
				WHERE wRptType = 'D'
				GROUP BY wOperateCompRID, wCompCName
			--------------------------------------------------------------------------------------------------------  
			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD)
				SELECT 'B', 0, '', '', wOperateCompRID, wCompCName,			
					0 AS wRealWinLossHKD_CompAll, 0 AS wRealWinLossHKD,
					0 AS wRealWinLossDiffHKD, 0 AS wRealWinLossHKD_Final, 0 AS wCommissionDiffHKD
				FROM #sWinLossList WHERE wOperateCompRID IS NOT NULL
				GROUP BY wOperateCompRID, wCompCName
			-------------------------------------------------------------------------------------------------------- 	
			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD)
				SELECT 'Z', 0, '', '',  9999999, '',			
					SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
					SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
					SUM(wCommissionDiffHKD) AS wCommissionDiffHKD
				FROM #sWinLossList 
				WHERE wRptType ='D'

		END

		ELSE IF @pCurrCodeType = 'C' BEGIN
			--------------------------------------------------------------------------------------------------------  
			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD,wCapitalCurrCode)
				SELECT 'S', 0, '', '', wOperateCompRID, wCompCName,	
					SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
					SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
					SUM(wCommissionDiffHKD) AS wCommissionDiffHKD, wCapitalCurrCode
				FROM #sWinLossList 
				WHERE wRptType = 'D'
				GROUP BY wOperateCompRID, wCompCName, wCapitalCurrCode
			--------------------------------------------------------------------------------------------------------  
			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD, wCapitalCurrCode)
				SELECT 'B', 0, '', '', wOperateCompRID, wCompCName,			
					0 AS wRealWinLossHKD_CompAll, 0 AS wRealWinLossHKD,
					0 AS wRealWinLossDiffHKD, 0 AS wRealWinLossHKD_Final, 0 AS wCommissionDiffHKD, wCapitalCurrCode
				FROM #sWinLossList WHERE wOperateCompRID IS NOT NULL
				GROUP BY wOperateCompRID, wCompCName, wCapitalCurrCode
			--------------------------------------------------------------------------------------------------------  
		
			--INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
			--		wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD)
			--SELECT 'Z', 0, '', '',  9999999, '',			
			--	SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
			--	SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
			--	SUM(wCommissionDiffHKD) AS wCommissionDiffHKD
			--FROM #sWinLossList 
			--WHERE wRptType ='D';

			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD,wCapitalCurrCode)
				SELECT 'Z', 0, '', '',  9999999, '',			
					SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
					SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
					SUM(wCommissionDiffHKD) AS wCommissionDiffHKD,wCapitalCurrCode
				FROM #sWinLossList 
				WHERE wRptType ='D'
				GROUP BY wCapitalCurrCode;
		
		END

		ELSE IF @pCurrCodeType = 'S' BEGIN

			--------------------------------------------------------------------------------------------------------  
			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD,wSettleCurrCode)
				SELECT 'S', 0, '', '', wOperateCompRID, wCompCName,	
					SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
					SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
					SUM(wCommissionDiffHKD) AS wCommissionDiffHKD, wSettleCurrCode
				FROM #sWinLossList 
				WHERE wRptType = 'D'
				GROUP BY wOperateCompRID, wCompCName, wSettleCurrCode
			--------------------------------------------------------------------------------------------------------  
			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD, wSettleCurrCode)
				SELECT 'B', 0, '', '', wOperateCompRID, wCompCName,			
					0 AS wRealWinLossHKD_CompAll, 0 AS wRealWinLossHKD,
					0 AS wRealWinLossDiffHKD, 0 AS wRealWinLossHKD_Final, 0 AS wCommissionDiffHKD, wSettleCurrCode
				FROM #sWinLossList WHERE wOperateCompRID IS NOT NULL
				GROUP BY wOperateCompRID, wCompCName, wSettleCurrCode
			--------------------------------------------------------------------------------------------------------  
		
			--INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
			--		wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD)
			--SELECT 'Z', 0, '', '',  9999999, '',			
			--	SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
			--	SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
			--	SUM(wCommissionDiffHKD) AS wCommissionDiffHKD
			--FROM #sWinLossList 
			--WHERE wRptType ='D';

			INSERT INTO #sWinLossList (wRptType, wOperateTranRID, wType, wRefNo, wOperateCompRID, wCompCName, wRealWinLossHKD_CompAll,
						wRealWinLossHKD, wRealWinLossDiffHKD, wRealWinLossHKD_Final, wCommissionDiffHKD,wSettleCurrCode)
				SELECT 'Z', 0, '', '',  9999999, '',			
					SUM(wRealWinLossHKD_CompAll) AS wRealWinLossHKD_CompAll, SUM(wRealWinLossHKD) AS wRealWinLossHKD,
					SUM(wRealWinLossDiffHKD) AS wRealWinLossDiffHKD, SUM(wRealWinLossHKD_Final) AS wRealWinLossHKD_Final,
					SUM(wCommissionDiffHKD) AS wCommissionDiffHKD,wSettleCurrCode
				FROM #sWinLossList 
				WHERE wRptType ='D'
				GROUP BY wSettleCurrCode;
		END


	END	
	--------------------------------------------------------------------------------------------------------  
	SELECT ROW_NUMBER() OVER (ORDER BY wOperateCompRID,wRptType) AS RowID, * 
		FROM #sWinLossList
		ORDER BY wOperateCompRID, wRptType, wEndDate, wRefNo, wSeqNo, wSectionNo
	--	*/


	IF OBJECT_ID('tempdb..#OperateList') IS NOT NULL
		DROP TABLE #OperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList
END





GO
