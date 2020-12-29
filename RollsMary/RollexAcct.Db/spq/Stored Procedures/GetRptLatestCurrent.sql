------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Sum
-- Procedure Name: [spq].[GetLatestCurrent]
------------------------------------------------------------------------------------------------------------------------
/*
	exec spq.GetLatestCurrent '201501'
*/
CREATE PROCEDURE [spq].[GetRptLatestCurrent] (
   @pYearMth VARCHAR(6)
)
AS
SET NOCOUNT ON
SET XACT_ABORT ON

BEGIN TRY
	SELECT wCurrCode,
		(CASE WHEN wCurrCode = 'HKD' THEN 1 ELSE (CASE WHEN wCurrCode = 'MOP' THEN 1.03 ELSE wCurrRate END) END) AS wCurrRate
	FROM GlVouDtl
	WHERE RowID IN (
			SELECT MAX(RowID)
			FROM GlVouDtl
			GROUP BY wCurrCode
			)

	RETURN 0
END TRY

BEGIN CATCH
	RETURN - 1
END CATCH