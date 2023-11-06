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