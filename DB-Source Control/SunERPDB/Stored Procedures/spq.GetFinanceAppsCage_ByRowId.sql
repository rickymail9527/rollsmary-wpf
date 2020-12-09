SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFinanceAppsCage_ByRowId]
	@pRowId BIGINT
AS
BEGIN
	 SELECT faci.RowID, faci.CompNo, faci.CageCodeIn, faci.CageName, faci.CageAddress, faci.CageDesc, faci.Lang, faci.SysStatus, faci.UpdBy, faci.UpdDt
	FROM dbo.FinanceAppsCageInfo faci
	WHERE faci.RowID = @pRowId OR @pRowId IS NULL;
END
GO
