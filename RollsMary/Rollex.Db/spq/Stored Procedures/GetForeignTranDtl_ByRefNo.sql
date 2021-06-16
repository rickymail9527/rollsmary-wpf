CREATE PROCEDURE [spq].[GetForeignTranDtl_ByRefNo]
(
	@pRefNo VARCHAR(20) = ''
	,@pPageSize INT = 20
	,@pPageNum INT = 1
)
AS
BEGIN
	;WITH cteForeignTranRoll AS (
		SELECT 
			eftdr.wForeignTranDtlRID,
			SUM(eftdr.wCapital) AS wCapital,
			SUM(eftdr.wRolling) AS wRolling,
			SUM(eftdr.wCommRate) AS wCommRate
		FROM dbo.eForeignTranDtlRoll eftdr
		GROUP BY eftdr.wForeignTranDtlRID
	),
	cteData	AS (
	SELECT 
		eftd.RowID,
		eftd.wForeignTranRID,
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
		ISNULL(cftr.wCapital, 0) AS wCapital, 
		ISNULL(cftr.wRolling, 0) AS wRolling,
		eftd.wWinLoss,
		eftd.wStatusForeign,
		eftd.wStatusPlace,
		eft.wEndDate,
		p.wCName AS wUpdCName,
		eftd.wUpdDt
	FROM dbo.eForeignTranDtl eftd
	INNER JOIN dbo.eForeignTran eft
		ON eftd.wForeignTranRID = eft.RowID
	LEFT JOIN cteForeignTranRoll cftr
		ON cftr.wForeignTranDtlRID = eftd.RowID
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = eft.wAgentCodeIn	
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

	WHERE 
		eft.wRefNo = @pRefNo		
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