SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



create VIEW [mdRpt].[vwCompany_MD] AS 

SELECT 
wCompNo, 
wCName, 
wEName, 
wCurrCode, 
wLocation, 
wStatus 
FROM dbo.mCompany




GO
