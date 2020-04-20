SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMS10MLossCutomerPreference]
(
    @pAgentCodeIn VARCHAR(14),
	@pSelectedTypes VARCHAR(1000)
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sAgentPreference TABLE(
		wPreferenceCd VARCHAR(50),
		wValue NVARCHAR(1000)
	)
	;WITH cte_selectedTypes AS (
		SELECT 
			CONCAT(item, '%') AS item
		FROM 
			dbo.fnSplit(@pSelectedTypes,'|') 
		WHERE 
			item <> ''
	)
	INSERT INTO
		@sAgentPreference
	SELECT
		wPreferenceCd,
		wValue
	FROM
		Rollsmary.dbo.mAgent AS ma WITH(NOLOCK)
	INNER JOIN
		Rollsmary.dbo.mAgentPreference AS map WITH(NOLOCK) ON ma.wAgentCodeIn = map.wRefRid
	WHERE
		ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER'
	AND
		wRefTable = 'mAgent'
	AND
		(
			ISNULL(@pSelectedTypes, '') = '' OR EXISTS (SELECT 1 FROM cte_selectedTypes st WHERE wPreferenceCd LIKE st.item)
		)
	AND
		wValue <> ''

	;WITH cte_org AS (
		SELECT       
			po.wParentCd,
			CAST(STRING_AGG(CASE po.wIsOthers WHEN 'Y' THEN wValue ELSE po.wCName END, ', ') AS NVARCHAR(4000)) AS RoutePath,
			MAX(po.wSeqNo) AS SeqNo
		FROM       
			Rollsmary.dbo.mPreferenceOptions po WITH(NOLOCK)
		INNER JOIN
			@sAgentPreference ap
		ON
			po.wPreferenceCd = ap.wPreferenceCd
		WHERE
			ap.wValue = 'Y' OR (po.wIsOthers = 'Y' AND ap.wValue <> '')
		GROUP BY
			po.wParentCd
		UNION ALL
		SELECT 
			e.wParentCd,
			CASE WHEN e.wParentCd = '' THEN CONCAT(e.wCName, ' > ', o.RoutePath) ELSE o.RoutePath END AS RoutePath,
			o.SeqNo AS SeqNo
		FROM 
			Rollsmary.dbo.mPreferenceOptions e WITH (NOLOCK)
		INNER JOIN 
			cte_org o 
		ON 
			o.wParentCd = e.wPreferenceCd
	)
	SELECT 
		RoutePath
	FROM 
		cte_org
	WHERE
		cte_org.wParentCd = ''
	ORDER BY
		cte_org.SeqNo
END;























GO
