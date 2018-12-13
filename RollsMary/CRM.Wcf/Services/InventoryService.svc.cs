using CRM.Data.Infos.Inventory;
using CRM.Data.Infos.Report;
using CRM.Data.RequestModels.Inventory;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Inventory;
using System;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "MarketingService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select MarketingService.svc or MarketingService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class InventoryService : IInventoryService {

        #region Item Master
        public GetItemLstRp GetItemLst(GetItemLstRt pRt) {
            GetItemLstRp _rp = new GetItemLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetItemLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetItemRp GetItem(GetItemRt pRt) {
            GetItemRp _rp = new GetItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetItemRp SetItem(SetItemRt pRt) {
            SetItemRp _rp = new SetItemRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetItem(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetItemSerialLstRp GetItemSerialLst(GetItemSerialLstRt pRt) {
            GetItemSerialLstRp _rp = new GetItemSerialLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetItemSerialLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetItemSerialRp GetItemSerial(GetItemSerialRt pRt) {
            GetItemSerialRp _rp = new GetItemSerialRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetItemSerial(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetItemSerialRp SetItemSerial(SetItemSerialRt pRt) {
            SetItemSerialRp _rp = new SetItemSerialRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetItemSerial(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetItemSerialLstByItemRp GetItemSerialLstByItem(GetItemSerialLstByItemRt pRt) {
            GetItemSerialLstByItemRp _rp = new GetItemSerialLstByItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetItemSerialLstByItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetItemByKeyRp GetItemByKey(GetItemByKeyRt pRt) {
            GetItemByKeyRp _rp = new GetItemByKeyRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetItemByKey(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Item Category Master
        public GetItemCategoryLstRp GetItemCategoryLst(GetItemCategoryLstRt pRt) {
            GetItemCategoryLstRp _rp = new GetItemCategoryLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetItemCategoryLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetItemCategoryRp GetItemCategory(GetItemCategoryRt pRt) {
            GetItemCategoryRp _rp = new GetItemCategoryRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetItemCategory(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetItemCategoryRp SetItemCategory(SetItemCategoryRt pRt) {
            SetItemCategoryRp _rp = new SetItemCategoryRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetItemCategory(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Vendor Master
        public GetVendorLstRp GetVendorLst(GetVendorLstRt pRt) {
            GetVendorLstRp _rp = new GetVendorLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetVendorLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetVendorRp GetVendor(GetVendorRt pRt) {
            GetVendorRp _rp = new GetVendorRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetVendor(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetVendorRp SetVendor(SetVendorRt pRt) {
            SetVendorRp _rp = new SetVendorRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetVendor(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Warehouse Master
        public GetWarehouseLstRp GetWarehouseLst(GetWarehouseLstRt pRt) {
            GetWarehouseLstRp _rp = new GetWarehouseLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetWarehouseLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetWarehouseRp GetWarehouse(GetWarehouseRt pRt) {
            GetWarehouseRp _rp = new GetWarehouseRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetWarehouse(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetWarehouseRp SetWarehouse(SetWarehouseRt pRt) {
            SetWarehouseRp _rp = new SetWarehouseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetWarehouse(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Process List
        public GetProcessLstRp GetProcessLst(GetProcessLstRt pRt) {
            GetProcessLstRp _rp = new GetProcessLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetProcessLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Purchase Entry
        public GetPurchaseLstRp GetPurchaseLst(GetPurchaseLstRt pRt) {
            GetPurchaseLstRp _rp = new GetPurchaseLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetPurchaseLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPurchaseRp GetPurchase(GetPurchaseRt pRt) {
            GetPurchaseRp _rp = new GetPurchaseRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetPurchase(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetPurchaseRp SetPurchase(SetPurchaseRt pRt) {
            SetPurchaseRp _rp = new SetPurchaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetPurchase(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPurchaseDtlLstRp GetPurchaseDtlLst(GetPurchaseDtlLstRt pRt) {
            GetPurchaseDtlLstRp _rp = new GetPurchaseDtlLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetPurchaseDtlLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPurchaseDtlRp GetPurchaseDtl(GetPurchaseDtlRt pRt) {
            GetPurchaseDtlRp _rp = new GetPurchaseDtlRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetPurchaseDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetPurchaseDtlRp SetPurchaseDtl(SetPurchaseDtlRt pRt) {
            SetPurchaseDtlRp _rp = new SetPurchaseDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetPurchaseDtl(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region StockAdjustment Master
        public GetStockAdjustmentLstRp GetStockAdjustmentLst(GetStockAdjustmentLstRt pRt) {
            GetStockAdjustmentLstRp _rp = new GetStockAdjustmentLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockAdjustmentLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockAdjustmentRp GetStockAdjustment(GetStockAdjustmentRt pRt) {
            GetStockAdjustmentRp _rp = new GetStockAdjustmentRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockAdjustment(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockAdjustmentDtlLstRp GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt pRt) {
            GetStockAdjustmentDtlLstRp _rp = new GetStockAdjustmentDtlLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockAdjustmentDtlLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockAdjustmentDtlRp GetStockAdjustmentDtl(GetStockAdjustmentDtlRt pRt) {
            GetStockAdjustmentDtlRp _rp = new GetStockAdjustmentDtlRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockAdjustmentDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockAdjustmentItemLstRp GetStockAdjustmentItemLst(GetStockAdjustmentItemLstRt pRt) {
            GetStockAdjustmentItemLstRp _rp = new GetStockAdjustmentItemLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockAdjustmentItemLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockAdjustmentItemRp GetStockAdjustmentItem(GetStockAdjustmentItemRt pRt) {
            GetStockAdjustmentItemRp _rp = new GetStockAdjustmentItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockAdjustmentItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetStockAdjustmentRp SetStockAdjustment(SetStockAdjustmentRt pRt) {
            SetStockAdjustmentRp _rp = new SetStockAdjustmentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockAdjustment(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetStockAdjustmentDtlRp SetStockAdjustmentDtl(SetStockAdjustmentDtlRt pRt) {
            SetStockAdjustmentDtlRp _rp = new SetStockAdjustmentDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockAdjustmentDtl(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetStockAdjustmentItemRp SetStockAdjustmentItem(SetStockAdjustmentItemRt pRt) {
            SetStockAdjustmentItemRp _rp = new SetStockAdjustmentItemRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockAdjustmentItem(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Stock Sales Management
        public GetStockSalesRp GetStockSales(GetStockSalesRt pRt) {
            GetStockSalesRp _rp = new GetStockSalesRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSales(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockSalesDtlRp GetStockSalesDtl(GetStockSalesDtlRt pRt) {
            GetStockSalesDtlRp _rp = new GetStockSalesDtlRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSalesDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockSalesDtlLstRp GetStockSalesDtlLst(GetStockSalesDtlLstRt pRt) {
            GetStockSalesDtlLstRp _rp = new GetStockSalesDtlLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSalesDtlLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockSalesItemRp GetStockSalesItem(GetStockSalesItemRt pRt) {
            GetStockSalesItemRp _rp = new GetStockSalesItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSalesItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockSalesItemLstRp GetStockSalesItemLst(GetStockSalesItemLstRt pRt) {
            GetStockSalesItemLstRp _rp = new GetStockSalesItemLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSalesItemLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockSalesItemLstByItemRp GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt pRt) {
            GetStockSalesItemLstByItemRp _rp = new GetStockSalesItemLstByItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSalesItemLstByItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt pRt) {
            GetStockSalesItemLstByAgentRp _rp = new GetStockSalesItemLstByAgentRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSalesItemLstByAgent(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockSalesLstRp GetStockSalesLst(GetStockSalesLstRt pRt) {
            GetStockSalesLstRp _rp = new GetStockSalesLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSalesLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetStockSalesRp SetStockSales(SetStockSalesRt pRt) {
            SetStockSalesRp _rp = new SetStockSalesRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockSales(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionInventoryStockSalesRp ActionInventoryStockSales(ActionInventoryStockSalesRt pRt) {
            ActionInventoryStockSalesRp _rp = new ActionInventoryStockSalesRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.ActionInventoryStockSales(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionInventoryStockMovementRp ActionInventoryStockMovement(ActionInventoryStockMovementRt pRt) {
            ActionInventoryStockMovementRp _rp = new ActionInventoryStockMovementRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.ActionInventoryStockMovement(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionInventoryStockAdjustmentRp ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt pRt) {
            ActionInventoryStockAdjustmentRp _rp = new ActionInventoryStockAdjustmentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.ActionInventoryStockAdjustment(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetStockSalesDtlRp SetStockSalesDtl(SetStockSalesDtlRt pRt) {
            SetStockSalesDtlRp _rp = new SetStockSalesDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockSalesDtl(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetStockSalesItemRp SetStockSalesItem(SetStockSalesItemRt pRt) {
            SetStockSalesItemRp _rp = new SetStockSalesItemRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockSalesItem(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Stock Movement Management
        public GetStockMovementRp GetStockMovement(GetStockMovementRt pRt) {
            GetStockMovementRp _rp = new GetStockMovementRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockMovement(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockMovementDtlRp GetStockMovementDtl(GetStockMovementDtlRt pRt) {
            GetStockMovementDtlRp _rp = new GetStockMovementDtlRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockMovementDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockMovementDtlLstRp GetStockMovementDtlLst(GetStockMovementDtlLstRt pRt) {
            GetStockMovementDtlLstRp _rp = new GetStockMovementDtlLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockMovementDtlLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockMovementItemRp GetStockMovementItem(GetStockMovementItemRt pRt) {
            GetStockMovementItemRp _rp = new GetStockMovementItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockMovementItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockMovementItemLstRp GetStockMovementItemLst(GetStockMovementItemLstRt pRt) {
            GetStockMovementItemLstRp _rp = new GetStockMovementItemLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockMovementItemLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockMovementLstRp GetStockMovementLst(GetStockMovementLstRt pRt) {
            GetStockMovementLstRp _rp = new GetStockMovementLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockMovementLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetStockMovementRp SetStockMovement(SetStockMovementRt pRt) {
            SetStockMovementRp _rp = new SetStockMovementRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockMovement(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetStockMovementDtlRp SetStockMovementDtl(SetStockMovementDtlRt pRt) {
            SetStockMovementDtlRp _rp = new SetStockMovementDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockMovementDtl(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetStockMovementItemRp SetStockMovementItem(SetStockMovementItemRt pRt) {
            SetStockMovementItemRp _rp = new SetStockMovementItemRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.SetStockMovementItem(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Stock Inventory Query
        public GetStockInventoryLstRp GetStockInventoryLst(GetStockInventoryLstRt pRt) {
            GetStockInventoryLstRp _rp = new GetStockInventoryLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockInventoryLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockInventorySummaryLstRp GetStockInventorySummaryLst(GetStockInventorySummaryLstRt pRt) {
            GetStockInventorySummaryLstRp _rp = new GetStockInventorySummaryLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockInventorySummaryLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockInventoryTotalLstRp GetStockInventoryTotalLst(GetStockInventoryTotalLstRt pRt) {
            GetStockInventoryTotalLstRp _rp = new GetStockInventoryTotalLstRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockInventoryTotalLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPurchaseDtlLstByItemRp GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt pRt) {
            GetPurchaseDtlLstByItemRp _rp = new GetPurchaseDtlLstByItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetPurchaseDtlLstByItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockAdjustmentDtlLstByItemRp GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt pRt) {
            GetStockAdjustmentDtlLstByItemRp _rp = new GetStockAdjustmentDtlLstByItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockAdjustmentDtlLstByItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockMovementDtlLstByItemRp GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt pRt) {
            GetStockMovementDtlLstByItemRp _rp = new GetStockMovementDtlLstByItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockMovementDtlLstByItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetStockSalesDtlLstByItemRp GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt pRt) {
            GetStockSalesDtlLstByItemRp _rp = new GetStockSalesDtlLstByItemRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetStockSalesDtlLstByItem(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult) {
            try {
                InventoryInfo _info = new InventoryInfo();
                _info.CheckIsStockEnough(pRowID, pType, ref pResult);

            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public GetPurchaseReportRp GetPurchaseReport(GetPurchaseReportRt pRt) {
            var _rp = new GetPurchaseReportRp();
            var _msg = string.Empty;

            try {
                var _info = new ReportInfo();
                _rp.wData = _info.GetPurchaseReport(pRt.pXMLFilter, pRt.pLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }

        public GetStockAdjustmentReportRp GetStockAdjustmentReport(GetStockAdjustmentReportRt pRt) {
            var _rp = new GetStockAdjustmentReportRp();
            var _msg = string.Empty;

            try {
                var _info = new ReportInfo();
                _rp.wData = _info.GetStockAdjustmentReport(pRt.pXMLFilter, pRt.pLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }

        public GetStockSalesReportRp GetStockSalesReport(GetStockSalesReportRt pRt) {
            var _rp = new GetStockSalesReportRp();
            var _msg = string.Empty;

            try {
                var _info = new ReportInfo();
                _rp.wData = _info.GetStockSalesReport(pRt.pXMLFilter, pRt.bLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }

        public GetPurchaseByLotNoRp GetPurchaseByLotNo(GetPurchaseByLotNoRt pRt) {
            GetPurchaseByLotNoRp _rp = new GetPurchaseByLotNoRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetPurchaseByLotNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockMovementReportRp GetStockMovementReport(GetStockMovementReportRt pRt) {
            var _rp = new GetStockMovementReportRp();
            var _msg = string.Empty;

            try {
                var _info = new ReportInfo();
                _rp.wData = _info.GetStockMovementReport(pRt.pXMLFilter, pRt.pLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }
        #endregion

        #region User Maser
        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt) {
            GetUsers_ByDeptRp _rp = new GetUsers_ByDeptRp();
            string _msg = String.Empty;
            try {
                InventoryInfo _info = new InventoryInfo();
                _rp.wLst = _info.GetUsers_ByDept(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion
    }
}
