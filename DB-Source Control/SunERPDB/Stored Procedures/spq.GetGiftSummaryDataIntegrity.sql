SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetGiftSummaryDataIntegrity]
AS 
    BEGIN	  
        SELECT rs.*
        FROM (
            SELECT 
                gt.GiftSummaryRID,
                OnHoldQty = SUM(
                    CASE When gt.GiftStatus = 'ISSUED' THEN 1 ELSE 0 END
                ),
                UsedQty = SUM(
                    CASE When gt.GiftStatus = 'REDEEMED' THEN 1 ELSE 0 END
                ),
                CancelledQty = SUM(
                    CASE When gt.GiftStatus = 'CANCELLED' OR gt.GiftStatus = 'CANCEL_REDEEMED' THEN 1 ELSE 0 END
                ),
                DeletedQty = SUM(
                    CASE When gt.GiftStatus = 'DELETED' THEN 1 ELSE 0 END
                )
            FROM dbo.GiftTran gt
            WHERE gt.RecStatus = 'A'
            GROUP BY gt.GiftSummaryRID
        ) rs
        INNER JOIN dbo.GiftSummary gs ON gs.RowID = rs.GiftSummaryRID
        WHERE (gs.OnHoldQty <> rs.OnHoldQty
        OR gs.UsedQty <> rs.UsedQty
        OR gs.CancelledQty <> rs.CancelledQty
        OR gs.DeletedQty <> rs.DeletedQty)
        AND gs.RecStatus = 'A'
    END;
GO
