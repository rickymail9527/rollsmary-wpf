SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [uoa].[spqGetEliUoExpenseList] (
	@pEliteCodeIn VARCHAR(20)
	,@pAgentCodeIn VARCHAR(20)
	,@pYearMth VARCHAR(10)
	,@pBonusPtType VARCHAR(10)
	,@pExpType VARCHAR(10)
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
					wAgentCodeIn = ''
					OR wEliteCodeIn = @pAgentCodeIn
					)
				AND (
					wEliteCodeIn = ''
					OR wEliteCodeIn = @pEliteCodeIn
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

	IF @pBonusPtType = '0'
	BEGIN
		SELECT e.wVoucherDt
			,e.wVoucherNo
			,e.wShopName
			,c.wCName
			,e.wCustName
			,t.wRemainPointShare AS consumedPoint
		FROM @tempTable t
		INNER JOIN dbo.eExpTran e ON t.wEliteCodeIn = e.wEliteCodeIn
		INNER JOIN dbo.mCompany c ON e.wCompNo = c.wCompNo
		WHERE e.wExpType = @pExpType
			AND (
				wAgentCodeIn = ''
				OR e.wEliteCodeIn = @pAgentCodeIn
				)
			AND (
				e.wEliteCodeIn = ''
				OR e.wEliteCodeIn = @pEliteCodeIn
				)
	END
	ELSE IF @pBonusPtType = '1'
	BEGIN
		SELECT e.wVoucherDt
			,e.wVoucherNo
			,e.wShopName
			,c.wCName
			,e.wCustName
			,t.wRemainPointNonShare AS consumedPoint
		FROM @tempTable t
		INNER JOIN dbo.eExpTran e ON t.wEliteCodeIn = e.wEliteCodeIn
		INNER JOIN dbo.mCompany c ON e.wCompNo = c.wCompNo
		WHERE e.wExpType = @pExpType
			AND (
				e.wAgentCodeIn = ''
				OR e.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				e.wEliteCodeIn = ''
				OR e.wEliteCodeIn = @pEliteCodeIn
				)
	END
END
GO
