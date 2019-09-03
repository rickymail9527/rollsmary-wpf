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
	  ,[wCountryCode]
      ,[wCName]
      ,[wEName]
      ,[wDialCode]
    FROM [dbo].[mCountry]
    ORDER BY 
    	wDialCode, wSeqNo DESC, wCountryCode 
END

GO
