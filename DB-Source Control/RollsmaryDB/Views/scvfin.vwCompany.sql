SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwCompany] AS 
select RowID, wCompNo, wCName, wEName, wShortName, wCurrCode, wLocation, wRoomId, wCurrCodeAvailable, wCity, wStatus
from mCompany;
GO
