SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountryCode] 
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	   [wCountryCode]
      ,[wCName]
      ,[wEName]
      ,[wDialCode]
    FROM [dbo].[mCountry]
    ORDER BY 
    	wSeqNo DESC, wCountryCode 
END
GO
