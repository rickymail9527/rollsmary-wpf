SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoCompeExpTranByAgentCodeInYearMth]
(
	@pAgentCodeIn	VARCHAR(14),
	@pYearMth		VARCHAR(6),
	@pCompNo		INT
)
AS
BEGIN
	WITH cteAllExpTran AS (
		  SELECT eet.RowID, eet.wCompNo, eet.wAgentCodeIn, eet.wCurDateTime, eet.wVoucherNo, eet.wAmount, eet.wShopName, eet.wCustName,
		  eet.wPeriodCodeIn, eet.wExpGroup, eet.wExpCode, eet.wExpTypeCode FROM dbo.eExpTran AS eet WITH (NOLOCK)
		  UNION ALL
		  SELECT vet.RowID, vet.wCompNo, vet.wAgentCodeIn, vet.wCurDateTime, vet.wVoucherNo, vet.wAmount, vet.wShopName, vet.wCustName,
		  vet.wPeriodCodeIn, vet.wExpGroup, vet.wExpCode, vet.wExpTypeCode FROM arch.vwExpTran AS vet WITH (NOLOCK)
	)
	SELECT  e.RowID,e.wCompNo,e.wAgentCodeIn,e.wCurDateTime,e.wVoucherNo,e.wAmount,e.wShopName,
			e.wCustName, em2.wCName AS wExpCName,em4.wCName,e.wPeriodCodeIn,e.wExpGroup
	FROM    cteAllExpTran AS e LEFT OUTER JOIN
			dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
			dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wExpTypeCode = e.wExpTypeCode AND em4.wType = 'TYPE'
	WHERE e.wAgentCodeIn = @pAgentCodeIn AND 
	      SUBSTRING(e.wPeriodCodeIn, 4,6) = @pAgentCodeIn AND 
	      e.wExpGroup = 'UO'
	ORDER BY e.wCurDateTime DESC
END
GO
