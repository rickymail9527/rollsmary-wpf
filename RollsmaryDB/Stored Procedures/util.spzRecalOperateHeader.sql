SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzRecalOperateHeader]
(
	@pUpdate		BIT = 0
)
AS
BEGIN

    
IF @pUpdate = 1 BEGIN
            ;WITH cteUpdateHeader AS (
            	SELECT
                	wOperateTranRID, 
                	wCapitalHKD = SUM(wCapital * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)),
                    wRollingHKD = SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)),
                    wWinLossHKD = SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv))
                FROM
		            eOperateTranDtl
                GROUP BY
                	wOperateTranRID
            )
            
UPDATE
	ot
SET
	wCapitalHKD = ROUND(otd.wCapitalHKD, -2),
    wRollingHKD = ROUND(otd.wRollingHKD, -2),
    wWinLossHKD = ROUND(otd.wWinLossHKD, -2)
FROM
	eOperateTran ot
INNER JOIN
	cteUpdateHeader otd ON ot.RowID = otd.wOperateTranRID
WHERE
	ISNULL(ot.wCapitalHKD, 0) != ROUND(ISNULL(otd.wCapitalHKD, 0), -2) OR
    ISNULL(ot.wRollingHKD, 0) != ROUND(ISNULL(otd.wRollingHKD, 0), -2) OR
    ISNULL(ot.wWinLossHKD, 0) != ROUND(ISNULL(otd.wWinLossHKD, 0), -2)
END
ELSE BEGIN
            ;WITH cteUpdateHeader AS (
            	SELECT
                	wOperateTranRID, 
                	wCapitalHKD = SUM(wCapital * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)),
                    wRollingHKD = SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)),
                    wWinLossHKD = SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv))
                FROM
		            eOperateTranDtl
                GROUP BY
                	wOperateTranRID
            )

SELECT
	ot.*,
	wCapitalHKD = ROUND(otd.wCapitalHKD, -2),
    wRollingHKD = ROUND(otd.wRollingHKD, -2),
    wWinLossHKD = ROUND(otd.wWinLossHKD, -2)
FROM
	eOperateTran ot
INNER JOIN
	cteUpdateHeader otd ON ot.RowID = otd.wOperateTranRID
WHERE
	ISNULL(ot.wCapitalHKD, 0) != ROUND(ISNULL(otd.wCapitalHKD, 0), -2) OR
    ISNULL(ot.wRollingHKD, 0) != ROUND(ISNULL(otd.wRollingHKD, 0), -2) OR
    ISNULL(ot.wWinLossHKD, 0) != ROUND(ISNULL(otd.wWinLossHKD, 0), -2)

END



END



GO
