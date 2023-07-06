SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTablePushMsgCount]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

	DECLARE @sLatestUpdateTime DATETIME2(7) = @pLatestUpdateTime
    SELECT 
		pn.CompNo, 
		pn.CageCodeIn, 
		pn.TableRID, 
		pn.RecType,
		COUNT(pn.RowID) AS RecCount,
		MAX(pn.UpdDT) AS UpdDT
	FROM dbo.PitNotification pn
	WHERE 
		pn.UpdDT > @sLatestUpdateTime
		AND pn.TableRID <> 0
		AND LEFT(pn.RecType, 7) = 'CH_SEAT'
	GROUP BY 
		pn.CompNo,
        pn.CageCodeIn,
        pn.TableRID,
		pn.RecType
END;






GO
