SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvmd].[vwCompany]
AS 
SELECT
RowID, wCompNo, wCName, wEName, wShortName, wCurrCode, wLocation, wRoomId, wCurrCodeAvailable, wCity, wStatus
FROM
mCompany with (nolock)
GO
