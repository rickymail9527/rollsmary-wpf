SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW
[scvmd].[vwCountry]
AS 
SELECT
RowID, wCountryCode, wCName, wEName, wDialCode 
FROM
mCountry with (nolock)
GO
