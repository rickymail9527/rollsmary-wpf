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
    /// CRM > 庫存 > 貨品銷售記錄 > 貨品銷售貨品記錄 > 貨品銷售批次記錄
    /// </summary>
    public class StockSalesLotNoDtlViewModel : ViewModelBase {
        #region CleanUp
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockSalesLotNoDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion


        #region private properties
        private IInventoryRepository _repository;
        #endregion private properties
        public StockSalesLotNoDtlViewModel(IInventoryRepository pRepository) {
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

        private GetStockSalesItemResult __StockSalesItemResultData;
        public GetStockSalesItemResult StockSalesItemResultData {
            get { return __StockSalesItemResultData; }
            set {
                Set(() => StockSalesItemResultData, ref __StockSalesItemResultData, value);
                RaisePropertyChanged("StockSalesItemResultData");
            }
        }


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKSALESLOTNODTL;
            ModuleTitle = "STOCKSALESLOTNODTL";
            TitleName = Lang.typeSTOCKSALESLOTNODTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LotNoRid = ParamIn.bRowID;
                } else {
                    StockSalesItemResultData.wStatus = 'A';
                }
            } else {
                StockSalesItemResultData = new GetStockSalesItemResult {
                    wStockSalesDtlRid = ParamIn.bRowID,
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
                GetStockSalesItemRt _rt = new GetStockSalesItemRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetStockSalesItemRp _u = _repository.GetStockSalesItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockSalesItemResult[] _lst = _u.wLst;
                        StockSalesItemResultData = _lst.FirstOrDefault();
                        LotNoRid = _lst.FirstOrDefault().RowID;
                        SelectedLotNo = StockSalesItemResultData.wPurchaseRid.ToString();
                        SelectedStatus = StockSalesItemResultData.wStatus.ToString();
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
            } else if (StockSalesItemResultData.wUnitCostHKD < 0) {
                ShowMessage(DialogType.Caution, string.Format("{0} - {1}", Lang.msgNotAllowLessThanZero, Lang.wUnitCost));
                return false;
            } else if (StockSalesItemResultData.wQty < 0) {
                ShowMessage(DialogType.Caution, string.Format("{0} - {1}", Lang.msgNotAllowLessThanZero, Lang.wQuantity));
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Item Lot Number Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Sales Item Lot Number Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                StockSalesItemResultData.wPurchaseRid = Convert.ToInt64(SelectedLotNo);
                StockSalesItemResultData.wStatus = Convert.ToChar(SelectedStatus);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockSalesItemResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                StockSalesItemResultData.wUpdBy = (long)base.UpdateUserRid;
                StockSalesItemResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                SetStockSalesItemRt _rt = new SetStockSalesItemRt();
                GetStockSalesItemResult[] _lst = new GetStockSalesItemResult[1];
                _lst[0] = StockSalesItemResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetStockSalesItemRp _rp = _repository.SetStockSalesItem(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Item Lot Number Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockSalesItemResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        LotNoRid = StockSalesItemResultData.RowID;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Item Lot Number Details", ParamIn.bActionType.ToString(), ex.Message));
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
                GetPurchaseLstRp _rp = _repository.GetPurchaseLst(new GetPurchaseLstRt() {
                    pFromDt = null,
                    pToDt = null,
                    pWarehouseRid = 0,
                    pLotNo = "",
                    pVendorRid = 0,
                    pPurchaseStatus = "",
                    pDepartmentCode = "",
                    pWarehouseRidXML = null,
                    pStatus = ' ',
                    pPageNum = 1,
                    pPageSize = 999999,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetPurchaseLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedLotNo) ? "0" : SelectedLotNo)).ToList())
                        _lst.Add(new Option { Title = result.wLotNo, Key = result.RowID.ToString() });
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
