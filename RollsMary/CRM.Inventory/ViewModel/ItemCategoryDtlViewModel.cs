using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;

namespace CRM.Inventory.ViewModel {
    public class ItemCategoryDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ItemCategoryDtlViewModel>(TypeKey);
            /***************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;
        #endregion

        #region PROPERTY
        private GetItemCategoryResult __oldItemCategoryResult = new GetItemCategoryResult { };
        private GetItemCategoryResult __itemCategoryResult;
        public GetItemCategoryResult ItemCategoryResult {
            get {
                return __itemCategoryResult ?? (__itemCategoryResult = new GetItemCategoryResult {
                    wCName = string.Empty,
                    wEName = string.Empty,
                    wStatus = 'A'
                });
            }
            set { Set(() => ItemCategoryResult, ref __itemCategoryResult, value); }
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

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public ItemCategoryDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ITEMCATEGORYDTL;
            ModuleTitle = "ITEMCATEGORYDTL";
            TitleName = Lang.typeITEMCATEGORYDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                await this.LoadItemCategory(ParamIn.bRowID);

                SelectedStatus = $"{ItemCategoryResult.wStatus}";
                IsActive = ItemCategoryResult.wStatus == 'A';

                RollsMary.Share.Utils.CopyClassProperties(ItemCategoryResult, ref __oldItemCategoryResult);
            }

            if (!this.IsActive) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(ItemCategoryResult.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtChinsesName));
                return false;
            } else if (string.IsNullOrWhiteSpace(ItemCategoryResult.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtEnglishName));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.IsBusy = true;

                try {
                    var _rt = new SetItemCategoryRt {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new GetItemCategoryResult{
                            RowID = ItemCategoryResult.RowID,
                            wCName = ItemCategoryResult.wCName,
                            wEName = ItemCategoryResult.wEName,
                            wStatus = SelectedStatus.IsNull("A")[0],
                            RecordState = $"{ParamIn.bActionType.ToString()[0]}"
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetItemCategory(_rt));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Category", ParamIn.bActionType, _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Category", ParamIn.bActionType, e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareItemCategoryDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private void LoadDropDownData() {
            StatusLst = CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS", false, string.Empty, false);
        }

        private async Task LoadItemCategory(long pRowID) {
            try {
                var _rt = new GetItemCategoryRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetItemCategory(_rt));
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        ItemCategoryResult = _rp.wLst[0];
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + e.Message);
            }
        }

        private bool CompareItemCategoryDtl() {
            if (ItemCategoryResult.wCName != __oldItemCategoryResult.wCName)
                return true;
            else if (ItemCategoryResult.wEName != __oldItemCategoryResult.wEName)
                return true;
            else if (SelectedStatus != __oldItemCategoryResult.wStatus.ToString())
                return true;

            return false;
        }
        #endregion
    }
}
