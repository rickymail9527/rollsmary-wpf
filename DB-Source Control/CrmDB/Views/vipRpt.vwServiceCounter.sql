SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [vipRpt].[vwServiceCounter]
AS
SELECT RowID,
       wName,
       wRollexCompNo
FROM dbo.mServiceCounter;

GO
