using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;

namespace CRM.Inventory.ViewModel {
    public class ItemDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IInventoryRepository __repository;
        #endregion

        #region PROPERTY
        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private GetItemResult __oldItemResult = new GetItemResult { wStatus = 'A' };
        private GetItemResult __itemResult;
        public GetItemResult ItemResult {
            get {
                return __itemResult ?? (__itemResult = new GetItemResult {
                    wCName = string.Empty,
                    wEName = string.Empty,
                    wCurrCode = string.Empty,
                    wPrice = 0,
                    wBarcode = string.Empty,
                    wIsSerialItem = 'N',
                    wStatus = 'A'
                });
            }
            set { Set(() => ItemResult, ref __itemResult, value); }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedCategory;
        public Option SelectedCategory {
            get { return __selectedCategory; }
            set { Set(() => SelectedCategory, ref __selectedCategory, value); }
        }

        private string __categoryName;
        public string CategoryName {
            get { return __categoryName; }
            set { Set(() => CategoryName, ref __categoryName, value); }
        }

        private string __selectedCurrency = "HKD";
        public string SelectedCurrency {
            get { return __selectedCurrency; }
            set { Set(() => SelectedCurrency, ref __selectedCurrency, value); }
        }

        private string __selectedStatus = "A";
        public string SelectedStatus {
            get { return __selectedStatus; }
            set { Set(() => SelectedStatus, ref __selectedStatus, value); }
        }

        private bool __isSerialItemEnable = true;
        public bool IsSerialItemEnable {
            get { return __isSerialItemEnable; }
            set { Set(() => IsSerialItemEnable, ref __isSerialItemEnable, value); }
        }

        private bool __isSerialItem;
        public bool IsSerialItem {
            get { return __isSerialItem; }
            set {
                Set(() => IsSerialItem, ref __isSerialItem, value);
                IsVisEditMode = ParamIn.bActionType == ActionType.UPDATE && value ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        private Visibility __isVisEditMode = Visibility.Collapsed;
        public Visibility IsVisEditMode {
            get { return __isVisEditMode; }
            set { Set(() => IsVisEditMode, ref __isVisEditMode, value); }
        }

        private ObservableCollection<GetItemSerialLstByItemResult> __itemSerialLst;
        public ObservableCollection<GetItemSerialLstByItemResult> ItemSerialLst {
            get { return __itemSerialLst; }
            set { Set(() => ItemSerialLst, ref __itemSerialLst, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public ItemDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ITEMDTL;
            ModuleTitle = "ITEMDTL";
            TitleName = Lang.typeITEMDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                bool hasError = await this.LoadData(ParamIn.bRowID);
                if (hasError) {
                    base.PopupClose();
                    return;
                }

                Utils.CopyClassProperties(ItemResult, ref __oldItemResult);
            }

            SelectedCategory = CategoryLst?.FirstOrDefault(item => item.KeyID == ItemResult.wCategoryRid);

            if (!this.IsActive) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //類別
            if (SelectedCategory == null && !string.IsNullOrWhiteSpace(CategoryName)) {
                SelectedCategory = CategoryLst.FirstOrDefault(item => item.IsEnabled && item.Title == CategoryName);
            }

            if (string.IsNullOrEmpty(ItemResult.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtChinsesName));
                return false;
            } else if (string.IsNullOrEmpty(ItemResult.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtEnglishName));
                return false;
            } else if (string.IsNullOrWhiteSpace(SelectedCategory?.Key)) {
                ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.txtCategory));
                return false;
            } else if (string.IsNullOrEmpty(SelectedCurrency)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrCode));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.IsBusy = true;

