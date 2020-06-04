SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnCountryCodeToLangCode] (
	@pCountryCode VARCHAR(10)
)
RETURNS varchar(30)
AS
BEGIN

	RETURN CASE 
		WHEN @pCountryCode = 'ENG' THEN 'en-US' 
		WHEN @pCountryCode = 'CHN' THEN 'zh-CN'
		WHEN @pCountryCode = 'HKG' THEN 'zh-TW'
		WHEN @pCountryCode = 'JPN' THEN 'jp-JP'
		WHEN @pCountryCode = 'KOR' THEN 'ko-KO'
		WHEN @pCountryCode = 'TH' THEN 'th-TH'

	END;

END
GO
