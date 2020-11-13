SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentInfoByAgentCodeIn]
(
/*
	版面: 1.18 Get Agent Info By AgentCodeIn 獲取戶口帳戶資料 (按搜索戶口)

	EXEC [apiGet].[Finance_GetAgentInfoByAgentCodeIn] @pAgentCodeIn = '10000000010837'
*/
	@pAgentCodeIn		VARCHAR(14) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT  ISNULL(ma.wAgentCode,'') AS wAgentCode,
			ISNULL(ma.wAgentCode_Display,'') AS wAgentCode_Display,
			ISNULL(ma.wAgentCodeIn,'') AS wAgentCodeIn, 
			ISNULL(ma.wAgentCode_Old,'') AS wAgentCode_Old,
			ISNULL(ma.wCName,'') AS wCName,
			ISNULL(ma.wWrittenLang,'HKG') AS wWrittenLang,
			(
			CASE 
				WHEN ma.wWrittenLang = 'ENG'
				THEN 'en-US'
				WHEN ma.wWrittenLang = 'CHN'
				THEN 'zh-CN'
				WHEN ma.wWrittenLang = 'HKG'
				THEN 'zh-TW'
				WHEN ma.wWrittenLang = 'JPN'
				THEN 'jp-JP'
				WHEN ma.wWrittenLang = 'KOR'
				THEN 'ko-KO'
				WHEN ma.wWrittenLang = 'TH'
				THEN 'th-TH'
				ELSE 'zh-TW'
			END
			) wLang,
			ma.wType,
			ma.wAuthIdentity
	FROM  Rollsmary.dbo.mAgent ma 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wStatus = 'A'

END


GO
