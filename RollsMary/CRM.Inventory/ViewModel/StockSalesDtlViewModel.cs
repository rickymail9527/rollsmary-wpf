using CRM.Inventory.InventoryService;
using CRM.Inventory.Provider;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.Global.Constants;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;


//using CRM.Share.Global.Constants;

namespace CRM.Inventory.ViewModel {

    /// <summary>
    /// CRM > 庫存 > 銷售管理 > 貨品銷售記錄 
    /// </summary>
    public class StockSalesDtlViewModel : ViewModelBase {
        #region Clean up
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //if (__UcPagerVM != null) {
            //    __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            //    __UcPagerVM.Cleanup();
            //}
            if (__ucAgentVM != null) {
                __ucAgentVM.Reset();
                __ucAgentVM = null;
            }
            if (__ucAgentVM_Recipient != null) {
                __ucAgentVM_Recipient.Reset();
                __ucAgentVM_Recipient = null;
            }

            if (__stockSalesDtlLst != null) {
                __stockSalesDtlLst.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockSalesDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository __repository;
        private string __lastWarehouse = string.Empty;
        private bool __isUpdateGrid = false;
        private bool __isReloadGrid = false;
        private bool __isReadOnly = false;
        private bool __isFirstLoad;
        private bool __isClickComplete;
        GetItemCategoryLstResult[] __itemCategoryLstResult_Pickup = null;
        GetProcessLstRp SalesStatusLstRp = null;
        #endregion original private properties

        #region original data
        private GetStockSalesResult __originalStockSalesResultData;
        private ObservableCollection<GetStockSalesDtlLstResult> __originalStockSalesDtlLstData;
        private DataList<GetStockSalesItemLstResult> __originalStockSalesItemLstTmp = new DataList<GetStockSalesItemLstResult>();
        private string __originalSelectedCancelReasonCd;
        private string __originalServiceStrCounterName;
        private string __originalSelectedSalesType;
        private string __originalHouseName;
        private string __originalSelectedPaymentMethod;
        private string __originalSelectedGiftReasonCd;
        private string __originalDepartmentName;
        private string __originalcmbStaffText;
        private string __originalSelectedCategory_Pickup;
        private string __originalSelectedItem_Pickup;
        private string __originalInputBarcode;
        private string __originalInputSerialNo;
        private string __originalSelectedCategory;
        private string __originalSelectedItem;
        private string __originalUcAgentVM_RecipientCodeIn;
        private string __origianlUcAgentVMCodeIn;
        private string __origianStatus;
        #endregion

        public StockSalesDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
            SelectLotNoLstTemp = new List<GetStockSalesDtlLstResult>();
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel __ucAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (__ucAgentVM == null) {
                    __ucAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.IncludeTerminate = "I";

                }
                return __ucAgentVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel __ucAgentVM_Recipient;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM_Recipient {
            get {

                if (__ucAgentVM_Recipient == null) {
                    __ucAgentVM_Recipient = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM_Recipient.IncludeTerminate = "I";
                }
                return __ucAgentVM_Recipient;
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __cancelReasonLst;
        public ObservableCollection<Option> CancelReasonLst {
            get { return this.__cancelReasonLst; }
            set { Set(() => CancelReasonLst, ref __cancelReasonLst, value); }
        }

        private ObservableCollection<Option> __serviceCountLst;

        public ObservableCollection<Option> ServiceCountLst {
            get { return this.__serviceCountLst; }
            set { Set(() => ServiceCountLst, ref __serviceCountLst, value); }
        }

        private string __selectedServiceCounter;

        public string SelectedServiceCounter {
            get { return this.__selectedServiceCounter; }
            set { Set(() => SelectedServiceCounter, ref __selectedServiceCounter, value); }
        }

        private Option __selectedServiceStrCounter;

        public Option SelectedServiceStrCounter {
            get {
                return __selectedServiceStrCounter;
            }
            set {
                Set(() => SelectedServiceStrCounter, ref __selectedServiceStrCounter, value);
                SelectedServiceCounter = value != null ? value.Key : string.Empty;
            }
        }

        private bool __isServiceCounterEnable = true;

        public bool IsServiceCounterEnable {
            get { return this.__isServiceCounterEnable; }
            set { Set(() => IsServiceCounterEnable, ref __isServiceCounterEnable, value); }
        }

        private Option __selectedCompNo;
        public Option SelectedCompNo {
            get { return this.__selectedCompNo; }
            set {
                Set(() => SelectedCompNo, ref __selectedCompNo, value);
                SelectedDebitCompNo = value != null ? Convert.ToInt32(value.Key) : 0;
            }
        }

        private ObservableCollection<Option> __compNoLst;
        public ObservableCollection<Option> CompNoLst {
            get { return this.__compNoLst; }
            set { Set(() => CompNoLst, ref __compNoLst, value); }
        }

        private int __selectedDebitCompNo;
        public int SelectedDebitCompNo {
            get { return this.__selectedDebitCompNo; }
            set { Set(() => SelectedDebitCompNo, ref __selectedDebitCompNo, value); }
        }

        private Option __selectedDepartment;

        public Option SelectedDepartment {
            get { return __selectedDepartment; }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                wDepartment = value != null ? value.Key : string.Empty;
            }
        }

        private Provider.WarehouseSuggestionProvider __outWarehouseProvider;
        public Provider.WarehouseSuggestionProvider OutWarehouseProvider {
            get { return __outWarehouseProvider; }
            set { Set(() => OutWarehouseProvider, ref __outWarehouseProvider, value); }
        }

        private ObservableCollection<Option> __outWarehouseLst;
        public ObservableCollection<Option> OutWarehouseLst {
            get { return this.__outWarehouseLst; }
            set {
                Set(() => OutWarehouseLst, ref __outWarehouseLst, value);
                if (value != null) {
                    this.OutWarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
                }
            }
        }

        private List<GetWarehouseLstResult> __warehouseLstResult;
        public List<GetWarehouseLstResult> WarehouseLstResult {
            get { return __warehouseLstResult; }
            set { Set(() => WarehouseLstResult, ref __warehouseLstResult, value); }
        }

        private CompNoSuggestionProvider __compNoSuggestionProvider;
        public CompNoSuggestionProvider CompNoSuggestionProvider {
            get { return __compNoSuggestionProvider ?? (__compNoSuggestionProvider = new CompNoSuggestionProvider()); }
        }

        private DepartmentSuggestionProvider __departmentSuggestionProvider;
        public DepartmentSuggestionProvider DepartmentSuggestionProvider {
            get { return __departmentSuggestionProvider ?? (__departmentSuggestionProvider = new DepartmentSuggestionProvider()); }
        }

        private ServiceCounterSuggestionProvider __serviceCounterSuggestionProvider;
        public ServiceCounterSuggestionProvider ServiceCounterSuggestionProvider {
            get { return __serviceCounterSuggestionProvider ?? (__serviceCounterSuggestionProvider = new ServiceCounterSuggestionProvider()); }
        }

        private Visibility __isBTM;
        public Visibility IsBTM {
            get { return __isBTM; }
            set { Set(() => IsBTM, ref __isBTM, value); }
        }

        #region Command
        private ICommand __pickupAllCmd;
        public ICommand PickupAllCmd {
            get {
                if (__pickupAllCmd == null) {
                    __pickupAllCmd = new RelayCommand(() => PickupAll());
                }
                return __pickupAllCmd;
            }
        }

        private ICommand __pickupLotNoCmd;
        public ICommand PickupLotNoCmd {
            get {
                if (__pickupLotNoCmd == null) {
                    __pickupLotNoCmd = new RelayCommand(() => PickupLotNo());
                }
                return __pickupLotNoCmd;
            }
        }

        private ICommand __pickupSelectedCmd;
        public ICommand PickupSelectedCmd {
            get {
                if (__pickupSelectedCmd == null) {
                    __pickupSelectedCmd = new RelayCommand(() => PickupSelected());
                }
                return __pickupSelectedCmd;
            }
        }

        private ICommand __newDtlCmd;
        public ICommand NewDtlCmd {
            get {
                if (__newDtlCmd == null) {
                    __newDtlCmd = new RelayCommand(() => NewItemDtl());
                }
                return __newDtlCmd;
            }
        }

        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_selectionChangedCommand == null) {
                    _selectionChangedCommand = new RelayCommand<object>((param) => LoadPurchase(param));
                }
                return _selectionChangedCommand;
            }
        }

        private ICommand __isSelect;
        public ICommand IsSelect {
            get { return __isSelect ?? (__isSelect = new RelayCommand<object>((param) => SelectedData(param))); }
        }

        private ICommand __okCommand;
        public ICommand OKCommand {
            get { return __okCommand ?? (__okCommand = new RelayCommand<object>((param) => OkCommand(param))); }
        }

        private string __wStaff;

        public string wStaff {
            get { return this.__wStaff; }
            set { Set(() => wStaff, ref __wStaff, value); }
        }

        private string __wStaffName;

        public string wStaffName {
            get { return this.__wStaffName; }
            set { Set(() => wStaffName, ref __wStaffName, value); }
        }

        private string __wDepartment;

        public string wDepartment {
            get { return this.__wDepartment; }
            set {
                if (__wDepartment == value)
                    return;

                Set(() => wDepartment, ref __wDepartment, value);

                if (!string.IsNullOrEmpty(__wDepartment)) {
                    MUsersLists = __repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wDepartment, pStatus = "", bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (MUsersLists.msg.Equals("OK") && MUsersLists.wRecordCount > 0) {
                        //StaffLst = MUsersLists.wLst.Where(obj => obj.wStatus == "ACTIVE").ToList();
                        __tmpStaffLst = MUsersLists.wLst.Where(obj => obj.wStatus == "ACTIVE").ToList();
                        __allStaffLst = MUsersLists.wLst.ToList();
                        if (IsUpdate) {
                            StaffLst = __allStaffLst;
                        } else {
                            StaffLst = __tmpStaffLst;
                        }
                    }
                } else {
                    StaffLst = new List<GetUsers_ByDeptResult>();
                    __tmpStaffLst = new List<GetUsers_ByDeptResult>();
                    __allStaffLst = new List<GetUsers_ByDeptResult>();
                    wStaffName = string.Empty;
                    wStaff = string.Empty;
                }

            }
        }

