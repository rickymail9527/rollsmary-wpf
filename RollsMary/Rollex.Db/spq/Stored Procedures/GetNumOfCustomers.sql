
CREATE PROCEDURE [spq].[GetNumOfCustomers]
	--版面：會計報表>會計總表
	@pYearMth VARCHAR(6)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT rtd.wDate,
		  COUNT(wAgentCodeIn) as wTotalCust
	FROM eRollTranDtl rtd
	WHERE LEFT(CONVERT(varchar, rtd.wDate,112),6)= @pYearMth
	GROUP BY rtd.wDate
	order by rtd.wDate

END