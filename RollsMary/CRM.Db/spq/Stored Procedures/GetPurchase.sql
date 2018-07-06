
CREATE PROCEDURE [spq].[GetPurchase] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT  p_t.RowID ,
                p_t.wLotNo ,
                p_t.wBatchNo ,
                p_t.wVendorRid ,
                p_t.wInWarehouseRid ,
                p_t.wAgentCodeIn ,
                p_t.wCurrCode ,
                p_t.wCurrRate ,
                p_t.wCost ,
                p_t.wType ,
                p_t.wRemarks ,
                p_t.wPurchaseStatus ,
                p_t.wPayExpiryDt ,
                p_t.wSettleBy ,
                p_t.wSettleDt ,
                p_t.wStatus ,
                p_t.wCrtDt ,
                p_t.wCrtBy ,
                p_t.wUpdDt ,
                p_t.wUpdBy ,
                'N' AS RecordState,
                p_t.wNoticeRecord ,
                p_t.wStoreLocation ,
                p_t.wMaturityDate,
                p_t.wGuestCodeIn 
        FROM    dbo.ePurchase p_t
        WHERE   @pRowID = p_t.RowID;                                                 
    END;