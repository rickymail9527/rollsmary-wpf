SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetEvent_ByRowID] (@pRowID BIGINT)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	WITH cteAllEvent AS (
	   SELECT ee.RowID,
			ee.wName,
			ee.wCurDateTime,
			ee.wDeptRid,
			ee.wStartDate,
			ee.wEndDate,
			ee.wGiftExpireDt,
			ee.wStatus,
			ee.wUpdBy,
			ee.wUpdDt FROM dbo.eEvent AS ee
	   UNION ALL
	   SELECT ve.RowID,
			ve.wName,
			ve.wCurDateTime,
			ve.wDeptRid,
			ve.wStartDate,
			ve.wEndDate,
			ve.wGiftExpireDt,
			ve.wStatus,
			ve.wUpdBy,
			ve.wUpdDt FROM arch.vwEvent AS ve
	)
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
	FROM cteAllEvent ee
	WHERE ee.RowID = @pRowID
END
GO
