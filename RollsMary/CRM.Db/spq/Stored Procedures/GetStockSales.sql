
CREATE PROCEDURE [spq].[GetStockSales] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT  ss_t.RowID ,
                ss_t.wOutWarehouseRid ,
                ss_t.wRefNo ,
                ss_t.wPaymentMethod ,
                ss_t.wSalesDt ,
                ss_t.wSalesDeptCd ,
                ss_t.wSalesmanRid ,
                ss_t.wDebitAgentCodeIn ,
                ss_t.wRecipientAgentCodeIn ,
                ss_t.wSalesTotalPrice ,
                ss_t.wSalesStatus ,
                ss_t.wStatus ,
                ss_t.wCrtDt ,
                ss_t.wCrtBy ,
                ss_t.wUpdDt ,
                ss_t.wUpdBy ,
                ss_t.wGiftReasonCd ,
                'N' AS RecordState
        FROM    dbo.eStockSales ss_t
        WHERE   @pRowID = ss_t.RowID;                                                 
    END;