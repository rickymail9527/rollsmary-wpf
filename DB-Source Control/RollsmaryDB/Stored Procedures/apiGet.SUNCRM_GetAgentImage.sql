SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentImage]
(
	/*
		SUN CRM 1.3 GetAgentImage

		exec [apiGet].[SUNCRM_GetAgentImage] '1000010180', 'O'
		exec [apiGet].[SUNCRM_GetAgentImage] '1000010180', 'M'
		exec [apiGet].[SUNCRM_GetAgentImage] '1000010180', 'S'
	*/

	@pAgentCodeIn AS		VARCHAR(14)--,
	--@pSizeType AS CHAR(1) = 'O'
)
AS
BEGIN

	;WITH cteFilter AS (
		SELECT  ROW_NUMBER() OVER (PARTITION BY wType ORDER BY wUpdDt desc) RN  ,
			wType,
			ISNULL(wDocName, '') AS wDocName,
			wDocExt,
			wFileData--,
			--wGuid,
			--wSizeType
		FROM RollsMary_Doc.dbo.eDocument
		WHERE wRefRID = @pAgentCodeIn
			AND wCategory = 'Agent'
			AND wStatus = 'A'
			AND wType IN ('ID', 'PASSPORT', 'PHOTO')
			AND ('O' = wSizeType OR ISNULL(wGuid,'') = '')
	)
			
	SELECT * FROM cteFilter WHERE cteFilter.RN = 1 	
END

GO
