using CRM.Inventory.InventoryService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using System;

namespace CRM.Inventory.Service {
    public class InventoryRepository : IInventoryRepository {
        #region Service Client
        private InventoryServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            InventoryServiceClient _client = new InventoryServiceClient(_certBaseBinding, ConnectionSet.CRM_InventoryEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<InventoryService.IInventoryService>.Configure(_client);
            //InventoryServiceClient _client = new InventoryServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IInventoryService>(_client);
            return _client;
        }
        #endregion

        private void Invoke(Action<InventoryServiceClient> pMethod) {
            try {
                using (var _client = CreateClient()) {
                    pMethod.Invoke(_client);
                }
            } catch (Exception e) {
                // 把異常拋出到上一層，不能直接吃掉
                throw e;
            }
        }

        private TResult Invoke<TResult>(Func<InventoryServiceClient, TResult> pMethod) {
            try {
                using (var _client = CreateClient()) {
                    return pMethod.Invoke(_client);
                }
            } catch (Exception e) {
                // 把異常拋出到上一層，不能直接吃掉
                throw e;
            }
        }

        #region Item Category
        public SetItemCategoryRp SetItemCategory(SetItemCategoryRt pRt) {
            return this.Invoke(_client => _client.SetItemCategory(pRt));
        }

        public GetItemCategoryRp GetItemCategory(GetItemCategoryRt pRt) {
            return this.Invoke(_client => _client.GetItemCategory(pRt));
        }

        public GetItemCategoryLstRp GetItemCategoryLst(GetItemCategoryLstRt pRt) {
            return this.Invoke(_client => _client.GetItemCategoryLst(pRt));
        }
        #endregion

        #region Item
        public SetItemRp SetItem(SetItemRt pRt) {
            return this.Invoke(_client => _client.SetItem(pRt));
        }

        public GetItemRp GetItem(GetItemRt pRt) {
            return this.Invoke(_client => _client.GetItem(pRt));
        }

        public GetItemLstRp GetItemLst(GetItemLstRt pRt) {
            return this.Invoke(_client => _client.GetItemLst(pRt));
        }

        public GetItemByKeyRp GetItemByKey(GetItemByKeyRt pRt) {
            return this.Invoke(_client => _client.GetItemByKey(pRt));
        }

        public SetItemSerialRp SetItemSerial(SetItemSerialRt pRt) {
            return this.Invoke(_client => _client.SetItemSerial(pRt));
        }

        public GetItemSerialRp GetItemSerial(GetItemSerialRt pRt) {
            return this.Invoke(_client => _client.GetItemSerial(pRt));
        }

        public GetItemSerialLstByItemRp GetItemSerialLstByItem(GetItemSerialLstByItemRt pRt) {
            return this.Invoke(_client => _client.GetItemSerialLstByItem(pRt));
        }
        #endregion

        #region Vendor
        public SetVendorRp SetVendor(SetVendorRt pRt) {
            return this.Invoke(_client => _client.SetVendor(pRt));
        }

        public GetVendorRp GetVendor(GetVendorRt pRt) {
            return this.Invoke(_client => _client.GetVendor(pRt));
        }

        public GetVendorLstRp GetVendorLst(GetVendorLstRt pRt) {
            return this.Invoke(_client => _client.GetVendorLst(pRt));
        }
        #endregion

        #region Warehouse
        public SetWarehouseRp SetWarehouse(SetWarehouseRt pRt) {
            return this.Invoke(_client => _client.SetWarehouse(pRt));
        }

        public GetWarehouseRp GetWarehouse(GetWarehouseRt pRt) {
            return this.Invoke(_client => _client.GetWarehouse(pRt));
        }

        public GetWarehouseLstRp GetWarehouseLst(GetWarehouseLstRt pRt) {
            return this.Invoke(_client => _client.GetWarehouseLst(pRt));
        }
        #endregion

        #region Purchase
        public SetPurchaseRp SetPurchase(SetPurchaseRt pRt) {
            return this.Invoke(_client => _client.SetPurchase(pRt));
        }

