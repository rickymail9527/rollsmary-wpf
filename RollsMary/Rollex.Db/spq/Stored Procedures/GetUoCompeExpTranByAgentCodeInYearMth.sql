CREATE PROCEDURE [spq].[GetUoCompeExpTranByAgentCodeInYearMth]
(
	@pAgentCodeIn	VARCHAR(14),
	@pYearMth		VARCHAR(6),
	@pCompNo		INT
)
AS
BEGIN
	SELECT  e.RowID,e.wCompNo,e.wAgentCodeIn,e.wCurDateTime,e.wVoucherNo,e.wAmount,e.wShopName,
			e.wCustName, em2.wCName AS wExpCName,em4.wCName,e.wPeriodCodeIn,e.wExpGroup
	FROM    dbo.eExpTran AS e WITH (NOLOCK) LEFT OUTER JOIN
			dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
			dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wExpTypeCode = e.wExpTypeCode AND em4.wType = 'TYPE'
	WHERE e.wAgentCodeIn = @pAgentCodeIn AND 
	      SUBSTRING(e.wPeriodCodeIn, 4,6) = @pAgentCodeIn AND 
	      e.wExpGroup = 'UO'
	ORDER BY e.wCurDateTime DESC
END