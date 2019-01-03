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
    /// CRM > 庫存 > 採購記錄 > 採購產品記錄 > 採購產品編號記錄   
    /// </summary>
    public class PurchaseItemSerialDtlViewModel : ViewModelBase {
        #region CleanUp
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseItemSerialDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        #endregion private properties
        public PurchaseItemSerialDtlViewModel(IInventoryRepository pRepository) {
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

        private long _ItemSerialRid;
        public long ItemSerialRid {
            get { return this._ItemSerialRid; }
            set {
                Set(() => ItemSerialRid, ref _ItemSerialRid, value);

            }
        }

        private GetItemSerialResult __PurchaseItemSerialResultData;
        public GetItemSerialResult PurchaseItemSerialResultData {
            get { return __PurchaseItemSerialResultData; }
            set {
                Set(() => PurchaseItemSerialResultData, ref __PurchaseItemSerialResultData, value);
                RaisePropertyChanged("PurchaseItemSerialResultData");
            }
        }


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PURCHASEITEMSERIALDTL;
            ModuleTitle = "PURCHASEITEMSERIALDTL";
            TitleName = Lang.typePURCHASEITEMSERIALDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);


            PurchaseItemSerialResultData = new GetItemSerialResult {
                wLotNo = ParamIn.bRefNo,
                wSerialNo = "",
                wStatus = 'A'
            };

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadItemSerial(ParamIn.bRowID);
                    PurchaseItemSerialResultData.wLotNo = ParamIn.bRefNo;
                    ItemSerialRid = ParamIn.bRowID;
                } else {
                    PurchaseItemSerialResultData.wStatus = 'A';
                }
            } else {
                PurchaseItemSerialResultData.wItemRid = ((GetPurchaseDtlResult)ParamIn.bData).wItemRid;
                PurchaseItemSerialResultData.wPurchaseRid = ((GetPurchaseDtlResult)ParamIn.bData).wPurchaseRid;
                PurchaseItemSerialResultData.wStatus = 'A';
                SelectedStatus = "A";
            }
            LoadStatus();
            base.Preload();
        }

        private void LoadItemSerial(long pRowID) {
            try {
                GetItemSerialRt _rt = new GetItemSerialRt() {
                    pRowID = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetItemSerialRp _u = _repository.GetItemSerial(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetItemSerialResult[] _lst = _u.wLst;
                        PurchaseItemSerialResultData = _lst.FirstOrDefault();
                        ItemSerialRid = _lst.FirstOrDefault().RowID;
                        SelectedStatus = PurchaseItemSerialResultData.wStatus.ToString();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(PurchaseItemSerialResultData.wSerialNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSerialNo)));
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                PurchaseItemSerialResultData.RowID = ItemSerialRid;
                if (ParamIn.bActionType == ActionType.INSERT) {
                    PurchaseItemSerialResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                PurchaseItemSerialResultData.wUpdBy = (long)base.UpdateUserRid;
                PurchaseItemSerialResultData.wStatus = Convert.ToChar(SelectedStatus);

                PurchaseItemSerialResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                SetItemSerialRt _rt = new SetItemSerialRt();
                GetItemSerialResult[] _lst = new GetItemSerialResult[1];
                _lst[0] = PurchaseItemSerialResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetItemSerialRp _rp = _repository.SetItemSerial(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PurchaseItemSerialResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        ItemSerialRid = PurchaseItemSerialResultData.RowID;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial Details", ParamIn.bActionType.ToString(), ex.Message));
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

       
    }

}
