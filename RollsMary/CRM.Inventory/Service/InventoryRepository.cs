using CRM.Inventory.InventoryService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using System;
using System.Threading.Tasks;

namespace CRM.Inventory.Service {
    public class InventoryRepository : IInventoryRepository {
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

        #region Item Master
        public GetItemLstRp GetItemLst(GetItemLstRt GetItemLstRt) {
            GetItemLstRp _rtn = new GetItemLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetItemLst(GetItemLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetItemRp GetItem(GetItemRt GetItemRt) {
            GetItemRp _rtn = new GetItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetItem(GetItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetItemRp SetItem(SetItemRt SetItemRt) {
            SetItemRp _rtn = new SetItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetItem(SetItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetItemSerialLstRp GetItemSerialLst(GetItemSerialLstRt GetItemSerialLstRt) {
            GetItemSerialLstRp _rtn = new GetItemSerialLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetItemSerialLst(GetItemSerialLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetItemSerialRp GetItemSerial(GetItemSerialRt GetItemSerialRt) {
            GetItemSerialRp _rtn = new GetItemSerialRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetItemSerial(GetItemSerialRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetItemSerialRp SetItemSerial(SetItemSerialRt SetItemSerialRt) {
            SetItemSerialRp _rtn = new SetItemSerialRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetItemSerial(SetItemSerialRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetItemSerialLstByItemRp GetItemSerialLstByItem(GetItemSerialLstByItemRt GetItemSerialLstByItemRt) {
            GetItemSerialLstByItemRp _rtn = new GetItemSerialLstByItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetItemSerialLstByItem(GetItemSerialLstByItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetItemSerialLstByItemRp> GetItemSerialLstByItemAsync(GetItemSerialLstByItemRt GetItemSerialLstByItemRt) {
            GetItemSerialLstByItemRp _rtn = new GetItemSerialLstByItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetItemSerialLstByItemAsync(GetItemSerialLstByItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetItemByKeyRp GetItemByKey(GetItemByKeyRt GetItemByKeyRt) {
            GetItemByKeyRp _rtn = new GetItemByKeyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetItemByKey(GetItemByKeyRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Item Category Master
        public async Task<GetItemCategoryLstRp> GetItemCategoryLstAsync(GetItemCategoryLstRt GetItemCategoryLstRt) {
            GetItemCategoryLstRp _rtn = new GetItemCategoryLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetItemCategoryLstAsync(GetItemCategoryLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetItemCategoryLstRp GetItemCategoryLst(GetItemCategoryLstRt GetItemCategoryLstRt) {
            GetItemCategoryLstRp _rtn = new GetItemCategoryLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetItemCategoryLst(GetItemCategoryLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetItemCategoryRp GetItemCategory(GetItemCategoryRt GetItemCategoryRt) {
            GetItemCategoryRp _rtn = new GetItemCategoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetItemCategory(GetItemCategoryRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetItemCategoryRp SetItemCategory(SetItemCategoryRt SetItemCategoryRt) {
            SetItemCategoryRp _rtn = new SetItemCategoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetItemCategory(SetItemCategoryRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Vendor Master
        public async Task<GetVendorLstRp> GetVendorLstAsync(GetVendorLstRt GetVendorLstRt) {
            GetVendorLstRp _rtn = new GetVendorLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVendorLstAsync(GetVendorLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetVendorLstRp GetVendorLst(GetVendorLstRt GetVendorLstRt) {
            GetVendorLstRp _rtn = new GetVendorLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetVendorLst(GetVendorLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetVendorRp GetVendor(GetVendorRt GetVendorRt) {
            GetVendorRp _rtn = new GetVendorRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetVendor(GetVendorRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetVendorRp SetVendor(SetVendorRt SetVendorRt) {
            SetVendorRp _rtn = new SetVendorRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetVendor(SetVendorRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Warehouse Master
        public async Task<GetWarehouseLstRp> GetWarehouseLstAsync(GetWarehouseLstRt GetWarehouseLstRt) {
            GetWarehouseLstRp _rtn = new GetWarehouseLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetWarehouseLstAsync(GetWarehouseLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetWarehouseLstRp GetWarehouseLst(GetWarehouseLstRt GetWarehouseLstRt) {
            GetWarehouseLstRp _rtn = new GetWarehouseLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetWarehouseLst(GetWarehouseLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetWarehouseRp GetWarehouse(GetWarehouseRt GetWarehouseRt) {
            GetWarehouseRp _rtn = new GetWarehouseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetWarehouse(GetWarehouseRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetWarehouseRp SetWarehouse(SetWarehouseRt SetWarehouseRt) {
            SetWarehouseRp _rtn = new SetWarehouseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetWarehouse(SetWarehouseRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
        #region Process List
        public GetProcessLstRp GetProcessLst(GetProcessLstRt GetProcessLstRt) {
            GetProcessLstRp _rtn = new GetProcessLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetProcessLst(GetProcessLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Purchase Management
        public GetPurchaseLstRp GetPurchaseLst(GetPurchaseLstRt GetPurchaseLstRt) {
            GetPurchaseLstRp _rtn = new GetPurchaseLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPurchaseLst(GetPurchaseLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPurchaseRp GetPurchase(GetPurchaseRt GetPurchaseRt) {
            GetPurchaseRp _rtn = new GetPurchaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPurchase(GetPurchaseRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetPurchaseRp SetPurchase(SetPurchaseRt SetPurchaseRt) {
            SetPurchaseRp _rtn = new SetPurchaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPurchase(SetPurchaseRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetPurchaseDtlLstRp GetPurchaseDtlLst(GetPurchaseDtlLstRt GetPurchaseDtlLstRt) {
            GetPurchaseDtlLstRp _rtn = new GetPurchaseDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPurchaseDtlLst(GetPurchaseDtlLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPurchaseDtlRp GetPurchaseDtl(GetPurchaseDtlRt GetPurchaseDtlRt) {
            GetPurchaseDtlRp _rtn = new GetPurchaseDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPurchaseDtl(GetPurchaseDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetPurchaseDtlRp SetPurchaseDtl(SetPurchaseDtlRt SetPurchaseDtlRt) {
            SetPurchaseDtlRp _rtn = new SetPurchaseDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPurchaseDtl(SetPurchaseDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Stock Adjustment Management
        public async Task<GetStockAdjustmentLstRp> GetStockAdjustmentLstAsync(GetStockAdjustmentLstRt GetStockAdjustmentLstRt) {
            GetStockAdjustmentLstRp _rtn = new GetStockAdjustmentLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetStockAdjustmentLstAsync(GetStockAdjustmentLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetStockAdjustmentLstRp GetStockAdjustmentLst(GetStockAdjustmentLstRt GetStockAdjustmentLstRt) {
            GetStockAdjustmentLstRp _rtn = new GetStockAdjustmentLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockAdjustmentLst(GetStockAdjustmentLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetStockAdjustmentRp GetStockAdjustment(GetStockAdjustmentRt GetStockAdjustmentRt) {
            GetStockAdjustmentRp _rtn = new GetStockAdjustmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockAdjustment(GetStockAdjustmentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetStockAdjustmentDtlLstRp> GetStockAdjustmentDtlLstAsync(GetStockAdjustmentDtlLstRt GetStockAdjustmentDtlLstRt) {
            GetStockAdjustmentDtlLstRp _rtn = new GetStockAdjustmentDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetStockAdjustmentDtlLstAsync(GetStockAdjustmentDtlLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockAdjustmentDtlLstRp GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt GetStockAdjustmentDtlLstRt) {
            GetStockAdjustmentDtlLstRp _rtn = new GetStockAdjustmentDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockAdjustmentDtlRp GetStockAdjustmentDtl(GetStockAdjustmentDtlRt GetStockAdjustmentDtlRt) {
            GetStockAdjustmentDtlRp _rtn = new GetStockAdjustmentDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockAdjustmentDtl(GetStockAdjustmentDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockAdjustmentItemLstRp GetStockAdjustmentItemLst(GetStockAdjustmentItemLstRt GetStockAdjustmentItemLstRt) {
            GetStockAdjustmentItemLstRp _rtn = new GetStockAdjustmentItemLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockAdjustmentItemLst(GetStockAdjustmentItemLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockAdjustmentItemRp GetStockAdjustmentItem(GetStockAdjustmentItemRt GetStockAdjustmentItemRt) {
            GetStockAdjustmentItemRp _rtn = new GetStockAdjustmentItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockAdjustmentItem(GetStockAdjustmentItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetStockAdjustmentRp SetStockAdjustment(SetStockAdjustmentRt SetStockAdjustmentRt) {
            SetStockAdjustmentRp _rtn = new SetStockAdjustmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockAdjustment(SetStockAdjustmentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetStockAdjustmentDtlRp SetStockAdjustmentDtl(SetStockAdjustmentDtlRt SetStockAdjustmentDtlRt) {
            SetStockAdjustmentDtlRp _rtn = new SetStockAdjustmentDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockAdjustmentDtl(SetStockAdjustmentDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetStockAdjustmentItemRp SetStockAdjustmentItem(SetStockAdjustmentItemRt SetStockAdjustmentItemRt) {
            SetStockAdjustmentItemRp _rtn = new SetStockAdjustmentItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockAdjustmentItem(SetStockAdjustmentItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion



        #region Stock Sales Management
        public GetStockSalesRp GetStockSales(GetStockSalesRt GetStockSalesRt) {
            GetStockSalesRp _rtn = new GetStockSalesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSales(GetStockSalesRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockSalesDtlRp GetStockSalesDtl(GetStockSalesDtlRt GetStockSalesDtlRt) {
            GetStockSalesDtlRp _rtn = new GetStockSalesDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSalesDtl(GetStockSalesDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockSalesDtlLstRp GetStockSalesDtlLst(GetStockSalesDtlLstRt GetStockSalesDtlLstRt) {
            GetStockSalesDtlLstRp _rtn = new GetStockSalesDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSalesDtlLst(GetStockSalesDtlLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetStockSalesItemRp GetStockSalesItem(GetStockSalesItemRt GetStockSalesItemRt) {
            GetStockSalesItemRp _rtn = new GetStockSalesItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSalesItem(GetStockSalesItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockSalesItemLstRp GetStockSalesItemLst(GetStockSalesItemLstRt GetStockSalesItemLstRt) {
            GetStockSalesItemLstRp _rtn = new GetStockSalesItemLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSalesItemLst(GetStockSalesItemLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockSalesItemLstByItemRp GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt GetStockSalesItemLstByItemRt) {
            GetStockSalesItemLstByItemRp _rtn = new GetStockSalesItemLstByItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt GetStockSalesItemLstByAgentRt) {
            GetStockSalesItemLstByAgentRp _rtn = new GetStockSalesItemLstByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockSalesLstRp GetStockSalesLst(GetStockSalesLstRt GetStockSalesLstRt) {
            GetStockSalesLstRp _rtn = new GetStockSalesLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSalesLst(GetStockSalesLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetStockSalesLstRp> GetStockSalesLstAsync(GetStockSalesLstRt GetStockSalesLstRt) {
            GetStockSalesLstRp _rtn = new GetStockSalesLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetStockSalesLstAsync(GetStockSalesLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public ActionInventoryStockSalesRp ActionInventoryStockSales(ActionInventoryStockSalesRt ActionInventoryStockSalesRt) {
            ActionInventoryStockSalesRp _rtn = new ActionInventoryStockSalesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionInventoryStockSales(ActionInventoryStockSalesRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public ActionInventoryStockMovementRp ActionInventoryStockMovement(ActionInventoryStockMovementRt ActionInventoryStockMovementRt) {
            ActionInventoryStockMovementRp _rtn = new ActionInventoryStockMovementRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionInventoryStockMovement(ActionInventoryStockMovementRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public ActionInventoryStockAdjustmentRp ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt ActionInventoryStockAdjustmentRt) {
            ActionInventoryStockAdjustmentRp _rtn = new ActionInventoryStockAdjustmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetStockSalesRp SetStockSales(SetStockSalesRt SetStockSalesRt) {
            SetStockSalesRp _rtn = new SetStockSalesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockSales(SetStockSalesRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetStockSalesDtlRp SetStockSalesDtl(SetStockSalesDtlRt SetStockSalesDtlRt) {
            SetStockSalesDtlRp _rtn = new SetStockSalesDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockSalesDtl(SetStockSalesDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetStockSalesItemRp SetStockSalesItem(SetStockSalesItemRt SetStockSalesItemRt) {
            SetStockSalesItemRp _rtn = new SetStockSalesItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockSalesItem(SetStockSalesItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Stock Movement Management
        public GetStockMovementRp GetStockMovement(GetStockMovementRt GetStockMovementRt) {
            GetStockMovementRp _rtn = new GetStockMovementRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockMovement(GetStockMovementRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockMovementDtlRp GetStockMovementDtl(GetStockMovementDtlRt GetStockMovementDtlRt) {
            GetStockMovementDtlRp _rtn = new GetStockMovementDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockMovementDtl(GetStockMovementDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockMovementDtlLstRp GetStockMovementDtlLst(GetStockMovementDtlLstRt GetStockMovementDtlLstRt) {
            GetStockMovementDtlLstRp _rtn = new GetStockMovementDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockMovementDtlLst(GetStockMovementDtlLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetStockMovementItemRp GetStockMovementItem(GetStockMovementItemRt GetStockMovementItemRt) {
            GetStockMovementItemRp _rtn = new GetStockMovementItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockMovementItem(GetStockMovementItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockMovementItemLstRp GetStockMovementItemLst(GetStockMovementItemLstRt GetStockMovementItemLstRt) {
            GetStockMovementItemLstRp _rtn = new GetStockMovementItemLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockMovementItemLst(GetStockMovementItemLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetStockMovementLstRp GetStockMovementLst(GetStockMovementLstRt GetStockMovementLstRt) {
            GetStockMovementLstRp _rtn = new GetStockMovementLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockMovementLst(GetStockMovementLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetStockMovementLstRp> GetStockMovementLstAsync(GetStockMovementLstRt GetStockMovementLstRt) {
            GetStockMovementLstRp _rtn = new GetStockMovementLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetStockMovementLstAsync(GetStockMovementLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetStockMovementRp SetStockMovement(SetStockMovementRt SetStockMovementRt) {
            SetStockMovementRp _rtn = new SetStockMovementRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockMovement(SetStockMovementRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetStockMovementDtlRp SetStockMovementDtl(SetStockMovementDtlRt SetStockMovementDtlRt) {
            SetStockMovementDtlRp _rtn = new SetStockMovementDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockMovementDtl(SetStockMovementDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetStockMovementItemRp SetStockMovementItem(SetStockMovementItemRt SetStockMovementItemRt) {
            SetStockMovementItemRp _rtn = new SetStockMovementItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetStockMovementItem(SetStockMovementItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Stock Inventory Query
        public GetStockInventoryLstRp GetStockInventoryLst(GetStockInventoryLstRt GetStockInventoryLstRt) {
            GetStockInventoryLstRp _rtn = new GetStockInventoryLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockInventoryLst(GetStockInventoryLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetStockInventorySummaryLstRp GetStockInventorySummaryLst(GetStockInventorySummaryLstRt GetStockInventorySummaryLstRt) {
            GetStockInventorySummaryLstRp _rtn = new GetStockInventorySummaryLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockInventorySummaryLst(GetStockInventorySummaryLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetStockInventoryTotalLstRp GetStockInventoryTotalLst(GetStockInventoryTotalLstRt GetStockInventoryTotalLstRt) {
            GetStockInventoryTotalLstRp _rtn = new GetStockInventoryTotalLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockInventoryTotalLst(GetStockInventoryTotalLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPurchaseDtlLstByItemRp GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt GetPurchaseDtlLstByItemRt) {
            GetPurchaseDtlLstByItemRp _rtn = new GetPurchaseDtlLstByItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockAdjustmentDtlLstByItemRp GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt GetStockAdjustmentDtlLstByItemRt) {
            GetStockAdjustmentDtlLstByItemRp _rtn = new GetStockAdjustmentDtlLstByItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockMovementDtlLstByItemRp GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt GetStockMovementDtlLstByItemRt) {
            GetStockMovementDtlLstByItemRp _rtn = new GetStockMovementDtlLstByItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetStockSalesDtlLstByItemRp GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt GetStockSalesDtlLstByItemRt) {
            GetStockSalesDtlLstByItemRp _rtn = new GetStockSalesDtlLstByItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        public void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult) {
            using (var _client = CreateClient()) {
                try {
                    _client.CheckIsStockEnough(pRowID, pType, ref pResult);
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public GetPurchaseReportRp GetPurchaseReport(GetPurchaseReportRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.GetPurchaseReport(pRt);
                } catch (Exception e) {
                    throw e;
                }
            }
        }

        public GetStockAdjustmentReportRp GetStockAdjustmentReport(GetStockAdjustmentReportRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.GetStockAdjustmentReport(pRt);
                } catch (Exception e) {
                    throw e;
                }
            }
        }

        public GetStockSalesReportRp GetStockSalesReport(GetStockSalesReportRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.GetStockSalesReport(pRt);
                } catch (Exception e) {
                    throw e;
                }
            }
        }

        #region User Master
        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt GetUsers_ByDeptRt) {
            GetUsers_ByDeptRp _rtn = new GetUsers_ByDeptRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsers_ByDept(GetUsers_ByDeptRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        public GetPurchaseByLotNoRp GetPurchaseByLotNo(GetPurchaseByLotNoRt GetPurchaseByLotNoRt) {
            GetPurchaseByLotNoRp _rtn = new GetPurchaseByLotNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPurchaseByLotNo(GetPurchaseByLotNoRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
