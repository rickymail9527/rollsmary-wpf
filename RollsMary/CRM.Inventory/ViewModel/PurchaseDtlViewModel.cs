using CRM.Inventory.InventoryService;
using CRM.Inventory.Provider;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {


    /// <summary>
    /// CRM > 庫存 > 採購記錄 
    /// </summary>
    public class PurchaseDtlViewModel : ViewModelBase {
        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm            
            if (__ucAgentVM != null) {
                __ucAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                __ucAgentVM.Reset();
                __ucAgentVM = null;
            }

            if (__ucAmountVM != null) {
                __ucAmountVM.PropertyChanged -= __UcAmountVM_PropertyChanged;
                __ucAmountVM.Cleanup();
            }

            if (__ucAgentVM_GusetAccount != null) {
                __ucAgentVM_GusetAccount.Reset();
                __ucAgentVM_GusetAccount = null;
            }

            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.Cleanup();
                __ucTaskSheetLstVM = null;
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository __repository;
        private string LastCurrCode = "";
        private decimal LastFxRate = 0;
        private string OrgCurrCode = "";
        private decimal OrgFxRate = 0;
        private string OrgPurchaseStatus = "";
        private bool isReadOnly = false;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __original_Status = string.Empty;
        #endregion private properties

        #region Original Data
        private string __originalInputLotNo;
        private string __originalVendorName;
        private bool __originalIsCustomerOrder;
        private string __originalUcAgentVMCodeIn;
        private string __originalSelectedhouse;
        private string __originalUcAmountVMCurrCode;
        private decimal __originalUcAmountVMAmount;
        private string __originalSelectedPurchaseType;
        private string __originalRemarks;
        private string __originalStoreLocation;
        private string __originalNoticeRecord;
        private string __originalNotifier;
        private string __originalTelephone;
        private DateTime? __originalMaturityDate;
        private ObservableCollection<GetPurchaseDtlLstResult> __originalPurchaseDtlLst;
        #endregion

        public PurchaseDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel __ucAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (__ucAgentVM == null) {
                    __ucAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.IncludeTerminate = "I";
                    __ucAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return __ucAgentVM;
            }
        }

        private UcAgentViewModel __ucAgentVM_GusetAccount;
        public UcAgentViewModel UcAgentVM_GusetAccount {
            get {
                if (__ucAgentVM_GusetAccount == null) {
                    __ucAgentVM_GusetAccount = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM_GusetAccount.IncludeTerminate = "T";
                }
                return __ucAgentVM_GusetAccount;
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get { return __ucTaskSheetLstVM ?? (__ucTaskSheetLstVM = new UcTaskSheetLstViewModel()); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private Option __selectedPurchaseCounter;
        public Option SelectedPurchaseCounter {
            get { return __selectedPurchaseCounter; }
            set {
                Set(() => SelectedPurchaseCounter, ref __selectedPurchaseCounter, value);
                PurchaseResult.wPurchaseCounterRid = (value?.Key).TryParse<long>();
            }
        }

        private string __purchaseCounterName;
        public string PurchaseCounterName {
            get { return __purchaseCounterName; }
            set { Set(() => PurchaseCounterName, ref __purchaseCounterName, value); }
        }

        #region New Item Command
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
            if (OrgCurrCode != UcAmountVM.wCurrCode || OrgFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            } else if (OrgPurchaseStatus != SelectedPurchaseStatus) {
                ShowMessage(DialogType.Caution, Lang.msgPurchaseStatusChanged);
                return;
            }

            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PURCHASEDTL };
            _param.bPageActionType = "PurchaseItemDetail";
            _param.bData = PurchaseResult;
            _param.bRowID = CurrentRid;
            _param.bRefNo = SelectedPurchaseStatus;
            _param.bType = isReadOnly ? "Y" : "N";

            CreatePopup(typeof(PurchaseItemDtlView), "", _param, true, ActionType.INSERT, true, false);

            this.IsBusy = true;
            await this.LoadDetailData(CurrentRid);
            this.IsBusy = false;
        }
        #endregion

        private string __inputLotNo;
        public string InputLotNo {
            get { return this.__inputLotNo; }
            set { Set(() => InputLotNo, ref __inputLotNo, value); }
        }

        private UcAmountViewModel __ucAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                    __ucAmountVM.PropertyChanged += __UcAmountVM_PropertyChanged;
                }
                return __ucAmountVM;
            }
        }

        private Visibility __isVisEditMode;
        public Visibility IsVisEditMode {
            get { return __isVisEditMode; }
            set { Set(() => IsVisEditMode, ref __isVisEditMode, value); }
        }

        private Visibility __isVisItem;
        public Visibility IsVisItem {
            get { return __isVisItem; }
            set { Set(() => IsVisItem, ref __isVisItem, value); }
        }

        private Visibility __isVisCustomerOrder;
        public Visibility IsVisCustomerOrder {
            get { return __isVisCustomerOrder; }
            set { Set(() => IsVisCustomerOrder, ref __isVisCustomerOrder, value); }
        }

        private bool __isEnableCustomerOrder;
        public bool IsEnableCustomerOrder {
            get { return this.__isEnableCustomerOrder; }
            set { Set(() => IsEnableCustomerOrder, ref __isEnableCustomerOrder, value); }
        }

        private bool __isCustomerOrder;
        public bool IsCustomerOrder {
            get { return this.__isCustomerOrder; }
            set {
                Set(() => IsCustomerOrder, ref __isCustomerOrder, value);
                if (!value && PurchaseResult != null && PurchaseResult.wMaturityDate != null) {
                    PurchaseResult.wMaturityDate = null;
                }
                if (SelectedPurchaseStatus == "COMPLETE" && value && PurchaseResult.wMaturityDate == null)
                    PurchaseResult.wMaturityDate = Convert.ToDateTime(DateTime.Now.AddDays(90).ToShortDateString());

            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return this.__isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isEnablePurchaseStatus;
        public bool IsEnablePurchaseStatus {
            get { return this.__isEnablePurchaseStatus; }
            set { Set(() => IsEnablePurchaseStatus, ref __isEnablePurchaseStatus, value); }
        }

        private bool __isAddMode;
        public bool IsAddMode {
            get { return this.__isAddMode; }
            set { Set(() => IsAddMode, ref __isAddMode, value); }
        }

        private bool __isEnableLotNo;
        public bool IsEnableLotNo {
            get { return this.__isEnableLotNo; }
            set { Set(() => IsEnableLotNo, ref __isEnableLotNo, value); }
        }

        private string __selectedVendor;
        public string SelectedVendor {
            get { return this.__selectedVendor; }
            set { Set(() => SelectedVendor, ref __selectedVendor, value); }
        }

        private ObservableCollection<Option> __vendorLst;
        public ObservableCollection<Option> VendorLst {
            get { return this.__vendorLst; }
            set {
                Set(() => VendorLst, ref __vendorLst, value);
                this.VendorNameSuggestionProvider = new VendorNameSuggestionProvider(value);
            }
        }

        private WarehouseSuggestionProvider __inWarehouseProvider;
        public WarehouseSuggestionProvider InWarehouseProvider {
            get { return __inWarehouseProvider; }
            set { Set(() => InWarehouseProvider, ref __inWarehouseProvider, value); }
        }

        private ObservableCollection<Option> __inWarehouseLst;
        public ObservableCollection<Option> InWarehouseLst {
            get { return this.__inWarehouseLst; }
            set {
                Set(() => InWarehouseLst, ref __inWarehouseLst, value);
                if (value != null) {
                    this.InWarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
                }

            }
        }

        private string __selectedWarehouse;
        public string SelectedWarehouse {
            get { return this.__selectedWarehouse; }
            set { Set(() => SelectedWarehouse, ref __selectedWarehouse, value); }
        }

        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this.__warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }

        private string __selectedPurchaseType;
        public string SelectedPurchaseType {
            get { return this.__selectedPurchaseType; }
            set { Set(() => SelectedPurchaseType, ref __selectedPurchaseType, value); }
        }

        private ObservableCollection<Option> _purchaseTypeLst;
        public ObservableCollection<Option> PurchaseTypeLst {
            get { return this._purchaseTypeLst; }
            set { Set(() => PurchaseTypeLst, ref _purchaseTypeLst, value); }
        }

        private string __selectedPurchaseStatus;
        public string SelectedPurchaseStatus {
            get { return this.__selectedPurchaseStatus; }
            set {
                Set(() => SelectedPurchaseStatus, ref __selectedPurchaseStatus, value);
                if (value == "COMPLETE" && IsCustomerOrder && PurchaseResult.wMaturityDate == null)
                    PurchaseResult.wMaturityDate = Convert.ToDateTime(DateTime.Now.AddDays(90).ToShortDateString());
            }
        }

        private ObservableCollection<Option> __purchaseStatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return this.__purchaseStatusLst; }
            set { Set(() => PurchaseStatusLst, ref __purchaseStatusLst, value); }
        }

        private string __selectedStatus;
        public string SelectedStatus {
            get { return this.__selectedStatus; }
            set { Set(() => SelectedStatus, ref __selectedStatus, value); }
        }

        private string __vendorName;
        public string VendorName {
            get { return this.__vendorName; }
            set { Set(() => VendorName, ref __vendorName, value); }
        }

        private string __houseName;
        public string HouseName {
            get { return this.__houseName; }
            set { Set(() => HouseName, ref __houseName, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private long __currentRid;
        public long CurrentRid {
            get { return this.__currentRid; }
            set { Set(() => CurrentRid, ref __currentRid, value); }
        }

        private GetPurchaseResult __purchaseResult;
        public GetPurchaseResult PurchaseResult {
            get { return __purchaseResult; }
            set { Set(() => PurchaseResult, ref __purchaseResult, value); }
        }

        private GetPurchaseResult __purchaseResultOld;
        public GetPurchaseResult PurchaseResultOld {
            get { return __purchaseResultOld; }
            set { Set(() => PurchaseResultOld, ref __purchaseResultOld, value); }
        }

        private List<GetWarehouseLstResult> __warehouseLstResult;
        public List<GetWarehouseLstResult> WarehouseLstResult {
            get { return __warehouseLstResult; }
            set { Set(() => WarehouseLstResult, ref __warehouseLstResult, value); }
        }

        private GetPurchaseDtlResult __purchaseDtlResult;
        public GetPurchaseDtlResult PurchaseDtlResult {
            get { return __purchaseDtlResult; }
            set { Set(() => PurchaseDtlResult, ref __purchaseDtlResult, value); }
        }


        private ObservableCollection<GetPurchaseDtlLstResult> __purchaseDtlLst;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseDtlLst {
            get { return __purchaseDtlLst; }
            set { Set(() => PurchaseDtlLst, ref __purchaseDtlLst, value); }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __purchaseDtlLstOld;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseDtlLstOld {
            get { return __purchaseDtlLstOld; }
            set { Set(() => PurchaseDtlLstOld, ref __purchaseDtlLstOld, value); }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __purchaseConfirmQtyDtlLst;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseConfirmQtyDtlLst {
            get { return __purchaseConfirmQtyDtlLst; }
            set { Set(() => PurchaseConfirmQtyDtlLst, ref __purchaseConfirmQtyDtlLst, value); }
        }

        private ObservableCollection<GetItemLstResult> __itemLst;
        public ObservableCollection<GetItemLstResult> ItemLst {
            get { return __itemLst; }
            set { Set(() => ItemLst, ref __itemLst, value); }
        }

        private Option __selectedVendorName;
        public Option SelectedVendorName {
            get { return this.__selectedVendorName; }
            set {
                Set(() => SelectedVendorName, ref __selectedVendorName, value);
                SelectedVendor = value != null ? value.Key : string.Empty;
            }
        }

        private Option __selectedhouse;
        public Option Selectedhouse {
            get { return this.__selectedhouse; }
            set {
                Set(() => Selectedhouse, ref __selectedhouse, value);
                SelectedWarehouse = value != null ? value.Key : string.Empty;
            }
        }

        private VendorNameSuggestionProvider __vendorNameSuggestionProvider;
        public VendorNameSuggestionProvider VendorNameSuggestionProvider {
            get { return __vendorNameSuggestionProvider; }
            set { Set(() => VendorNameSuggestionProvider, ref __vendorNameSuggestionProvider, value); }
        }

        // preload完data，設置窗口居中
        private bool __isWindowCenterScreen;
        public bool IsWindowCenterScreen {
            get { return __isWindowCenterScreen; }
            set { Set(() => IsWindowCenterScreen, ref __isWindowCenterScreen, value); }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PURCHASEDTL;
            ModuleTitle = "PURCHASEDTL";
            TitleName = Lang.typePURCHASEDTL_Core;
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

            IsVisEditMode = Visibility.Collapsed;
            UcAmountVM.IsShowWin = false;
            UcAmountVM.IsShowStore = true;
            UcAmountVM.IsPopup = false;
            UcAmountVM.IsEnabledwCurrCode = false;
            UcAmountVM.VisCompNo = false;
            UcAmountVM.VisCurrCode = Visibility.Visible;
            UcAmountVM.IsTenk = false;
            UcAmountVM.VisLocationGrp = false;
            UcAmountVM.IsShowAllCurr = false;
            UcAmountVM.wTxtAmount = Lang.wCost;
            UcAmountVM.IsReadOnlywAmount = true;


            UcAgentVM.wIsEnabled = true;
            UcAgentVM.wAgentCodeText = Lang.txtOrderAccount;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;

            UcAgentVM_GusetAccount.wIsEnabled = true;
            UcAgentVM_GusetAccount.wAgentCodeText = Lang.txtGuestAccount;
            UcAgentVM_GusetAccount.IsPopup = false;
            UcAgentVM_GusetAccount.IsShowAgentRemark = false;

            IsVisCustomerOrder = Visibility.Collapsed;
            IsEnableCustomerOrder = false;

            SelectedVendor = "";
            SelectedWarehouse = "";
            SelectedPurchaseType = "";
            SelectedPurchaseStatus = "";

            PurchaseResult = new GetPurchaseResult {
                wLotNo = "",
                wBatchNo = "1",
                wVendorRid = 0,
                wInWarehouseRid = 0,
                wCurrCode = "HKD",
                wCurrRate = 1,
                wCost = 0,
                wType = "",
                wRemarks = "",
                wPurchaseStatus = "OPEN",
                wStatus = 'A',
                wTelephone = "",
                wNotifier = ""
            };

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {

                    var hasError = await LoadDetailData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }

                    CurrentRid = ParamIn.bRowID;
                    IsVisEditMode = Visibility.Visible;
                    IsVisCustomerOrder = Visibility.Visible;
                    IsEnableLotNo = false;
                } else {
                    PurchaseResult.wStatus = 'A';
                }
                // 客户订货 如果「到期日」欄位為空，需要預設日期為 --> 當日+90日
                PurchaseResult.wMaturityDate = string.IsNullOrEmpty(PurchaseResult.wAgentCodeIn) ? null : (PurchaseResult.wPurchaseStatus == "COMPLETE" && (PurchaseResult.wMaturityDate?.Date == null || PurchaseResult.wMaturityDate?.Date.ToString("yyyy-MM-dd") == "0001-01-01")) ? DateTime.Now.AddDays(90) : PurchaseResult.wMaturityDate;

                // 工作日誌
                TaskSheetLstRt.pRelatedRid = PurchaseResult.RowID;
                TaskSheetLstRt.pRelatedType = "ePurchase";
            } else {
                PurchaseResult.wStatus = 'A';
                SelectedPurchaseStatus = PurchaseResult.wPurchaseStatus;
                SelectedStatus = "A";
                LastCurrCode = PurchaseResult.wCurrCode;
                LastFxRate = PurchaseResult.wCurrRate;
                OrgPurchaseStatus = PurchaseResult.wPurchaseStatus;
                OrgCurrCode = PurchaseResult.wCurrCode;
                OrgFxRate = PurchaseResult.wCurrRate;
                IsVisItem = Visibility.Visible;
                IsEnable = true;
                IsAddMode = true;
                IsVisCustomerOrder = Visibility.Visible;
                IsCustomerOrder = false;
                IsEnableCustomerOrder = true;
                IsEnableLotNo = true;
            }

            await this.LoadDropDownData();

            if (VendorLst != null && VendorLst.Count > 0 && !string.IsNullOrEmpty(SelectedVendor)) {
                SelectedVendorName = VendorLst.Where(obj => obj.Key == SelectedVendor).FirstOrDefault();
            }
            if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
            }

            // If Not Current Department Login (Read Only)
            if (ParamIn.bActionType == ActionType.UPDATE && (WarehouseLstResult?.FirstOrDefault(x => x.RowID == Func.ConvertStringToInt64(SelectedWarehouse))?.wDepartmentCode != LoginInfo.wDept)) {
                IsVisItem = Visibility.Collapsed;
                IsEnable = false;
                IsEnableCustomerOrder = false;
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                isReadOnly = true;
                if (PurchaseDtlLst != null && PurchaseDtlLst.Count > 0) {
                    foreach (var item in PurchaseDtlLst) {
                        item.wIsDenyDel = "N";
                        item.wIsEnableConfirmQty = false;
                    }

                }
                if (PurchaseDtlLstOld != null && PurchaseDtlLstOld.Count > 0) {
                    foreach (var item in PurchaseDtlLstOld) {
                        item.wIsDenyDel = "N";
                        item.wIsEnableConfirmQty = false;
                    }

                }
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (WarehouseLstResult.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Any()) {
                    SelectedWarehouse = WarehouseLstResult?.FirstOrDefault(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y')?.RowID.ToString();
                    if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                        Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
                    }
                }

                this.SelectedPurchaseCounter = this.ServiceCounterLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRid.ToString());
            } else {
                this.SelectedPurchaseCounter = this.ServiceCounterLst?.FirstOrDefault(item => item.Key == PurchaseResult.wPurchaseCounterRid?.ToString());
            }

            if (PurchaseResult.wPurchaseStatus.ToString() == "COMPLETE") {
                Set_CommandEnable(CommandLst.DelCommand, false);
            } else {
                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                    (string.Equals(PurchaseResult.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            }

            __original_Status = PurchaseResult.wPurchaseStatus;

            //设置初始数据 check click Esc button 要改成詢問是否跳出
            SetOriginalData();

            this.IsBusy = false;
            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _vendorLst = null;
                ObservableCollection<Option> _warehouselst = null;
                ObservableCollection<Option> _purchaseTypeLst = null;
                ObservableCollection<Option> _purchaseStatusLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _vendorLst = this.LoadVendor(),
                        () => _warehouselst = this.LoadWarehouse(),
                        () => _purchaseTypeLst = this.LoadPurchaseType(),
                        () => _purchaseStatusLst = this.LoadPurchaseStatus(),
                        () => _serviceCounterLst = this.LoadServiceCounter());
                });

                StatusLst = _statusLst;
                VendorLst = _vendorLst;
                WarehouseLst = _warehouselst;
                InWarehouseLst = _warehouselst;
                PurchaseTypeLst = _purchaseTypeLst;
                PurchaseStatusLst = _purchaseStatusLst;
                ServiceCounterLst = _serviceCounterLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }

        }

        private DataList<Option> LoadServiceCounter() {
            var _serviceCounterLst = new DataList<Option>();
            _serviceCounterLst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _serviceCounterLst;
        }

        private async Task<bool> LoadDetailData(long pPurchaseId) {
            bool hasError = false;
            try {
                GetPurchaseRp _purchaseRp = null;
                GetPurchaseDtlLstRp _purchaseDtlLstRp = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                       () => _purchaseRp = this.LoadData(pPurchaseId),
                       () => _purchaseDtlLstRp = this.LoadDtlLstData(pPurchaseId));
                });

                this.LoadDataCallback(_purchaseRp);
                this.LoadDtlLstDataCallback(_purchaseDtlLstRp);

            } catch (Exception e) {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }
            return hasError;
        }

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
            if (OrgCurrCode != UcAmountVM.wCurrCode || OrgFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            } else if (OrgPurchaseStatus != SelectedPurchaseStatus) {
                ShowMessage(DialogType.Caution, Lang.msgPurchaseStatusChanged);
                return;
            }

            GetPurchaseDtlLstResult result = pRecord as GetPurchaseDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = PurchaseResult, bType = isReadOnly ? "Y" : "N", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASEDTL };
            CreatePopup(typeof(PurchaseItemDtlView), "", _param, true, ActionType.UPDATE, true, false);

            this.IsBusy = true;
            await this.LoadDetailData(CurrentRid);
            this.IsBusy = false;
        }

        private ICommand __editSerialGrid;
        public ICommand EditSerialGrid {
            get {
                if (__editSerialGrid == null) {
                    __editSerialGrid = new RelayCommand<object>((param) => EditSerialData(param));
                }
                return __editSerialGrid;
            }
        }

        private async void EditSerialData(object pRecord) {
            GetPurchaseDtlLstResult result = pRecord as GetPurchaseDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.wItemRid, bData = PurchaseResult, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASEDTL };
            CreatePopup(typeof(PurchaseItemSerialLstView), "", _param, true, ActionType.UPDATE, true, false);

            this.IsBusy = true;

            var _rp = await Task.Factory.StartNew(() => this.LoadDtlLstData(CurrentRid));
            this.LoadDtlLstDataCallback(_rp);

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
            if (OrgCurrCode != UcAmountVM.wCurrCode || OrgFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            }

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

        #region Action buttons
        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "COMPLETE":
                    var _oldPurchaseStatus = SelectedPurchaseStatus;
                    SelectedPurchaseStatus = "COMPLETE";
                    if (Before_SaveCommand()) {
                        Set_CommandEnable(CommandLst.Ext1Command, false);
                    } else {
                        SelectedPurchaseStatus = _oldPurchaseStatus;
                    }
                    break;
            }
        }
        #endregion

        private GetPurchaseRp LoadData(long pRowID) {
            try {
                var _rp = __repository.GetPurchase(new GetPurchaseRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                });
                return _rp;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
            return null;
        }

        private void LoadDataCallback(GetPurchaseRp _rp) {
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        GetPurchaseResult[] _lst = _rp.wLst;
                        PurchaseResult = _lst.FirstOrDefault();

                        // Keep the Old result
                        PurchaseResultOld = (GetPurchaseResult)Utils.CloneObject(PurchaseResult);

                        CurrentRid = _lst.FirstOrDefault().RowID;
                        IsAddMode = false;

                        string _lotNo = PurchaseResult.wLotNo;
                        string[] _strArr = _lotNo.Split('-');
                        if (_strArr.Count() > 1) {
                            InputLotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1, _lotNo.Length - _lotNo.IndexOf('-') - 1);
                        }

                        SelectedVendor = PurchaseResult.wVendorRid.ToString();
                        if (VendorLst != null && VendorLst.Count > 0 && !string.IsNullOrEmpty(SelectedVendor)) {
                            SelectedVendorName = VendorLst.Where(obj => obj.Key == SelectedVendor).FirstOrDefault();
                        }
                        SelectedWarehouse = PurchaseResult.wInWarehouseRid.ToString();
                        if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                            Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
                        }

                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = PurchaseResult.wAgentCodeIn;
                        UcAgentVM_GusetAccount.wAgentCodeIn = PurchaseResult.wGuestCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        UcAmountVM.wCurrCode = PurchaseResult.wCurrCode;
                        UcAmountVM.wAmount = PurchaseResult.wCost;
                        SelectedPurchaseType = PurchaseResult.wType;
                        SelectedPurchaseStatus = PurchaseResult.wPurchaseStatus;
                        SelectedStatus = PurchaseResult.wStatus.ToString();

                        LastCurrCode = PurchaseResult.wCurrCode;
                        LastFxRate = PurchaseResult.wCurrRate;
                        OrgPurchaseStatus = PurchaseResult.wPurchaseStatus;
                        OrgCurrCode = PurchaseResult.wCurrCode;
                        OrgFxRate = PurchaseResult.wCurrRate;

                        if (SelectedPurchaseStatus == "OPEN" && SelectedStatus == "A") {
                            IsVisItem = Visibility.Visible;
                            IsEnablePurchaseStatus = false;
                            //IsEnable = true;

                            var uriSourceCP1 = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP1);
                            LabelExt1 = Lang.global_txtComplete;
                            Ext1ActionType = "COMPLETE";
                            Set_CommandVisibilty(CommandLst.Ext1Command);
                            Set_CommandEnable(CommandLst.Ext1Command, true);
                            Set_CommandEnable(CommandLst.AddCommand, true);
                            IsEnable = true;
                            IsEnableCustomerOrder = true;
                        } else {
                            IsVisItem = Visibility.Collapsed;
                            IsEnable = false;
                            IsEnableCustomerOrder = false;
                            //Set_CommandEnable(CommandLst.SaveCommand, false);
                            Set_CommandEnable(CommandLst.AddCommand, false);
                        }

                        // For refresh mode
                        if (isReadOnly) {
                            IsVisItem = Visibility.Collapsed;
                            IsEnable = false;
                            IsEnableCustomerOrder = false;
                            //Set_CommandEnable(CommandLst.SaveCommand, false);
                            Set_CommandEnable(CommandLst.AddCommand, false);
                            Set_CommandEnable(CommandLst.Ext1Command, false);
                        }

                        if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                            IsCustomerOrder = true;
                            //UcAgentVM.wIsEnabled = false;
                        } else {
                            IsCustomerOrder = false;
                        }
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }

        private GetPurchaseDtlLstRp LoadDtlLstData(long pRowID) {
            PurchaseDtlLstOld = new ObservableCollection<GetPurchaseDtlLstResult>();
            if (PurchaseDtlLst != null && PurchaseDtlLst.Count > 0) {
                foreach (GetPurchaseDtlLstResult result in PurchaseDtlLst.ToList()) {
                    GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                    _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);
                    PurchaseDtlLstOld.Add(_rc);
                }
            }
            try {
                GetPurchaseDtlLstRt _rt = new GetPurchaseDtlLstRt() {
                    pPurchaseRid = pRowID,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = 9999,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                return __repository.GetPurchaseDtlLst(_rt);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
            return null;

        }

        private void LoadDtlLstDataCallback(GetPurchaseDtlLstRp _rp) {
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        GetPurchaseDtlLstResult[] _lst = _rp.wLst;

                        if (IsVisItem == Visibility.Visible && SelectedPurchaseStatus == "OPEN") {
                            _rp.wLst.Foreach(fe => fe.wIsDenyDel = "Y");
                        } else {
                            _rp.wLst.Foreach(fe => fe.wIsDenyDel = "N");
                        }

                        _rp.wLst.Foreach(fe => fe.wIsEnableConfirmQty = (fe.wIsSerialItem == 'N' && SelectedPurchaseStatus == "OPEN") ? true : false);
                        _rp.wLst.Foreach(fe => fe.wConfirmQty = (fe.wIsSerialItem == 'Y' ? fe.wSerialItemCount : fe.wStockInQty));

                        if (isReadOnly) {
                            _rp.wLst.Foreach(fe => fe.wIsDenyDel = "N");
                            _rp.wLst.Foreach(fe => fe.wIsEnableConfirmQty = false);
                        }

                        PurchaseDtlLst = new ObservableCollection<GetPurchaseDtlLstResult>(_lst);

                        // Re-Get Current User's Input in UI (Non-Serial Items)
                        if (PurchaseDtlLstOld != null && PurchaseDtlLstOld.Count > 0) {
                            PurchaseDtlLst.Where(p => p.wIsSerialItem != 'Y').ToList().ForEach(fe => fe.wConfirmQty = PurchaseDtlLstOld.Where(o => o.RowID == fe.RowID).Select(s => s.wConfirmQty).FirstOrDefault());
                        }
                        //__UcPagerVM.RecordCount = PurchaseDtlLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;


                        //已到期是當有設定有效期而又過期時, 由系統要自動改其狀態做 "已到期"
                        foreach (var item in PurchaseDtlLst) {
                            if (item?.wValidDate != null && item.wValidDate?.ToString("yyyy-MM-dd") != "0001-01-01" && DateTime.Now.Date.CompareTo(item.wValidDate) > 0) {
                                item.wHandleStatus = "EXPIRE";
                                item.wHandleStatusName = SysInfo.mCRMDBLookup.FirstOrDefault(obj => obj.wType == "PURCHASE_HANDLE_STATUS" && obj.wStatus == 'A' && obj.wCode == "EXPIRE")?.wTitle ?? "";
                            } else {
                                item.wHandleStatusName = SysInfo.mCRMDBLookup.FirstOrDefault(obj => obj.wType == "PURCHASE_HANDLE_STATUS" && obj.wStatus == 'A' && obj.wCode == item.wHandleStatus)?.wTitle ?? "";
                            }
                        }

                    } else {
                        IsAddMode = true;
                        // __UcPagerVM.RecordCount = 0;
                        if (PurchaseDtlLst != null)
                            PurchaseDtlLst.Clear();

                        //__UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            string _msgStr = "";
            PurchaseConfirmQtyDtlLst = null;
            //供應商
            if (SelectedVendorName == null) {
                if (!string.IsNullOrWhiteSpace(VendorName) && VendorLst != null && VendorLst.Count > 0) {
                    if (VendorLst.Count(obj => obj.Title == VendorName) == 0) {
                        VendorName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedVendorName = VendorLst.FirstOrDefault(dl => dl.Title == VendorName);
                    }
                } else if (!string.IsNullOrWhiteSpace(VendorName) && (VendorLst == null || VendorLst.Count == 0)) {
                    VendorName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //入貨倉庫
            if (Selectedhouse == null) {
                if (!string.IsNullOrWhiteSpace(HouseName) && WarehouseLst != null && WarehouseLst.Count > 0) {
                    if (WarehouseLst.Count(obj => obj.Title == HouseName) == 0) {
                        HouseName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wInWarehouse)));
                        return false;
                    } else {
                        Selectedhouse = WarehouseLst.FirstOrDefault(dl => dl.Title == HouseName);
                    }
                } else if (!string.IsNullOrWhiteSpace(HouseName) && (WarehouseLst == null || WarehouseLst.Count == 0)) {
                    HouseName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wInWarehouse)));
                    return false;
                }
            }

            //落單服務櫃台
            if (SelectedPurchaseCounter == null) {
                if (!string.IsNullOrWhiteSpace(PurchaseCounterName)) {
                    SelectedPurchaseCounter = ServiceCounterLst?.FirstOrDefault(item => item.Title == PurchaseCounterName);
                    if (SelectedPurchaseCounter == null) {
                        PurchaseCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.txtPurchaseServiceCounter));
                        return false;
                    }
                }
            }

            if (string.IsNullOrEmpty(InputLotNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wLotNo)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedVendor)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVendorName)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wInWarehouse)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedPurchaseType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wType)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedPurchaseStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPurchaseStatus)));
                return false;
            } else if (IsCustomerOrder && string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtOrderAccount)));
                return false;
            } else if (ParamIn.bActionType == ActionType.UPDATE && PurchaseResultOld != null &&
                                        PurchaseResultOld.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE" &&
                                        (PurchaseDtlLst == null || (PurchaseDtlLst != null && PurchaseDtlLst.Count == 0))) {
                ShowMessage(DialogType.Caution, Lang.msgInvalidData_NoPurchaseDtl_CompleteStatus);
                return false;
            } else if (ParamIn.bActionType == ActionType.UPDATE && PurchaseResultOld != null &&
                PurchaseResultOld.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE" &&
                PurchaseResultOld.wStatus != Convert.ToChar(SelectedStatus) && SelectedStatus == "T") {

                _msgStr = "\r\n" + Lang.wPurchaseStatus + ":" + PurchaseStatusLst.Where(q => q.Key == SelectedPurchaseStatus).FirstOrDefault().Title;
                _msgStr += "\r\n" + Lang.wStatus + ":" + StatusLst.Where(q => q.Key == SelectedStatus).FirstOrDefault().Title;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(_msgStr)));
                return false;
            }

            if (SelectedPurchaseStatus == "OPEN" && ParamIn.bActionType != ActionType.INSERT && PurchaseDtlLst != null) {
                string _msg = "";
                if (!CheckValidItemByUpperBound(ref _msg)) {
                    ShowMessage(DialogType.Caution, _msg);
                    return false;
                }
            }

            if (PurchaseResultOld != null && PurchaseResultOld.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE") {
                string _msg = "";
                if (!CheckValidItem(ref _msg)) {
                    ShowMessage(DialogType.Caution, _msg);
                    return false;
                } else {
                    // add Confirmed List

                    PurchaseConfirmQtyDtlLst = new ObservableCollection<GetPurchaseDtlLstResult>();
                    // remove exist details and would be ordered by next batch no. (means that product does not receive)
                    foreach (GetPurchaseDtlLstResult result in PurchaseDtlLst.ToList()) {
                        GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                        _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);
                        PurchaseConfirmQtyDtlLst.Add(_rc);
                    }

                    PurchaseConfirmQtyDtlLst.Where(q => q.wConfirmQty == 0).ToList().ForEach(fe => { fe.RecordState = "D"; fe.wStockInQty = 0; });

                    // Generate New PO Details
                    foreach (GetPurchaseDtlLstResult result in PurchaseConfirmQtyDtlLst.Where(q => q.wBal > 0).ToList()) {
                        GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                        _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);

                        _rc.RowID = -1;
                        _rc.wPurchaseRid = 0;
                        _rc.wConfirmQty = 0;
                        _rc.wStockInQty = 0;
                        _rc.wQty = result.wBal;
                        _rc.wBal = 0;
                        _rc.RecordState = "I";
                        PurchaseConfirmQtyDtlLst.Add(_rc);
                    }

                    // Update the final Qty in Details   
                    PurchaseConfirmQtyDtlLst.Where(q => q.RowID >= 0 && q.wConfirmQty > 0).ToList().ForEach(fe => { fe.RecordState = "U"; fe.wQty = fe.wConfirmQty; fe.wStockInQty = fe.wConfirmQty; });
                    if (PurchaseConfirmQtyDtlLst != null && PurchaseConfirmQtyDtlLst.Count > 0) {
                        decimal _totalCost = 0;
                        _totalCost = PurchaseConfirmQtyDtlLst.Where(q => q.RecordState == "U" || q.wQty == q.wConfirmQty).Sum(u => u.wUnitCost * u.wQty * u.wCurrRate);
                        UcAmountVM.wAmount = PurchaseResult.wCurrRate == 0 ? 0 : (_totalCost / UcAmountVM.wFxRate);
                    }

                }
            }
            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            try {
                IsBusy = true;
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        IsVisEditMode = Visibility.Visible;
                        Set_CommandEnable(CommandLst.AddCommand, true);

                        await this.LoadDetailData(CurrentRid);

                        if (SelectedPurchaseStatus == "OPEN")
                            UcAgentVM.wIsEnabled = true;
                        else
                            UcAgentVM.wIsEnabled = false;

                        IsEnableLotNo = false;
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
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Purchase Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }
                PurchaseResult.RowID = CurrentRid;
                PurchaseResult.wVendorRid = Convert.ToInt64(SelectedVendor);
                PurchaseResult.wLotNo = SelectedVendor.Substring(0, 2) + SelectedVendor.Substring(SelectedVendor.Length - 4) + "-" + InputLotNo.Replace(" ", "");
                PurchaseResult.wInWarehouseRid = Convert.ToInt64(SelectedWarehouse);
                PurchaseResult.wAgentCodeIn = !IsCustomerOrder && SelectedPurchaseStatus == "OPEN" ? "" : UcAgentVM.wAgentCodeIn ?? "";
                PurchaseResult.wGuestCodeIn = !IsCustomerOrder && SelectedPurchaseStatus == "OPEN" ? "" : UcAgentVM_GusetAccount.wAgentCodeIn ?? "";
                PurchaseResult.wCurrCode = UcAmountVM.wCurrCode;
                PurchaseResult.wCurrRate = UcAmountVM.wFxRate;
                PurchaseResult.wCost = UcAmountVM.wAmount;
                PurchaseResult.wType = SelectedPurchaseType;
                PurchaseResult.wPurchaseStatus = SelectedPurchaseStatus;
                PurchaseResult.wStatus = Convert.ToChar(SelectedStatus);
                PurchaseResult.wUpdBy = (long)base.UpdateUserRid;

                PurchaseResult.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetPurchaseRt _rt = new SetPurchaseRt();
                int _hdrCnt = 1;
                int _count = 1;
                if (PurchaseConfirmQtyDtlLst != null && PurchaseConfirmQtyDtlLst.Count(q => q.RecordState == "I") > 0) {
                    _hdrCnt++;
                }
                GetPurchaseResult[] _lst = new GetPurchaseResult[_hdrCnt];

                _lst[0] = PurchaseResult;

                // Clone Header
                if (_hdrCnt > 1) {
                    _lst[1] = Utils.CastWithPropertyNames<GetPurchaseResult>(PurchaseResult);
                    _lst[1].RowID = 0;
                    _lst[1].wPurchaseStatus = "OPEN";
                    _lst[1].wCrtDt = RollsMary.Share.Utils.Now;
                    _lst[1].wUpdDt = _lst[1].wCrtDt;
                    _lst[1].RecordState = "I";
                    _lst[1].wMaturityDate = DateTime.Now.AddDays(90).Date.Equals(PurchaseResult.wMaturityDate?.Date) ? null : PurchaseResult.wMaturityDate;

                    int _newBatchNo = 1;
                    int.TryParse(_lst[0].wBatchNo.ToString(), out _newBatchNo);
                    _newBatchNo++;

                    _lst[1].wBatchNo = _newBatchNo.ToString();
                    _lst[1].wCost = _lst[1].wCurrRate == 0 ? 0 : ((PurchaseConfirmQtyDtlLst.Where(q => q.RecordState == "I").Sum(u => u.wUnitCost * u.wQty * u.wCurrRate)) / _lst[1].wCurrRate);
                }

                if (PurchaseConfirmQtyDtlLst != null && PurchaseConfirmQtyDtlLst.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseConfirmQtyDtlLst.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseConfirmQtyDtlLst) {
                        if (_rc.RecordState == "U") {
                            _rc.wStockInQty = _rc.wConfirmQty;
                        }
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        //_dtlLst[_count].RecordState = "U";
                        _count++;
                    }

                    _rt.pDtlLst = _dtlLst;
                } else if (PurchaseDtlLst != null && PurchaseDtlLst.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseDtlLst.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseDtlLst) {
                        _rc.wStockInQty = _rc.wConfirmQty;
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        _dtlLst[_count].RecordState = "U";
                        _count++;
                    }
                    _rt.pDtlLst = _dtlLst;
                }

                if (PurchaseResultOld != null && PurchaseResultOld.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE") {
                    _lst[0].wReceiptDate = DateTime.Now.Date;
                }

                _rt.pLst = _lst;

                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                //datime 转string 转到WCF 解决时区
                if (_rt.pLst != null) {
                    foreach (var item in _rt.pLst) {
                        item.wMaturityDt = item.wMaturityDate?.ToString(ConstantString.STR_DATE);
                        item.wCrtDateTime = item.RecordState == "I" ? DateTime.Now.ToString(ConstantString.STR_DATETIME_LONG) : item.wCrtDt.ToString(ConstantString.STR_DATETIME_LONG);
                        item.wUpDateTime = DateTime.Now.ToString(ConstantString.STR_DATETIME_LONG);
                    }
                }

                if (_rt.pDtlLst != null)
                    _rt.pDtlLst.Foreach(item => item.wValidDt = item.wValidDate?.ToString(ConstantString.STR_DATE));

                if (_rt.pLst != null)
                    _rt.pLst.Foreach(item => item.wServiceCounterRid = LoginInfo.wServiceCounterRid);

                SetPurchaseRp _rp = __repository.SetPurchase(_rt);
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                        return false;
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), _rp.msg));
                        return false;
                    }
                } else {
                    if (_rp.wLst?.Length > 0) {
                        PurchaseResult.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = PurchaseResult.RowID;
                        LastCurrCode = PurchaseResult.wCurrCode;
                        LastFxRate = PurchaseResult.wCurrRate;
                        OrgPurchaseStatus = PurchaseResult.wPurchaseStatus;
                        OrgCurrCode = PurchaseResult.wCurrCode;
                        OrgFxRate = PurchaseResult.wCurrRate;

                        // 工作日誌
                        TaskSheetLstRt.pRelatedRid = PurchaseResult.RowID;
                        TaskSheetLstRt.pRelatedType = "ePurchase";

                        //设置初始数据 check click Esc button 要改成詢問是否跳出
                        SetOriginalData();
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        // 工作日誌
                        if (__original_Status == "OPEN" && PurchaseResult.wPurchaseStatus == "COMPLETE") {
                            var _param = new TaskSheetModel() {
                                bRowID = PurchaseResult.RowID,
                                bActionType = ActionType.INSERT,
                                bPageActionType = "ePurchase",
                                bAgentCodeIn = PurchaseResult.wAgentCodeIn.IsNull("0"),
                                pRelatedType = "ePurchase",
                                pRelateAgentCodeIn = PurchaseResult.wAgentCodeIn.IsNull("0")
                            };
                            CreatePopup(typeof(TaskSheetDtlView), string.Empty, _param, true, ActionType.INSERT);
                        }

                        // SMS
                        if (IsCustomerOrder && __original_Status == "OPEN" && PurchaseResult.wPurchaseStatus == "COMPLETE"
                            && __original_Status != PurchaseResult.wPurchaseStatus) {
                            this.SendSMS(PurchaseResult.RowID);
                        }
                        __original_Status = PurchaseResult.wPurchaseStatus;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        #region Send SMS
        private void SendSMS(long pPurchaseRid) {
            if (pPurchaseRid > 0) {
                try {
                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                        bPageActionType = SMSTemplateType.SMS_CRM_INVENTORY_PURCHASE,
                        bRowID = pPurchaseRid,
                        bRefNo = "SMS_CRM_INVENTORY_PURCHASE",
                        bGuid = __nonceGuid
                    }, true);
                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                        bPageActionType = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER,
                        bRowID = pPurchaseRid,
                        bRefNo = "SMS_CRM_PURCHASE_REMINDER",
                        bGuid = __nonceGuid,
                        bMsg = PurchaseResult?.wNotifier,
                        bAgentCodeIn = PurchaseResult.wAgentCodeIn
                    }, true);
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.global_msgErrSMS, ex.Message));
                }
            }
        }
        #endregion

        #region Del Record
        private async Task DelItem(object pRecord) {
            try {
                GetPurchaseDtlLstResult _result = pRecord as GetPurchaseDtlLstResult;
                _result.wUpdBy = (long)base.UpdateUserRid;
                _result.RecordState = "D";

                SetPurchaseDtlRt _setRt = new SetPurchaseDtlRt();
                GetPurchaseDtlResult[] _lst = new GetPurchaseDtlResult[1];
                _lst[0] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_result);
                _setRt.pLst = _lst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.bIp = LoginInfo.wCurrentIp;

                SetPurchaseDtlRp _setRp = await Task.Factory.StartNew(() => __repository.SetPurchaseDtl(_setRt));

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Purchase Details - Delete", ex.Message));
            }
        }

        public override void Run_AddCommand() {
            NewItemDtl();
            base.Run_AddCommand();
        }

        public async override void Run_DelCommand() {
            this.IsBusy = true;
            try {
                PurchaseResult.wUpdBy = (long)base.UpdateUserRid;
                PurchaseResult.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();
                SetPurchaseRt _rt = new SetPurchaseRt();
                int _hdrCnt = 1;
                int _count = 1;
                GetPurchaseResult[] _lst = new GetPurchaseResult[_hdrCnt];
                _lst[0] = PurchaseResult;
                if (PurchaseConfirmQtyDtlLst != null && PurchaseConfirmQtyDtlLst.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseConfirmQtyDtlLst.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseConfirmQtyDtlLst) {
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        _count++;
                    }

                    _rt.pDtlLst = _dtlLst;
                } else if (PurchaseDtlLst != null && PurchaseDtlLst.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseDtlLst.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseDtlLst) {
                        _rc.wStockInQty = _rc.wConfirmQty;
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        _dtlLst[_count].RecordState = "U";
                        _count++;
                    }
                    _rt.pDtlLst = _dtlLst;
                }

                _rt.pLst = _lst;

                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetPurchaseRp _rp = await Task.Factory.StartNew(() => __repository.SetPurchase(_rt));
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        #endregion

        #region UcAmountVM
        private async void __UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                case "wFxRate":
                    if (LastCurrCode != __ucAmountVM.wCurrCode || LastFxRate != __ucAmountVM.wFxRate) {
                        //LoadDtlLstData(CurrentRid);
                        this.IsBusy = true;

                        var _rp = await Task.Factory.StartNew(() => this.LoadDtlLstData(CurrentRid));
                        this.LoadDtlLstDataCallback(_rp);
                        ReCalcCost();

                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> lst = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                    lst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return lst;
        }

        private ObservableCollection<Option> LoadPurchaseType() {
            var lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PURCHASE_TYPE" && (obj.wStatus == 'A' || (!string.IsNullOrEmpty(SelectedPurchaseType) && obj.wCode == SelectedPurchaseType))))
                    lst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return lst;
        }

        private ObservableCollection<Option> LoadVendor() {
            var _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            GetVendorLstRp _rp = __repository.GetVendorLst(new GetVendorLstRt() { pName = "", pTel = "", pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (GetVendorLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedVendor) ? "0" : SelectedVendor)).ToList())
                    _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
            }
            return _lst;
        }

        private ObservableCollection<Option> LoadWarehouse() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };
            WarehouseLstResult = new List<GetWarehouseLstResult>();

            GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
            if (_rp != null && _rp.wLst.Count() > 0) {
                //foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) || (q.wDepartmentCode == LoginInfo.wDept && q.wCounterRid == LoginInfo.wServiceCounterRid)))) {
                // R#53017，開放同部門下的 其他櫃台的倉庫，讓用戶可以為其他服務櫃台旳同事填入資料
                foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) || (q.wDepartmentCode == LoginInfo.wDept)))) {
                    WarehouseLstResult.Add(result);
                    _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
            }
            return _lst;
        }

        private ObservableCollection<Option> LoadPurchaseStatus() {
            ObservableCollection<Option> _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };
            GetProcessLstRp _rp = __repository.GetProcessLst(new GetProcessLstRt() { pScopeType = "STATE", pProcessType = "INVENTORY_PURCHASE", bIp = LoginInfo.wCurrentIp });

            // add current status
            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_PURCHASE") && x.wCode.Equals(SelectedPurchaseStatus)).FirstOrDefault().wTitle, Key = SelectedPurchaseStatus });

            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetProcessLst_InventoryResult result in _rp.wLst.Where(q => q.wPreviousStepValue == SelectedPurchaseStatus).ToList())
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_PURCHASE") && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                }
            }
            return _lst;
        }

        private void ReCalcCost() {
            decimal _amount = 0;
            if (PurchaseDtlLst != null && PurchaseDtlLst.Count() > 0) {
                foreach (GetPurchaseDtlLstResult result in PurchaseDtlLst.ToList()) {
                    _amount += result.wUnitCost * result.wQty * result.wCurrRate;
                }
            }
            UcAmountVM.wAmount = UcAmountVM.wFxRate == 0 ? 0 : (_amount / UcAmountVM.wFxRate);
            LastCurrCode = UcAmountVM.wCurrCode;
            LastFxRate = PurchaseResult.wCurrRate;
        }

        #region ProcessAction
        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    this.IsBusy = true;
                    await DelItem(pParam.bData);
                    await this.LoadDetailData(CurrentRid);
                    this.IsBusy = false;

                    break;
            }
        }
        #endregion

        private bool CheckValidItemByUpperBound(ref string pMsg) {
            bool _rtn;
            _rtn = true;
            pMsg = "";
            foreach (GetPurchaseDtlLstResult result in PurchaseDtlLst) {
                if (result.wQty < result.wConfirmQty) {
                    pMsg = result.wItemName + "\r\n" + string.Format(Lang.msgNotAllowMoreThan, string.Concat(Lang.wConfirmQty), string.Concat(Lang.wQuantity));
                    _rtn = false;
                    break;
                }
            }
            return _rtn;
        }

        private bool CheckValidItem(ref string pMsg) {
            bool _rtn;
            bool _isAllCancel = true;
            _rtn = true;
            pMsg = "";
            foreach (GetPurchaseDtlLstResult result in PurchaseDtlLst) {
                if (result.wQty < result.wConfirmQty) {
                    pMsg = result.wItemName + "\r\n" + string.Format(Lang.msgNotAllowMoreThan, string.Concat(Lang.wConfirmQty), string.Concat(Lang.wQuantity));
                    _rtn = false;
                    break;
                } else if ((result.wQty - result.wConfirmQty) != result.wBal) {
                    pMsg = "System Error, (wQty - wConfirmQty) not match with wBal";
                    _rtn = false;
                    break;
                }

                if (result.wConfirmQty > 0) {
                    _isAllCancel = false;
                }
            }
            if (_isAllCancel && _rtn) {
                pMsg = string.Format(Lang.msgNotAllowAllInZero);
                _rtn = false;
            }
            return _rtn;
        }
        #region private function

        private void _UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (IsCustomerOrder == false && PurchaseResult.wPurchaseStatus == "OPEN") {
                        IsCustomerOrder = true;
                    }

                    this.TaskSheetLstRt.pRelateAgentCodeIn = IsCustomerOrder ? UcAgentVM.wAgentCodeIn.IsNull(string.Empty) : string.Empty;
                    break;
                default:
                    break;
            }
        }
        #endregion

        #region Set/Compare Original Data
        private void SetOriginalData() {
            __originalPurchaseDtlLst = new ObservableCollection<GetPurchaseDtlLstResult>();
            __originalInputLotNo = InputLotNo;
            __originalVendorName = SelectedVendorName?.Key ?? "";
            __originalIsCustomerOrder = IsCustomerOrder;
            __originalUcAgentVMCodeIn = UcAgentVM?.wAgentCodeIn ?? "";
            __originalSelectedhouse = Selectedhouse?.Key ?? "";
            __originalUcAmountVMCurrCode = UcAmountVM?.wCurrCode ?? "";
            __originalUcAmountVMAmount = UcAmountVM?.wAmount ?? 0;
            __originalSelectedPurchaseType = SelectedPurchaseType;
            __originalRemarks = PurchaseResult?.wRemarks ?? "";
            __originalNotifier = PurchaseResult?.wNotifier ?? "";
            __originalTelephone = PurchaseResult?.wTelephone ?? "";
            __originalStoreLocation = PurchaseResult?.wStoreLocation ?? "";
            __originalNoticeRecord = PurchaseResult?.wNoticeRecord ?? "";
            __originalMaturityDate = PurchaseResult?.wMaturityDate;
            if (PurchaseDtlLst != null) {
                foreach (var item in PurchaseDtlLst) {
                    var p = (GetPurchaseDtlLstResult)RollsMary.Share.Utils.CloneObject(item);
                    __originalPurchaseDtlLst.Add(p);
                }
            } else {
                __originalPurchaseDtlLst = new ObservableCollection<GetPurchaseDtlLstResult>();
            }
        }

        private bool CompareOriginalData() {
            if (__originalInputLotNo != InputLotNo)
                return false;
            if (__originalVendorName != (SelectedVendorName?.Key ?? ""))
                return false;
            if (__originalIsCustomerOrder != IsCustomerOrder)
                return false;
            if (__originalUcAgentVMCodeIn != (UcAgentVM?.wAgentCodeIn ?? ""))
                return false;
            if (__originalSelectedhouse != (Selectedhouse?.Key ?? ""))
                return false;
            if (__originalUcAmountVMCurrCode != (UcAmountVM?.wCurrCode ?? ""))
                return false;
            if (__originalUcAmountVMAmount != (UcAmountVM?.wAmount ?? 0))
                return false;
            if (__originalSelectedPurchaseType != SelectedPurchaseType)
                return false;
            if (__originalRemarks != (PurchaseResult?.wRemarks ?? ""))
                return false;
            if (__originalStoreLocation != (PurchaseResult?.wStoreLocation ?? ""))
                return false;
            if (__originalNoticeRecord != (PurchaseResult?.wNoticeRecord ?? ""))
                return false;
            if (__originalMaturityDate != (PurchaseResult?.wMaturityDate))
                return false;
            if (__originalPurchaseDtlLst.Count != (PurchaseDtlLst?.Count() ?? 0))
                return false;
            if (__originalNotifier != (PurchaseResult?.wNotifier ?? ""))
                return false;
            if (__originalTelephone != (PurchaseResult?.wTelephone ?? ""))
                return false;
            if (PurchaseDtlLst != null)
                foreach (var item in PurchaseDtlLst) {
                    foreach (var p in __originalPurchaseDtlLst) {
                        if (item.RowID == p.RowID && (item.wCurrCode != p.wCurrCode || item.wQty != p.wQty || item.wStatus != p.wStatus || item.wUnitCost != p.wUnitCost || item.wConfirmQty != p.wConfirmQty))
                            return false;
                    }
                }
            return true;
        }
        #endregion

    }

}
