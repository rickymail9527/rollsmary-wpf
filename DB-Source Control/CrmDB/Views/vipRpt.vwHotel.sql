SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [vipRpt].[vwHotel]
AS
SELECT mh.RowID,
       mh.wName
FROM CRM.dbo.mHotel AS mh;


GO
