CREATE PROCEDURE [spq].[GetUoExpTranByAgentCodeInYearMth]
(
	@pAgentCodeIn	varchar(14),
	@pYearMth		varchar(6),
	@pDrinkGroup	int
)
AS
BEGIN	
	SELECT  e.RowID,e.wCurDateTime,e.wVoucherNo,em4.wCName,em2.wCName AS wExpCName,c.wCName AS wCompCName, cg.wCName AS wCageCName,
			e.wCustName,e.wAmount,e.wAgentCodeIn,e.wCompNo, e.wCageCodeIn, e.wPeriodCodeIn
	FROM    dbo.eExpTran AS e WITH (NOLOCK) LEFT OUTER JOIN
			dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
			dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
			dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo And em2.wCageCodeIn = e.wCageCodeIn
				AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
			dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wCageCodeIn = e.wCageCodeIn
				AND em4.wExpTypeCode = e.wExpTypeCode AND em4.wType = 'TYPE'
	INNER JOIN mCompany AS mc ON e.wCompNo = mc.wCompNo AND mc.wStatus = 'A' AND mc.wDrinkGrp = @pDrinkGroup
	INNER JOIN mSettlePeriod AS sp ON (sp.wYear + sp.wMonth) = @pYearMth AND e.wPeriodCodeIn = sp.wPeriodCodeIn
	WHERE e.wAgentCodeIn = @pAgentCodeIn
	ORDER BY e.wCurDateTime DESC
END
