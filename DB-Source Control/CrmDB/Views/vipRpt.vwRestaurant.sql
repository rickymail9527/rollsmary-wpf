SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [vipRpt].[vwRestaurant]
AS
SELECT mr.RowID,
       mr.wName
FROM dbo.mRestaurant AS mr;


GO
