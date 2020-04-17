SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTranDtl_ByRefNo]
(
	@pRefNo VARCHAR(20) = ''
	,@pPageSize INT = 20
	,@pPageNum INT = 1
)
AS
BEGIN
	;WITH cteAllForeignTran AS (
	   SELECT eft.wForeignTourNo, eft.wGameSiteCode, eft.wCustExtID, eft.wCustExtName, eft.wCustCName, eft.wRefNo, eft.wEndDate, eft.RowID, eft.wAgentCodeIn, eft.wCustomerRID FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT vft.wForeignTourNo, vft.wGameSiteCode, vft.wCustExtID, vft.wCustExtName, vft.wCustCName, vft.wRefNo, vft.wEndDate, vft.RowID, vft.wAgentCodeIn, vft.wCustomerRID FROM arch.vwForeignTran AS vft
	),
	cteAllForeignTranDtl AS (
		  SELECT eftd.RowID, eftd.wForeignTranRID, eftd.wSeqNo, eftd.wCurDateTime, eftd.wAgentCodeIn, eftd.wExternalAgentCodeName, eftd.wWinLoss, eftd.wStatusForeign, 
		  eftd.wStatusPlace, eftd.wUpdDt, eftd.wUpdBy, eftd.wCustCurrCode, eftd.wCapitalCurrCode FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT vftd.RowID, vftd.wForeignTranRID, vftd.wSeqNo, vftd.wCurDateTime, vftd.wAgentCodeIn, vftd.wExternalAgentCodeName, vftd.wWinLoss, vftd.wStatusForeign, 
		  vftd.wStatusPlace, vftd.wUpdDt, vftd.wUpdBy, vftd.wCustCurrCode, vftd.wCapitalCurrCode FROM arch.vwForeignTranDtl AS vftd
	),
	cteAllForeignTranDtlRoll AS (
		  SELECT wForeignTranDtlRID, wCapital, wRolling, wCommRate FROM dbo.eForeignTranDtlRoll AS eftdr
		  UNION ALL
		  SELECT wForeignTranDtlRID, wCapital, wRolling, wCommRate FROM arch.vwForeignTranDtlRoll AS vftdr
	),
	cteForeignTranRoll AS (
		SELECT 
			eftdr.wForeignTranDtlRID,
			SUM(eftdr.wCapital) AS wCapital,
			SUM(eftdr.wRolling) AS wRolling,
			SUM(eftdr.wCommRate) AS wCommRate
		FROM cteAllForeignTranDtlRoll eftdr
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
	FROM cteAllForeignTranDtl eftd
	INNER JOIN cteAllForeignTran eft
		ON eftd.wForeignTranRID = eft.RowID
	LEFT JOIN cteForeignTranRoll cftr
		ON cftr.wForeignTranDtlRID = eftd.RowID
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = eft.wAgentCodeIn	
	LEFT JOIN dbo.mLookUp AS lu 
		ON lu.wType = 'F_GAMESITE' 
		AND lu.wCode = eft.wGameSiteCode
	LEFT OUTER JOIN	dbo.mCustomer AS c 
		ON c.RowID = eft.wCustomerRID 
		AND eft.wAgentCodeIn = c.wAgentCodeIn 
		AND c.wStatus = 'A'
	LEFT JOIN dbo.mUsr AS p 
		ON p.RowID = eftd.wUpdBy
	LEFT JOIN dbo.mCurrency AS curCust 
		ON curCust.wCurrCode = eftd.wCustCurrCode
	LEFT JOIN dbo.mCurrency AS curCap 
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
		cd.wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

END
GO
