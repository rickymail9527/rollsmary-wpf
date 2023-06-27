SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[GetSystemMaintenance]
(
	/*
		Get System Maintenance 系統維護-獲取維護詳情

		EXEC [apiGet].[GetSystemMaintenance] @pLangCode = 'zh-TW'
	*/

	@pLangCode        VARCHAR(10) 
)
AS

BEGIN

	IF @pLangCode IS NULL OR @pLangCode = '' --OR @pLangCode NOT IN ('en-GB', 'en-US','ja-JP','ko-KR', 'th-TH', 'zh-CN', 'zh-TW') 
	OR 
	(SELECT 1 FROM dbo.SupremeSystemMaintenance ssm  WHERE @pLangCode = ssm.LangCode AND ssm.RecStatus = 'A' ) IS NULL

	BEGIN
		SET @pLangCode = 'en-US'
	END
	
	SELECT 
	(SELECT CASE WHEN st.ItemValue = 'N' THEN 'false' ELSE 'ture' END FROM dbo.SysTable st WHERE st.ItemCode = 'SUPREME_IN_MAINTENANCE') AS IsMaintenance , 
	MessageText FROM dbo.SupremeSystemMaintenance ssm  
	WHERE (@pLangCode = '' OR @pLangCode = ssm.LangCode)
	AND ssm.RecStatus = 'A' 

END
GO
