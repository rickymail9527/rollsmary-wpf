using CRM.Inventory.InventoryService;

namespace CRM.Inventory.Service {
    public interface IInventoryRepository {
        #region Item Category
        SetItemCategoryRp SetItemCategory(SetItemCategoryRt pRt);
        GetItemCategoryRp GetItemCategory(GetItemCategoryRt pRt);
        GetItemCategoryLstRp GetItemCategoryLst(GetItemCategoryLstRt pRt);
        #endregion

        #region Item
        SetItemRp SetItem(SetItemRt pRt);
        GetItemRp GetItem(GetItemRt pRt);
        GetItemLstRp GetItemLst(GetItemLstRt pRt);
        GetItemByKeyRp GetItemByKey(GetItemByKeyRt pRt);
        SetItemSerialRp SetItemSerial(SetItemSerialRt pRt);
        GetItemSerialRp GetItemSerial(GetItemSerialRt pRt);
        GetItemSerialLstByItemRp GetItemSerialLstByItem(GetItemSerialLstByItemRt pRt);
        #endregion

        #region Vendor
        SetVendorRp SetVendor(SetVendorRt pRt);
        GetVendorRp GetVendor(GetVendorRt pRt);
        GetVendorLstRp GetVendorLst(GetVendorLstRt pRt);
        #endregion

        #region Warehouse
        SetWarehouseRp SetWarehouse(SetWarehouseRt pRt);
        GetWarehouseRp GetWarehouse(GetWarehouseRt pRt);
        GetWarehouseLstRp GetWarehouseLst(GetWarehouseLstRt pRt);
        #endregion

        #region Purchase
        SetPurchaseRp SetPurchase(SetPurchaseRt pRt);
        GetPurchaseRp GetPurchase(GetPurchaseRt pRt);
        GetPurchaseLstRp GetPurchaseLst(GetPurchaseLstRt pRt);
        SetPurchaseDtlRp SetPurchaseDtl(SetPurchaseDtlRt pRt);
        GetPurchaseDtlRp GetPurchaseDtl(GetPurchaseDtlRt pRt);
        GetPurchaseDtlLstRp GetPurchaseDtlLst(GetPurchaseDtlLstRt pRt);
        GetPurchaseReportRp GetPurchaseReport(GetPurchaseReportRt pRt);
        #endregion

        #region Stock Adjustment
        ActionInventoryStockAdjustmentRp ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt pRt);
        SetStockAdjustmentRp SetStockAdjustment(SetStockAdjustmentRt pRt);
        GetStockAdjustmentRp GetStockAdjustment(GetStockAdjustmentRt pRt);
        GetStockAdjustmentLstRp GetStockAdjustmentLst(GetStockAdjustmentLstRt pRt);
        SetStockAdjustmentItemRp SetStockAdjustmentItem(SetStockAdjustmentItemRt pRt);
        GetStockAdjustmentItemRp GetStockAdjustmentItem(GetStockAdjustmentItemRt pRt);
        GetStockAdjustmentDtlLstRp GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt pRt);
        GetStockAdjustmentReportRp GetStockAdjustmentReport(GetStockAdjustmentReportRt pRt);
        #endregion

        #region Stock Movement
        ActionInventoryStockMovementRp ActionInventoryStockMovement(ActionInventoryStockMovementRt pRt);
        SetStockMovementRp SetStockMovement(SetStockMovementRt pRt);
        GetStockMovementRp GetStockMovement(GetStockMovementRt pRt);
        GetStockMovementLstRp GetStockMovementLst(GetStockMovementLstRt pRt);
        SetStockMovementItemRp SetStockMovementItem(SetStockMovementItemRt pRt);
        GetStockMovementItemRp GetStockMovementItem(GetStockMovementItemRt pRt);
        GetStockMovementItemLstRp GetStockMovementItemLst(GetStockMovementItemLstRt pRt);
        GetStockMovementDtlLstRp GetStockMovementDtlLst(GetStockMovementDtlLstRt pRt);
        GetStockMovementReportRp GetStockMovementReport(GetStockMovementReportRt pRt);
        #endregion

        #region Stock Sales
        ActionInventoryStockSalesRp ActionInventoryStockSales(ActionInventoryStockSalesRt pRt);
        SetStockSalesRp SetStockSales(SetStockSalesRt pRt);
        GetStockSalesRp GetStockSales(GetStockSalesRt pRt);
        GetStockSalesLstRp GetStockSalesLst(GetStockSalesLstRt pRt);
        SetStockSalesDtlRp SetStockSalesDtl(SetStockSalesDtlRt pRt);
        GetStockSalesDtlLstRp GetStockSalesDtlLst(GetStockSalesDtlLstRt pRt);
        GetStockSalesItemLstRp GetStockSalesItemLst(GetStockSalesItemLstRt pRt);
        GetStockSalesItemLstByItemRp GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt pRt);
        GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt pRt);
        GetStockSalesReportRp GetStockSalesReport(GetStockSalesReportRt pRt);
        GetPurchaseByLotNoRp GetPurchaseByLotNo(GetPurchaseByLotNoRt pRt);
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);
        #endregion

        #region Stock Inventory
        GetStockInventoryLstRp GetStockInventoryLst(GetStockInventoryLstRt pRt);
        GetStockInventorySummaryLstRp GetStockInventorySummaryLst(GetStockInventorySummaryLstRt pRt);
        GetStockInventoryTotalLstRp GetStockInventoryTotalLst(GetStockInventoryTotalLstRt pRt);
        GetPurchaseDtlLstByItemRp GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt pRt);
        GetStockAdjustmentDtlLstByItemRp GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt pRt);
        GetStockMovementDtlLstByItemRp GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt pRt);
        GetStockSalesDtlLstByItemRp GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt pRt);
        #endregion

        GetProcessLstRp GetProcessLst(GetProcessLstRt pRt);
        void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult);
    }
}