        public GetPurchaseRp GetPurchase(GetPurchaseRt pRt) {
            return this.Invoke(_client => _client.GetPurchase(pRt));
        }

        public GetPurchaseLstRp GetPurchaseLst(GetPurchaseLstRt pRt) {
            return this.Invoke(_client => _client.GetPurchaseLst(pRt));
        }

        public SetPurchaseDtlRp SetPurchaseDtl(SetPurchaseDtlRt pRt) {
            return this.Invoke(_client => _client.SetPurchaseDtl(pRt));
        }

        public GetPurchaseDtlRp GetPurchaseDtl(GetPurchaseDtlRt pRt) {
            return this.Invoke(_client => _client.GetPurchaseDtl(pRt));
        }

        public GetPurchaseDtlLstRp GetPurchaseDtlLst(GetPurchaseDtlLstRt pRt) {
            return this.Invoke(_client => _client.GetPurchaseDtlLst(pRt));
        }

        public GetPurchaseReportRp GetPurchaseReport(GetPurchaseReportRt pRt) {
            return this.Invoke(_client => _client.GetPurchaseReport(pRt));
        }
        #endregion

        #region Stock Adjustment
        public ActionInventoryStockAdjustmentRp ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt pRt) {
            return this.Invoke(_client => _client.ActionInventoryStockAdjustment(pRt));
        }

        public SetStockAdjustmentRp SetStockAdjustment(SetStockAdjustmentRt pRt) {
            return this.Invoke(_client => _client.SetStockAdjustment(pRt));
        }

        public GetStockAdjustmentRp GetStockAdjustment(GetStockAdjustmentRt pRt) {
            return this.Invoke(_client => _client.GetStockAdjustment(pRt));
        }

        public GetStockAdjustmentLstRp GetStockAdjustmentLst(GetStockAdjustmentLstRt pRt) {
            return this.Invoke(_client => _client.GetStockAdjustmentLst(pRt));
        }

        public SetStockAdjustmentItemRp SetStockAdjustmentItem(SetStockAdjustmentItemRt pRt) {
            return this.Invoke(_client => _client.SetStockAdjustmentItem(pRt));
        }

        public GetStockAdjustmentItemRp GetStockAdjustmentItem(GetStockAdjustmentItemRt pRt) {
            return this.Invoke(_client => _client.GetStockAdjustmentItem(pRt));
        }

