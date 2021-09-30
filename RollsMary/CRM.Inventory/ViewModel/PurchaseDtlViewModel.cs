using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.Model;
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
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm            
            if (__ucAgentVM != null) {
                __ucAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                __ucAgentVM.Cleanup();
            }

            if (__ucAmountVM != null) {
                __ucAmountVM.PropertyChanged -= UcAmountVM_PropertyChanged;
                __ucAmountVM.Cleanup();
            }

            if (__ucAgentVM_GusetAccount != null) {
                __ucAgentVM_GusetAccount.Cleanup();
            }

            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.Cleanup();
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IInventoryRepository __repository;

        private bool __isReadOnly = false;
        private string __nonceGuid = Guid.NewGuid().ToString();

        private decimal __lastFxRate = 0;
        private string __lastCurrCode = "";

        private bool __oldIsCustomerOrder;
        private decimal __oldFxRate = 0;
        private decimal __oldUcAmountVMAmount;
        private string __oldCurrCode = "";
        private string __oldPurchaseStatus = string.Empty;
        private string __oldPurchaseLotNo;
        private string __oldVendorName;
        private string __oldUcAgentVMCodeIn;
        private string __oldSelectedhouse;
        private string __oldUcAmountVMCurrCode;
        private string __oldSelectedPurchaseType;
        private string __oldRemarks;
        private string __oldStoreLocation;
        private string __oldNoticeRecord;
        private string __oldNotifier;
        private string __oldTelephone;
        private DateTime? __oldMaturityDate;
        private ObservableCollection<GetPurchaseDtlLstResult> __oldPurchaseItemDtlLst;
        #endregion

        #region PROPERTY
        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd) {
                        IncludeTerminate = "I",
                        wIsEnabled = true,
                        IsShowAgentRemark = false,
                        wAgentCodeText = Lang.txtOrderAccount
                    };
                    __ucAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }

                return __ucAgentVM;
            }
        }

        private UcAgentViewModel __ucAgentVM_GusetAccount;
        public UcAgentViewModel UcAgentVM_GusetAccount {
            get {
                return __ucAgentVM_GusetAccount ?? (__ucAgentVM_GusetAccount = new UcAgentViewModel(this.FunctionCd) {
                    IncludeTerminate = "T",
                    wIsEnabled = true,
                    IsPopup = false,
                    IsShowAgentRemark = false,
                    wAgentCodeText = Lang.txtGuestAccount
                });
            }
        }

        private UcAmountViewModel __ucAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel {
                        IsShowWin = false,
                        IsShowStore = true,
                        IsPopup = false,
                        IsEnabledwCurrCode = false,
                        VisCompNo = false,
                        VisCurrCode = Visibility.Visible,
                        IsTenk = false,
                        VisLocationGrp = false,
                        IsShowAllCurr = false,
                        wTxtAmount = Lang.wCost,
                        IsReadOnlywAmount = true
                    };
                    __ucAmountVM.PropertyChanged += UcAmountVM_PropertyChanged;
                }

                return __ucAmountVM;
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get { return __ucTaskSheetLstVM ?? (__ucTaskSheetLstVM = new UcTaskSheetLstViewModel()); }
        }

        private GetPurchaseResult __purchaseResult;
        public GetPurchaseResult PurchaseResult {
            get {
                return __purchaseResult ?? (__purchaseResult = new GetPurchaseResult {
                    wLotNo = string.Empty,
                    wBatchNo = "1",
                    wVendorRid = 0,
                    wInWarehouseRid = 0,
                    wCurrCode = "HKD",
                    wCurrRate = 1,
                    wCost = 0,
                    wType = string.Empty,
                    wRemarks = string.Empty,
                    wPurchaseStatus = "OPEN",
                    wStatus = 'A',
                    wTelephone = string.Empty,
                    wNotifier = string.Empty
                });
            }
            set { Set(() => PurchaseResult, ref __purchaseResult, value); }
        }

        private GetPurchaseResult __oldPurchaseResult;
        public GetPurchaseResult OldPurchaseResult {
            get { return __oldPurchaseResult ?? (__oldPurchaseResult = new GetPurchaseResult()); }
            set { Set(() => OldPurchaseResult, ref __oldPurchaseResult, value); }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __purchaseDtlLst;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseDtlLst {
            get { return __purchaseDtlLst; }
            set { Set(() => PurchaseDtlLst, ref __purchaseDtlLst, value); }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __oldPurchaseDtlLst;
        public ObservableCollection<GetPurchaseDtlLstResult> OldPurchaseDtlLst {
            get { return __oldPurchaseDtlLst; }
            set { Set(() => OldPurchaseDtlLst, ref __oldPurchaseDtlLst, value); }
        }

        private ObservableCollection<GetPurchaseDtlLstResult> __purchaseConfirmQtyDtlLst;
        public ObservableCollection<GetPurchaseDtlLstResult> PurchaseConfirmQtyDtlLst {
            get { return __purchaseConfirmQtyDtlLst; }
            set { Set(() => PurchaseConfirmQtyDtlLst, ref __purchaseConfirmQtyDtlLst, value); }
        }

        private string __purchaseLotNo;
        public string PurchaseLotNo {
            get { return __purchaseLotNo; }
            set { Set(() => PurchaseLotNo, ref __purchaseLotNo, value); }
        }

        private bool __isPurchaseEnable = true;
        public bool IsPurchaseEnable {
            get { return __isPurchaseEnable; }
            set { Set(() => IsPurchaseEnable, ref __isPurchaseEnable, value); }
        }

        // 落單服務櫃台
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

        // 供應商
        private ObservableCollection<Option> __vendorLst;
        public ObservableCollection<Option> VendorLst {
            get { return __vendorLst; }
            set { Set(() => VendorLst, ref __vendorLst, value); }
        }

        private Option __selectedVendor;
        public Option SelectedVendor {
            get { return __selectedVendor; }
            set {
                Set(() => SelectedVendor, ref __selectedVendor, value);
                VendorKey = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __vendorKey;
        public string VendorKey {
            get { return __vendorKey; }
            set { Set(() => VendorKey, ref __vendorKey, value); }
        }

        private string __vendorName;
        public string VendorName {
            get { return __vendorName; }
            set { Set(() => VendorName, ref __vendorName, value); }
        }

        // 入貨倉庫
        private List<GetWarehouseLstResult> __warehouseLstResult;
        public List<GetWarehouseLstResult> WarehouseLstResult {
            get { return __warehouseLstResult; }
            set { Set(() => WarehouseLstResult, ref __warehouseLstResult, value); }
        }

        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return __warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }

        private Option __selectedWareHouse;
        public Option SelectedWareHouse {
            get { return __selectedWareHouse; }
            set {
                Set(() => SelectedWareHouse, ref __selectedWareHouse, value);
                WarehouseKey = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __warehouseKey;
        public string WarehouseKey {
            get { return __warehouseKey; }
            set { Set(() => WarehouseKey, ref __warehouseKey, value); }
        }

        private string __wareHouseName;
        public string WareHouseName {
            get { return __wareHouseName; }
            set { Set(() => WareHouseName, ref __wareHouseName, value); }
        }

        // 種類
        private ObservableCollection<Option> _purchaseTypeLst;
        public ObservableCollection<Option> PurchaseTypeLst {
            get { return _purchaseTypeLst; }
            set { Set(() => PurchaseTypeLst, ref _purchaseTypeLst, value); }
        }

        private string __selectedPurchaseType;
        public string SelectedPurchaseType {
            get { return __selectedPurchaseType; }
            set {
                if (Set(() => SelectedPurchaseType, ref __selectedPurchaseType, value)) {

                    if (!base.IsInitState && value == "BTM") {
                        this.IsCustomerOrder = true;
                    }
                }
            }
        }

        // 採購狀態
        private ObservableCollection<Option> __purchaseStatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return __purchaseStatusLst; }
            set { Set(() => PurchaseStatusLst, ref __purchaseStatusLst, value); }
        }

        private string __selectedPurchaseStatus;
        public string SelectedPurchaseStatus {
            get { return __selectedPurchaseStatus; }
            set {
                Set(() => SelectedPurchaseStatus, ref __selectedPurchaseStatus, value);

                if (IsCustomerOrder && value == "COMPLETE" && PurchaseResult.wMaturityDate == null) {
                    PurchaseResult.wMaturityDate = DateTime.Today.AddDays(90);
                }
            }
        }

        // 客人訂貨
        private bool __isCustomerOrder;
        public bool IsCustomerOrder {
            get { return __isCustomerOrder; }
            set {
                if (Set(() => IsCustomerOrder, ref __isCustomerOrder, value)) {

                    if (value && SelectedPurchaseStatus == "COMPLETE" && PurchaseResult.wMaturityDate == null) {
                        PurchaseResult.wMaturityDate = DateTime.Today.AddDays(90);
                    }

                    if (!value && PurchaseResult != null) {
                        PurchaseResult.wMaturityDate = null;
                    }

                    // OP#25483，如tick客人自訂可以 種類要鎖為BTM訂單
                    if (!base.IsInitState)
                        SelectedPurchaseType = value ? "BTM" : string.Empty;
                }
            }
        }

        // 訂單狀態（有效、中止）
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

        // preload完data，設置窗口居中
        private bool __isWindowCenterScreen;
        public bool IsWindowCenterScreen {
            get { return __isWindowCenterScreen; }
            set { Set(() => IsWindowCenterScreen, ref __isWindowCenterScreen, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editPurchaseDtlCommand;
        public ICommand EditPurchaseDtlCommand {
            get { return __editPurchaseDtlCommand ?? (__editPurchaseDtlCommand = new RelayCommand<GetPurchaseDtlLstResult>(EditPurchaseDtl)); }
        }

        private ICommand __deletePurchaseDtlCommand;
        public ICommand DeletePurchaseDtlCommand {
            get { return __deletePurchaseDtlCommand ?? (__deletePurchaseDtlCommand = new RelayCommand<GetPurchaseDtlLstResult>(DeletePurchaseDtl)); }
        }

        private ICommand __editItemSerialCommand;
        public ICommand EditItemSerialCommand {
            get { return __editItemSerialCommand ?? (__editItemSerialCommand = new RelayCommand<GetPurchaseDtlLstResult>(EditItemSerial)); }
        }
        #endregion

        #region CONSTRUCTOR
        public PurchaseDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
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

            if (ParamIn.bActionType == ActionType.INSERT) {
                SelectedPurchaseStatus = PurchaseResult.wPurchaseStatus;
                SelectedStatus = $"{PurchaseResult.wStatus}";

                __lastCurrCode = PurchaseResult.wCurrCode;
                __lastFxRate = PurchaseResult.wCurrRate;

                __oldCurrCode = PurchaseResult.wCurrCode;
                __oldFxRate = PurchaseResult.wCurrRate;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                if (ParamIn.bRowID > 0) {
                    var hasError = await LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }
                }

                // 客户订货 如果「到期日」欄位為空，需要預設日期為 --> 當日+90日
                PurchaseResult.wMaturityDate = string.IsNullOrEmpty(PurchaseResult.wAgentCodeIn) ? null : (PurchaseResult.wPurchaseStatus == "COMPLETE" && PurchaseResult.wMaturityDate.GetValueOrDefault().ToString("yyyy-MM-dd") == "0001-01-01" ? DateTime.Today.AddDays(90) : PurchaseResult.wMaturityDate);

                // 工作日誌
                UcTaskSheetLstVM.TaskSheetLstRt.pRelatedRid = PurchaseResult.RowID;
                UcTaskSheetLstVM.TaskSheetLstRt.pRelatedType = "ePurchase";
            }

            await this.LoadDropDownData();

            if (VendorLst?.Count > 0 && !string.IsNullOrWhiteSpace(VendorKey)) {
                SelectedVendor = VendorLst.FirstOrDefault(item => item.Key == VendorKey);
            }

            if (WarehouseLst?.Count > 0 && !string.IsNullOrWhiteSpace(WarehouseKey)) {
                SelectedWareHouse = WarehouseLst.FirstOrDefault(item => item.Key == WarehouseKey);
            }

            // If Not Current Department Login (Read Only)
            if (ParamIn.bActionType == ActionType.UPDATE && WarehouseLstResult?.FirstOrDefault(item => item.RowID == WarehouseKey.TryParse<long>() && item.wDepartmentCode == LoginInfo.wDept) == null) {
                __isReadOnly = true;
                IsPurchaseEnable = false;

                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);

                PurchaseDtlLst.Foreach(item => {
                    item.wIsDenyDel = "N";
                    item.wIsEnableConfirmQty = false;
                });

                OldPurchaseDtlLst.Foreach(item => {
                    item.wIsDenyDel = "N";
                    item.wIsEnableConfirmQty = false;
                });
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                // 落單服務櫃檯默認入貨倉庫
                var _counter = WarehouseLstResult?.FirstOrDefault(item => item.wStatus == 'A' && item.wCounterRid == LoginInfo.wServiceCounterRid && item.wDepartmentCode == LoginInfo.wDept && item.wIsDefault == 'Y');

                if (_counter != null) {
                    WarehouseKey = _counter.RowID.ToString();
                    SelectedWareHouse = WarehouseLst?.FirstOrDefault(item => item.Key == WarehouseKey);
                }

                this.SelectedPurchaseCounter = this.ServiceCounterLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRid.ToString());
            } else {
                this.SelectedPurchaseCounter = this.ServiceCounterLst?.FirstOrDefault(item => item.Key == PurchaseResult.wPurchaseCounterRid?.ToString());
            }

            if (PurchaseResult.wPurchaseStatus.ToString() == "COMPLETE") {
                Set_CommandEnable(CommandLst.DelCommand, false);
            } else {
                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && PurchaseResult.wStatus.ToString().ToUpper() == "A");
            }

            __oldPurchaseStatus = PurchaseResult.wPurchaseStatus;

            //设置初始数据 check click Esc button 要改成詢問是否跳出
            KeepOldPurchaseResult();

            this.IsBusy = false;
            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;

            base.IsInitState = false;
        }

        public override bool Before_CloseCommand() {
            IsDirty = !CompareDataChanges();
            bool flag = base.Before_CloseCommand();
            if (!flag) {
                Run_Base_Command(CommandLst.SaveCommand);
                return flag;
            } else {
                return true;
            }
        }

        public override void Run_AddCommand() {
            AddNewPurchaseItem();
        }

        public override bool Before_SaveCommand() {
            //供應商
            if (SelectedVendor == null) {
                if (!string.IsNullOrWhiteSpace(VendorName)) {
                    SelectedVendor = VendorLst?.FirstOrDefault(item => item.IsEnabled && item.Title == VendorName);
                    if (SelectedVendor == null) {
                        VendorName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    }
                }
            }

            //入貨倉庫
            if (SelectedWareHouse == null) {
                if (!string.IsNullOrWhiteSpace(WareHouseName)) {
                    SelectedWareHouse = WarehouseLst?.FirstOrDefault(item => item.IsEnabled && item.Title == WareHouseName);
                    if (SelectedWareHouse == null) {
                        WareHouseName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wInWarehouse));
                        return false;
                    }
                }
            }

            //落單服務櫃台
            if (SelectedPurchaseCounter == null) {
                if (!string.IsNullOrWhiteSpace(PurchaseCounterName)) {
                    SelectedPurchaseCounter = ServiceCounterLst?.FirstOrDefault(item => item.IsEnabled && item.Title == PurchaseCounterName);
                    if (SelectedPurchaseCounter == null) {
                        PurchaseCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.txtPurchaseServiceCounter));
                        return false;
                    }
                }
            }


            if (string.IsNullOrEmpty(PurchaseLotNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wLotNo)));
                return false;
            } else if (string.IsNullOrEmpty(VendorKey)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVendorName)));
                return false;
            } else if (string.IsNullOrEmpty(WarehouseKey)) {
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
            } else if (ParamIn.bActionType == ActionType.UPDATE && OldPurchaseResult?.wPurchaseStatus != "COMPLETE" && SelectedPurchaseStatus == "COMPLETE" && (PurchaseDtlLst?.Count ?? 0) <= 0) {
                ShowMessage(DialogType.Caution, Lang.msgInvalidData_NoPurchaseDtl_CompleteStatus);
                return false;
            } else if (ParamIn.bActionType == ActionType.UPDATE && OldPurchaseResult?.wPurchaseStatus != "COMPLETE" && SelectedPurchaseStatus == "COMPLETE" && OldPurchaseResult?.wStatus != 'T' && SelectedStatus == "T") {
                var _purchaseStatus = $"{Lang.wPurchaseStatus}:{PurchaseStatusLst?.FirstOrDefault(item => item.Key == SelectedPurchaseStatus)?.Title}";
                var _status = $"{Lang.wStatus}:{StatusLst?.FirstOrDefault(item => item.Key == SelectedStatus).Title}";
                ShowMessage(DialogType.Caution, $"{Lang.global_msgInvalidInputData }\r\n{_purchaseStatus }\r\n{_status }");
                return false;
            }

            if (ParamIn.bActionType != ActionType.INSERT && SelectedPurchaseStatus == "OPEN") {
                string _msg = "";
                if (!CheckPurchaseItemConfirmQty(ref _msg)) {
                    ShowMessage(DialogType.Caution, _msg);
                    return false;
                }
            }

            PurchaseConfirmQtyDtlLst = null;
            if (OldPurchaseResult?.wPurchaseStatus != "COMPLETE" && SelectedPurchaseStatus == "COMPLETE") {
                string _msg = "";
                if (!CheckPurchaseItemQty(ref _msg)) {
                    ShowMessage(DialogType.Caution, _msg);
                    return false;
                } else {
                    PurchaseConfirmQtyDtlLst = new ObservableCollection<GetPurchaseDtlLstResult>();
                    // remove exist details and would be ordered by next batch no. (means that product does not receive)
                    PurchaseConfirmQtyDtlLst.AddRange(PurchaseDtlLst?.Select(item => Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(item)));
                    PurchaseConfirmQtyDtlLst.Where(item => item.wConfirmQty == 0).Foreach(fe => { fe.RecordState = "D"; fe.wStockInQty = 0; });

                    // Generate New PO Details
                    PurchaseConfirmQtyDtlLst.AddRange(PurchaseConfirmQtyDtlLst?.Where(item => item.wBal > 0).Select(item => {
                        var _result = Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(item);

                        _result.RowID = -1;
                        _result.wPurchaseRid = 0;
                        _result.wConfirmQty = 0;
                        _result.wStockInQty = 0;
                        _result.wQty = item.wBal;
                        _result.wBal = 0;
                        _result.RecordState = "I";

                        return _result;
                    }).ToArray());

                    // Update the final Qty in Details   
                    PurchaseConfirmQtyDtlLst.Where(item => item.RowID >= 0 && item.wConfirmQty > 0).Foreach(item => { item.RecordState = "U"; item.wQty = item.wConfirmQty; item.wStockInQty = item.wConfirmQty; });

                    var _totalCost = PurchaseConfirmQtyDtlLst.Where(item => item.RecordState == "U" || item.wQty == item.wConfirmQty).Sum(item => item.wUnitCost * item.wQty * item.wCurrRate);
                    UcAmountVM.wAmount = PurchaseResult.wCurrRate == 0 ? 0 : (_totalCost / UcAmountVM.wFxRate);
                }
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            if (!this.IsBusy) {
                this.IsBusy = true;

                if (await SaveResults()) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;

                        Set_CommandEnable(CommandLst.AddCommand, true);

                        this.IsInitState = true;
                        await this.LoadData(PurchaseResult.RowID);
                        this.IsInitState = false;

                        UcAgentVM.wIsEnabled = SelectedPurchaseStatus == "OPEN";
                    } else {
                        Run_CloseCommand();
                    }
                }

                this.IsBusy = false;
            }
        }

        public async override void Run_DelCommand() {
            this.IsBusy = true;
            try {
                PurchaseResult.wUpdBy = (long)base.UpdateUserRid;
                PurchaseResult.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();

                GetPurchaseDtlResult[] _purchaseDtlLst = null;
                if (PurchaseConfirmQtyDtlLst?.Count > 0) {
                    _purchaseDtlLst = PurchaseConfirmQtyDtlLst.Select(item => Utils.CastWithPropertyNames<GetPurchaseDtlResult>(item)).ToArray();

                } else if (PurchaseDtlLst?.Count > 0) {
                    _purchaseDtlLst = PurchaseDtlLst.Select(item => {
                        var _result = Utils.CastWithPropertyNames<GetPurchaseDtlResult>(item);
                        _result.wStockInQty = item.wConfirmQty;
                        _result.RecordState = "U";

                        return _result;
                    }).ToArray();
                }

                var _rt = new SetPurchaseRt {
                    pLst = new[] { PurchaseResult },
                    pDtlLst = _purchaseDtlLst,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.SetPurchase(_rt));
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
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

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

        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    this.IsBusy = true;
                    await DeletePurchaseItem(pParam.bData as GetPurchaseDtlLstResult);

                    this.IsInitState = true;
                    await this.LoadData(PurchaseResult.RowID);
                    this.IsInitState = false;

                    this.IsBusy = false;
                    break;
            }
        }
        #endregion

        #region PROPERTY CHANGE EVENTS
        private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (!IsCustomerOrder && PurchaseResult.wPurchaseStatus == "OPEN") {
                        IsCustomerOrder = true;
                    }

                    UcTaskSheetLstVM.TaskSheetLstRt.pRelateAgentCodeIn = IsCustomerOrder ? UcAgentVM.wAgentCodeIn.IsNull(string.Empty) : string.Empty;
                    break;
                default:
                    break;
            }
        }

        private async void UcAmountVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                case "wFxRate":
                    if (__lastCurrCode != UcAmountVM.wCurrCode || __lastFxRate != UcAmountVM.wFxRate) {
                        this.IsBusy = true;

                        var _rp = await Task.Run(() => this.LoadPurchaseDtlData(PurchaseResult.RowID));
                        this.LoadPurchaseDtlDataCallback(_rp);

                        CalculateCost();

                        this.IsBusy = false;
                    }
                    break;
            }
        }

        private void CalculateCost() {
            var _totalCost = PurchaseDtlLst?.Sum(item => item.wUnitCost * item.wQty * item.wCurrRate) ?? 0;
            UcAmountVM.wAmount = UcAmountVM.wFxRate == 0 ? 0 : (_totalCost / UcAmountVM.wFxRate);

            __lastCurrCode = UcAmountVM.wCurrCode;
            __lastFxRate = PurchaseResult.wCurrRate;
        }
        #endregion

        #region LoadDropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _vendorLst = null;
                ObservableCollection<Option> _warehouselst = null;
                ObservableCollection<Option> _purchaseTypeLst = null;
                ObservableCollection<Option> _purchaseStatusLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;

                await Task.Run(() => {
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
                PurchaseTypeLst = _purchaseTypeLst;
                PurchaseStatusLst = _purchaseStatusLst;
                ServiceCounterLst = _serviceCounterLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }

        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = new ObservableCollection<Option>();

            _lst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "COMMON_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode }));

            return _lst;
        }

        private ObservableCollection<Option> LoadVendor() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };

            var _rt = new GetVendorLstRt() {
                pName = "",
                pTel = "",
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetVendorLst(_rt);

            _lst.AddRange(_rp?.wLst?.Select(item => new Option {
                IsEnabled = item.wStatus == 'A',
                Key = item.RowID.ToString(),
                Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName)
            }));

            return _lst;
        }

        private ObservableCollection<Option> LoadWarehouse() {
            var _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };
            WarehouseLstResult = new List<GetWarehouseLstResult>();

            var _rt = new GetWarehouseLstRt() {
                pRowID = 0,
                pName = "",
                pDepartmentCode = "",
                pCounterRid = 0,
                pIsDefault = ' ',
                pWarehouseRidXML = null,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetWarehouseLst(_rt);

            WarehouseLstResult.AddRange(_rp.wLst);
            // R#53017，開放同部門下的 其他櫃台的倉庫，讓用戶可以為其他服務櫃台旳同事填入資料
            _lst.AddRange(_rp.wLst.Select(item => new Option {
                IsEnabled = item.wStatus == 'A' && item.wDepartmentCode == LoginInfo.wDept,
                Key = item.RowID.ToString(),
                Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName)
            }));

            return _lst;
        }

        private ObservableCollection<Option> LoadPurchaseType() {
            var _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "" } };

            _lst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "PURCHASE_TYPE" && (item.wStatus == 'A' || item.wCode == SelectedPurchaseType)).Select(item => new Option { Title = item.wTitle, Key = item.wCode }));

            return _lst;
        }

        private ObservableCollection<Option> LoadPurchaseStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };

            var _rt = new GetProcessLstRt() {
                pScopeType = "STATE",
                pProcessType = "INVENTORY_PURCHASE",
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetProcessLst(_rt);

            // add current status
            _lst.Add(new Option { Key = SelectedPurchaseStatus, Title = SysInfo.mCRMDBLookup.FirstOrDefault(item => item.wType == "INVENTORY_PURCHASE" && item.wCode == SelectedPurchaseStatus)?.wTitle });

            if (ParamIn.bActionType == ActionType.UPDATE) {
                _lst.AddRange(_rp.wLst?.Where(item => item.wPreviousStepValue == SelectedPurchaseStatus).Select(item => new Option { Key = item.wCurrectStepValue, Title = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "INVENTORY_PURCHASE" && x.wCode == item.wCurrectStepValue)?.wTitle }));
            }

            return _lst;
        }

        private DataList<Option> LoadServiceCounter() {
            var _lst = new DataList<Option>();
            _lst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option {
                IsEnabled = item.wStatus == 'A',
                Key = item.RowID.ToString(),
                Title = item.wCode + " - " + item.wName,
            }));

            return _lst;
        }
        #endregion

        #region Load Data
        private async Task<bool> LoadData(long pPurchaseRid) {
            bool hasError = false;

            try {
                GetPurchaseRp _purchaseRp = null;
                GetPurchaseDtlLstRp _purchaseDtlLstRp = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                       () => _purchaseRp = this.LoadPurchaseData(pPurchaseRid),
                       () => _purchaseDtlLstRp = this.LoadPurchaseDtlData(pPurchaseRid));
                });

                this.LoadPurchaseDataCallback(_purchaseRp);
                this.LoadPurchaseDtlDataCallback(_purchaseDtlLstRp);

            } catch (Exception e) {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typePURCHASEDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }

            return hasError;
        }

        private GetPurchaseRp LoadPurchaseData(long pRowID) {
            var _rt = new GetPurchaseRt() {
                pRowID = pRowID,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetPurchase(_rt);
        }

        private void LoadPurchaseDataCallback(GetPurchaseRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    PurchaseResult = _rp.wLst[0];

                    // Keep the Old result
                    OldPurchaseResult = (GetPurchaseResult)Utils.CloneObject(PurchaseResult);

                    string _lotNo = PurchaseResult.wLotNo;
                    if (_lotNo?.Split('-').Count() > 1) {
                        PurchaseLotNo = _lotNo.Substring(_lotNo.IndexOf('-') + 1, _lotNo.Length - _lotNo.IndexOf('-') - 1);
                    }

                    VendorKey = PurchaseResult.wVendorRid.ToString();
                    if (VendorLst?.Count > 0) {
                        SelectedVendor = VendorLst.FirstOrDefault(item => item.Key == VendorKey);
                    }

                    WarehouseKey = PurchaseResult.wInWarehouseRid.ToString();
                    if (WarehouseLst?.Count > 0) {
                        SelectedWareHouse = WarehouseLst.FirstOrDefault(item => item.Key == WarehouseKey);
                    }

                    UcAgentVM.IncludeTerminate = "Y";
                    UcAgentVM_GusetAccount.IncludeTerminate = "Y";
                    UcAgentVM.wAgentCodeIn = PurchaseResult.wAgentCodeIn;
                    UcAgentVM_GusetAccount.wAgentCodeIn = PurchaseResult.wGuestCodeIn;
                    UcAgentVM.IncludeTerminate = string.Empty;
                    UcAgentVM_GusetAccount.IncludeTerminate = string.Empty;

                    UcAmountVM.wCurrCode = PurchaseResult.wCurrCode;
                    UcAmountVM.wAmount = PurchaseResult.wCost;
                    // 客人訂貨
                    IsCustomerOrder = !string.IsNullOrWhiteSpace(PurchaseResult.wAgentCodeIn);
                    SelectedPurchaseType = PurchaseResult.wType;
                    SelectedPurchaseStatus = PurchaseResult.wPurchaseStatus;
                    SelectedStatus = PurchaseResult.wStatus.ToString();

                    __lastCurrCode = PurchaseResult.wCurrCode;
                    __lastFxRate = PurchaseResult.wCurrRate;
                    __oldCurrCode = PurchaseResult.wCurrCode;
                    __oldFxRate = PurchaseResult.wCurrRate;

                    if (SelectedPurchaseStatus == "OPEN" && SelectedStatus == "A") {
                        var uriSourceCP1 = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP1);
                        LabelExt1 = Lang.global_txtComplete;
                        Ext1ActionType = "COMPLETE";
                        Set_CommandVisibilty(CommandLst.Ext1Command);
                        Set_CommandEnable(CommandLst.Ext1Command, true);
                        Set_CommandEnable(CommandLst.AddCommand, true);
                        IsPurchaseEnable = true;
                    } else {
                        IsPurchaseEnable = false;
                        //Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.AddCommand, false);
                    }

                    // For refresh mode
                    if (__isReadOnly) {
                        IsPurchaseEnable = false;
                        //Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.AddCommand, false);
                        Set_CommandEnable(CommandLst.Ext1Command, false);
                    }


                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
        }

        private GetPurchaseDtlLstRp LoadPurchaseDtlData(long pRowID) {
            OldPurchaseDtlLst = new ObservableCollection<GetPurchaseDtlLstResult>();
            OldPurchaseDtlLst.AddRange(PurchaseDtlLst?.Select(item => Utils.CastWithPropertyNames<GetPurchaseDtlLstResult>(item)));

            var _rt = new GetPurchaseDtlLstRt() {
                pPurchaseRid = pRowID,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetPurchaseDtlLst(_rt);
        }

        private void LoadPurchaseDtlDataCallback(GetPurchaseDtlLstRp _rp) {
            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    // 是否可刪除
                    _rp.wLst.Foreach(item => item.wIsDenyDel = SelectedPurchaseStatus == "OPEN" && SelectedStatus == "A" ? "Y" : "N");
                    // 非條碼產品，可以輸入進貨數量
                    _rp.wLst.Foreach(item => item.wIsEnableConfirmQty = item.wIsSerialItem == 'N' && SelectedPurchaseStatus == "OPEN");
                    // 入庫產品數量
                    _rp.wLst.Foreach(fe => fe.wConfirmQty = fe.wIsSerialItem == 'Y' ? fe.wSerialItemCount : fe.wStockInQty);

                    // 只讀，禁止刪除、輸入數量
                    if (__isReadOnly) {
                        _rp.wLst.Foreach(item => {
                            item.wIsDenyDel = "N";
                            item.wIsEnableConfirmQty = false;
                        });
                    }

                    PurchaseDtlLst = new ObservableCollection<GetPurchaseDtlLstResult>(_rp.wLst);

                    // Re-Get Current User's Input in UI (Non-Serial Items)
                    PurchaseDtlLst?.Where(item => item.wIsSerialItem != 'Y').Where(item => OldPurchaseDtlLst?.FirstOrDefault(x => x.RowID == item.RowID) != null).Foreach(item => item.wConfirmQty = OldPurchaseDtlLst.FirstOrDefault(x => x.RowID == item.RowID).wConfirmQty);

                    //已到期是當有設定有效期而又過期時, 由系統要自動改其狀態做 "已到期"
                    foreach (var item in PurchaseDtlLst) {
                        if (item.wValidDate.GetValueOrDefault().ToString("yyyy-MM-dd") != "0001-01-01" && DateTime.Now.Date.CompareTo(item.wValidDate) > 0) {
                            item.wHandleStatus = "EXPIRE";
                            item.wHandleStatusName = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PURCHASE_HANDLE_STATUS" && x.wStatus == 'A' && x.wCode == "EXPIRE")?.wTitle ?? "";
                        } else {
                            item.wHandleStatusName = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PURCHASE_HANDLE_STATUS" && x.wStatus == 'A' && x.wCode == item.wHandleStatus)?.wTitle ?? "";
                        }
                    }
                } else {
                    PurchaseDtlLst?.Clear();
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }
        #endregion

        #region Event
        private async void EditPurchaseDtl(GetPurchaseDtlLstResult result) {
            if (__oldCurrCode != UcAmountVM.wCurrCode || __oldFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            } else if (OldPurchaseResult.wPurchaseStatus != SelectedPurchaseStatus) {
                ShowMessage(DialogType.Caution, Lang.msgPurchaseStatusChanged);
                return;
            }

            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = PurchaseResult,
                bType = __isReadOnly ? "Y" : "N",
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.PURCHASEDTL
            };
            CreatePopup(typeof(PurchaseItemDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.IsBusy = true;

            this.IsInitState = true;
            await this.LoadData(PurchaseResult.RowID);
            this.IsInitState = false;

            this.IsBusy = false;
        }

        private async void EditItemSerial(GetPurchaseDtlLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.wItemRid,
                bData = PurchaseResult,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.PURCHASEDTL
            };
            CreatePopup(typeof(PurchaseItemSerialLstView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.IsBusy = true;
            var _rp = await Task.Run(() => this.LoadPurchaseDtlData(PurchaseResult.RowID));
            this.LoadPurchaseDtlDataCallback(_rp);

            this.IsBusy = false;
        }

        private void DeletePurchaseDtl(GetPurchaseDtlLstResult result) {
            if (__oldCurrCode != UcAmountVM.wCurrCode || __oldFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            }

            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void AddNewPurchaseItem() {
            if (__oldCurrCode != UcAmountVM.wCurrCode || __oldFxRate != UcAmountVM.wFxRate) {
                ShowMessage(DialogType.Caution, Lang.msgCurrencyChanged);
                return;
            } else if (OldPurchaseResult?.wPurchaseStatus != SelectedPurchaseStatus) {
                ShowMessage(DialogType.Caution, Lang.msgPurchaseStatusChanged);
                return;
            }

            var _param = new ModelBase() {
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.PURCHASEDTL,
                bPageActionType = "PurchaseItemDetail",
                bData = PurchaseResult,
                bRowID = PurchaseResult.RowID,
                bRefNo = SelectedPurchaseStatus,
                bType = __isReadOnly ? "Y" : "N"
            };


            CreatePopup(typeof(PurchaseItemDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

            this.IsBusy = true;

            this.IsInitState = true;
            await this.LoadData(PurchaseResult.RowID);
            this.IsInitState = false;

            this.IsBusy = false;
        }

        private async Task<bool> SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Purchase Details - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }

                PurchaseResult.wVendorRid = VendorKey.TryParse<long>();
                PurchaseResult.wLotNo = VendorKey.Substring(0, 2) + VendorKey.Substring(VendorKey.Length - 4) + "-" + PurchaseLotNo.Replace(" ", "");
                PurchaseResult.wInWarehouseRid = WarehouseKey.TryParse<long>();
                PurchaseResult.wAgentCodeIn = !IsCustomerOrder && SelectedPurchaseStatus == "OPEN" ? "" : UcAgentVM.wAgentCodeIn ?? "";
                PurchaseResult.wGuestCodeIn = !IsCustomerOrder && SelectedPurchaseStatus == "OPEN" ? "" : UcAgentVM_GusetAccount.wAgentCodeIn ?? "";
                PurchaseResult.wCurrCode = UcAmountVM.wCurrCode;
                PurchaseResult.wCurrRate = UcAmountVM.wFxRate;
                PurchaseResult.wCost = UcAmountVM.wAmount;
                PurchaseResult.wType = SelectedPurchaseType;
                PurchaseResult.wPurchaseStatus = SelectedPurchaseStatus;
                PurchaseResult.wStatus = SelectedStatus.IsNull(" ")[0];
                PurchaseResult.wUpdBy = (long)base.UpdateUserRid;
                PurchaseResult.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                var _lst = new List<GetPurchaseResult> { PurchaseResult };
                var _dtlLst = new List<GetPurchaseDtlResult> { };

                // 是否要生成一個新的批量號（部份到貨，部份沒到）
                // 同一個批次，新的批量
                // Clone Header
                if (PurchaseConfirmQtyDtlLst?.Count(item => item.RecordState == "I") > 0) {
                    var _result = Utils.CastWithPropertyNames<GetPurchaseResult>(PurchaseResult);
                    _result.RowID = 0;
                    _result.wPurchaseStatus = "OPEN";
                    _result.wCrtDt = RollsMary.Share.Utils.Now;
                    _result.wUpdDt = _result.wCrtDt;
                    _result.RecordState = "I";
                    _result.wMaturityDate = DateTime.Today.AddDays(90).Date.Equals(PurchaseResult.wMaturityDate?.Date) ? null : PurchaseResult.wMaturityDate;
                    _result.wBatchNo = (_lst[0].wBatchNo.TryParse<int>() + 1).ToString();
                    _result.wCost = _result.wCurrRate == 0 ? 0 : ((PurchaseConfirmQtyDtlLst.Where(item => item.RecordState == "I").Sum(item => item.wUnitCost * item.wQty * item.wCurrRate)) / _result.wCurrRate);

                    _lst.Add(_result);
                }

                // 採購物品
                if (PurchaseConfirmQtyDtlLst?.Count > 0) {
                    _dtlLst.AddRange(PurchaseConfirmQtyDtlLst.Select(item => {
                        if (item.RecordState == "U") {
                            item.wStockInQty = item.wConfirmQty;
                        }

                        return Utils.CastWithPropertyNames<GetPurchaseDtlResult>(item);
                    }));
                } else if (PurchaseDtlLst?.Count > 0) {
                    _dtlLst.AddRange(PurchaseDtlLst.Select(item => {
                        item.wStockInQty = item.wConfirmQty;
                        return Utils.CastWithPropertyNames<GetPurchaseDtlResult>(item);
                    }).Foreach(item => item.RecordState = "U"));
                }

                if (OldPurchaseResult?.wPurchaseStatus != "COMPLETE" && SelectedPurchaseStatus == "COMPLETE") {
                    _lst[0].wReceiptDate = DateTime.Now.Date;
                }

                //datime 转string 转到WCF 解决时区
                _lst.Foreach(item => {
                    item.wMaturityDt = item.wMaturityDate?.ToString(ConstantString.STR_DATE);
                    item.wCrtDateTime = item.RecordState == "I" ? DateTime.Now.ToString(ConstantString.STR_DATETIME_LONG) : item.wCrtDt.ToString(ConstantString.STR_DATETIME_LONG);
                    item.wUpDateTime = DateTime.Now.ToString(ConstantString.STR_DATETIME_LONG);
                });

                _dtlLst.Foreach(item => item.wValidDt = item.wValidDate?.ToString(ConstantString.STR_DATE));

                // 登錄服務櫃檯
                _lst.Foreach(item => item.wServiceCounterRid = LoginInfo.wServiceCounterRid);

                var _rt = new SetPurchaseRt {
                    pLst = _lst.ToArray(),
                    pDtlLst = _dtlLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.SetPurchase(_rt));
                if (_rp.msg != "OK") {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), _rp.msg));
                    }

                    return false;
                } else {
                    if (_rp.wLst?.Length > 0) {
                        PurchaseResult.RowID = _rp.wLst.FirstOrDefault().RowID;

                        __lastCurrCode = PurchaseResult.wCurrCode;
                        __lastFxRate = PurchaseResult.wCurrRate;
                        __oldCurrCode = PurchaseResult.wCurrCode;
                        __oldFxRate = PurchaseResult.wCurrRate;

                        // 工作日誌
                        UcTaskSheetLstVM.TaskSheetLstRt.pRelatedRid = PurchaseResult.RowID;
                        UcTaskSheetLstVM.TaskSheetLstRt.pRelatedType = "ePurchase";

                        //设置初始数据 check click Esc button 要改成詢問是否跳出
                        KeepOldPurchaseResult();
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        // 工作日誌
                        if (__oldPurchaseStatus == "OPEN" && PurchaseResult.wPurchaseStatus == "COMPLETE") {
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
                        if (IsCustomerOrder && __oldPurchaseStatus == "OPEN" && PurchaseResult.wPurchaseStatus == "COMPLETE") {
                            this.SendSMS(PurchaseResult.RowID);
                        }

                        __oldPurchaseStatus = PurchaseResult.wPurchaseStatus;
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details", ParamIn.bActionType.ToString(), e.Message));
                return false;
            }

            return true;
        }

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

                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.global_msgErrSMS, e.Message));
                }
            }
        }

        private async Task DeletePurchaseItem(GetPurchaseDtlLstResult result) {
            try {
                result.wUpdBy = (long)base.UpdateUserRid;
                result.RecordState = "D";

                var _rt = new SetPurchaseDtlRt {
                    pLst = new[] { Utils.CastWithPropertyNames<GetPurchaseDtlResult>(result) },
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.SetPurchaseDtl(_rt));

                if (_rp?.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase Details - Delete", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Purchase Details - Delete", e.Message));
            }
        }

        private void KeepOldPurchaseResult() {
            __oldPurchaseLotNo = PurchaseLotNo;
            __oldVendorName = SelectedVendor?.Key ?? "";
            __oldIsCustomerOrder = IsCustomerOrder;
            __oldUcAgentVMCodeIn = UcAgentVM?.wAgentCodeIn ?? "";
            __oldSelectedhouse = SelectedWareHouse?.Key ?? "";
            __oldUcAmountVMCurrCode = UcAmountVM?.wCurrCode ?? "";
            __oldUcAmountVMAmount = UcAmountVM?.wAmount ?? 0;
            __oldSelectedPurchaseType = SelectedPurchaseType;
            __oldRemarks = PurchaseResult?.wRemarks ?? "";
            __oldNotifier = PurchaseResult?.wNotifier ?? "";
            __oldTelephone = PurchaseResult?.wTelephone ?? "";
            __oldStoreLocation = PurchaseResult?.wStoreLocation ?? "";
            __oldNoticeRecord = PurchaseResult?.wNoticeRecord ?? "";
            __oldMaturityDate = PurchaseResult?.wMaturityDate;

            __oldPurchaseItemDtlLst = new ObservableCollection<GetPurchaseDtlLstResult>();
            __oldPurchaseItemDtlLst.AddRange(PurchaseDtlLst?.Select(item => (GetPurchaseDtlLstResult)Utils.CloneObject(item)));
        }
        #endregion

        #region VALIDATE AND COMPARE
        private bool CheckPurchaseItemConfirmQty(ref string pMsg) {
            bool _result = true;

            var _item = PurchaseDtlLst?.FirstOrDefault(item => item.wQty < item.wConfirmQty);

            if (_item != null) {
                pMsg = _item.wItemName + "\r\n" + string.Format(Lang.msgNotAllowMoreThan, Lang.wConfirmQty, Lang.wQuantity);
                _result = false;
            }

            return _result;
        }

        private bool CheckPurchaseItemQty(ref string pMsg) {
            bool _result = true;

            if (_result) {
                var _item = PurchaseDtlLst?.FirstOrDefault(item => item.wQty < item.wConfirmQty);
                if (_item != null) {
                    pMsg = _item.wItemName + "\r\n" + string.Format(Lang.msgNotAllowMoreThan, string.Concat(Lang.wConfirmQty), string.Concat(Lang.wQuantity));
                    _result = false;
                }
            }

            if (_result) {
                var _item = PurchaseDtlLst?.FirstOrDefault(item => (item.wQty - item.wConfirmQty) != item.wBal);
                if (_item != null) {
                    pMsg = "System Error, (wQty - wConfirmQty) not match with wBal";
                    _result = false;
                }
            }

            if (_result) {
                if ((PurchaseDtlLst?.Count(item => item.wConfirmQty > 0) ?? 0) <= 0) {
                    pMsg = string.Format(Lang.msgNotAllowAllInZero);
                    _result = false;
                }
            }

            return _result;
        }

        private bool CompareDataChanges() {
            if (__oldPurchaseLotNo != PurchaseLotNo)
                return false;
            if (__oldVendorName != (SelectedVendor?.Key ?? ""))
                return false;
            if (__oldIsCustomerOrder != IsCustomerOrder)
                return false;
            if (__oldUcAgentVMCodeIn != (UcAgentVM.wAgentCodeIn ?? ""))
                return false;
            if (__oldSelectedhouse != (WarehouseKey ?? ""))
                return false;
            if (__oldUcAmountVMCurrCode != (UcAmountVM.wCurrCode ?? ""))
                return false;
            if (__oldUcAmountVMAmount != UcAmountVM.wAmount)
                return false;
            if (__oldSelectedPurchaseType != SelectedPurchaseType)
                return false;
            if (__oldRemarks != (PurchaseResult?.wRemarks ?? ""))
                return false;
            if (__oldStoreLocation != (PurchaseResult?.wStoreLocation ?? ""))
                return false;
            if (__oldNoticeRecord != (PurchaseResult?.wNoticeRecord ?? ""))
                return false;
            if (__oldMaturityDate != (PurchaseResult?.wMaturityDate))
                return false;
            if (__oldPurchaseItemDtlLst.Count != (PurchaseDtlLst?.Count() ?? 0))
                return false;
            if (__oldNotifier != (PurchaseResult?.wNotifier ?? ""))
                return false;
            if (__oldTelephone != (PurchaseResult?.wTelephone ?? ""))
                return false;
            if (PurchaseDtlLst != null)
                foreach (var item in PurchaseDtlLst) {
                    foreach (var p in __oldPurchaseItemDtlLst) {
                        if (item.RowID == p.RowID && (item.wCurrCode != p.wCurrCode || item.wQty != p.wQty || item.wStatus != p.wStatus || item.wUnitCost != p.wUnitCost || item.wConfirmQty != p.wConfirmQty))
                            return false;
                    }
                }
            return true;
        }
        #endregion
    }
}