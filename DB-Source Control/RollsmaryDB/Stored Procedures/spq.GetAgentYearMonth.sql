SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentYearMonth]
(
    @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON;
SET FMTONLY OFF;

DECLARE
	@sYear VARCHAR(4),
	@sMonth VARCHAR(2),
	@sStartYearMonth VARCHAR(6),
	@sCurrentYearMonth VARCHAR(6),
	@sNow DATE = dbo.fnUTC8Now();

CREATE TABLE #sYearMonth ( wYearMonth VARCHAR(6) );

SELECT
	@sYear = LEFT(CAST(ma.wCreateDate AS VARCHAR(10)), 4),
	@sMonth = SUBSTRING(CAST(ma.wCreateDate AS VARCHAR(10)), 6, 2)
FROM
	dbo.mAgent AS ma
WHERE
	ma.wAgentCodeIn = @pAgentCodeIn;

SET @sStartYearMonth = CONCAT(@sYear, @sMonth);

SELECT
	@sCurrentYearMonth = CONCAT(LEFT(CAST(@sNow AS VARCHAR(10)), 4), SUBSTRING(CAST(@sNow AS VARCHAR(10)), 6, 2));

INSERT	INTO #sYearMonth
		( wYearMonth )
VALUES
		( @sStartYearMonth );

WHILE @sStartYearMonth != @sCurrentYearMonth
	BEGIN	
		SET @sStartYearMonth = dbo.fnAddYearMth(@sStartYearMonth, 1);

		INSERT	INTO #sYearMonth
				( wYearMonth )
		VALUES
				( @sStartYearMonth );
	END;

SELECT * FROM #sYearMonth AS sym ORDER BY sym.wYearMonth DESC;

IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
	DROP TABLE #sYearMonth;
END


GO
