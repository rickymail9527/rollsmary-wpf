SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [uoa].[spqGetEliUoExpenseGroupSummary] (
	@pEliteCodeIn VARCHAR(20)
	,@pAgentCodeIn VARCHAR(20)
	,@pYearMth VARCHAR(10)
	)
AS
BEGIN
	DECLARE @sDefaultMainCompNo INT
	DECLARE @dStartDateTime DATETIME
	DECLARE @dEndDateTime DATETIME

	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, '')

	SELECT @dStartDateTime = wStartDateTime
		,@dEndDateTime = wEndDateTime
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
		AND wyear + wMonth = @pYearMth

	DECLARE @pMsg VARCHAR(100)
	DECLARE @pxML NVARCHAR(max)

	SET @pxML = (
			SELECT convert(BIGINT, wEliteCodeIn) AS wEliteCodeIn
			FROM Rollex.dbo.mcustomer
			WHERE (
					wEliteCodeIn = ''
					OR wEliteCodeIn = @pEliteCodeIn
					)
				AND (
					wAgentCodeIn = ''
					OR wAgentCodeIn = @pAgentCodeIn
					)
			FOR XML path('Item')
				,Root('List')
			)

	DECLARE @tempTable TABLE (
		wEliteCodeIn VARCHAR(20)
		,wRemainPointShare DECIMAL(18, 2)
		,wRemainPointNonShare DECIMAL(18, 2)
		,wCreditGrantedShare DECIMAL(18, 2)
		,wCreditGrantedNonShare DECIMAL(18, 2)
		)

	INSERT INTO @tempTable (
		wEliteCodeIn
		,wRemainPointShare
		,wRemainPointNonShare
		,wCreditGrantedShare
		,wCreditGrantedNonShare
		)
	EXEC EliteCard.[dbo].[spqElitePointInfoByMonth] @pEliteCodeIn = @pxML
		,@pStartDateTime = @dStartDateTime
		,@pEndDateTime = @dEndDateTime
		,@pMsg = @pMsg OUTPUT

	--select * from @tempTable
	SELECT e.wEliteCodeIn AS wEliteCodeIn
		,c.wCustCName AS custCName
		,sum(t.wRemainPointShare) AS remainPointShare
		,sum(t.wRemainPointNonShare) AS remainPointNonShare
		,sum(t.wCreditGrantedShare) AS creditGrantedShare
		,sum(t.wCreditGrantedNonShare) AS creditGrantedNonShare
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
				END) AS shareExpense
		,SUM(CASE 
				WHEN p.wDrinkGrp = 1
					AND wExpGroup != 'UO'
					THEN isnull(wAmount, 0)
				ELSE 0
				END) AS nonshareExpense
		,SUM(CASE 
				WHEN wExpGroup = 'UO'
					AND wDeductType != 'X'
					AND wExpType = 'E'
					THEN isnull(wAmount, 0)
				ELSE 0
				END) AS shareCardExpense
	FROM dbo.eExpTran e
	INNER JOIN mCustomer c ON c.wEliteCodEIn = e.wEliteCodeIn
	INNER JOIN mCompany p ON p.wCompNo = e.wCompNo
	LEFT JOIN mSettlePeriod s ON s.wPeriodCodeIn = e.wPeriodCodeIn
	INNER JOIN @tempTable t ON e.wEliteCodeIn = t.wEliteCodeIn
	WHERE (
			e.wEliteCodeIn = ''
			OR e.wEliteCodeIn = @pEliteCodeIn
			)
		AND (
			e.wAgentCodeIn = ''
			OR e.wAgentCodeIn = @pAgentCodeIn
			)
		AND e.wAgentCodeIn = c.wAgentCodeIn
		AND s.wYear + s.wMonth = @pYearMth
	GROUP BY e.wEliteCodeIn
		,c.wCustCName
END
GO
