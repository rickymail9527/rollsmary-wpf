
CREATE PROCEDURE [spq].[GetGift] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT  g_t.RowID ,
                g_t.wCompNo ,
                g_t.wCageCodeIn ,
                g_t.wDeptCd ,
                g_t.wStaffRid ,
                g_t.wAgentCodeIn ,
                g_t.wDate ,
                g_t.wRecipient ,
                g_t.wCurrCode ,
                g_t.wAmount ,
                g_t.wType ,
                g_t.wSubType ,
                g_t.wRemark ,
                g_t.wRefBookingRid ,
                g_t.wRefStockSalesRid ,
                g_t.wStatus ,
                g_t.wCrtDt ,
                g_t.wCrtBy ,
                g_t.wUpdDt ,
                g_t.wUpdBy ,
                'N' AS RecordState ,
                wBookingRefNo = b.wRefNo ,
                wItemCName = i.wCName ,
                wItemQty = ssd.wQty ,
                wItemTotalPriceHKD = ssd.wTotalPriceHKD
        FROM    dbo.eGift g_t
                LEFT JOIN dbo.eBooking b ON g_t.wRefBookingRid = b.RowID
                                            AND g_t.wStatus = 'A'
                LEFT JOIN dbo.eStockSalesDtl ssd ON g_t.wRefStockSalesRid = ssd.RowID
                LEFT JOIN dbo.mItem i ON ssd.wItemRid = i.RowID
        WHERE   @pRowID = g_t.RowID;                                                 
    END;