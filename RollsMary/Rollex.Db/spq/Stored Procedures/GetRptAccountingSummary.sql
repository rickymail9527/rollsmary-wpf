
CREATE PROCEDURE [spq].[GetRptAccountingSummary] 
(
	--版面：會計報表>會計總表
	@pYearMth VARCHAR(6)	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT	SUM(ert.wCustWinLoss) AS wWinLossAmt,
			SUM(ert.wRolling) AS wRollingAmt,
			0 AS wNumOfCustomers,
			ert.wCompNo,
			ert.wDate,
			CASE WHEN mc.wLocation = 'macau' THEN 'N' ELSE 'Y' END AS wIsForeign,
			mc.wCName as wCompCName
	FROM eRollTran ert
	INNER JOIN mCompany mc
		ON mc.wCompNo = ert.wCompNo
	WHERE LEFT(CONVERT(VARCHAR, ert.wDate, 112), 6) = @pYearMth
	GROUP BY	ert.wCompNo,
				ert.wDate,
				mc.wLocation,
				mc.wCName
	ORDER BY ert.wCompNo,
		ert.wDate
END