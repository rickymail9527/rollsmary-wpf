using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;

namespace CRM.Inventory.ViewModel {
    public class PurchaseItemSerialDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseItemSerialDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;
        #endregion

        #region PROPERTY
        private GetItemSerialResult __purchaseItemSerialResult;
        public GetItemSerialResult PurchaseItemSerialResult {
            get { return __purchaseItemSerialResult ?? (__purchaseItemSerialResult = new GetItemSerialResult { wStatus = 'A' }); }
            set { Set(() => PurchaseItemSerialResult, ref __purchaseItemSerialResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private string __selectedStatus = "A";
        public string SelectedStatus {
            get { return __selectedStatus; }
            set { Set(() => SelectedStatus, ref __selectedStatus, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public PurchaseItemSerialDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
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

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            this.LoadDropdownData();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                await LoadItemSerial(ParamIn.bRowID);

                PurchaseItemSerialResult.wLotNo = ParamIn.bRefNo;
                SelectedStatus = PurchaseItemSerialResult.wStatus.ToString();
            } else {
                var _purchaseDtlResult = ParamIn.bData as GetPurchaseDtlResult;

                PurchaseItemSerialResult.wLotNo = ParamIn.bRefNo;
                PurchaseItemSerialResult.wItemRid = _purchaseDtlResult.wItemRid;
                PurchaseItemSerialResult.wPurchaseRid = _purchaseDtlResult.wPurchaseRid;
            }

            this.IsBusy = false;
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(PurchaseItemSerialResult.wSerialNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wSerialNo));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    PurchaseItemSerialResult.wCrtBy = ParamIn.bActionType == ActionType.INSERT ? pUpdBy : PurchaseItemSerialResult.wCrtBy;
                    PurchaseItemSerialResult.wUpdBy = pUpdBy;
                    PurchaseItemSerialResult.wStatus = SelectedStatus.IsNull(" ")[0];
                    PurchaseItemSerialResult.RecordState = $"{Utils.ParseActionType(ParamIn.bActionType)}";

                    var _rt = new SetItemSerialRt {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] { PurchaseItemSerialResult };

                    var _rp = await Task.Run(() => __repository.SetItemSerial(_rt));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        base.Run_CloseCommand();
                        base.Run_SaveCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial", ParamIn.bActionType, _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial", ParamIn.bActionType, e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        private void LoadDropdownData() {
            StatusLst = CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS", false, string.Empty, false);
        }

        private async Task LoadItemSerial(long pRowID) {
            try {
                var _rt = new GetItemSerialRt() {
                    pRowID = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetItemSerial(_rt));

                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        PurchaseItemSerialResult = _rp.wLst[0];
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + e.Message);
            }
        }
        #endregion
    }
}
