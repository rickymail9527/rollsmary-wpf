SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEventDtl_ByEventRid]
(
	@pEventRid BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
		
		WITH cteAllEventDtl AS (
		  SELECT eed.RowID,
			    eed.wCurDateTime,
			    eed.wEventRid,
			    eed.wEventRuleRid,
			    eed.wStatus,
			    eed.wUpdBy,
			    eed.wUpdDt FROM dbo.eEventDtl AS eed
		  UNION ALL
		  SELECT ved.RowID,
			    ved.wCurDateTime,
			    ved.wEventRid,
			    ved.wEventRuleRid,
			    ved.wStatus,
			    ved.wUpdBy,
			    ved.wUpdDt FROM arch.vwEventDtl AS ved
		)
		SELECT ee.RowID, ee.wCurDateTime, ee.wEventRid, ee.wEventRuleRid, ee.wStatus, ee.wUpdBy, ee.wUpdDt, mu.wCName AS wUpdByCName, mer.wDesc AS wEventRuleDesc, mer.wGiftType
		FROM cteAllEventDtl ee
		LEFT JOIN dbo.mUsr mu
		ON ee.wUpdBy = mu.RowID
		INNER JOIN dbo.mEventRule mer
		ON ee.wEventRuleRid = mer.RowID
		WHERE ee.wEventRid = @pEventRid
		AND ee.wStatus = 'A'
END
GO