        public GetStockAdjustmentDtlLstRp GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt pRt) {
            return this.Invoke(_client => _client.GetStockAdjustmentDtlLst(pRt));
        }

        public GetStockAdjustmentReportRp GetStockAdjustmentReport(GetStockAdjustmentReportRt pRt) {
            return this.Invoke(_client => _client.GetStockAdjustmentReport(pRt));
        }
        #endregion

        #region Stock Movement
        public ActionInventoryStockMovementRp ActionInventoryStockMovement(ActionInventoryStockMovementRt pRt) {
            return this.Invoke(_client => _client.ActionInventoryStockMovement(pRt));
        }

        public SetStockMovementRp SetStockMovement(SetStockMovementRt pRt) {
            return this.Invoke(_client => _client.SetStockMovement(pRt));
        }

        public GetStockMovementRp GetStockMovement(GetStockMovementRt pRt) {
            return this.Invoke(_client => _client.GetStockMovement(pRt));
        }

        public GetStockMovementLstRp GetStockMovementLst(GetStockMovementLstRt pRt) {
            return this.Invoke(_client => _client.GetStockMovementLst(pRt));
        }

        public SetStockMovementItemRp SetStockMovementItem(SetStockMovementItemRt pRt) {
            return this.Invoke(_client => _client.SetStockMovementItem(pRt));
        }

        public GetStockMovementItemRp GetStockMovementItem(GetStockMovementItemRt pRt) {
            return this.Invoke(_client => _client.GetStockMovementItem(pRt));
        }

        public GetStockMovementItemLstRp GetStockMovementItemLst(GetStockMovementItemLstRt pRt) {
            return this.Invoke(_client => _client.GetStockMovementItemLst(pRt));
        }

        public GetStockMovementDtlLstRp GetStockMovementDtlLst(GetStockMovementDtlLstRt pRt) {
            return this.Invoke(_client => _client.GetStockMovementDtlLst(pRt));
        }

        public GetStockMovementReportRp GetStockMovementReport(GetStockMovementReportRt pRt) {
            return this.Invoke(_client => _client.GetStockMovementReport(pRt));
        }
        #endregion

        #region Stock Sales
        public ActionInventoryStockSalesRp ActionInventoryStockSales(ActionInventoryStockSalesRt pRt) {
            return this.Invoke(_client => _client.ActionInventoryStockSales(pRt));
        }

        public SetStockSalesRp SetStockSales(SetStockSalesRt pRt) {
            return this.Invoke(_client => _client.SetStockSales(pRt));
        }

        public GetStockSalesRp GetStockSales(GetStockSalesRt pRt) {
            return this.Invoke(_client => _client.GetStockSales(pRt));
        }

        public GetStockSalesLstRp GetStockSalesLst(GetStockSalesLstRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesLst(pRt));
        }

        public SetStockSalesDtlRp SetStockSalesDtl(SetStockSalesDtlRt pRt) {
            return this.Invoke(_client => _client.SetStockSalesDtl(pRt));
        }

        public GetStockSalesDtlLstRp GetStockSalesDtlLst(GetStockSalesDtlLstRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesDtlLst(pRt));
        }

        public GetStockSalesItemLstRp GetStockSalesItemLst(GetStockSalesItemLstRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesItemLst(pRt));
        }

        public GetStockSalesItemLstByItemRp GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesItemLstByItem(pRt));
        }

        public GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesItemLstByAgent(pRt));
        }

        public GetStockSalesReportRp GetStockSalesReport(GetStockSalesReportRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesReport(pRt));
        }

        public GetPurchaseByLotNoRp GetPurchaseByLotNo(GetPurchaseByLotNoRt pRt) {
            return this.Invoke(_client => _client.GetPurchaseByLotNo(pRt));
        }

        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt) {
            return this.Invoke(_client => _client.GetUsers_ByDept(pRt));
        }
        #endregion

        #region Stock Inventory
        public GetStockInventoryLstRp GetStockInventoryLst(GetStockInventoryLstRt pRt) {
            return this.Invoke(_client => _client.GetStockInventoryLst(pRt));
        }

        public GetStockInventorySummaryLstRp GetStockInventorySummaryLst(GetStockInventorySummaryLstRt pRt) {
            return this.Invoke(_client => _client.GetStockInventorySummaryLst(pRt));
        }

        public GetStockInventoryTotalLstRp GetStockInventoryTotalLst(GetStockInventoryTotalLstRt pRt) {
            return this.Invoke(_client => _client.GetStockInventoryTotalLst(pRt));
        }

        public GetPurchaseDtlLstByItemRp GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt pRt) {
            return this.Invoke(_client => _client.GetPurchaseDtlLstByItem(pRt));
        }

        public GetStockAdjustmentDtlLstByItemRp GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt pRt) {
            return this.Invoke(_client => _client.GetStockAdjustmentDtlLstByItem(pRt));
        }

        public GetStockMovementDtlLstByItemRp GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt pRt) {
            return this.Invoke(_client => _client.GetStockMovementDtlLstByItem(pRt));
        }

        public GetStockSalesDtlLstByItemRp GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesDtlLstByItem(pRt));
        }
        #endregion

        public GetProcessLstRp GetProcessLst(GetProcessLstRt pRt) {
            return this.Invoke(_client => _client.GetProcessLst(pRt));
        }

        public void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult) {
            bool? _result = pResult;

            this.Invoke(_client => _client.CheckIsStockEnough(pRowID, pType, ref _result));
        }
    }
}
