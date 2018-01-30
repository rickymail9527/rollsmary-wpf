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
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IInventoryRepository _repository;
        #endregion private properties
        public ItemDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set {
                Set(() => IsVisEditMode, ref __IsVisEditMode, value);
            }
        }
        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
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

        private void NewItemDtl() {
            ModelBase _param = new ModelBase() { bData = new ItemSerialDtlView(), bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ITEMDTL };
            _param.bPageActionType = "PurchaseItemSerialDetail";
            _param.bData = ItemSerialLstByItemData;
            _param.bRowID = ItemRid;
            CreatePopup(typeof(ItemSerialDtlView), "", _param, true, ActionType.INSERT);
            LoadItem(ItemRid);
            LoadLstData(ItemRid);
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
        private void EditData(object pRecord) {
            GetItemSerialLstByItemResult result = pRecord as GetItemSerialLstByItemResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ITEMDTL };
            CreatePopup(typeof(ItemSerialDtlView), "", _param, true, ActionType.UPDATE);
            LoadItem(ItemRid);
            LoadLstData(ItemRid);
        }
        #endregion

        #region DelCommand
        private ICommand __delGrid;
        public ICommand delGrid {
            get {
                if (__delGrid == null) {
                    __delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return __delGrid;
            }
        }
        private void DelData(object pRecord) {
            DelItemSerial(pRecord);
            LoadLstData(ItemRid);
        }
        #endregion

        #region ListViewExportAllCommand
        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;
            var list = await this.LoadLstData(ItemRid, 1, int.MaxValue);

            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetItemSerialLstByItemResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion

        private string _SelectedCategoryId;
        public string SelectedCategoryId {
            get { return this._SelectedCategoryId; }
            set {
                Set(() => SelectedCategoryId, ref _SelectedCategoryId, value);
            }
        }


        private string _SelectedCurrency;
        public string SelectedCurrency {
            get { return this._SelectedCurrency; }
            set {
                Set(() => SelectedCurrency, ref _SelectedCurrency, value);
            }
        }

        private string _SelectedStatus;
        public string SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }

        private bool _IsSerialItem;
        public bool IsSerialItem {
            get { return this._IsSerialItem; }
            set {
                Set(() => IsSerialItem, ref _IsSerialItem, value);
                if (ParamIn.bActionType == ActionType.UPDATE && _IsSerialItem) {
                    IsVisEditMode = Visibility.Visible;
                } else {
                    IsVisEditMode = Visibility.Collapsed;
                }
            }
        }

        private bool _IsEnableSerialItem;
        public bool IsEnableSerialItem {
            get { return this._IsEnableSerialItem; }
            set {
                Set(() => IsEnableSerialItem, ref _IsEnableSerialItem, value);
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

        private ObservableCollection<Option> __CategoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__CategoryLst; }
            set {
                Set(() => CategoryLst, ref __CategoryLst, value);
                RaisePropertyChanged("CategoryLst");
            }
        }

        private ObservableCollection<Option> __CurrencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__CurrencyLst; }
            set {
                Set(() => CurrencyLst, ref __CurrencyLst, value);
                RaisePropertyChanged("CurrencyLst");
            }
        }

        private long _ItemRid;
        public long ItemRid {
            get { return this._ItemRid; }
            set {
                Set(() => ItemRid, ref _ItemRid, value);

            }
        }

        private GetItemResult __ItemResultData;
        public GetItemResult ItemResultData {
            get { return __ItemResultData; }
            set {
                Set(() => ItemResultData, ref __ItemResultData, value);
                RaisePropertyChanged("GetItemResultData");
            }
        }

        private GetItemResult __oldItemResultData;
        //private ObservableCollection<GetItemLstResult> __ItemLstData;
        //public ObservableCollection<GetItemLstResult> ItemLstData {
        //    get { return __ItemLstData; }
        //    set { Set(() => ItemLstData, ref __ItemLstData, value); }
        //}

        private ObservableCollection<GetItemSerialLstByItemResult> __ItemSerialLstByItemData;
        public ObservableCollection<GetItemSerialLstByItemResult> ItemSerialLstByItemData {
            get { return __ItemSerialLstByItemData; }
            set { Set(() => ItemSerialLstByItemData, ref __ItemSerialLstByItemData, value); }
        }

        private GetItemSerialResult __ItemSerialResultData;
        public GetItemSerialResult ItemSerialResultData {
            get { return __ItemSerialResultData; }
            set {
                Set(() => ItemSerialResultData, ref __ItemSerialResultData, value);
                RaisePropertyChanged("GetItemSerialResultData");
            }
        }
        private Option _selectedCategory;
        public Option SelectedCategory {
            get { return this._selectedCategory; }
            set {
                Set(() => SelectedCategory, ref _selectedCategory, value);
                SelectedCategoryId = value != null ? value.Key : "";
            }
        }
        private string _itemCategoryName;
        public string ItemCategoryName {
            get { return _itemCategoryName; }
            set { Set(() => ItemCategoryName, ref _itemCategoryName, value); }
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
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            SelectedCategoryId = "";
            SelectedCurrency = "HKD";
            IsVisEditMode = Visibility.Collapsed;
            ItemResultData = new GetItemResult {
                wCName = "",
                wEName = "",
                wCurrCode = "",
                wPrice = 0,
                wBarcode = "",
                wIsSerialItem = 'N',
                wStatus = 'A'
            };
            __oldItemResultData = new GetItemResult();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadItem(ParamIn.bRowID);
                    ItemRid = ParamIn.bRowID;
                    LoadLstData(ItemRid);
                    GetItemResult temp = new GetItemResult();
                    RollsMary.Share.Utils.CopyClassProperties(ItemResultData, ref temp);
                    __oldItemResultData = temp;
                } else {
                    ItemResultData.wStatus = 'A';
                    __oldItemResultData.wStatus = 'A';
                }
            } else {
                ItemResultData.wStatus = 'A';
                __oldItemResultData.wStatus = 'A';
                SelectedStatus = "A";
                IsSerialItem = false;
                IsEnableSerialItem = true;
            }
            LoadCategory();
            LoadCurrency();
            LoadStatus();
            this.ItemCategoryProvider.LoadData();
            if (CategoryLst != null && CategoryLst.Count > 0 && !string.IsNullOrEmpty(SelectedCategoryId)) {
                SelectedCategory = CategoryLst.FirstOrDefault(obj => obj.Key == SelectedCategoryId);
            }
            base.Preload();
        }

        private void LoadItem(long pRowID) {
            try {
                GetItemRt _rt = new GetItemRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetItemRp _u = _repository.GetItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetItemResult[] _lst = _u.wLst;
                        ItemResultData = _lst.FirstOrDefault();
                        ItemRid = _lst.FirstOrDefault().RowID;
                        SelectedCategoryId = ItemResultData.wCategoryRid.ToString();
                        SelectedCurrency = ItemResultData.wCurrCode;
                        SelectedStatus = ItemResultData.wStatus.ToString();
                        IsSerialItem = ItemResultData.wIsSerialItem == 'Y' ? true : false;
                        if (SelectedStatus == "T") {
                            IsActive = false;
                        }
                        if (IsSerialItem) {
                            IsVisEditMode = Visibility.Visible;
                        } else {
                            IsEnableSerialItem = true;
                        }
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
            if (string.IsNullOrEmpty(ItemResultData.wCName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtChinsesName)));
                return false;
            } else if (string.IsNullOrEmpty(ItemResultData.wEName)) {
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

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        IsVisEditMode = Visibility.Visible;
                        LoadItem(ItemRid);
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
                ItemResultData.RowID = ItemRid;
                ItemResultData.wCategoryRid = Convert.ToInt64(SelectedCategoryId);
                ItemResultData.wCurrCode = SelectedCurrency;
                ItemResultData.wIsSerialItem = IsSerialItem ? 'Y' : 'N';
                ItemResultData.wStatus = Convert.ToChar(SelectedStatus);

                ItemResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetItemRt _rt = new SetItemRt();
                GetItemResult[] _lst = new GetItemResult[1];
                _lst[0] = ItemResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetItemRp _rp = _repository.SetItem(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ItemResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        ItemRid = ItemResultData.RowID;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Details", ParamIn.bActionType.ToString(), ex.Message));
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

        private void LoadCurrency() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.CurrencyList != null && SysInfo.CurrencyList.Count > 0) {
                    foreach (CurrencyModel result in SysInfo.CurrencyList.ToList())
                        sList.Add(new Option { Title = result.wCurrCode, Key = result.wCurrCode });
                }
                CurrencyLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadCategory() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetItemCategoryLstRp _rp = _repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedCategoryId) ? "0" : SelectedCategoryId)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                CategoryLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadItem(ItemRid);
                    break;
            }
        }
        #endregion

        private async void LoadLstData(long pItemRid) {
            this.IsBusy = true;
            var list = await this.LoadLstData(pItemRid, __UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                ItemSerialLstByItemData = new ObservableCollection<GetItemSerialLstByItemResult>(list);
                __UcPagerVM.RecordCount = ItemSerialLstByItemData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            } else {
                if (ItemSerialLstByItemData != null)
                    ItemSerialLstByItemData.Clear();

                __UcPagerVM.RecordCount = 0;
            }
            this.IsBusy = false;
        }
        private async Task<GetItemSerialLstByItemResult[]> LoadLstData(long pItemRid, int pageNum, int pageSize) {
            try {
                GetItemSerialLstByItemRt _rt = new GetItemSerialLstByItemRt() {
                    pLang = LoginInfo.wUsrSysLang,
                    pItemRid = pItemRid,
                    pPurchaseRid = 0,
                    pStatus = 'A',
                    pPageNum = UcPagerVM.PageNum,
                    pPageSize = UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetItemSerialLstByItemRp _u = await _repository.GetItemSerialLstByItemAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetItemSerialLstByItemResult[] _lst = _u.wLst;
                        IsEnableSerialItem = false;
                        return _lst;
                    } else {
                        IsEnableSerialItem = true;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return null;
        }

        #region Del Record
        private void DelItemSerial(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                IsBusy = true;
                try {
                    GetItemSerialLstByItemResult result = pRecord as GetItemSerialLstByItemResult;
                    GetItemSerialRt _rt = new GetItemSerialRt();
                    _rt.pRowID = result.RowID;
                    _rt.pLang = LoginInfo.wUsrSysLang;
                    _rt.bIp = LoginInfo.wCurrentIp;
                    GetItemSerialRp _u = _repository.GetItemSerial(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            GetItemSerialResult[] _lst = _u.wLst;
                            ItemSerialResultData = _lst.FirstOrDefault();
                            ItemSerialResultData.RecordState = "D";

                            SetItemSerialRt _setRt = new SetItemSerialRt();
                            GetItemSerialResult[] _dtlLst = new GetItemSerialResult[1];
                            _dtlLst[0] = ItemSerialResultData;
                            _setRt.pLst = _dtlLst;
                            _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                            _setRt.bIp = LoginInfo.wCurrentIp;
                            SetItemSerialRp _setRp = _repository.SetItemSerial(_setRt);
                            if (!_setRp.msg.Equals("OK")) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Item Serail Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                            } else {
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
            LoadLstData(ItemRid);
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
            if (ItemResultData.wCName != __oldItemResultData.wCName)
                return true;
            else if (ItemResultData.wEName != __oldItemResultData.wEName)
                return true;
            else if (ItemResultData.wPrice != __oldItemResultData.wPrice)
                return true;
            else if (ItemResultData.wBarcode != __oldItemResultData.wBarcode)
                return true;
            else if (SelectedStatus != __oldItemResultData.wStatus.ToString())
                return true;
            else if (SelectedCategoryId != __oldItemResultData.wCategoryRid.ToString())
                return true;
            else if (SelectedCurrency != __oldItemResultData.wCurrCode)
                return true;
            else if ((IsSerialItem ? 'Y' : 'N') != __oldItemResultData.wIsSerialItem)
                return true;


            return false;
        }
        #endregion
    }

}
