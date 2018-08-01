SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLang]
	
AS
BEGIN
	SELECT 
	   [RowID]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wLangCode]
      ,[wCName]
      ,[wEName]
      ,[wUpdBy]
      ,[wUpdDt]
	FROM [dbo].[mAgentLang]
END

GO
