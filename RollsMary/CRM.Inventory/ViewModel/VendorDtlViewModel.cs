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
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Inventory.ViewModel {
    public class VendorDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VendorDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;
        #endregion

        #region PROPERTY
        private GetVendorResult __oldVendorResult = new GetVendorResult { wStatus = 'A' };
        private GetVendorResult __vendorResult;
        public GetVendorResult VendorResult {
            get { return __vendorResult ?? (__vendorResult = new GetVendorResult { wStatus = 'A' }); }
            set { Set(() => VendorResult, ref __vendorResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private string __selectedStatus;
        public string SelectedStatus {
            get { return __selectedStatus; }
            set { Set(() => SelectedStatus, ref __selectedStatus, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public VendorDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VENDORDTL;
            ModuleTitle = "VENDORDTL";
            TitleName = Lang.typeVENDORDTL_Core;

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

            this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                bool hasError = await this.LoadVendor(ParamIn.bRowID);
                if (hasError) {
                    base.PopupClose();
                    return;
                }

                Utils.CopyClassProperties(VendorResult, ref __oldVendorResult);
            }

            SelectedStatus = $"{VendorResult.wStatus}";

            IsActive = SelectedStatus == "A";

            if (!this.IsActive) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(VendorResult.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtChinsesName));
                return false;
            } else if (string.IsNullOrWhiteSpace(VendorResult.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtEnglishName));
                return false;
            } else if (string.IsNullOrWhiteSpace(VendorResult.wTel)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wTel));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.IsBusy = true;

                try {
                    var _rt = new SetVendorRt {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new GetVendorResult{
                            RowID = VendorResult.RowID,
                            wCName = VendorResult.wCName,
                            wEName = VendorResult.wEName,
                            wTel = VendorResult.wTel,
                            wAddress = VendorResult.wAddress,
                            wGracePeriod = VendorResult.wGracePeriod,
                            wStatus = SelectedStatus.IsNull(" ")[0],
                            wCrtDt = DateTime.Now,
                            wUpdDt = DateTime.Now,
                            RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString()
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetVendor(_rt));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Vendor", ParamIn.bActionType, _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Vendor", ParamIn.bActionType, e.Message));
                } finally {
                    IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareVendorDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region Load Data
        private void LoadDropDownData() {
            StatusLst = CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS", false, string.Empty, false);
        }

        private async Task<bool> LoadVendor(long pRowID) {
            var hasError = true;

            try {
                var _rt = new GetVendorRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetVendor(_rt));
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        VendorResult = _rp.wLst.FirstOrDefault();
                        hasError = false;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }

            return hasError;
        }
        #endregion

        #region PRIVATE FUNCTION
        private bool CompareVendorDtl() {
            if (VendorResult.wCName != __oldVendorResult.wCName)
                return true;
            else if (VendorResult.wEName != __oldVendorResult.wEName)
                return true;
            else if (VendorResult.wAddress != __oldVendorResult.wAddress)
                return true;
            else if (VendorResult.wGracePeriod != __oldVendorResult.wGracePeriod)
                return true;
            else if (VendorResult.wTel != __oldVendorResult.wTel)
                return true;
            else if (SelectedStatus != __oldVendorResult.wStatus.ToString())
                return true;

            return false;
        }
        #endregion
    }
}