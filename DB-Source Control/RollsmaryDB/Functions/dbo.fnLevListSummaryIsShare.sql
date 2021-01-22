SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnLevListSummaryIsShare]
(
	@pYearMth		AS varchar(6),
	@pAgentCodeIn	AS varchar(14)
)
RETURNS INT
AS
BEGIN
	DECLARE @dDefaultMainCompNo AS int,
			@dCnt				AS int = 0,
			@dShareEndDate		AS datetime;

	SET @dDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, '');
	SELECT @dShareEndDate = wEndDate FROM mSettlePeriod WHERE wCompNo = @dDefaultMainCompNo AND wYear + wMonth = @pYearMth;

	SELECT @dCnt = COUNT(e.wAgentCodeIn)
		FROM eCreditTran AS e INNER JOIN
			 (SELECT wAgentCodeIn, MAX(wCurDateTime) AS wInputDateTime FROM eCreditTran
					WHERE CONVERT(DATE, wCurDateTime) <= @dShareEndDate AND wAgentCodeIn = @pAgentCodeIn
					GROUP BY wAgentCodeIn) AS c ON e.wAgentCodeIn=c.wAgentCodeIn AND e.wCurDateTime=c.wInputDateTime
		WHERE (e.wCapitalAmt > 0 OR e.wForeignCapitalAmt > 0)
			AND CONVERT(DATE,e.wCurDateTime) <= @dShareEndDate AND e.wAgentCodeIn = @pAgentCodeIn;

	IF @dCnt > 0 SET @dCnt = 1;
	RETURN @dCnt;
END


GO
