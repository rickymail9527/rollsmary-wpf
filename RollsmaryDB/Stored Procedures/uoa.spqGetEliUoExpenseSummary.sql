SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [uoa].[spqGetEliUoExpenseSummary] (
	@pEliteCodeIn VARCHAR(14)
	,@pAgentCodeIn varchar(14)
	,@pYearMth varchar(6)
	)
AS
BEGIN
	SELECT c.wEliteCodEIn AS wEliteCodEIn
		,c.wCustCName AS wCustCName
		,SUM(CASE 
				WHEN p.wDrinkGrp = 0
					AND (
						wExpGroup != 'UO'
						OR (
							wExpGroup = 'UO'
							AND wDeductType != 'X'
							AND wExpType = 'I'
							)
						)
					THEN isnull(wAmount, 0)
				ELSE 0
				END) AS wMonthlyExp_Share
		,SUM(CASE 
				WHEN p.wDrinkGrp = 1
					AND wExpGroup != 'UO'
					THEN isnull(wAmount, 0)
				ELSE 0
				END) AS wMonthlyExp_NonShare
	FROM eExpTran e
	INNER JOIN mCustomer c ON c.wEliteCodeIn = e.wEliteCodeIn
	INNER JOIN mCompany p ON p.wCompNo = e.wCompNo
	LEFT JOIN mSettlePeriod s ON s.wPeriodCodeIn = e.wPeriodCodeIn
	WHERE (
			e.wEliteCodeIn = @pEliteCodeIn
			OR e.wEliteCodeIn = ''
			)
		AND (
			e.wAgentCodeIn = @pAgentCodeIn
			OR e.wAgentCodeIn = ''
			)
		AND e.wAgentCodeIn = c.wAgentCodeIn
		AND s.wYear + s.wMonth = @pYearMth
		group by c.wEliteCodEIn, c.wCustCName
END




GO
