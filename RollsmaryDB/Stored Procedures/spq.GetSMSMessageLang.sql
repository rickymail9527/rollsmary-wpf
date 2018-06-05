SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSMessageLang]
	@pRefRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteAllSMSDtl AS
	(
		Select RowID, wRefRowID, wLang from eSMSDtl WITH (nolock)
		UNION ALL
		Select RowID, wRefRowID, wLang from arch.vwSMSDtl WITH (nolock)
	), cteAllSMSMessage AS (
		SELECT RowID, wRefRowID, wLang, wMessage FROM dbo.eSMSMessage AS esms WITH (nolock)
		UNION ALL
		SELECT RowID, wRefRowID, wLang, wMessage FROM arch.vwSMSMessage AS vsms WITH (nolock)
	),
	cteData AS
	(
		SELECT es.[RowID]
			,es.[wRefRowID]
			,es.[wLang]
			,es.[wMessage]
		FROM cteAllSMSMessage AS es
		LEFT JOIN cteAllSMSDtl AS el
			ON es.wRefRowID = el.wRefRowID AND
				es.wLang = el.wLang
		WHERE es.wRefRowID = @pRefRowID
	),cteCnt AS(
		SELECT COUNT(*) AS wRecordCount FROM cteData
		)
	SELECT * FROM cteData,cteCnt
END
GO
