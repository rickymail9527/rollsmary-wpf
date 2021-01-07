SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- 1.17 GetAgentShoppingRecord
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentShoppingRecord]
    @pAgentCodeIn VARCHAR(14) ,
    @pLangCd VARCHAR(10)
AS /* Sample
EXEC	[apiGet].[SUNCRM_GetAgentShoppingRecord]
		@pAgentCodeIn = N'1000031235',
		@pLangCd = N'zh-TW'
*/
    BEGIN
        SET NOCOUNT ON;
	
        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SET @pLangCd = ISNULL(@pLangCd, 'zh-TW');

        WITH    cteStockInProgress
                  -- 處理中
                  AS ( SELECT   'INPROGRESS' AS wStatus ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN i.wCName
                                     ELSE i.wEName
                                END AS wItemName ,
                                pd.wQty AS wQty ,
                                p_progress.RowID AS wPurchaseRid ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN w.wCName
                                     ELSE w.wEName
                                END AS wWarehouseName ,
                                p_progress.wCrtDt AS wPurchaseDateTime ,
                                p_progress.wLotNo AS wPurchaseLotNo ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN u.wCName
                                     ELSE u.wName
                                END AS wUpdByName ,
                                p_progress.wUpdDt
                       FROM     CRM.dbo.ePurchase p_progress
                                INNER JOIN CRM.dbo.ePurchaseDtl pd ON pd.wPurchaseRid = p_progress.RowID
                                INNER JOIN CRM.dbo.mItem i ON i.RowID = pd.wItemRid
                                INNER JOIN CRM.dbo.mWarehouse w ON w.RowID = p_progress.wInWarehouseRid
                                INNER JOIN dbo.mUsr u ON u.RowID = p_progress.wUpdBy
                       WHERE    p_progress.wStatus = 'A'
                                AND p_progress.wAgentCodeIn = @pAgentCodeIn
                                AND p_progress.wPurchaseStatus = 'OPEN'
                                AND p_progress.wAgentCodeIn = @pAgentCodeIn
                     ),
                cteStockAvaliable
                  -- 可領取
                  AS ( SELECT   'AVALIABLE' AS wStatus ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN i.wCName
                                     ELSE i.wEName
                                END AS wItemName ,
                                si.wQty AS wQty ,
                                p_avaliable.RowID AS wPurchaseRid ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN w.wCName
                                     ELSE w.wEName
                                END AS wWarehouseName ,
								p_avaliable.wCrtDt AS wPurchaseDateTime ,
                                p_avaliable.wLotNo AS wPurchaseLotNo ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN u.wCName
                                     ELSE u.wName
                                END AS wUpdByName ,
                                p_avaliable.wUpdDt
                       FROM     CRM.dbo.ePurchase p_avaliable
                                INNER JOIN CRM.dbo.ePurchaseDtl pd ON pd.wPurchaseRid = p_avaliable.RowID
                                INNER JOIN CRM.dbo.mItem i ON i.RowID = pd.wItemRid
                                INNER JOIN CRM.dbo.mWarehouse w ON w.RowID = p_avaliable.wInWarehouseRid
                                INNER JOIN CRM.dbo.eStockInventory si ON si.wPurchaseRid = p_avaliable.RowID
                                                                         AND si.wWarehouseRid = p_avaliable.wInWarehouseRid
                                                                         AND si.wItemRid = pd.wItemRid
                                INNER JOIN dbo.mUsr u ON u.RowID = p_avaliable.wUpdBy
                       WHERE    p_avaliable.wStatus = 'A'
                                AND p_avaliable.wAgentCodeIn = @pAgentCodeIn
                                AND p_avaliable.wPurchaseStatus = 'COMPLETE'
                                AND p_avaliable.wAgentCodeIn = @pAgentCodeIn
                     ),
                cteStockCompleted
                  -- 已領取
                  AS ( SELECT   'COMPLETED' AS wStatus ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN i.wCName
                                     ELSE i.wEName
                                END AS wItemName ,
                                ssi.wQty ,
                                p_completed.RowID AS wPurchaseRid ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN w.wCName
                                     ELSE w.wEName
                                END AS wWarehouseName ,
								p_completed.wCrtDt AS wPurchaseDateTime ,
                                p_completed.wLotNo AS wPurchaseLotNo ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN u.wCName
                                     ELSE u.wName
                                END AS wUpdByName ,
                                ss.wUpdDt
                       FROM     CRM.dbo.ePurchase p_completed
                                INNER JOIN CRM.dbo.ePurchaseDtl pd ON pd.wPurchaseRid = p_completed.RowID
                                INNER JOIN CRM.dbo.mItem i ON i.RowID = pd.wItemRid
                                INNER JOIN CRM.dbo.eStockSalesItem ssi ON ssi.wPurchaseRid = p_completed.RowID
                                INNER JOIN CRM.dbo.eStockSalesDtl ssd ON ssd.RowID = ssi.wStockSalesDtlRid
                                INNER JOIN CRM.dbo.eStockSales ss ON ss.RowID = ssd.wStockSalesRid
                                INNER JOIN CRM.dbo.mWarehouse w ON w.RowID = ss.wOutWarehouseRid
                                INNER JOIN dbo.mUsr u ON u.RowID = ss.wUpdBy
                       WHERE    p_completed.wStatus = 'A'
                                AND p_completed.wAgentCodeIn = @pAgentCodeIn
                                AND p_completed.wPurchaseStatus = 'COMPLETE'
                                AND p_completed.wAgentCodeIn = @pAgentCodeIn
                                AND ss.wSalesStatus = 'COMPLETE'
                     ),
                cteStockCancelled
                  -- 已取消
                  AS ( SELECT   'CANCELLED' AS wStatus ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN i.wCName
                                     ELSE i.wEName
                                END AS wItemName ,
                                ssi.wQty ,
                                p_cancelled.RowID AS wPurchaseRid ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN w.wCName
                                     ELSE w.wEName
                                END AS wWarehouseName ,
								p_cancelled.wCrtDt AS wPurchaseDateTime ,
                                p_cancelled.wLotNo AS wPurchaseLotNo ,
                                CASE WHEN @pLangCd = 'zh-TW' THEN u.wCName
                                     ELSE u.wName
                                END AS wUpdByName ,
                                ss.wUpdDt
                       FROM     CRM.dbo.ePurchase p_cancelled
                                INNER JOIN CRM.dbo.ePurchaseDtl pd ON pd.wPurchaseRid = p_cancelled.RowID
                                INNER JOIN CRM.dbo.mItem i ON i.RowID = pd.wItemRid
                                INNER JOIN CRM.dbo.eStockSalesItem ssi ON ssi.wPurchaseRid = p_cancelled.RowID
                                INNER JOIN CRM.dbo.eStockSalesDtl ssd ON ssd.RowID = ssi.wStockSalesDtlRid
                                INNER JOIN CRM.dbo.eStockSales ss ON ss.RowID = ssd.wStockSalesRid
                                INNER JOIN CRM.dbo.mWarehouse w ON w.RowID = ss.wOutWarehouseRid
                                INNER JOIN dbo.mUsr u ON u.RowID = ss.wUpdBy
                       WHERE    p_cancelled.wStatus = 'A'
                                AND p_cancelled.wAgentCodeIn = @pAgentCodeIn
                                AND p_cancelled.wPurchaseStatus = 'COMPLETE'
                                AND p_cancelled.wAgentCodeIn = @pAgentCodeIn
                                AND ss.wSalesStatus = 'VOID'
                     )
            SELECT  *
            FROM    cteStockInProgress
            UNION
            SELECT  *
            FROM    cteStockAvaliable
            UNION
            SELECT  *
            FROM    cteStockCompleted
            UNION
            SELECT  *
            FROM    cteStockCancelled
        OPTION  ( RECOMPILE );		
    END;
GO
