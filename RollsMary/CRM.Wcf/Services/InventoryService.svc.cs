using CRM.Data.Infos.Inventory;
using CRM.Data.Infos.Report;
using CRM.Data.RequestModels.Inventory;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Inventory;
using System;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class InventoryService : IInventoryService {
        private TResult Invoke<TResult>(Func<InventoryInfo, TResult> pMethod, ref string pMsg) {
            var _result = default(TResult);

            try {
                var _info = new InventoryInfo();

                _result = pMethod.Invoke(_info);

                pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
            } catch (Exception e) {
                _result = default(TResult);

                pMsg = $"{e.Message}{pMsg}";
            }

            return _result;
        }

        private TResult Report_Invoke<TResult>(Func<ReportInfo, TResult> pMethod, ref string pMsg) {
            var _result = default(TResult);

            try {
                var _info = new ReportInfo();

                _result = pMethod.Invoke(_info);

                pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
            } catch (Exception e) {
                _result = default(TResult);

                pMsg = $"{e.Message}{pMsg}";
            }

            return _result;
        }

        #region Item Category
        public SetItemCategoryRp SetItemCategory(SetItemCategoryRt pRt) {
            var _rp = new SetItemCategoryRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetItemCategory(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetItemCategoryRp GetItemCategory(GetItemCategoryRt pRt) {
            var _rp = new GetItemCategoryRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetItemCategory(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetItemCategoryLstRp GetItemCategoryLst(GetItemCategoryLstRt pRt) {
            var _rp = new GetItemCategoryLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetItemCategoryLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Item
        public SetItemRp SetItem(SetItemRt pRt) {
            var _rp = new SetItemRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetItem(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetItemRp GetItem(GetItemRt pRt) {
            var _rp = new GetItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetItemLstRp GetItemLst(GetItemLstRt pRt) {
            var _rp = new GetItemLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetItemLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetItemByKeyRp GetItemByKey(GetItemByKeyRt pRt) {
            var _rp = new GetItemByKeyRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetItemByKey(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetItemSerialRp SetItemSerial(SetItemSerialRt pRt) {
            var _rp = new SetItemSerialRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetItemSerial(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetItemSerialRp GetItemSerial(GetItemSerialRt pRt) {
            var _rp = new GetItemSerialRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetItemSerial(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetItemSerialLstByItemRp GetItemSerialLstByItem(GetItemSerialLstByItemRt pRt) {
            var _rp = new GetItemSerialLstByItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetItemSerialLstByItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Vendor
        public SetVendorRp SetVendor(SetVendorRt pRt) {
            var _rp = new SetVendorRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetVendor(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetVendorRp GetVendor(GetVendorRt pRt) {
            var _rp = new GetVendorRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetVendor(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetVendorLstRp GetVendorLst(GetVendorLstRt pRt) {
            var _rp = new GetVendorLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetVendorLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Warehouse
        public SetWarehouseRp SetWarehouse(SetWarehouseRt pRt) {
            var _rp = new SetWarehouseRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetWarehouse(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetWarehouseRp GetWarehouse(GetWarehouseRt pRt) {
            var _rp = new GetWarehouseRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetWarehouse(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }


        public GetWarehouseLstRp GetWarehouseLst(GetWarehouseLstRt pRt) {
            var _rp = new GetWarehouseLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetWarehouseLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Purchase
        public SetPurchaseRp SetPurchase(SetPurchaseRt pRt) {
            var _rp = new SetPurchaseRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetPurchase(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseRp GetPurchase(GetPurchaseRt pRt) {
            var _rp = new GetPurchaseRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPurchase(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseLstRp GetPurchaseLst(GetPurchaseLstRt pRt) {
            var _rp = new GetPurchaseLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPurchaseLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetPurchaseDtlRp SetPurchaseDtl(SetPurchaseDtlRt pRt) {
            var _rp = new SetPurchaseDtlRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetPurchaseDtl(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseDtlRp GetPurchaseDtl(GetPurchaseDtlRt pRt) {
            var _rp = new GetPurchaseDtlRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPurchaseDtl(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseDtlLstRp GetPurchaseDtlLst(GetPurchaseDtlLstRt pRt) {
            var _rp = new GetPurchaseDtlLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPurchaseDtlLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseReportRp GetPurchaseReport(GetPurchaseReportRt pRt) {
            var _rp = new GetPurchaseReportRp();
            var _msg = string.Empty;

            _rp.wData = this.Report_Invoke(_info => _info.GetPurchaseReport(pRt.pXMLFilter, pRt.pLangCd, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Stock Adjustment
        public ActionInventoryStockAdjustmentRp ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt pRt) {
            var _rp = new ActionInventoryStockAdjustmentRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.ActionInventoryStockAdjustment(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public SetStockAdjustmentRp SetStockAdjustment(SetStockAdjustmentRt pRt) {
            var _rp = new SetStockAdjustmentRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetStockAdjustment(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockAdjustmentRp GetStockAdjustment(GetStockAdjustmentRt pRt) {
            var _rp = new GetStockAdjustmentRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockAdjustment(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockAdjustmentLstRp GetStockAdjustmentLst(GetStockAdjustmentLstRt pRt) {
            var _rp = new GetStockAdjustmentLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockAdjustmentLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetStockAdjustmentItemRp SetStockAdjustmentItem(SetStockAdjustmentItemRt pRt) {
            var _rp = new SetStockAdjustmentItemRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetStockAdjustmentItem(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockAdjustmentItemRp GetStockAdjustmentItem(GetStockAdjustmentItemRt pRt) {
            var _rp = new GetStockAdjustmentItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockAdjustmentItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockAdjustmentDtlLstRp GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt pRt) {
            var _rp = new GetStockAdjustmentDtlLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockAdjustmentDtlLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockAdjustmentReportRp GetStockAdjustmentReport(GetStockAdjustmentReportRt pRt) {
            var _rp = new GetStockAdjustmentReportRp();
            var _msg = string.Empty;

            _rp.wData = this.Report_Invoke(_info => _info.GetStockAdjustmentReport(pRt.pXMLFilter, pRt.pLangCd, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Stock Movement
        public ActionInventoryStockMovementRp ActionInventoryStockMovement(ActionInventoryStockMovementRt pRt) {
            var _rp = new ActionInventoryStockMovementRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.ActionInventoryStockMovement(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public SetStockMovementRp SetStockMovement(SetStockMovementRt pRt) {
            var _rp = new SetStockMovementRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetStockMovement(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockMovementRp GetStockMovement(GetStockMovementRt pRt) {
            var _rp = new GetStockMovementRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockMovement(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockMovementLstRp GetStockMovementLst(GetStockMovementLstRt pRt) {
            var _rp = new GetStockMovementLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockMovementLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetStockMovementItemRp SetStockMovementItem(SetStockMovementItemRt pRt) {
            var _rp = new SetStockMovementItemRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetStockMovementItem(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockMovementItemRp GetStockMovementItem(GetStockMovementItemRt pRt) {
            var _rp = new GetStockMovementItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockMovementItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockMovementItemLstRp GetStockMovementItemLst(GetStockMovementItemLstRt pRt) {
            var _rp = new GetStockMovementItemLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockMovementItemLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockMovementDtlLstRp GetStockMovementDtlLst(GetStockMovementDtlLstRt pRt) {
            var _rp = new GetStockMovementDtlLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockMovementDtlLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockMovementReportRp GetStockMovementReport(GetStockMovementReportRt pRt) {
            var _rp = new GetStockMovementReportRp();
            var _msg = string.Empty;

            _rp.wData = this.Report_Invoke(_info => _info.GetStockMovementReport(pRt.pXMLFilter, pRt.pLangCd, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Stock Sales
        public ActionInventoryStockSalesRp ActionInventoryStockSales(ActionInventoryStockSalesRt pRt) {
            var _rp = new ActionInventoryStockSalesRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.ActionInventoryStockSales(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public SetStockSalesRp SetStockSales(SetStockSalesRt pRt) {
            var _rp = new SetStockSalesRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetStockSales(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesRp GetStockSales(GetStockSalesRt pRt) {
            var _rp = new GetStockSalesRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSales(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesLstRp GetStockSalesLst(GetStockSalesLstRt pRt) {
            var _rp = new GetStockSalesLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSalesLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetStockSalesDtlRp SetStockSalesDtl(SetStockSalesDtlRt pRt) {
            var _rp = new SetStockSalesDtlRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetStockSalesDtl(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesDtlLstRp GetStockSalesDtlLst(GetStockSalesDtlLstRt pRt) {
            var _rp = new GetStockSalesDtlLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSalesDtlLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesItemLstRp GetStockSalesItemLst(GetStockSalesItemLstRt pRt) {
            var _rp = new GetStockSalesItemLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSalesItemLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesItemLstByItemRp GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt pRt) {
            var _rp = new GetStockSalesItemLstByItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSalesItemLstByItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt pRt) {
            var _rp = new GetStockSalesItemLstByAgentRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSalesItemLstByAgent(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesReportRp GetStockSalesReport(GetStockSalesReportRt pRt) {
            var _rp = new GetStockSalesReportRp();
            var _msg = string.Empty;

            _rp.wData = this.Report_Invoke(_info => _info.GetStockSalesReport(pRt.pXMLFilter, pRt.pLangCd, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseByLotNoRp GetPurchaseByLotNo(GetPurchaseByLotNoRt pRt) {
            var _rp = new GetPurchaseByLotNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPurchaseByLotNo(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt) {
            var _rp = new GetUsers_ByDeptRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetUsers_ByDept(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Stock Inventory
        public GetStockInventoryLstRp GetStockInventoryLst(GetStockInventoryLstRt pRt) {
            var _rp = new GetStockInventoryLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockInventoryLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockInventorySummaryLstRp GetStockInventorySummaryLst(GetStockInventorySummaryLstRt pRt) {
            var _rp = new GetStockInventorySummaryLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockInventorySummaryLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockInventoryTotalLstRp GetStockInventoryTotalLst(GetStockInventoryTotalLstRt pRt) {
            var _rp = new GetStockInventoryTotalLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockInventoryTotalLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseDtlLstByItemRp GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt pRt) {
            var _rp = new GetPurchaseDtlLstByItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPurchaseDtlLstByItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockAdjustmentDtlLstByItemRp GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt pRt) {
            var _rp = new GetStockAdjustmentDtlLstByItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockAdjustmentDtlLstByItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockMovementDtlLstByItemRp GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt pRt) {
            var _rp = new GetStockMovementDtlLstByItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockMovementDtlLstByItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesDtlLstByItemRp GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt pRt) {
            var _rp = new GetStockSalesDtlLstByItemRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSalesDtlLstByItem(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        public GetProcessLstRp GetProcessLst(GetProcessLstRt pRt) {
            var _rp = new GetProcessLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetProcessLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult) {
            try {
                new InventoryInfo().CheckIsStockEnough(pRowID, pType, ref pResult);
            } catch (Exception e) {
                throw new Exception(e.Message);
            }
        }
    }
}
