SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [testmdRpt].[vwCompany_MD] AS 

SELECT 
wCompNo , 
wCName, 
wEName, 
wCurrCode AS a
FROM dbo.mCompany








GO
