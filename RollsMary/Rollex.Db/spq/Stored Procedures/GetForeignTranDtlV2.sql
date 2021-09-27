CREATE  PROCEDURE [spq].[GetForeignTranDtlV2]
(
/*
		版面:	海外管理,海外管理->海外記錄,海外管理->詳情
		Remark:	
		exec  [spq].[GetForeignTranDtlV2] NULL,'',NULL,NULL,NULL,'','','N','','','',20,1
*/
	@pAgentCodeIn VARCHAR(14) = ''
	,@pRefNo VARCHAR(20) = ''
	,@pStartDate DATETIME2 = ''
	,@pEndDate DATETIME2 = ''
	,@pSettleDate DATETIME2 = ''
	,@pStatus VARCHAR(20) = ''
	,@pForeignTourNo VARCHAR(20) = ''
	,@pIsShowAll CHAR(1) = 'N'
	,@pIsTourFinish VARCHAR(1) = 'N'
	,@pGameSite VARCHAR(50)
	,@pLineGrp	NVARCHAR(10)		--20170522  R#31791  加上wLineGrp處理
	,@pPageSize INT = 20
	,@pPageNum INT = 1
)
AS
BEGIN
	;WITH cteForeignTranDtlMaxSeq AS (
	SELECT 
		eftd.wForeignTranRID, 
		MAX(eftd.wSeqNo) AS wMaxSeqNo,
		SUM(ISNULL(eftdr.wRolling, 0)) AS wRolling,
		SUM(ISNULL(eftdr.wCapital, 0)) AS wCapital,
		SUM(ISNULL(eftdr.wCommRate, 0)) AS wCommRate,
		SUM(wWinLoss) AS wWinLoss
	FROM dbo.eForeignTranDtl eftd
	LEFT JOIN dbo.eForeignTranDtlRoll eftdr
		ON eftd.RowID = eftdr.wForeignTranDtlRID
	--WHERE 
	--	(wStatusForeign <> '9')
	GROUP BY eftd.wForeignTranRID
	),
	cteForeignTranRoll AS (
		SELECT 
			eftdr.wForeignTranDtlRID,
			SUM(eftdr.wCapital) AS wCapital,
			SUM(eftdr.wRolling) AS wRolling
		FROM dbo.eForeignTranDtlRoll eftdr
		GROUP BY eftdr.wForeignTranDtlRID
	),
	cteCashInOutByForeignTranRID AS (
		SELECT
			dtl.wForeignTranRID, 
			d.RowID, 
			d.wForeignTourNo, 
			d.wRefNo, 
			SUM(inout.wAmount) AS totalCash
		FROM            
			eForeignTranDtlInOut AS inout 
		INNER JOIN	eForeignTranDtl AS dtl 
			ON inout.wForeignTranDtlRID = dtl.RowID 
		INNER JOIN eForeignTran AS d 
			ON dtl.wForeignTranRID = d.RowID
		WHERE        
			inout.wInOutType IN ('CASH', 'TIPS', 'CASHI', 'REDEN', 'PCASH', 'EXPRE')
		GROUP BY 
			d.wRefNo, 
			d.wForeignTourNo, 
			dtl.wForeignTranRID, 
			d.RowID), 
	cteExpInoutByForeignTranRID AS (
		SELECT
			d.wForeignTourNo, 
			SUM(inout.wAmount) AS wTotalTourExp
		FROM
			eForeignTranDtlInOut AS inout 
		INNER JOIN eForeignTranDtl AS dtl 
			ON inout.wForeignTranDtlRID = dtl.RowID 
		INNER JOIN eForeignTran AS d 
			ON dtl.wForeignTranRID = d.RowID
		WHERE
			inout.wInOutType = 'EXP'
		GROUP BY d.wForeignTourNo
	),
	cteStatus AS(
		SELECT * FROM dbo.fnSplit(ISNULL(@pStatus,''),',')
	),
	cteGameSite AS (
		SELECT * FROM dbo.fnSplit(ISNULL(@pGameSite,''),',')
	),
	cteData	AS (
	SELECT 
		eftd.RowID,
		eftd.wForeignTranRID,
		ISNULL(cashInout.totalCash , 0)AS wTotalCash,
		ISNULL(expInout.wTotalTourExp , 0)AS wTotalTourExp, 
		eft.wForeignTourNo,
		eftd.wSeqNo,
		eftd.wCurDateTime,
		eft.wGameSiteCode,
		lu.wTitle AS wGameSiteName,
		eftd.wAgentCodeIn,
		(CASE WHEN ISNULL(eft.wCustExtID, '') <> '' THEN 
			  eft.wCustExtName 
		   ELSE 
			  ISNULL(c.wCustCName, eft.wCustCName) 
		   END) AS wCustomerName_Mix,
		ISNULL(ma.wAgentCode, eftd.wExternalAgentCodeName) AS wAgentCode, 
		ISNULL(ma.wAgentCode_Display, eftd.wExternalAgentCodeName) AS wAgentCode_Display, 
		ISNULL(ma.wCName, eftd.wExternalAgentCodeName) AS wAgentCName,
		eft.wRefNo,
		ISNULL(cftr.wCapital, eftd.wCapital) AS wCapital, 
		ISNULL(cftr.wRolling, eftd.wRolling) AS wRolling,
		eftd.wWinLoss,
		eftd.wStatusForeign,
		eftd.wStatusPlace,
		eft.wEndDate,
		p.wCName AS wUpdCName,
		eftd.wUpdDt,

		curCust.wCName AS wLastSeqCustCurrencyCName,
		curCap.wCName AS wLastSeqCapitalCurrencyCName,
		dbo.fnZeroThanOneElseValue(eftd.wCustFxRate) / dbo.fnZeroThanOneElseValue(eftd.wCustFxRateDiv) AS wLastSeqCustFxRate, 
		dbo.fnZeroThanOneElseValue(eftd.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(eftd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate,
		ISNULL(cftr.wCapital, eftd.wCapital) AS wLastSeqCapital,
		ISNULL(cftd.wRolling, 0) AS wTotalCurRolling, 
		ISNULL(cftd.wWinLoss, 0) AS wTotalCurWinLoss,
		ISNULL(cftd.wCommRate, 0) AS wLastSeqCommRate,
		eftd.wIsTourFinish
	FROM dbo.eForeignTranDtl eftd
	INNER JOIN dbo.eForeignTran eft
		ON eftd.wForeignTranRID = eft.RowID
	INNER JOIN cteForeignTranDtlMaxSeq cftd
		ON cftd.wForeignTranRID = eft.RowID
	LEFT JOIN cteForeignTranRoll cftr
		ON cftr.wForeignTranDtlRID = eftd.RowID
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = eft.wAgentCodeIn
	LEFT JOIN cteCashInOutByForeignTranRID AS cashInout 
		ON cashInout.wForeignTranRID = eftd.wForeignTranRID
	LEFT JOIN cteExpInoutByForeignTranRID AS expInout 
		ON expInout.wForeignTourNo = eft.wForeignTourNo 
	LEFT JOIN mLookUp AS lu 
		ON lu.wType = 'F_GAMESITE' 
		AND lu.wCode = eft.wGameSiteCode
	LEFT OUTER JOIN	mCustomer AS c 
		ON c.RowID = eft.wCustomerRID 
		AND eft.wAgentCodeIn = c.wAgentCodeIn 
		AND c.wStatus = 'A'
	LEFT JOIN mUsr AS p 
		ON p.RowID = eftd.wUpdBy
	LEFT JOIN mCurrency AS curCust 
		ON curCust.wCurrCode = eftd.wCustCurrCode
	LEFT JOIN mCurrency AS curCap 
		ON curCap.wCurrCode = eftd.wCapitalCurrCode
	LEFT JOIN cteStatus cs
		ON cs.item = eftd.wStatusForeign
	LEFT JOIN cteGameSite cg
		ON cg.item = eft.wGameSiteCode
	WHERE 
		(
			eftd.wSeqNo = cftd.wMaxSeqNo
			OR @pIsShowAll = 'Y')
		AND (
			eftd.wAgentCodeIn = @pAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = '')
		AND (
			eft.wRefNo = @pRefNo
			OR ISNULL(@pRefNo, '') = '')
		AND (
			eft.wEndDate = @pSettleDate
			OR ISNULL(@pSettleDate, '') = '')
		AND (
			@pStatus = '' OR cs.item IS NOT NULL)
		AND (
			eft.wForeignTourNo = @pForeignTourNo
			OR ISNULL(@pForeignTourNo, '0') = '0'
			OR @pForeignTourNo = '')
		AND (
			(eft.wCurDateTime BETWEEN @pStartDate AND @pEndDate)
			OR ISNULL(@pStartDate, '') = '')
		AND (
			@pIsTourFinish = ''
			OR eftd.wIsTourFinish = @pIsTourFinish)
		AND (
			@pGameSite = '' OR cg.item IS NOT NULL)
		AND (
			@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp	--20170522  R#31791  加上wLineGrp處理
		)
	),
	cteCnt AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd
		,cteCnt cc
	ORDER BY 
		wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

END

GO


