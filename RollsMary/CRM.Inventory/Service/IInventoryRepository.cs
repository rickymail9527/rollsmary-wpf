using CRM.Inventory.InventoryService;
using System.Threading.Tasks;

namespace CRM.Inventory.Service {
    public interface IInventoryRepository {

        #region Item Master
        GetItemLstRp GetItemLst(GetItemLstRt pRt);
        GetItemRp GetItem(GetItemRt pRt);
        SetItemRp SetItem(SetItemRt pRt);
        GetItemSerialLstRp GetItemSerialLst(GetItemSerialLstRt pRt);
        GetItemSerialRp GetItemSerial(GetItemSerialRt pRt);
        SetItemSerialRp SetItemSerial(SetItemSerialRt pRt);
        GetItemSerialLstByItemRp GetItemSerialLstByItem(GetItemSerialLstByItemRt pRt);
        Task<GetItemSerialLstByItemRp> GetItemSerialLstByItemAsync(GetItemSerialLstByItemRt pRt);
        GetItemByKeyRp GetItemByKey(GetItemByKeyRt pRt);
        #endregion

        #region Item Category Master
        Task<GetItemCategoryLstRp> GetItemCategoryLstAsync(GetItemCategoryLstRt pRt);
        GetItemCategoryLstRp GetItemCategoryLst(GetItemCategoryLstRt pRt);
        GetItemCategoryRp GetItemCategory(GetItemCategoryRt pRt);
        SetItemCategoryRp SetItemCategory(SetItemCategoryRt pRt);
        #endregion

        #region Vendor Master
        Task<GetVendorLstRp> GetVendorLstAsync(GetVendorLstRt pRt);
        GetVendorLstRp GetVendorLst(GetVendorLstRt pRt);
        GetVendorRp GetVendor(GetVendorRt pRt);
        SetVendorRp SetVendor(SetVendorRt pRt);
        #endregion

        #region Warehouse Master
        Task<GetWarehouseLstRp> GetWarehouseLstAsync(GetWarehouseLstRt pRt);
        GetWarehouseLstRp GetWarehouseLst(GetWarehouseLstRt pRt);
        GetWarehouseRp GetWarehouse(GetWarehouseRt pRt);
        SetWarehouseRp SetWarehouse(SetWarehouseRt pRt);
        #endregion

        #region Process List
        GetProcessLstRp GetProcessLst(GetProcessLstRt pRt);
        #endregion

        #region Purchase Entry
        GetPurchaseLstRp GetPurchaseLst(GetPurchaseLstRt pRt);
        GetPurchaseRp GetPurchase(GetPurchaseRt pRt);
        SetPurchaseRp SetPurchase(SetPurchaseRt pRt);

        GetPurchaseDtlLstRp GetPurchaseDtlLst(GetPurchaseDtlLstRt pRt);
        GetPurchaseDtlRp GetPurchaseDtl(GetPurchaseDtlRt pRt);
        SetPurchaseDtlRp SetPurchaseDtl(SetPurchaseDtlRt pRt);
        #endregion

        #region Stock Adjustment Management
        Task<GetStockAdjustmentLstRp> GetStockAdjustmentLstAsync(GetStockAdjustmentLstRt pRt);
        GetStockAdjustmentLstRp GetStockAdjustmentLst(GetStockAdjustmentLstRt pRt);
        GetStockAdjustmentRp GetStockAdjustment(GetStockAdjustmentRt pRt);
        GetStockAdjustmentDtlRp GetStockAdjustmentDtl(GetStockAdjustmentDtlRt pRt);
        GetStockAdjustmentDtlLstRp GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt pRt);
        GetStockAdjustmentItemLstRp GetStockAdjustmentItemLst(GetStockAdjustmentItemLstRt pRt);
        GetStockAdjustmentItemRp GetStockAdjustmentItem(GetStockAdjustmentItemRt pRt);
        SetStockAdjustmentRp SetStockAdjustment(SetStockAdjustmentRt pRt);
        SetStockAdjustmentDtlRp SetStockAdjustmentDtl(SetStockAdjustmentDtlRt pRt);
        SetStockAdjustmentItemRp SetStockAdjustmentItem(SetStockAdjustmentItemRt pRt);
        #endregion

