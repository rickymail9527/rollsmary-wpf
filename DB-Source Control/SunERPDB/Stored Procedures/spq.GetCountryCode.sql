SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountryCode] 
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	   [RowID]
	  ,[wCountryCode] AS CountryCode
      ,[wCName] AS CName
      ,[wEName] AS EName
      ,[wDialCode] AS DialCode
    FROM RollsMary.[dbo].[mCountry]
    ORDER BY 
    	wDialCode, wSeqNo DESC, wCountryCode 
END


GO
