SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_GetAgentDtlByCode]
(
	@pAgentCode NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;	
	
	;WITH cteQuestionnaire AS (
		SELECT 
			DISTINCT eqr.wAgentCodeIn 
		FROM dbo.eQuestionnaireResult eqr
	)
	SELECT 
		ma.RowID,
		ma.wAgentCode,
		ma.wAgentCode_Old,
		ma.wAgentCode_Src,
		ma.wAgentNo,
		ma.wCName,
		ma.wEName,
		ma.wGroupNo,
		ma.wCompNo,
		ma.wUpLvlAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wAddress,
		ma.wProvince,
		ma.wCity,
		ma.wNationality,
		ma.wPostalCode,
		ma.wCounty,
		ma.wOccupation,
		ma.wPost,
		ma.wAssetsReport,
		ma.wAgentCreateAmt,
		ma.wIsNameCardProvided,
		ma.wIsBindingMobileSunApps,
		ma.wRelation,
		ma.wRelativeName,
		ma.wRelativeDepartment,
		ma.wEmail,
		mae.wExpAutoPay,
		mae.wPlaceOfIssue,
		CASE WHEN cq.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END AS wIsQueProvided
	FROM dbo.mAgent ma
	INNER JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteQuestionnaire cq
		ON cq.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
		ma.wType IN ('AGENT')
		AND ma.wAgentCode = @pAgentCode
			
END
GO
