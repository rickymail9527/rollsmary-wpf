
CREATE PROCEDURE [spq].[GetEvent_ByRowID] (@pRowID BIGINT)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT ee.RowID,
		ee.wName,
		ee.wCurDateTime,
		ee.wDeptRid,
		ee.wStartDate,
		ee.wEndDate,
		ee.wGiftExpireDt,
		ee.wStatus,
		ee.wUpdBy,
		ee.wUpdDt
	FROM dbo.eEvent ee
	WHERE ee.RowID = @pRowID
END