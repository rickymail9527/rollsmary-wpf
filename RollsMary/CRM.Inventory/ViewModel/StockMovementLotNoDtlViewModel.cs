using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 貨品轉倉記錄 > 貨品轉倉產品記錄 > 轉倉產品批次記錄
    /// </summary>
    public class StockMovementLotNoDtlViewModel : ViewModelBase {
        #region CleanUp
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockMovementLotNoDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private long CurrentItemRid = 0;
        private string CurrentSalesType = "";
        #endregion private properties
        public StockMovementLotNoDtlViewModel(IInventoryRepository pRepository) {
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

        private List<GetStockInventoryLstResult> __StockInventoryLst;
        public List<GetStockInventoryLstResult> StockInventoryLst {
            get { return this.__StockInventoryLst; }
            set {
                Set(() => StockInventoryLst, ref __StockInventoryLst, value);
                RaisePropertyChanged("StockInventoryLst");
            }
        }

        private GetStockMovementItemResult __StockMovementItemResultData;
        public GetStockMovementItemResult StockMovementItemResultData {
            get { return __StockMovementItemResultData; }
            set {
                Set(() => StockMovementItemResultData, ref __StockMovementItemResultData, value);
                RaisePropertyChanged("StockMovementItemResultData");
            }
        }

        private Visibility _IsVisLotNo;
        public Visibility IsVisLotNo {
            get { return _IsVisLotNo; }
            set {
                Set(() => IsVisLotNo, ref _IsVisLotNo, value);
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKMOVEMENTLOTNODTL;
            ModuleTitle = "STOCKMOVEMENTLOTNODTL";
            TitleName = Lang.typeSTOCKMOVEMENTLOTNODTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            StockInventoryLst = new List<GetStockInventoryLstResult>();

            if (ParamIn.bData != null) {
                if (ParamIn.bData is List<GetStockInventoryLstResult>) {
                    StockInventoryLst = (List<GetStockInventoryLstResult>)ParamIn.bData;
                }
            }

            if (ParamIn.bRefNo != null) {
                CurrentItemRid = Func.ConvertStringToInt64(ParamIn.bRefNo);
            }

            if (ParamIn.bType != null) {
                CurrentSalesType = ParamIn.bType;

                if (CurrentSalesType == "PICKUP") {
                    IsVisLotNo = Visibility.Visible;
                } else {
                    IsVisLotNo = Visibility.Collapsed;
                }
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LotNoRid = ParamIn.bRowID;
                } else {
                    StockMovementItemResultData.wStatus = 'A';
                }
            } else {
                StockMovementItemResultData = new GetStockMovementItemResult {
                    wStockMovementDtlRid = ParamIn.bRowID,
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
                GetStockMovementItemRt _rt = new GetStockMovementItemRt() {
                    pRowId = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetStockMovementItemRp _u = _repository.GetStockMovementItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockMovementItemResult[] _lst = _u.wLst;
                        StockMovementItemResultData = _lst.FirstOrDefault();
                        LotNoRid = _lst.FirstOrDefault().RowID;
                        SelectedLotNo = StockMovementItemResultData.wPurchaseRid.ToString();
                        SelectedStatus = StockMovementItemResultData.wStatus.ToString();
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
            if (string.IsNullOrEmpty(SelectedLotNo) && CurrentSalesType == "PICKUP") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wLotNo)));
                return false;
            } else if (StockMovementItemResultData.wUnitCostHKD < 0 && CurrentSalesType == "PICKUP") {
                ShowMessage(DialogType.Caution, string.Format("{0} - {1}", Lang.msgNotAllowLessThanZero, Lang.wUnitCost));
                return false;
            } else if (StockMovementItemResultData.wQty < 0) {
                ShowMessage(DialogType.Caution, string.Format("{0} - {1}", Lang.msgNotAllowLessThanZero, Lang.wQuantity));
                return false;
            }

            int _tmpQty = StockInventoryLst.Where(q => (q.wPurchaseRid == Func.ConvertStringToInt64(SelectedLotNo) || SelectedLotNo == "") && q.wItemRid == CurrentItemRid).Sum(x => (x.wQty - x.wOnHoldQty));
            if (StockMovementItemResultData.wQty > _tmpQty) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.txtNotEnoughInStock, " - ", Lang.wOutWarehouse));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Item Lot Number Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Movement Item Lot Number Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                if (CurrentSalesType == "PICKUP") {
                    // Get unit cost in Purchase
                    GetPurchaseDtlLstByItemRp _PurchaseDtlLstByItemRp = _repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                        pWarehouseRid = StockInventoryLst.Select(s => s.wWarehouseRid).FirstOrDefault(),
                        pPurchaseRid = Func.ConvertStringToInt64(SelectedLotNo),
                        pItemRid = CurrentItemRid,
                        pLang = "zh-TW",
                        pPageNum = 1,
                        pPageSize = int.MaxValue,
                        bIp = LoginInfo.wCurrentIp
                    });
                    if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                        StockMovementItemResultData.wUnitCostHKD = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                    }
                    //-------------------------------------------------

                    StockMovementItemResultData.wPurchaseRid = Convert.ToInt64(SelectedLotNo);
                    StockMovementItemResultData.wStatus = Convert.ToChar(SelectedStatus);
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        StockMovementItemResultData.wCrtBy = (long)base.UpdateUserRid;
                    }
                    StockMovementItemResultData.wUpdBy = (long)base.UpdateUserRid;
                    StockMovementItemResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                    SetStockMovementItemRt _rt = new SetStockMovementItemRt();
                    GetStockMovementItemResult[] _lst = new GetStockMovementItemResult[1];
                    _lst[0] = StockMovementItemResultData;
                    _rt.pLst = _lst;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bIp = LoginInfo.wCurrentIp;
                    _rt.bFromIPadUserId = CurrentSalesType;
                    _rt.bTraceID = CurrentItemRid.ToString();
                    _rt.bToken = StockInventoryLst.Select(s => s.wWarehouseRid).FirstOrDefault().ToString();

                    SetStockMovementItemRp _rp = _repository.SetStockMovementItem(_rt);
                    if (!_rp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Item Lot Number Details", ParamIn.bActionType.ToString(), _rp.msg));
                        return false;
                    } else {
                        if (_rp != null && _rp.wLst.Count() > 0) {
                            StockMovementItemResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                            LotNoRid = StockMovementItemResultData.RowID;
                        }
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                } else {
                    List<GetStockMovementItemResult> _newlst = new List<GetStockMovementItemResult>();
                    GetStockMovementItemResult _newRec = new GetStockMovementItemResult();
                    GetStockSalesItemLstByItemRp _StockSalesItemLstByItemRp = _repository.GetStockSalesItemLstByItem(new GetStockSalesItemLstByItemRt() {
                        pWarehouseRid = StockInventoryLst.Select(s => s.wWarehouseRid).FirstOrDefault(),
                        pItemRid = CurrentItemRid,
                        pAgentCodeIn = "",
                        pQty = StockMovementItemResultData.wQty
                    });

                    foreach (GetStockSalesItemLstByItemResult _rc in _StockSalesItemLstByItemRp.wLst.ToList()) {
                        decimal _unitCost = 0;
                        GetPurchaseDtlLstByItemRp _PurchaseDtlLstByItemRp = _repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                            pWarehouseRid = StockInventoryLst.Select(s => s.wWarehouseRid).FirstOrDefault(),
                            pPurchaseRid = _rc.wPurchaseRid,
                            pItemRid = CurrentItemRid,
                            pLang = "zh-TW",
                            pPageNum = 1,
                            pPageSize = int.MaxValue,
                            bIp = LoginInfo.wCurrentIp
                        });
                        if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                            _unitCost = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                        }

                        _newRec = new GetStockMovementItemResult();
                        _newRec.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                        _newRec.wStockMovementDtlRid = ParamIn.bRowID;
                        _newRec.wPurchaseRid = _rc.wPurchaseRid;
                        _newRec.wUnitCostHKD = _unitCost;
                        _newRec.wStatus = _rc.wStatus;
                        _newRec.wUpdBy = (long)base.UpdateUserRid;
                        _newRec.wQty = _rc.wQty;
                        _newlst.Add(_newRec);
                    }

                    SetStockMovementItemRt _rt = new SetStockMovementItemRt();
                    _rt.pLst = _newlst.ToArray();
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bIp = LoginInfo.wCurrentIp;
                    _rt.bFromIPadUserId = CurrentSalesType;
                    _rt.bTraceID = CurrentItemRid.ToString();
                    _rt.bToken = StockInventoryLst.Select(s => s.wWarehouseRid).FirstOrDefault().ToString();

                    SetStockMovementItemRp _rp = _repository.SetStockMovementItem(_rt);
                    if (!_rp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Item Lot Number Details", ParamIn.bActionType.ToString(), _rp.msg));
                        return false;
                    } else {
                        if (_rp != null && _rp.wLst.Count() > 0) {
                            StockMovementItemResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                            LotNoRid = StockMovementItemResultData.RowID;
                        }
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Movement Item Lot Number Details", ParamIn.bActionType.ToString(), ex.Message));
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
                /*ObservableCollection<Option> _lst = new ObservableCollection<Option>();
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
                }
                */
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                foreach (GetStockInventoryLstResult result in StockInventoryLst.Where(q => q.wItemRid == CurrentItemRid && q.wQty > 0 && q.wAgentCodeIn != "").ToList()) {
                    _lst.Add(new Option { Title = result.wLotNo + "/" + result.wBatchNo, Key = result.wPurchaseRid.ToString() });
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
