using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.Global.Constants;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Linq;
using System.Windows;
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
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            if (_UcAgentVM_Recipient != null) {
                _UcAgentVM_Recipient.Reset();
                _UcAgentVM_Recipient = null;
            }

            if (__StockSalesDtlLstData != null) {
                __StockSalesDtlLstData.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
            }
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StockSalesDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IInventoryRepository _repository;
        private string _lastWarehouse = string.Empty;
        private bool _isUpdateGrid = false;
        private bool _isReloadGrid = false;
        private bool isReadOnly = false;
        private bool _isFirstLoad;
        private bool _isClickComplete;
        #endregion original private properties

        #region original data
        private GetStockSalesResult __originalStockSalesResultData;
        private ObservableCollection<GetStockSalesDtlLstResult> __originalStockSalesDtlLstData;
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
        #endregion

        public StockSalesDtlViewModel(IInventoryRepository pRepository) {
            _repository = pRepository;
        }

        //private UcPagerViewModel __UcPagerVM;
        //public UcPagerViewModel UcPagerVM {
        //    get {
        //        if (__UcPagerVM == null) {
        //            __UcPagerVM = new UcPagerViewModel();
        //            //__UcPagerVM.PageSize = 999;
        //            __UcPagerVM.PageNum = 1;
        //            __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
        //        }
        //        return __UcPagerVM;
        //    }
        //}

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";

                }
                return _UcAgentVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM_Recipient;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM_Recipient {
            get {

                if (_UcAgentVM_Recipient == null) {
                    _UcAgentVM_Recipient = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM_Recipient.IncludeTerminate = "I";
                }
                return _UcAgentVM_Recipient;
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private ObservableCollection<Option> __cancelReasonLst;
        public ObservableCollection<Option> CancelReasonLst {
            get { return this.__cancelReasonLst; }
            set {
                Set(() => CancelReasonLst, ref __cancelReasonLst, value);
            }
        }

        private ObservableCollection<Option> __serviceCountLst;

        public ObservableCollection<Option> ServiceCountLst {
            get { return this.__serviceCountLst; }
            set {
                Set(() => ServiceCountLst, ref __serviceCountLst, value);
            }
        }

        private string __selectedServiceCounter;

        public string selectedServiceCounter {
            get { return this.__selectedServiceCounter; }
            set {
                Set(() => selectedServiceCounter, ref __selectedServiceCounter, value);
            }
        }

        private Option __selectedServiceStrCounter;

        public Option SelectedServiceStrCounter {
            get {
                return __selectedServiceStrCounter;
            }
            set {
                Set(() => SelectedServiceStrCounter, ref __selectedServiceStrCounter, value);
                selectedServiceCounter = value != null ? value.Key : string.Empty;
            }
        }

        private bool __isServiceCounterEnable = true;

        public bool IsServiceCounterEnable {
            get { return this.__isServiceCounterEnable; }
            set {
                Set(() => IsServiceCounterEnable, ref __isServiceCounterEnable, value);
            }
        }

        private Option __selectedCompNo;
        public Option SelectedCompNo {
            get { return this.__selectedCompNo; }
            set {
                Set(() => SelectedCompNo, ref __selectedCompNo, value);
                SelectedDebitCompNo = value != null ? Convert.ToInt32(value.Key) : 0;
            }
        }

        private ObservableCollection<Option> __CompNoLst;
        public ObservableCollection<Option> CompNoLst {
            get { return this.__CompNoLst; }
            set {
                Set(() => CompNoLst, ref __CompNoLst, value);
            }
        }

        private int _SelectedDebitCompNo;
        public int SelectedDebitCompNo {
            get { return this._SelectedDebitCompNo; }
            set {
                Set(() => SelectedDebitCompNo, ref _SelectedDebitCompNo, value);
            }
        }

        private Option __selectedDepartment;

        public Option SelectedDepartment {
            get {
                return __selectedDepartment;
            }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                wDepartment = value != null ? value.Key : string.Empty;
            }
        }

        private Provider.WarehouseSuggestionProvider __OutWarehouseProvider;
        public Provider.WarehouseSuggestionProvider OutWarehouseProvider {
            get { return __OutWarehouseProvider; }
            set { Set(() => OutWarehouseProvider, ref __OutWarehouseProvider, value); }
        }

        private ObservableCollection<Option> __OutWarehouseList;
        public ObservableCollection<Option> OutWarehouseList {
            get { return this.__OutWarehouseList; }
            set {
                Set(() => OutWarehouseLst, ref __OutWarehouseLst, value);
                if (value != null) {
                    this.OutWarehouseProvider = new Provider.WarehouseSuggestionProvider(value?.Select(warehouseLst => new Option { Key = warehouseLst.Key, Title = warehouseLst.Title }).ToList());
                }
            }
        }

        private List<GetWarehouseLstResult> __WarehouseLstResultData;
        public List<GetWarehouseLstResult> WarehouseLstResultData {
            get { return __WarehouseLstResultData; }
            set {
                Set(() => WarehouseLstResultData, ref __WarehouseLstResultData, value);
                RaisePropertyChanged("GetWarehouseLstResultData");
            }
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


        private string __wStaff;

        public string wStaff {
            get { return this.__wStaff; }
            set {
                Set(() => wStaff, ref __wStaff, value);
            }
        }

        private bool __isUpdate;
        public bool IsUpdate {
            get { return this.__isUpdate; }
            set {
                Set(() => IsUpdate, ref __isUpdate, value);
            }
        }

        private string __wStaffName;

        public string wStaffName {
            get { return this.__wStaffName; }
            set {
                Set(() => wStaffName, ref __wStaffName, value);
            }
        }

        private string __wDepartment;

        public string wDepartment {
            get { return this.__wDepartment; }
            set {
                if (__wDepartment == value)
                    return;

                Set(() => wDepartment, ref __wDepartment, value);
                if (!IsUpdate) {
                    if (!string.IsNullOrEmpty(__wDepartment)) {
                        MUsersLists = _repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (MUsersLists.msg.Equals("OK") && MUsersLists.wRecordCount > 0) {
                            StaffLst = MUsersLists.wLst.ToList();
                            __tmpStaffLst = StaffLst.Select(s => s).ToList();
                        }
                    } else {
                        StaffLst = new List<GetUsers_ByDeptResult>();
                        __tmpStaffLst = new List<GetUsers_ByDeptResult>();
                        wStaffName = string.Empty;
                        wStaff = string.Empty;
                    }
                }
                if (!string.IsNullOrEmpty(__wDepartment)) {
                    MUsersLists = _repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (MUsersLists.msg.Equals("OK") && MUsersLists.wRecordCount > 0) {
                        StaffLst = MUsersLists.wLst.ToList();
                        __tmpStaffLst = StaffLst.Select(s => s).ToList();
                    }
                }
            }
        }

        private ObservableCollection<Option> __departmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
            }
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
            get {
                return __comboText;
            }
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
                    if (!string.IsNullOrEmpty(value))
                        StaffLst = __tmpStaffLst.Where(obj => obj.wCName.ToLower().Contains(value.ToLower())).ToList();
                    else
                        StaffLst = __tmpStaffLst.ToList();
                }

                if (!IsInitState) {
                    ComboText = value;
                }
                RaisePropertyChanged("ShowStaffDropDown");
            }
        }

        private List<GetUsers_ByDeptResult> __tmpStaffLst;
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
            get {
                return __wTotalPriceHKD;
            }
            set {
                Set(() => wTotalPriceHKD, ref __wTotalPriceHKD, value);
            }
        }

        private int __wQty;
        public int wQty {
            get {
                return __wQty;
            }
            set {
                Set(() => wQty, ref __wQty, value);
            }
        }
        #endregion



        private Visibility __IsVisEditMode;
        public Visibility IsVisEditMode {
            get { return __IsVisEditMode; }
            set {
                Set(() => IsVisEditMode, ref __IsVisEditMode, value);
            }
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
                    IsEnable_Pickup = false;
                    HideColumns = "4,5";
                } else {
                    IsVisNormal = Visibility.Collapsed;
                    IsVisPickup = Visibility.Visible;
                    IsEnable_GridDel = true;
                    IsVisAgent_Recipient = Visibility.Visible;
                    IsEnable_Pickup = true;
                    HideColumns = "0,6";
                    UcAgentVM_Recipient.wIsEnabled = true;

                    SelectedCategory_PickupId = "";
                    SelectedItem_PickupId = "";
                }
                //if (ParamIn.bActionType == ActionType.INSERT) {
                //    CleanDetailsInput();
                //} else if (ParamIn.bActionType == ActionType.UPDATE) {

                if (!IsInitState) {
                    CleanDetailsInput();
                }
                //}
                RaisePropertyChanged("SelectedSalesType");
            }
        }


        private Visibility _IsVisAgent_Recipient = Visibility.Collapsed;
        public Visibility IsVisAgent_Recipient {
            get { return _IsVisAgent_Recipient; }
            set {
                Set(() => IsVisAgent_Recipient, ref _IsVisAgent_Recipient, value);
            }
        }

        private Visibility _IsVisPickup = Visibility.Collapsed;
        public Visibility IsVisPickup {
            get { return _IsVisPickup; }
            set {
                Set(() => IsVisPickup, ref _IsVisPickup, value);
            }
        }

        private Visibility _IsVisNormal = Visibility.Collapsed;
        public Visibility IsVisNormal {
            get { return _IsVisNormal; }
            set {
                Set(() => IsVisNormal, ref _IsVisNormal, value);
            }
        }

        private Visibility _IsVisCancelStatus = Visibility.Collapsed;
        public Visibility IsVisCancelStatus {
            get { return _IsVisCancelStatus; }
            set {
                Set(() => IsVisCancelStatus, ref _IsVisCancelStatus, value);
            }
        }

        private Visibility _IsVisCancelVoidReason = Visibility.Collapsed;
        public Visibility IsVisCancelVoidReason {
            get { return _IsVisCancelVoidReason; }
            set {
                Set(() => IsVisCancelVoidReason, ref _IsVisCancelVoidReason, value);
            }
        }

        private Visibility _IsVisCancelVoidRemark = Visibility.Collapsed;
        public Visibility IsVisCancelVoidRemark {
            get { return _IsVisCancelVoidRemark; }
            set {
                Set(() => IsVisCancelVoidRemark, ref _IsVisCancelVoidRemark, value);
            }
        }

        private Visibility _IsVisCancelDebitStatus = Visibility.Collapsed;
        public Visibility IsVisCancelDebitStatus {
            get { return _IsVisCancelDebitStatus; }
            set {
                Set(() => IsVisCancelDebitStatus, ref _IsVisCancelDebitStatus, value);
            }
        }

        private bool __IsEnable_Warehouse;
        public bool IsEnable_Warehouse {
            get { return __IsEnable_Warehouse; }
            set {
                Set(() => IsEnable_Warehouse, ref __IsEnable_Warehouse, value);
            }
        }

        private bool __IsEnableTopSection;
        public bool IsEnableTopSection {
            get { return __IsEnableTopSection; }
            set {
                Set(() => IsEnableTopSection, ref __IsEnableTopSection, value);
            }
        }

        private bool __IsEnable_Pickup;
        public bool IsEnable_Pickup {
            get { return __IsEnable_Pickup; }
            set {
                Set(() => IsEnable_Pickup, ref __IsEnable_Pickup, value);
            }
        }

        private bool __IsEnable_SalesType;
        public bool IsEnable_SalesType {
            get { return __IsEnable_SalesType; }
            set {
                Set(() => IsEnable_SalesType, ref __IsEnable_SalesType, value);
            }
        }

        private bool __IsEnable_CancelDate;
        public bool IsEnable_CancelDate {
            get { return __IsEnable_CancelDate; }
            set {
                Set(() => IsEnable_CancelDate, ref __IsEnable_CancelDate, value);
            }
        }

        private bool __IsEnable_CancelDebitDate;
        public bool IsEnable_CancelDebitDate {
            get { return __IsEnable_CancelDebitDate; }
            set {
                Set(() => IsEnable_CancelDebitDate, ref __IsEnable_CancelDebitDate, value);
            }
        }

        private bool __IsEnable_CancelVoidReason;
        public bool IsEnable_CancelVoidReason {
            get { return __IsEnable_CancelVoidReason; }
            set {
                Set(() => IsEnable_CancelVoidReason, ref __IsEnable_CancelVoidReason, value);
            }
        }

        private bool __IsEnable_SalesDateTime;
        public bool IsEnable_SalesDateTime {
            get { return __IsEnable_SalesDateTime; }
            set {
                Set(() => IsEnable_SalesDateTime, ref __IsEnable_SalesDateTime, value);
            }
        }

        private bool __IsEnable_DebitDate;
        public bool IsEnable_DebitDate {
            get { return __IsEnable_DebitDate; }
            set {
                Set(() => IsEnable_DebitDate, ref __IsEnable_DebitDate, value);
            }
        }

        private bool __IsEnable_DeptReq;
        public bool IsEnable_DeptReq {
            get { return __IsEnable_DeptReq; }
            set {
                Set(() => IsEnable_DeptReq, ref __IsEnable_DeptReq, value);
            }
        }

        private bool _IsEnable_GridDel = false;
        public bool IsEnable_GridDel {
            get { return _IsEnable_GridDel; }
            set {
                Set(() => IsEnable_GridDel, ref _IsEnable_GridDel, value);
            }
        }

        private bool __IsEnable_SetA;
        public bool IsEnable_SetA {
            get { return __IsEnable_SetA; }
            set {
                Set(() => IsEnable_SetA, ref __IsEnable_SetA, value);
            }
        }

        private bool __IsEnable_SetB;
        public bool IsEnable_SetB {
            get { return __IsEnable_SetB; }
            set {
                Set(() => IsEnable_SetB, ref __IsEnable_SetB, value);
            }
        }

        private string _SelectedOutWarehouse;
        public string SelectedOutWarehouse {
            get { return this._SelectedOutWarehouse; }
            set {
                Set(() => SelectedOutWarehouse, ref _SelectedOutWarehouse, value);
            }
        }
        private ObservableCollection<Option> __OutWarehouseLst;
        public ObservableCollection<Option> OutWarehouseLst {
            get { return this.__OutWarehouseLst; }
            set {
                Set(() => OutWarehouseLst, ref __OutWarehouseLst, value);
                RaisePropertyChanged("OutWarehouseLst");
            }
        }

        private string _SelectedPaymentMethod;
        public string SelectedPaymentMethod {
            get { return this._SelectedPaymentMethod; }
            set {
                Set(() => SelectedPaymentMethod, ref _SelectedPaymentMethod, value);
                //IsVisAgentVM_Recipient = _SelectedPaymentMethod == "GC" ? Visibility.Visible : Visibility.Collapsed;

                if (_SelectedPaymentMethod == "GC")
                    IsVisPaymentMethod_GC = Visibility.Visible;
                else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    SelectedGiftReasonCd = "";
                }
            }
        }
        private ObservableCollection<Option> __PaymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this.__PaymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __PaymentMethodLst, value);
                RaisePropertyChanged("PaymentMethodLst");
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
            set {
                Set(() => StatusLst, ref __StatusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private string _SelectedSalesStatus = "OPEN";
        public string SelectedSalesStatus {
            get { return this._SelectedSalesStatus; }
            set {
                Set(() => SelectedSalesStatus, ref _SelectedSalesStatus, value);
            }
        }
        private ObservableCollection<Option> __SalesStatusLst;
        public ObservableCollection<Option> SalesStatusLst {
            get { return this.__SalesStatusLst; }
            set {
                Set(() => SalesStatusLst, ref __SalesStatusLst, value);
                RaisePropertyChanged("SalesStatusLst");
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private long _CurrentRid;
        public long CurrentRid {
            get { return this._CurrentRid; }
            set {
                Set(() => CurrentRid, ref _CurrentRid, value);

            }
        }

        private long _TempRid;
        public long TempRid {
            get { return this._TempRid; }
            set {
                Set(() => TempRid, ref _TempRid, value);

            }
        }

        private GetStockSalesResult __StockSalesResultData;
        public GetStockSalesResult StockSalesResultData {
            get { return __StockSalesResultData; }
            set {
                Set(() => StockSalesResultData, ref __StockSalesResultData, value);
                RaisePropertyChanged("GetStockSalesResultData");
            }
        }

        private GetStockSalesDtlResult __StockSalesDtlResultData;
        public GetStockSalesDtlResult StockSalesDtlResultData {
            get { return __StockSalesDtlResultData; }
            set {
                Set(() => StockSalesDtlResultData, ref __StockSalesDtlResultData, value);
                RaisePropertyChanged("GetStockSalesDtlResultData");
            }
        }

        private ObservableCollection<GetStockSalesDtlLstResult> __StockSalesDtlLstData;
        public ObservableCollection<GetStockSalesDtlLstResult> StockSalesDtlLstData {
            get { return __StockSalesDtlLstData; }
            set {
                Set(() => StockSalesDtlLstData, ref __StockSalesDtlLstData, value);
                RaisePropertyChanged("StockSalesDtlLstData");
                if (__StockSalesDtlLstData != null) {
                    __StockSalesDtlLstData.CollectionChanged += StockSalesDtlLstDataCollectionChanged;
                }
            }
        }

        private ObservableCollection<GetStockSalesItemLstByAgentResult> __StockSalesItemLstByAgentData;
        public ObservableCollection<GetStockSalesItemLstByAgentResult> StockSalesItemLstByAgentData {
            get { return __StockSalesItemLstByAgentData; }
            set {
                Set(() => StockSalesItemLstByAgentData, ref __StockSalesItemLstByAgentData, value);
                RaisePropertyChanged("StockSalesItemLstByAgentData");
            }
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
                    if (!_isUpdateGrid && !IsInitState) {
                        GetStockSalesDtlLstResult _rec = (GetStockSalesDtlLstResult)sender;
                        //int _dtlQty = StockSalesItemLstTmpData.Where(q => q.wItemRid == _rec.wItemRid).Sum(s => s.wQty);
                        if (_rec.wConfirmQty != _rec.wQty && _rec.wConfirmQty <= _rec.wOrgQty) {
                            _isUpdateGrid = true;
                            int _tmpQty = _rec.wConfirmQty;

                            // Remove Temp Grid Data
                            StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();
                            foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == _rec.RowID).ToList()) {
                                StockSalesItemLstTmpData.Remove(_rc);
                            }

                            if (_rec.wConfirmQty > 0) {
                                foreach (GetStockSalesItemLstByAgentResult _rc in StockSalesItemLstByAgentData.Where(x => x.wItemRid == _rec.wItemRid).OrderBy(o => o.wLotNo).ThenBy(o => o.wBatchNo).ToList()) {
                                    if (_tmpQty >= _rc.wQty) {
                                        GetStockSalesItemLstResult _itemRec = new GetStockSalesItemLstResult() {
                                            RecordState = "I",
                                            RowID = 0,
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
                                        GetPurchaseDtlLstByItemRp _PurchaseDtlLstByItemRp = _repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                                            pWarehouseRid = 0,
                                            pPurchaseRid = _rc.wPurchaseRid,
                                            pItemRid = _rec.wItemRid,
                                            pLang = "zh-TW",
                                            pPageNum = 1,
                                            pPageSize = int.MaxValue,
                                            bIp = LoginInfo.wCurrentIp
                                        });
                                        if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                                            _unitCost = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                                        }
                                        _itemRec.wUnitCostHKD = _unitCost;

                                        StockSalesItemLstData.Add(_itemRec);
                                        StockSalesItemLstTmpData.Add(_itemRec);
                                    } else {
                                        GetStockSalesItemLstResult _itemRec = new GetStockSalesItemLstResult() {
                                            RecordState = "I",
                                            RowID = 0,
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
                                        GetPurchaseDtlLstByItemRp _PurchaseDtlLstByItemRp = _repository.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                                            pWarehouseRid = 0,
                                            pPurchaseRid = _rc.wPurchaseRid,
                                            pItemRid = _rec.wItemRid,
                                            pLang = "zh-TW",
                                            pPageNum = 1,
                                            pPageSize = int.MaxValue,
                                            bIp = LoginInfo.wCurrentIp
                                        });
                                        if (_PurchaseDtlLstByItemRp != null && _PurchaseDtlLstByItemRp.wLst.Count() > 0) {
                                            _unitCost = _PurchaseDtlLstByItemRp.wLst.Select(s => s.wUnitCost * s.wCurrRate).FirstOrDefault();
                                        }
                                        _itemRec.wUnitCostHKD = _unitCost;

                                        StockSalesItemLstData.Add(_itemRec);
                                        StockSalesItemLstTmpData.Add(_itemRec);
                                    }
                                    _tmpQty -= _rc.wQty ?? 0;

                                    if (_tmpQty <= 0)
                                        break;
                                }
                            }

                            if (_rec.RecordState == "N") {
                                StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.RecordState = "U");
                            }
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wQty = fe.wConfirmQty);
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wUnSettledQty = fe.wOrgQty - fe.wQty);
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wTotalPriceHKD = fe.wQty * fe.wUnitPriceHKD);

                            // Update Detail 
                            decimal _ttlCost = 0;
                            _ttlCost = StockSalesItemLstTmpData.Where(x => x.wItemRid == _rec.wItemRid).Sum(s => s.wQty * s.wUnitCostHKD);
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wTotalCostHKD = _ttlCost);


                            // update Header
                            //Total Sales Amount
                            StockSalesResultData.wSalesTotalPrice = StockSalesDtlLstData.Sum(s => s.wTotalPriceHKD);
                            StockSalesResultData.wExpenseAmount = StockSalesResultData.wSalesTotalPrice;

                            _isUpdateGrid = false;
                            StockSalesDtlLstResult = StockSalesDtlLstData.FirstOrDefault();

                            //Update TotalCost,Cost
                            StockSalesResultData.wTotalCost = StockSalesDtlLstData.Sum(s => s.wTotalCostHKD);
                        }
                    }
                    break;

                default:
                    break;
            }

        }

        private ObservableCollection<GetStockSalesDtlLstResult> __StockSalesDtlDelLstData;
        public ObservableCollection<GetStockSalesDtlLstResult> StockSalesDtlDelLstData {
            get { return __StockSalesDtlDelLstData; }
            set {
                Set(() => StockSalesDtlDelLstData, ref __StockSalesDtlDelLstData, value);
                RaisePropertyChanged("StockSalesDtlDelLstData");
            }
        }

        private DataList<GetStockSalesItemLstResult> __StockSalesItemLstData;
        public DataList<GetStockSalesItemLstResult> StockSalesItemLstData {
            get { return __StockSalesItemLstData; }
            set {
                Set(() => StockSalesItemLstData, ref __StockSalesItemLstData, value);
                RaisePropertyChanged("StockSalesItemLstData");
            }
        }

        private DataList<GetStockSalesItemLstResult> __StockSalesItemLstTmpData;
        public DataList<GetStockSalesItemLstResult> StockSalesItemLstTmpData {
            get { return __StockSalesItemLstTmpData; }
            set {
                Set(() => StockSalesItemLstTmpData, ref __StockSalesItemLstTmpData, value);
                RaisePropertyChanged("StockSalesItemLstTmpData");
            }
        }

        private ObservableCollection<GetItemLstResult> __ItemLstData;
        public ObservableCollection<GetItemLstResult> ItemLstData {
            get { return __ItemLstData; }
            set { Set(() => ItemLstData, ref __ItemLstData, value); }
        }
        private Option __selectedhouse;
        public Option Selectedhouse {
            get { return this.__selectedhouse; }
            set {
                Set(() => Selectedhouse, ref __selectedhouse, value);
                SelectedOutWarehouse = value != null ? value.Key : string.Empty;
                if (_isFirstLoad && (string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN")) {
                    if (SelectedSalesType == "NORMAL") {
                        for (int i = 0; i < StockSalesDtlLstData.Count; i++) {
                            DelData(StockSalesDtlLstData[i]);
                        }
                    }
                    if (SelectedSalesType == "PICKUP") {
                        // Clean before input 
                        if (StockSalesDtlLstData != null && StockSalesDtlLstData.Count() > 0) {
                            foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLstData.Where(s => s.TempRowID == 0)) {
                                _rec.RecordState = "D";
                                StockSalesDtlDelLstData.Add(_rec);
                            }
                            StockSalesResultData.wSalesTotalPrice = 0;
                            StockSalesResultData.wExpenseAmount = 0;
                        }
                        TempRid = 0;
                        StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();
                        StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();
                        StockSalesItemLstTmpData = new DataList<GetStockSalesItemLstResult>();
                        StockSalesItemLstByAgentData?.Clear();
                        // 
                    }
                }
            }
        }

        private GetUsers_ByDeptRp __mUsersLists;
        public GetUsers_ByDeptRp MUsersLists {
            get { return this.__mUsersLists; }
            set {
                Set(() => MUsersLists, ref __mUsersLists, value);
            }
        }

        private Visibility __IsVisAgentVM_Recipient;
        public Visibility IsVisAgentVM_Recipient {
            get { return __IsVisAgentVM_Recipient; }
            set {
                Set(() => IsVisAgentVM_Recipient, ref __IsVisAgentVM_Recipient, value);
            }
        }

        private string __selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return this.__selectedGiftReasonCd; }
            set {
                Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value);
            }
        }

        private string __SelectedCancelReasonCd = "";
        public string SelectedCancelReasonCd {
            get { return this.__SelectedCancelReasonCd; }
            set {
                Set(() => SelectedCancelReasonCd, ref __SelectedCancelReasonCd, value);
                if (SelectedCancelReasonCd == "05") {
                    IsVisCancelVoidRemark = Visibility.Visible;
                } else {
                    IsVisCancelVoidRemark = Visibility.Collapsed;
                    StockSalesResultData.wCancelOtherReason = string.Empty;
                }
            }
        }

        private ObservableCollection<Option> __salesTypeLst;
        public ObservableCollection<Option> SalesTypeLst {
            get { return this.__salesTypeLst; }
            set {
                Set(() => SalesTypeLst, ref __salesTypeLst, value);
            }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set {
                Set(() => GiftReasonLst, ref __giftReasonLst, value);
            }
        }

        private Visibility _isVisPaymentMethod_GC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_GC {
            get { return _isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref _isVisPaymentMethod_GC, value); }
        }

        private GetStockSalesDtlLstResult _StockSalesDtlLstResult;
        public GetStockSalesDtlLstResult StockSalesDtlLstResult {
            get {
                return _StockSalesDtlLstResult;
            }
            set {
                Set(() => StockSalesDtlLstResult, ref _StockSalesDtlLstResult, value);
                if (_StockSalesDtlLstResult != null) {
                    if (IsInitState || _isReloadGrid) {
                        _isReloadGrid = false;
                        foreach (GetStockSalesDtlLstResult _rc in StockSalesDtlLstData) {
                            LoadItemDtlLstData(_rc.RowID);
                        }
                    } else
                        LoadItemDtlLstData_Temp(_StockSalesDtlLstResult.RowID, _StockSalesDtlLstResult.TempRowID);
                }
            }
        }

        private GetStockSalesDtlLstResult _StockSalesDtlLstTmpResult;
        public GetStockSalesDtlLstResult StockSalesDtlLstTmpResult {
            get {
                return _StockSalesDtlLstTmpResult;
            }
            set {
                Set(() => StockSalesDtlLstTmpResult, ref _StockSalesDtlLstTmpResult, value);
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

        private string _SelectedCategory_PickupId;
        public string SelectedCategory_PickupId {
            get { return this._SelectedCategory_PickupId; }
            set {
                Set(() => SelectedCategory_PickupId, ref _SelectedCategory_PickupId, value);
                LoadItem_Pickup();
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

        private ObservableCollection<Option> __CategoryLst_Pickup;
        public ObservableCollection<Option> CategoryLst_Pickup {
            get { return this.__CategoryLst_Pickup; }
            set {
                Set(() => CategoryLst_Pickup, ref __CategoryLst_Pickup, value);
                if (value != null) {
                    this.CategoryLst_PickupProvider = new Provider.ItemSuggestionProvider(value?.Select(Lst => new Option { Key = Lst.Key, Title = Lst.Title }).ToList());
                }
            }
        }

        private string _ItemId;
        public string ItemId {
            get { return this._ItemId; }
            set {
                Set(() => ItemId, ref _ItemId, value);
                RaisePropertyChanged("ItemLst");
            }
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

        private List<GetItemLstResult> __ItemList;
        public List<GetItemLstResult> ItemList {
            get { return this.__ItemList; }
            set {
                Set(() => ItemList, ref __ItemList, value);
                RaisePropertyChanged("ItemList");
            }
        }

        private string _SelectedItem_PickupId;
        public string SelectedItem_PickupId {
            get { return this._SelectedItem_PickupId; }
            set {
                Set(() => SelectedItem_PickupId, ref _SelectedItem_PickupId, value);
                //LoadLotNo();
            }
        }

        private string _SelectedLotNo_Pickup;
        public string SelectedLotNo_Pickup {
            get { return this._SelectedLotNo_Pickup; }
            set {
                Set(() => SelectedLotNo_Pickup, ref _SelectedLotNo_Pickup, value);
                RaisePropertyChanged("SelectedLotNo_Pickup");
            }
        }

        private ObservableCollection<Option> __ItemLst_Pickup;
        public ObservableCollection<Option> ItemLst_Pickup {
            get { return this.__ItemLst_Pickup; }
            set {
                Set(() => ItemLst_Pickup, ref __ItemLst_Pickup, value);
                if (value != null) {
                    this.ItemLst_PickupProvider = new Provider.ItemSuggestionProvider(value?.Select(Lst => new Option { Key = Lst.Key, Title = Lst.Title }).ToList());
                }
            }
        }


        private string _SelectedLotNoLst_Pickup;
        public string SelectedLotNoLst_Pickup {
            get { return this._SelectedLotNoLst_Pickup; }
            set {
                Set(() => SelectedLotNoLst_Pickup, ref _SelectedLotNoLst_Pickup, value);
                RaisePropertyChanged("ItemLst");
            }
        }
        private ObservableCollection<Option> __LotNoLst_Pickup;
        public ObservableCollection<Option> LotNoLst_Pickup {
            get { return this.__LotNoLst_Pickup; }
            set {
                Set(() => LotNoLst_Pickup, ref __LotNoLst_Pickup, value);
                RaisePropertyChanged("LotNoLst_Pickup");
            }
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
        private string _serviceStrCounterName;
        public string ServiceStrCounterName {
            get { return this._serviceStrCounterName; }
            set {
                Set(() => ServiceStrCounterName, ref _serviceStrCounterName, value);
            }
        }
        private string _houseName;
        public string HouseName {
            get { return this._houseName; }
            set {
                Set(() => HouseName, ref _houseName, value);
            }
        }
        private string _departmentName;
        public string DepartmentName {
            get { return this._departmentName; }
            set {
                Set(() => DepartmentName, ref _departmentName, value);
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
        private Option _selectedItem;
        public Option SelectedItem {
            get { return this._selectedItem; }
            set {
                Set(() => SelectedItem, ref _selectedItem, value);
                ItemId = value != null ? value.Key : "";
            }
        }
        private Option _selectedCategory_Pickup;
        public Option SelectedCategory_Pickup {
            get { return this._selectedCategory_Pickup; }
            set {
                Set(() => SelectedCategory_Pickup, ref _selectedCategory_Pickup, value);
                SelectedCategory_PickupId = value != null ? value.Key : "";
            }
        }
        private Option _selectedItem_Pickup;
        public Option SelectedItem_Pickup {
            get { return this._selectedItem_Pickup; }
            set {
                Set(() => SelectedItem_Pickup, ref _selectedItem_Pickup, value);
                SelectedItem_PickupId = value != null ? value.Key : "";
            }
        }

        private string _itemName;
        public string ItemName {
            get { return _itemName; }
            set { Set(() => ItemName, ref _itemName, value); }
        }
        private string _categoryLst_PickupName;
        public string CategoryLst_PickupName {
            get { return _categoryLst_PickupName; }
            set { Set(() => CategoryLst_PickupName, ref _categoryLst_PickupName, value); }
        }
        private string _itemLst_PickupName;
        public string ItemLst_PickupName {
            get { return _itemLst_PickupName; }
            set { Set(() => ItemLst_PickupName, ref _itemLst_PickupName, value); }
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
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsInitState = true;
            CurrencyLst = Share.Helper.Utils.GetLookupList("CURRENCY", false, "", false);
            CancelReasonLst = Share.Helper.Utils.GetLookupList("CANCEL_REASON", false, "", false);
            GiftReasonLst = Share.Helper.Utils.GetLookupList(CRMConstant.GiftReason);
            SalesTypeLst = Share.Helper.Utils.GetLookupList(CRMConstant.StockSalesType, false, "", false);

            IsVisEditMode = Visibility.Collapsed;
            IsEnableTopSection = true;
            _isFirstLoad = false;
            _isClickComplete = false;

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


            StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();
            StockSalesDtlDelLstData = new DataList<GetStockSalesDtlLstResult>();
            StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();
            StockSalesItemLstTmpData = new DataList<GetStockSalesItemLstResult>();
            __originalStockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();
            LoadDepartment();
            LoadCategory_Pickup();
            LoadCategory();
            LoadCompany();
            LoadItemList();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadData(ParamIn.bRowID);
                    LoadDtlLstData(ParamIn.bRowID);

                    CurrentRid = ParamIn.bRowID;
                    IsVisEditMode = Visibility.Visible;

                    if (StockSalesDtlLstData != null && StockSalesDtlLstData.Count() > 0) {
                        StockSalesDtlLstResult = StockSalesDtlLstData.FirstOrDefault();
                    }

                } else {
                    StockSalesResultData.wStatus = 'A';
                }
            } else {
                StockSalesResultData = new GetStockSalesResult {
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
                SelectedSalesStatus = StockSalesResultData.wSalesStatus;
                IsEnable_Warehouse = true;
                SelectedSalesType = "NORMAL";
                SelectedStatus = "A";
                SelectedDepartment = DepartmentLst.Where(q => q.Key == LoginInfo.wDept).FirstOrDefault();
                SelectedStaff = StaffLst.Where(q => q.RowID == LoginInfo.wUserRid).FirstOrDefault();
                SelectedGiftReasonCd = string.Empty;
                IsVisCancelVoidReason = Visibility.Collapsed;
                IsEnable_SalesDateTime = true;
                IsEnable_DebitDate = true;
                SelectedCancelReasonCd = string.Empty;
                SelectedPaymentMethod = StockSalesResultData.wPaymentMethod;

                SelectedDepartment = DepartmentLst.Where(q => q.Key == "FRONT").FirstOrDefault();


                /*
                if (StockSalesDtlLstData != null) {
                    StockSalesDtlLstData.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
                }
                StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();
                StockSalesDtlLstData.CollectionChanged += StockSalesDtlLstDataCollectionChanged;

                GetStockSalesDtlLstResult _rc = new GetStockSalesDtlLstResult() {
                    //TempRowID = 0,
                    RecordState = "N",
                    RowID = 0,
                    wStockSalesRid =0,
                    wItemName = "",
                    wItemRid = 0,
                    wTotalCostHKD = 0,
                    wTotalPriceHKD = 0,
                    wQty = 0,
                    wStatus ='T',                    
                    wCrtBy = 0 ,                                        
                    wIsEnableDel = true,
                    wRecordCount = 0,
                  
                };              
                StockSalesDtlLstData.Add(_rc);*/
            }

            LoadOutWarehouse();
            LoadPaymentMethod();
            LoadSalesStatus();
            LoadStatus();

            if (CompNoLst != null && CompNoLst.Count > 0 && SelectedDebitCompNo > 0) {
                SelectedCompNo = CompNoLst.Where(obj => obj.Key == SelectedDebitCompNo.ToString()).FirstOrDefault();
            }

            Set_CommandEnable(CommandLst.DelCommand, CanDelete && string.Equals(StockSalesResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase) && StockSalesResultData.wSalesStatus != "COMPLETE");

            // Load Defatult OutWarehouse
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (WarehouseLstResultData != null && WarehouseLstResultData.Where(x => x.wDepartmentCode == LoginInfo.wDept && x.wCounterRid == LoginInfo.wServiceCounterRid && x.wIsDefault == 'Y').Any()) {
                    GetWarehouseLstResult _rc = WarehouseLstResultData.Where(x => x.wDepartmentCode == LoginInfo.wDept && x.wCounterRid == LoginInfo.wServiceCounterRid && x.wIsDefault == 'Y').FirstOrDefault();
                    SelectedOutWarehouse = _rc.RowID.ToString();
                    if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                        Selectedhouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                    }
                }
            }

            // If Not Current Department Login (Read Only)
            if (ParamIn.bActionType == ActionType.UPDATE && (WarehouseLstResultData.Where(x => x.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse)).Select(s => s.wDepartmentCode).FirstOrDefault() != LoginInfo.wDept)) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);
                IsEnableTopSection = false;
                isReadOnly = true;

                if (StockSalesDtlLstData != null & StockSalesDtlLstData.Count > 0) {
                    StockSalesDtlLstData.ToList().ForEach(fe => fe.wIsEnableDel = false);
                }
            }
            if (CategoryLst_Pickup != null && CategoryLst_Pickup.Count > 0 && (SelectedCategory_PickupId != null))
                SelectedCategory_Pickup = CategoryLst_Pickup.FirstOrDefault(obj => obj.Key == SelectedCategory_PickupId);
            if (ItemLst_Pickup != null && ItemLst_Pickup.Count > 0 && (SelectedItem_PickupId != null))
                SelectedItem_Pickup = ItemLst_Pickup.FirstOrDefault(obj => obj.Key == SelectedItem_PickupId);

            this.ItemCategoryProvider.LoadData();
            _isFirstLoad = true;
            SetOriginalData();
            IsInitState = false;
            base.Preload();
        }
        private void LoadLotNo() {
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return;
            } else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                return;
            }

            GetStockSalesItemLstByAgentRp _rp = _repository.GetStockSalesItemLstByAgent(new GetStockSalesItemLstByAgentRt() {
                pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                pAgentCodeIn = UcAgentVM_Recipient.wAgentCodeIn,
                bIp = LoginInfo.wCurrentIp
            });
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            if (_rp != null && _rp.wLst.Count() > 0) {
                LotNoLst_Pickup = new ObservableCollection<Option>();
                List<GetStockSalesItemLstByAgentResult> _list = _rp.wLst.Where(s => s.wItemRid == Func.ConvertStringToInt64(SelectedItem_PickupId) || SelectedItem_PickupId == "").ToList();

                if (_list != null && _list.Count() > 0) {
                    _lst.Add(new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 });
                    var grpLst = from l in _list
                                 group l by new { l.wPurchaseRid, l.wLotNo, l.wBatchNo } into g
                                 select new {
                                     wPurchaseRid = g.Key.wPurchaseRid,
                                     wLotNo = g.Key.wLotNo,
                                     wBatchNo = g.Key.wBatchNo
                                 };
                    foreach (var _record in grpLst) {
                        _lst.Add(new Option { Title = _record.wLotNo.Substring(7) + "/" + _record.wBatchNo, Key = _record.wPurchaseRid.ToString() });
                    }
                }
            }
            LotNoLst_Pickup = _lst;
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
                if (SelectedSalesStatus == "OPEN" && (StockSalesDtlLstData != null && StockSalesDtlLstData.Count() > 0)) {
                    foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLstData.Where(s => s.TempRowID == 0)) {
                        _rec.RecordState = "D";
                        StockSalesDtlDelLstData.Add(_rec);
                    }
                    StockSalesResultData.wSalesTotalPrice = 0;
                    StockSalesResultData.wExpenseAmount = 0;
                }
            }

            TempRid = 0;
            StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();
            StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();
            StockSalesItemLstTmpData = new DataList<GetStockSalesItemLstResult>();

            // 

            // Call Select By ALL
            SelectedCategory_PickupId = "";
            SelectedItem_PickupId = "";


            PickupSelected();

            if (StockSalesDtlLstData != null) {
                StockSalesDtlLstData.ToList().ForEach(fe => fe.wConfirmQty = fe.wOrgQty);
            }
            return;
            /*

            GetStockSalesItemLstByAgentRp _rp = _repository.GetStockSalesItemLstByAgent(new GetStockSalesItemLstByAgentRt() {
                pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                pAgentCodeIn = UcAgentVM_Recipient.wAgentCodeIn
            });

            if (_rp != null && _rp.wLst.Count() > 0) {
                // Run only once!
                List<GetStockSalesItemLstByAgentResult> _list = _rp.wLst.ToList();

                List<GetStockSalesItemLstByAgentResult> _result = new List<GetStockSalesItemLstByAgentResult>();
                GetStockSalesItemLstByAgentResult _row = new GetStockSalesItemLstByAgentResult();

                // Append Only New Purchase Rid
                foreach (GetStockSalesItemLstByAgentResult _rc in _list) {
                    if (StockSalesItemLstData == null || (StockSalesItemLstData != null && !StockSalesItemLstData.Where(s => s.wPurchaseRid == _rc.wPurchaseRid).Any())) {
                        _row = new GetStockSalesItemLstByAgentResult();
                        _row = _rc;
                        _result.Add(_row);
                    }
                }

                if (_result.Count() > 0) {
                    var grpLst = from l in _list
                                 group l by l.wItemRid into g
                                 select new {
                                     ItemRid = g.Key,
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
                            wItemName = ItemList.Where(s => s.RowID == _record.ItemRid).Select(q => LoginInfo.wUsrSysLang == "zh-TW" ? q.wCName : q.wEName).FirstOrDefault(),
                            wItemRid = _record.ItemRid,
                            wTotalCostHKD = _record.Cost ?? 0,
                            wTotalPriceHKD = ItemList.Where(s => s.RowID == _record.ItemRid).Select(q => q.wPrice).FirstOrDefault(),
                            wQty = _record.Qty ?? 0,
                            wStatus = 'A',
                            wCrtDt = DateTime.Now,
                            wCrtBy = (long)LoginInfo.wUserRid,
                            wUpdDt = DateTime.Now,
                            wUpdBy = (long)LoginInfo.wUserRid,
                            wIsEnableDel = true,
                            wOrgQty = _record.Qty ?? 0,
                            wConfirmQty = _record.Qty ?? 0
                        };
                        StockSalesDtlLstData.Add(_rec);

                        // Add Item List
                        foreach (var itemRec in _rp.wLst.Where(x => x.wItemRid == _record.ItemRid).ToList()) {
                            if (!StockSalesItemLstData.Where(s => s.wPurchaseRid == itemRec.wPurchaseRid && s.wItemRid == itemRec.wItemRid).Any() &&
                                !StockSalesItemLstTmpData.Where(s => s.wPurchaseRid == itemRec.wPurchaseRid && s.wItemRid == itemRec.wItemRid).Any()) {
                                long _tmpRid = StockSalesDtlLstData.Where(x => x.wItemRid == itemRec.wItemRid).Select(s => s.RowID).FirstOrDefault();
                                GetStockSalesItemLstResult _rc = new GetStockSalesItemLstResult() {
                                    RecordState = "I",
                                    RowID = 0,
                                    wItemRid = itemRec.wItemRid,
                                    wStockSalesDtlRid = _tmpRid,
                                    wPurchaseRid = itemRec.wPurchaseRid,
                                    wLotNo = itemRec.wLotNo.Substring(7),
                                    wBatchNo = itemRec.wBatchNo,
                                    wQty = itemRec.wRunningQty ?? 0,
                                    wOrgQty = itemRec.wRunningQty ?? 0,
                                    wUnitCostHKD = itemRec.wCost ?? 0,
                                    wStatus = 'A'
                                };
                                StockSalesItemLstData.Add(_rc);
                                StockSalesItemLstTmpData.Add(_rc);
                            }
                        }
                    }
                }

                IsEnable_Pickup = false;
                IsEnable_Warehouse = false;
                UcAgentVM_Recipient.wIsEnabled = false;
                decimal _ttlPrice = 0;
                int _ttlQty = 0;
                foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLstData) {
                    _ttlPrice = StockSalesItemLstTmpData.Where(x => x.wItemRid == _rec.wItemRid).Sum(s => s.wQty * s.wUnitCostHKD);
                    _ttlQty = StockSalesItemLstTmpData.Where(x => x.wItemRid == _rec.wItemRid).Sum(s => s.wQty);

                    StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wTotalPriceHKD = _ttlPrice);
                    StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wOrgQty = _ttlQty);
                    StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wQty = _ttlQty);
                    StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wConfirmQty = _ttlQty);
                }


                // Total Sales Amount
                StockSalesResultData.wSalesTotalPrice = StockSalesDtlLstData.Sum(s => s.wTotalPriceHKD * s.wQty);
                StockSalesResultData.wExpenseAmount = StockSalesResultData.wSalesTotalPrice;

                //SelectedLotNo_Pickup = "";
                SelectedItem_Pickup = "";
                SelectedCategory_Pickup = "";

                StockSalesDtlLstResult = StockSalesDtlLstData.FirstOrDefault();

            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                return;
            }
            */
        }

        private void PickupSelected() {
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return;
            } else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                return;
            } else if (StockSalesResultData.RowID <= 0) {
                ShowMessage(DialogType.Caution, Lang.msg_saveAirBookingFirst);
                return;
            }

            if (StockSalesItemLstByAgentData == null || StockSalesItemLstByAgentData.Count() <= 0) {
                GetStockSalesItemLstByAgentRp _rp = _repository.GetStockSalesItemLstByAgent(new GetStockSalesItemLstByAgentRt() {
                    pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                    pAgentCodeIn = UcAgentVM_Recipient.wAgentCodeIn,
                    bIp = LoginInfo.wCurrentIp
                });

                if (_rp != null && _rp.wLst.Count() > 0) {
                    GetStockSalesItemLstByAgentResult[] _lst = _rp.wLst;
                    StockSalesItemLstByAgentData = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_lst);
                }

            }


            if (StockSalesItemLstByAgentData != null && StockSalesItemLstByAgentData.Count() > 0) {

                List<GetStockSalesItemLstByAgentResult> _result = new List<GetStockSalesItemLstByAgentResult>();
                GetStockSalesItemLstByAgentResult _row = new GetStockSalesItemLstByAgentResult();

                List<GetStockSalesItemLstByAgentResult> _list = StockSalesItemLstByAgentData.Where(s => (s.wPurchaseRid == Func.ConvertStringToInt64(SelectedLotNo_Pickup) || string.IsNullOrEmpty(SelectedLotNo_Pickup)) && (s.wItemRid == Func.ConvertStringToInt64(SelectedItem_PickupId) || SelectedItem_PickupId == "")).ToList();

                // Append Only New Purchase Rid
                foreach (GetStockSalesItemLstByAgentResult _rc in _list) {
                    if (StockSalesItemLstData == null || (StockSalesItemLstTmpData != null && !StockSalesItemLstTmpData.Where(s => s.wPurchaseRid == _rc.wPurchaseRid && s.wItemRid == _rc.wItemRid).Any())) {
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
                        if (!StockSalesDtlLstData.Where(s => s.wItemRid == _record.ItemRid).Any()) {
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

                            _rec.wOrgQty = StockSalesItemLstByAgentData.Where(w => w.wItemRid == _rec.wItemRid).Sum(s => s.wQty) ?? 0;
                            _rec.wUnSettledQty = _rec.wOrgQty - _rec.wQty;

                            StockSalesDtlLstData.Add(_rec);
                        }

                        /*
                        // Add Item List
                        foreach (var itemRec in _rp.wLst.Where(x => x.wItemRid == _record.ItemRid && (x.wPurchaseRid == Func.ConvertStringToInt64(SelectedLotNo_Pickup) || SelectedLotNo_Pickup == "")).ToList()) {
                            if (!StockSalesItemLstData.Where(s => s.wPurchaseRid == itemRec.wPurchaseRid && s.wItemRid == itemRec.wItemRid).Any() &&
                                !StockSalesItemLstTmpData.Where(s => s.wPurchaseRid == itemRec.wPurchaseRid && s.wItemRid == itemRec.wItemRid).Any()) {
                                long _tmpRid = StockSalesDtlLstData.Where(x => x.wItemRid == itemRec.wItemRid).Select(s => s.RowID).FirstOrDefault();
                                GetStockSalesItemLstResult _rc = new GetStockSalesItemLstResult() {
                                    RecordState = "I",
                                    RowID = 0,
                                    wItemRid = itemRec.wItemRid,
                                    wStockSalesDtlRid = _tmpRid,
                                    wPurchaseRid = itemRec.wPurchaseRid,
                                    wLotNo = itemRec.wLotNo.Substring(7),
                                    wBatchNo = itemRec.wBatchNo,
                                    wQty = itemRec.wRunningQty ?? 0,
                                    wOrgQty = itemRec.wRunningQty ?? 0,
                                    wUnitCostHKD = itemRec.wCost ?? 0,
                                    wStatus = 'A'
                                };
                                StockSalesItemLstData.Add(_rc);
                                StockSalesItemLstTmpData.Add(_rc);
                            }
                        }*/

                    }
                }

                IsEnable_Warehouse = string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN" ? true : false;
                UcAgentVM_Recipient.wIsEnabled = false;

                /*
                decimal _ttlPrice = 0;
                int _ttlQty = 0;
                foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLstData) {
                    _ttlPrice = StockSalesItemLstTmpData.Where(x => x.wItemRid == _rec.wItemRid).Sum(s => s.wQty * s.wUnitCostHKD);
                    _ttlQty = StockSalesItemLstTmpData.Where(x => x.wItemRid == _rec.wItemRid).Sum(s => s.wQty);

                    //StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wTotalPriceHKD = _ttlPrice);
                    //StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wOrgQty = _ttlQty);
                    //StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wQty = _ttlQty);
                    //StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid && s.wConfirmQty == 0).ToList().ForEach(fe => fe.wConfirmQty = _ttlQty);
                }
                */
                /*
                //Recal dtl
                decimal _ttlPrice = StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == TempRefRid).Sum(s => s.wQty * s.wUnitCostHKD);
                int _ttlQty = StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == TempRefRid).Sum(s => s.wQty);

                StockSalesDtlLstData.Where(s => s.TempRowID == TempRefRid).ToList().ForEach(fe => fe.wTotalPriceHKD = _ttlPrice);
                StockSalesDtlLstData.Where(s => s.TempRowID == TempRefRid).ToList().ForEach(fe => fe.wQty = _ttlQty);




                //IsEnable_SalesType = false;
                //IsEnable_Pickup = false;
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLstData) {
                        if (_rp.wLst.Where(g => g.wItemRid == _rec.wItemRid).Any()) {
                            int _OrgQty = _rp.wLst.Where(g => g.wItemRid == _rec.wItemRid).ToList().Sum(s => s.wRunningQty) ?? 0;
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wOrgQty = _OrgQty);
                            StockSalesDtlLstData.Where(s => s.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wUnSettledQty = (fe.wOrgQty - _rec.wQty));
                        }
                    }
                }*/

                // Total Sales Amount
                //StockSalesResultData.wSalesTotalPrice = StockSalesDtlLstData.Sum(s => s.wTotalPriceHKD * s.wQty);
                //StockSalesResultData.wExpenseAmount = StockSalesResultData.wSalesTotalPrice;

                //SelectedLotNo_Pickup = "";
                SelectedCategory_PickupId = "";
                SelectedItem_PickupId = "";


                // Call Item List

                StockSalesDtlLstResult = StockSalesDtlLstData.FirstOrDefault();
                /*StockSalesDtlLstTmpResult = StockSalesDtlLstResult;
                StockSalesDtlLstResult = new GetStockSalesDtlLstResult();
                StockSalesDtlLstResult = StockSalesDtlLstTmpResult;*/
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                return;
            }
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
            } else if (StockSalesResultData.RowID <= 0) {
                ShowMessage(DialogType.Caution, Lang.msg_saveAirBookingFirst);
                return;
            }

            int _preQty = StockSalesDtlLstData.Where(x => x.wItemRid == Func.ConvertStringToInt64(ItemId)).Sum(s => s.wQty);

            // Check Stock Balance by items
            GetStockSalesItemLstByItemRp _rp = _repository.GetStockSalesItemLstByItem(new GetStockSalesItemLstByItemRt() {
                pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                pItemRid = Func.ConvertStringToInt64(ItemId),
                pAgentCodeIn = "",       // UcAgentVM_Booking.wAgentCodeIn,
                pQty = wQty,
                bIp = LoginInfo.wCurrentIp
            });

            if (_rp == null || _rp.wLst.Count() == 0 || _rp.wLst.Max(s => s.wRunningTotalQty) < wQty) {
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
                wItemName = ItemLst.Where(s => s.Key == ItemId).Select(q => q.Title).FirstOrDefault(),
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
            StockSalesDtlLstData.Add(_rec);

            // Add Item List
            if (!string.IsNullOrEmpty(SelectedOutWarehouse) && !string.IsNullOrEmpty(ItemId) && wQty > 0) {
                //GetStockSalesItemLstByItemRp _rp = _repository.GetStockSalesItemLstByItem(new GetStockSalesItemLstByItemRt() {
                //    pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                //    pItemRid = Func.ConvertStringToInt64(SelectedItem),
                //    pAgentCodeIn = "",       // UcAgentVM_Booking.wAgentCodeIn,
                //    pQty = wQty
                //});
                if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                    decimal _ttCostHKD = 0;
                    foreach (GetStockSalesItemLstByItemResult _item in _rp.wLst.ToList()) {
                        if (_item.wQty > 0) {
                            GetStockSalesItemLstResult _record = new GetStockSalesItemLstResult() {
                                RecordState = "I",
                                RowID = 0,
                                wStockSalesDtlRid = TempRid,
                                wPurchaseRid = _item.wPurchaseRid,
                                wLotNo = _item.wLotNo.Substring(7),
                                wBatchNo = _item.wBatchNo,
                                wQty = _item.wQty,
                                wUnitCostHKD = _item.wUnitCost * _item.wCurrRate,
                                wStatus = 'A'
                            };
                            _ttCostHKD += _record.wUnitCostHKD * _record.wQty;
                            StockSalesItemLstData.Add(_record);
                            StockSalesItemLstTmpData.Add(_record);
                        }
                    }

                    StockSalesDtlLstData.Where(x => x.TempRowID == TempRid).ToList().ForEach(fe => fe.wTotalCostHKD = _ttCostHKD);
                    StockSalesDtlLstData.Where(x => x.TempRowID == TempRid).ToList().ForEach(fe => fe.wTotalPriceHKD = fe.wUnitPriceHKD * fe.wQty);
                }
            }

            // Total Sales Amount
            StockSalesResultData.wSalesTotalPrice = StockSalesDtlLstData.Sum(s => s.wTotalPriceHKD);
            StockSalesResultData.wExpenseAmount = StockSalesResultData.wSalesTotalPrice;

            //Update wTotalCost
            StockSalesResultData.wTotalCost = StockSalesDtlLstData.Sum(s => s.wTotalCostHKD);

            if (StockSalesDtlLstData.Count > 0) {
                IsEnable_Warehouse = string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN" ? true : false;
                // IsEnable_SalesType = false;

                StockSalesDtlLstResult = StockSalesDtlLstData.FirstOrDefault();
            }

            // Reset Input           
            InputBarcode = "";
            InputSerialNo = "";
            SelectedCategoryId = "";
            ItemId = "";
            wTotalPriceHKD = 0;
            wQty = 0;

            // Lock Warehouse Control that Items (For Insert Mode)
            if (StockSalesItemLstTmpData != null && StockSalesItemLstTmpData.Count() > 0) {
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
        private void EditData(object pRecord) {
            GetStockSalesDtlLstResult result = pRecord as GetStockSalesDtlLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bRefNo = SelectedOutWarehouse, bFunctionCd = ViewModelCode.STOCKSALESDTL };
            CreatePopup(typeof(StockSalesItemDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadData(CurrentRid);
            LoadDtlLstData(CurrentRid);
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
            // Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            GetStockSalesDtlLstResult result = pRecord as GetStockSalesDtlLstResult;
            if (result.TempRowID > 0) {
                StockSalesDtlLstData.Remove(StockSalesDtlLstData.Where(x => x.TempRowID == result.TempRowID).FirstOrDefault());

                //StockSalesItemLstData.Remove(StockSalesItemLstData.Where(x => x.wStockSalesDtlRid == result.TempRowID && x.RecordState == "I").FirstOrDefault());
                //StockSalesItemLstTmpData.Remove(StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == result.TempRowID && x.RecordState == "I").FirstOrDefault());

                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstData.Where(x => x.wStockSalesDtlRid == result.TempRowID && x.RecordState == "I").ToList()) {
                    StockSalesItemLstData.Remove(_rc);
                }
                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == result.TempRowID && x.RecordState == "I").ToList()) {
                    StockSalesItemLstTmpData.Remove(_rc);
                }
            } else {
                result.RecordState = "D";
                StockSalesDtlDelLstData.Add(result);
                StockSalesDtlLstData.Remove(StockSalesDtlLstData.Where(x => x.RowID == result.RowID).FirstOrDefault());

                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstData.Where(x => x.wStockSalesDtlRid == result.RowID).ToList()) {
                    StockSalesItemLstData.Remove(_rc);
                }
                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == result.RowID).ToList()) {
                    StockSalesItemLstTmpData.Remove(_rc);
                }
            }
            StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();

            StockSalesResultData.wSalesTotalPrice = StockSalesDtlLstData.Sum(s => s.wTotalPriceHKD);

            if (StockSalesDtlLstData == null || StockSalesDtlLstData.Count() == 0) {
                if (SelectedSalesType == "PICKUP") {
                    UcAgentVM_Recipient.wIsEnabled = true;
                }
                IsEnable_Warehouse = true;
            }
        }

        public override void Run_DelCommand() {
            try {
                StockSalesResultData.wUpdBy = (long)base.UpdateUserRid;
                StockSalesResultData.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();
                SetStockSalesRt _rt = new SetStockSalesRt();
                GetStockSalesResult[] _lst = new GetStockSalesResult[1];
                _lst[0] = StockSalesResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetStockSalesRp _rp = _repository.SetStockSales(_rt);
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
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    DelItem(pParam.bData);
                    LoadData(CurrentRid);
                    LoadDtlLstData(CurrentRid);
                    break;
            }
        }
        #endregion

        private void LoadData(long pRowID) {
            try {
                GetStockSalesRp _u = _repository.GetStockSales(new GetStockSalesRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockSalesResult[] _lst = _u.wLst;
                        StockSalesResultData = _lst.FirstOrDefault();
                        CurrentRid = _lst.FirstOrDefault().RowID;
                        SelectedDebitCompNo = StockSalesResultData.wDebitCompNo;
                        SelectedOutWarehouse = StockSalesResultData.wOutWarehouseRid.ToString();
                        if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                            Selectedhouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                        }

                        if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                            ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                            if (SysInfo.mServiceCounter.Where(s => s.RowID == StockSalesResultData.wDebitCounterRid).Any() && StockSalesResultData.wDebitCounterRid > 0) {
                                mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == StockSalesResultData.wDebitCounterRid).FirstOrDefault();
                                _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                                SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                            }
                        }

                        SelectedSalesType = StockSalesResultData.wSalesType;
                        SelectedPaymentMethod = StockSalesResultData.wPaymentMethod;
                        SelectedGiftReasonCd = StockSalesResultData.wGiftReasonCd;
                        SelectedCancelReasonCd = StockSalesResultData.wCancelReasonCd;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = StockSalesResultData.wDebitAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        UcAgentVM_Recipient.wAgentCodeIn = StockSalesResultData.wRecipientAgentCodeIn;
                        //UcAmountVM.wAmount = StockSalesResultData.wSalesTotalPrice;
                        SelectedSalesStatus = StockSalesResultData.wSalesStatus.ToString();
                        SelectedStatus = StockSalesResultData.wStatus.ToString();
                        SelectedDepartment = DepartmentLst.Where(q => q.Key == StockSalesResultData.wSalesDeptCd).FirstOrDefault();
                        SelectedStaff = StaffLst.Where(q => q.RowID == StockSalesResultData.wSalesmanRid).FirstOrDefault();
                        _lastWarehouse = SelectedOutWarehouse;
                        IsEnable_Warehouse = string.IsNullOrEmpty(SelectedSalesStatus) || SelectedSalesStatus == "OPEN" ? true : false;
                        IsEnable_SalesType = false;
                        // IsEnable_Pickup = false;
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

                            HideColumns = SelectedSalesType == "PICKUP" ? "0,6" : "4,5";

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

                            HideColumns = SelectedSalesType == "PICKUP" ? "0,5" : "0,4,5";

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
                            HideColumns = SelectedSalesType == "PICKUP" ? "0,5" : "0,4,5";
                        }
                    }
                    //LoadUsers();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDtlLstData(long pRowID) {
            try {

                GetItemLstRp _itemRp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = 0, pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });

                if (SelectedSalesType == "PICKUP") {
                    GetStockSalesItemLstByAgentRp _rp = _repository.GetStockSalesItemLstByAgent(new GetStockSalesItemLstByAgentRt() {
                        pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                        pAgentCodeIn = UcAgentVM_Recipient.wAgentCodeIn,
                        bIp = LoginInfo.wCurrentIp
                    });

                    StockSalesItemLstByAgentData = new ObservableCollection<GetStockSalesItemLstByAgentResult>();

                    if (_rp != null && _rp.wLst.Count() > 0) {
                        GetStockSalesItemLstByAgentResult[] _lst = _rp.wLst;
                        StockSalesItemLstByAgentData = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_lst);
                    }

                }

                GetStockSalesDtlLstRt _rt = new GetStockSalesDtlLstRt() {
                    pStockSalesRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                GetStockSalesDtlLstRp _u = _repository.GetStockSalesDtlLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetStockSalesDtlLstResult[] _lst = _u.wLst;
                        _u.wLst.ToList().ForEach(fe => fe.wItemName = _itemRp.wLst.Where(v => v.RowID == fe.wItemRid).Select(s => LoginInfo.wUsrSysLang == "zh-TW" ? s.wCName : s.wEName).FirstOrDefault() ?? "");

                        if (SelectedSalesStatus == "OPEN") {
                            _u.wLst.ToList().ForEach(fe => fe.wIsEnableDel = true);
                            if (_u.wLst.Count() == 0) {
                                IsEnable_Warehouse = true;
                            }
                        }

                        if (StockSalesDtlLstData != null) {
                            StockSalesDtlLstData.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
                        }
                        StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();
                        StockSalesDtlLstData.CollectionChanged += StockSalesDtlLstDataCollectionChanged;

                        // StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>(_lst);

                        foreach (GetStockSalesDtlLstResult _rec in _u.wLst) {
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
                                wRecordCount = _rec.wRecordCount
                            };

                            //  Total Qty that Ordered and UnSettled
                            if (SelectedSalesType == "PICKUP" && StockSalesItemLstByAgentData != null) {
                                _rc.wOrgQty = StockSalesItemLstByAgentData.Where(w => w.wItemRid == _rc.wItemRid).Sum(s => s.wQty) ?? 0;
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

                            StockSalesDtlLstData.Add(_rc);
                            if (!_isFirstLoad)//第一次加载 都要重设原始数据，用于check click Esc button 詢問是否跳出,
                                __originalStockSalesDtlLstData.Add(_rc);
                        }

                    } else {
                        if (StockSalesDtlLstData != null) {
                            StockSalesDtlLstData.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
                        }
                        StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();
                        StockSalesDtlLstData.CollectionChanged += StockSalesDtlLstDataCollectionChanged;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return;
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

                GetStockSalesItemLstRp _u = _repository.GetStockSalesItemLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>(_u.wLst);
                    } else {
                        StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();
                    }

                    if (StockSalesItemLstTmpData != null) {
                        foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == pRowID).ToList()) {
                            StockSalesItemLstTmpData.Remove(_rc);
                        }
                    }

                    foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstData.ToList()) {
                        StockSalesItemLstTmpData.Add(_rc);
                    }

                    /*
                    if (SelectedSalesStatus == "OPEN" && SelectedSalesType == "PICKUP") {
                        GetStockSalesItemLstByAgentRp _rp = _repository.GetStockSalesItemLstByAgent(new GetStockSalesItemLstByAgentRt() {
                            pWarehouseRid = Func.ConvertStringToInt64(SelectedOutWarehouse),
                            pAgentCodeIn = UcAgentVM_Recipient.wAgentCodeIn
                        });

                        if (_rp != null && _rp.wLst.Count() > 0) {
                            int _ttOrgQty = 0;
                            int _wOrgQty = 0;
                            foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLstData.ToList()) {
                                StockSalesItemLstData.Where(q => q.wStockSalesDtlRid == _rec.RowID).ToList().ForEach(fe => fe.wItemRid = _rec.wItemRid);
                                foreach (GetStockSalesItemLstResult _dtl in StockSalesItemLstData.Where(q => q.wStockSalesDtlRid == _rec.RowID).ToList()) {
                                    _wOrgQty = _rp.wLst.Where(x => x.wPurchaseRid == _dtl.wPurchaseRid && x.wItemRid == _rec.wItemRid).Sum(s => s.wQty) ?? 0;
                                    _ttOrgQty += _wOrgQty;
                                    StockSalesItemLstData.Where(x => x.wPurchaseRid == _dtl.wPurchaseRid && x.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wOrgQty = _wOrgQty);
                                }
                                StockSalesDtlLstData.Where(x => x.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wOrgQty = _ttOrgQty);
                                if (IsInitState) {
                                    StockSalesDtlLstData.Where(x => x.wItemRid == _rec.wItemRid).ToList().ForEach(fe => fe.wConfirmQty = fe.wQty);
                                }
                            }
                            StockSalesDtlLstData.ToList().ForEach(fe => fe.wUnSettledQty = fe.wOrgQty - fe.wQty);

                            if (StockSalesItemLstTmpData != null) {
                                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == pRowID).ToList()) {
                                    StockSalesItemLstTmpData.Remove(_rc);
                                }
                            }

                            foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstData.ToList()) {
                                StockSalesItemLstTmpData.Add(_rc);
                            }
                        }

                    } else {

                        if (StockSalesItemLstTmpData != null) {
                            foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == pRowID).ToList()) {
                                StockSalesItemLstTmpData.Remove(_rc);
                            }
                        }
                        foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstData.ToList()) {
                            StockSalesItemLstTmpData.Add(_rc);
                        }
                    }
                    */


                    //// Reload Temp Input Records
                    //if (pTempRid > 0) {
                    //    foreach (GetStockSalesItemLstResult _rec in StockSalesItemLstTmpData.Where(s => s.wStockSalesDtlRid == pTempRid).ToList()) {
                    //        StockSalesItemLstData.Add(_rec);
                    //    }
                    //}
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return;
        }
        private void LoadItemDtlLstData_Temp(long pRowID, long pTempRid) {
            StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();
            // Reload Temp Input Records
            if (pTempRid > 0) {
                foreach (GetStockSalesItemLstResult _rec in StockSalesItemLstTmpData.Where(s => s.wStockSalesDtlRid == pTempRid).ToList()) {
                    StockSalesItemLstData.Add(_rec);
                }
            } else if (pRowID > 0) {
                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData.Where(x => x.wStockSalesDtlRid == pRowID).ToList()) {
                    StockSalesItemLstData.Add(_rc);
                }
            }
            return;
        }
        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return false;
            } else if (string.IsNullOrEmpty(selectedServiceCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtServiceCounter)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedPaymentMethod)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPaymentMethod)));
                return false;
            } else if (StockSalesResultData.wSalesDt == null) {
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
            }
            /*else if (IsExistItemTran()) {
              ShowMessage(DialogType.Caution, string.Format(Lang.msgWarehouseChanged, string.Concat(Lang.btnProcItemLotNo)));
               return false;
             } */
            else if ((StockSalesResultData.wSalesDt == null || StockSalesResultData.wSalesDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesDateTime)));
                return false;
            } else if ((StockSalesResultData.wDebitDt == null || StockSalesResultData.wDebitDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDebitDate)));
                return false;
            } else if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && (StockSalesResultData.wCancelDt == null || StockSalesResultData.wCancelDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCancelDate)));
                return false;
            } else if ((SelectedSalesStatus == "REFUND") && (StockSalesResultData.wCancelDebitDt == null || StockSalesResultData.wCancelDebitDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCancelDate)));
                return false;
            } else if (SelectedSalesStatus == "VOID" && StockSalesResultData.wCancelDt < StockSalesResultData.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDate), string.Concat(Lang.wDebitDate)));
                return false;
            } else if (SelectedSalesStatus == "REFUND" && StockSalesResultData.wCancelDt < StockSalesResultData.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDate), string.Concat(Lang.wDebitDate)));
                return false;
            } else if (SelectedSalesStatus == "REFUND" && StockSalesResultData.wCancelDebitDt < StockSalesResultData.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDebitDate), string.Concat(Lang.wDebitDate)));
                return false;
            } else if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && string.IsNullOrEmpty(SelectedCancelReasonCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCancelRefundReason)));
                return false;
            } else if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && SelectedCancelReasonCd == "05" && string.IsNullOrEmpty(StockSalesResultData.wCancelOtherReason)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOtherReason)));
                return false;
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
            return true;
        }
        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "COMPLETE":
                    if (StockSalesDtlLstData == null || StockSalesDtlLstData.Count() <= 0) {
                        ShowMessage(DialogType.Warning, Lang.msgInvalidData_NoSalesDtl_CompleteStatus);
                        return;
                    }
                    //fixed bug --特殊操作：客户新增dtl数据后，没有按save 直接按完成，这样 付款方式为 公司送客 就会没有在送礼/特批哪里产生一条数据                   
                    if (SelectedPaymentMethod == "GC") {
                        foreach (var item in StockSalesDtlLstData) {
                            if (item.wStockSalesRid == 0) {
                                ShowMessage(DialogType.Caution, Lang.msg_saveAirBookingFirst);
                                return;
                            }
                        }
                    }

                    _isClickComplete = true;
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
                    StockSalesResultData.wCancelDt = DateTime.Now;
                    StockSalesResultData.wCancelDebitDt = DateTime.Now;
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
                    StockSalesResultData.wCancelDt = DateTime.Now;
                    break;
            }
        }
        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        IsVisEditMode = Visibility.Visible;
                        LoadSalesStatus();
                        LoadData(CurrentRid);
                        LoadDtlLstData(CurrentRid);

                        if (StockSalesDtlLstData != null && StockSalesDtlLstData.Count() > 0) {
                            _isReloadGrid = true;
                            StockSalesDtlLstResult = StockSalesDtlLstData.FirstOrDefault();
                        }
                    } else {
                        Run_CloseCommand();
                    }
                } else {
                    if (_isClickComplete) {
                        SelectedSalesStatus = "OPEN";
                        Set_CommandEnable(CommandLst.Ext1Command, true);
                        Set_CommandEnable(CommandLst.Ext2Command, true);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
                _isClickComplete = false;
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

                StockSalesResultData.wDebitCounterRid = Func.ConvertStringToInt64(selectedServiceCounter);
                StockSalesResultData.wDebitCompNo = SysInfo.mServiceCounter.Where(x => x.RowID == StockSalesResultData.wDebitCounterRid).FirstOrDefault().wRollexCompNo;
                //StockSalesResultData.wDebitCompNo = SelectedDebitCompNo;
                StockSalesResultData.RowID = CurrentRid;
                StockSalesResultData.wOutWarehouseRid = Convert.ToInt64(SelectedOutWarehouse);
                StockSalesResultData.wPaymentMethod = SelectedPaymentMethod;
                StockSalesResultData.wGiftReasonCd = SelectedGiftReasonCd;
                StockSalesResultData.wDebitAgentCodeIn = UcAgentVM.wAgentCodeIn;
                StockSalesResultData.wRecipientAgentCodeIn = SelectedSalesType == "PICKUP" ? UcAgentVM_Recipient.wAgentCodeIn : "";
                //StockSalesResultData.wSalesTotalPrice = UcAmountVM.wAmount;
                StockSalesResultData.wSalesStatus = SelectedSalesStatus;
                StockSalesResultData.wStatus = Convert.ToChar(SelectedStatus);
                StockSalesResultData.wSalesDeptCd = SelectedDepartment.Key;
                StockSalesResultData.wSalesmanRid = SelectedStaff.RowID;
                StockSalesResultData.wSalesType = SelectedSalesType;
                StockSalesResultData.wCancelReasonCd = SelectedCancelReasonCd;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    StockSalesResultData.wCrtBy = (long)base.UpdateUserRid;
                }
                StockSalesResultData.wUpdBy = (long)base.UpdateUserRid;
                StockSalesResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                ActionInventoryStockSalesRt _rt = new ActionInventoryStockSalesRt();
                GetStockSalesResult[] _lst = new GetStockSalesResult[1];
                _lst[0] = StockSalesResultData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                // Sales Details List
                ObservableCollection<GetStockSalesDtlLstResult> _dtl = new ObservableCollection<GetStockSalesDtlLstResult>();
                foreach (GetStockSalesDtlLstResult _rc in StockSalesDtlLstData) {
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
                foreach (GetStockSalesItemLstResult _rc in StockSalesItemLstTmpData) {
                    _rc.RecordState = _rc.RecordState == "N" ? "U" : _rc.RecordState;
                    _rc.wCrtBy = (long)base.UpdateUserRid;
                    _rc.wUpdBy = (long)base.UpdateUserRid;
                    _item.Add(_rc);
                }

                if (_item != null && _item.Count > 0) {
                    _rt.pItemLst = _item.ToArray();
                }

                ActionInventoryStockSalesRp _rp = _repository.ActionInventoryStockSales(_rt);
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
                        StockSalesResultData.RowID = _rp.wLst.FirstOrDefault().RowID;
                        CurrentRid = StockSalesResultData.RowID;
                        LoadDtlLstData(CurrentRid);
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
        private void DelItem(object pRecord) {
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
                SetStockSalesDtlRp _setRp = _repository.SetStockSalesDtl(_setRt);

                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details - Delete", ParamIn.bActionType.ToString(), _setRp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Details - Delete", ex.Message));
            }
        }
        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadDtlLstData(CurrentRid);
                    break;
            }
        }
        #endregion


        private void LoadStatus() {
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        private void LoadPaymentMethod() {
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PAYMENT_TYPE_INVENTORY").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                PaymentMethodLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        private void LoadSalesStatus() {
            try {
                string _scopeType = "STATE";
                string _processType = "INVENTORY_SALES";

                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = _repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });

                // add current status
                //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + SelectedSalesStatus), Key = SelectedSalesStatus });
                _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(SelectedSalesStatus)).FirstOrDefault().wTitle, Key = SelectedSalesStatus });

                if (ParamIn.bActionType == ActionType.UPDATE) {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        foreach (GetProcessLst_InventoryResult result in _rp.wLst.Where(q => q.wPreviousStepValue == SelectedSalesStatus).ToList())
                            //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                SalesStatusLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        private void LoadOutWarehouse() {
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                WarehouseLstResultData = new List<GetWarehouseLstResult>();
                GetWarehouseLstRp _rp = _repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = "", pDepartmentCode = "", pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    //foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedOutWarehouse) ? "0" : SelectedOutWarehouse)).ToList())
                    foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => (q.wStatus == 'A' || q.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse)) && ((ParamIn.bActionType == ActionType.UPDATE && q.RowID == Func.ConvertStringToInt64(SelectedOutWarehouse)) || (q.wDepartmentCode == LoginInfo.wDept && q.wCounterRid == LoginInfo.wServiceCounterRid))).ToList()) {
                        WarehouseLstResultData.Add(result);
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                    }
                }
                OutWarehouseList = _lst;
                OutWarehouseLst = _lst;
                if (OutWarehouseLst != null && OutWarehouseLst.Count > 0 && !string.IsNullOrEmpty(SelectedOutWarehouse)) {
                    Selectedhouse = OutWarehouseLst.Where(obj => obj.Key == SelectedOutWarehouse).FirstOrDefault();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadDepartment() {
            DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);

            // Do not show the first element by default.
            if (DepartmentLst.Count > 0) {
                if (DepartmentLst.Where(w => w.Key == LoginInfo.wDept).Any())
                    SelectedDepartment = DepartmentLst.Where(w => w.Key == LoginInfo.wDept).FirstOrDefault();
                else
                    SelectedDepartment = DepartmentLst[0];
            }
        }

        private bool IsExistItemTran() {
            bool _rtn = false;
            if (ParamIn.bActionType == ActionType.UPDATE && _lastWarehouse != SelectedOutWarehouse) {
                GetStockSalesDtlRp _rp = _repository.GetStockSalesDtl(new GetStockSalesDtlRt() {
                    pRowID = CurrentRid,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    if (_rp.wLst.FirstOrDefault().wQty > 0) {
                        _rtn = true;
                    }
                }
            }
            return _rtn;
        }
        public void OnGetStaffSalesCommand(string pInputStaff) {
        }

        public void ConfirmQtyChangefn() {
            int test = StockSalesDtlLstResult.wConfirmQty;
        }

        private void LoadCategory() {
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
            }
        }
        private void LoadCategory_Pickup() {
            try {
                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                _lst.Add(new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 });
                GetItemCategoryLstRp _rp = _repository.GetItemCategoryLst(new GetItemCategoryLstRt() { pName = "", pStatus = ' ', pPageNum = 1, pPageSize = 999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemCategoryLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedCategoryId) ? "0" : SelectedCategoryId)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                CategoryLst_Pickup = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadItem() {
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
                GetItemLstRp _rp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = Convert.ToInt64(SelectedCategory_PickupId == "" ? "-1" : SelectedCategory_PickupId), pPageNum = 1, pPageSize = 999999, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    foreach (GetItemLstResult result in _rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == Convert.ToInt64(string.IsNullOrEmpty(SelectedItem_PickupId) ? "0" : SelectedItem_PickupId)).ToList())
                        _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
                }
                ItemLst_Pickup = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadItemList() {
            try {
                GetItemLstRp _rp = _repository.GetItemLst(new GetItemLstRt() { pName = "", pIsSerialItem = ' ', pStatus = ' ', pBarcode = "", pCategoryRid = Convert.ToInt64(SelectedCategoryId == "" ? "-1" : SelectedCategoryId), pPageNum = 1, pPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    ItemList = _rp.wLst.ToList();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadCompany() {
            ObservableCollection<Option> strList = new ObservableCollection<Option>();
            strList.Add(new Option { Title = string.Empty, Key = "" });
            if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                foreach (UcCompanyModel result in SysInfo.UcCompany.ToList())
                    if (result.wCageCodeIn != null) {
                        if (LoginInfo.wUsrSysLang.ToLower().Equals("en-gb")) {
                            strList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                        } else {
                            strList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                        }
                    }
            }
            CompNoLst = strList;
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
        private void CleanDetailsInput() {
            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (SelectedSalesStatus == "OPEN" && (StockSalesDtlLstData != null && StockSalesDtlLstData.Count() > 0)) {
                    foreach (GetStockSalesDtlLstResult _rec in StockSalesDtlLstData.Where(s => s.TempRowID == 0)) {
                        _rec.RecordState = "D";
                        StockSalesDtlDelLstData.Add(_rec);
                    }
                    StockSalesResultData.wSalesTotalPrice = 0;
                    StockSalesResultData.wExpenseAmount = 0;
                }
            }
            if (SelectedSalesType == "PICKUP") {
                SelectedCategory_PickupId = "";
                SelectedItem_PickupId = "";
                //SelectedLotNo_Pickup = "-1";
            }

            TempRid = 0;
            UcAgentVM_Recipient.wAgentCodeIn = "";
            StockSalesDtlLstData = new ObservableCollection<GetStockSalesDtlLstResult>();
            // StockSalesDtlDelLstData = new DataList<GetStockSalesDtlLstResult>();
            StockSalesItemLstData = new DataList<GetStockSalesItemLstResult>();
            StockSalesItemLstTmpData = new DataList<GetStockSalesItemLstResult>();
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
            __originalStockSalesResultData = (GetStockSalesResult)RollsMary.Share.Utils.CloneObject(StockSalesResultData);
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
            if (StockSalesResultData.wSalesDt != __originalStockSalesResultData.wSalesDt)
                return false;
            if (StockSalesResultData.wCancelDt != __originalStockSalesResultData.wCancelDt)
                return false;
            if (StockSalesResultData.wDebitDt != __originalStockSalesResultData.wDebitDt)
                return false;
            if (StockSalesResultData.wCancelDebitDt != __originalStockSalesResultData.wCancelDebitDt)
                return false;
            if (StockSalesResultData.wCancelOtherReason != __originalStockSalesResultData.wCancelOtherReason)
                return false;
            if (StockSalesResultData.wCurrCode != __originalStockSalesResultData.wCurrCode)
                return false;
            if (StockSalesResultData.wSalesTotalPrice != __originalStockSalesResultData.wSalesTotalPrice)
                return false;
            if (StockSalesResultData.wExpenseAmount != __originalStockSalesResultData.wExpenseAmount)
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
            if (__originalStockSalesDtlLstData.Count != (StockSalesDtlLstData?.Count ?? 0))
                return false;
            if (StockSalesDtlLstData != null)
                foreach (var item in StockSalesDtlLstData) {
                    foreach (var p in __originalStockSalesDtlLstData) {
                        if (item.RowID == p.RowID && item.wConfirmQty != p.wConfirmQty) {
                            return false;
                        }
                    }
                }
            return true;
        }

        #endregion
        /*
        private void ProcessGenItemLotNo() {
            try {
                GetStockSalesItemResult _rec = new GetStockSalesItemResult();
                _rec.RowID = -999;
                _rec.wStockSalesDtlRid = CurrentRid;
                _rec.wQty = StockSalesDtlResultData.wQty;
                _rec.wUpdBy = (long)base.UpdateUserRid;
                _rec.wPurchaseRid = Func.ConvertStringToInt64(SelectedOutWarehouse);        //Warehouse Rid
                _rec.wCrtBy = Convert.ToInt64(SelectedItem);                //For SelectedItem Rid               
                _rec.RecordState = "D";

                SetStockSalesItemRt _setRt = new SetStockSalesItemRt();
                GetStockSalesItemResult[] _dtlLst = new GetStockSalesItemResult[1];
                _dtlLst[0] = _rec;
                _setRt.pLst = _dtlLst;
                _setRt.pAgentCodeIn = UcAgentVM_Booking.wAgentCodeIn ?? "";
                _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                _setRt.pCompNo = LoginInfo.wCompNo;
                SetStockSalesItemRp _setRp = _repository.SetStockSalesItem(_setRt);
                if (!_setRp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Item Details - Process Item Lot No", ParamIn.bActionType.ToString(), _setRp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Item Details - Process Item Lot No", ex.Message));
            } finally {
                IsBusy = false;
            }
        }*/
    }

}
