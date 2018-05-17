CREATE PROCEDURE [spq].[GetEventDtl_ByEventRid]
(
	@pEventRid BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
		SELECT ee.RowID, ee.wCurDateTime, ee.wEventRid, ee.wEventRuleRid, ee.wStatus, ee.wUpdBy, ee.wUpdDt, mu.wCName AS wUpdByCName, mer.wDesc AS wEventRuleDesc, mer.wGiftType
		FROM dbo.eEventDtl ee
		LEFT JOIN dbo.mUsr mu
		ON ee.wUpdBy = mu.RowID
		INNER JOIN dbo.mEventRule mer
		ON ee.wEventRuleRid = mer.RowID
		WHERE ee.wEventRid = @pEventRid
		AND ee.wStatus = 'A'
END