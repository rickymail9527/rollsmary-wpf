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
using System.Threading.Tasks;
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
        private IInventoryRepository __repository;
        private long CurrentRid;
        private long PurchaseRid;
        #endregion private properties

        #region Original Data
        private string __originalSelectedCategory;
        private string __originalSelectedItem;
        private string __originalUcAmountVMCurrCode;
        private decimal __originalUcAmountVMFxRate;
        private decimal __originalUcAmountVMAmount;
        private int __originalwQty;
        private string __originalSelectedStatus;
        private ObservableCollection<GetItemSerialLstByItemResult> __originalPurchaseItemSerialLstByItemData;
        #endregion

        public PurchaseItemDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }


        private UcAmountViewModel __ucAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                }
                return __ucAmountVM;
            }
        }

        private bool __IsEnable;
        public bool IsEnable {
            get { return this.__IsEnable; }
            set { Set(() => IsEnable, ref __IsEnable, value); }
        }

        private bool __IsAddMode;
        public bool IsAddMode {
            get { return this.__IsAddMode; }
            set { Set(() => IsAddMode, ref __IsAddMode, value); }
        }

        private string __SelectedCategoryId;
        public string SelectedCategoryId {
            get { return this.__SelectedCategoryId; }
            set {
                Set(() => SelectedCategoryId, ref __SelectedCategoryId, value);
                if (!string.IsNullOrEmpty(value) && SelectedItem != null) SelectedItem = null;
                LoadItem();
            }
        }




        private string __SelectedStatus;
        public string SelectedStatus {
            get { return this.__SelectedStatus; }
            set { Set(() => SelectedStatus, ref __SelectedStatus, value); }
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

        private string __selectedHandleStatus;
        public string SelectedHandleStatus {
            get { return this.__selectedHandleStatus; }
            set {
                Set(() => SelectedHandleStatus, ref __selectedHandleStatus, value);
            }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private string __itemId;
        public string ItemId {
            get { return this.__itemId; }
            set { Set(() => ItemId, ref __itemId, value); }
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

        private long __ItemDtlRid;
        public long ItemDtlRid {
            get { return this.__ItemDtlRid; }
            set { Set(() => ItemDtlRid, ref __ItemDtlRid, value); }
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

        private string __inputBarcode;
        public string InputBarcode {
            get { return this.__inputBarcode; }
            set { Set(() => InputBarcode, ref __inputBarcode, value); }
        }

        private string __inputSerialNo;
        public string InputSerialNo {
            get { return this.__inputSerialNo; }
            set { Set(() => InputSerialNo, ref __inputSerialNo, value); }
        }

        private Visibility __IsVisSerialItem;
        public Visibility IsVisSerialItem {
            get { return this.__IsVisSerialItem; }
            set { Set(() => IsVisSerialItem, ref __IsVisSerialItem, value); }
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
        private string __itemCategoryName;
        public string ItemCategoryName {
            get { return __itemCategoryName; }
            set { Set(() => ItemCategoryName, ref __itemCategoryName, value); }
        }
        private string __itemName;
        public string ItemName {
            get { return __itemName; }
            set { Set(() => ItemName, ref __itemName, value); }
        }
        private Option __selectedCategory;
        public Option SelectedCategory {
            get { return this.__selectedCategory; }
            set {
                Set(() => SelectedCategory, ref __selectedCategory, value);
                SelectedCategoryId = value != null ? value.Key : "";
            }
        }
        private Option __selectedItem;
        public Option SelectedItem {
            get { return this.__selectedItem; }
            set {
                Set(() => SelectedItem, ref __selectedItem, value);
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
        private async void NewItemDtl() {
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

            this.IsBusy = true;
            await LoadDetailData(CurrentRid);
            this.IsBusy = false;
        }
        #endregion

        #region EditCommand
        private ICommand __editGrid;
        public ICommand EditGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }
        private async void EditData(object pRecord) {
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

            this.IsBusy = true;
            await LoadDetailData(CurrentRid);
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
            this.Onloaded();
        }


        public async void Onloaded() {
            this.IsBusy = true;

            SelectedCategoryId = "";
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

                    var hasError = await LoadDetailData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }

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
            await this.LoadDropDownData();

            IsEnable = ((GetPurchaseResult)ParamIn.bData).wPurchaseStatus == "OPEN" && ParamIn.bType == "N" ? true : false;

            if (CategoryLst != null && CategoryLst.Count > 0 && !string.IsNullOrEmpty(SelectedCategoryId)) {
                SelectedCategory = CategoryLst.FirstOrDefault(obj => obj.Key == SelectedCategoryId);
            }
            if (ItemLst != null && ItemLst.Count > 0 && !string.IsNullOrEmpty(ItemId))
                SelectedItem = ItemLst.FirstOrDefault(obj => obj.Key == ItemId);

            SetOriginalData();

            this.IsBusy = false;
            base.Preload();
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _handleStatusLst = null;
                ObservableCollection<Option> _categoryLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _handleStatusLst = this.LoadHanldStatus(),
                        () => _categoryLst = this.LoadCategory(),
                        () => this.ItemCategoryProvider.LoadData());
                });

                StatusLst = _statusLst;
                HandleStatusLst = _handleStatusLst;
                CategoryLst = _categoryLst;

            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEITEMDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }

        }

        private void SearchBarcode() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputBarcode)) {
                    GetItemByKeyRp _rp = __repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = InputBarcode, pSerialNum = "", bIp = LoginInfo.wCurrentIp });
                    if (_rp != null && _rp.wLst?.Count() > 0) {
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
                    GetItemByKeyRp _rp = __repository.GetItemByKey(new GetItemByKeyRt() { pBarcode = "", pSerialNum = InputSerialNo, bIp = LoginInfo.wCurrentIp });
                    if (_rp != null && _rp.wLst?.Count() > 0) {
                        SelectedCategoryId = _rp.wLst.FirstOrDefault()?.wCategoryRid.ToString();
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

        private async Task<bool> LoadDetailData(long pRowID) {
            bool hasError = false;
            try {
                GetPurchaseDtlRp _purchaseDtlRp = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(() => _purchaseDtlRp = this.LoadData(pRowID));
                });

                this.LoadDataCallback(_purchaseDtlRp);

            } catch (Exception e) {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEITEMDTL_Core, ParamIn.bActionType.ToString(), e.Message));

            }
            return hasError;
        }

        private GetPurchaseDtlRp LoadData(long pRowID) {
            try {
                GetPurchaseDtlRt _rt = new GetPurchaseDtlRt() {
                    pPurchaseRid = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                return __repository.GetPurchaseDtl(_rt);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
            return null;
        }

        private void LoadDataCallback(GetPurchaseDtlRp _rp) {
            if (_rp != null && _rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    GetPurchaseDtlResult[] _lst = _rp.wLst;
                    PurchaseDtlResultData = _lst.FirstOrDefault();
                    CurrentRid = _lst.FirstOrDefault().RowID;
                    GetItemRp _itemRp = __repository.GetItem(new GetItemRt() { pRowID = PurchaseDtlResultData.wItemRid, bIp = LoginInfo.wCurrentIp });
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
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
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
                    Run_CloseCommand();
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

                SetPurchaseDtlRp _rp = __repository.SetPurchaseDtl(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Item Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst?.Count() > 0) {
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

        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS"))
                    _lst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return _lst;
        }

        private ObservableCollection<Option> LoadHanldStatus() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PURCHASE_HANDLE_STATUS").ToList())
                    _lst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return _lst;
        }


        private ObservableCollection<Option> LoadCategory() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            try {
                GetItemCategoryLstRp _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedCategoryId) ? "0" : SelectedCategoryId)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return _lst;
        }

        private void LoadItem() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetItemLstRp _rp = __repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = Convert.ToInt64(SelectedCategoryId == "" ? "-1" : SelectedCategoryId), pPageNum = 1, pPageSize = 999999, bIp = LoginInfo.wCurrentIp });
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
                GetPurchaseDtlLstRp _rp = __repository.GetPurchaseDtlLst(new GetPurchaseDtlLstRt() { pPurchaseRid = pRid, pStatus = 'A', pLang = LoginInfo.wUsrSysLang, pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0 && _rp.wLst.Count(q => q.wItemRid == pItemRid && (CurrentRid == 0 || q.RowID != CurrentRid)) > 0) {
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
                GetItemSerialLstByItemRp _u = __repository.GetItemSerialLstByItem(_rt);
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
        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    this.IsBusy = true;
                    DelItemSerial(pParam.bData);
                    await this.LoadDetailData(CurrentRid);
                    this.IsBusy = false;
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

                SetItemSerialRp _setRp = __repository.SetItemSerial(_setRt);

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
            __originalSelectedCategory = SelectedCategoryId ?? "";
            __originalSelectedItem = ItemId ?? "";
            __originalUcAmountVMCurrCode = UcAmountVM?.wCurrCode ?? "";
            __originalUcAmountVMFxRate = UcAmountVM?.wFxRate ?? 0;
            __originalUcAmountVMAmount = UcAmountVM?.wAmount ?? 0;
            __originalwQty = PurchaseDtlResultData?.wQty ?? 0;
            __originalSelectedStatus = SelectedStatus ?? "";
            if (PurchaseItemSerialLstByItemData != null) {
                foreach (var item in PurchaseItemSerialLstByItemData) {
                    var p = (GetItemSerialLstByItemResult)RollsMary.Share.Utils.CloneObject(item);
                    __originalPurchaseItemSerialLstByItemData.Add(p);
                }
            } else {
                __originalPurchaseItemSerialLstByItemData = new ObservableCollection<GetItemSerialLstByItemResult>();
            }
        }

        private bool CompareOriginalData() {
            if (__originalSelectedCategory != (SelectedCategoryId ?? ""))
                return false;
            if (__originalSelectedItem != (ItemId ?? ""))
                return false;
            if (__originalUcAmountVMCurrCode != (UcAmountVM?.wCurrCode ?? ""))
                return false;
            if (__originalUcAmountVMFxRate != (UcAmountVM?.wFxRate ?? 0))
                return false;
            if (__originalUcAmountVMAmount != (UcAmountVM?.wAmount ?? 0))
                return false;
            if (__originalwQty != (PurchaseDtlResultData?.wQty ?? 0))
                return false;
            if (__originalSelectedStatus != (SelectedStatus ?? ""))
                return false;
            if (__originalPurchaseItemSerialLstByItemData.Count() != (PurchaseItemSerialLstByItemData?.Count() ?? 0))
                return false;
            if (PurchaseItemSerialLstByItemData != null) {
                foreach (var item in PurchaseItemSerialLstByItemData) {
                    foreach (var p in __originalPurchaseItemSerialLstByItemData) {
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