                try {
                    if (await SaveResult()) {
                        if (ParamIn.bActionType == ActionType.INSERT) {
                            ParamIn.bActionType = ActionType.UPDATE;

                            var _rp = await Task.Run(() => this.LoadItem(ItemResult.RowID));
                            this.LoadItemCallback(_rp);
                        } else {
                            Run_CloseCommand();
                            base.Run_SaveCommand();
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item", ParamIn.bActionType, e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareItemDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            try {
                var _rp = await Task.Run(() => this.LoadItemSerial(ItemResult.RowID, UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadItemSerialCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetItemSerialLstByItemResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region PROPERTY CHANGE EVENT
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    await this.LoadItemSerial(ItemResult.RowID);
                    break;
            }
        }
        #endregion

        #region Load Data
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _categoryLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _categoryLst = this.LoadCategoryLst(),
                        () => _currencyLst = this.LoadCurrencyLst(),
                        () => _statusLst = CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS", false, string.Empty, false));
                });

                this.CategoryLst = _categoryLst;
                this.CurrencyLst = _currencyLst;
                this.StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }
        }

        private ObservableCollection<Option> LoadCategoryLst() {
            var _rt = new GetItemCategoryLstRt {
                pName = string.Empty,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetItemCategoryLst(_rt);

            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString(), KeyID = item.RowID, IsEnabled = item.wStatus == 'A' }));

            return _lst;
        }

        private ObservableCollection<Option> LoadCurrencyLst() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.CurrencyList?.Select(item => new Option { Title = item.wCurrCode, Key = item.wCurrCode }));

            return _lst;
        }

        private async Task<bool> LoadData(long pRowID) {
            var hasError = false;

            if (pRowID > 0) {
                try {
                    var _rp = await Task.Run(() => this.LoadItem(pRowID));
                    hasError = this.LoadItemCallback(_rp);

                    if (!hasError) {
                        hasError = await this.LoadItemSerial(pRowID);
                    }
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeITEMDTL_Core, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtIsVoid + "ID-", pRowID));
            }


            return hasError;
        }

        private GetItemRp LoadItem(long pRowID) {
            var _rt = new GetItemRt() {
                pRowID = pRowID,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetItem(_rt);
        }

        private bool LoadItemCallback(GetItemRp _rp) {
            bool hasError = true;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    ItemResult = _rp.wLst[0];

                    SelectedCurrency = ItemResult.wCurrCode;
                    SelectedStatus = $"{ItemResult.wStatus}";
                    IsSerialItem = ItemResult.wIsSerialItem == 'Y';
                    IsSerialItemEnable = ItemResult.wIsSerialItem != 'Y';
                    IsActive = SelectedStatus == "A";

                    hasError = false;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp?.msg);
            }

            return hasError;
        }

        private async Task<bool> LoadItemSerial(long pItemRid) {
            bool hasError = true;

            try {
                var _rp = await Task.Run(() => this.LoadItemSerial(pItemRid, UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadItemSerialCallback(_rp);
                if (list?.Length > 0) {
                    ItemSerialLst = new ObservableCollection<GetItemSerialLstByItemResult>(list);

                    UcPagerVM.RecordCount = ItemSerialLst.First().wRecordCount ?? 0;
                } else {
                    ItemSerialLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }

                hasError = false;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + e.Message);
            }

            return hasError;
        }

        private GetItemSerialLstByItemRp LoadItemSerial(long pItemRid, int pPageNum, int pPageSize) {
            var _rt = new GetItemSerialLstByItemRt() {
                pItemRid = pItemRid,
                pPurchaseRid = 0,
                pStatus = 'A',
                pPageNum = pPageNum,
                pPageSize = pPageSize,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetItemSerialLstByItem(_rt);
        }

        private GetItemSerialLstByItemResult[] LoadItemSerialCallback(GetItemSerialLstByItemRp _rp) {
            var _lst = default(GetItemSerialLstByItemResult[]);

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    IsSerialItemEnable = false;
                } else {
                    IsSerialItemEnable = true;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp?.msg);
            };

            return _lst;
        }
        #endregion

        #region PRIVATE FUNCTION
        private async Task<bool> SaveResult() {
            try {
                ItemResult.wCategoryRid = SelectedCategory.Key.TryParse<long>();
                ItemResult.wCurrCode = SelectedCurrency;
                ItemResult.wIsSerialItem = IsSerialItem ? 'Y' : 'N';
                ItemResult.wStatus = SelectedStatus.IsNull(" ")[0];
                ItemResult.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                var _rt = new SetItemRt {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] { ItemResult };

                var _rp = await Task.Run(() => __repository.SetItem(_rt));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item", ParamIn.bActionType, _rp.msg));
                    return false;
                } else {
                    ItemResult.RowID = _rp.wLst?.FirstOrDefault().RowID ?? 0;

                    Utils.CopyClassProperties(ItemResult, ref __oldItemResult);

                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item", ParamIn.bActionType, e.Message));
                return false;
            }

            return true;
        }

        private bool CompareItemDtl() {
            if (ItemResult.wCName != __oldItemResult.wCName)
                return true;
            else if (ItemResult.wEName != __oldItemResult.wEName)
                return true;
            else if (ItemResult.wPrice != __oldItemResult.wPrice)
                return true;
            else if (ItemResult.wBarcode != __oldItemResult.wBarcode)
                return true;
            else if (SelectedStatus != __oldItemResult.wStatus.ToString())
                return true;
            else if (SelectedCategory?.Key != __oldItemResult.wCategoryRid.ToString())
                return true;
            else if (SelectedCurrency != __oldItemResult.wCurrCode)
                return true;
            else if ((IsSerialItem ? 'Y' : 'N') != __oldItemResult.wIsSerialItem)
                return true;

            return false;
        }
        #endregion
    }
}