        #region Stock Sales Management
        GetStockSalesRp GetStockSales(GetStockSalesRt pRt);
        GetStockSalesDtlRp GetStockSalesDtl(GetStockSalesDtlRt pRt);
        GetStockSalesDtlLstRp GetStockSalesDtlLst(GetStockSalesDtlLstRt pRt);
        GetStockSalesItemRp GetStockSalesItem(GetStockSalesItemRt pRt);
        GetStockSalesItemLstRp GetStockSalesItemLst(GetStockSalesItemLstRt pRt);
        GetStockSalesItemLstByItemRp GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt pRt);
        GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt pRt);
        GetStockSalesLstRp GetStockSalesLst(GetStockSalesLstRt pRt);
        Task<GetStockSalesLstRp> GetStockSalesLstAsync(GetStockSalesLstRt pRt);
        SetStockSalesRp SetStockSales(SetStockSalesRt pRt);
        SetStockSalesDtlRp SetStockSalesDtl(SetStockSalesDtlRt pRt);
        SetStockSalesItemRp SetStockSalesItem(SetStockSalesItemRt pRt);
        ActionInventoryStockSalesRp ActionInventoryStockSales(ActionInventoryStockSalesRt pRt);
        ActionInventoryStockMovementRp ActionInventoryStockMovement(ActionInventoryStockMovementRt pRt);
        ActionInventoryStockAdjustmentRp ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt pRt);
        #endregion

        #region Stock Movement Management
        GetStockMovementRp GetStockMovement(GetStockMovementRt pRt);
        GetStockMovementDtlRp GetStockMovementDtl(GetStockMovementDtlRt pRt);
        GetStockMovementDtlLstRp GetStockMovementDtlLst(GetStockMovementDtlLstRt pRt);
        GetStockMovementItemRp GetStockMovementItem(GetStockMovementItemRt pRt);
        GetStockMovementItemLstRp GetStockMovementItemLst(GetStockMovementItemLstRt pRt);
        GetStockMovementLstRp GetStockMovementLst(GetStockMovementLstRt pRt);
        Task<GetStockMovementLstRp> GetStockMovementLstAsync(GetStockMovementLstRt pRt);
        SetStockMovementRp SetStockMovement(SetStockMovementRt pRt);
        SetStockMovementDtlRp SetStockMovementDtl(SetStockMovementDtlRt pRt);
        SetStockMovementItemRp SetStockMovementItem(SetStockMovementItemRt pRt);
        #endregion

        #region Stock Inventory Query
        GetStockInventoryLstRp GetStockInventoryLst(GetStockInventoryLstRt pRt);
        GetStockInventorySummaryLstRp GetStockInventorySummaryLst(GetStockInventorySummaryLstRt pRt);
        GetStockInventoryTotalLstRp GetStockInventoryTotalLst(GetStockInventoryTotalLstRt pRt);
        GetPurchaseDtlLstByItemRp GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt pRt);
        GetStockAdjustmentDtlLstByItemRp GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt pRt);
        GetStockMovementDtlLstByItemRp GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt pRt);
        GetStockSalesDtlLstByItemRp GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt pRt);

        #endregion

        GetPurchaseReportRp GetPurchaseReport(GetPurchaseReportRt pRt);

        GetStockAdjustmentReportRp GetStockAdjustmentReport(GetStockAdjustmentReportRt pRt);

        GetStockSalesReportRp GetStockSalesReport(GetStockSalesReportRt pRt);

        void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult);

        #region User Maser
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);
        #endregion

        GetPurchaseByLotNoRp GetPurchaseByLotNo(GetPurchaseByLotNoRt pRt);
    }

}
