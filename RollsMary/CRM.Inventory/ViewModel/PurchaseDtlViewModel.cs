using CRM.Inventory.InventoryService;
using CRM.Inventory.Provider;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.View.Popup;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
            if (_UcAgentVM != null) {
                _UcAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            if (__ucAmountVM != null) {
                __ucAmountVM.PropertyChanged -= __ucAmountVM_PropertyChanged;
                __ucAmountVM.Cleanup();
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
        private DateTime? __originalMaturityDate;
        private ObservableCollection<GetPurchaseDtlLstResult> _originalPurchaseDtlLstData;
        #endregion
        public PurchaseDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                    _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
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
            _param.bData = PurchaseResultData;
            _param.bRowID = CurrentRid;
            _param.bRefNo = SelectedPurchaseStatus;
            _param.bType = isReadOnly ? "Y" : "N";

            CreatePopup(typeof(PurchaseItemDtlView), "", _param, true, ActionType.INSERT, true, false);

            this.IsBusy = true;
            await this.LoadDetailData(CurrentRid);
            this.IsBusy = false;
        }
        #endregion

        private string _InputLotNo;
        public string InputLotNo {
            get { return this._InputLotNo; }
            set { Set(() => InputLotNo, ref _InputLotNo, value); }
        }

        private UcAmountViewModel __ucAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                    __ucAmountVM.PropertyChanged += __ucAmountVM_PropertyChanged;
                }
                return __ucAmountVM;
            }
        }
        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set { Set(() => IsVisEditMode, ref __IsVisEditMode, value); }
        }

        private Visibility __IsVisItem;
        public Visibility IsVisItem {
            get { return __IsVisItem; }
            set { Set(() => IsVisItem, ref __IsVisItem, value); }
        }

        private Visibility __IsVisCustomerOrder;
        public Visibility IsVisCustomerOrder {
            get { return __IsVisCustomerOrder; }
            set { Set(() => IsVisCustomerOrder, ref __IsVisCustomerOrder, value); }
        }

        private bool __IsEnableCustomerOrder;
        public bool IsEnableCustomerOrder {
            get { return this.__IsEnableCustomerOrder; }
            set { Set(() => IsEnableCustomerOrder, ref __IsEnableCustomerOrder, value); }
        }

        private bool _IsCustomerOrder;
        public bool IsCustomerOrder {
            get { return this._IsCustomerOrder; }
            set {
                Set(() => IsCustomerOrder, ref _IsCustomerOrder, value);
                if (!value && PurchaseResultData != null && PurchaseResultData.wMaturityDate != null) {
                    PurchaseResultData.wMaturityDate = null;
                }
                if (SelectedPurchaseStatus == "COMPLETE" && value && PurchaseResultData.wMaturityDate == null)
                    PurchaseResultData.wMaturityDate = Convert.ToDateTime(DateTime.Now.AddDays(90).ToShortDateString());

            }
        }

        private bool __IsEnable;
        public bool IsEnable {
            get { return this.__IsEnable; }
            set { Set(() => IsEnable, ref __IsEnable, value); }
        }

        private bool __IsEnablePurchaseStatus;
        public bool IsEnablePurchaseStatus {
            get { return this.__IsEnablePurchaseStatus; }
            set { Set(() => IsEnablePurchaseStatus, ref __IsEnablePurchaseStatus, value); }
        }

        private bool __IsAddMode;
        public bool IsAddMode {
            get { return this.__IsAddMode; }
            set { Set(() => IsAddMode, ref __IsAddMode, value); }
        }

        private bool __IsEnableLotNo;
        public bool IsEnableLotNo {
            get { return this.__IsEnableLotNo; }
            set { Set(() => IsEnableLotNo, ref __IsEnableLotNo, value); }
        }

        private string __SelectedVendor;
        public string SelectedVendor {
            get { return this.__SelectedVendor; }
            set { Set(() => SelectedVendor, ref __SelectedVendor, value); }
        }

        private ObservableCollection<Option> __VendorLst;
        public ObservableCollection<Option> VendorLst {
            get { return this.__VendorLst; }
            set {
                Set(() => VendorLst, ref __VendorLst, value);
                this.VendorNameSuggestionProvider = new VendorNameSuggestionProvider(value);
            }
        }

        private Provider.WarehouseSuggestionProvider __InWarehouseProvider;
        public Provider.WarehouseSuggestionProvider InWarehouseProvider {
            get { return __InWarehouseProvider; }
            set { Set(() => InWarehouseProvider, ref __InWarehouseProvider, value); }
        }

        private ObservableCollection<Option> __InWarehouseLst;
        public ObservableCollection<Option> InWarehouseLst {
            get { return this.__InWarehouseLst; }
            set {
                Set(() => InWarehouseLst, ref __InWarehouseLst, value);
                if (value != null) {
                    this.InWarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
                }

            }
        }

        private string __SelectedWarehouse;
        public string SelectedWarehouse {
            get { return this.__SelectedWarehouse; }
            set { Set(() => SelectedWarehouse, ref __SelectedWarehouse, value); }
        }
        private ObservableCollection<Option> __WarehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return this.__WarehouseLst; }
            set { Set(() => WarehouseLst, ref __WarehouseLst, value); }
        }

        private string __SelectedPurchaseType;
        public string SelectedPurchaseType {
            get { return this.__SelectedPurchaseType; }
            set { Set(() => SelectedPurchaseType, ref __SelectedPurchaseType, value); }
        }
        private ObservableCollection<Option> __PurchaseTypeLst;
        public ObservableCollection<Option> PurchaseTypeLst {
            get { return this.__PurchaseTypeLst; }
            set { Set(() => PurchaseTypeLst, ref __PurchaseTypeLst, value); }
        }

        private string __SelectedPurchaseStatus;
        public string SelectedPurchaseStatus {
            get { return this.__SelectedPurchaseStatus; }
            set {
                Set(() => SelectedPurchaseStatus, ref __SelectedPurchaseStatus, value);
                if (value == "COMPLETE" && IsCustomerOrder && PurchaseResultData.wMaturityDate == null)
                    PurchaseResultData.wMaturityDate = Convert.ToDateTime(DateTime.Now.AddDays(90).ToShortDateString());
            }
        }
        private ObservableCollection<Option> __PurchaseStatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return this.__PurchaseStatusLst; }
            set { Set(() => PurchaseStatusLst, ref __PurchaseStatusLst, value); }
        }

        private string __SelectedStatus;
        public string SelectedStatus {
            get { return this.__SelectedStatus; }
            set { Set(() => SelectedStatus, ref __SelectedStatus, value); }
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

        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__StatusLst; }
            set { Set(() => StatusLst, ref __StatusLst, value); }
        }

        private long __CurrentRid;
        public long CurrentRid {
            get { return this.__CurrentRid; }
            set { Set(() => CurrentRid, ref __CurrentRid, value); }
        }

        private GetPurchaseResult __PurchaseResultData;
        public GetPurchaseResult PurchaseResultData {
            get { return __PurchaseResultData; }
            set { Set(() => PurchaseResultData, ref __PurchaseResultData, value); }
        }

        private GetPurchaseResult __PurchaseResultOldData;
        public GetPurchaseResult PurchaseResultOldData {
            get { return __PurchaseResultOldData; }
            set { Set(() => PurchaseResultOldData, ref __PurchaseResultOldData, value); }
        }

        private List<GetWarehouseLstResult> __WarehouseLstResultData;
        public List<GetWarehouseLstResult> WarehouseLstResultData {
            get { return __WarehouseLstResultData; }
            set { Set(() => WarehouseLstResultData, ref __WarehouseLstResultData, value); }
        }

        private GetPurchaseDtlResult __PurchaseDtlResultData;
        public GetPurchaseDtlResult PurchaseDtlResultData {
            get { return __PurchaseDtlResultData; }
            set { Set(() => PurchaseDtlResultData, ref __PurchaseDtlResultData, value); }
        }


        private ObservableCollection<GetPurchaseDtlLstResult> __PurchaseDtlLstData;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseDtlLstData {
            get { return __PurchaseDtlLstData; }
            set { Set(() => PurchaseDtlLstData, ref __PurchaseDtlLstData, value); }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __PurchaseDtlLstOldData;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseDtlLstOldData {
            get { return __PurchaseDtlLstOldData; }
            set { Set(() => PurchaseDtlLstOldData, ref __PurchaseDtlLstOldData, value); }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __PurchaseConfirmQtyDtlLstData;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseConfirmQtyDtlLstData {
            get { return __PurchaseConfirmQtyDtlLstData; }
            set { Set(() => PurchaseConfirmQtyDtlLstData, ref __PurchaseConfirmQtyDtlLstData, value); }
        }

        private ObservableCollection<GetItemLstResult> __ItemLstData;
        public ObservableCollection<GetItemLstResult> ItemLstData {
            get { return __ItemLstData; }
            set { Set(() => ItemLstData, ref __ItemLstData, value); }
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

            IsVisCustomerOrder = Visibility.Collapsed;
            IsEnableCustomerOrder = false;

            SelectedVendor = "";
            SelectedWarehouse = "";
            SelectedPurchaseType = "";
            SelectedPurchaseStatus = "";

            PurchaseResultData = new GetPurchaseResult {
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
                wStatus = 'A'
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
                    PurchaseResultData.wStatus = 'A';
                }
            } else {
                PurchaseResultData.wStatus = 'A';
                SelectedPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                SelectedStatus = "A";
                LastCurrCode = PurchaseResultData.wCurrCode;
                LastFxRate = PurchaseResultData.wCurrRate;
                OrgPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                OrgCurrCode = PurchaseResultData.wCurrCode;
                OrgFxRate = PurchaseResultData.wCurrRate;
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
            if (ParamIn.bActionType == ActionType.UPDATE && (WarehouseLstResultData.Where(x => x.RowID == Func.ConvertStringToInt64(SelectedWarehouse))?.FirstOrDefault()?.wDepartmentCode != LoginInfo.wDept)) {
                IsVisItem = Visibility.Collapsed;
                IsEnable = false;
                IsEnableCustomerOrder = false;
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                isReadOnly = true;
                if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count > 0) {
                    foreach (var item in PurchaseDtlLstData) {
                        item.wIsDenyDel = "N";
                        item.wIsEnableConfirmQty = false;
                    }

                }
                if (PurchaseDtlLstOldData != null && PurchaseDtlLstOldData.Count > 0) {
                    foreach (var item in PurchaseDtlLstOldData) {
                        item.wIsDenyDel = "N";
                        item.wIsEnableConfirmQty = false;
                    }

                }
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y').Any()) {
                    SelectedWarehouse = WarehouseLstResultData.Where(x => x.wCounterRid == LoginInfo.wServiceCounterRid && x.wDepartmentCode == LoginInfo.wDept && x.wIsDefault == 'Y')?.FirstOrDefault()?.RowID.ToString();
                    if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                        Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
                    }
                }
            }

            if (PurchaseResultData.wPurchaseStatus.ToString() == "COMPLETE") {
                Set_CommandEnable(CommandLst.DelCommand, false);
            } else {
                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                    (string.Equals(PurchaseResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            }

            __original_Status = PurchaseResultData.wPurchaseStatus;

            //设置初始数据 check click Esc button 要改成詢問是否跳出
            SetOriginalData();

            this.IsBusy = false;
            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _vendorLst = null;
                ObservableCollection<Option> _warehouselst = null;
                ObservableCollection<Option> _purchaseTypeLst = null;
                ObservableCollection<Option> _purchaseStatusLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _vendorLst = this.LoadVendor(),
                        () => _warehouselst = this.LoadWarehouse(),
                        () => _purchaseTypeLst = this.LoadPurchaseType(),
                        () => _purchaseStatusLst = this.LoadPurchaseStatus(),
                        () => _statusLst = this.LoadStatus());
                });

                VendorLst = _vendorLst;
                WarehouseLst = _warehouselst;
                InWarehouseLst = _warehouselst;
                PurchaseTypeLst = _purchaseTypeLst;
                PurchaseStatusLst = _purchaseStatusLst;
                StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }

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
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = PurchaseResultData, bType = isReadOnly ? "Y" : "N", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASEDTL };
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
            ModelBase _param = new ModelBase() { bRowID = result.wItemRid, bData = PurchaseResultData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PURCHASEDTL };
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
                    SelectedPurchaseStatus = "COMPLETE";
                    Set_CommandEnable(CommandLst.Ext1Command, false);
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
                        PurchaseResultData = _lst.FirstOrDefault();

                        // Keep the Old result
                        PurchaseResultOldData = (GetPurchaseResult)RollsMary.Share.Utils.CloneObject(PurchaseResultData);

                        CurrentRid = _lst.FirstOrDefault().RowID;
                        IsAddMode = false;

                        string _lotNo = PurchaseResultData.wLotNo;
                        string[] _strArr = _lotNo.Split('-');
                        if (_strArr.Count() > 1) {
                            InputLotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1, _lotNo.Length - _lotNo.IndexOf('-') - 1);
                        }

                        SelectedVendor = PurchaseResultData.wVendorRid.ToString();
                        if (VendorLst != null && VendorLst.Count > 0 && !string.IsNullOrEmpty(SelectedVendor)) {
                            SelectedVendorName = VendorLst.Where(obj => obj.Key == SelectedVendor).FirstOrDefault();
                        }
                        SelectedWarehouse = PurchaseResultData.wInWarehouseRid.ToString();
                        if (WarehouseLst != null && WarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedWarehouse)) {
                            Selectedhouse = WarehouseLst.Where(obj => obj.Key == SelectedWarehouse).FirstOrDefault();
                        }

                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = PurchaseResultData.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        UcAmountVM.wCurrCode = PurchaseResultData.wCurrCode;
                        UcAmountVM.wAmount = PurchaseResultData.wCost;
                        SelectedPurchaseType = PurchaseResultData.wType;
                        SelectedPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                        SelectedStatus = PurchaseResultData.wStatus.ToString();

                        LastCurrCode = PurchaseResultData.wCurrCode;
                        LastFxRate = PurchaseResultData.wCurrRate;
                        OrgPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                        OrgCurrCode = PurchaseResultData.wCurrCode;
                        OrgFxRate = PurchaseResultData.wCurrRate;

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
                            Set_CommandEnable(CommandLst.SaveCommand, false);
                            Set_CommandEnable(CommandLst.AddCommand, false);
                        }

                        // For refresh mode
                        if (isReadOnly) {
                            IsVisItem = Visibility.Collapsed;
                            IsEnable = false;
                            IsEnableCustomerOrder = false;
                            Set_CommandEnable(CommandLst.SaveCommand, false);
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
            PurchaseDtlLstOldData = new ObservableCollection<GetPurchaseDtlLstResult>();
            if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count > 0) {
                foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData.ToList()) {
                    GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                    _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);
                    PurchaseDtlLstOldData.Add(_rc);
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
                            _rp.wLst.ToList().ForEach(fe => fe.wIsDenyDel = "Y");
                        } else {
                            _rp.wLst.ToList().ForEach(fe => fe.wIsDenyDel = "N");
                        }

                        _rp.wLst.ToList().ForEach(fe => fe.wIsEnableConfirmQty = (fe.wIsSerialItem == 'N' && SelectedPurchaseStatus == "OPEN") ? true : false);
                        _rp.wLst.ToList().ForEach(fe => fe.wConfirmQty = (fe.wIsSerialItem == 'Y' ? fe.wSerialItemCount : fe.wStockInQty));

                        if (isReadOnly) {
                            _rp.wLst.ToList().ForEach(fe => fe.wIsDenyDel = "N");
                            _rp.wLst.ToList().ForEach(fe => fe.wIsEnableConfirmQty = false);
                        }

                        PurchaseDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>(_lst);

                        // Re-Get Current User's Input in UI (Non-Serial Items)
                        if (PurchaseDtlLstOldData != null && PurchaseDtlLstOldData.Count > 0) {
                            PurchaseDtlLstData.Where(p => p.wIsSerialItem != 'Y').ToList().ForEach(fe => fe.wConfirmQty = PurchaseDtlLstOldData.Where(o => o.RowID == fe.RowID).Select(s => s.wConfirmQty).FirstOrDefault());
                        }
                        //__UcPagerVM.RecordCount = PurchaseDtlLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;


                        //已到期是當有設定有效期而又過期時, 由系統要自動改其狀態做 "已到期"
                        foreach (var item in PurchaseDtlLstData) {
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
                        if (PurchaseDtlLstData != null)
                            PurchaseDtlLstData.Clear();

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
            PurchaseConfirmQtyDtlLstData = null;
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
            } else if (ParamIn.bActionType == ActionType.UPDATE && PurchaseResultOldData != null &&
                                        PurchaseResultOldData.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE" &&
                                        (PurchaseDtlLstData == null || (PurchaseDtlLstData != null && PurchaseDtlLstData.Count == 0))) {
                ShowMessage(DialogType.Caution, Lang.msgInvalidData_NoPurchaseDtl_CompleteStatus);
                return false;
            } else if (ParamIn.bActionType == ActionType.UPDATE && PurchaseResultOldData != null &&
                PurchaseResultOldData.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE" &&
                PurchaseResultOldData.wStatus != Convert.ToChar(SelectedStatus) && SelectedStatus == "T") {

                _msgStr = "\r\n" + Lang.wPurchaseStatus + ":" + PurchaseStatusLst.Where(q => q.Key == SelectedPurchaseStatus).FirstOrDefault().Title;
                _msgStr += "\r\n" + Lang.wStatus + ":" + StatusLst.Where(q => q.Key == SelectedStatus).FirstOrDefault().Title;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(_msgStr)));
                return false;
            }

            if (SelectedPurchaseStatus == "OPEN" && ParamIn.bActionType != ActionType.INSERT && PurchaseDtlLstData != null) {
                string _msg = "";
                if (!CheckValidItemByUpperBound(ref _msg)) {
                    ShowMessage(DialogType.Caution, _msg);
                    return false;
                }
            }

            if (PurchaseResultOldData != null && PurchaseResultOldData.wPurchaseStatus != SelectedPurchaseStatus && SelectedPurchaseStatus == "COMPLETE") {
                string _msg = "";
                if (!CheckValidItem(ref _msg)) {
                    ShowMessage(DialogType.Caution, _msg);
                    return false;
                } else {
                    // add Confirmed List

                    PurchaseConfirmQtyDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>();
                    // remove exist details and would be ordered by next batch no. (means that product does not receive)
                    foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData.ToList()) {
                        GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                        _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);
                        PurchaseConfirmQtyDtlLstData.Add(_rc);
                    }

                    PurchaseConfirmQtyDtlLstData.Where(q => q.wConfirmQty == 0).ToList().ForEach(fe => { fe.RecordState = "D"; fe.wStockInQty = 0; });

                    // Generate New PO Details
                    foreach (GetPurchaseDtlLstResult result in PurchaseConfirmQtyDtlLstData.Where(q => q.wBal > 0).ToList()) {
                        GetPurchaseDtlLstResult _rc = new GetPurchaseDtlLstResult();
                        _rc = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(result);

                        _rc.RowID = -1;
                        _rc.wPurchaseRid = 0;
                        _rc.wConfirmQty = 0;
                        _rc.wStockInQty = 0;
                        _rc.wQty = result.wBal;
                        _rc.wBal = 0;
                        _rc.RecordState = "I";
                        PurchaseConfirmQtyDtlLstData.Add(_rc);
                    }

                    // Update the final Qty in Details   
                    PurchaseConfirmQtyDtlLstData.Where(q => q.RowID >= 0 && q.wConfirmQty > 0).ToList().ForEach(fe => { fe.RecordState = "U"; fe.wQty = fe.wConfirmQty; fe.wStockInQty = fe.wConfirmQty; });
                    if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Count > 0) {
                        decimal _totalCost = 0;
                        _totalCost = PurchaseConfirmQtyDtlLstData.Where(q => q.RecordState == "U" || q.wQty == q.wConfirmQty).Sum(u => u.wUnitCost * u.wQty * u.wCurrRate);
                        UcAmountVM.wAmount = PurchaseResultData.wCurrRate == 0 ? 0 : (_totalCost / UcAmountVM.wFxRate);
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
                PurchaseResultData.RowID = CurrentRid;
                PurchaseResultData.wVendorRid = Convert.ToInt64(SelectedVendor);
                PurchaseResultData.wLotNo = SelectedVendor.Substring(0, 2) + SelectedVendor.Substring(SelectedVendor.Length - 4) + "-" + InputLotNo.Replace(" ", "");
                PurchaseResultData.wInWarehouseRid = Convert.ToInt64(SelectedWarehouse);
                PurchaseResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "";
                PurchaseResultData.wCurrCode = UcAmountVM.wCurrCode;
                PurchaseResultData.wCurrRate = UcAmountVM.wFxRate;
                PurchaseResultData.wCost = UcAmountVM.wAmount;
                PurchaseResultData.wType = SelectedPurchaseType;
                PurchaseResultData.wPurchaseStatus = SelectedPurchaseStatus;
                PurchaseResultData.wStatus = Convert.ToChar(SelectedStatus);
                PurchaseResultData.wUpdBy = (long)base.UpdateUserRid;

                PurchaseResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                SetPurchaseRt _rt = new SetPurchaseRt();
                int _hdrCnt = 1;
                int _count = 1;
                if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Count(q => q.RecordState == "I") > 0) {
                    _hdrCnt++;
                }
                GetPurchaseResult[] _lst = new GetPurchaseResult[_hdrCnt];

                _lst[0] = PurchaseResultData;

                // Clone Header
                if (_hdrCnt > 1) {
                    _lst[1] = Utils.CastWithPropertyNames<GetPurchaseResult>(PurchaseResultData);
                    _lst[1].RowID = 0;
                    _lst[1].wPurchaseStatus = "OPEN";
                    _lst[1].wCrtDt = RollsMary.Share.Utils.Now;
                    _lst[1].wUpdDt = _lst[1].wCrtDt;
                    _lst[1].RecordState = "I";

                    int _newBatchNo = 1;
                    int.TryParse(_lst[0].wBatchNo.ToString(), out _newBatchNo);
                    _newBatchNo++;

                    _lst[1].wBatchNo = _newBatchNo.ToString();
                    _lst[1].wCost = _lst[1].wCurrRate == 0 ? 0 : ((PurchaseConfirmQtyDtlLstData.Where(q => q.RecordState == "I").Sum(u => u.wUnitCost * u.wQty * u.wCurrRate)) / _lst[1].wCurrRate);
                }

                if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseConfirmQtyDtlLstData.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseConfirmQtyDtlLstData) {
                        if (_rc.RecordState == "U") {
                            _rc.wStockInQty = _rc.wConfirmQty;
                        }
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        //_dtlLst[_count].RecordState = "U";
                        _count++;
                    }

                    _rt.pDtlLst = _dtlLst;
                } else if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseDtlLstData.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseDtlLstData) {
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
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PurchaseResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = PurchaseResultData.RowID;
                        LastCurrCode = PurchaseResultData.wCurrCode;
                        LastFxRate = PurchaseResultData.wCurrRate;
                        OrgPurchaseStatus = PurchaseResultData.wPurchaseStatus;
                        OrgCurrCode = PurchaseResultData.wCurrCode;
                        OrgFxRate = PurchaseResultData.wCurrRate;
                    }
                    //设置初始数据 check click Esc button 要改成詢問是否跳出
                    SetOriginalData();
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                    if (IsCustomerOrder && __original_Status == "OPEN" && PurchaseResultData.wPurchaseStatus == "COMPLETE"
                        && __original_Status != PurchaseResultData.wPurchaseStatus) {
                        this.SendSMS(PurchaseResultData.RowID);
                    }
                    __original_Status = PurchaseResultData.wPurchaseStatus;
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
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.global_msgErrSMS, ex.Message));
                }
            }
        }
        #endregion

        #region Del Record
        private async void DelItem(object pRecord) {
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
                PurchaseResultData.wUpdBy = (long)base.UpdateUserRid;
                PurchaseResultData.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();
                SetPurchaseRt _rt = new SetPurchaseRt();
                int _hdrCnt = 1;
                int _count = 1;
                GetPurchaseResult[] _lst = new GetPurchaseResult[_hdrCnt];
                _lst[0] = PurchaseResultData;
                if (PurchaseConfirmQtyDtlLstData != null && PurchaseConfirmQtyDtlLstData.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseConfirmQtyDtlLstData.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseConfirmQtyDtlLstData) {
                        _dtlLst[_count] = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(_rc);
                        _count++;
                    }

                    _rt.pDtlLst = _dtlLst;
                } else if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count > 0) {
                    GetPurchaseDtlResult[] _dtlLst = new GetPurchaseDtlResult[PurchaseDtlLstData.Count];
                    _count = 0;
                    foreach (var _rc in PurchaseDtlLstData) {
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

        #region UcPagerVM
        private async void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    //LoadDtlLstData(CurrentRid);
                    this.IsBusy = true;

                    var _rp = await Task.Factory.StartNew(() => this.LoadDtlLstData(CurrentRid));
                    this.LoadDtlLstDataCallback(_rp);

                    this.IsBusy = false;
                    break;
            }
        }
        #endregion
        #region UcAmountVM
        private async void __ucAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
            WarehouseLstResultData = new List<GetWarehouseLstResult>();

            GetWarehouseLstRp _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedWarehouse)) || (q.wDepartmentCode == LoginInfo.wDept && q.wCounterRid == LoginInfo.wServiceCounterRid)))) {
                    WarehouseLstResultData.Add(result);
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
            if (PurchaseDtlLstData != null && PurchaseDtlLstData.Count() > 0) {
                foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData.ToList()) {
                    _amount += result.wUnitCost * result.wQty * result.wCurrRate;
                }
            }
            UcAmountVM.wAmount = UcAmountVM.wFxRate == 0 ? 0 : (_amount / UcAmountVM.wFxRate);
            LastCurrCode = UcAmountVM.wCurrCode;
            LastFxRate = PurchaseResultData.wCurrRate;
        }

        #region ProcessAction
        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    this.IsBusy = true;
                    DelItem(pParam.bData);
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
            foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData) {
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
            foreach (GetPurchaseDtlLstResult result in PurchaseDtlLstData) {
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
                    if (IsCustomerOrder == false && PurchaseResultData.wPurchaseStatus == "OPEN") {
                        IsCustomerOrder = true;
                    }
                    break;
                default:
                    break;
            }
        }
        #endregion

        #region Set/Compare Original Data
        private void SetOriginalData() {
            _originalPurchaseDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>();
            __originalInputLotNo = InputLotNo;
            __originalVendorName = SelectedVendorName?.Key ?? "";
            __originalIsCustomerOrder = IsCustomerOrder;
            __originalUcAgentVMCodeIn = UcAgentVM?.wAgentCodeIn ?? "";
            __originalSelectedhouse = Selectedhouse?.Key ?? "";
            __originalUcAmountVMCurrCode = UcAmountVM?.wCurrCode ?? "";
            __originalUcAmountVMAmount = UcAmountVM?.wAmount ?? 0;
            __originalSelectedPurchaseType = SelectedPurchaseType;
            __originalRemarks = PurchaseResultData?.wRemarks ?? "";
            __originalStoreLocation = PurchaseResultData?.wStoreLocation ?? "";
            __originalNoticeRecord = PurchaseResultData?.wNoticeRecord ?? "";
            __originalMaturityDate = PurchaseResultData?.wMaturityDate;
            if (PurchaseDtlLstData != null) {
                foreach (var item in PurchaseDtlLstData) {
                    var p = (GetPurchaseDtlLstResult)RollsMary.Share.Utils.CloneObject(item);
                    _originalPurchaseDtlLstData.Add(p);
                }
            } else {
                _originalPurchaseDtlLstData = new ObservableCollection<GetPurchaseDtlLstResult>();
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
            if (__originalRemarks != (PurchaseResultData?.wRemarks ?? ""))
                return false;
            if (__originalStoreLocation != (PurchaseResultData?.wStoreLocation ?? ""))
                return false;
            if (__originalNoticeRecord != (PurchaseResultData?.wNoticeRecord ?? ""))
                return false;
            if (__originalMaturityDate != (PurchaseResultData?.wMaturityDate))
                return false;
            if (_originalPurchaseDtlLstData.Count != (PurchaseDtlLstData?.Count() ?? 0))
                return false;
            if (PurchaseDtlLstData != null)
                foreach (var item in PurchaseDtlLstData) {
                    foreach (var p in _originalPurchaseDtlLstData) {
                        if (item.RowID == p.RowID && (item.wCurrCode != p.wCurrCode || item.wQty != p.wQty || item.wStatus != p.wStatus || item.wUnitCost != p.wUnitCost || item.wConfirmQty != p.wConfirmQty))
                            return false;
                    }
                }
            return true;
        }

        #endregion

    }

}
