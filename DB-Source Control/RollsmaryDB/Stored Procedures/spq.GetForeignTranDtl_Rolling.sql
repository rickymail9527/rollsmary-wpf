SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTranDtl_Rolling]
(
	@pAgentCodeIn VARCHAR(14) = ''
	,@pForeignTourNo varchar(20) = ''
	,@pLocation varchar(15) = ''
	,@pPageSize INT = 20
	,@pPageNum INT = 1
)
AS
BEGIN
	WITH cteAllForeignTran AS (
	   SELECT RowID, wForeignTourNo, wRefNo, wForeignType, wCountryCode, wCustomerRID, wCustCName, wCustExtID, wCustExtName, 
	   wSPIOURefNo, wAgentCodeIn, wGameSiteCode FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT RowID, wForeignTourNo, wRefNo, wForeignType, wCountryCode, wCustomerRID, wCustCName, wCustExtID, wCustExtName, 
	   wSPIOURefNo, wAgentCodeIn, wGameSiteCode FROM arch.vwForeignTran AS vft
	),
	cteAllForeignTranAgent AS (
	   SELECT wForeignTranRID FROM dbo.eForeignTranAgent AS efta
	   UNION ALL
	   SELECT wForeignTranRID FROM arch.vwForeignTranAgent AS vfta
	),
	cteAllForeignTranDtl AS (
		  SELECT RowID, wForeignTranRID, wSeqNo, wRolling, wWinLoss, wStatusForeign FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT RowID, wForeignTranRID, wSeqNo, wRolling, wWinLoss, wStatusForeign FROM arch.vwForeignTranDtl AS vftd
	),
	cteForeignTranSeqNo AS (
		SELECT        
			wForeignTranRID, 
			MAX(wSeqNo) AS wLastSeqNo, 
			SUM(wRolling) AS wRolling,
			SUM(wWinLoss) AS wWinLoss
		FROM cteAllForeignTranDtl
		WHERE 
			(wStatusForeign <> '9')
		GROUP BY wForeignTranRID),
	cteMainCompInvolve AS (
		SELECT 
			DISTINCT wForeignTranRID
		FROM 
			cteAllForeignTranAgent
	),
	cteAllForeignTranDtlInOut AS (
		  SELECT wAmount, wForeignTranDtlRID, wInOutType FROM dbo.eForeignTranDtlInOut AS eftdio
		  UNION ALL
		  SELECT wAmount, wForeignTranDtlRID, wInOutType FROM arch.vwForeignTranDtlInOut AS vftdio
	), 
	cteCashInOutByForeignTranRID AS (
		SELECT
			dtl.wForeignTranRID, 
			d.RowID, 
			d.wForeignTourNo, 
			d.wRefNo, 
			SUM(inout.wAmount) AS totalCash
		FROM            
			cteAllForeignTranDtlInOut AS inout 
		INNER JOIN cteAllForeignTranDtl AS dtl 
			ON inout.wForeignTranDtlRID = dtl.RowID 
		INNER JOIN cteAllForeignTran AS d 
			ON dtl.wForeignTranRID = d.RowID
		WHERE        
			inout.wInOutType IN ('CASH', 'TIPS')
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
			cteAllForeignTranDtlInOut AS inout 
		INNER JOIN cteAllForeignTranDtl AS dtl 
			ON inout.wForeignTranDtlRID = dtl.RowID 
		INNER JOIN cteAllForeignTran AS d 
			ON dtl.wForeignTranRID = d.RowID
		WHERE
			inout.wInOutType = 'EXP'
		GROUP BY d.wForeignTourNo
	),cteData
	AS (

    SELECT 
	   otd.RowID, 
	   otd.wForeignTranRID, 
	   ISNULL(cashInout.totalCash , 0)AS wTotalCash, 
	   ot.wForeignType, 
	   ot.wForeignTourNo, 
	   ISNULL(expInout.wTotalTourExp , 0)AS wTotalTourExp, 
	   otd.wSeqNo, 
	   otd.wCompNo, 
	   otd.wCageCodeIn, 
	   otd.wCurDateTime, 
	   otd.wDate, 
	   otd.wShift, 
	   otd.wPeriodCodeIn,
	   otd.wAgentCodeIn, 
	   otd.wRemark, 
	   otd.wUpdBy, 
	   otd.wUpdDt, 
	   ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName) AS wAgentCode, 
	   ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName) AS wAgentCode_Display, 
	   ISNULL(ma.wCName, otd.wExternalAgentCodeName) AS wAgentCName, 
	   lu.wParentCode AS wLocation, 
	   ot.wCountryCode, 
	   ot.wCustomerRID, 
	   ISNULL(c.wCustCName, ot.wCustCName) AS wCustCName, 
	   ot.wCustExtID, 
	   ot.wCustExtName, 
	   ot.wRefNo, 
	   ot.wSPIOURefNo, 
	   ot.RowID AS wHRowID
    FROM cteAllForeignTran AS ot 
    INNER JOIN eForeignTranDtl AS otd 
	   ON ot.RowID = otd.wForeignTranRID
    LEFT OUTER JOIN cteCashInOutByForeignTranRID AS cashInout 
	   ON cashInout.wForeignTranRID = otd.wForeignTranRID
    LEFT OUTER JOIN cteExpInoutByForeignTranRID AS expInout 
	   ON expInout.wForeignTourNo = ot.wForeignTourNo 
    LEFT OUTER JOIN cteForeignTranSeqNo AS seq 
	   ON ot.RowID = seq.wForeignTranRID
    LEFT OUTER JOIN	mAgent AS ma 
	   ON otd.wAgentCodeIn = ma.wAgentCodeIn 
    LEFT OUTER JOIN	mCustomer AS c 
	   ON c.RowID = ot.wCustomerRID 
	   AND ot.wAgentCodeIn = c.wAgentCodeIn 
	   AND c.wStatus = 'A' 
    LEFT OUTER JOIN mUsr AS p 
	   ON p.RowID = otd.wUpdBy
    LEFT OUTER JOIN mLookUp AS lu 
	   ON lu.wType = 'F_GAMESITE' 
	   AND lu.wCode = ot.wGameSiteCode
    LEFT OUTER JOIN eForeignTranDtl AS otdLast 
	   ON ot.RowID = otdLast.wForeignTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
    LEFT OUTER JOIN mCurrency AS curCust 
	   ON curCust.wCurrCode = otdLast.wCustCurrCode
    LEFT OUTER JOIN mCurrency AS curCap 
	   ON curCap.wCurrCode = otdLast.wCapitalCurrCode
    LEFT OUTER JOIN dbo.mCompany AS comp
        ON otd.wGameSite = comp.wCompNo
        AND comp.wStatus = 'A'
        AND comp.wHaveStaff = 1
    LEFT OUTER JOIN cteMainCompInvolve AS cteInvolve
	   ON cteInvolve.wForeignTranRID = ot.RowID
    LEFT OUTER JOIN dbo.mUsr AS pS
        ON pS.RowID = otd.wStartBy
    LEFT OUTER JOIN dbo.mUsr AS pE
        ON pE.RowID = otd.wEndBy
	WHERE (
			otd.wAgentCodeIn = @pAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = ''
			)
		AND (
			ot.wForeignTourNo = @pForeignTourNo
			OR ISNULL(@pForeignTourNo, '') = ''
			OR @pForeignTourNo = ''
			)
		AND (
		    lu.wParentCode = @pLocation
			OR ISNULL(@pLocation,'') = ''
		    )
	),cteCnt
	AS (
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
