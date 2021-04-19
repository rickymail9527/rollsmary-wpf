using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 貨品記錄 
    /// </summary>
    public class ItemDtlViewModel : ViewModelBase {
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

        #region private properties
        private IInventoryRepository __repository;
        private GetItemResult __oldItemResult;
        #endregion private properties

        public ItemDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __ucPagerVM.PageNum = 1;
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private Visibility __isVisEditMode;
        public Visibility IsVisEditMode {
            get { return __isVisEditMode; }
            set { Set(() => IsVisEditMode, ref __isVisEditMode, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }

        #region Command
        private ICommand __newDtlCmd;
        public ICommand NewDtlCmd {
            get {
                if (__newDtlCmd == null) {
                    __newDtlCmd = new RelayCommand(() => NewItemDtl());
                }
                return __newDtlCmd;
            }
        }

        private async void NewItemDtl() {
            ModelBase _param = new ModelBase() { bData = new ItemSerialDtlView(), bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ITEMDTL };
            _param.bPageActionType = "PurchaseItemSerialDetail";
            _param.bData = ItemSerialLstByItem;
            _param.bRowID = ItemRid;
            CreatePopup(typeof(ItemSerialDtlView), "", _param, true, ActionType.INSERT);

            this.IsBusy = true;
            await this.LoadData(ItemRid);
            this.IsBusy = false;
        }


        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }
        private async void EditData(object pRecord) {
            GetItemSerialLstByItemResult result = pRecord as GetItemSerialLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ITEMDTL };
            CreatePopup(typeof(ItemSerialDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData(ItemRid);
            this.IsBusy = false;
        }
        #endregion

        #region DelCommand
        private ICommand __delGrid;
        public ICommand DelGrid {
            get {
                if (__delGrid == null) {
                    __delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return __delGrid;
            }
        }
        private async void DelData(object pRecord) {
            this.IsBusy = true;

            bool hasError = await DelItemSerial(pRecord);
            if (!hasError) {
                var _rp = await Task.Factory.StartNew(() => this.LoadLstData(ItemRid, __ucPagerVM.PageNum, __ucPagerVM.PageSize));
                var list = this.LoadLstDataCallback(_rp);
            }

            this.IsBusy = false;
        }
        #endregion

        #region ListViewExportAllCommand
        public async override void Real_Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => this.LoadLstData(ItemRid, __ucPagerVM.PageNum, __ucPagerVM.PageSize));
            var list = this.LoadLstDataCallback(_rp);
            if (list?.Length > 0) {
                ExportToExcel.ExportFromListView<GetItemSerialLstByItemResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion

        private string __selectedCategoryId;
        public string SelectedCategoryId {
            get { return this.__selectedCategoryId; }
            set { Set(() => SelectedCategoryId, ref __selectedCategoryId, value); }
        }


        private string __selectedCurrency;
        public string SelectedCurrency {
            get { return this.__selectedCurrency; }
            set { Set(() => SelectedCurrency, ref __selectedCurrency, value); }
        }

        private string __selectedStatus;
        public string SelectedStatus {
            get { return this.__selectedStatus; }
            set { Set(() => SelectedStatus, ref __selectedStatus, value); }
        }

        private bool __isSerialItem;
        public bool IsSerialItem {
            get { return this.__isSerialItem; }
            set {
                Set(() => IsSerialItem, ref __isSerialItem, value);
                if (ParamIn.bActionType == ActionType.UPDATE && __isSerialItem) {
                    IsVisEditMode = Visibility.Visible;
                } else {
                    IsVisEditMode = Visibility.Collapsed;
                }
            }
        }

        private bool __isEnableSerialItem;
        public bool IsEnableSerialItem {
            get { return this.__isEnableSerialItem; }
            set { Set(() => IsEnableSerialItem, ref __isEnableSerialItem, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private long _itemRid;
        public long ItemRid {
            get { return this._itemRid; }
            set { Set(() => ItemRid, ref _itemRid, value); }
        }

        private GetItemResult __itemResult;
        public GetItemResult ItemResult {
            get { return __itemResult; }
            set { Set(() => ItemResult, ref __itemResult, value); }
        }

        private ObservableCollection<GetItemSerialLstByItemResult> __itemSerialLstByItem;
        public ObservableCollection<GetItemSerialLstByItemResult> ItemSerialLstByItem {
            get { return __itemSerialLstByItem; }
            set { Set(() => ItemSerialLstByItem, ref __itemSerialLstByItem, value); }
        }

        private GetItemSerialResult __itemSerialResult;
        public GetItemSerialResult ItemSerialResult {
            get { return __itemSerialResult; }
            set { Set(() => ItemSerialResult, ref __itemSerialResult, value); }
        }

        private Option __selectedCategory;
        public Option SelectedCategory {
            get { return this.__selectedCategory; }
            set {
                Set(() => SelectedCategory, ref __selectedCategory, value);
                SelectedCategoryId = value != null ? value.Key : "";
            }
        }

        private string __itemCategoryName;
        public string ItemCategoryName {
            get { return __itemCategoryName; }
            set { Set(() => ItemCategoryName, ref __itemCategoryName, value); }
        }

        private Provider.ItemCategorySuggestionProvider __itemCategoryProvider;
        public Provider.ItemCategorySuggestionProvider ItemCategoryProvider {
            get { return __itemCategoryProvider ?? (__itemCategoryProvider = new Provider.ItemCategorySuggestionProvider()); }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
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

            SelectedCategoryId = "";
            SelectedCurrency = "HKD";
            IsVisEditMode = Visibility.Collapsed;
            ItemResult = new GetItemResult {
                wCName = "",
                wEName = "",
                wCurrCode = "",
                wPrice = 0,
                wBarcode = "",
                wIsSerialItem = 'N',
                wStatus = 'A'
            };
            __oldItemResult = new GetItemResult();

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    bool hasError = await LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }
                    ItemRid = ParamIn.bRowID;
                    GetItemResult temp = new GetItemResult();
                    Utils.CopyClassProperties(ItemResult, ref temp);
                    __oldItemResult = temp;
                } else {
                    ItemResult.wStatus = 'A';
                    __oldItemResult.wStatus = 'A';
                }
            } else {
                ItemResult.wStatus = 'A';
                __oldItemResult.wStatus = 'A';
                SelectedStatus = "A";
                IsSerialItem = false;
                IsEnableSerialItem = true;
            }

            CategoryLst = await Task.Factory.StartNew(() => this.LoadCategory());

            if (CategoryLst != null && CategoryLst.Count > 0 && !string.IsNullOrEmpty(SelectedCategoryId)) {
                SelectedCategory = CategoryLst.FirstOrDefault(obj => obj.Key == SelectedCategoryId);
            }
            base.Preload();
            this.IsBusy = false;
        }

        private async Task LoadDropDownData() {
            try {

                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _currencyLst = this.LoadCurrency(),
                        () => _statusLst = this.LoadStatus(),
                        () => this.ItemCategoryProvider.LoadData());
                });

                this.CurrencyLst = _currencyLst;
                this.StatusLst = _statusLst;

            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }
        }

        private async Task<bool> LoadData(long pRowID) {
            bool hasError = false;
            if (pRowID > 0) {
                try {
                    GetItemRp _itemRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _itemRp = this.LoadItem1(pRowID));
                    });

                    hasError = this.LoadItemCallback(_itemRp);

                    if (!hasError) {
                        hasError = await this.LoadLstData(pRowID);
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

        private GetItemRp LoadItem1(long pRowID) {
            GetItemRt _rt = new GetItemRt() {
                pRowID = pRowID,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetItem(_rt);
        }

        private bool LoadItemCallback(GetItemRp _rp) {
            bool hasError = true;
            try {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        ItemResult = _rp.wLst.FirstOrDefault();
                        ItemRid = _rp.wLst.FirstOrDefault().RowID;
                        SelectedCategoryId = ItemResult.wCategoryRid.ToString();
                        SelectedCurrency = ItemResult.wCurrCode;
                        SelectedStatus = ItemResult.wStatus.ToString();
                        IsSerialItem = ItemResult.wIsSerialItem == 'Y' ? true : false;
                        if (SelectedStatus == "T") {
                            IsActive = false;
                        }
                        if (IsSerialItem) {
                            IsVisEditMode = Visibility.Visible;
                        } else {
                            IsEnableSerialItem = true;
                        }
                        hasError = false;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp?.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return hasError;
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            //類別
            if (SelectedCategory == null) {
                if (!string.IsNullOrWhiteSpace(ItemCategoryName) && CategoryLst != null && CategoryLst.Count > 0) {
                    if (CategoryLst.Count(obj => obj.Title == ItemCategoryName) == 0) {
                        ItemCategoryName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtCategory)));
                        return false;
                    } else {
                        SelectedCategory = CategoryLst.FirstOrDefault(dl => dl.Title == ItemCategoryName);
                    }
                } else if (!string.IsNullOrWhiteSpace(ItemCategoryName) && (CategoryLst == null || CategoryLst.Count == 0)) {
                    ItemCategoryName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtCategory)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(ItemResult.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtChinsesName)));
                return false;
            } else if (string.IsNullOrEmpty(ItemResult.wEName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtEnglishName)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedCategoryId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCategory)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedCurrency)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCurrCode)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        IsVisEditMode = Visibility.Visible;

                        var _rp = await Task.Factory.StartNew(() => this.LoadItem1(ItemRid));
                        this.LoadItemCallback(_rp);
                    } else {
                        Run_CloseCommand();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }


        private bool SaveResults() {
            try {
                ItemResult.RowID = ItemRid;
                ItemResult.wCategoryRid = Convert.ToInt64(SelectedCategoryId);
                ItemResult.wCurrCode = SelectedCurrency;
                ItemResult.wIsSerialItem = IsSerialItem ? 'Y' : 'N';
                ItemResult.wStatus = Convert.ToChar(SelectedStatus);

                ItemResult.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetItemRt _rt = new SetItemRt();
                GetItemResult[] _lst = new GetItemResult[1];
                _lst[0] = ItemResult;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetItemRp _rp = __repository.SetItem(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ItemResult.RowID = _rp.wLst.FirstOrDefault().RowID;
                        ItemRid = ItemResult.RowID;
                    }

                    __oldItemResult = ItemResult;

                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }

        private ObservableCollection<Option> LoadCurrency() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.CurrencyList != null && SysInfo.CurrencyList.Count > 0) {
                foreach (CurrencyModel result in SysInfo.CurrencyList)
                    sList.Add(new Option { Title = result.wCurrCode, Key = result.wCurrCode });
            }
            return sList;
        }

        private ObservableCollection<Option> LoadCategory() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            GetItemCategoryLstRp _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 999, bIp = LoginInfo.wCurrentIp });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (GetItemCategoryLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedCategoryId) ? "0" : SelectedCategoryId)))
                    _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
            }
            return _lst;
        }

        #region UcPagerVM
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;

                    var _rp = await Task.Factory.StartNew(() => this.LoadItem1(ItemRid));
                    this.LoadItemCallback(_rp);

                    this.IsBusy = false;
                    break;
            }
        }
        #endregion

        private async Task<bool> LoadLstData(long pItemRid) {
            bool hasError = true;
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadLstData(pItemRid, __ucPagerVM.PageNum, __ucPagerVM.PageSize));
                var list = this.LoadLstDataCallback(_rp);
                if (list?.Length > 0) {
                    ItemSerialLstByItem = new ObservableCollection<GetItemSerialLstByItemResult>(list);
                    __ucPagerVM.RecordCount = ItemSerialLstByItem.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    if (ItemSerialLstByItem != null)
                        ItemSerialLstByItem.Clear();
                    __ucPagerVM.RecordCount = 0;
                }
                hasError = false;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + e.Message);
            }
            return hasError;
        }

        private GetItemSerialLstByItemRp LoadLstData(long pItemRid, int pageNum, int pageSize) {
            GetItemSerialLstByItemRt _rt = new GetItemSerialLstByItemRt() {
                pLang = LoginInfo.wUsrSysLang,
                pItemRid = pItemRid,
                pPurchaseRid = 0,
                pStatus = 'A',
                pPageNum = UcPagerVM.PageNum,
                pPageSize = UcPagerVM.PageSize,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetItemSerialLstByItem(_rt);
        }

        private GetItemSerialLstByItemResult[] LoadLstDataCallback(GetItemSerialLstByItemRp _rp) {
            try {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        GetItemSerialLstByItemResult[] _lst = _rp.wLst;
                        IsEnableSerialItem = false;
                        return _lst;
                    } else {
                        IsEnableSerialItem = true;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp?.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return null;
        }

        #region Del Record
        private async Task<bool> DelItemSerial(object pRecord) {
            bool hasError = true;
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                IsBusy = true;
                try {
                    GetItemSerialLstByItemResult result = pRecord as GetItemSerialLstByItemResult;
                    GetItemSerialRt _rt = new GetItemSerialRt();
                    _rt.pRowID = result.RowID;
                    _rt.pLang = LoginInfo.wUsrSysLang;
                    _rt.bIp = LoginInfo.wCurrentIp;
                    GetItemSerialRp _u = __repository.GetItemSerial(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            GetItemSerialResult[] _lst = _u.wLst;
                            ItemSerialResult = _lst.FirstOrDefault();
                            ItemSerialResult.RecordState = "D";

                            SetItemSerialRt _setRt = new SetItemSerialRt();
                            GetItemSerialResult[] _dtlLst = new GetItemSerialResult[1];
                            _dtlLst[0] = ItemSerialResult;
                            _setRt.pLst = _dtlLst;
                            _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                            _setRt.bIp = LoginInfo.wCurrentIp;
                            SetItemSerialRp _setRp = await Task.Factory.StartNew(() => __repository.SetItemSerial(_setRt));
                            if (!_setRp.msg.Equals("OK")) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Serail Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                            } else {
                                hasError = false;
                                ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                            }
                        }
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Item Serail Details - Delete", ex.Message));
                } finally {
                    IsBusy = false;
                }
            }
            return hasError;
        }
        #endregion

        #region CloseCommand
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
            else if (SelectedCategoryId != __oldItemResult.wCategoryRid.ToString())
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
