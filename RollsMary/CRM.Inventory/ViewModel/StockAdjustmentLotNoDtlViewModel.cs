using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 貨存調整管理 > 貨存調整記錄 > 貨存調整產品記錄 > 調整產品批次記錄
    /// </summary>
    public class StockAdjustmentLotNoDtlViewModel : ViewModelBase {

        #region CleanUp
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockAdjustmentLotNoDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private long CurrentItemRid = 0;
        private long CurrentWarehouseRid = 0;

        #endregion private properties
        public StockAdjustmentLotNoDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }

        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }

        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__StatusLst; }
            set {
                Set(() => StatusLst, ref __StatusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private string _SelectedLotNo;
        public string SelectedLotNo {
            get { return this._SelectedLotNo; }
            set {
                Set(() => SelectedLotNo, ref _SelectedLotNo, value);
                RaisePropertyChanged("LotNoLst");
            }
        }
        private ObservableCollection<Option> __LotNoLst;
        public ObservableCollection<Option> LotNoLst {
            get { return this.__LotNoLst; }
            set {
                Set(() => LotNoLst, ref __LotNoLst, value);
                RaisePropertyChanged("LotNoLst");
            }
        }

        private long _LotNoRid;
        public long LotNoRid {
            get { return this._LotNoRid; }
            set {
                Set(() => LotNoRid, ref _LotNoRid, value);

            }
        }

        private bool _IsEnable_Details;
        public bool IsEnable_Details {
            get { return this._IsEnable_Details; }
            set {
                Set(() => IsEnable_Details, ref _IsEnable_Details, value);

            }
        }

        //private GetStockAdjustmentResult __StockAdjustmentResultData;
        //public GetStockAdjustmentResult StockAdjustmentResultData {
        //    get { return __StockAdjustmentResultData; }
        //    set {
        //        Set(() => StockAdjustmentResultData, ref __StockAdjustmentResultData, value);
        //        RaisePropertyChanged("StockAdjustmentResultData");
        //    }
        //}

        private GetStockAdjustmentItemResult __StockAdjustmentItemResultData;
        public GetStockAdjustmentItemResult StockAdjustmentItemResultData {
            get { return __StockAdjustmentItemResultData; }
            set {
                Set(() => StockAdjustmentItemResultData, ref __StockAdjustmentItemResultData, value);
                RaisePropertyChanged("StockAdjustmentItemResultData");
            }
        }


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKADJUSTMENTLOTNODTL;
            ModuleTitle = "STOCKADJUSTMENTLOTNODTL";
            TitleName = Lang.typeSTOCKADJUSTMENTLOTNODTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsEnable_Details = true;

            if (ParamIn.bData != null) {
                if (ParamIn.bData is GetStockAdjustmentResult) {
                    CurrentWarehouseRid = ((GetStockAdjustmentResult)ParamIn.bData).wWarehouseRid;
                    if ((((GetStockAdjustmentResult)ParamIn.bData).wAdjustmentStatus == "COMPLETE") || (((GetStockAdjustmentResult)ParamIn.bData).wAdjustmentStatus == "CANCEL")) {
                        IsEnable_Details = false;
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                } else if (ParamIn.bData is GetStockAdjustmentDtlLstByItemResult) {
                    CurrentWarehouseRid = ((GetStockAdjustmentDtlLstByItemResult)ParamIn.bData).wWarehouseRid ?? 0;                    
                    if ((((GetStockAdjustmentDtlLstByItemResult)ParamIn.bData).wAdjustmentStatus == "COMPLETE") || (((GetStockAdjustmentDtlLstByItemResult)ParamIn.bData).wAdjustmentStatus == "CANCEL")) {
                        IsEnable_Details = false;
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            if (ParamIn.bRefNo != null) {
                CurrentItemRid = Func.ConvertStringToInt64(ParamIn.bRefNo);
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LotNoRid = ParamIn.bRowID;
                } else {
                    StockAdjustmentItemResultData.wStatus = 'A';
                }
            } else {
                StockAdjustmentItemResultData = new GetStockAdjustmentItemResult {
                    wStockAdjustmentDtlRid = ParamIn.bRowID,
                    wPurchaseRid = 0,
                    wUnitCostHKD = 0,
                    wQty = 0,
                    wStatus = 'A'
                };
                SelectedLotNo = "";
                SelectedStatus = "A";
            }
            LoadLotNo();
            LoadStatus();
            base.Preload();
        }

        private void LoadData(long pRowID) {
            try {
                GetStockAdjustmentItemRt _rt = new GetStockAdjustmentItemRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetStockAdjustmentItemRp _u = _repository.GetStockAdjustmentItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockAdjustmentItemResult[] _lst = _u.wLst;
                        StockAdjustmentItemResultData = _lst.FirstOrDefault();
                        LotNoRid = _lst.FirstOrDefault().RowID;
                        SelectedLotNo = StockAdjustmentItemResultData.wPurchaseRid.ToString();
                        SelectedStatus = StockAdjustmentItemResultData.wStatus.ToString();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(SelectedLotNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wLotNo)));
                return false;
            } else if (StockAdjustmentItemResultData.wUnitCostHKD < 0) {
                ShowMessage(DialogType.Caution, string.Format("{0} - {1}", Lang.msgNotAllowLessThanZero, Lang.wUnitCost));
                return false;
            }
            //else if (StockAdjustmentItemResultData.wQty < 0) {
            //    ShowMessage(DialogType.Caution, string.Format("{0} - {1}", Lang.msgNotAllowLessThanZero, Lang.wQuantity));
            //    return false;
            //}
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Item Lot Number Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Adjustment Item Lot Number Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                StockAdjustmentItemResultData.wPurchaseRid = Convert.ToInt64(SelectedLotNo);
                StockAdjustmentItemResultData.wStatus = Convert.ToChar(SelectedStatus);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockAdjustmentItemResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                StockAdjustmentItemResultData.wUpdBy = (long)base.UpdateUserRid;

                StockAdjustmentItemResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                SetStockAdjustmentItemRt _rt = new SetStockAdjustmentItemRt();
                GetStockAdjustmentItemResult[] _lst = new GetStockAdjustmentItemResult[1];
                _lst[0] = StockAdjustmentItemResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetStockAdjustmentItemRp _rp = _repository.SetStockAdjustmentItem(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Item Lot Number Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockAdjustmentItemResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        LotNoRid = StockAdjustmentItemResultData.RowID;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Adjustment Item Lot Number Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        private void LoadStatus() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadLotNo() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                /*
                GetPurchaseLstRp _rp = _repository.GetPurchaseLst(new GetPurchaseLstRt() {
                    pFromDt = null,
                    pToDt = null,
                    pWarehouseRid = 0,
                    pLotNo = "",
                    pVendorRid = 0,
                    pPurchaseStatus = "COMPLETE",
                    pStatus = ' ',
                    pPageNum = 1,
                    pPageSize = 999999
                });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetPurchaseLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedLotNo) ? "0" : SelectedLotNo)).ToList())
                        _lst.Add(new Option { Title = result.wLotNo.Substring(7), Key = result.RowID.ToString() });
                }*/

                GetStockInventoryLstRp _rp = _repository.GetStockInventoryLst(new GetStockInventoryLstRt() { pWarehouseRid = CurrentWarehouseRid, pItemRid = CurrentItemRid, pCategoryRid = 0, pAgentCodeIn = "", pLang = "zh-TW", pStatus = ' ', pLotNo = "", pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetStockInventoryLstResult result in _rp.wLst.Where(s => s.wQty > 0).ToList()) {
                        _lst.Add(new Option { Title = result.wLotNo + "/" + result.wBatchNo, Key = result.wPurchaseRid.ToString() });
                    }
                }

                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if (!_lst.Where(s => s.Key == StockAdjustmentItemResultData.wPurchaseRid.ToString()).Any()) {
                        GetPurchaseRp _PurchaseRp = _repository.GetPurchase(new GetPurchaseRt() { pRowID = StockAdjustmentItemResultData.wPurchaseRid, bIp = LoginInfo.wCurrentIp });
                        if (_PurchaseRp != null) {
                            GetPurchaseResult _rec = _PurchaseRp.wLst.FirstOrDefault();
                            _lst.Add(new Option { Title = _rec.wLotNo + "/" + _rec.wBatchNo, Key = _rec.RowID.ToString() });
                        }
                    }
                }
                LotNoLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


    }

}
