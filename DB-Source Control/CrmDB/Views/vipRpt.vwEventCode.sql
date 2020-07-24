SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [vipRpt].[vwEventCode]
AS
SELECT RowID,
       wEventCode
FROM dbo.mEventCode;

GO
