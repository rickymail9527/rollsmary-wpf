SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [eli].[vwCompany]
AS 
SELECT     c.RowID, c.wCompNo, c.wCName, c.wEName, c.wShortName, c.wSortSeq, c.wCurrCode, c.wLocation, c.wStatus, c.wTerminateDate, c.wCageCount, c.wUpdBy, 
           c.wUpdDt, p.wCName AS wUpdCName, p.wName AS wUpdEName
FROM       dbo.mCompany AS c LEFT OUTER JOIN
           dbo.mUsr AS p ON p.RowID = c.wUpdBy






GO