        private ObservableCollection<Option> __departmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }


        private ICommand _getStaffSalesCommand;

        public ICommand GetStaffSalesCommand {
            get {
                if (_getStaffSalesCommand == null) {
                    _getStaffSalesCommand = new RelayCommand<object>((param) => OnGetStaffSalesCommand((param as string)));
                }
                return _getStaffSalesCommand;
            }
        }

        private string __comboText;
        public string ComboText {
            get { return __comboText; }
            set {
                Set(() => ComboText, ref __comboText, value);
                IsDirty = true;
            }
        }

        private string __cmbStaffText;
        public string cmbStaffText {
            get {
                return __cmbStaffText;
            }
            set {
                if (__cmbStaffText == value)
                    return;

                Set(() => cmbStaffText, ref __cmbStaffText, value);
                if (__tmpStaffLst != null) {
                    if (!string.IsNullOrEmpty(value)) {
                        if (IsUpdate) {
                            StaffLst = __allStaffLst.Where(obj => obj.wCName.ToLower().Contains(value.ToLower())).ToList();
                        } else {
                            StaffLst = __tmpStaffLst.Where(obj => obj.wCName.ToLower().Contains(value.ToLower())).ToList();
                        }
                    } else
                        StaffLst = __tmpStaffLst.ToList();
                }

                if (!IsInitState) {
                    ComboText = value;
                }
                RaisePropertyChanged("ShowStaffDropDown");
            }
        }

        private List<GetUsers_ByDeptResult> __tmpStaffLst;
        private List<GetUsers_ByDeptResult> __allStaffLst;
        private List<GetUsers_ByDeptResult> __staffLst;
        public List<GetUsers_ByDeptResult> StaffLst {
            get { return this.__staffLst; }
            set {
                Set(() => StaffLst, ref __staffLst, value);
                if (StaffLst != null)
                    System.Diagnostics.Debug.WriteLine("####StaffLst" + StaffLst.Count().ToString() + cmbStaffText);
            }
        }

        private GetUsers_ByDeptResult __selectedStaff;

        public GetUsers_ByDeptResult SelectedStaff {
            get { return this.__selectedStaff; }
            set {
                Set(() => SelectedStaff, ref __selectedStaff, value);
                if (__selectedStaff != null) {
                    wStaffName = __selectedStaff.wCName;
                    wStaff = __selectedStaff.RowID.ToString();
                }
            }
        }

        private decimal __wTotalPriceHKD;
        public decimal wTotalPriceHKD {
            get { return __wTotalPriceHKD; }
            set { Set(() => wTotalPriceHKD, ref __wTotalPriceHKD, value); }
        }

        private int __wQty;
        public int wQty {
            get { return __wQty; }
            set { Set(() => wQty, ref __wQty, value); }
        }
        #endregion



        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set { Set(() => IsVisEditMode, ref __IsVisEditMode, value); }
        }

        private string _SelectedSalesType = "NORMAL";
        public string SelectedSalesType {
            get { return this._SelectedSalesType; }
            set {
                Set(() => SelectedSalesType, ref _SelectedSalesType, value);
                if (SelectedSalesType == "NORMAL") {
                    IsVisNormal = Visibility.Visible;
                    IsVisPickup = Visibility.Collapsed;
                    IsEnable_GridDel = true;
                    IsVisAgent_Recipient = Visibility.Collapsed;
                    IsVisibleCnt = Visibility.Collapsed;
                    IsEnable_Pickup = false;
                    HideColumns = "1,5,6";
                } else {
                    IsVisNormal = Visibility.Collapsed;
                    IsVisPickup = Visibility.Visible;
                    IsEnable_GridDel = true;
                    IsVisAgent_Recipient = Visibility.Visible;
                    IsEnable_Pickup = true;
                    HideColumns = "0,1,7";

                    UcAgentVM_Recipient.wIsEnabled = true;

                    SelectedCategory_PickupId = "";
                    SelectedItem_PickupId = "";
                }

                if (!IsInitState) {
                    CleanDetailsInput("SelectedSalesType");
                }

                RaisePropertyChanged("SelectedSalesType");
            }
        }


        private Visibility __isVisAgent_Recipient = Visibility.Collapsed;
        public Visibility IsVisAgent_Recipient {
            get { return __isVisAgent_Recipient; }
            set { Set(() => IsVisAgent_Recipient, ref __isVisAgent_Recipient, value); }
        }

        private Visibility __isVisPickup = Visibility.Collapsed;
        public Visibility IsVisPickup {
            get { return __isVisPickup; }
            set { Set(() => IsVisPickup, ref __isVisPickup, value); }
        }

        private Visibility __isVisNormal = Visibility.Collapsed;
        public Visibility IsVisNormal {
            get { return __isVisNormal; }
            set { Set(() => IsVisNormal, ref __isVisNormal, value); }
        }

        private Visibility __isVisCancelStatus = Visibility.Collapsed;
        public Visibility IsVisCancelStatus {
            get { return __isVisCancelStatus; }
            set { Set(() => IsVisCancelStatus, ref __isVisCancelStatus, value); }
        }

        private Visibility __isVisCancelVoidReason = Visibility.Collapsed;
        public Visibility IsVisCancelVoidReason {
            get { return __isVisCancelVoidReason; }
            set { Set(() => IsVisCancelVoidReason, ref __isVisCancelVoidReason, value); }
        }

        private Visibility __isVisCancelVoidRemark = Visibility.Collapsed;
        public Visibility IsVisCancelVoidRemark {
            get { return __isVisCancelVoidRemark; }
            set { Set(() => IsVisCancelVoidRemark, ref __isVisCancelVoidRemark, value); }
        }

        private Visibility __isVisCancelDebitStatus = Visibility.Collapsed;
        public Visibility IsVisCancelDebitStatus {
            get { return __isVisCancelDebitStatus; }
            set { Set(() => IsVisCancelDebitStatus, ref __isVisCancelDebitStatus, value); }
        }

        private Visibility __isVisItemDetail = Visibility.Collapsed;
        public Visibility IsVisItemDetail {
            get { return __isVisItemDetail; }
            set { Set(() => IsVisItemDetail, ref __isVisItemDetail, value); }
        }

        private Visibility __isVisibleCnt = Visibility.Collapsed;
        public Visibility IsVisibleCnt {
            get { return __isVisibleCnt; }
            set { Set(() => IsVisibleCnt, ref __isVisibleCnt, value); }
        }

        private bool __isEnable_Warehouse;
        public bool IsEnable_Warehouse {
            get { return __isEnable_Warehouse; }
            set { Set(() => IsEnable_Warehouse, ref __isEnable_Warehouse, value); }
        }

        private bool __isEnableTopSection;
        public bool IsEnableTopSection {
            get { return __isEnableTopSection; }
            set { Set(() => IsEnableTopSection, ref __isEnableTopSection, value); }
        }

        private bool __isEnable_Pickup;
        public bool IsEnable_Pickup {
            get { return __isEnable_Pickup; }
            set { Set(() => IsEnable_Pickup, ref __isEnable_Pickup, value); }
        }

        private bool __isEnable_SalesType;
        public bool IsEnable_SalesType {
            get { return __isEnable_SalesType; }
            set { Set(() => IsEnable_SalesType, ref __isEnable_SalesType, value); }
        }

        private bool __isEnable_CancelDate;
        public bool IsEnable_CancelDate {
            get { return __isEnable_CancelDate; }
            set { Set(() => IsEnable_CancelDate, ref __isEnable_CancelDate, value); }
        }

        private bool __isEnable_CancelDebitDate;
        public bool IsEnable_CancelDebitDate {
            get { return __isEnable_CancelDebitDate; }
            set { Set(() => IsEnable_CancelDebitDate, ref __isEnable_CancelDebitDate, value); }
        }

        private bool __isEnable_CancelVoidReason;
        public bool IsEnable_CancelVoidReason {
            get { return __isEnable_CancelVoidReason; }
            set { Set(() => IsEnable_CancelVoidReason, ref __isEnable_CancelVoidReason, value); }
        }

        private bool __isEnable_SalesDateTime;
        public bool IsEnable_SalesDateTime {
            get { return __isEnable_SalesDateTime; }
            set { Set(() => IsEnable_SalesDateTime, ref __isEnable_SalesDateTime, value); }
        }

        private bool __isEnable_DebitDate;
        public bool IsEnable_DebitDate {
            get { return __isEnable_DebitDate; }
            set { Set(() => IsEnable_DebitDate, ref __isEnable_DebitDate, value); }
        }

        private bool __isEnable_DeptReq;
        public bool IsEnable_DeptReq {
            get { return __isEnable_DeptReq; }
            set { Set(() => IsEnable_DeptReq, ref __isEnable_DeptReq, value); }
        }

        private bool __isEnable_GridDel = false;
        public bool IsEnable_GridDel {
            get { return __isEnable_GridDel; }
            set { Set(() => IsEnable_GridDel, ref __isEnable_GridDel, value); }
        }

        private bool __isEnable_SetA;
        public bool IsEnable_SetA {
            get { return __isEnable_SetA; }
            set { Set(() => IsEnable_SetA, ref __isEnable_SetA, value); }
        }

        private bool __isEnable_SetB;
        public bool IsEnable_SetB {
            get { return __isEnable_SetB; }
            set { Set(() => IsEnable_SetB, ref __isEnable_SetB, value); }
        }

        private bool __isPickupItem;
        public bool IsPickupItem {
            get { return __isPickupItem; }
            set {
                Set(() => IsPickupItem, ref __isPickupItem, value);
                if (value && StockSalesDtlLst?.Count(obj => !string.IsNullOrEmpty(obj.wLotNo)) > 0) {
                    if (MessageBox.Show(Lang.Msg_ChangePickupMethod, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                        ObservableCollection<GetStockSalesDtlLstResult> _result = new ObservableCollection<GetStockSalesDtlLstResult>();
                        foreach (var item in StockSalesDtlLst) {
                            _result.Add((GetStockSalesDtlLstResult)RollsMary.Share.Utils.CloneObject(item));
                        }
                        foreach (var item in _result) {
                            DelData(item);
                        }
                    } else {
                        IsPickupItem = false;
                    }
                }
                if (IsPickupItem) {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "0,1,7" : "0,1,6";
                    IsVisItemDetail = Visibility.Collapsed;
                } else {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "7" : "0,6";
                }
            }
        }

        private bool __isUpdate;
        public bool IsUpdate {
            get { return this.__isUpdate; }
            set { Set(() => IsUpdate, ref __isUpdate, value); }
        }

        private bool __isPickupLotNo;
        public bool IsPickupLotNo {
            get { return __isPickupLotNo; }
            set {
                Set(() => IsPickupLotNo, ref __isPickupLotNo, value);
                if (value) {
                    if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOutWarehouse)));
                        IsPickupLotNo = false;
                        return;
                    } else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                        IsPickupLotNo = false;
                        return;
                    }
                    LoadLotNo();
                }
                if (value && StockSalesDtlLst?.Count(obj => string.IsNullOrEmpty(obj.wLotNo)) > 0) {
                    if (MessageBox.Show(Lang.Msg_ChangePickupMethod, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                        ObservableCollection<GetStockSalesDtlLstResult> _result = new ObservableCollection<GetStockSalesDtlLstResult>();
                        foreach (var item in StockSalesDtlLst) {
                            _result.Add((GetStockSalesDtlLstResult)RollsMary.Share.Utils.CloneObject(item));
                        }
                        foreach (var item in _result) {
                            DelData(item);
                        }
                    } else {
                        IsPickupLotNo = false;
                    }
                }
                if (IsPickupLotNo) {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "7" : "0,6";
                    IsVisibleCnt = Visibility.Visible;
                } else {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "0,1,7" : "0,1,6";
                    IsVisibleCnt = Visibility.Collapsed;
                }
            }
        }

        private bool __isPickupItemEnable = true;
        public bool IsPickupItemEnable {
            get { return this.__isPickupItemEnable; }
            set {
                Set(() => IsPickupItemEnable, ref __isPickupItemEnable, value);
            }
        }

        private bool __isPickupLotNoEnable = true;
        public bool IsPickupLotNoEnable {
            get { return this.__isPickupLotNoEnable; }
            set {
                Set(() => IsPickupLotNoEnable, ref __isPickupLotNoEnable, value);
            }
        }

        private string __selectedOutWarehouse;
        public string SelectedOutWarehouse {
            get { return this.__selectedOutWarehouse; }
            set { Set(() => SelectedOutWarehouse, ref __selectedOutWarehouse, value); }
        }

        private string __selectedPaymentMethod;
        public string SelectedPaymentMethod {
            get { return this.__selectedPaymentMethod; }
            set {
                Set(() => SelectedPaymentMethod, ref __selectedPaymentMethod, value);

                if (__selectedPaymentMethod == "GC") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsBTM = Visibility.Collapsed;
                    StockSalesResult.wRemark = "";
                    StockSalesResult.wIsBorrowGoods = 'N';
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsBTM = Visibility.Visible;
                    SelectedGiftReasonCd = "";
                }
            }
        }
        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this.__paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }


        private string __selectedStatus;
        public string SelectedStatus {
            get { return this.__selectedStatus; }
            set { Set(() => SelectedStatus, ref __selectedStatus, value); }
        }
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private string __selectedSalesStatus;
        public string SelectedSalesStatus {
            get { return this.__selectedSalesStatus; }
            set { Set(() => SelectedSalesStatus, ref __selectedSalesStatus, value); }
        }
        private ObservableCollection<Option> __salesStatusLst;
        public ObservableCollection<Option> SalesStatusLst {
            get { return this.__salesStatusLst; }
            set { Set(() => SalesStatusLst, ref __salesStatusLst, value); }
        }

        private string __hideColumns = "";
        public string HideColumns {
            get { return __hideColumns; }
            set { Set(() => HideColumns, ref __hideColumns, value); }
        }

        private long __currentRid;
        public long CurrentRid {
            get { return this.__currentRid; }
            set { Set(() => CurrentRid, ref __currentRid, value); }
        }

        private long __tempRid;
        public long TempRid {
            get { return this.__tempRid; }
            set { Set(() => TempRid, ref __tempRid, value); }
        }

        private GetStockSalesResult __stockSalesResult;
        public GetStockSalesResult StockSalesResult {
            get { return __stockSalesResult; }
            set { Set(() => StockSalesResult, ref __stockSalesResult, value); }
        }

        private GetStockSalesDtlResult __stockSalesDtlResult;
        public GetStockSalesDtlResult StockSalesDtlResult {
            get { return __stockSalesDtlResult; }
            set { Set(() => StockSalesDtlResult, ref __stockSalesDtlResult, value); }
        }

        private ObservableCollection<GetStockSalesDtlLstResult> __stockSalesDtlLst;
        public ObservableCollection<GetStockSalesDtlLstResult> StockSalesDtlLst {
            get { return __stockSalesDtlLst; }
            set {
                Set(() => StockSalesDtlLst, ref __stockSalesDtlLst, value);
                if (__stockSalesDtlLst != null) {
                    __stockSalesDtlLst.CollectionChanged += StockSalesDtlLstDataCollectionChanged;
                }
            }
        }

        private ObservableCollection<GetStockSalesItemLstByAgentResult> __stockSalesItemLstByAgent;
        public ObservableCollection<GetStockSalesItemLstByAgentResult> StockSalesItemLstByAgent {
            get { return __stockSalesItemLstByAgent; }
            set { Set(() => StockSalesItemLstByAgent, ref __stockSalesItemLstByAgent, value); }
        }

        private GetPurchaseByLotNoResult __purchaseByLotResult;
        public GetPurchaseByLotNoResult PurchaseByLotResult {
            get { return __purchaseByLotResult; }
            set { Set(() => PurchaseByLotResult, ref __purchaseByLotResult, value); }
        }

        private void StockSalesDtlLstDataCollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
            if (e.OldItems != null)
                foreach (var oldItem in e.OldItems)
                    ((GetStockSalesDtlLstResult)oldItem).PropertyChanged -= StockSalesDtlLstData_PropertyChanged;

            if (e.NewItems != null)
                foreach (var newItem in e.NewItems)
                    ((GetStockSalesDtlLstResult)newItem).PropertyChanged += StockSalesDtlLstData_PropertyChanged;

        }
        private void StockSalesDtlLstData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wConfirmQty":
                    if (!__isUpdateGrid && !IsInitState) {
                        GetStockSalesDtlLstResult _rec = (GetStockSalesDtlLstResult)sender;
                        //int _dtlQty = StockSalesItemLstTmpData.Where(q => q.wItemRid == _rec.wItemRid).Sum(s => s.wQty);
                        if (_rec.wConfirmQty != _rec.wQty && _rec.wConfirmQty <= _rec.wOrgQty) {
                            __isUpdateGrid = true;
                            int _tmpQty = _rec.wConfirmQty;

                            // Remove Temp Grid Data
                            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
                            foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmp.Where(x => x.wStockSalesDtlRid == _rec.RowID).ToList()) {
                                StockSalesItemLstTmp.Remove(_rc);
                            }
                            TempRid++;
                            if (_rec.wConfirmQty > 0) {
                                foreach (GetStockSalesItemLstByAgentResult _rc in StockSalesItemLstByAgent.Where(x => (x.wItemRid == _rec.wItemRid) && ((IsPickupLotNo && !string.IsNullOrWhiteSpace(_rec.wLotNo) && x.wLotNo == _rec.wLotNo) || (!IsPickupLotNo || string.IsNullOrWhiteSpace(SelectedLotNo_PickupId))))) {
                                    if (_tmpQty >= _rc.wQty) {
                                        GetStockSalesItemLstResult _itemRec = new GetStockSalesItemLstResult() {
                                            RecordState = "I",
                                            RowID = TempRid,
                                            wItemRid = _rec.wItemRid,
                                            wStockSalesDtlRid = _rec.RowID,
                                            wPurchaseRid = _rc.wPurchaseRid,
                                            wLotNo = _rc.wLotNo.Substring(7),
                                            wBatchNo = _rc.wBatchNo,
                                            wQty = _rc.wQty ?? 0,
                                            wOrgQty = _rc.wQty ?? 0,
                                            wUnitCostHKD = _rc.wCost ?? 0,
                                            wStatus = 'A'

                                        };

                                        //获取单价
                                        decimal _unitCost = 0;
                                        var _PurchaseDtlLstByItemRp = this.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                                            pWarehouseRid = 0,
                                            pPurchaseRid = _rc.wPurchaseRid,
                                            pItemRid = _rec.wItemRid,
                                            pLang = "zh-TW",
                                            pPageNum = 1,
                                            pPageSize = int.MaxValue,
                                            bIp = LoginInfo.wCurrentIp
                                        });
                                        if (_PurchaseDtlLstByItemRp?.Count() > 0) {
                                            _unitCost = _PurchaseDtlLstByItemRp.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                                        }
                                        _itemRec.wUnitCostHKD = _unitCost;

                                        StockSalesItemLst.Add(_itemRec);
                                        StockSalesItemLstTmp.Add(_itemRec);
                                    } else {
                                        GetStockSalesItemLstResult _itemRec = new GetStockSalesItemLstResult() {
                                            RecordState = "I",
                                            RowID = TempRid,
                                            wItemRid = _rec.wItemRid,
                                            wStockSalesDtlRid = _rec.RowID,
                                            wPurchaseRid = _rc.wPurchaseRid,
                                            wLotNo = _rc.wLotNo.Substring(7),
                                            wBatchNo = _rc.wBatchNo,
                                            wQty = _tmpQty,
                                            wOrgQty = _rc.wQty ?? 0,
                                            wUnitCostHKD = _rc.wCost ?? 0,
                                            wStatus = 'A'
                                        };
                                        //获取单价
                                        decimal _unitCost = 0;
                                        var _PurchaseDtlLstByItemRp = this.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                                            pWarehouseRid = 0,
                                            pPurchaseRid = _rc.wPurchaseRid,
                                            pItemRid = _rec.wItemRid,
                                            pLang = "zh-TW",
                                            pPageNum = 1,
                                            pPageSize = int.MaxValue,
                                            bIp = LoginInfo.wCurrentIp
                                        });
                                        if (_PurchaseDtlLstByItemRp?.Count() > 0) {
                                            _unitCost = _PurchaseDtlLstByItemRp.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                                        }
                                        _itemRec.wUnitCostHKD = _unitCost;

                                        StockSalesItemLst.Add(_itemRec);
                                        StockSalesItemLstTmp.Add(_itemRec);
                                    }
                                    _tmpQty -= _rc.wQty ?? 0;

                                    if (_tmpQty <= 0)
                                        break;
                                }
                            }

                            if (_rec.RecordState == "N") {
                                StockSalesDtlLst.Where(s => s.wItemRid == _rec.wItemRid).Foreach(fe => fe.RecordState = "U");
                            }
                            StockSalesDtlLst.Where(s => s.wItemRid == _rec.wItemRid).Foreach(fe => fe.wQty = fe.wConfirmQty);
                            StockSalesDtlLst.Where(s => s.wItemRid == _rec.wItemRid).Foreach(fe => fe.wUnSettledQty = fe.wOrgQty - fe.wQty);
                            StockSalesDtlLst.Where(s => s.wItemRid == _rec.wItemRid).Foreach(fe => fe.wTotalPriceHKD = fe.wQty * fe.wUnitPriceHKD);

                            // Update Detail 
                            decimal _ttlCost = 0;
                            if (IsPickupLotNo && !string.IsNullOrWhiteSpace(_rec.wLotNo)) {
                                _ttlCost = StockSalesItemLstTmp.Where(x => x.wItemRid == _rec.wItemRid && x.wLotNo == _rec.wLotNoDisplay).Sum(s => s.wQty * s.wUnitCostHKD);
                                StockSalesDtlLst.Where(s => s.wItemRid == _rec.wItemRid && s.wLotNo == _rec.wLotNo).Foreach(fe => fe.wTotalCostHKD = _ttlCost);
                            } else {
                                _ttlCost = StockSalesItemLstTmp.Where(x => x.wItemRid == _rec.wItemRid).Sum(s => s.wQty * s.wUnitCostHKD);
                                StockSalesDtlLst.Where(s => s.wItemRid == _rec.wItemRid).Foreach(fe => fe.wTotalCostHKD = _ttlCost);
                            }

                            // update Header
                            //Total Sales Amount
                            StockSalesResult.wSalesTotalPrice = StockSalesDtlLst.Sum(s => s.wTotalPriceHKD);
                            StockSalesResult.wExpenseAmount = StockSalesResult.wSalesTotalPrice;

                            __isUpdateGrid = false;
                            StockSalesDtlLstResult = StockSalesDtlLst.FirstOrDefault();

                            //Update TotalCost,Cost
                            StockSalesResult.wTotalCost = StockSalesDtlLst.Sum(s => s.wTotalCostHKD);
                        }
                    }
                    break;

                default:
                    break;
            }

        }

        private GetPurchaseDtlLstByItemResult[] GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt _rt) {
            var _rp = __repository.GetPurchaseDtlLstByItem(_rt);
            return _rp?.wLst;
        }

        private ObservableCollection<GetStockSalesDtlLstResult> __StockSalesDtlDelLst;
        public ObservableCollection<GetStockSalesDtlLstResult> StockSalesDtlDelLstData {
            get { return __StockSalesDtlDelLst; }
            set { Set(() => StockSalesDtlDelLstData, ref __StockSalesDtlDelLst, value); }
        }

        private DataList<GetStockSalesItemLstResult> __StockSalesItemLst;
        public DataList<GetStockSalesItemLstResult> StockSalesItemLst {
            get { return __StockSalesItemLst; }
            set { Set(() => StockSalesItemLst, ref __StockSalesItemLst, value); }
        }

        private DataList<GetStockSalesItemLstResult> __StockSalesItemLstTmp;
        public DataList<GetStockSalesItemLstResult> StockSalesItemLstTmp {
            get { return __StockSalesItemLstTmp; }
            set { Set(() => StockSalesItemLstTmp, ref __StockSalesItemLstTmp, value); }
        }

        private ObservableCollection<GetItemLstResult> __itemLstResult;
        public ObservableCollection<GetItemLstResult> ItemLstResult {
            get { return __itemLstResult; }
            set { Set(() => ItemLstResult, ref __itemLstResult, value); }
        }
        private Option __selectedhouse;
        public Option Selectedhouse {
            get { return this.__selectedhouse; }
            set {
                Set(() => Selectedhouse, ref __selectedhouse, value);
                SelectedOutWarehouse = value != null ? value.Key : string.Empty;
                if (__isFirstLoad && (string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN")) {
                    CleanDetailsInput("SelectHouse");
                }
            }
        }

        private GetUsers_ByDeptRp __mUsersLists;
        public GetUsers_ByDeptRp MUsersLists {
            get { return this.__mUsersLists; }
            set { Set(() => MUsersLists, ref __mUsersLists, value); }
        }

        private Visibility __isVisAgentVM_Recipient;
        public Visibility IsVisAgentVM_Recipient {
            get { return __isVisAgentVM_Recipient; }
            set { Set(() => IsVisAgentVM_Recipient, ref __isVisAgentVM_Recipient, value); }
        }

        private string __selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return this.__selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __selectedCancelReasonCd = "";
        public string SelectedCancelReasonCd {
            get { return this.__selectedCancelReasonCd; }
            set {
                Set(() => SelectedCancelReasonCd, ref __selectedCancelReasonCd, value);
                if (SelectedCancelReasonCd == "05") {
                    IsVisCancelVoidRemark = Visibility.Visible;
                } else {
                    IsVisCancelVoidRemark = Visibility.Collapsed;
                    StockSalesResult.wCancelOtherReason = string.Empty;
                }
            }
        }

        private ObservableCollection<Option> __salesTypeLst;
        public ObservableCollection<Option> SalesTypeLst {
            get { return this.__salesTypeLst; }
            set { Set(() => SalesTypeLst, ref __salesTypeLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private Visibility _isVisPaymentMethod_GC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_GC {
            get { return _isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref _isVisPaymentMethod_GC, value); }
        }

        private GetStockSalesDtlLstResult __stockSalesDtlLstResult;
        public GetStockSalesDtlLstResult StockSalesDtlLstResult {
            get { return __stockSalesDtlLstResult; }
            set {
                Set(() => StockSalesDtlLstResult, ref __stockSalesDtlLstResult, value);
                if (__stockSalesDtlLstResult != null) {
                    if (IsInitState || __isReloadGrid) {
                        __isReloadGrid = false;
                        foreach (GetStockSalesDtlLstResult _rc in StockSalesDtlLst) {
                            LoadItemDtlLstData(_rc.RowID);
                        }

                        if (StockSalesItemLstTmp != null && StockSalesItemLstTmp.Count > 0) {
                            DataList<GetStockSalesItemLstResult> _pItemList = new DataList<GetStockSalesItemLstResult>();
                            var _pItemLst = StockSalesItemLstTmp?.Select(item => RollsMary.Share.Utils.CloneObject(item))?.ToArray();
                            if (_pItemLst != null) {
                                foreach (GetStockSalesItemLstResult _rc in _pItemLst) {
                                    __originalStockSalesItemLstTmp.Add((GetStockSalesItemLstResult)RollsMary.Share.Utils.CloneObject(_rc));
                                }
                            }
                        }

                    } else
                        LoadItemDtlLstData_Temp(__stockSalesDtlLstResult.RowID, __stockSalesDtlLstResult.TempRowID);
                }
            }
        }

        private GetStockSalesDtlLstResult __stockSalesDtlLstTmpResult;
        public GetStockSalesDtlLstResult StockSalesDtlLstTmpResult {
            get { return __stockSalesDtlLstTmpResult; }
            set { Set(() => StockSalesDtlLstTmpResult, ref __stockSalesDtlLstTmpResult, value); }
        }

        private string __selectedCategoryId;
        public string SelectedCategoryId {
            get { return this.__selectedCategoryId; }
            set {
                Set(() => SelectedCategoryId, ref __selectedCategoryId, value);
                if (!string.IsNullOrEmpty(value) && SelectedItem != null) SelectedItem = null;
                LoadItem();
            }
        }

        private string __selectedCategory_PickupId;
        public string SelectedCategory_PickupId {
            get { return this.__selectedCategory_PickupId; }
            set {
                Set(() => SelectedCategory_PickupId, ref __selectedCategory_PickupId, value);
                LoadItem_Pickup();
            }
        }

        private string __selectedLotNo_PickupId;
        public string SelectedLotNo_PickupId {
            get { return this.__selectedLotNo_PickupId; }
            set {
                Set(() => SelectedLotNo_PickupId, ref __selectedLotNo_PickupId, value);
            }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __categoryLst_Pickup;
        public ObservableCollection<Option> CategoryLst_Pickup {
            get { return this.__categoryLst_Pickup; }
            set {
                Set(() => CategoryLst_Pickup, ref __categoryLst_Pickup, value);
                if (value != null) {
                    this.CategoryLst_PickupProvider = new Provider.ItemSuggestionProvider(value?.Select(Lst => new Option { Key = Lst.Key, Title = Lst.Title }).ToList());
                }
            }
        }

        private ObservableCollection<Option> __lotNoLst_Pickup;
        public ObservableCollection<Option> LotNoLst_Pickup {
            get { return this.__lotNoLst_Pickup; }
            set {
                Set(() => LotNoLst_Pickup, ref __lotNoLst_Pickup, value);
                if (value != null) {
                    this.LotNoLst_PickupProvider = new Provider.ItemSuggestionProvider(value?.Select(Lst => new Option { Key = Lst.Key, Title = Lst.Title }).ToList());
                }
            }
        }

        private string __itemId;
        public string ItemId {
            get { return this.__itemId; }
            set { Set(() => ItemId, ref __itemId, value); }
        }
        private ObservableCollection<Option> __itemLst;
        public ObservableCollection<Option> ItemLst {
            get { return this.__itemLst; }
            set {
                Set(() => ItemLst, ref __itemLst, value);
                if (value != null) {
                    this.ItemProvider = new Provider.ItemSuggestionProvider(value?.Select(Lst => new Option { Key = Lst.Key, Title = Lst.Title }).ToList());
                }
            }
        }

        private List<GetItemLstResult> __itemList;
        public List<GetItemLstResult> ItemList {
            get { return this.__itemList; }
            set { Set(() => ItemList, ref __itemList, value); }
        }

        private string __selectedItem_PickupId;
        public string SelectedItem_PickupId {
            get { return this.__selectedItem_PickupId; }
            set { Set(() => SelectedItem_PickupId, ref __selectedItem_PickupId, value); }
        }

        private ObservableCollection<Option> __itemLst_Pickup;
        public ObservableCollection<Option> ItemLst_Pickup {
            get { return this.__itemLst_Pickup; }
            set {
                Set(() => ItemLst_Pickup, ref __itemLst_Pickup, value);
                if (value != null) {
                    this.ItemLst_PickupProvider = new Provider.ItemSuggestionProvider(value?.Select(Lst => new Option { Key = Lst.Key, Title = Lst.Title }).ToList());
                }
            }
        }

        private ObservableCollection<TabItem> __tabItem;
        public ObservableCollection<TabItem> TabItems {
            get { return __tabItem; }
            set { Set(() => TabItems, ref __tabItem, value); }
        }

        private int __startUpTab = 0;
        public int StartUpTab {
            get { return __startUpTab; }
            set { Set(() => StartUpTab, ref __startUpTab, value); }
        }

        private TabControl __tabControl;
        public TabControl tabControl {
            get { return __tabControl; }
            set { Set(() => tabControl, ref __tabControl, value); }
        }

        public static List<GetStockSalesDtlLstResult> SelectLotNoLstTemp { get; set; }

        private string __selectedLotNoLst_Pickup;
        public string SelectedLotNoLst_Pickup {
            get { return this.__selectedLotNoLst_Pickup; }
            set { Set(() => SelectedLotNoLst_Pickup, ref __selectedLotNoLst_Pickup, value); }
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

        private string __serviceStrCounterName;
        public string ServiceStrCounterName {
            get { return this.__serviceStrCounterName; }
            set { Set(() => ServiceStrCounterName, ref __serviceStrCounterName, value); }
        }

        private string __houseName;
        public string HouseName {
            get { return this.__houseName; }
            set { Set(() => HouseName, ref __houseName, value); }
        }

        private string __departmentName;
        public string DepartmentName {
            get { return this.__departmentName; }
            set { Set(() => DepartmentName, ref __departmentName, value); }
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

        private Provider.ItemSuggestionProvider __itemProvider;
        public Provider.ItemSuggestionProvider ItemProvider {
            get { return __itemProvider; }
            set { Set<Provider.ItemSuggestionProvider>(() => ItemProvider, ref __itemProvider, value); }
        }

        private Provider.ItemSuggestionProvider __categoryLst_PickupProvider;
        public Provider.ItemSuggestionProvider CategoryLst_PickupProvider {
            get { return __categoryLst_PickupProvider; }
            set { Set<Provider.ItemSuggestionProvider>(() => CategoryLst_PickupProvider, ref __categoryLst_PickupProvider, value); }
        }

        private Provider.ItemSuggestionProvider __itemLst_PickupProvider;
        public Provider.ItemSuggestionProvider ItemLst_PickupProvider {
            get { return __itemLst_PickupProvider; }
            set { Set<Provider.ItemSuggestionProvider>(() => ItemLst_PickupProvider, ref __itemLst_PickupProvider, value); }
        }

        private Provider.ItemCategorySuggestionProvider __itemCategoryProvider;
        public Provider.ItemCategorySuggestionProvider ItemCategoryProvider {
            get { return __itemCategoryProvider ?? (__itemCategoryProvider = new Provider.ItemCategorySuggestionProvider()); }
        }

        private Provider.ItemSuggestionProvider __lotNoLst_PickupProvider;
        public Provider.ItemSuggestionProvider LotNoLst_PickupProvider {
            get { return __lotNoLst_PickupProvider; }
            set { Set<Provider.ItemSuggestionProvider>(() => LotNoLst_PickupProvider, ref __lotNoLst_PickupProvider, value); }
        }

        private Option __selectedItem;
        public Option SelectedItem {
            get { return this.__selectedItem; }
            set {
                Set(() => SelectedItem, ref __selectedItem, value);
                ItemId = value != null ? value.Key : "";
            }
        }

        private Option __selectedCategory_Pickup;
        public Option SelectedCategory_Pickup {
            get { return this.__selectedCategory_Pickup; }
            set {
                Set(() => SelectedCategory_Pickup, ref __selectedCategory_Pickup, value);
                SelectedCategory_PickupId = value != null ? value.Key : "";
            }
        }

        private Option __selectedItem_Pickup;
        public Option SelectedItem_Pickup {
            get { return this.__selectedItem_Pickup; }
            set {
                Set(() => SelectedItem_Pickup, ref __selectedItem_Pickup, value);
                SelectedItem_PickupId = value != null ? value.Key : "";
            }
        }

        private Option __selectedLotNo_Pickup;
        public Option SelectedLotNo_Pickup {
            get { return this.__selectedLotNo_Pickup; }
            set {
                Set(() => SelectedLotNo_Pickup, ref __selectedLotNo_Pickup, value);
                SelectedLotNo_PickupId = value != null ? value.Key : "";
            }
        }

        private string __itemName;
        public string ItemName {
            get { return __itemName; }
            set { Set(() => ItemName, ref __itemName, value); }
        }

        private string __categoryLst_PickupName;
        public string CategoryLst_PickupName {
            get { return __categoryLst_PickupName; }
            set { Set(() => CategoryLst_PickupName, ref __categoryLst_PickupName, value); }
        }

        private string __lotNoLst_PickupName;
        public string LotNoLst_PickupName {
            get { return __lotNoLst_PickupName; }
            set { Set(() => LotNoLst_PickupName, ref __lotNoLst_PickupName, value); }
        }

        private string __itemLst_PickupName;
        public string ItemLst_PickupName {
            get { return __itemLst_PickupName; }
            set { Set(() => ItemLst_PickupName, ref __itemLst_PickupName, value); }
        }

        // preload完data，設置窗口居中
        private bool __isWindowCenterScreen;
        public bool IsWindowCenterScreen {
            get { return __isWindowCenterScreen; }
            set { Set(() => IsWindowCenterScreen, ref __isWindowCenterScreen, value); }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STOCKSALESDTL;
            ModuleTitle = "STOCKSALESDTL";
            TitleName = Lang.typeSTOCKSALESDTL_Core;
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

            IsInitState = true;
            IsVisEditMode = Visibility.Collapsed;
            IsEnableTopSection = true;
            __isFirstLoad = false;
            __isClickComplete = false;

            IsEnable_DeptReq = true;
            UcAgentVM.wIsEnabled = true;
            UcAgentVM.wAgentCodeText = Lang.wDebitAgent;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;

            UcAgentVM_Recipient.wIsEnabled = true;
            UcAgentVM_Recipient.wAgentCodeText = Lang.txtPickupAccount;
            UcAgentVM_Recipient.IsPopup = false;
            UcAgentVM_Recipient.IsShowAgentRemark = false;

            IsVisAgentVM_Recipient = Visibility.Collapsed;

            StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
            StockSalesDtlDelLstData = new DataList<GetStockSalesDtlLstResult>();
            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
            StockSalesItemLstTmp = new DataList<GetStockSalesItemLstResult>();
            __originalStockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    IsUpdate = true;
                    bool hasError = await this.LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }

                    CurrentRid = ParamIn.bRowID;
                    IsVisEditMode = Visibility.Visible;

                    if (StockSalesDtlLst != null && StockSalesDtlLst.Count() > 0) {
                        StockSalesDtlLstResult = StockSalesDtlLst.FirstOrDefault();
                    }

                } else {
                    StockSalesResult.wStatus = 'A';
                }
            } else {
                StockSalesResult = new GetStockSalesResult {
                    wOutWarehouseRid = 0,
                    wPaymentMethod = "GC",
                    wGiftReasonCd = string.Empty,
                    wRefNo = "",
                    wDebitAgentCodeIn = string.Empty,
                    wSalesDt = DateTime.UtcNow.AddHours(8),
                    wDebitDt = DateTime.UtcNow.AddHours(8),
                    wSalesDeptCd = string.Empty,
                    wSalesmanRid = 0,
                    wSalesTotalPrice = 0,
                    wSalesStatus = "OPEN",
                    wCurrCode = "HKD",
                    wStatus = 'A',
                    wCancelReasonCd = string.Empty,
                    wCancelOtherReason = string.Empty,
                };
                IsEnable_SetA = true;
                IsEnable_SetB = true;
                IsEnable_Pickup = true;
                IsEnable_SalesType = true;
                IsServiceCounterEnable = true;

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    if (LoginInfo.wServiceCounterRid > 0) {
                        ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                        mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == LoginInfo.wServiceCounterRid).FirstOrDefault();
                        _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                        SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                    }
                    SelectedDebitCompNo = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).FirstOrDefault()?.wRollexCompNo ?? 0;
                }

                SelectedOutWarehouse = string.Empty;
                SelectedSalesStatus = StockSalesResult.wSalesStatus;
                IsEnable_Warehouse = true;
                SelectedSalesType = "NORMAL";
                SelectedStatus = "A";
                SelectedDepartment = DepartmentLst.Where(q => q.Key == "FRONT").FirstOrDefault();
                SelectedStaff = StaffLst.Where(q => q.RowID == LoginInfo.wUserRid).FirstOrDefault();
                SelectedGiftReasonCd = string.Empty;
                IsVisCancelVoidReason = Visibility.Collapsed;
                IsEnable_SalesDateTime = true;
                IsEnable_DebitDate = true;
                SelectedCancelReasonCd = string.Empty;
                SelectedPaymentMethod = StockSalesResult.wPaymentMethod;
            }

            await Task.Factory.StartNew(() => LoadSalesStatus());

            if (CompNoLst != null && CompNoLst.Count > 0 && SelectedDebitCompNo > 0) {
                SelectedCompNo = CompNoLst.Where(obj => obj.Key == SelectedDebitCompNo.ToString()).FirstOrDefault();
            }

            Set_CommandEnable(CommandLst.DelCommand, CanDelete && string.Equals(StockSalesResult.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase) && StockSalesResult.wSalesStatus != "COMPLETE");

            // Load Defatult OutWarehouse
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                GetWarehouseLstResult _rc = WarehouseLstResult?.FirstOrDefault(x => x.wDepartmentCode == LoginInfo.wDept && x.wCounterRid == LoginInfo.wServiceCounterRid && x.wIsDefault == 'Y');
                SelectedOutWarehouse = _rc?.RowID.ToString();
                if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    Selectedhouse = OutWarehouseLst.FirstOrDefault(obj => obj.Key == SelectedOutWarehouse);
                }
            }

            // If Not Current Department Login (Read Only)
            if (ParamIn.bActionType == ActionType.UPDATE && (WarehouseLstResult?.FirstOrDefault(x => x.RowID == SelectedOutWarehouse.TryParse<long>())?.wDepartmentCode != LoginInfo.wDept)) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);
                IsEnableTopSection = false;
                __isReadOnly = true;

                if (StockSalesDtlLst != null & StockSalesDtlLst.Count > 0) {
                    StockSalesDtlLst.ToList().ForEach(fe => fe.wIsEnableDel = false);
                }
            }

            //添加被T掉的数据
            CategoryLst.AddRange(__itemCategoryLstResult_Pickup?.Where(item => item.wStatus != 'A' && item.RowID.ToString() == SelectedCategoryId)
                .Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));
            //添加被T掉的数据
            CategoryLst_Pickup.AddRange(__itemCategoryLstResult_Pickup?.Where(item => item.wStatus != 'A' && item.RowID.ToString() == SelectedCategory_PickupId)
                .Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));


            if (CategoryLst_Pickup != null && CategoryLst_Pickup.Count > 0 && (SelectedCategory_PickupId != null))
                SelectedCategory_Pickup = CategoryLst_Pickup.FirstOrDefault(obj => obj.Key == SelectedCategory_PickupId);

            if (ItemLst_Pickup != null && ItemLst_Pickup.Count > 0 && (SelectedItem_PickupId != null))
                SelectedItem_Pickup = ItemLst_Pickup.FirstOrDefault(obj => obj.Key == SelectedItem_PickupId);

            //添加被T掉的数据
            OutWarehouseLst.AddRange(WarehouseLstResult.Where(item => ((item.wStatus != 'A' && item.wDepartmentCode == LoginInfo.wDept && item.wCounterRid == LoginInfo.wServiceCounterRid)//如果是本场馆本部门 就只取被T掉的 要不然会出现两个一样的仓库
                                                                       || (item.wDepartmentCode != LoginInfo.wDept || item.wCounterRid != LoginInfo.wServiceCounterRid))
                                                                       && item.RowID == StockSalesResult.wOutWarehouseRid)
                    .Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));

            if (OutWarehouseLst != null && OutWarehouseLst.Count > 0) {
                Selectedhouse = OutWarehouseLst.Where(obj => obj.Key == StockSalesResult.wOutWarehouseRid.ToString()).FirstOrDefault();
            }

            //批次號碼和刪除btn的顯示邏輯
            if (SelectedSalesType == "PICKUP" && StockSalesDtlLst?.Count > 0) {
                if (!string.IsNullOrEmpty(StockSalesDtlLst.FirstOrDefault().wLotNo)) {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "7" : "0,6";
                } else {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "0,1,7" : "0,1,6";
                }
            }

            __isFirstLoad = true;
            SetOriginalData();
            IsUpdate = false;
            IsInitState = false;
            this.IsBusy = false;
            base.Preload();
            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;
        }

        private async Task LoadDropDownData() {
            try {

                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _cancelReasonLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _salesTypeLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _compNoLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _statusLst = null;
                GetItemCategoryLstResult[] _itemCategoryLstResult_Pickup = null;
                List<GetItemLstResult> _itemList = null;
                List<GetWarehouseLstResult> _warehouseLstResult = null;


                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _currencyLst = Share.Helper.Utils.GetLookupList("CURRENCY", false, "", false),
                        () => _cancelReasonLst = Share.Helper.Utils.GetLookupList("CANCEL_REASON", false, "", false),
                        () => _giftReasonLst = Share.Helper.Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _salesTypeLst = Share.Helper.Utils.GetLookupList(CRMConstant.StockSalesType, false, "", false),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _compNoLst = this.LoadCompany(),
                        () => _paymentMethodLst = this.LoadPaymentMethod(),
                        () => _statusLst = this.LoadStatus(),
                        () => _itemCategoryLstResult_Pickup = this.LoadCategory_Pickup(),
                        () => _itemList = this.LoadItemList(),
                        () => _warehouseLstResult = this.LoadOutWarehouse(),
                        () => this.ItemCategoryProvider.LoadData(),
                        () => this.CompNoSuggestionProvider.LoadData(),
                        () => this.DepartmentSuggestionProvider.LoadData(),
                        () => this.ServiceCounterSuggestionProvider.LoadData());
                });

                CurrencyLst = _currencyLst;
                CancelReasonLst = _cancelReasonLst;
                GiftReasonLst = _giftReasonLst;
                SalesTypeLst = _salesTypeLst;
                DepartmentLst = _departmentLst;
                CompNoLst = _compNoLst;
                PaymentMethodLst = _paymentMethodLst;
                StatusLst = _statusLst;
                ItemList = _itemList;
                WarehouseLstResult = _warehouseLstResult;
                __itemCategoryLstResult_Pickup = _itemCategoryLstResult_Pickup;

                var _categoryLst_Pickup = new ObservableCollection<Option>();
                _categoryLst_Pickup.Add(new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 });
                if (_itemCategoryLstResult_Pickup?.Length > 0) {
                    _categoryLst_Pickup.AddRange(_itemCategoryLstResult_Pickup?.Where(item => item.wStatus == 'A')
                        .Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));
                }
                CategoryLst_Pickup = _categoryLst_Pickup;
                CategoryLst = _categoryLst_Pickup;

                var _outWarehouseLst = new ObservableCollection<Option>();
                if (WarehouseLstResult?.Count() > 0) {
                    _outWarehouseLst.AddRange(WarehouseLstResult.Where(item => item.wStatus == 'A' && item.wDepartmentCode == LoginInfo.wDept && item.wCounterRid == LoginInfo.wServiceCounterRid)
                        .Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));
                }
                OutWarehouseLst = _outWarehouseLst;

            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSTOCKSALESDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }
        }
        private void PickupLotNo() {

            if (!String.IsNullOrWhiteSpace(SelectedLotNo_Pickup.Title)) {
                StartUpTab = 0;

                if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                    return;
                } else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                    return;
                } else if (StockSalesResult.RowID <= 0) {
                    ShowMessage(DialogType.Caution, Lang.msg_saveAirBookingFirst);
                    return;
                }

                this.IsBusy = true;

                if (StockSalesItemLstByAgent == null || StockSalesItemLstByAgent.Count() <= 0) {
                    var _rp = this.GetStockSalesItemLstByAgent(SelectedOutWarehouse);
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        GetStockSalesItemLstByAgentResult[] _lst = _rp.wLst;
                        StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_lst);
                    }

                }
                if (StockSalesItemLstByAgent != null && StockSalesItemLstByAgent.Count() > 0) {

                    List<GetStockSalesItemLstByAgentResult> _result = new List<GetStockSalesItemLstByAgentResult>();
                    GetStockSalesItemLstByAgentResult _row = new GetStockSalesItemLstByAgentResult();

                    List<GetStockSalesItemLstByAgentResult> _list = new List<GetStockSalesItemLstByAgentResult>();
                    ObservableCollection<GetStockSalesDtlLstResult> _lvData = new ObservableCollection<GetStockSalesDtlLstResult>();
                    if (IsPickupLotNo && !string.IsNullOrWhiteSpace(SelectedLotNo_PickupId)) {
                        _list = StockSalesItemLstByAgent.Where(s => s.wLotNo == SelectedLotNo_PickupId).ToList();
                    } else {
                        _list = StockSalesItemLstByAgent.ToList();
                    }

                    // Append Only New Purchase Rid
                    foreach (GetStockSalesItemLstByAgentResult _rc in _list) {
                        _row = new GetStockSalesItemLstByAgentResult();
                        _row = _rc;
                        _result.Add(_row);
                    }

                    if (_result.Count > 0) {
                        var grpLst = from l in _result
                                     group l by new { wLotNo = l.wLotNo, wItemRid = l.wItemRid } into g
                                     select new {
                                         LotNo = g.Key.wLotNo,
                                         ItemRid = g.Key.wItemRid,
                                         Cost = g.Sum(x => x.wCost),
                                         Qty = g.Sum(x => x.wRunningQty)
                                     };

                        foreach (var _record in grpLst) {
                            TempRid++;

                            GetStockSalesDtlLstResult _rec = new GetStockSalesDtlLstResult() {
                                TempRowID = TempRid,
                                RecordState = "I",
                                RowID = TempRid,
                                wStockSalesRid = 0,
                                wLotNo = _record.LotNo,
                                wLotNoDisplay = _record.LotNo.Substring(_record.LotNo.IndexOf('-') + 1, _record.LotNo.Length - _record.LotNo.IndexOf('-') - 1),
                                wItemName = ItemList.Where(s => s.RowID == _record.ItemRid).Select(q => LoginInfo.wUsrSysLang == "zh-TW" ? q.wCName : q.wEName).FirstOrDefault(),
                                wItemRid = _record.ItemRid,
                                wTotalCostHKD = 0,
                                wTotalPriceHKD = 0,
                                wUnitPriceHKD = ItemList.Where(s => s.RowID == _record.ItemRid).Select(q => q.wPrice).FirstOrDefault(),
                                wQty = 0,
                                wStatus = 'A',
                                wCrtDt = DateTime.Now,
                                wCrtBy = (long)LoginInfo.wUserRid,
                                wUpdDt = DateTime.Now,
                                wUpdBy = (long)LoginInfo.wUserRid,
                                wIsEnableDel = true,
                                wOrgQty = 0,
                                wConfirmQty = 0
                            };

                            _rec.wOrgQty = StockSalesItemLstByAgent.Where(w => w.wItemRid == _rec.wItemRid && w.wLotNo == _rec.wLotNo).Sum(s => s.wQty) ?? 0;
                            _rec.wUnSettledQty = _rec.wOrgQty - _rec.wQty;

                            _lvData.Add(_rec);

                        }


                        TabItems = new ObservableCollection<TabItem>();
                        tabControl = new TabControl();
                        TabItems.Add(new TabItem { IsAllSelected = false, TabHeader = Lang.txtItemLotNo, DataList = new ObservableCollection<GetStockSalesDtlLstResult>(_lvData) });
                        tabControl.Items.Add(TabItems);

                    } else {
                        tabControl = new TabControl();
                        TabItems = new ObservableCollection<TabItem>();
                        tabControl.Items.Add(TabItems);
                    }
                } else {
                    ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                    return;
                }
                this.IsBusy = false;
                return;
            }
        }
        private void PickupAll() {
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return;
            } else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                return;
            }

            // Clean before input 
            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (SelectedSalesStatus == "OPEN" && (StockSalesDtlLst != null && StockSalesDtlLst.Count() > 0)) {
                    foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLst.Where(s => s.TempRowID == 0)) {
                        _rec.RecordState = "D";
                        StockSalesDtlDelLstData.Add(_rec);
                    }
                    StockSalesResult.wSalesTotalPrice = 0;
                    StockSalesResult.wExpenseAmount = 0;
                }
            }

            TempRid = 0;
            StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
            StockSalesItemLstTmp = new DataList<GetStockSalesItemLstResult>();

            // 

            // Call Select By ALL
            SelectedCategory_PickupId = "";
            SelectedItem_PickupId = "";


            PickupSelected();

            if (StockSalesDtlLst != null) {
                StockSalesDtlLst.ToList().ForEach(fe => fe.wConfirmQty = fe.wOrgQty);
            }
            return;
        }

        private void PickupSelected() {

            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return;
            } else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                return;
            } else if (StockSalesResult.RowID <= 0) {
                ShowMessage(DialogType.Caution, Lang.msg_saveAirBookingFirst);
                return;
            }

            this.IsBusy = true;

            if (StockSalesItemLstByAgent == null || StockSalesItemLstByAgent.Count() <= 0) {
                var _rp = this.GetStockSalesItemLstByAgent(SelectedOutWarehouse);
                if (_rp != null && _rp.wLst.Count() > 0) {
                    GetStockSalesItemLstByAgentResult[] _lst = _rp.wLst;
                    StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_lst);
                }

            }

            if (StockSalesItemLstByAgent != null && StockSalesItemLstByAgent.Count() > 0) {

                List<GetStockSalesItemLstByAgentResult> _result = new List<GetStockSalesItemLstByAgentResult>();
                GetStockSalesItemLstByAgentResult _row = new GetStockSalesItemLstByAgentResult();

                List<GetStockSalesItemLstByAgentResult> _list = new List<GetStockSalesItemLstByAgentResult>();
                if (IsPickupItem && Func.ConvertStringToInt64(SelectedItem_PickupId) > 0) {
                    _list = StockSalesItemLstByAgent.Where(s => s.wItemRid == Func.ConvertStringToInt64(SelectedItem_PickupId)).ToList();
                } else {
                    _list = StockSalesItemLstByAgent.ToList();
                }

                // Append Only New Purchase Rid
                foreach (GetStockSalesItemLstByAgentResult _rc in _list) {
                    if (StockSalesItemLst == null || (StockSalesItemLstTmp != null && (!StockSalesItemLstTmp.Where(s => s.wPurchaseRid == _rc.wPurchaseRid && s.wItemRid == _rc.wItemRid).Any()))) {
                        _row = new GetStockSalesItemLstByAgentResult();
                        _row = _rc;
                        _result.Add(_row);
                    }
                }

                if (_result.Count > 0) {
                    var grpLst = from l in _result
                                 group l by l.wItemRid into g
                                 select new {
                                     ItemRid = g.Key,
                                     Cost = g.Sum(x => x.wCost),
                                     Qty = g.Sum(x => x.wRunningQty)
                                 };

                    foreach (var _record in grpLst) {
                        if (!StockSalesDtlLst.Where(s => s.wItemRid == _record.ItemRid).Any()) {
                            TempRid++;

                            GetStockSalesDtlLstResult _rec = new GetStockSalesDtlLstResult() {
                                TempRowID = TempRid,
                                RecordState = "I",
                                RowID = TempRid,
                                wStockSalesRid = 0,
                                wItemName = ItemList.Where(s => s.RowID == _record.ItemRid).Select(q => LoginInfo.wUsrSysLang == "zh-TW" ? q.wCName : q.wEName).FirstOrDefault(),
                                wItemRid = _record.ItemRid,
                                wTotalCostHKD = 0,
                                wTotalPriceHKD = 0,
                                wUnitPriceHKD = ItemList.Where(s => s.RowID == _record.ItemRid).Select(q => q.wPrice).FirstOrDefault(),
                                wQty = 0,
                                wStatus = 'A',
                                wCrtDt = DateTime.Now,
                                wCrtBy = (long)LoginInfo.wUserRid,
                                wUpdDt = DateTime.Now,
                                wUpdBy = (long)LoginInfo.wUserRid,
                                wIsEnableDel = true,
                                wOrgQty = 0,
                                wConfirmQty = 0
                            };

                            _rec.wOrgQty = StockSalesItemLstByAgent.Where(w => w.wItemRid == _rec.wItemRid).Sum(s => s.wQty) ?? 0;
                            _rec.wUnSettledQty = _rec.wOrgQty - _rec.wQty;

                            StockSalesDtlLst.Add(_rec);
                        }
                    }


                }

                IsEnable_Warehouse = string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN" ? true : false;
                UcAgentVM_Recipient.wIsEnabled = false;

                SelectedCategory_PickupId = "";
                SelectedItem_PickupId = "";
                SelectedCategory_Pickup = null;
                SelectedItem_Pickup = null;

                // Call Item List

                StockSalesDtlLstResult = StockSalesDtlLst.FirstOrDefault();
            } else {
                this.IsBusy = false;
                ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                return;
            }
            this.IsBusy = false;
        }

        private void NewItemDtl() {
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return;
            } else if (string.IsNullOrEmpty(ItemId)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            } else if (wQty <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wQuantity)));
                return;
            } else if (StockSalesResult.RowID <= 0) {
                ShowMessage(DialogType.Caution, Lang.msg_saveAirBookingFirst);
                return;
            }

            int _preQty = StockSalesDtlLst.Where(x => x.wItemRid == Func.ConvertStringToInt64(ItemId)).Sum(s => s.wQty);

            // Check Stock Balance by items
            var _rt = new GetStockSalesItemLstByItemRt() {
                pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                pItemRid = Func.ConvertStringToInt64(ItemId),
                pAgentCodeIn = "",       // UcAgentVM_Booking.wAgentCodeIn,
                pQty = wQty,
                bIp = LoginInfo.wCurrentIp
            };
            GetStockSalesItemLstByItemRp _rp = __repository.GetStockSalesItemLstByItem(_rt);

            if (_rp?.wLst == null || _rp.wLst.Length == 0 || _rp.wLst.Max(s => s.wRunningTotalQty) < wQty) {
                ShowMessage(DialogType.Caution, Lang.txtNotEnoughInStock);
                return;
            } else if (_rp.wLst.Max(s => s.wRunningTotalQty) < (wQty + _preQty)) {
                ShowMessage(DialogType.Caution, Lang.txtNotEnoughInStock);
                return;
            }

            TempRid++;
            GetStockSalesDtlLstResult _rec = new GetStockSalesDtlLstResult() {
                TempRowID = TempRid,
                RecordState = "I",
                RowID = TempRid,
                wStockSalesRid = 0,
                wItemName = ItemList.FirstOrDefault(s => s.RowID == Func.ConvertStringToInt64(ItemId))?.wCName,
                wItemRid = Func.ConvertStringToInt64(ItemId),
                wTotalCostHKD = 0,
                wTotalPriceHKD = ItemList.Where(s => s.RowID == Func.ConvertStringToInt64(ItemId)).Select(q => q.wPrice).FirstOrDefault() * wQty,
                wUnitPriceHKD = ItemList.Where(s => s.RowID == Func.ConvertStringToInt64(ItemId)).Select(q => q.wPrice).FirstOrDefault(),
                wQty = wQty,
                wStatus = 'A',
                wCrtDt = DateTime.Now,
                wCrtBy = (long)LoginInfo.wUserRid,
                wUpdDt = DateTime.Now,
                wUpdBy = (long)LoginInfo.wUserRid,
                wIsEnableDel = true
            };
            StockSalesDtlLst.Add(_rec);

            // Add Item List
            if (!string.IsNullOrEmpty(SelectedOutWarehouse) && !string.IsNullOrEmpty(ItemId) && wQty > 0) {
                if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                    decimal _ttCostHKD = 0;
                    foreach (GetStockSalesItemLstByItemResult _item in _rp.wLst) {
                        if (_item.wQty > 0) {
                            GetStockSalesItemLstResult _record = new GetStockSalesItemLstResult() {
                                RecordState = "I",
                                RowID = TempRid,
                                wStockSalesDtlRid = TempRid,
                                wPurchaseRid = _item.wPurchaseRid,
                                wLotNo = _item.wLotNo.Substring(7),
                                wBatchNo = _item.wBatchNo,
                                wQty = _item.wQty,
                                wUnitCostHKD = _item.wUnitCost * _item.wCurrRate,
                                wStatus = 'A'
                            };
                            _ttCostHKD += _record.wUnitCostHKD * _record.wQty;
                            StockSalesItemLst.Add(_record);
                            StockSalesItemLstTmp.Add(_record);
                        }
                    }

                    StockSalesDtlLst.Where(x => x.TempRowID == TempRid).Foreach(fe => fe.wTotalCostHKD = _ttCostHKD);
                    StockSalesDtlLst.Where(x => x.TempRowID == TempRid).Foreach(fe => fe.wTotalPriceHKD = fe.wUnitPriceHKD * fe.wQty);
                }
            }

            // Total Sales Amount
            StockSalesResult.wSalesTotalPrice = StockSalesDtlLst.Sum(s => s.wTotalPriceHKD);
            StockSalesResult.wExpenseAmount = StockSalesResult.wSalesTotalPrice;

            //Update wTotalCost
            StockSalesResult.wTotalCost = StockSalesDtlLst.Sum(s => s.wTotalCostHKD);

            if (StockSalesDtlLst.Count > 0) {
                IsEnable_Warehouse = string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN" ? true : false;
                StockSalesDtlLstResult = StockSalesDtlLst.FirstOrDefault();
            }

            // Reset Input           
            InputBarcode = "";
            InputSerialNo = "";
            SelectedCategoryId = "";
            SelectedCategory = null;
            ItemId = "";
            SelectedItem = null;
            wTotalPriceHKD = 0;
            wQty = 0;

            // Lock Warehouse Control that Items (For Insert Mode)
            if (StockSalesItemLstTmp != null && StockSalesItemLstTmp.Count() > 0) {
                IsEnable_Warehouse = string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN" ? true : false;
            }
        }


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
        private async void EditData(object pRecord) {
            GetStockSalesDtlLstResult result = pRecord as GetStockSalesDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bRefNo = SelectedOutWarehouse, bFunctionCd = ViewModelCode.STOCKSALESDTL };
            CreatePopup(typeof(StockSalesItemDtlView), "", _param, true, ActionType.UPDATE, true, false);

            this.IsBusy = true;
            await this.LoadData(CurrentRid);
            this.IsBusy = false;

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
            GetStockSalesDtlLstResult result = pRecord as GetStockSalesDtlLstResult;
            if (result.TempRowID > 0) {
                StockSalesDtlLst.Remove(StockSalesDtlLst.Where(x => x.TempRowID == result.TempRowID).FirstOrDefault());

                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLst.Where(x => x.wStockSalesDtlRid == result.TempRowID && x.RecordState == "I").ToList()) {
                    StockSalesItemLst.Remove(_rc);
                }
                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmp.Where(x => x.wStockSalesDtlRid == result.TempRowID && x.RecordState == "I").ToList()) {
                    StockSalesItemLstTmp.Remove(_rc);
                }
            } else {
                result.RecordState = "D";
                StockSalesDtlDelLstData.Add(result);
                StockSalesDtlLst.Remove(StockSalesDtlLst.Where(x => x.RowID == result.RowID).FirstOrDefault());

                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLst.Where(x => x.wStockSalesDtlRid == result.RowID).ToList()) {
                    StockSalesItemLst.Remove(_rc);
                }
                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmp.Where(x => x.wStockSalesDtlRid == result.RowID).ToList()) {
                    StockSalesItemLstTmp.Remove(_rc);
                }
            }
            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();

            // Total Sales Amount
            StockSalesResult.wSalesTotalPrice = StockSalesDtlLst.Sum(s => s.wTotalPriceHKD);
            StockSalesResult.wExpenseAmount = StockSalesResult.wSalesTotalPrice;

            //Update wTotalCost
            StockSalesResult.wTotalCost = StockSalesDtlLst.Sum(s => s.wTotalCostHKD);

            if (StockSalesDtlLst == null || StockSalesDtlLst.Count() == 0) {
                if (SelectedSalesType == "PICKUP") {
                    UcAgentVM_Recipient.wIsEnabled = true;
                }
                IsEnable_Warehouse = true;
            }
        }

        public override void Run_DelCommand() {
            try {
                StockSalesResult.wUpdBy = (long)base.UpdateUserRid;
                StockSalesResult.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();
                SetStockSalesRt _rt = new SetStockSalesRt();
                GetStockSalesResult[] _lst = new GetStockSalesResult[1];
                _lst[0] = StockSalesResult;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetStockSalesRp _rp = __repository.SetStockSales(_rt);
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), ex.Message));
            }
        }
        #endregion

        #region SearchCommand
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

        #region ProcessAction
        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    this.IsBusy = true;

                    bool hasError = await DelItem(pParam.bData);
                    if (hasError) {
                        await this.LoadData(pParam.bRowID);
                    }

                    this.IsBusy = false;
                    break;
            }
        }
        #endregion

        private async Task<bool> LoadData(long pRowID) {
            bool hasError = false;
            try {
                GetStockSalesRp _stockSalesRp = null;
                GetStockSalesDtlLstRp _stockSalesDtlLstRp = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _stockSalesRp = this.LoadStockSalesData(pRowID),
                        () => _stockSalesDtlLstRp = this.LoadDtlLstData(pRowID));
                });

                hasError = this.LoadStockSalesDataCallback(_stockSalesRp);

                if (!hasError) {
                    GetStockSalesItemLstByAgentRp _itemLstByAgentRp = null;
                    _itemLstByAgentRp = await Task.Factory.StartNew(() => this.GetStockSalesItemLstByAgent(SelectedOutWarehouse));

                    hasError = this.LoadDtlLstDataCallback(_stockSalesDtlLstRp, _itemLstByAgentRp);
                }

            } catch (Exception e) {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSTOCKSALESDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }
            return hasError;
        }

        private GetStockSalesRp LoadStockSalesData(long pRowID) {
            var _rp = __repository.GetStockSales(new GetStockSalesRt() {
                pRowID = pRowID,
                bIp = LoginInfo.wCurrentIp
            });
            return _rp;
        }

        private bool LoadStockSalesDataCallback(GetStockSalesRp _rp) {
            bool hasError = true;
            try {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        GetStockSalesResult[] _lst = _rp.wLst;
                        StockSalesResult = _lst.FirstOrDefault();
                        CurrentRid = _lst.FirstOrDefault().RowID;
                        SelectedDebitCompNo = StockSalesResult.wDebitCompNo;
                        SelectedOutWarehouse = StockSalesResult.wOutWarehouseRid.ToString();
                        if (OutWarehouseLst?.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                            Selectedhouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                        }

                        if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                            ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                            if (SysInfo.mServiceCounter.Where(s => s.RowID == StockSalesResult.wDebitCounterRid).Any() && StockSalesResult.wDebitCounterRid > 0) {
                                mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == StockSalesResult.wDebitCounterRid).FirstOrDefault();
                                _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                                SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                            }
                        }

                        SelectedSalesType = StockSalesResult.wSalesType;
                        SelectedPaymentMethod = StockSalesResult.wPaymentMethod;
                        SelectedGiftReasonCd = StockSalesResult.wGiftReasonCd;
                        SelectedCancelReasonCd = StockSalesResult.wCancelReasonCd;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = StockSalesResult.wDebitAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        UcAgentVM_Recipient.wAgentCodeIn = StockSalesResult.wRecipientAgentCodeIn;
                        SelectedSalesStatus = StockSalesResult.wSalesStatus.ToString();
                        SelectedStatus = StockSalesResult.wStatus.ToString();
                        SelectedDepartment = DepartmentLst.Where(q => q.Key == StockSalesResult.wSalesDeptCd).FirstOrDefault();
                        SelectedStaff = StaffLst.Where(q => q.RowID == StockSalesResult.wSalesmanRid).FirstOrDefault();
                        __lastWarehouse = SelectedOutWarehouse;
                        IsEnable_Warehouse = string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN" ? true : false;
                        IsEnable_SalesType = false;
                        IsEnable_SalesDateTime = false;
                        IsEnable_DebitDate = false;

                        if (SelectedSalesStatus == "OPEN") {
                            var uriSourceCP1 = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP1);
                            LabelExt1 = Lang.global_txtComplete;
                            Ext1ActionType = "COMPLETE";
                            Set_CommandVisibilty(CommandLst.Ext1Command);
                            Set_CommandEnable(CommandLst.Ext1Command, true);

                            var uriSourceCL = new Uri(@"/RollsMary.Share;Component/Resources/images/cancel_booking.png", UriKind.Relative);
                            ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCL);
                            LabelExt2 = Lang.action_CANCELLED_type;
                            Ext2ActionType = "VOID";
                            Set_CommandVisibilty(CommandLst.Ext2Command);
                            Set_CommandEnable(CommandLst.Ext2Command, true);
                            IsEnable_SetA = true;
                            IsEnable_SetB = true;
                            IsEnable_SalesType = true;
                            IsEnable_SalesDateTime = true;
                            IsEnable_DebitDate = true;
                            IsVisAgent_Recipient = SelectedSalesType == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;

                            HideColumns = SelectedSalesType == "PICKUP" ? "0,1,7" : "1,5,6";

                        } else if (SelectedSalesStatus == "COMPLETE") {
                            var uriSourceRF = new Uri(@"/RollsMary.Share;Component/Resources/images/refund.png", UriKind.Relative);
                            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceRF);
                            LabelExt1 = Lang.Action_Refund;
                            Ext1ActionType = "REFUND";
                            Set_CommandVisibilty(CommandLst.Ext1Command);
                            Set_CommandEnable(CommandLst.Ext1Command, true);
                            IsEnable_CancelVoidReason = false;
                            IsEnable_SetA = false;
                            IsEnable_SetB = false;
                            IsVisNormal = Visibility.Collapsed;
                            IsVisPickup = Visibility.Collapsed;
                            IsVisCancelStatus = Visibility.Collapsed;
                            IsVisCancelDebitStatus = Visibility.Collapsed;
                            IsVisAgent_Recipient = SelectedSalesType == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;

                            HideColumns = SelectedSalesType == "PICKUP" ? "0,1,6" : "0,1,5,6";

                        } else if (SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") {
                            IsVisNormal = Visibility.Collapsed;
                            IsVisPickup = Visibility.Collapsed;
                            IsVisAgent_Recipient = SelectedSalesType == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;
                            IsVisCancelVoidReason = Visibility.Visible;
                            IsEnable_CancelDate = false;
                            IsEnable_CancelDebitDate = false;
                            IsEnable_CancelVoidReason = true;
                            IsEnable_SetA = false;
                            IsEnable_SetB = false;
                            if (SelectedSalesStatus == "VOID") {
                                IsVisCancelStatus = Visibility.Visible;
                            } else if (SelectedSalesStatus == "REFUND") {
                                IsVisCancelStatus = Visibility.Visible;
                                IsVisCancelDebitStatus = Visibility.Visible;
                            }
                            HideColumns = SelectedSalesType == "PICKUP" ? "0,1,6" : "0,1,5,6";
                        }
                        hasError = false;
                    }
                    //LoadUsers();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return hasError;
        }

        private GetStockSalesDtlLstRp LoadDtlLstData(long pRowID) {

            GetStockSalesDtlLstRt _rt = new GetStockSalesDtlLstRt() {
                pStockSalesRid = pRowID,
                pLang = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _stockSalesDtlLst = __repository.GetStockSalesDtlLst(_rt);

            return _stockSalesDtlLst;

        }

        private bool LoadDtlLstDataCallback(GetStockSalesDtlLstRp _stockSalesDtlLst, GetStockSalesItemLstByAgentRp _itemLstByAgentRp) {
            bool hasError = true;
            try {
                if (SelectedSalesType == "PICKUP") {
                    StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>();
                    if (_itemLstByAgentRp?.wLst?.Length > 0) {
                        GetStockSalesItemLstByAgentResult[] _lst = _itemLstByAgentRp.wLst;
                        StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_lst);
                    }
                }

                if (_stockSalesDtlLst?.msg == "OK") {
                    if (_stockSalesDtlLst.wLst?.Length > 0) {
                        GetStockSalesDtlLstResult[] _lst = _stockSalesDtlLst.wLst;
                        _stockSalesDtlLst.wLst.Foreach(result => result.wItemName = ItemList.Where(item => item.RowID == result.wItemRid).Select(s => LoginInfo.wUsrSysLang == "zh-TW" ? s.wCName : s.wEName).FirstOrDefault() ?? "");
                        _stockSalesDtlLst.wLst.Foreach(result => result.wLotNoDisplay = string.IsNullOrEmpty(result.wLotNo) ? string.Empty : result.wLotNo.Substring(result.wLotNo.IndexOf('-') + 1, result.wLotNo.Length - result.wLotNo.IndexOf('-') - 1));

                        if (SelectedSalesStatus == "OPEN") {
                            _stockSalesDtlLst.wLst.Foreach(item => item.wIsEnableDel = true);
                            if (_stockSalesDtlLst.wLst.Count() == 0) {
                                IsEnable_Warehouse = true;
                            }
                        }

                        //if (StockSalesDtlLst != null) {
                        //    StockSalesDtlLst.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
                        //}
                        StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
                        StockSalesDtlLst.CollectionChanged += StockSalesDtlLstDataCollectionChanged;

                        foreach (GetStockSalesDtlLstResult _rec in _stockSalesDtlLst.wLst) {
                            GetStockSalesDtlLstResult _rc = new GetStockSalesDtlLstResult() {
                                //TempRowID = 0,
                                RecordState = _rec.RecordState,
                                RowID = _rec.RowID,
                                wStockSalesRid = _rec.wStockSalesRid,
                                wItemName = _rec.wItemName,
                                wItemRid = _rec.wItemRid,
                                wTotalCostHKD = _rec.wTotalCostHKD,
                                wTotalPriceHKD = _rec.wTotalPriceHKD,
                                wUnitPriceHKD = _rec.wUnitPriceHKD,
                                wQty = _rec.wQty,
                                wStatus = _rec.wStatus,
                                wCrtDt = _rec.wCrtDt,
                                wCrtBy = _rec.wCrtBy,
                                wUpdDt = _rec.wUpdDt,
                                wUpdBy = _rec.wUpdBy,
                                wIsEnableDel = true,
                                wRecordCount = _rec.wRecordCount,
                                wLotNo = _rec.wLotNo,
                                wLotNoDisplay = _rec.wLotNoDisplay
                            };

                            //  Total Qty that Ordered and UnSettled
                            if (SelectedSalesType == "PICKUP" && StockSalesItemLstByAgent != null) {
                                if (!string.IsNullOrEmpty(_rec.wLotNo)) {
                                    _rc.wOrgQty = StockSalesItemLstByAgent.Where(item => item.wItemRid == _rc.wItemRid && item.wLotNo == _rc.wLotNo).Sum(s => s.wQty) ?? 0;
                                } else {
                                    _rc.wOrgQty = StockSalesItemLstByAgent.Where(item => item.wItemRid == _rc.wItemRid).Sum(s => s.wQty) ?? 0;
                                }
                                if (SelectedSalesStatus == "OPEN") {
                                    _rc.wUnSettledQty = _rc.wOrgQty - _rc.wQty;
                                    if (IsInitState)
                                        _rc.wConfirmQty = _rc.wQty;
                                    else {
                                        if ((_rc.wUnSettledQty) >= 0 || _rc.wOrgQty == 0) {
                                            _rc.wConfirmQty = System.Math.Abs(_rc.wQty);
                                        }
                                    }
                                } else {
                                    _rc.wUnSettledQty = _rc.wOrgQty;
                                }
                            }

                            StockSalesDtlLst.Add(_rc);
                            if (!__isFirstLoad)//第一次加载 都要重设原始数据，用于check click Esc button 詢問是否跳出,
                                __originalStockSalesDtlLstData.Add(_rc);
                        }

                    } else {
                        if (StockSalesDtlLst != null) {
                            StockSalesDtlLst.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
                        }
                        StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
                        StockSalesDtlLst.CollectionChanged += StockSalesDtlLstDataCollectionChanged;
                    }

                    hasError = false;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _stockSalesDtlLst.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return hasError;
        }

        private void LoadItemDtlLstData(long pRowID) {
            try {
                GetStockSalesItemLstRt _rt = new GetStockSalesItemLstRt() {
                    pStockSalesDtlRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };

                GetStockSalesItemLstRp _u = __repository.GetStockSalesItemLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        StockSalesItemLst = new DataList<GetStockSalesItemLstResult>(_u.wLst);
                    } else {
                        StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
                    }

                    if (StockSalesItemLstTmp != null) {
                        foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmp.Where(x => x.wStockSalesDtlRid == pRowID).ToList()) {
                            StockSalesItemLstTmp.Remove(_rc);
                        }
                    }

                    foreach (GetStockSalesItemLstResult _rc in StockSalesItemLst) {
                        StockSalesItemLstTmp.Add(_rc);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return;
        }

        private void LoadItemDtlLstData_Temp(long pRowID, long pTempRid) {
            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
            // Reload Temp Input Records
            if (pTempRid > 0) {
                foreach (GetStockSalesItemLstResult _rec in StockSalesItemLstTmp.Where(s => s.wStockSalesDtlRid == pTempRid)) {
                    StockSalesItemLst.Add(_rec);
                }
            } else if (pRowID > 0) {
                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmp.Where(x => x.wStockSalesDtlRid == pRowID)) {
                    StockSalesItemLst.Add(_rc);
                }
            }
            return;
        }

        private GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(string pSelectedOutWarehouse) {
            var _rp = __repository.GetStockSalesItemLstByAgent(new GetStockSalesItemLstByAgentRt() {
                pWarehouseRid = Func.ConvertStringToInt64(pSelectedOutWarehouse),
                pAgentCodeIn = UcAgentVM_Recipient.wAgentCodeIn,
                bIp = LoginInfo.wCurrentIp
            });
            return _rp;
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedServiceCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtServiceCounter)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedPaymentMethod)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPaymentMethod)));
                return false;
            } else if (StockSalesResult.wSalesDt == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesDateTime)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedDepartment?.Key)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDeptForSales)));
                return false;
            } else if (SelectedStaff == null || SelectedStaff.RowID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtStaffForSales)));
                return false;
            } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDebitAgent)));
                return false;
            } else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn) && SelectedSalesType == "PICKUP") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtRecipientAgent)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedSalesStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesStatus)));
                return false;
            } else if ((StockSalesResult.wSalesDt == null || StockSalesResult.wSalesDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesDateTime)));
                return false;
            } else if ((StockSalesResult.wDebitDt == null || StockSalesResult.wDebitDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDebitDate)));
                return false;
            } else if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && (StockSalesResult.wCancelDt == null || StockSalesResult.wCancelDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCancelDate)));
                return false;
            } else if ((SelectedSalesStatus == "REFUND") && (StockSalesResult.wCancelDebitDt == null || StockSalesResult.wCancelDebitDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCancelDate)));
                return false;
            } else if (SelectedSalesStatus == "VOID" && StockSalesResult.wCancelDt < StockSalesResult.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDate), string.Concat(Lang.wDebitDate)));
                return false;
            } else if (SelectedSalesStatus == "REFUND" && StockSalesResult.wCancelDt < StockSalesResult.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDate), string.Concat(Lang.wDebitDate)));
                return false;
            } else if (SelectedSalesStatus == "REFUND" && StockSalesResult.wCancelDebitDt < StockSalesResult.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDebitDate), string.Concat(Lang.wDebitDate)));
                return false;
            } else if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && string.IsNullOrEmpty(SelectedCancelReasonCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCancelRefundReason)));
                return false;
            } else if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && SelectedCancelReasonCd == "05" && string.IsNullOrEmpty(StockSalesResult.wCancelOtherReason)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOtherReason)));
                return false;
            }

            if (SelectedSalesStatus == "COMPLETE" && StockSalesResult.wSalesStatus == "OPEN") {
                ObservableCollection<GetStockSalesDtlLstResult> temDtl = new ObservableCollection<GetStockSalesDtlLstResult>();

                bool? isDeassign = false;
                __repository.CheckIsStockEnough(StockSalesResult.RowID, "SALES", ref isDeassign);

                if (isDeassign ?? false) {//需要重新分配

                    foreach (var item in StockSalesDtlLst) {
                        temDtl.Add((GetStockSalesDtlLstResult)Utils.CloneObject(item));
                    }

                    StockSalesItemLstTmp?.Foreach(x => { x.wStatus = 'T'; x.RecordState = "D"; });
                    if (SelectedSalesType == "NORMAL") {
                        foreach (var item in temDtl) {
                            DelData(item);
                            ItemId = item.wItemRid.ToString();
                            wQty = item.wQty;
                            NewItemDtl();
                        }
                    }

                    if (SelectedSalesType == "PICKUP") {
                        foreach (var item in temDtl) {
                            DelData(item);
                            SelectedItem_PickupId = item.wItemRid.ToString();
                            PickupSelected();
                            StockSalesDtlLst.Where(result => result.wItemRid == item.wItemRid).Foreach(result => result.wConfirmQty = item.wConfirmQty);
                        }
                    }
                }

                StockSalesResult.wPickupDt = DateTime.Now.Date;// 要加入「取貨日期」 -> 確認銷售的日期
            }

            return base.Before_SaveCommand();
        }
        private bool ValidateAutoComplete() {
            //扣數服務櫃檯
            if (SelectedServiceStrCounter == null) {
                Provider.ServiceCounterSuggestionProvider _serviceCounterLst = new Provider.ServiceCounterSuggestionProvider();
                if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && _serviceCounterLst.ServiceCounterList != null) {
                    if (_serviceCounterLst.ServiceCounterList.Count(obj => obj.Title == ServiceStrCounterName) == 0) {
                        ServiceStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtQueryDebitServiceCounter)));
                        return false;
                    } else {
                        SelectedServiceStrCounter = _serviceCounterLst.ServiceCounterList.FirstOrDefault(dl => dl.Title == ServiceStrCounterName);
                    }
                } else if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && (_serviceCounterLst.ServiceCounterList == null)) {
                    ServiceStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtQueryDebitServiceCounter)));
                    return false;
                }
            }
            //出貨倉庫 
            if (Selectedhouse == null) {
                if (!string.IsNullOrWhiteSpace(HouseName) && OutWarehouseLst != null && OutWarehouseLst.Count > 0) {
                    if (OutWarehouseLst.Count(obj => obj.Title == HouseName) == 0) {
                        HouseName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wOutWarehouse)));
                        return false;
                    } else {
                        Selectedhouse = OutWarehouseLst.FirstOrDefault(dl => dl.Title == HouseName);
                    }
                } else if (!string.IsNullOrWhiteSpace(HouseName) && (OutWarehouseLst == null || OutWarehouseLst.Count == 0)) {
                    HouseName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wOutWarehouse)));
                    return false;
                }
            }
            //銷售部門
            if (SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(DepartmentName) && DepartmentLst != null && DepartmentLst.Count > 0) {
                    if (DepartmentLst.Count(obj => obj.Title == DepartmentName) == 0) {
                        DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtDeptForSales)));
                        return false;
                    } else {
                        SelectedDepartment = DepartmentLst.FirstOrDefault(dl => dl.Title == DepartmentName);
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartmentName) && (DepartmentLst == null || DepartmentLst.Count == 0)) {
                    DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtDeptForSales)));
                    return false;
                }
            }
            //類別
            if (SelectedCategory == null) {
                if (!string.IsNullOrWhiteSpace(ItemCategoryName) && CategoryLst != null && CategoryLst.Count > 0) {
                    if (CategoryLst.Count(obj => obj.Title == ItemCategoryName) == 0) {
                        ItemCategoryName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtItemCategory)));
                        return false;
                    } else {
                        SelectedCategory = CategoryLst.FirstOrDefault(dl => dl.Title == ItemCategoryName);
                    }
                } else if (!string.IsNullOrWhiteSpace(ItemCategoryName) && (CategoryLst == null || CategoryLst.Count == 0)) {
                    ItemCategoryName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtItemCategory)));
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
            //提貨-貨品類別
            if (SelectedCategory_Pickup == null) {
                if (!string.IsNullOrWhiteSpace(CategoryLst_PickupName) && CategoryLst_Pickup != null && CategoryLst_Pickup.Count > 0) {
                    if (CategoryLst_Pickup.Count(obj => obj.Title == CategoryLst_PickupName) == 0) {
                        CategoryLst_PickupName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtItemCategory)));
                        return false;
                    } else {
                        SelectedCategory_Pickup = CategoryLst_Pickup.FirstOrDefault(dl => dl.Title == CategoryLst_PickupName);
                    }
                } else if (!string.IsNullOrWhiteSpace(CategoryLst_PickupName) && (CategoryLst_Pickup == null || CategoryLst_Pickup.Count == 0)) {
                    CategoryLst_PickupName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtItemCategory)));
                    return false;
                }
            }
            //提貨-產品名稱
            if (SelectedItem_Pickup == null) {
                if (!string.IsNullOrWhiteSpace(ItemLst_PickupName) && ItemLst_Pickup != null && ItemLst_Pickup.Count > 0) {
                    if (ItemLst_Pickup.Count(obj => obj.Title == ItemLst_PickupName) == 0) {
                        ItemLst_PickupName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wItemName)));
                        return false;
                    } else {
                        SelectedItem_Pickup = ItemLst_Pickup.FirstOrDefault(dl => dl.Title == ItemLst_PickupName);
                    }
                } else if (!string.IsNullOrWhiteSpace(ItemLst_PickupName) && (ItemLst_Pickup == null || ItemLst_Pickup.Count == 0)) {
                    ItemLst_PickupName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wItemName)));
                    return false;
                }
            }
            //提貨-貨品批次
            if (SelectedLotNo_Pickup == null) {
                if (!string.IsNullOrWhiteSpace(LotNoLst_PickupName) && LotNoLst_Pickup != null && LotNoLst_Pickup.Count > 0) {
                    if (LotNoLst_Pickup.Count(obj => obj.Title == LotNoLst_PickupName) == 0) {
                        LotNoLst_PickupName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wLotNo)));
                        return false;
                    } else {
                        SelectedLotNo_Pickup = LotNoLst_Pickup.FirstOrDefault(dl => dl.Title == LotNoLst_PickupName);
                    }
                } else if (!string.IsNullOrWhiteSpace(LotNoLst_PickupName) && (LotNoLst_Pickup == null || LotNoLst_Pickup.Count == 0)) {
                    LotNoLst_PickupName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wLotNo)));
                    return false;
                }
            }
            return true;
        }
        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "COMPLETE":
                    if (StockSalesDtlLst == null || StockSalesDtlLst.Count() <= 0) {
                        ShowMessage(DialogType.Warning, Lang.msgInvalidData_NoSalesDtl_CompleteStatus);
                        return;
                    }
                    __isClickComplete = true;
                    SelectedSalesStatus = "COMPLETE";
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    break;
                case "REFUND":
                    SelectedSalesStatus = "REFUND";
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    IsVisCancelVoidReason = Visibility.Visible;
                    IsVisCancelStatus = Visibility.Visible;
                    IsVisCancelDebitStatus = Visibility.Visible;
                    IsEnable_CancelVoidReason = true;
                    IsEnable_CancelDate = true;
                    IsEnable_CancelDebitDate = true;
                    StockSalesResult.wCancelDt = DateTime.Now;
                    StockSalesResult.wCancelDebitDt = DateTime.Now;
                    break;
            }
        }
        public override void Run_Ext2Command() {
            switch (Ext2ActionType) {
                case "VOID":
                    SelectedSalesStatus = "VOID";
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    IsVisCancelVoidReason = Visibility.Visible;
                    IsVisCancelStatus = Visibility.Visible;
                    IsEnable_CancelVoidReason = true;
                    IsEnable_CancelDate = true;
                    StockSalesResult.wCancelDt = DateTime.Now;
                    break;
            }
        }
        public async override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        IsVisEditMode = Visibility.Visible;

                        await Task.Factory.StartNew(() => this.LoadSalesStatus());
                        await this.LoadData(CurrentRid);

                        if (StockSalesDtlLst != null && StockSalesDtlLst.Count() > 0) {
                            __isReloadGrid = true;
                            StockSalesDtlLstResult = StockSalesDtlLst.FirstOrDefault();
                        }
                        SelectedSalesStatus = "OPEN";
                    } else {
                        Run_CloseCommand();
                    }
                } else {
                    if (__isClickComplete) {//点击了完成 但没保存成功的
                        SelectedSalesStatus = "OPEN";
                        Set_CommandEnable(CommandLst.Ext1Command, true);
                        Set_CommandEnable(CommandLst.Ext2Command, true);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
                __isClickComplete = false;
            }
            base.Run_SaveCommand();
        }

        #region ListViewExportAllCommand
        public override void Run_ListViewExportAllCommand(object pListView) {
            //this.IsBusy = true;
            //var list = this.LoadDtlLstData(CurrentRid, 1, int.MaxValue);
            //if (list?.Any() == true) {
            //    ExportToExcel.ExportFromListView<GetStockSalesDtlLstResult>(pListView as ListView, list);
            //}
            //base.Run_ListViewExportAllCommand(pListView);
            //this.IsBusy = false;
        }
        #endregion

        private bool SaveResults() {
            try {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Stock Sales Detail - Missing UpdateUserRid", ParamIn.bActionType.ToString()));
                    return false;
                }

                StockSalesResult.wDebitCounterRid = Func.ConvertStringToInt64(SelectedServiceCounter);
                StockSalesResult.wDebitCompNo = SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == StockSalesResult.wDebitCounterRid).wRollexCompNo;
                StockSalesResult.RowID = CurrentRid;
                StockSalesResult.wOutWarehouseRid = Convert.ToInt64(SelectedOutWarehouse);
                StockSalesResult.wPaymentMethod = SelectedPaymentMethod;
                StockSalesResult.wGiftReasonCd = SelectedGiftReasonCd;
                StockSalesResult.wDebitAgentCodeIn = UcAgentVM.wAgentCodeIn;
                StockSalesResult.wRecipientAgentCodeIn = SelectedSalesType == "PICKUP" ? UcAgentVM_Recipient.wAgentCodeIn : "";
                StockSalesResult.wSalesStatus = SelectedSalesStatus;
                StockSalesResult.wStatus = Convert.ToChar(SelectedStatus);
                StockSalesResult.wSalesDeptCd = SelectedDepartment.Key;
                StockSalesResult.wSalesmanRid = SelectedStaff.RowID;
                StockSalesResult.wSalesType = SelectedSalesType;
                StockSalesResult.wCancelReasonCd = SelectedCancelReasonCd;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockSalesResult.wCrtBy = (long)base.UpdateUserRid;
                }
                StockSalesResult.wUpdBy = (long)base.UpdateUserRid;
                StockSalesResult.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                ActionInventoryStockSalesRt _rt = new ActionInventoryStockSalesRt();
                GetStockSalesResult[] _lst = new GetStockSalesResult[1];
                _lst[0] = StockSalesResult;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                // Sales Details List
                ObservableCollection<GetStockSalesDtlLstResult> _dtl = new ObservableCollection<GetStockSalesDtlLstResult>();
                foreach (GetStockSalesDtlLstResult _rc in StockSalesDtlLst) {
                    _rc.wCrtBy = (long)base.UpdateUserRid;
                    _rc.wUpdBy = (long)base.UpdateUserRid;

                    if (_rc.wQty == 0 && _rc.TempRowID == 0) {                  // that is already in DB
                        _rc.RecordState = "D";
                        _dtl.Add(_rc);
                    } else if (_rc.wQty > 0) {                              // 1. only accept Qty>0, 2. it would skip new record but Qty=0
                        //_rc.RecordState = _rc.RecordState == "N" ? "U" : _rc.RecordState;
                        _dtl.Add(_rc);
                    }
                }
                foreach (GetStockSalesDtlLstResult _rc in StockSalesDtlDelLstData) {
                    _rc.wCrtBy = (long)base.UpdateUserRid;
                    _rc.wUpdBy = (long)base.UpdateUserRid;
                    _dtl.Add(_rc);
                }
                if (_dtl != null && _dtl.Count > 0) {
                    _rt.pDtlLst = _dtl.ToArray();
                }

                // Item List
                ObservableCollection<GetStockSalesItemLstResult> _item = new ObservableCollection<GetStockSalesItemLstResult>();
                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmp) {
                    _rc.RecordState = _rc.RecordState == "N" ? "U" : _rc.RecordState;
                    _rc.wCrtBy = (long)base.UpdateUserRid;
                    _rc.wUpdBy = (long)base.UpdateUserRid;
                    _item.Add(_rc);
                }

                //添加 不是新增 ,但被删除的item
                foreach (var itemTmp in __originalStockSalesItemLstTmp) {
                    if (itemTmp.RowID > 9999 && _rt.pDtlLst.Any(result => result.RowID == itemTmp.wStockSalesDtlRid && (result.RecordState == "D" || result.RecordState == "U"))) {
                        itemTmp.RecordState = "D";
                        itemTmp.wCrtBy = (long)base.UpdateUserRid;
                        itemTmp.wUpdBy = (long)base.UpdateUserRid;
                        _item.Add(itemTmp);
                    }
                }

                if (_item != null && _item.Count > 0) {
                    _rt.pItemLst = _item.ToArray();
                }

                //判斷如果是特殊操作：客户新增dtl数据后，没有按save 直接按完成，这样的操作要先存儲 dtl數據，否則付款方式为 公司送客 就会没有在送礼/特批那里产生一条数据 
                if (__isClickComplete && SelectedPaymentMethod == "GC" && _rt?.pDtlLst.Count() > 0) {

                    _rt.pDtlLst.Remove(item => item.RowID < 9999 && item.RecordState == "D");

                    if (_rt.pDtlLst?.Count() > 0 && (_rt.pDtlLst.Any(result => result.wStockSalesRid == 0) || (StockSalesResult.wTotalCost != __originalStockSalesResultData.wTotalCost))) {
                        try {

                            var _count = _rt.pDtlLst.Count();
                            SetStockSalesDtlRt _setRt = new SetStockSalesDtlRt();
                            GetStockSalesDtlResult[] _dtlLst = new GetStockSalesDtlResult[_count];

                            _dtlLst = _rt.pDtlLst.Select(x => {
                                var item = new GetStockSalesDtlResult();
                                RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                                return item;
                            }).ToArray();

                            _dtlLst.Foreach(item => item.wStockSalesRid = StockSalesResult.RowID);

                            _setRt.pLst = _dtlLst;
                            _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                            _setRt.pCompNo = LoginInfo.wCompNo;
                            _setRt.bIp = LoginInfo.wCurrentIp;
                            SetStockSalesDtlRp _setRp = __repository.SetStockSalesDtl(_setRt);

                            if (!_setRp.msg.Equals("OK")) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details - Save", ParamIn.bActionType.ToString(), _setRp.msg));
                            } else {
                                if (_rt.pDtlLst.Any(result => result.wStockSalesRid == 0)) {

                                    var _dtlrp = this.LoadDtlLstData(StockSalesResult.RowID);

                                    foreach (var item in _rt.pDtlLst.Where(obj => obj.wStockSalesRid == 0 && obj.RecordState == "I")) {
                                        item.RecordState = "U";
                                        item.RowID = _dtlrp.wLst.FirstOrDefault(obj => obj.wItemRid == item.wItemRid).RowID;
                                        item.wStockSalesRid = StockSalesResult.RowID;
                                    }
                                }
                            }
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Details - Save", ex.Message));
                        }
                    }

                }

                ActionInventoryStockSalesRp _rp = __repository.ActionInventoryStockSales(_rt);
                if (!_rp.msg.Equals("OK")) {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                        return false;
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), _rp.msg));
                        return false;
                    }
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        StockSalesResult.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = StockSalesResult.RowID;
                        //LoadDtlLstData(CurrentRid);
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        #region Del Record
        private async Task<bool> DelItem(object pRecord) {
            bool hasError = true;
            try {
                GetStockSalesDtlLstResult _result = pRecord as GetStockSalesDtlLstResult;
                _result.RecordState = "D";
                SetStockSalesDtlRt _setRt = new SetStockSalesDtlRt();
                GetStockSalesDtlResult[] _dtlLst = new GetStockSalesDtlResult[1];
                _dtlLst[0] = Utils.CastWithPropertyNames<GetStockSalesDtlResult>(_result);
                _setRt.pLst = _dtlLst;
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.pCompNo = LoginInfo.wCompNo;
                _setRt.bIp = LoginInfo.wCurrentIp;
                SetStockSalesDtlRp _setRp = await Task.Factory.StartNew(() => __repository.SetStockSalesDtl(_setRt));

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    hasError = false;
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                hasError = false;
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Details - Delete", ex.Message));
            }
            return hasError;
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

        private ObservableCollection<Option> LoadPaymentMethod() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PAYMENT_TYPE_INVENTORY"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }

        private void LoadSalesStatus() {
            if (SalesStatusLstRp == null) {
                SalesStatusLstRp = this.LoadSalesSatusLst();
            }

            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            // add current status
            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_SALES") && x.wCode.Equals(SelectedSalesStatus)).FirstOrDefault().wTitle, Key = SelectedSalesStatus });

            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (SalesStatusLstRp?.wLst?.Length > 0) {
                    foreach (GetProcessLst_InventoryResult result in SalesStatusLstRp.wLst.Where(q => q.wPreviousStepValue == SelectedSalesStatus).ToList())
                        _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("INVENTORY_SALES") && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                }
            }
            SalesStatusLst = _lst;
        }

        private GetProcessLstRp LoadSalesSatusLst() {
            var _rp = __repository.GetProcessLst(new GetProcessLstRt() {
                pScopeType = "STATE",
                pProcessType = "INVENTORY_SALES",
                bIp = LoginInfo.wCurrentIp
            });
            return _rp;
        }

        private List<GetWarehouseLstResult> LoadOutWarehouse() {
            var _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() {
                pRowID = 0,
                pName = "",
                pDepartmentCode = "",
                pCounterRid = 0,
                pIsDefault = ' ',
                pWarehouseRidXML = null,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = 99999,
                bIp = LoginInfo.wCurrentIp
            });
            return _rp?.wLst?.ToList();

        }

        private ObservableCollection<Option> LoadDepartment() {
            return new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);
        }

        public void OnGetStaffSalesCommand(string pInputStaff) {
        }

        private GetItemCategoryLstResult[] LoadCategory_Pickup() {
            var _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() {
                pName = "",
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            });

            return _rp?.wLst;
        }

        private void LoadItem() {
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                var _result = ItemList.Where(item => item.wCategoryRid.ToString() == SelectedCategoryId && item.wStatus == 'A');
                if (_result?.Count() > 0) {
                    _lst.AddRange(_result.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));
                }
                ItemLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadItem_Pickup() {
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();

                _lst.Add(new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 });
                if (!IsInitState && string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn)) {
                    ItemLst_Pickup = _lst;
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                    return;
                }

                var _result = ItemList.Where(item => item.wCategoryRid.ToString() == SelectedCategory_PickupId && item.wStatus == 'A');
                if (_result?.Count() > 0) {
                    _lst.AddRange(_result.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));
                }

                ItemLst_Pickup = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private List<GetItemLstResult> LoadItemList() {
            var _rp = __repository.GetItemLst(new GetItemLstRt() {
                pName = "",
                pIsSerialItem = ' ',
                pStatus = ' ',
                pBarcode = "",
                pCategoryRid = Convert.ToInt64(SelectedCategoryId == "" ? "-1" : SelectedCategoryId),
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            });

            return _rp?.wLst?.ToList();
        }

        private ObservableCollection<Option> LoadCompany() {
            ObservableCollection<Option> strList = new ObservableCollection<Option>();
            strList.Add(new Option { Title = string.Empty, Key = "" });
            if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                foreach (UcCompanyModel result in SysInfo.UcCompany)
                    if (result.wCageCodeIn != null) {
                        if (LoginInfo.wUsrSysLang.ToLower().Equals("en-gb")) {
                            strList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                        } else {
                            strList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                        }
                    }
            }
            return strList;
        }
        private void LoadLotNo() {
            var _lotNoLst = new ObservableCollection<Option>();
            _lotNoLst.Add(new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 });
            if (StockSalesItemLstByAgent == null || StockSalesItemLstByAgent.Count() <= 0) {
                var _rp = this.GetStockSalesItemLstByAgent(SelectedOutWarehouse);
                if (_rp != null && _rp.wLst.Count() > 0) {
                    GetStockSalesItemLstByAgentResult[] _lst = _rp.wLst;
                    StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_lst);
                }

            }
            if (StockSalesItemLstByAgent?.Count() > 0) {

                _lotNoLst.AddRange(StockSalesItemLstByAgent.GroupBy(item => item.wLotNo).OrderBy(item => item.Key).Select(item => new Option { Title = item.Key, Key = item.Key }));
            }

            LotNoLst_Pickup = _lotNoLst;
        }
        private async void SearchBarcode() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputBarcode)) {
                    var _rt = new GetItemByKeyRt() {
                        pBarcode = InputBarcode,
                        pSerialNum = "",
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetItemByKeyResult[] _result = await Task.Factory.StartNew(() => this.GetItemByKeyLst(_rt));
                    if (_result?.Length > 0) {
                        SelectedCategoryId = _result.FirstOrDefault().wCategoryRid.ToString();
                        ItemId = _result.FirstOrDefault().RowID.ToString();
                    } else {
                        ShowMessage(DialogType.Information, Lang.wBarcode + " - " + Lang.global_msgInfoNotFound);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private async void SearchSerialNo() {
            IsBusy = true;
            try {
                if (!string.IsNullOrEmpty(InputSerialNo)) {
                    var _rt = new GetItemByKeyRt() {
                        pBarcode = "",
                        pSerialNum = InputSerialNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetItemByKeyResult[] _result = await Task.Factory.StartNew(() => this.GetItemByKeyLst(_rt));
                    if (_result?.Length > 0) {
                        SelectedCategoryId = _result.FirstOrDefault().wCategoryRid.ToString();
                        ItemId = _result.FirstOrDefault().RowID.ToString();
                    } else {
                        ShowMessage(DialogType.Information, Lang.wSerialNo + " - " + Lang.global_msgInfoNotFound);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private GetItemByKeyResult[] GetItemByKeyLst(GetItemByKeyRt _rt) {
            var _rp = __repository.GetItemByKey(new GetItemByKeyRt() {
                pBarcode = "",
                pSerialNum = InputSerialNo,
                bIp = LoginInfo.wCurrentIp
            });
            return _rp?.wLst;
        }

        private void CleanDetailsInput(string Type) {
            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (SelectedSalesStatus == "OPEN" && StockSalesDtlLst != null && StockSalesDtlLst.Count() > 0) {
                    foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLst.Where(s => s.TempRowID == 0)) {
                        _rec.RecordState = "D";
                        StockSalesDtlDelLstData.Add(_rec);
                    }
                    StockSalesResult.wSalesTotalPrice = 0;
                    StockSalesResult.wExpenseAmount = 0;
                }
            }
            if (SelectedSalesType == "PICKUP") {
                SelectedCategory_PickupId = "";
                SelectedItem_PickupId = "";
            }

            TempRid = 0;
            if (Type == "SelectedSalesType")//选择仓库 不需要清空提货户口
                UcAgentVM_Recipient.Reset();
            StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
            StockSalesItemLstTmp = new DataList<GetStockSalesItemLstResult>();
            IsEnable_Warehouse = true;
        }
        #region original Data
        private void SetOriginalData() {
            __originalSelectedCancelReasonCd = SelectedCancelReasonCd;
            __originalServiceStrCounterName = SelectedServiceStrCounter?.Key;
            __originalSelectedSalesType = SelectedSalesType;
            __originalHouseName = Selectedhouse?.Key;
            __originalSelectedPaymentMethod = SelectedPaymentMethod;
            __originalSelectedGiftReasonCd = SelectedGiftReasonCd;
            __originalDepartmentName = SelectedDepartment?.Key;
            __originalcmbStaffText = wStaffName;
            __originalSelectedCategory_Pickup = SelectedCategory_PickupId;
            __originalSelectedItem_Pickup = SelectedItem_PickupId;
            __originalInputBarcode = InputBarcode;
            __originalInputSerialNo = InputSerialNo;
            __originalSelectedCategory = SelectedCategoryId;
            __originalSelectedItem = ItemId;
            __originalUcAgentVM_RecipientCodeIn = UcAgentVM_Recipient?.wAgentCodeIn;
            __origianlUcAgentVMCodeIn = UcAgentVM?.wAgentCodeIn;
            __originalStockSalesResultData = (GetStockSalesResult)RollsMary.Share.Utils.CloneObject(StockSalesResult);
            __origianStatus = SelectedSalesStatus;
            if (__originalStockSalesResultData == null)
                __originalStockSalesResultData = new GetStockSalesResult();
        }

        private bool CompareOriginalData() {
            if (__originalSelectedCancelReasonCd != SelectedCancelReasonCd)
                return false;
            if (__originalServiceStrCounterName != SelectedServiceStrCounter?.Key)
                return false;
            if (__originalSelectedSalesType != SelectedSalesType)
                return false;
            if (__originalHouseName != Selectedhouse?.Key)
                return false;
            if (__originalSelectedPaymentMethod != SelectedPaymentMethod)
                return false;
            if (__originalSelectedGiftReasonCd != SelectedGiftReasonCd)
                return false;
            if (__originalDepartmentName != SelectedDepartment?.Key)
                return false;
            if (__originalcmbStaffText != wStaffName)
                return false;
            if (StockSalesResult.wSalesDt != __originalStockSalesResultData.wSalesDt)
                return false;
            if (StockSalesResult.wCancelDt != __originalStockSalesResultData.wCancelDt)
                return false;
            if (StockSalesResult.wDebitDt != __originalStockSalesResultData.wDebitDt)
                return false;
            if (StockSalesResult.wCancelDebitDt != __originalStockSalesResultData.wCancelDebitDt)
                return false;
            if (StockSalesResult.wCancelOtherReason != __originalStockSalesResultData.wCancelOtherReason)
                return false;
            if (StockSalesResult.wCurrCode != __originalStockSalesResultData.wCurrCode)
                return false;
            if (StockSalesResult.wSalesTotalPrice != __originalStockSalesResultData.wSalesTotalPrice)
                return false;
            if (StockSalesResult.wExpenseAmount != __originalStockSalesResultData.wExpenseAmount)
                return false;
            if (__originalSelectedCategory_Pickup != SelectedCategory_PickupId)
                return false;
            if (__originalSelectedItem_Pickup != SelectedItem_PickupId)
                return false;
            if (__originalInputBarcode != InputBarcode)
                return false;
            if (__originalInputSerialNo != InputSerialNo)
                return false;
            if (__originalSelectedCategory != SelectedCategoryId)
                return false;
            if (__originalSelectedItem != ItemId)
                return false;
            if (__originalUcAgentVM_RecipientCodeIn != UcAgentVM_Recipient?.wAgentCodeIn)
                return false;
            if (__origianlUcAgentVMCodeIn != UcAgentVM?.wAgentCodeIn)
                return false;
            if (__originalStockSalesDtlLstData.Count != (StockSalesDtlLst?.Count ?? 0))
                return false;
            if (__origianStatus != SelectedSalesStatus)
                return false;
            if (StockSalesDtlLst != null)
                foreach (var item in StockSalesDtlLst) {
                    foreach (var p in __originalStockSalesDtlLstData) {
                        if (item.RowID == p.RowID && item.wConfirmQty != p.wConfirmQty) {
                            return false;
                        }
                    }
                }
            return true;
        }

        #endregion      

        private void LoadPurchase(object pRecord) {
            PurchaseByLotResult = new GetPurchaseByLotNoResult();
            GetStockSalesDtlLstResult result = (GetStockSalesDtlLstResult)pRecord;
            if (!string.IsNullOrEmpty(result?.wLotNo)) {
                var _rp = __repository.GetPurchaseByLotNo(new GetPurchaseByLotNoRt() {
                    pLotNo = result.wLotNo,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    GetPurchaseByLotNoResult[] _lst = _rp.wLst;
                    PurchaseByLotResult = _lst.FirstOrDefault();
                    IsVisItemDetail = Visibility.Visible;
                }
            } else {
                IsVisItemDetail = Visibility.Collapsed;
            }
        }

        private void SelectedData(object pRecord) {
            GetStockSalesDtlLstResult result = (GetStockSalesDtlLstResult)pRecord;
            if (SelectLotNoLstTemp.Contains(result) == false) {
                SelectLotNoLstTemp.Add(result);
            } else {
                SelectLotNoLstTemp.RemoveAll(x => x.wLotNo == result.wLotNo && x.wItemRid == result.wItemRid);
            }
        }

        private void OkCommand(object pRecord) {
            if (StockSalesDtlLst == null)
                StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();

            foreach (var item in SelectLotNoLstTemp) {
                if (StockSalesDtlLst.Count(x => x.wLotNo == item.wLotNo && x.wItemRid == item.wItemRid) == 0) {
                    StockSalesDtlLst.Add((GetStockSalesDtlLstResult)RollsMary.Share.Utils.CloneObject(item));
                }
            }

            IsEnable_Warehouse = string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN" ? true : false;
            UcAgentVM_Recipient.wIsEnabled = false;

            SelectedCategory_PickupId = "";
            SelectedItem_PickupId = "";
            SelectedCategory_Pickup = null;
            SelectedItem_Pickup = null;

            // Call Item List
            StockSalesDtlLstResult = StockSalesDtlLst.FirstOrDefault();

            StockSalesDtlLst?.ToList().ForEach(fe => fe.wConfirmQty = fe.wOrgQty);
        }
    }

    public sealed class TabItem {
        public ObservableCollection<GetStockSalesDtlLstResult> DataList { get; set; }
        public string TabHeader { get; set; }
        public string Content { get; set; }

        private bool __isAllSelected;
        public bool IsAllSelected {
            get { return __isAllSelected; }
            set {
                __isAllSelected = value;
                SelectAllCommand();
                if (!__isAllSelected) {
                    DataList?.Foreach(item => item.wIsSelected = false);
                }
            }
        }

        private void SelectAllCommand() {

            if (IsAllSelected)
                StockSalesDtlViewModel.SelectLotNoLstTemp = DataList.Foreach(item => item.wIsSelected = true).ToList();
            else
                StockSalesDtlViewModel.SelectLotNoLstTemp = new List<GetStockSalesDtlLstResult>();

        }

        //if miss it, the typeName will return.
        public override string ToString() {
            //return TabHeader.ToString();
            return string.Empty;
        }
    }

}
