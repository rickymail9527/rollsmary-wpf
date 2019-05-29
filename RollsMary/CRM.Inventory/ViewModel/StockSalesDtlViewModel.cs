using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.View;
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
using System.Collections.Specialized;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class StockSalesDtlViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            if (__ucAgentVM != null) {
                __ucAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                __ucAgentVM.Reset();
                __ucAgentVM = null;
            }

            if (__ucAgentVM_Recipient != null) {
                __ucAgentVM_Recipient.Reset();
                __ucAgentVM_Recipient = null;
            }

            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.Cleanup();
                __ucTaskSheetLstVM = null;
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

        #region PRIVATE VARIABLES
        private IInventoryRepository __repository;

        private bool __isUpdateGrid;
        private bool __isReloadGrid;
        private bool __isLoaded;
        private bool __isClickComplete;

        private GetStockSalesResult __oldStockSalesResult;
        private ObservableCollection<GetStockSalesDtlLstResult> __oldStockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
        private ObservableCollection<GetStockSalesItemLstResult> __oldStockSalesItemLst = new ObservableCollection<GetStockSalesItemLstResult>();
        private string __oldSelectedCancelReasonCd;
        private string __oldServiceStrCounterName;
        private string __oldSelectedSalesType;
        private string __oldHouseName;
        private string __oldSelectedPaymentMethod;
        private string __oldSelectedGiftReasonCd;
        private string __oldDepartmentName;
        private string __oldcmbStaffText;
        private string __oldSelectedCategory_Pickup;
        private string __oldSelectedItem_Pickup;
        private string __oldInputBarcode;
        private string __oldInputSerialNo;
        private string __oldSelectedCategory;
        private string __oldSelectedItem;
        private string __oldUcAgentVM_RecipientCodeIn;
        private string __origianlUcAgentVMCodeIn;
        private string __origianStatus;
        #endregion

        #region PROPERTY
        // 扣數戶口
        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd) {
                        IncludeTerminate = "I",
                        wAgentCodeText = Lang.wDebitAgent,
                        IsPopup = false,
                        IsShowAgentRemark = false
                    };
                    __ucAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }

                return __ucAgentVM;
            }
        }

        //提貨戶口
        private UcAgentViewModel __ucAgentVM_Recipient;
        public UcAgentViewModel UcAgentVM_Recipient {
            get {
                if (__ucAgentVM_Recipient == null) {
                    __ucAgentVM_Recipient = new UcAgentViewModel(this.FunctionCd) {
                        IncludeTerminate = "I",
                        wAgentCodeText = Lang.txtPickupAccount,
                        IsPopup = false,
                        IsShowAgentRemark = false
                    };
                }

                return __ucAgentVM_Recipient;
            }
        }

        private GetStockSalesResult __stockSalesResult;
        public GetStockSalesResult StockSalesResult {
            get { return __stockSalesResult; }
            set { Set(() => StockSalesResult, ref __stockSalesResult, value); }
        }

        private ObservableCollection<GetStockSalesDtlLstResult> __stockSalesDtlLst;
        public ObservableCollection<GetStockSalesDtlLstResult> StockSalesDtlLst {
            get {
                if (__stockSalesDtlLst == null) {
                    __stockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
                    __stockSalesDtlLst.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
                    __stockSalesDtlLst.CollectionChanged += StockSalesDtlLstDataCollectionChanged;
                }

                return __stockSalesDtlLst;
            }
            set {
                Set(() => StockSalesDtlLst, ref __stockSalesDtlLst, value);
                if (value != null) {
                    value.CollectionChanged -= StockSalesDtlLstDataCollectionChanged;
                    value.CollectionChanged += StockSalesDtlLstDataCollectionChanged;
                }
            }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get { return __ucTaskSheetLstVM ?? (__ucTaskSheetLstVM = new UcTaskSheetLstViewModel()); }
        }

        private Share.ShareService.GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public Share.ShareService.GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __cancelReasonLst;
        public ObservableCollection<Option> CancelReasonLst {
            get { return __cancelReasonLst; }
            set { Set(() => CancelReasonLst, ref __cancelReasonLst, value); }
        }

        private ObservableCollection<GetWarehouseLstResult> __allWarehouseLst;
        public ObservableCollection<GetWarehouseLstResult> AllWarehouseLst {
            get { return __allWarehouseLst; }
            set { Set(() => AllWarehouseLst, ref __allWarehouseLst, value); }
        }

        private ObservableCollection<Option> __outWarehouseLst;
        public ObservableCollection<Option> OutWarehouseLst {
            get { return __outWarehouseLst; }
            set { Set(() => OutWarehouseLst, ref __outWarehouseLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __salesTypeLst;
        public ObservableCollection<Option> SalesTypeLst {
            get { return __salesTypeLst; }
            set { Set(() => SalesTypeLst, ref __salesTypeLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        // 所有產品名稱
        private ObservableCollection<GetItemLstResult> __allItemLst;
        public ObservableCollection<GetItemLstResult> AllItemLst {
            get { return __allItemLst; }
            set { Set(() => AllItemLst, ref __allItemLst, value); }
        }

        // 產品信息
        private GetPurchaseByLotNoResult __purchaseByLotResult;
        public GetPurchaseByLotNoResult PurchaseByLotResult {
            get { return __purchaseByLotResult; }
            set { Set(() => PurchaseByLotResult, ref __purchaseByLotResult, value); }
        }

        // 選擇所有產品
        private bool __isSelectedAllItem;
        public bool IsSelectedAllItem {
            get { return __isSelectedAllItem; }
            set { Set(() => IsSelectedAllItem, ref __isSelectedAllItem, value); }
        }

        private bool __isServiceCounterEnable = true;
        public bool IsServiceCounterEnable {
            get { return __isServiceCounterEnable; }
            set { Set(() => IsServiceCounterEnable, ref __isServiceCounterEnable, value); }
        }

        private Option __selectedServiceCounter;
        public Option SelectedServiceCounter {
            get { return __selectedServiceCounter; }
            set {
                Set(() => SelectedServiceCounter, ref __selectedServiceCounter, value);
                SelectedServiceCounterRid = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __selectedServiceCounterRid;
        public string SelectedServiceCounterRid {
            get { return __selectedServiceCounterRid; }
            set { Set(() => SelectedServiceCounterRid, ref __selectedServiceCounterRid, value); }
        }

        private string __selectedServiceCounterName;
        public string SelectedServiceCounterName {
            get { return __selectedServiceCounterName; }
            set { Set(() => SelectedServiceCounterName, ref __selectedServiceCounterName, value); }
        }

        private Option __selectedDepartment;
        public Option SelectedDepartment {
            get { return __selectedDepartment; }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                SelectedDepartmentCd = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __selectedDepartmentCd;
        public string SelectedDepartmentCd {
            get { return __selectedDepartmentCd; }
            set {
                if (__selectedDepartmentCd != value) {
                    Set(() => SelectedDepartmentCd, ref __selectedDepartmentCd, value);

                    if (!string.IsNullOrWhiteSpace(value)) {
                        var _rt = new GetUsers_ByDeptRt {
                            pDept = value,
                            pStatus = string.Empty,
                            bLangCd = LoginInfo.wUsrSysLang,
                            bIp = LoginInfo.wCurrentIp
                        };
                        var _rp = __repository.GetUsers_ByDept(_rt);
                        if (_rp.msg == "OK") {
                            __allStaffLst = _rp.wLst?.ToList();
                            if (!this.__isLoaded) { // 如果是第一次加載，顯示部門下所有員工，因為可能員工刪除了會顯示不出來
                                StaffLst = __allStaffLst;
                            } else {
                                StaffLst = __allStaffLst?.Where(item => item.wStatus == "ACTIVE").ToList();
                            }
                        }
                    } else {
                        __allStaffLst = new List<GetUsers_ByDeptResult>();
                        StaffLst = new List<GetUsers_ByDeptResult>();
                        SelectedStaffName = string.Empty;
                        SelectedStaffRid = string.Empty;
                    }
                }
            }
        }

        private string __departmentName;
        public string DepartmentName {
            get { return __departmentName; }
            set { Set(() => DepartmentName, ref __departmentName, value); }
        }

        private List<GetUsers_ByDeptResult> __allStaffLst;
        private List<GetUsers_ByDeptResult> __staffLst;
        public List<GetUsers_ByDeptResult> StaffLst {
            get { return __staffLst; }
            set { Set(() => StaffLst, ref __staffLst, value); }
        }

        private GetUsers_ByDeptResult __selectedStaff;
        public GetUsers_ByDeptResult SelectedStaff {
            get { return __selectedStaff; }
            set {
                Set(() => SelectedStaff, ref __selectedStaff, value);
                if (value != null) {
                    SelectedStaffName = value.wCName;
                    SelectedStaffRid = value.RowID.ToString();
                } else {
                    SelectedStaffName = string.Empty;
                    SelectedStaffRid = string.Empty;
                }
            }
        }

        private string __selectedStaffRid;
        public string SelectedStaffRid {
            get { return __selectedStaffRid; }
            set { Set(() => SelectedStaffRid, ref __selectedStaffRid, value); }
        }

        private string __SelectedStaffName;
        public string SelectedStaffName {
            get { return __SelectedStaffName; }
            set { Set(() => SelectedStaffName, ref __SelectedStaffName, value); }
        }

        private string __staffText;
        public string StaffText {
            get { return __staffText; }
            set {
                if (__staffText != value) {
                    Set(() => StaffText, ref __staffText, value);

                    if (__allStaffLst != null) {
                        if (!string.IsNullOrEmpty(value)) {
                            if (!this.__isLoaded) { // 如果是第一次加載，顯示部門下所有員工，因為可能員工刪除了會顯示不出來
                                StaffLst = __allStaffLst.Where(item => string.Compare(item.wCName, value, true) == 0).ToList();
                            } else {
                                StaffLst = __allStaffLst.Where(item => item.wStatus == "ACTIVE" && string.Compare(item.wCName, value, true) == 0).ToList();
                            }
                        } else
                            StaffLst = __allStaffLst.Where(item => item.wStatus == "ACTIVE").ToList();
                    } else {
                        StaffLst = new List<GetUsers_ByDeptResult>();
                    }

                    RaisePropertyChanged("ShowStaffDropDown");
                }
            }
        }

        // 出貨倉庫
        private Option __selectedhouse;
        public Option Selectedhouse {
            get { return __selectedhouse; }
            set {
                Set(() => Selectedhouse, ref __selectedhouse, value);
                SelectedOutWarehouse = (value?.Key).IsNull(string.Empty);
                if (__isLoaded && (SelectedSalesStatus.IsNull("OPEN") == "OPEN")) {
                    CleanInputData();

                    if (value != null)
                        this.IsPickupLotNo = this.IsPickupLotNo; // reset一次原來的值
                }
            }
        }

        private string __selectedOutWarehouse;
        public string SelectedOutWarehouse {
            get { return __selectedOutWarehouse; }
            set { Set(() => SelectedOutWarehouse, ref __selectedOutWarehouse, value); }
        }

        private string __houseName;
        public string HouseName {
            get { return __houseName; }
            set { Set(() => HouseName, ref __houseName, value); }
        }

        private string __selectedSalesType = "NORMAL";
        public string SelectedSalesType {
            get { return __selectedSalesType; }
            set {
                Set(() => SelectedSalesType, ref __selectedSalesType, value);
                if (SelectedSalesType == "NORMAL") {
                    IsNormalSalesVisible = Visibility.Visible;
                    IsPickupVisible = Visibility.Collapsed;
                    IsRecipientAgentVisible = Visibility.Collapsed;
                    IsVisibleCnt = Visibility.Collapsed;
                    IsRecipientAgentEnable = false;
                    HideColumns = "1,5,6";
                } else {
                    IsNormalSalesVisible = Visibility.Collapsed;
                    IsPickupVisible = Visibility.Visible;
                    IsRecipientAgentVisible = Visibility.Visible;
                    IsRecipientAgentEnable = true;
                    //HideColumns = "0,1,7";

                    HideColumns = SelectedSalesStatus == "OPEN" ? "7" : "0,6";

                    UcAgentVM_Recipient.wIsEnabled = true;

                    SelectedPickupCategory = null;
                    SelectedPickupItem = null;
                }

                if (!IsInitState) {
                    CleanInputData();
                    UcAgentVM_Recipient.Reset();
                }

                RaisePropertyChanged("SelectedSalesType");
            }
        }

        private string __selectedGiftReasonCd = string.Empty;
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __selectedCancelReasonCd = string.Empty;
        public string SelectedCancelReasonCd {
            get { return __selectedCancelReasonCd; }
            set {
                Set(() => SelectedCancelReasonCd, ref __selectedCancelReasonCd, value);
                if (SelectedCancelReasonCd == "05") {
                    IsOtherCancelReasonVisible = Visibility.Visible;
                } else {
                    IsOtherCancelReasonVisible = Visibility.Collapsed;
                    StockSalesResult.wCancelOtherReason = string.Empty;
                }
            }
        }

        private string __selectedPaymentMethod;
        public string SelectedPaymentMethod {
            get { return __selectedPaymentMethod; }
            set {
                Set(() => SelectedPaymentMethod, ref __selectedPaymentMethod, value);

                if (value == "GC") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsBTM = Visibility.Collapsed;
                    StockSalesResult.wRemark = string.Empty;
                    StockSalesResult.wIsBorrowGoods = 'N';
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsBTM = Visibility.Visible;
                    SelectedGiftReasonCd = string.Empty;
                }
            }
        }

        private string __selectedSalesStatus;
        public string SelectedSalesStatus {
            get { return __selectedSalesStatus; }
            set { Set(() => SelectedSalesStatus, ref __selectedSalesStatus, value); }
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

        private bool __isWarehouseEnable;
        public bool IsWarehouseEnable {
            get { return __isWarehouseEnable; }
            set { Set(() => IsWarehouseEnable, ref __isWarehouseEnable, value); }
        }

        private bool __isRecipientAgentEnable;
        public bool IsRecipientAgentEnable {
            get { return __isRecipientAgentEnable; }
            set { Set(() => IsRecipientAgentEnable, ref __isRecipientAgentEnable, value); }
        }

        private bool __isSalesTypeEnable;
        public bool IsSalesTypeEnable {
            get { return __isSalesTypeEnable; }
            set { Set(() => IsSalesTypeEnable, ref __isSalesTypeEnable, value); }
        }

        private bool __isCancelDateEnable;
        public bool IsCancelDateEnable {
            get { return __isCancelDateEnable; }
            set { Set(() => IsCancelDateEnable, ref __isCancelDateEnable, value); }
        }

        private bool __isCancelDebitDateEnable;
        public bool IsCancelDebitDateEnable {
            get { return __isCancelDebitDateEnable; }
            set { Set(() => IsCancelDebitDateEnable, ref __isCancelDebitDateEnable, value); }
        }

        private bool __isCancelReasonEnable;
        public bool IsCancelReasonEnable {
            get { return __isCancelReasonEnable; }
            set { Set(() => IsCancelReasonEnable, ref __isCancelReasonEnable, value); }
        }

        private bool __isSalesDateTimeEnable;
        public bool IsSalesDateTimeEnable {
            get { return __isSalesDateTimeEnable; }
            set { Set(() => IsSalesDateTimeEnable, ref __isSalesDateTimeEnable, value); }
        }

        private bool __isDebitDateEnable;
        public bool IsDebitDateEnable {
            get { return __isDebitDateEnable; }
            set { Set(() => IsDebitDateEnable, ref __isDebitDateEnable, value); }
        }

        private bool __isSalesStaffEnable = true;
        public bool IsSalesStaffEnable {
            get { return __isSalesStaffEnable; }
            set { Set(() => IsSalesStaffEnable, ref __isSalesStaffEnable, value); }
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

        // 登錄的部門是否可以操作訂單
        private bool __isLoginDeptEnable = true;
        public bool IsLoginDeptEnable {
            get { return __isLoginDeptEnable; }
            set { Set(() => IsLoginDeptEnable, ref __isLoginDeptEnable, value); }
        }

        // preload完data，設置窗口居中
        private bool __isWindowCenterScreen;
        public bool IsWindowCenterScreen {
            get { return __isWindowCenterScreen; }
            set { Set(() => IsWindowCenterScreen, ref __isWindowCenterScreen, value); }
        }

        private Visibility __isRecipientAgentVisible = Visibility.Collapsed;
        public Visibility IsRecipientAgentVisible {
            get { return __isRecipientAgentVisible; }
            set {
                Set(() => IsRecipientAgentVisible, ref __isRecipientAgentVisible, value);
                UcAgentVM.wAgentCodeText = Lang.wDebitAgent + (value == Visibility.Visible ? "/" + Lang.txtOrderAccount : string.Empty);
            }
        }

        private Visibility __isPickupVisible = Visibility.Collapsed;
        public Visibility IsPickupVisible {
            get { return __isPickupVisible; }
            set { Set(() => IsPickupVisible, ref __isPickupVisible, value); }
        }

        // 一般銷售
        private Visibility __isNormalSalesVisible = Visibility.Collapsed;
        public Visibility IsNormalSalesVisible {
            get { return __isNormalSalesVisible; }
            set { Set(() => IsNormalSalesVisible, ref __isNormalSalesVisible, value); }
        }

        private Visibility __isCancelDateVisible = Visibility.Collapsed;
        public Visibility IsCancelDateVisible {
            get { return __isCancelDateVisible; }
            set { Set(() => IsCancelDateVisible, ref __isCancelDateVisible, value); }
        }

        private Visibility __isCancelReasonVisible = Visibility.Collapsed;
        public Visibility IsCancelReasonVisible {
            get { return __isCancelReasonVisible; }
            set { Set(() => IsCancelReasonVisible, ref __isCancelReasonVisible, value); }
        }

        private Visibility __isOtherCancelReasonVisible = Visibility.Collapsed;
        public Visibility IsOtherCancelReasonVisible {
            get { return __isOtherCancelReasonVisible; }
            set { Set(() => IsOtherCancelReasonVisible, ref __isOtherCancelReasonVisible, value); }
        }

        private Visibility __isCancelDebitDateVisible = Visibility.Collapsed;
        public Visibility IsCancelDebitDateVisible {
            get { return __isCancelDebitDateVisible; }
            set { Set(() => IsCancelDebitDateVisible, ref __isCancelDebitDateVisible, value); }
        }

        private Visibility __isItemDetailVisible = Visibility.Collapsed;
        public Visibility IsItemDetailVisible {
            get { return __isItemDetailVisible; }
            set { Set(() => IsItemDetailVisible, ref __isItemDetailVisible, value); }
        }

        private Visibility _isVisPaymentMethod_GC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_GC {
            get { return _isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref _isVisPaymentMethod_GC, value); }
        }

        private Visibility __isBTM;
        public Visibility IsBTM {
            get { return __isBTM; }
            set { Set(() => IsBTM, ref __isBTM, value); }
        }

        private Visibility __isVisibleCnt = Visibility.Collapsed;
        public Visibility IsVisibleCnt {
            get { return __isVisibleCnt; }
            set { Set(() => IsVisibleCnt, ref __isVisibleCnt, value); }
        }

        private long __tempRid;
        public long TempRid {
            get { return __tempRid; }
            set { Set(() => TempRid, ref __tempRid, value); }
        }

        private ObservableCollection<GetStockSalesItemLstByAgentResult> __stockSalesItemLstByAgent;
        public ObservableCollection<GetStockSalesItemLstByAgentResult> StockSalesItemLstByAgent {
            get { return __stockSalesItemLstByAgent; }
            set { Set(() => StockSalesItemLstByAgent, ref __stockSalesItemLstByAgent, value); }
        }

        #region 提貨
        private ObservableCollection<GetStockSalesDtlLstResult> __lotNoItemLst;
        public ObservableCollection<GetStockSalesDtlLstResult> LotNoItemLst {
            get { return __lotNoItemLst ?? (__lotNoItemLst = new ObservableCollection<GetStockSalesDtlLstResult>()); }
            set { Set(() => LotNoItemLst, ref __lotNoItemLst, value); }
        }

        private GetStockSalesDtlLstResult __stockSalesDtlResult;
        public GetStockSalesDtlLstResult StockSalesDtlResult {
            get { return __stockSalesDtlResult; }
            set {
                Set(() => StockSalesDtlResult, ref __stockSalesDtlResult, value);
                if (value != null) {
                    if (IsInitState || __isReloadGrid) {
                        __isReloadGrid = false;

                        foreach (var item in StockSalesDtlLst) {
                            LoadItemDtlLst(item.RowID);
                        }

                        if (StockSalesItemLstTmp?.Count > 0) {
                            var _lst = StockSalesItemLstTmp?.Select(item => (GetStockSalesItemLstResult)RollsMary.Share.Utils.CloneObject(item)).ToArray();
                            __oldStockSalesItemLst.AddRange(_lst);
                        }

                    } else {
                        LoadItemDtlLst(value.RowID, value.TempRowID);
                    }
                }
            }
        }

        private ObservableCollection<GetStockSalesDtlLstResult> __stockSalesDtlDelLst;
        public ObservableCollection<GetStockSalesDtlLstResult> StockSalesDtlDelLst {
            get { return __stockSalesDtlDelLst ?? (__stockSalesDtlDelLst = new ObservableCollection<GetStockSalesDtlLstResult>()); }
            set { Set(() => StockSalesDtlDelLst, ref __stockSalesDtlDelLst, value); }
        }

        private DataList<GetStockSalesItemLstResult> __stockSalesItemLst;
        public DataList<GetStockSalesItemLstResult> StockSalesItemLst {
            get { return __stockSalesItemLst ?? (__stockSalesItemLst = new DataList<GetStockSalesItemLstResult>()); }
            set { Set(() => StockSalesItemLst, ref __stockSalesItemLst, value); }
        }

        private DataList<GetStockSalesItemLstResult> __stockSalesItemLstTmp;
        public DataList<GetStockSalesItemLstResult> StockSalesItemLstTmp {
            get { return __stockSalesItemLstTmp ?? (__stockSalesItemLstTmp = new DataList<GetStockSalesItemLstResult>()); }
            set { Set(() => StockSalesItemLstTmp, ref __stockSalesItemLstTmp, value); }
        }

        private ObservableCollection<Option> __pickupCategoryLst;
        public ObservableCollection<Option> PickupCategoryLst {
            get { return __pickupCategoryLst; }
            set { Set(() => PickupCategoryLst, ref __pickupCategoryLst, value); }
        }

        private ObservableCollection<Option> __pickupItemLst;
        public ObservableCollection<Option> PickupItemLst {
            get { return __pickupItemLst; }
            set { Set(() => PickupItemLst, ref __pickupItemLst, value); }
        }

        private ObservableCollection<Option> __pickupLotNoLst;
        public ObservableCollection<Option> PickupLotNoLst {
            get { return __pickupLotNoLst; }
            set { Set(() => PickupLotNoLst, ref __pickupLotNoLst, value); }
        }

        private Option __selectedPickupCategory;
        public Option SelectedPickupCategory {
            get { return __selectedPickupCategory; }
            set {
                Set(() => SelectedPickupCategory, ref __selectedPickupCategory, value);
                SelectedPickupCategoryRid = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __selectedPickupCategoryRid;
        public string SelectedPickupCategoryRid {
            get { return __selectedPickupCategoryRid; }
            set {
                Set(() => SelectedPickupCategoryRid, ref __selectedPickupCategoryRid, value);
                LoadPickupItem(value.TryParse<long>(0));
            }
        }

        private string __pickupCategoryName;
        public string PickupCategoryName {
            get { return __pickupCategoryName; }
            set { Set(() => PickupCategoryName, ref __pickupCategoryName, value); }
        }

        private Option __selectedPickupItem;
        public Option SelectedPickupItem {
            get { return __selectedPickupItem; }
            set {
                Set(() => SelectedPickupItem, ref __selectedPickupItem, value);
                SelectedPickupItemRid = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __selectedPickupItemRid;
        public string SelectedPickupItemRid {
            get { return __selectedPickupItemRid; }
            set { Set(() => SelectedPickupItemRid, ref __selectedPickupItemRid, value); }
        }

        private string __pickupItemName;
        public string PickupItemName {
            get { return __pickupItemName; }
            set { Set(() => PickupItemName, ref __pickupItemName, value); }
        }

        private Option __selectedPickupLotNo;
        public Option SelectedPickupLotNo {
            get { return __selectedPickupLotNo; }
            set {
                Set(() => SelectedPickupLotNo, ref __selectedPickupLotNo, value);
                SelectedPickupLotNoRid = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __selectedPickupLotNoRid;
        public string SelectedPickupLotNoRid {
            get { return __selectedPickupLotNoRid; }
            set { Set(() => SelectedPickupLotNoRid, ref __selectedPickupLotNoRid, value); }
        }

        private string __pickupLotNoName;
        public string PickupLotNoName {
            get { return __pickupLotNoName; }
            set { Set(() => PickupLotNoName, ref __pickupLotNoName, value); }
        }

        private bool __isPickupItem;
        public bool IsPickupItem {
            get { return __isPickupItem; }
            set {
                Set(() => IsPickupItem, ref __isPickupItem, value);
                if (value && StockSalesDtlLst?.Count(item => !string.IsNullOrWhiteSpace(item.wLotNo)) > 0) {
                    if (MessageBox.Show(Lang.Msg_ChangePickupMethod, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                        var _lst = StockSalesDtlLst.Select(item => (GetStockSalesDtlLstResult)RollsMary.Share.Utils.CloneObject(item)).ToArray();
                        foreach (var item in _lst) {
                            DelStockSalesDtl(item);
                        }
                    } else {
                        IsPickupItem = false;
                    }
                }

                if (IsPickupItem) {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "0,1,7" : "0,1,6";
                    IsItemDetailVisible = Visibility.Collapsed;
                } else {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "7" : "0,6";
                }
            }
        }

        private bool __isPickupLotNo;
        public bool IsPickupLotNo {
            get { return __isPickupLotNo; }
            set {
                var _oldValue = __isPickupLotNo;

                Set(() => IsPickupLotNo, ref __isPickupLotNo, value);

                // true or false都應該要清空按批次提取的產品列表，下次再重新get一次，否則換了戶口，產品還在，導致產品錯誤提取
                this.LotNoItemLst.Clear();
                this.SelectedPickupLotNo = null;

                if (value) {
                    if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOutWarehouse)));
                        IsPickupLotNo = false;
                    } else if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
                        IsPickupLotNo = false;
                    } else {
                        LoadLotNo();
                    }
                } else {
                    PickupLotNoLst = null;
                }

                if (value && StockSalesDtlLst?.Count(item => string.IsNullOrEmpty(item.wLotNo)) > 0) {
                    if (_oldValue) {
                        var _lst = StockSalesDtlLst.Select(item => (GetStockSalesDtlLstResult)RollsMary.Share.Utils.CloneObject(item)).ToArray();
                        foreach (var item in _lst) {
                            DelStockSalesDtl(item);
                        }
                    } else {
                        if (MessageBox.Show(Lang.Msg_ChangePickupMethod, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                            var _lst = StockSalesDtlLst.Select(item => (GetStockSalesDtlLstResult)RollsMary.Share.Utils.CloneObject(item)).ToArray();
                            foreach (var item in _lst) {
                                DelStockSalesDtl(item);
                            }
                        } else {
                            IsPickupLotNo = false;
                        }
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

        private string __hideColumns = string.Empty;
        public string HideColumns {
            get { return __hideColumns; }
            set { Set(() => HideColumns, ref __hideColumns, value); }
        }
        #endregion

        #region 一般銷售
        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __itemLst;
        public ObservableCollection<Option> ItemLst {
            get { return __itemLst; }
            set { Set(() => ItemLst, ref __itemLst, value); }
        }

        private Option __selectedCategory;
        public Option SelectedCategory {
            get { return __selectedCategory; }
            set {
                Set(() => SelectedCategory, ref __selectedCategory, value);
                SelectedCategoryRid = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __selectedCategoryRid;
        public string SelectedCategoryRid {
            get { return __selectedCategoryRid; }
            set {
                Set(() => SelectedCategoryRid, ref __selectedCategoryRid, value);
                if (!string.IsNullOrWhiteSpace(value) && SelectedItem != null)
                    SelectedItem = null;

                LoadItem(value.TryParse<long>());
            }
        }

        private string __itemCategoryName;
        public string ItemCategoryName {
            get { return __itemCategoryName; }
            set { Set(() => ItemCategoryName, ref __itemCategoryName, value); }
        }

        private Option __selectedItem;
        public Option SelectedItem {
            get { return __selectedItem; }
            set {
                Set(() => SelectedItem, ref __selectedItem, value);
                SelectedItemRid = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __selectedItemRid;
        public string SelectedItemRid {
            get { return __selectedItemRid; }
            set { Set(() => SelectedItemRid, ref __selectedItemRid, value); }
        }

        private string __itemName;
        public string ItemName {
            get { return __itemName; }
            set { Set(() => ItemName, ref __itemName, value); }
        }

        private string __inputBarcode;
        public string InputBarcode {
            get { return __inputBarcode; }
            set { Set(() => InputBarcode, ref __inputBarcode, value); }
        }

        private string __inputSerialNo;
        public string InputSerialNo {
            get { return __inputSerialNo; }
            set { Set(() => InputSerialNo, ref __inputSerialNo, value); }
        }
        #endregion
        #endregion

        #region ICOMMAND
        private ICommand __searchBarcodeCommand;
        public ICommand SearchBarcodeCommand {
            get { return __searchBarcodeCommand ?? (__searchBarcodeCommand = new RelayCommand(SearchBarcode)); }
        }

        private ICommand __searchSerialNoCommand;
        public ICommand SearchSerialNoCommand {
            get { return __searchSerialNoCommand ?? (__searchSerialNoCommand = new RelayCommand(SearchSerialNo)); }
        }

        private ICommand __pickupLotNoCommand;
        public ICommand PickupLotNoCommand {
            get { return __pickupLotNoCommand ?? (__pickupLotNoCommand = new RelayCommand(PickupLotNo)); }
        }

        private ICommand __pickupSelectedCommand;
        public ICommand PickupSelectedCommand {
            get { return __pickupSelectedCommand ?? (__pickupSelectedCommand = new RelayCommand(PickupSelected)); }
        }

        private ICommand __newDtlCommand;
        public ICommand NewDtlCommand {
            get { return __newDtlCommand ?? (__newDtlCommand = new RelayCommand(NewStockSales)); }
        }

        private ICommand __selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get { return __selectionChangedCommand ?? (__selectionChangedCommand = new RelayCommand<GetStockSalesDtlLstResult>(LoadItemPurchaseDtl)); }
        }

        private ICommand __selectedLotNoItemCommand;
        public ICommand SelectedLotNoItemCommand {
            get {
                return __selectedLotNoItemCommand ?? (__selectedLotNoItemCommand = new RelayCommand<bool>(value => {
                    this.IsSelectedAllItem = this.LotNoItemLst.All(item => item.wIsSelected);
                }));
            }
        }

        private ICommand __selectedAllLotNoItemCommand;
        public ICommand SelectedAllLotNoItemCommand {
            get {
                return __selectedAllLotNoItemCommand ?? (__selectedAllLotNoItemCommand = new RelayCommand<bool>(value => {
                    this.LotNoItemLst.Foreach(item => item.wIsSelected = value);
                }));
            }
        }

        private ICommand __addSalesItemCommand;
        public ICommand AddSalesItemCommand {
            get { return __addSalesItemCommand ?? (__addSalesItemCommand = new RelayCommand(AddSalesItem)); }
        }

        private ICommand __delStockSalesDtlCommand;
        public ICommand DelStockSalesDtlCommand {
            get {
                return __delStockSalesDtlCommand ?? (__delStockSalesDtlCommand = new RelayCommand<GetStockSalesDtlLstResult>(result => {
                    if (result != null) {
                        if (SelectedSalesType != "PICKUP") { // 一般銷售
                            this.DelStockSalesDtl(result);
                        } else { // 提貨，// 刪除同一批次的所有貨品
                            var _lst = StockSalesDtlLst.Where(item => item.wLotNo == result.wLotNo).ToArray();

                            _lst.Foreach(item => this.DelStockSalesDtl(item));
                        }
                    }
                }));
            }
        }
        #endregion

        #region CONSTRUCTOR
        public StockSalesDtlViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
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

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (ParamIn.bRowID > 0) {
                    bool hasError = await this.LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }

                    StockSalesDtlResult = StockSalesDtlLst.FirstOrDefault();

                    // 工作日誌
                    TaskSheetLstRt.pRelatedRid = StockSalesResult.RowID;
                    TaskSheetLstRt.pRelatedType = "eStockSales";
                }
            } else {
                StockSalesResult = new GetStockSalesResult {
                    wOutWarehouseRid = 0,
                    wPaymentMethod = "GC",
                    wGiftReasonCd = string.Empty,
                    wRefNo = string.Empty,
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
                IsSalesTypeEnable = true;
                IsServiceCounterEnable = true;
                IsRecipientAgentEnable = true;
                IsWarehouseEnable = true;
                IsDebitDateEnable = true;
                IsSalesDateTimeEnable = true;
                IsCancelReasonVisible = Visibility.Collapsed;

                SelectedServiceCounter = ServiceCounterLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRid.ToString());
                SelectedDepartment = DepartmentLst?.FirstOrDefault(item => item.Key == LoginInfo.wDept);
                SelectedStaff = StaffLst?.FirstOrDefault(item => item.RowID == LoginInfo.wUserRid);
                SelectedOutWarehouse = string.Empty;
                SelectedSalesStatus = StockSalesResult.wSalesStatus;
                SelectedSalesType = "NORMAL";
                SelectedGiftReasonCd = string.Empty;
                SelectedCancelReasonCd = string.Empty;
                SelectedPaymentMethod = StockSalesResult.wPaymentMethod;

                var _defaultHouse = AllWarehouseLst?.FirstOrDefault(item => item.wDepartmentCode == LoginInfo.wDept && item.wCounterRid == LoginInfo.wServiceCounterRid && item.wIsDefault == 'Y');
                SelectedOutWarehouse = _defaultHouse?.RowID.ToString();
                Selectedhouse = OutWarehouseLst?.FirstOrDefault(item => item.Key == SelectedOutWarehouse);
            }

            // If Not Current Department Login (Read Only)
            if (ParamIn.bActionType == ActionType.UPDATE && (AllWarehouseLst?.FirstOrDefault(item => item.RowID == SelectedOutWarehouse.TryParse<long>())?.wDepartmentCode != LoginInfo.wDept)) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);

                IsLoginDeptEnable = false;
                StockSalesDtlLst?.Foreach(item => item.wIsEnableDel = false);
            }

            SelectedPickupCategory = PickupCategoryLst?.FirstOrDefault(item => item.Key == SelectedPickupCategoryRid);
            SelectedPickupItem = PickupItemLst?.FirstOrDefault(item => item.Key == SelectedPickupItemRid);
            Selectedhouse = OutWarehouseLst?.FirstOrDefault(item => item.Key == StockSalesResult.wOutWarehouseRid.ToString());

            //批次號碼和刪除btn的顯示邏輯
            if (SelectedSalesType == "PICKUP" && StockSalesDtlLst?.Count > 0) {
                if (!string.IsNullOrWhiteSpace(StockSalesDtlLst[0].wLotNo)) {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "7" : "0,6";
                } else {
                    HideColumns = SelectedSalesStatus == "OPEN" ? "0,1,7" : "0,1,6";
                }
            }

            Set_CommandEnable(CommandLst.DelCommand, CanDelete && string.Equals(StockSalesResult.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase) && StockSalesResult.wSalesStatus != "COMPLETE");

            KeepOldValues();

            this.__isLoaded = true;
            this.IsInitState = false;
            this.IsBusy = false;
            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;
        }

        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;

            if (!ValidateStockSalesDtl()) return false;

            // 完成
            if (SelectedSalesStatus == "COMPLETE" && StockSalesResult.wSalesStatus == "OPEN") {
                var _lst = new ObservableCollection<GetStockSalesDtlLstResult>();

                bool? isDeassign = false;
                __repository.CheckIsStockEnough(StockSalesResult.RowID, "SALES", ref isDeassign);

                if (isDeassign ?? false) {//需要重新分配
                    _lst.AddRange(StockSalesDtlLst.Select(item => (GetStockSalesDtlLstResult)Utils.CloneObject(item)));

                    StockSalesItemLstTmp.Foreach(item => { item.wStatus = 'T'; item.RecordState = "D"; });

                    if (SelectedSalesType == "NORMAL") {
                        _lst.Foreach(item => {
                            DelStockSalesDtl(item);
                            SelectedItemRid = item.wItemRid.ToString();
                            wQty = item.wQty;
                            NewStockSales();
                        });
                    }

                    if (SelectedSalesType == "PICKUP") {
                        _lst.Foreach(item => {
                            DelStockSalesDtl(item);
                            SelectedPickupItemRid = item.wItemRid.ToString();
                            PickupSelected();
                            StockSalesDtlLst.Where(result => result.wItemRid == item.wItemRid).Foreach(result => result.wConfirmQty = item.wConfirmQty);
                        });
                    }
                }

                StockSalesResult.wPickupDt = DateTime.Now.Date;// 要加入「取貨日期」 -> 確認銷售的日期
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            try {
                bool hasError = await this.SaveResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;

                        await this.LoadData(StockSalesResult.RowID);

                        if (StockSalesDtlLst?.Count > 0) {
                            __isReloadGrid = true;
                            StockSalesDtlResult = StockSalesDtlLst.FirstOrDefault();
                        }

                        SelectedSalesStatus = "OPEN";

                        // 工作日誌
                        TaskSheetLstRt.pRelatedRid = StockSalesResult.RowID;
                        TaskSheetLstRt.pRelatedType = "eStockSales";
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
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Detail", ParamIn.bActionType.ToString(), e.Message));
            } finally {
                IsBusy = false;
                __isClickComplete = false;
            }
            base.Run_SaveCommand();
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

        public override void Run_DelCommand() {
            try {
                StockSalesResult.wUpdBy = (long)base.UpdateUserRid;
                StockSalesResult.RecordState = Utils.ParseActionType(ActionType.DELETE).ToString();

                var _rt = new SetStockSalesRt {
                    pLst = new[] { StockSalesResult },
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pCompNo = LoginInfo.wCompNo,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.SetStockSales(_rt);
                if (_rp.msg != "OK") {
                    if (_rp.ErrCode == 50001) {
                        ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), e.Message));
            }
        }

        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "COMPLETE":
                    if (StockSalesDtlLst?.Count <= 0) {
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
                    IsCancelReasonVisible = Visibility.Visible;
                    IsCancelDateVisible = Visibility.Visible;
                    IsCancelDebitDateVisible = Visibility.Visible;
                    IsCancelReasonEnable = true;
                    IsCancelDateEnable = true;
                    IsCancelDebitDateEnable = true;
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
                    IsCancelReasonVisible = Visibility.Visible;
                    IsCancelDateVisible = Visibility.Visible;
                    IsCancelReasonEnable = true;
                    IsCancelDateEnable = true;
                    StockSalesResult.wCancelDt = DateTime.Now;
                    break;
            }
        }

        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    this.IsBusy = true;

                    bool hasError = await DeleteStockSales(pParam.bData as GetStockSalesDtlLstResult);
                    if (hasError) {
                        await this.LoadData(pParam.bRowID);
                    }

                    this.IsBusy = false;
                    break;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    this.TaskSheetLstRt.pRelateAgentCodeIn = UcAgentVM.wAgentCodeIn.IsNull(string.Empty);
                    this.StockSalesItemLstByAgent = null;
                    this.IsPickupLotNo = this.IsPickupLotNo; // reset一次原來的值
                    break;
                default:
                    break;
            }
        }

        private void StockSalesDtlLstDataCollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
            if (e.OldItems != null)
                foreach (var oldItem in e.OldItems)
                    ((GetStockSalesDtlLstResult)oldItem).PropertyChanged -= StockSalesDtl_PropertyChanged;

            if (e.NewItems != null)
                foreach (var newItem in e.NewItems)
                    ((GetStockSalesDtlLstResult)newItem).PropertyChanged += StockSalesDtl_PropertyChanged;

        }

        private void StockSalesDtl_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wConfirmQty":
                    if (!__isUpdateGrid && !IsInitState) {
                        var _result = sender as GetStockSalesDtlLstResult;
                        //int _dtlQty = StockSalesItemLstTmpData.Where(q => q.wItemRid == _rec.wItemRid).Sum(s => s.wQty);
                        if (_result.wConfirmQty != _result.wQty && _result.wConfirmQty <= _result.wOrgQty) {
                            __isUpdateGrid = true;
                            int _tmpQty = _result.wConfirmQty;

                            // Remove Temp Grid Data
                            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
                            StockSalesItemLstTmp.Remove(item => item.wStockSalesDtlRid == _result.RowID);

                            TempRid++;
                            if (_result.wConfirmQty > 0) {
                                foreach (var item in StockSalesItemLstByAgent.Where(x => (x.wItemRid == _result.wItemRid) && ((IsPickupLotNo && !string.IsNullOrWhiteSpace(_result.wLotNo) && x.wLotNo == _result.wLotNo) || (!IsPickupLotNo || string.IsNullOrWhiteSpace(SelectedPickupLotNoRid))))) {
                                    if (_tmpQty >= item.wQty) {
                                        var _itemRec = new GetStockSalesItemLstResult() {
                                            RecordState = "I",
                                            RowID = TempRid,
                                            wItemRid = _result.wItemRid,
                                            wStockSalesDtlRid = _result.RowID,
                                            wPurchaseRid = item.wPurchaseRid,
                                            wLotNo = item.wLotNo.Substring(7),
                                            wBatchNo = item.wBatchNo,
                                            wQty = item.wQty ?? 0,
                                            wOrgQty = item.wQty ?? 0,
                                            wUnitCostHKD = item.wCost ?? 0,
                                            wStatus = 'A'

                                        };

                                        //获取单价
                                        decimal _unitCost = 0;
                                        var _PurchaseDtlLstByItemRp = this.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                                            pWarehouseRid = 0,
                                            pPurchaseRid = item.wPurchaseRid,
                                            pItemRid = _result.wItemRid,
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
                                        var _itemRec = new GetStockSalesItemLstResult() {
                                            RecordState = "I",
                                            RowID = TempRid,
                                            wItemRid = _result.wItemRid,
                                            wStockSalesDtlRid = _result.RowID,
                                            wPurchaseRid = item.wPurchaseRid,
                                            wLotNo = item.wLotNo.Substring(7),
                                            wBatchNo = item.wBatchNo,
                                            wQty = _tmpQty,
                                            wOrgQty = item.wQty ?? 0,
                                            wUnitCostHKD = item.wCost ?? 0,
                                            wStatus = 'A'
                                        };
                                        //获取单价
                                        decimal _unitCost = 0;
                                        var _PurchaseDtlLstByItemRp = this.GetPurchaseDtlLstByItem(new GetPurchaseDtlLstByItemRt() {
                                            pWarehouseRid = 0,
                                            pPurchaseRid = item.wPurchaseRid,
                                            pItemRid = _result.wItemRid,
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
                                    _tmpQty -= item.wQty ?? 0;

                                    if (_tmpQty <= 0)
                                        break;
                                }
                            }

                            if (_result.RecordState == "N") {
                                StockSalesDtlLst.Where(item => item.wItemRid == _result.wItemRid).Foreach(item => item.RecordState = "U");
                            }
                            StockSalesDtlLst.Where(item => item.wItemRid == _result.wItemRid).Foreach(item => {
                                item.wQty = item.wConfirmQty;
                                item.wUnSettledQty = item.wOrgQty - item.wQty;
                                item.wTotalPriceHKD = item.wQty * item.wUnitPriceHKD;
                            });

                            // Update Detail 
                            decimal _ttlCost = 0;
                            if (IsPickupLotNo && !string.IsNullOrWhiteSpace(_result.wLotNo)) {
                                _ttlCost = StockSalesItemLstTmp.Where(x => x.wItemRid == _result.wItemRid && x.wLotNo == _result.wLotNoDisplay).Sum(s => s.wQty * s.wUnitCostHKD);
                                StockSalesDtlLst.Where(s => s.wItemRid == _result.wItemRid && s.wLotNo == _result.wLotNo).Foreach(fe => fe.wTotalCostHKD = _ttlCost);
                            } else {
                                _ttlCost = StockSalesItemLstTmp.Where(x => x.wItemRid == _result.wItemRid).Sum(s => s.wQty * s.wUnitCostHKD);
                                StockSalesDtlLst.Where(s => s.wItemRid == _result.wItemRid).Foreach(fe => fe.wTotalCostHKD = _ttlCost);
                            }

                            // update Header
                            //Total Sales Amount
                            StockSalesResult.wSalesTotalPrice = StockSalesDtlLst.Sum(s => s.wTotalPriceHKD);
                            StockSalesResult.wExpenseAmount = StockSalesResult.wSalesTotalPrice;

                            __isUpdateGrid = false;
                            StockSalesDtlResult = StockSalesDtlLst.FirstOrDefault();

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
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _cancelReasonLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _salesTypeLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _categoryLst = null;
                ObservableCollection<GetItemLstResult> _itemList = null;
                ObservableCollection<GetWarehouseLstResult> _warehouseLstResult = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _currencyLst = Share.Helper.Utils.GetLookupList("CURRENCY", false, "", false),
                        () => _cancelReasonLst = Share.Helper.Utils.GetLookupList("CANCEL_REASON", false, "", false),
                        () => _giftReasonLst = Share.Helper.Utils.GetLookupList(CRMConstant.GiftReason),
                        () => _salesTypeLst = Share.Helper.Utils.GetLookupList(CRMConstant.StockSalesType, false, "", false),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _paymentMethodLst = this.LoadPaymentMethod(),
                        () => _categoryLst = this.LoadCategory(),
                        () => _itemList = this.LoadItemLst(),
                        () => _warehouseLstResult = this.LoadWarehouse(),
                        () => _serviceCounterLst = this.LoadServiceCounter());
                });

                CurrencyLst = _currencyLst;
                CancelReasonLst = _cancelReasonLst;
                GiftReasonLst = _giftReasonLst;
                SalesTypeLst = _salesTypeLst;
                DepartmentLst = _departmentLst;
                ServiceCounterLst = _serviceCounterLst;
                PaymentMethodLst = _paymentMethodLst;
                AllItemLst = _itemList;
                AllWarehouseLst = _warehouseLstResult;
                PickupCategoryLst = _categoryLst;
                CategoryLst = _categoryLst;

                var _outWarehouseLst = new ObservableCollection<Option>();
                // R#53017，開放同部門下的 其他櫃台的倉庫，讓用戶可以為其他服務櫃台旳同事填入資料
                // _outWarehouseLst.AddRange(WarehouseLstResult.Where(item => item.wStatus == 'A' && item.wDepartmentCode == LoginInfo.wDept && item.wCounterRid == LoginInfo.wServiceCounterRid)
                _outWarehouseLst.AddRange(AllWarehouseLst?.Where(item => item.wDepartmentCode == LoginInfo.wDept).Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

                OutWarehouseLst = _outWarehouseLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSTOCKSALESDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            return new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);
        }

        private ObservableCollection<Option> LoadPaymentMethod() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "PAYMENT_TYPE_INVENTORY").Select(item => new Option { Title = item.wTitle, Key = item.wCode }));

            return _lst;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mServiceCounter?.Select(result => new Option { Title = result.wCode.Trim() + " - " + result.wName.Trim(), Key = result.RowID.ToString() }));

            return _lst;

        }

        private ObservableCollection<Option> LoadCategory() {
            var _rp = __repository.GetItemCategoryLst(new GetItemCategoryLstRt() {
                pName = "",
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            });

            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _lst;
        }

        private ObservableCollection<GetWarehouseLstResult> LoadWarehouse() {
            var _rp = __repository.GetWarehouseLst(new GetWarehouseLstRt() {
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
            });

            var _lst = new ObservableCollection<GetWarehouseLstResult>();
            _lst.AddRange(_rp?.wLst);

            return _lst;
        }

        private ObservableCollection<GetItemLstResult> LoadItemLst() {
            var _rp = __repository.GetItemLst(new GetItemLstRt() {
                pName = "",
                pIsSerialItem = ' ',
                pStatus = ' ',
                pBarcode = "",
                pCategoryRid = SelectedCategoryRid.TryParse<long>(0),
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            });

            var _lst = new ObservableCollection<GetItemLstResult>();
            _lst.AddRange(_rp?.wLst);

            return _lst;
        }

        private void LoadItem(long pCategoryRid) {
            var _lst = AllItemLst?.Where(item => item.wCategoryRid == pCategoryRid && item.wStatus == 'A');

            var _itemLst = new ObservableCollection<Option>();
            _itemLst.AddRange(_lst?.Select(item => new Option { Title = LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName, Key = item.RowID.ToString() }));

            ItemLst = _itemLst;
        }

        private void LoadPickupItem(long pCategoryRid) {
            var _itemLst = new ObservableCollection<Option> { new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 } };

            if (!IsInitState && string.IsNullOrWhiteSpace(UcAgentVM_Recipient.wAgentCodeIn)) {
                PickupItemLst = _itemLst;
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtPickupAccount)));
            } else {
                var _lst = AllItemLst?.Where(item => item.wCategoryRid == pCategoryRid && item.wStatus == 'A');
                _itemLst.AddRange(_lst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));

                PickupItemLst = _itemLst;
            }
        }
        #endregion

        #region LoadData
        private async Task<bool> LoadData(long pRowID) {
            bool hasError = false;

            try {
                GetStockSalesRp _stockSalesRp = null;
                GetStockSalesDtlLstRp _stockSalesDtlLstRp = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _stockSalesRp = this.LoadStockSalesData(pRowID),
                        () => _stockSalesDtlLstRp = this.LoadDtlLstData(pRowID));
                });

                hasError = this.LoadStockSalesDataCallback(_stockSalesRp);

                if (!hasError) {
                    var _itemLstRp = await Task.Run(() => this.GetStockSalesItemLstByAgent(SelectedOutWarehouse));

                    hasError = this.LoadDtlLstDataCallback(_stockSalesDtlLstRp, _itemLstRp);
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

        private GetStockSalesDtlLstRp LoadDtlLstData(long pRowID) {
            var _rt = new GetStockSalesDtlLstRt() {
                pStockSalesRid = pRowID,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetStockSalesDtlLst(_rt);

        }

        private GetStockSalesItemLstByAgentRp GetStockSalesItemLstByAgent(string pSelectedOutWarehouse) {
            var _rt = new GetStockSalesItemLstByAgentRt() {
                pWarehouseRid = pSelectedOutWarehouse.TryParse<long>(0),
                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetStockSalesItemLstByAgent(_rt);
        }

        private bool LoadStockSalesDataCallback(GetStockSalesRp rp) {
            bool hasError = true;

            if (rp?.msg == "OK") {
                if (rp.wLst?.Length > 0) {
                    StockSalesResult = rp.wLst.FirstOrDefault();
                    SelectedOutWarehouse = StockSalesResult.wOutWarehouseRid.ToString();

                    if (!string.IsNullOrEmpty(SelectedOutWarehouse))
                        Selectedhouse = OutWarehouseLst?.FirstOrDefault(item => item.Key == SelectedOutWarehouse);

                    if (SysInfo.mServiceCounter?.Count > 0 && SysInfo.mServiceCounter.Any(x => x.RowID == StockSalesResult.wDebitCounterRid) && StockSalesResult.wDebitCounterRid > 0) {
                        var _sc = SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == StockSalesResult.wDebitCounterRid);
                        SelectedServiceCounter = new Option { Title = _sc.wCode + " - " + _sc.wName, Key = _sc.RowID.ToString() };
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
                    SelectedDepartment = DepartmentLst.FirstOrDefault(x => x.Key == StockSalesResult.wSalesDeptCd);
                    SelectedStaff = StaffLst.FirstOrDefault(x => x.RowID == StockSalesResult.wSalesmanRid);
                    IsWarehouseEnable = SelectedSalesStatus.IsNull("OPEN") == "OPEN";
                    IsSalesTypeEnable = false;
                    IsSalesDateTimeEnable = false;
                    IsDebitDateEnable = false;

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
                        IsSalesTypeEnable = true;
                        IsSalesDateTimeEnable = true;
                        IsDebitDateEnable = true;
                        IsRecipientAgentVisible = SelectedSalesType == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;

                        // HideColumns = SelectedSalesType == "PICKUP" ? "0,1,7" : "1,5,6";

                        HideColumns = SelectedSalesType == "PICKUP" ? "7" : "1,5,6";

                    } else if (SelectedSalesStatus == "COMPLETE") {
                        var uriSourceRF = new Uri(@"/RollsMary.Share;Component/Resources/images/refund.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceRF);
                        LabelExt1 = Lang.Action_Refund;
                        Ext1ActionType = "REFUND";
                        Set_CommandVisibilty(CommandLst.Ext1Command);
                        Set_CommandEnable(CommandLst.Ext1Command, true);
                        IsCancelReasonEnable = false;
                        IsEnable_SetA = false;
                        IsEnable_SetB = false;
                        IsNormalSalesVisible = Visibility.Collapsed;
                        IsPickupVisible = Visibility.Collapsed;
                        IsCancelDateVisible = Visibility.Collapsed;
                        IsCancelDebitDateVisible = Visibility.Collapsed;
                        IsRecipientAgentVisible = SelectedSalesType == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;

                        HideColumns = SelectedSalesType == "PICKUP" ? "0,1,6" : "0,1,5,6";

                    } else if (SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") {
                        IsNormalSalesVisible = Visibility.Collapsed;
                        IsPickupVisible = Visibility.Collapsed;
                        IsRecipientAgentVisible = SelectedSalesType == "PICKUP" ? Visibility.Visible : Visibility.Collapsed;
                        IsCancelReasonVisible = Visibility.Visible;
                        IsCancelDateEnable = false;
                        IsCancelDebitDateEnable = false;
                        IsCancelReasonEnable = true;
                        IsEnable_SetA = false;
                        IsEnable_SetB = false;
                        if (SelectedSalesStatus == "VOID") {
                            IsCancelDateVisible = Visibility.Visible;
                        } else if (SelectedSalesStatus == "REFUND") {
                            IsCancelDateVisible = Visibility.Visible;
                            IsCancelDebitDateVisible = Visibility.Visible;
                        }

                        HideColumns = SelectedSalesType == "PICKUP" ? "0,1,6" : "0,1,5,6";
                    }

                    hasError = false;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
            }

            return hasError;
        }

        private bool LoadDtlLstDataCallback(GetStockSalesDtlLstRp _stockSalesDtlLstRp, GetStockSalesItemLstByAgentRp _itemLstRp) {
            bool hasError = true;

            if (SelectedSalesType == "PICKUP") {
                StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>();
                if (_itemLstRp?.wLst?.Length > 0)
                    StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_itemLstRp.wLst);
            }

            if (_stockSalesDtlLstRp?.msg == "OK") {
                if (_stockSalesDtlLstRp.wLst?.Length > 0) {
                    _stockSalesDtlLstRp.wLst.Foreach(result => {
                        result.wItemName = AllItemLst.Where(x => x.RowID == result.wItemRid).Select(x => LoginInfo.wUsrSysLang == "zh-TW" ? x.wCName : x.wEName).FirstOrDefault() ?? string.Empty;
                        result.wLotNoDisplay = string.IsNullOrWhiteSpace(result.wLotNo) ? string.Empty : result.wLotNo.Substring(result.wLotNo.IndexOf('-') + 1, result.wLotNo.Length - result.wLotNo.IndexOf('-') - 1);
                    });

                    if (SelectedSalesStatus == "OPEN") {
                        _stockSalesDtlLstRp.wLst.Foreach(item => item.wIsEnableDel = true);
                        if (_stockSalesDtlLstRp.wLst.Count() == 0) {
                            IsWarehouseEnable = true;
                        }
                    }

                    StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();

                    foreach (var item in _stockSalesDtlLstRp.wLst) {
                        var _result = new GetStockSalesDtlLstResult() {
                            RecordState = item.RecordState,
                            RowID = item.RowID,
                            wStockSalesRid = item.wStockSalesRid,
                            wItemName = item.wItemName,
                            wItemRid = item.wItemRid,
                            wTotalCostHKD = item.wTotalCostHKD,
                            wTotalPriceHKD = item.wTotalPriceHKD,
                            wUnitPriceHKD = item.wUnitPriceHKD,
                            wQty = item.wQty,
                            wStatus = item.wStatus,
                            wCrtDt = item.wCrtDt,
                            wCrtBy = item.wCrtBy,
                            wUpdDt = item.wUpdDt,
                            wUpdBy = item.wUpdBy,
                            wIsEnableDel = true,
                            wLotNo = item.wLotNo,
                            wLotNoDisplay = item.wLotNoDisplay
                        };

                        //  Total Qty that Ordered and UnSettled
                        if (SelectedSalesType == "PICKUP" && StockSalesItemLstByAgent != null) {
                            if (string.IsNullOrWhiteSpace(item.wLotNo)) {
                                _result.wOrgQty = StockSalesItemLstByAgent.Where(x => x.wItemRid == _result.wItemRid).Sum(x => x.wQty) ?? 0;
                            } else {
                                _result.wOrgQty = StockSalesItemLstByAgent.Where(x => x.wItemRid == _result.wItemRid && x.wLotNo == _result.wLotNo).Sum(x => x.wQty) ?? 0;
                            }

                            if (SelectedSalesStatus == "OPEN") {
                                _result.wUnSettledQty = _result.wOrgQty - _result.wQty;

                                if (IsInitState)
                                    _result.wConfirmQty = _result.wQty;
                                else {
                                    if ((_result.wUnSettledQty) >= 0 || _result.wOrgQty == 0) {
                                        _result.wConfirmQty = System.Math.Abs(_result.wQty);
                                    }
                                }
                            } else {
                                _result.wUnSettledQty = _result.wOrgQty;
                            }
                        }

                        StockSalesDtlLst.Add(_result);

                        if (!__isLoaded)//第一次加载 都要重设原始数据，用于check click Esc button 詢問是否跳出,
                            __oldStockSalesDtlLst.Add(_result);
                    }
                } else {
                    StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
                }

                hasError = false;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _stockSalesDtlLstRp.msg);
            }

            return hasError;
        }

        private void LoadItemDtlLst(long pRowID) {
            try {
                var _rt = new GetStockSalesItemLstRt() {
                    pStockSalesDtlRid = pRowID,
                    pLang = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetStockSalesItemLst(_rt);
                if (_rp?.msg == "OK") {
                    StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
                    StockSalesItemLst.AddRange(_rp.wLst);

                    foreach (var item in StockSalesItemLstTmp.Where(item => item.wStockSalesDtlRid == pRowID).ToArray()) {
                        StockSalesItemLstTmp.Remove(item);
                    }

                    // 添加到臨時緩存，下次不需要再Get一下
                    foreach (var item in StockSalesItemLst) {
                        StockSalesItemLstTmp.Add(item);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private void LoadItemDtlLst(long pRowID, long pTempRid) {
            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
            if (pTempRid > 0) {
                StockSalesItemLst.AddRange(StockSalesItemLstTmp.Where(item => item.wStockSalesDtlRid == pTempRid));
            } else if (pRowID > 0) {
                StockSalesItemLst.AddRange(StockSalesItemLstTmp.Where(item => item.wStockSalesDtlRid == pRowID));
            }
        }

        private async void SearchBarcode() {
            try {
                this.IsBusy = true;

                var _lst = await Task.Run(() => this.GetItemByKeyLst(InputBarcode, string.Empty));
                if (_lst?.Length > 0) {
                    SelectedCategoryRid = _lst[0].wCategoryRid.ToString();
                    SelectedItemRid = _lst[0].RowID.ToString();
                } else {
                    if (!string.IsNullOrWhiteSpace(InputBarcode))
                        ShowMessage(DialogType.Information, Lang.wBarcode + " - " + Lang.global_msgInfoNotFound);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async void SearchSerialNo() {
            try {
                this.IsBusy = true;

                var _lst = await Task.Run(() => this.GetItemByKeyLst(string.Empty, InputSerialNo));
                if (_lst?.Length > 0) {
                    SelectedCategoryRid = _lst[0].wCategoryRid.ToString();
                    SelectedItemRid = _lst[0].RowID.ToString();
                } else {
                    if (!string.IsNullOrWhiteSpace(InputSerialNo))
                        ShowMessage(DialogType.Information, Lang.wSerialNo + " - " + Lang.global_msgInfoNotFound);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private GetItemByKeyResult[] GetItemByKeyLst(string pBarcode, string pSerialNo) {
            var _rt = new GetItemByKeyRt() {
                pBarcode = pBarcode,
                pSerialNum = pSerialNo,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pBarcode) && string.IsNullOrWhiteSpace(pSerialNo) ? null : __repository.GetItemByKey(_rt)?.wLst;
        }

        // 產品採購信息
        private void LoadItemPurchaseDtl(GetStockSalesDtlLstResult result) {
            var _lotNo = result?.wLotNo;

            if (!string.IsNullOrWhiteSpace(_lotNo)) {
                var _rt = new GetPurchaseByLotNoRt() {
                    pLotNo = _lotNo,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetPurchaseByLotNo(_rt);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    PurchaseByLotResult = _rp.wLst[0];
                    IsItemDetailVisible = Visibility.Visible;
                } else {
                    PurchaseByLotResult = new GetPurchaseByLotNoResult();
                    IsItemDetailVisible = Visibility.Collapsed;
                }
            } else {
                PurchaseByLotResult = new GetPurchaseByLotNoResult();
                IsItemDetailVisible = Visibility.Collapsed;
            }
        }

        private void LoadLotNo() {
            if (!(StockSalesItemLstByAgent?.Count > 0)) {
                var _rp = this.GetStockSalesItemLstByAgent(SelectedOutWarehouse);
                if (_rp?.wLst?.Length > 0) {
                    StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_rp.wLst);
                }
            }

            var _lotNoLst = new ObservableCollection<Option> { new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 } };
            if (StockSalesItemLstByAgent?.Count > 0) {
                _lotNoLst.AddRange(StockSalesItemLstByAgent.GroupBy(item => item.wLotNo).OrderBy(item => item.Key).Select(item => new Option { Title = item.Key, Key = item.Key }));
            }

            PickupLotNoLst = _lotNoLst;
        }
        #endregion

        #region Save Result
        private async Task<bool> SaveResult(long pUpdBy) {
            var hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    if (!this.IsBusy) {
                        this.IsBusy = true;

                        StockSalesResult.wDebitCounterRid = SelectedServiceCounterRid.TryParse<long>();
                        StockSalesResult.wDebitCompNo = SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == StockSalesResult.wDebitCounterRid).wRollexCompNo;
                        StockSalesResult.wOutWarehouseRid = SelectedOutWarehouse.TryParse<long>();
                        StockSalesResult.wPaymentMethod = SelectedPaymentMethod;
                        StockSalesResult.wGiftReasonCd = SelectedGiftReasonCd;
                        StockSalesResult.wDebitAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        StockSalesResult.wRecipientAgentCodeIn = SelectedSalesType == "PICKUP" ? UcAgentVM_Recipient.wAgentCodeIn : string.Empty;
                        StockSalesResult.wSalesStatus = SelectedSalesStatus;
                        StockSalesResult.wSalesDeptCd = SelectedDepartment.Key;
                        StockSalesResult.wSalesmanRid = SelectedStaff.RowID;
                        StockSalesResult.wSalesType = SelectedSalesType;
                        StockSalesResult.wCancelReasonCd = SelectedCancelReasonCd;
                        StockSalesResult.wCrtBy = ParamIn.bActionType == ActionType.INSERT ? pUpdBy : StockSalesResult.wCrtBy;
                        StockSalesResult.wUpdBy = pUpdBy;
                        StockSalesResult.wUpdDt = DateTime.Now;
                        StockSalesResult.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();

                        var _rt = new ActionInventoryStockSalesRt {
                            pLst = new[] { StockSalesResult },
                            bMainCompNo = LoginInfo.wCompMainNo,
                            pCompNo = LoginInfo.wCompNo,
                            bIp = LoginInfo.wCurrentIp
                        };

                        // Sales Details List
                        var _lst = new ObservableCollection<GetStockSalesDtlLstResult>();
                        _lst.AddRange(StockSalesDtlLst.Foreach(item => {
                            item.wCrtBy = pUpdBy;
                            item.wUpdBy = pUpdBy;

                            if (item.wQty == 0 && item.TempRowID == 0)
                                item.RecordState = "D";
                        }));
                        _lst.AddRange(StockSalesDtlDelLst.Foreach(item => {
                            item.wCrtBy = pUpdBy;
                            item.wUpdBy = pUpdBy;
                        }));
                        _rt.pDtlLst = _lst.ToArray();

                        // Item List
                        var _itemLst = new ObservableCollection<GetStockSalesItemLstResult>();
                        _itemLst.AddRange(StockSalesItemLstTmp.Foreach(item => {
                            item.RecordState = item.RecordState == "N" ? "U" : item.RecordState;
                            item.wCrtBy = pUpdBy;
                            item.wUpdBy = pUpdBy;
                        }));
                        //添加 不是新增 ,但被删除的item
                        foreach (var itemTmp in __oldStockSalesItemLst) {
                            if (itemTmp.RowID > 9999 && _rt.pDtlLst.Any(result => result.RowID == itemTmp.wStockSalesDtlRid && (result.RecordState == "D" || result.RecordState == "U"))) {
                                itemTmp.RecordState = "D";
                                itemTmp.wCrtBy = pUpdBy;
                                itemTmp.wUpdBy = pUpdBy;
                                _itemLst.Add(itemTmp);
                            }
                        }
                        _rt.pItemLst = _itemLst.ToArray();

                        //判斷如果是特殊操作：客户新增dtl数据后，没有按save 直接按完成，这样的操作要先存儲 dtl數據，否則付款方式为 公司送客 就会没有在送礼/特批那里产生一条数据 
                        if (__isClickComplete && SelectedPaymentMethod == "GC" && _rt.pDtlLst.Count() > 0) {
                            if (_rt.pDtlLst.Count() > 0 && (_rt.pDtlLst.Any(result => result.wStockSalesRid == 0) || (StockSalesResult.wTotalCost != __oldStockSalesResult.wTotalCost))) {
                                try {
                                    var _dtlLst = _rt.pDtlLst.Select(item => {
                                        var _result = new GetStockSalesDtlResult();
                                        RollsMary.Share.Utils.CopyClassProperties(item, ref _result);
                                        return _result;
                                    }).ToArray();
                                    // 關聯到訂單
                                    _dtlLst.Foreach(item => item.wStockSalesRid = StockSalesResult.RowID);

                                    var _setRt = new SetStockSalesDtlRt {
                                        pLst = _dtlLst,
                                        bMainCompNo = LoginInfo.wCompMainNo,
                                        pCompNo = LoginInfo.wCompNo,
                                        bIp = LoginInfo.wCurrentIp
                                    };

                                    var _setRp = await Task.Run(() => __repository.SetStockSalesDtl(_setRt));

                                    if (!_setRp.msg.Equals("OK")) {
                                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details - Save", ParamIn.bActionType.ToString(), _setRp.msg));
                                    } else {
                                        if (_rt.pDtlLst.Any(result => result.wStockSalesRid == 0)) {

                                            //var _dtlrp = this.LoadDtlLstData(StockSalesResult.RowID);

                                            foreach (var item in _rt.pDtlLst.Where(item => item.wStockSalesRid == 0 && item.RecordState == "I")) {
                                                item.RecordState = "U";
                                                item.RowID = _setRp.wLst.FirstOrDefault(x => x.TempRowID == item.TempRowID).RowID; //_dtlrp.wLst.FirstOrDefault(x => x.wItemRid == item.wItemRid).RowID; // 此句有bug
                                                item.wStockSalesRid = StockSalesResult.RowID;
                                            }
                                        }
                                    }
                                } catch (Exception e) {
                                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Details - Save", e.Message));
                                }
                            }
                        }

                        var _rp = await Task.Run(() => __repository.ActionInventoryStockSales(_rt));
                        if (_rp.msg != "OK") {
                            if (_rp.ErrCode == 50001) {
                                ShowMessage(DialogType.Error, Lang.msgDuplicatedRefNo);
                            } else {
                                if (_rp != null)
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), _rp.msg));
                            }
                        } else {
                            hasError = false;

                            if (_rp.wLst?.Length > 0) {
                                StockSalesResult.RowID = _rp.wLst[0].RowID;
                            }

                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                            // 工作日誌
                            if (__oldStockSalesResult?.wSalesStatus == "OPEN" && StockSalesResult.wSalesStatus == "COMPLETE") {
                                var _param = new TaskSheetModel() {
                                    bRowID = StockSalesResult.RowID,
                                    bActionType = ActionType.INSERT,
                                    bPageActionType = "eStockSales",
                                    bAgentCodeIn = StockSalesResult.wDebitAgentCodeIn.IsNull("0"),
                                    pRelatedType = "eStockSales",
                                    pRelateAgentCodeIn = StockSalesResult.wDebitAgentCodeIn.IsNull("0")
                                };
                                CreatePopup(typeof(TaskSheetDtlView), string.Empty, _param, true, ActionType.INSERT);
                            }
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void PickupLotNo() {
            if (!string.IsNullOrWhiteSpace(SelectedPickupLotNo?.Title)) {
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

                if (!(StockSalesItemLstByAgent?.Count > 0)) {
                    var _rp = this.GetStockSalesItemLstByAgent(SelectedOutWarehouse);
                    if (_rp?.wLst?.Length > 0)
                        StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_rp.wLst);
                }

                if (StockSalesItemLstByAgent?.Count > 0) {
                    var _itemLst = new List<GetStockSalesItemLstByAgentResult>();
                    var _list = new List<GetStockSalesItemLstByAgentResult>();
                    var _lvData = new ObservableCollection<GetStockSalesDtlLstResult>();

                    if (IsPickupLotNo && !string.IsNullOrWhiteSpace(SelectedPickupLotNoRid)) {
                        _list = StockSalesItemLstByAgent.Where(item => item.wLotNo == SelectedPickupLotNoRid).ToList();
                    } else {
                        if (SelectedPickupLotNo != null)
                            _list = StockSalesItemLstByAgent.ToList();
                    }

                    // Append Only New Purchase Rid
                    foreach (var item in _list) {
                        _itemLst.Add(item);
                    }

                    if (_itemLst.Count > 0) {
                        var _lst = _itemLst.GroupBy(item => new { wLotNo = item.wLotNo, wItemRid = item.wItemRid }).Select(grp => new {
                            LotNo = grp.Key.wLotNo,
                            ItemRid = grp.Key.wItemRid,
                            Cost = grp.Sum(x => x.wCost),
                            Qty = grp.Sum(x => x.wRunningQty)
                        }).ToArray();

                        foreach (var item in _lst) {
                            TempRid++;

                            var _result = new GetStockSalesDtlLstResult() {
                                TempRowID = TempRid,
                                RecordState = "I",
                                RowID = TempRid,
                                wStockSalesRid = 0,
                                wLotNo = item.LotNo,
                                wLotNoDisplay = item.LotNo.Substring(item.LotNo.IndexOf('-') + 1, item.LotNo.Length - item.LotNo.IndexOf('-') - 1),
                                wItemName = AllItemLst.Where(x => x.RowID == item.ItemRid).Select(x => LoginInfo.wUsrSysLang == "zh-TW" ? x.wCName : x.wEName).FirstOrDefault(),
                                wItemRid = item.ItemRid,
                                wTotalCostHKD = 0,
                                wTotalPriceHKD = 0,
                                wUnitPriceHKD = AllItemLst.Where(x => x.RowID == item.ItemRid).Select(x => x.wPrice).FirstOrDefault(),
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

                            _result.wOrgQty = StockSalesItemLstByAgent.Where(x => x.wItemRid == _result.wItemRid && x.wLotNo == _result.wLotNo).Sum(x => x.wQty) ?? 0;
                            _result.wUnSettledQty = _result.wOrgQty - _result.wQty;

                            _lvData.Add(_result);
                        }

                        this.IsSelectedAllItem = false;
                        this.LotNoItemLst.Clear();
                        this.LotNoItemLst.AddRange(_lvData?.Foreach(item => item.wIsSelected = false));

                        // 提取整個批次的貨品
                        this.AddSalesItem();
                    } else {
                        this.LotNoItemLst.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                }
            }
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

            if (!(StockSalesItemLstByAgent?.Count > 0)) {
                var _rp = this.GetStockSalesItemLstByAgent(SelectedOutWarehouse);
                if (_rp?.wLst?.Length > 0)
                    StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>(_rp.wLst);
            }

            if (StockSalesItemLstByAgent?.Count > 0) {
                var _itemLst = new List<GetStockSalesItemLstByAgentResult>();
                var _list = new List<GetStockSalesItemLstByAgentResult>();

                if (IsPickupItem && SelectedPickupItemRid.TryParse<long>() > 0) {
                    _list = StockSalesItemLstByAgent.Where(item => item.wItemRid == SelectedPickupItemRid.TryParse<long>()).ToList();
                } else {
                    if (SelectedPickupItem != null)
                        _list = StockSalesItemLstByAgent.ToList();
                }

                // Append Only New Purchase Rid
                foreach (var item in _list) {
                    if (StockSalesItemLst == null || (StockSalesItemLstTmp != null && (!StockSalesItemLstTmp.Any(x => x.wPurchaseRid == item.wPurchaseRid && x.wItemRid == item.wItemRid)))) {
                        _itemLst.Add(item);
                    }
                }

                if (_itemLst.Count > 0) {
                    var _lst = _itemLst.GroupBy(item => item.wItemRid).Select(grp => new {
                        ItemRid = grp.Key,
                        Cost = grp.Sum(x => x.wCost),
                        Qty = grp.Sum(x => x.wRunningQty)
                    }).ToArray();

                    foreach (var item in _lst) {
                        if (StockSalesDtlLst.Count(s => s.wItemRid == item.ItemRid) == 0) {
                            TempRid++;

                            var _result = new GetStockSalesDtlLstResult() {
                                TempRowID = TempRid,
                                RecordState = "I",
                                RowID = TempRid,
                                wStockSalesRid = 0,
                                wItemName = AllItemLst.Where(x => x.RowID == item.ItemRid).Select(x => LoginInfo.wUsrSysLang == "zh-TW" ? x.wCName : x.wEName).FirstOrDefault(),
                                wItemRid = item.ItemRid,
                                wTotalCostHKD = 0,
                                wTotalPriceHKD = 0,
                                wUnitPriceHKD = AllItemLst.Where(x => x.RowID == item.ItemRid).Select(x => x.wPrice).FirstOrDefault(),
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

                            _result.wOrgQty = StockSalesItemLstByAgent.Where(x => x.wItemRid == _result.wItemRid).Sum(x => x.wQty) ?? 0;
                            _result.wUnSettledQty = _result.wOrgQty - _result.wQty;

                            StockSalesDtlLst.Add(_result);
                        }
                    }
                }

                IsWarehouseEnable = SelectedSalesStatus.IsNull("OPEN") == "OPEN";
                UcAgentVM_Recipient.wIsEnabled = false;

                SelectedPickupCategory = null;
                SelectedPickupItem = null;

                // Call Item List
                StockSalesDtlResult = StockSalesDtlLst.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
            }
        }

        private void NewStockSales() {
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return;
            } else if (string.IsNullOrEmpty(SelectedItemRid)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wItemName)));
                return;
            } else if (wQty <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wQuantity)));
                return;
            } else if (StockSalesResult.RowID <= 0) {
                ShowMessage(DialogType.Caution, Lang.msg_saveAirBookingFirst);
                return;
            }

            int _preQty = StockSalesDtlLst.Where(item => item.wItemRid == SelectedItemRid.TryParse<long>()).Sum(item => item.wQty);

            // Check Stock Balance by items
            var _rt = new GetStockSalesItemLstByItemRt() {
                pWarehouseRid = SelectedOutWarehouse.TryParse<long>(),
                pItemRid = SelectedItemRid.TryParse<long>(),
                pAgentCodeIn = string.Empty,
                pQty = wQty,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetStockSalesItemLstByItem(_rt);
            if (_rp?.wLst == null || _rp.wLst.Length == 0 || _rp.wLst.Max(item => item.wRunningTotalQty) < wQty) {
                ShowMessage(DialogType.Caution, Lang.txtNotEnoughInStock);
                return;
            } else if (_rp.wLst.Max(item => item.wRunningTotalQty) < (wQty + _preQty)) {
                ShowMessage(DialogType.Caution, Lang.txtNotEnoughInStock);
                return;
            }

            TempRid++;
            StockSalesDtlLst.Add(new GetStockSalesDtlLstResult() {
                TempRowID = TempRid,
                RecordState = "I",
                RowID = TempRid,
                wStockSalesRid = 0,
                wItemName = AllItemLst.FirstOrDefault(x => x.RowID == SelectedItemRid.TryParse<long>())?.wCName,
                wItemRid = SelectedItemRid.TryParse<long>(),
                wTotalCostHKD = 0,
                wTotalPriceHKD = AllItemLst.Where(x => x.RowID == SelectedItemRid.TryParse<long>()).Select(x => x.wPrice).FirstOrDefault() * wQty,
                wUnitPriceHKD = AllItemLst.Where(x => x.RowID == SelectedItemRid.TryParse<long>()).Select(x => x.wPrice).FirstOrDefault(),
                wQty = wQty,
                wStatus = 'A',
                wCrtDt = DateTime.Now,
                wCrtBy = (long)LoginInfo.wUserRid,
                wUpdDt = DateTime.Now,
                wUpdBy = (long)LoginInfo.wUserRid,
                wIsEnableDel = true
            });

            // Add Item List
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                decimal _totalCostHKD = 0;
                foreach (var _item in _rp.wLst.Where(item => item.wQty > 0)) {
                    var _result = new GetStockSalesItemLstResult() {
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

                    _totalCostHKD += _result.wUnitCostHKD * _result.wQty;

                    StockSalesItemLst.Add(_result);
                    StockSalesItemLstTmp.Add(_result);
                }

                StockSalesDtlLst.Where(item => item.TempRowID == TempRid).Foreach(item => item.wTotalCostHKD = _totalCostHKD);
                StockSalesDtlLst.Where(item => item.TempRowID == TempRid).Foreach(item => item.wTotalPriceHKD = item.wUnitPriceHKD * item.wQty);
            }

            // Total Sales Amount
            StockSalesResult.wSalesTotalPrice = StockSalesDtlLst.Sum(item => item.wTotalPriceHKD);
            StockSalesResult.wExpenseAmount = StockSalesResult.wSalesTotalPrice;
            //Update wTotalCost
            StockSalesResult.wTotalCost = StockSalesDtlLst.Sum(item => item.wTotalCostHKD);

            if (StockSalesDtlLst.Count > 0) {
                IsWarehouseEnable = SelectedSalesStatus.IsNull("OPEN") == "OPEN";
                StockSalesDtlResult = StockSalesDtlLst.FirstOrDefault();
            }

            // Reset Input           
            InputBarcode = string.Empty;
            InputSerialNo = string.Empty;
            SelectedCategoryRid = string.Empty;
            SelectedCategory = null;
            SelectedItemRid = string.Empty;
            SelectedItem = null;
            wTotalPriceHKD = 0;
            wQty = 0;

            // Lock Warehouse Control that Items (For Insert Mode)
            if (StockSalesItemLstTmp != null && StockSalesItemLstTmp.Count() > 0) {
                IsWarehouseEnable = SelectedSalesStatus.IsNull("OPEN") == "OPEN";
            }
        }

        private void DelStockSalesDtl(GetStockSalesDtlLstResult result) {
            if (result.TempRowID > 0) {
                StockSalesDtlLst.Remove(item => item.TempRowID == result.TempRowID);
                StockSalesItemLst.Remove(item => item.wStockSalesDtlRid == result.TempRowID && item.RecordState == "I");
                StockSalesItemLstTmp.Remove(item => item.wStockSalesDtlRid == result.TempRowID && item.RecordState == "I");
            } else {
                result.RecordState = "D";
                StockSalesDtlDelLst.Add(result);
                StockSalesDtlLst.Remove(item => item.RowID == result.RowID);
                StockSalesItemLst.Remove(item => item.wStockSalesDtlRid == result.RowID);
                StockSalesItemLstTmp.Remove(item => item.wStockSalesDtlRid == result.RowID);
            }

            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();

            // Total Sales Amount
            StockSalesResult.wSalesTotalPrice = StockSalesDtlLst.Sum(item => item.wTotalPriceHKD);
            StockSalesResult.wExpenseAmount = StockSalesResult.wSalesTotalPrice;
            //Update wTotalCost
            StockSalesResult.wTotalCost = StockSalesDtlLst.Sum(item => item.wTotalCostHKD);

            if (StockSalesDtlLst.Count == 0) {
                if (SelectedSalesType == "PICKUP")
                    UcAgentVM_Recipient.wIsEnabled = true;

                IsWarehouseEnable = true;
            }
        }

        private void AddSalesItem() {
            // OP#25483：銷售，轉倉 要跟制只可以整個批次去處理, 不能單獨只做銷售或轉倉其中一件貨品
            this.LotNoItemLst.Foreach(item => item.wIsSelected = true);
            // 選中的產品（同一批次採購的產品，只能添加一條記錄）
            var _lst = this.LotNoItemLst.Where(item => item.wIsSelected && StockSalesDtlLst.Count(x => x.wLotNo == item.wLotNo && x.wItemRid == item.wItemRid) == 0).ToArray();
            StockSalesDtlLst.AddRange(_lst.Select(item => (GetStockSalesDtlLstResult)RollsMary.Share.Utils.CloneObject(item)));

            IsWarehouseEnable = SelectedSalesStatus.IsNull("OPEN") == "OPEN";
            UcAgentVM_Recipient.wIsEnabled = false;

            SelectedPickupCategory = null;
            SelectedPickupItem = null;

            // Call Item List
            StockSalesDtlResult = StockSalesDtlLst.FirstOrDefault();

            StockSalesDtlLst.Foreach(item => item.wConfirmQty = item.wOrgQty);
        }

        private async Task<bool> DeleteStockSales(GetStockSalesDtlLstResult result) {
            bool hasError = true;

            try {
                this.IsBusy = true;

                result.RecordState = "D";
                var _rt = new SetStockSalesDtlRt() {
                    pLst = new[] { Utils.CastWithPropertyNames<GetStockSalesDtlResult>(result) },
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pCompNo = LoginInfo.wCompNo,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.SetStockSalesDtl(_rt));
                if (_rp?.msg == "OK") {
                    hasError = false;
                    ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Stock Sales Details - Delete", ParamIn.bActionType.ToString(), _rp.msg));
                }
            } catch (Exception e) {
                hasError = false;
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Stock Sales Details - Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private void CleanInputData() {
            if (ParamIn.bActionType == ActionType.UPDATE) {
                if (SelectedSalesStatus == "OPEN") {
                    StockSalesDtlLst?.Where(item => item.TempRowID == 0).Foreach(item => {
                        item.RecordState = "D";
                        StockSalesDtlDelLst.Add(item);
                    });

                    StockSalesResult.wSalesTotalPrice = 0;
                    StockSalesResult.wExpenseAmount = 0;
                    StockSalesResult.wTotalCost = 0;
                }
            }

            if (SelectedSalesType == "PICKUP") {
                SelectedPickupCategory = null;
                SelectedPickupItem = null;
            }

            StockSalesDtlLst = new ObservableCollection<GetStockSalesDtlLstResult>();
            StockSalesItemLst = new DataList<GetStockSalesItemLstResult>();
            StockSalesItemLstTmp = new DataList<GetStockSalesItemLstResult>();
            StockSalesItemLstByAgent = new ObservableCollection<GetStockSalesItemLstByAgentResult>();

            TempRid = 0;
            IsWarehouseEnable = true;
        }

        private void KeepOldValues() {
            __oldSelectedCancelReasonCd = SelectedCancelReasonCd;
            __oldServiceStrCounterName = SelectedServiceCounter?.Key;
            __oldSelectedSalesType = SelectedSalesType;
            __oldHouseName = Selectedhouse?.Key;
            __oldSelectedPaymentMethod = SelectedPaymentMethod;
            __oldSelectedGiftReasonCd = SelectedGiftReasonCd;
            __oldDepartmentName = SelectedDepartment?.Key;
            __oldcmbStaffText = SelectedStaffName;
            __oldSelectedCategory_Pickup = SelectedPickupCategoryRid;
            __oldSelectedItem_Pickup = SelectedPickupItemRid;
            __oldInputBarcode = InputBarcode;
            __oldInputSerialNo = InputSerialNo;
            __oldSelectedCategory = SelectedCategoryRid;
            __oldSelectedItem = SelectedItemRid;
            __oldUcAgentVM_RecipientCodeIn = UcAgentVM_Recipient.wAgentCodeIn;
            __origianlUcAgentVMCodeIn = UcAgentVM.wAgentCodeIn;
            __origianStatus = SelectedSalesStatus;

            __oldStockSalesResult = (GetStockSalesResult)Utils.CloneObject(StockSalesResult) ?? new GetStockSalesResult();
        }
        #endregion

        #region Validate Or Compare
        private bool CompareDataChanges() {
            if (__oldSelectedCancelReasonCd != SelectedCancelReasonCd)
                return false;

            if (__oldServiceStrCounterName != SelectedServiceCounter?.Key)
                return false;

            if (__oldSelectedSalesType != SelectedSalesType)
                return false;

            if (__oldHouseName != Selectedhouse?.Key)
                return false;

            if (__oldSelectedPaymentMethod != SelectedPaymentMethod)
                return false;

            if (__oldSelectedGiftReasonCd != SelectedGiftReasonCd)
                return false;

            if (__oldDepartmentName != SelectedDepartment?.Key)
                return false;

            if (__oldcmbStaffText != SelectedStaffName)
                return false;

            if (StockSalesResult.wSalesDt != __oldStockSalesResult.wSalesDt)
                return false;

            if (StockSalesResult.wCancelDt != __oldStockSalesResult.wCancelDt)
                return false;

            if (StockSalesResult.wDebitDt != __oldStockSalesResult.wDebitDt)
                return false;

            if (StockSalesResult.wCancelDebitDt != __oldStockSalesResult.wCancelDebitDt)
                return false;

            if (StockSalesResult.wCancelOtherReason != __oldStockSalesResult.wCancelOtherReason)
                return false;

            if (StockSalesResult.wCurrCode != __oldStockSalesResult.wCurrCode)
                return false;

            if (StockSalesResult.wSalesTotalPrice != __oldStockSalesResult.wSalesTotalPrice)
                return false;

            if (StockSalesResult.wExpenseAmount != __oldStockSalesResult.wExpenseAmount)
                return false;

            if (__oldSelectedCategory_Pickup != SelectedPickupCategoryRid)
                return false;

            if (__oldSelectedItem_Pickup != SelectedPickupItemRid)
                return false;

            if (__oldInputBarcode != InputBarcode)
                return false;

            if (__oldInputSerialNo != InputSerialNo)
                return false;

            if (__oldSelectedCategory != SelectedCategoryRid)
                return false;

            if (__oldSelectedItem != SelectedItemRid)
                return false;

            if (__oldUcAgentVM_RecipientCodeIn != UcAgentVM_Recipient?.wAgentCodeIn)
                return false;

            if (__origianlUcAgentVMCodeIn != UcAgentVM?.wAgentCodeIn)
                return false;

            if (__oldStockSalesDtlLst.Count != (StockSalesDtlLst?.Count ?? 0))
                return false;

            if (__origianStatus != SelectedSalesStatus)
                return false;

            if (StockSalesDtlLst != null)
                foreach (var item in StockSalesDtlLst) {
                    foreach (var p in __oldStockSalesDtlLst) {
                        if (item.RowID == p.RowID && item.wConfirmQty != p.wConfirmQty) {
                            return false;
                        }
                    }
                }
            return true;
        }

        private bool ValidateStockSalesDtl() {
            if (string.IsNullOrEmpty(SelectedOutWarehouse)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgOutWarehouseError)));
                return false;
            }

            if (string.IsNullOrEmpty(SelectedServiceCounterRid)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtServiceCounter)));
                return false;
            }

            if (string.IsNullOrEmpty(SelectedPaymentMethod)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPaymentMethod)));
                return false;
            }

            if (StockSalesResult.wSalesDt == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesDateTime)));
                return false;
            }

            if (string.IsNullOrEmpty(SelectedDepartment?.Key)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDeptForSales)));
                return false;
            }

            if (SelectedStaff == null || SelectedStaff.RowID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtStaffForSales)));
                return false;
            }

            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDebitAgent)));
                return false;
            }

            if (string.IsNullOrEmpty(UcAgentVM_Recipient.wAgentCodeIn) && SelectedSalesType == "PICKUP") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtRecipientAgent)));
                return false;
            }

            if (string.IsNullOrEmpty(SelectedSalesStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesStatus)));
                return false;
            }

            if ((StockSalesResult.wSalesDt == null || StockSalesResult.wSalesDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSalesDateTime)));
                return false;
            }

            if ((StockSalesResult.wDebitDt == null || StockSalesResult.wDebitDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDebitDate)));
                return false;
            }

            if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && (StockSalesResult.wCancelDt == null || StockSalesResult.wCancelDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCancelDate)));
                return false;
            }

            if ((SelectedSalesStatus == "REFUND") && (StockSalesResult.wCancelDebitDt == null || StockSalesResult.wCancelDebitDt <= DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCancelDate)));
                return false;
            }

            if (SelectedSalesStatus == "VOID" && StockSalesResult.wCancelDt < StockSalesResult.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDate), string.Concat(Lang.wDebitDate)));
                return false;
            }

            if (SelectedSalesStatus == "REFUND" && StockSalesResult.wCancelDt < StockSalesResult.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDate), string.Concat(Lang.wDebitDate)));
                return false;
            }

            if (SelectedSalesStatus == "REFUND" && StockSalesResult.wCancelDebitDt < StockSalesResult.wDebitDt) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_ANotLessThanB, string.Concat(Lang.wCancelDebitDate), string.Concat(Lang.wDebitDate)));
                return false;
            }

            if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && string.IsNullOrEmpty(SelectedCancelReasonCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCancelRefundReason)));
                return false;
            }

            if ((SelectedSalesStatus == "VOID" || SelectedSalesStatus == "REFUND") && SelectedCancelReasonCd == "05" && string.IsNullOrEmpty(StockSalesResult.wCancelOtherReason)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wOtherReason)));
                return false;
            }

            //提貨數量不能為0 
            if (SelectedSalesType == "PICKUP" && StockSalesDtlLst?.Count(item => item.wQty <= 0) > 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, string.Concat(Lang.wItemQuantity), 0));
                return false;
            }

            return true;
        }

        private bool ValidateAutoComplete() {
            //扣數服務櫃檯
            if (SelectedServiceCounter == null) {
                Provider.ServiceCounterSuggestionProvider _serviceCounterLst = new Provider.ServiceCounterSuggestionProvider();
                if (!string.IsNullOrWhiteSpace(SelectedServiceCounterName) && _serviceCounterLst.ServiceCounterList != null) {
                    if (_serviceCounterLst.ServiceCounterList.Count(obj => obj.Title == SelectedServiceCounterName) == 0) {
                        SelectedServiceCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtQueryDebitServiceCounter)));
                        return false;
                    } else {
                        SelectedServiceCounter = _serviceCounterLst.ServiceCounterList.FirstOrDefault(dl => dl.Title == SelectedServiceCounterName);
                    }
                } else if (!string.IsNullOrWhiteSpace(SelectedServiceCounterName) && (_serviceCounterLst.ServiceCounterList == null)) {
                    SelectedServiceCounterName = string.Empty;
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
            if (SelectedPickupCategory == null) {
                if (!string.IsNullOrWhiteSpace(PickupCategoryName) && PickupCategoryLst != null && PickupCategoryLst.Count > 0) {
                    if (PickupCategoryLst.Count(obj => obj.Title == PickupCategoryName) == 0) {
                        PickupCategoryName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtItemCategory)));
                        return false;
                    } else {
                        SelectedPickupCategory = PickupCategoryLst.FirstOrDefault(dl => dl.Title == PickupCategoryName);
                    }
                } else if (!string.IsNullOrWhiteSpace(PickupCategoryName) && (PickupCategoryLst == null || PickupCategoryLst.Count == 0)) {
                    PickupCategoryName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtItemCategory)));
                    return false;
                }
            }
            //提貨-產品名稱
            if (SelectedPickupItem == null) {
                if (!string.IsNullOrWhiteSpace(PickupItemName) && PickupItemLst != null && PickupItemLst.Count > 0) {
                    if (PickupItemLst.Count(obj => obj.Title == PickupItemName) == 0) {
                        PickupItemName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wItemName)));
                        return false;
                    } else {
                        SelectedPickupItem = PickupItemLst.FirstOrDefault(dl => dl.Title == PickupItemName);
                    }
                } else if (!string.IsNullOrWhiteSpace(PickupItemName) && (PickupItemLst == null || PickupItemLst.Count == 0)) {
                    PickupItemName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wItemName)));
                    return false;
                }
            }
            //提貨-貨品批次
            if (SelectedPickupLotNo == null) {
                if (!string.IsNullOrWhiteSpace(PickupLotNoName) && PickupLotNoLst != null && PickupLotNoLst.Count > 0) {
                    if (PickupLotNoLst.Count(obj => obj.Title == PickupLotNoName) == 0) {
                        PickupLotNoName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wLotNo)));
                        return false;
                    } else {
                        SelectedPickupLotNo = PickupLotNoLst.FirstOrDefault(dl => dl.Title == PickupLotNoName);
                    }
                } else if (!string.IsNullOrWhiteSpace(PickupLotNoName) && (PickupLotNoLst == null || PickupLotNoLst.Count == 0)) {
                    PickupLotNoName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wLotNo)));
                    return false;
                }
            }
            return true;
        }
        #endregion
    }
}
