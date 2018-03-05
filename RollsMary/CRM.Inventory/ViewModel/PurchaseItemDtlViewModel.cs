using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 採購記錄 > 採購產品記錄 
    /// </summary>
    public class PurchaseItemDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseItemDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IInventoryRepository _repository;
        private long CurrentRid;
        private long PurchaseRid;
        #endregion private properties

        #region Original Data
        private string _originalSelectedCategory;
        private string _originalSelectedItem;
        private string _originalUcAmountVMCurrCode;
        private decimal _originalUcAmountVMFxRate;
        private decimal _originalUcAmountVMAmount;
        private int _originalwQty;
        private string _originalSelectedStatus;
        private ObservableCollection<GetItemSerialLstByItemResult> _originalPurchaseItemSerialLstByItemData;
        #endregion

        public PurchaseItemDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }


        private UcAmountViewModel __ucAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                    // __ucAmountVM.PropertyChanged += __ucAmountVM_PropertyChanged;
                }
                return __ucAmountVM;
            }
        }

        private bool _IsEnable;
        public bool IsEnable {
            get { return this._IsEnable; }
            set {
                Set(() => IsEnable, ref _IsEnable, value);

            }
        }

        private bool _IsAddMode;
        public bool IsAddMode {
            get { return this._IsAddMode; }
            set {
                Set(() => IsAddMode, ref _IsAddMode, value);

            }
        }

        private string _SelectedCategoryId;
        public string SelectedCategoryId {
            get { return this._SelectedCategoryId; }
            set {
                Set(() => SelectedCategoryId, ref _SelectedCategoryId, value);
                if (!string.IsNullOrEmpty(value) && SelectedItem != null) SelectedItem = null;
                LoadItem();
            }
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
            set { Set(() => StatusLst, ref __StatusLst, value); }
        }

        private ObservableCollection<Option> __handleStatusLst;
        public ObservableCollection<Option> HandleStatusLst {
            get { return this.__handleStatusLst; }
            set { Set(() => HandleStatusLst, ref __handleStatusLst, value); }
        }

        private string _selectedHandleStatus;
        public string SelectedHandleStatus {
            get { return this._selectedHandleStatus; }
            set {
                Set(() => SelectedHandleStatus, ref _selectedHandleStatus, value);
            }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private string _itemId;
        public string ItemId {
            get { return this._itemId; }
            set { Set(() => ItemId, ref _itemId, value); }
        }
        private ObservableCollection<Option> __ItemLst;
        public ObservableCollection<Option> ItemLst {
            get { return this.__ItemLst; }
            set {
                Set(() => ItemLst, ref __ItemLst, value);
                if (value != null) {
                    this.ItemProvider = new Provider.ItemSuggestionProvider(value?.Select(Lst => new Option { Key = Lst.Key, Title = Lst.Title }).ToList());
                }
            }
        }

        private long _ItemDtlRid;
        public long ItemDtlRid {
            get { return this._ItemDtlRid; }
            set {
                Set(() => ItemDtlRid, ref _ItemDtlRid, value);

            }
        }

        private GetPurchaseResult __PurchaseResultData;
        public GetPurchaseResult PurchaseResultData {
            get { return __PurchaseResultData; }
            set { Set(() => PurchaseResultData, ref __PurchaseResultData, value); }
        }

        private GetPurchaseDtlResult __PurchaseDtlResultData;
        public GetPurchaseDtlResult PurchaseDtlResultData {
            get { return __PurchaseDtlResultData; }
            set { Set(() => PurchaseDtlResultData, ref __PurchaseDtlResultData, value); }
        }

        private ObservableCollection<GetItemSerialLstByItemResult> __PurchaseItemSerialLstByItemData;
        public ObservableCollection<GetItemSerialLstByItemResult> PurchaseItemSerialLstByItemData {
            get { return __PurchaseItemSerialLstByItemData; }
            set { Set(() => PurchaseItemSerialLstByItemData, ref __PurchaseItemSerialLstByItemData, value); }
        }

        private string _inputBarcode;
        public string InputBarcode {
            get { return this._inputBarcode; }
            set {
                Set(() => InputBarcode, ref _inputBarcode, value);

            }
        }

        private string _inputSerialNo;
        public string InputSerialNo {
            get { return this._inputSerialNo; }
            set {
                Set(() => InputSerialNo, ref _inputSerialNo, value);
            }
        }

        private Visibility _IsVisSerialItem;
        public Visibility IsVisSerialItem {
            get { return this._IsVisSerialItem; }
            set {
                Set(() => IsVisSerialItem, ref _IsVisSerialItem, value);
            }
        }

        private Provider.ItemSuggestionProvider __itemProvider;
        public Provider.ItemSuggestionProvider ItemProvider {
            get { return __itemProvider; }
            set { Set<Provider.ItemSuggestionProvider>(() => ItemProvider, ref __itemProvider, value); }
        }
        private Provider.ItemCategorySuggestionProvider __itemCategoryProvider;
        public Provider.ItemCategorySuggestionProvider ItemCategoryProvider {
            get { return __itemCategoryProvider ?? (__itemCategoryProvider = new Provider.ItemCategorySuggestionProvider()); }
        }
        private string _itemCategoryName;
        public string ItemCategoryName {
            get { return _itemCategoryName; }
            set { Set(() => ItemCategoryName, ref _itemCategoryName, value); }
        }
        private string _itemName;
        public string ItemName {
            get { return _itemName; }
            set { Set(() => ItemName, ref _itemName, value); }
        }
        private Option _selectedCategory;
        public Option SelectedCategory {
            get { return this._selectedCategory; }
            set {
                Set(() => SelectedCategory, ref _selectedCategory, value);
                SelectedCategoryId = value != null ? value.Key : "";
            }
        }
        private Option _selectedItem;
        public Option SelectedItem {
            get { return this._selectedItem; }
            set {
                Set(() => SelectedItem, ref _selectedItem, value);
                ItemId = value != null ? value.Key : "";
            }
        }
        #region Command
        private ICommand __SearchBarcodeCmd;
        public ICommand SearchBarcodeCmd {
            get {
                if (__SearchBarcodeCmd == null) {
                    __SearchBarcodeCmd = new RelayCommand(() => SearchBarcode());
                }
                return __SearchBarcodeCmd;
            }
        }
        private ICommand __SearchSerialNoCmd;
        public ICommand SearchSerialNoCmd {
            get {
                if (__SearchSerialNoCmd == null) {
                    __SearchSerialNoCmd = new RelayCommand(() => SearchSerialNo());
                }
                return __SearchSerialNoCmd;
            }
        }
        #endregion

        #region NewCommand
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
            string _lotNo = PurchaseResultData.wLotNo;
            string[] _strArr = _lotNo.Split('-');
            if (_strArr.Count() > 1) {
                _lotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1, _lotNo.Length - _lotNo.IndexOf('-') - 1);
            }
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PURCHASEITEMDTL };
            _param.bPageActionType = "PurchaseItemSerialDetail";
            _param.bData = PurchaseDtlResultData;
            _param.bRefNo = _lotNo;
            _param.bRowID = CurrentRid;

            CreatePopup(typeof(PurchaseItemSerialDtlView), "", _param, true, ActionType.INSERT, true, false);
            LoadData(CurrentRid);
        }
        #endregion

        #region EditCommand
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
            string _lotNo = PurchaseResultData.wLotNo;
            string[] _strArr = _lotNo.Split('-');
            GetItemSerialLstByItemResult result = pRecord as GetItemSerialLstByItemResult;

            if (_strArr.Count() > 1) {
                _lotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1, _lotNo.Length - _lotNo.IndexOf('-') - 1);
            }
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = PurchaseDtlResultData,
                bRefNo = _lotNo,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.PURCHASEITEMDTL
            };
            CreatePopup(typeof(PurchaseItemSerialDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadData(CurrentRid);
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
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            IsDirty = !CompareOriginalData();
            bool flag = base.Before_CloseCommand();
            if (!flag) {
                Run_Base_Command(CommandLst.SaveCommand);
                return flag;
            } else {
                return true;
            }
        }
        #endregion

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PURCHASEITEMDTL;
            ModuleTitle = "PURCHASEITEMDTL";
            TitleName = Lang.typePURCHASEITEMDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            SelectedCategoryId = "";
            LoadCategory();
            UcAmountVM.IsShowWin = false;
            UcAmountVM.IsShowStore = true;
            UcAmountVM.IsPopup = false;
            UcAmountVM.IsEnabledwCurrCode = true;
            UcAmountVM.VisCompNo = false;
            UcAmountVM.VisCurrCode = Visibility.Visible;
            UcAmountVM.IsTenk = false;
            UcAmountVM.VisLocationGrp = false;
            UcAmountVM.IsShowAllCurr = false;
            UcAmountVM.wTxtAmount = Lang.wCost;

            IsVisSerialItem = Visibility.Collapsed;

            PurchaseDtlResultData = new GetPurchaseDtlResult {
                wPurchaseRid = ParamIn.bRowID,
                wItemRid = 0,
                wCurrCode = "HKD",
                wCurrRate = 1,
                wQty = 0,
                wStockInQty = 0,
                wUnitCost = 0,
                wStatus = 'A'
            };

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    PurchaseRid = ((GetPurchaseResult)ParamIn.bData).RowID;
                    LoadData(ParamIn.bRowID);
                    PurchaseResultData = (GetPurchaseResult)ParamIn.bData;

                    //已到期是當有設定有效期而又過期時, 由系統要自動改其狀態做 "已到期"
                    if (PurchaseDtlResultData?.wValidDate != null && PurchaseDtlResultData.wValidDate?.ToString("yyyy-MM-dd") != "0001-01-01") {
                        if (DateTime.Now.Date.CompareTo(PurchaseDtlResultData.wValidDate) > 0) {
                            PurchaseDtlResultData.wHandleStatus = "EXPIRE";
                            SelectedHandleStatus = "EXPIRE";
                        }
                    }
                }
            } else {
                SelectedStatus = "A";
                PurchaseDtlResultData.wPurchaseRid = ParamIn.bRowID;
                PurchaseRid = ParamIn.bRowID;
                PurchaseResultData = (GetPurchaseResult)ParamIn.bData;
                IsAddMode = true;
                PurchaseDtlResultData.wHandleStatus = "ACTIVE";
                SelectedHandleStatus = "ACTIVE";
            }

            if (((GetPurchaseResult)ParamIn.bData).wPurchaseStatus == "OPEN" && ParamIn.bType == "N") {
                IsEnable = true;
            } else {
                IsEnable = false;
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }
            if (CategoryLst != null && CategoryLst.Count > 0 && !string.IsNullOrEmpty(SelectedCategoryId)) {
                SelectedCategory = CategoryLst.FirstOrDefault(obj => obj.Key == SelectedCategoryId);
            }
            if (ItemLst != null && ItemLst.Count > 0 && !string.IsNullOrEmpty(ItemId))
                SelectedItem = ItemLst.FirstOrDefault(obj => obj.Key == ItemId);
            LoadStatus();
            LoadHanldStatus();
            this.ItemCategoryProvider.LoadData();
            SetOriginalData();
            base.Preload();
        }

        private void SearchBarcode() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputBarcode)) {
                    GetItemByKeyRp _rp = _repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = InputBarcode, pSerialNum = "", bIp = LoginInfo.wCurrentIp });
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        SelectedCategoryId = _rp.wLst.FirstOrDefault().wCategoryRid.ToString();
                        ItemId = _rp.wLst.FirstOrDefault().RowID.ToString();
                    } else if (_rp != null && _rp.wLst.Count() == 0) {
                        ShowMessage(DialogType.Information, Lang.wBarcode + " - " + Lang.global_msgInfoNotFound);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void SearchSerialNo() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputSerialNo)) {
                    GetItemByKeyRp _rp = _repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = "", pSerialNum = InputSerialNo, bIp = LoginInfo.wCurrentIp });
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        SelectedCategoryId = _rp.wLst.FirstOrDefault().wCategoryRid.ToString();
                        ItemId = _rp.wLst.FirstOrDefault().RowID.ToString();
                    } else if (_rp != null && _rp.wLst.Count() == 0) {
                        ShowMessage(DialogType.Information, Lang.wSerialNo + " - " + Lang.global_msgInfoNotFound);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadData(long pRowID) {
            try {
                GetPurchaseDtlRt _rt = new GetPurchaseDtlRt() {
                    pPurchaseRid = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPurchaseDtlRp _u = _repository.GetPurchaseDtl(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPurchaseDtlResult[] _lst = _u.wLst;
                        PurchaseDtlResultData = _lst.FirstOrDefault();
                        CurrentRid = _lst.FirstOrDefault().RowID;
                        GetItemRp _itemRp = _repository.GetItem(new GetItemRt() { pRowID = PurchaseDtlResultData.wItemRid, bIp = LoginInfo.wCurrentIp });
                        if (_itemRp.msg == "OK") {
                            if (_itemRp.wRecordCount > 0) {
                                SelectedCategoryId = _itemRp.wLst.FirstOrDefault().wCategoryRid.ToString();
                            }
                        }
                        ItemId = PurchaseDtlResultData.wItemRid.ToString();
                        UcAmountVM.wCurrCode = PurchaseDtlResultData.wCurrCode;
                        UcAmountVM.wFxRate = PurchaseDtlResultData.wCurrRate;
                        UcAmountVM.wAmount = PurchaseDtlResultData.wUnitCost;
                        IsAddMode = false;
                        SelectedStatus = PurchaseDtlResultData.wStatus.ToString();
                        SelectedHandleStatus = PurchaseDtlResultData.wHandleStatus;
                        ////if (_itemRp != null && _itemRp.wLst.Count() > 0 && _itemRp.wLst.FirstOrDefault().wIsSerialItem == 'Y') {
                        ////    LoadLstData(PurchaseDtlResultData.wItemRid);
                        ////}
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
            //產品名稱
            if (SelectedItem == null) {
                if (!string.IsNullOrWhiteSpace(ItemName) && ItemLst != null && ItemLst.Count > 0) {
                    if (ItemLst.Count(obj => obj.Title == ItemName) == 0) {
                        ItemName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wItemName)));
                        return false;
                    } else {
                        SelectedItem = ItemLst.FirstOrDefault(dl => dl.Title == ItemName);
                    }
                } else if (!string.IsNullOrWhiteSpace(ItemName) && (ItemLst == null || ItemLst.Count == 0)) {
                    ItemName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wItemName)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(UcAmountVM.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCurrCode)));
                return false;
            } else if (UcAmountVM.wAmount <= 0) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.wUnitCost) + " - " + Lang.msgNotAllowLessThanZero);
                return false;
            } else if (PurchaseDtlResultData.wQty <= 0) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.wQuantity) + " - " + Lang.msgNotAllowLessThanZero);
                return false;
            } else if (string.IsNullOrEmpty(ItemId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return false;
            } else if (IsDuplicatedItem(PurchaseRid, Convert.ToInt64(ItemId))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgDuplicatedRec, string.Concat(ItemLst.Where(q => q.Key == ItemId).FirstOrDefault().Title)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    //if (ParamIn.bActionType == ActionType.INSERT) {
                    //    ParamIn.bActionType = ActionType.UPDATE;
                    //    LoadData(CurrentRid);
                    //} else {
                    Run_CloseCommand();
                    //}
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }


        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Purchase Item Detail - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                PurchaseDtlResultData.wItemRid = Convert.ToInt64(ItemId);
                PurchaseDtlResultData.wCurrCode = UcAmountVM.wCurrCode;
                PurchaseDtlResultData.wCurrRate = UcAmountVM.wFxRate;
                PurchaseDtlResultData.wUnitCost = UcAmountVM.wAmount;
                PurchaseDtlResultData.wStatus = Convert.ToChar(SelectedStatus);
                PurchaseDtlResultData.wHandleStatus = SelectedHandleStatus;
                if (ParamIn.bActionType == ActionType.INSERT) {
                    PurchaseDtlResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                PurchaseDtlResultData.wUpdBy = (long)base.UpdateUserRid;
                PurchaseDtlResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                //datime 转string 转到WCF 解决时区
                PurchaseDtlResultData.wValidDt = PurchaseDtlResultData?.wValidDate?.ToString(ConstantString.STR_DATE);

                SetPurchaseDtlRt _rt = new SetPurchaseDtlRt();
                GetPurchaseDtlResult[] _lst = new GetPurchaseDtlResult[1];
                _lst[0] = PurchaseDtlResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetPurchaseDtlRp _rp = _repository.SetPurchaseDtl(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PurchaseDtlResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = PurchaseDtlResultData.RowID;
                    }
                    SetOriginalData();
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Details", ParamIn.bActionType.ToString(), ex.Message));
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

        private void LoadHanldStatus() {
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PURCHASE_HANDLE_STATUS").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                HandleStatusLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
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

        private void LoadItem() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetItemLstRp _rp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = Convert.ToInt64(SelectedCategoryId == "" ? "-1" : SelectedCategoryId), pPageNum = 1, pPageSize = 999999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(ItemId) ? "0" : ItemId)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                ItemLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private bool IsDuplicatedItem(long pRid, long pItemRid) {
            bool _rtn = false;
            IsBusy = true;
            try {
                GetPurchaseDtlLstRp _rp = _repository.GetPurchaseDtlLst(new GetPurchaseDtlLstRt() { pPurchaseRid = pRid, pStatus = 'A', pLang = LoginInfo.wUsrSysLang, pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0 && _rp.wLst.Where(q => q.wItemRid == pItemRid && (CurrentRid == 0 || q.RowID != CurrentRid)).Count() > 0) {
                    _rtn = true;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
            return _rtn;
        }

        private void LoadLstData(long pItemRid) {
            IsVisSerialItem = Visibility.Visible;
            IsBusy = true;
            try {
                GetItemSerialLstByItemRt _rt = new GetItemSerialLstByItemRt() {
                    pLang = LoginInfo.wUsrSysLang,
                    pItemRid = pItemRid,
                    pPurchaseRid = PurchaseRid,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = 9999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetItemSerialLstByItemRp _u = _repository.GetItemSerialLstByItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetItemSerialLstByItemResult[] _lst = _u.wLst;

                        if (IsEnable) {
                            _u.wLst.ToList().ForEach(fe => fe.wIsDeny = "Y");
                        } else {
                            _u.wLst.ToList().ForEach(fe => fe.wIsDeny = "N");
                        }
                        PurchaseItemSerialLstByItemData = new ObservableCollection<GetItemSerialLstByItemResult>(_lst);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    DelItemSerial(pParam.bData);
                    LoadData(CurrentRid);
                    break;
            }
        }
        #endregion

        #region Del Record
        private void DelItemSerial(object pRecord) {
            IsBusy = true;
            try {
                GetItemSerialLstByItemResult _result = pRecord as GetItemSerialLstByItemResult;
                _result.wUpdDt = System.DateTime.Now;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.wCrtBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetItemSerialRt _setRt = new SetItemSerialRt();
                GetItemSerialResult[] _lst = new GetItemSerialResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetItemSerialResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;

                SetItemSerialRp _setRp = _repository.SetItemSerial(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Serial - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Purchase Item Serial- Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region Set/Compare Original Data
        private void SetOriginalData() {
            _originalSelectedCategory = SelectedCategoryId ?? "";
            _originalSelectedItem = ItemId ?? "";
            _originalUcAmountVMCurrCode = UcAmountVM?.wCurrCode ?? "";
            _originalUcAmountVMFxRate = UcAmountVM?.wFxRate ?? 0;
            _originalUcAmountVMAmount = UcAmountVM?.wAmount ?? 0;
            _originalwQty = PurchaseDtlResultData?.wQty ?? 0;
            _originalSelectedStatus = SelectedStatus ?? "";
            if (PurchaseItemSerialLstByItemData != null) {
                foreach (var item in PurchaseItemSerialLstByItemData) {
                    var p = (GetItemSerialLstByItemResult)RollsMary.Share.Utils.CloneObject(item);
                    _originalPurchaseItemSerialLstByItemData.Add(p);
                }
            } else {
                _originalPurchaseItemSerialLstByItemData = new ObservableCollection<GetItemSerialLstByItemResult>();
            }
        }

        private bool CompareOriginalData() {
            if (_originalSelectedCategory != (SelectedCategoryId ?? ""))
                return false;
            if (_originalSelectedItem != (ItemId ?? ""))
                return false;
            if (_originalUcAmountVMCurrCode != (UcAmountVM?.wCurrCode ?? ""))
                return false;
            if (_originalUcAmountVMFxRate != (UcAmountVM?.wFxRate ?? 0))
                return false;
            if (_originalUcAmountVMAmount != (UcAmountVM?.wAmount ?? 0))
                return false;
            if (_originalwQty != (PurchaseDtlResultData?.wQty ?? 0))
                return false;
            if (_originalSelectedStatus != (SelectedStatus ?? ""))
                return false;
            if (_originalPurchaseItemSerialLstByItemData.Count() != (PurchaseItemSerialLstByItemData?.Count() ?? 0))
                return false;
            if (PurchaseItemSerialLstByItemData != null) {
                foreach (var item in PurchaseItemSerialLstByItemData) {
                    foreach (var p in _originalPurchaseItemSerialLstByItemData) {
                        if (item.RowID == p.RowID && (item.wSerialNo != p.wSerialNo || item.wStatus != p.wStatus))
                            return false;
                    }
                }
            }
            return true;
        }

        #endregion

    }

}
