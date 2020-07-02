using CRM.Data.RequestModels.Inventory;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Inventory;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    [ServiceContract]
    public interface IInventoryService {
        #region Item Category
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetItemCategory")]
        SetItemCategoryRp SetItemCategory(SetItemCategoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetItemCategory")]
        GetItemCategoryRp GetItemCategory(GetItemCategoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetItemCategoryLst")]
        GetItemCategoryLstRp GetItemCategoryLst(GetItemCategoryLstRt pRt);
        #endregion

        #region Item
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetItem")]
        SetItemRp SetItem(SetItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetItem")]
        GetItemRp GetItem(GetItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetItemLst")]
        GetItemLstRp GetItemLst(GetItemLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetItemByKey")]
        GetItemByKeyRp GetItemByKey(GetItemByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetItemSerial")]
        SetItemSerialRp SetItemSerial(SetItemSerialRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetItemSerial")]
        GetItemSerialRp GetItemSerial(GetItemSerialRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetItemSerialLstByItem")]
        GetItemSerialLstByItemRp GetItemSerialLstByItem(GetItemSerialLstByItemRt pRt);
        #endregion

        #region
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVendor")]
        SetVendorRp SetVendor(SetVendorRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVendor")]
        GetVendorRp GetVendor(GetVendorRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVendorLst")]
        GetVendorLstRp GetVendorLst(GetVendorLstRt pRt);
        #endregion

        #region Warehouse
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetWarehouse")]
        SetWarehouseRp SetWarehouse(SetWarehouseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetWarehouse")]
        GetWarehouseRp GetWarehouse(GetWarehouseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetWarehouseLst")]
        GetWarehouseLstRp GetWarehouseLst(GetWarehouseLstRt pRt);
        #endregion

        #region Purchase
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPurchase")]
        SetPurchaseRp SetPurchase(SetPurchaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchase")]
        GetPurchaseRp GetPurchase(GetPurchaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchaseLst")]
        GetPurchaseLstRp GetPurchaseLst(GetPurchaseLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPurchaseDtl")]
        SetPurchaseDtlRp SetPurchaseDtl(SetPurchaseDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchaseDtl")]
        GetPurchaseDtlRp GetPurchaseDtl(GetPurchaseDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchaseDtlLst")]
        GetPurchaseDtlLstRp GetPurchaseDtlLst(GetPurchaseDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchaseReport")]
        GetPurchaseReportRp GetPurchaseReport(GetPurchaseReportRt pRt);
        #endregion

        #region Stock Adjustment
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionInventoryStockAdjustment")]
        ActionInventoryStockAdjustmentRp ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetStockAdjustment")]
        SetStockAdjustmentRp SetStockAdjustment(SetStockAdjustmentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockAdjustment")]
        GetStockAdjustmentRp GetStockAdjustment(GetStockAdjustmentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockAdjustmentLst")]
        GetStockAdjustmentLstRp GetStockAdjustmentLst(GetStockAdjustmentLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetStockAdjustmentItem")]
        SetStockAdjustmentItemRp SetStockAdjustmentItem(SetStockAdjustmentItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockAdjustmentItem")]
        GetStockAdjustmentItemRp GetStockAdjustmentItem(GetStockAdjustmentItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockAdjustmentDtlLst")]
        GetStockAdjustmentDtlLstRp GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockAdjustmentReport")]
        GetStockAdjustmentReportRp GetStockAdjustmentReport(GetStockAdjustmentReportRt pRt);
        #endregion

        #region Stock Movement
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionInventoryStockMovement")]
        ActionInventoryStockMovementRp ActionInventoryStockMovement(ActionInventoryStockMovementRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetStockMovement")]
        SetStockMovementRp SetStockMovement(SetStockMovementRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockMovement")]
        GetStockMovementRp GetStockMovement(GetStockMovementRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockMovementLst")]
        GetStockMovementLstRp GetStockMovementLst(GetStockMovementLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetStockMovementItem")]
        SetStockMovementItemRp SetStockMovementItem(SetStockMovementItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockMovementItem")]
        GetStockMovementItemRp GetStockMovementItem(GetStockMovementItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockMovementItemLst")]
        GetStockMovementItemLstRp GetStockMovementItemLst(GetStockMovementItemLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockMovementDtlLst")]
        GetStockMovementDtlLstRp GetStockMovementDtlLst(GetStockMovementDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockMovementReport")]
        GetStockMovementReportRp GetStockMovementReport(GetStockMovementReportRt pRt);
        #endregion

        #region Stock Sales
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionInventoryStockSales")]
        ActionInventoryStockSalesRp ActionInventoryStockSales(ActionInventoryStockSalesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetStockSales")]
        SetStockSalesRp SetStockSales(SetStockSalesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSales")]
        GetStockSalesRp GetStockSales(GetStockSalesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesLst")]
        GetStockSalesLstRp GetStockSalesLst(GetStockSalesLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetStockSalesDtl")]
        SetStockSalesDtlRp SetStockSalesDtl(SetStockSalesDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesDtlLst")]
        GetStockSalesDtlLstRp GetStockSalesDtlLst(GetStockSalesDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesItemLst")]
        GetStockSalesItemLstRp GetStockSalesItemLst(GetStockSalesItemLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesItemLstByItem")]
        GetStockSalesItemLstByItemRp GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesItemLstByAgent")]
        GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesReport")]
        GetStockSalesReportRp GetStockSalesReport(GetStockSalesReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchaseByLotNo")]
        GetPurchaseByLotNoRp GetPurchaseByLotNo(GetPurchaseByLotNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsers_ByDept")]
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);
        #endregion

        #region Stock Inventory
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockInventoryLst")]
        GetStockInventoryLstRp GetStockInventoryLst(GetStockInventoryLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockInventorySummaryLst")]
        GetStockInventorySummaryLstRp GetStockInventorySummaryLst(GetStockInventorySummaryLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockInventoryTotalLst")]
        GetStockInventoryTotalLstRp GetStockInventoryTotalLst(GetStockInventoryTotalLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchaseDtlLstByItem")]
        GetPurchaseDtlLstByItemRp GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockAdjustmentDtlLstByItem")]
        GetStockAdjustmentDtlLstByItemRp GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockMovementDtlLstByItem")]
        GetStockMovementDtlLstByItemRp GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesDtlLstByItem")]
        GetStockSalesDtlLstByItemRp GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt pRt);
        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetProcessLst")]
        GetProcessLstRp GetProcessLst(GetProcessLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckIsStockEnough")]
        void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult);
    }
}
