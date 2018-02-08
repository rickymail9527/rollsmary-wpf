using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    public class BookingRestaurantDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcStrCounterAndAccountVM != null) {
                __UcStrCounterAndAccountVM.PropertyChanged -= __UcStrCounterAndAccountVM_PropertyChanged;
                __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __UcStrCounterAndAccountVM.Cleanup();
            }
            if (_ucDebitDateVM != null) {
                _ucDebitDateVM.PropertyChanged -= _ucDebitDateVM_PropertyChanged;
                _ucDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.PropertyChanged -= __ucTravelPackageVM_PropertyChanged;
                __ucTravelPackageVM.Cleanup();
            }
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= __ucDocumentLstViewModel_PropertyChanged;

            if (__ucAdditionalExpensesLstVM != null)
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingRestaurantDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private GetBookingRestaurantResult __oldSetBookingRestaurantResult;
        private IBookingRepository __repository;
        private List<GetRestaurantSettings_BookingResult> __tmpRestaurantLst;
        private SetBookingResult __oldBookingResult;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingRestaurantSubRt __actionBookingRestaurantResultData;
        public ActionBookingRestaurantSubRt ActionBookingRestaurantResultData {
            get { return __actionBookingRestaurantResultData; }
            set {
                Set(() => ActionBookingRestaurantResultData, ref __actionBookingRestaurantResultData, value);
            }
        }

        private ActionBookingTravelPackageRt __actionBookingTravelPkgResultData;
        public ActionBookingTravelPackageRt ActionBookingTravelPkgResultData {
            get {
                if (__actionBookingTravelPkgResultData == null) {
                    __actionBookingTravelPkgResultData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp };
                }
                return __actionBookingTravelPkgResultData;
            }
            set {
                Set(() => ActionBookingTravelPkgResultData, ref __actionBookingTravelPkgResultData, value);
            }
        }

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return this.__additionalExpense; }
            set {
                Set(() => AdditionalExpense, ref __additionalExpense, value);
            }
        }

        private bool __iBookingRestDetails;
        public bool IsBookingRestDetails {
            get { return __iBookingRestDetails; }
            set {
                Set(() => IsBookingRestDetails, ref __iBookingRestDetails, value);
            }
        }

        private bool __isAdditionalEnable = false;
        public bool IsAdditionalEnable {
            get { return this.__isAdditionalEnable; }
            set {
                Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value);
            }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return this.__isBookingEnable; }
            set {
                Set(() => IsBookingEnable, ref __isBookingEnable, value);
            }
        }

        //#needModify#no more use
        private bool __isCancelDebitVisible;
        public bool IsCancelDebitVisible {
            get { return __isCancelDebitVisible; }
            set {
                Set(() => IsCancelDebitVisible, ref __isCancelDebitVisible, value);
            }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set {
                Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value);
            }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set {
                Set(() => IsNotCancelled, ref __isNotCancelled, value);
            }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return this.__isRelatedDocumentEnable; }
            set {
                Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value);
            }
        }

        private bool __isRestaurantDetailEnable = true;
        public bool IsRestaurantDetailEnable {
            get { return this.__isRestaurantDetailEnable; }
            set {
                Set(() => IsRestaurantDetailEnable, ref __isRestaurantDetailEnable, value);
            }
        }

        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return this.__isucCounterEnable; }
            set {
                Set(() => IsucCounterEnable, ref __isucCounterEnable, value);
            }
        }

        private DateTime? __wCancelDebitDate;
        public DateTime? wCancelDebitDate {
            get { return __wCancelDebitDate; }
            set { Set(() => wCancelDebitDate, ref __wCancelDebitDate, value); }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set {
                Set(() => BookingResultData, ref __BookingResultData, value);
            }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetRestaurantSettingByName_BookingResult __getRestaurantSettingByNameResultData;
        public GetRestaurantSettingByName_BookingResult GetRestaurantSettingByNameResultData {
            get { return __getRestaurantSettingByNameResultData; }
            set {
                Set(() => GetRestaurantSettingByNameResultData, ref __getRestaurantSettingByNameResultData, value);
            }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get {
                if (_copyOrder == null) {
                    _copyOrder = new RelayCommand<object>((param) => CopyOrderData(param));
                }
                return _copyOrder;
            }
        }

        private List<GetRestaurantSettings_BookingResult> __restaurantLst;
        public List<GetRestaurantSettings_BookingResult> RestaurantLst {
            get { return this.__restaurantLst; }
            set {
                Set(() => RestaurantLst, ref __restaurantLst, value);
            }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private List<Option> __unQualifiedReasonLst;
        public List<Option> UnQualifiedReasonLst {
            get { return __unQualifiedReasonLst; }
            set {
                Set(() => UnQualifiedReasonLst, ref __unQualifiedReasonLst, value);
            }
        }

        private ObservableCollection<Option> __diningAreaLst;
        public ObservableCollection<Option> DiningAreaLst {
            get { return this.__diningAreaLst; }
            set {
                Set(() => DiningAreaLst, ref __diningAreaLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __restaurantOPtionLst;
        public ObservableCollection<Option> RestaurantOPtionLst {
            get { return __restaurantOPtionLst; }
            set {
                Set(() => RestaurantOPtionLst, ref __restaurantOPtionLst, value);
            }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return this.__travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
            }
        }

        private ObservableCollection<Option> _restaurantStatusLst;
        public ObservableCollection<Option> RestaurantStatusLst {
            get { return this._restaurantStatusLst; }
            set {
                Set(() => RestaurantStatusLst, ref _restaurantStatusLst, value);
            }
        }

        // Voucher List
        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        private Option __selectedRestaurantName;
        public Option SelectedRestaurantName {
            get {
                return __selectedRestaurantName;
            }
            set {
                Set(() => SelectedRestaurantName, ref __selectedRestaurantName, value);
                if (value != null && value.Key != null && value.Key != string.Empty) {
                    getRestaurantSettingDetails("", Convert.ToInt64(value.Key));
                }
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get {
                return __selectedSupplier;
            }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (ActionBookingRestaurantResultData != null && ActionBookingRestaurantResultData.pSetBookingRestaurantResult != null) {
                    if (value != null) { ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid = long.Parse(value.Key); }
                }
            }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set {
                Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value);
                IsDisplayAddionalExpenseMsg = string.IsNullOrWhiteSpace(value) ? false : true;
            }
        }

        private string __cmbRestaurantText;
        public string cmbRestaurantText {
            get {
                return __cmbRestaurantText;
            }
            set {
                Set(() => cmbRestaurantText, ref __cmbRestaurantText, value);
                if (__tmpRestaurantLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        RestaurantLst = __tmpRestaurantLst.Where(obj => obj.wName.ToLower().IndexOf(value.ToLower()) >= 0).Take(25).ToList();
                    else
                        RestaurantLst = __tmpRestaurantLst.Take(25).ToList();
                }
            }
        }

        private string __restaurantBookingStatus;
        public string RestaurantBookingStatus {
            get { return __restaurantBookingStatus; }
            set {
                Set(() => RestaurantBookingStatus, ref __restaurantBookingStatus, value);
                //#needModify#function do nothing
                // Update UI on the basis of Booking Status.
                UpdateUIbyBookingStatus();
            }
        }

        private string __selectedRestaurant;
        public string SelectedRestaurant {
            get { return this.__selectedRestaurant; }
            set {
                Set(() => SelectedRestaurant, ref __selectedRestaurant, value);
                if (value != null && value != string.Empty) {
                    getRestaurantSettingDetails("", Convert.ToInt64(value));
                }
            }
        }

        private string __status;
        public string Status {
            get { return this.__status; }
            set {
                Set(() => Status, ref __status, value);
            }
        }

        private string __statusName;
        public string StatusName {
            get { return this.__statusName; }
            set {
                Set(() => StatusName, ref __statusName, value);
            }
        }

        private string __statusText;
        public string StatusText {
            get { return __statusText; }
            set {
                Set(() => StatusText, ref __statusText, value);
            }
        }

        private string __wReservePhoneNo;
        public string wReservePhoneNo {
            get { return __wReservePhoneNo; }
            set {
                string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                    Set(() => wReservePhoneNo, ref __wReservePhoneNo, value);
                } else if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    Utils.SetTelCountryCode(ref value);
                    Set(() => wReservePhoneNo, ref __wReservePhoneNo, value);
                } else {
                    ShowMessage(DialogType.Warning, Lang.msgErrIncorrectPhoneFormat);
                    Set(() => wReservePhoneNo, ref __wReservePhoneNo, "");
                }
            }
        }
        private string __restaurantTextName;
        public string RestaurantTextName {
            get { return __restaurantTextName; }
            set {
                Set(() => RestaurantTextName, ref __restaurantTextName, value);
            }
        }
        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set {
                Set(() => SupplierName, ref __supplierName, value);
            }
        }

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel ucAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.PropertyChanged += __ucAdditionalExpensesLstVM_PropertyChanged;
                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.wAddExp;
                    if (__ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd == null) {
                        __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(() => AdditionalDetailsCmd());
                    }

                    if (__ucAdditionalExpensesLstVM.EditAdditionalExpCmd == null) {
                        __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenseDetails(param));
                    }

                    if (__ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd == null) {
                        __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenseDetails(param));
                    }
                }
                return __ucAdditionalExpensesLstVM;
            }
            set {
                Set(() => ucAdditionalExpensesLstVM, ref __ucAdditionalExpensesLstVM, value);
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get {
                //Load when using control
                if (__ucBookingRelatedExpTranLstVM == null) {
                    __ucBookingRelatedExpTranLstVM = new UcBookingRelatedExpTranLstViewModel();
                    __ucBookingRelatedExpTranLstVM.PropertyChanged += __ucBookingRelatedExpTranLstVM_PropertyChanged;
                }
                return __ucBookingRelatedExpTranLstVM;
            }
        }

        private UcDebitDateViewModel _ucDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (_ucDebitDateVM == null) {
                    _ucDebitDateVM = new UcDebitDateViewModel();
                    _ucDebitDateVM.PropertyChanged += _ucDebitDateVM_PropertyChanged;
                }
                return _ucDebitDateVM;
            }
        }

        private UcDocumentLstViewModel __ucDocumentLstViewModel;
        public UcDocumentLstViewModel UcDocumentLstViewModel {
            get {
                if (__ucDocumentLstViewModel == null) {
                    __ucDocumentLstViewModel = new UcDocumentLstViewModel();
                    __ucDocumentLstViewModel.PropertyChanged += __ucDocumentLstViewModel_PropertyChanged;
                }

                return __ucDocumentLstViewModel;
            }
        }

        private UcStrCounterAndAccountViewModel __UcStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__UcStrCounterAndAccountVM == null) {
                    __UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);

                    __UcStrCounterAndAccountVM.IsShowDepositAmt = false;
                    __UcStrCounterAndAccountVM.PropertyChanged += __UcStrCounterAndAccountVM_PropertyChanged;
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }
                return __UcStrCounterAndAccountVM;
            }
            set {
                if (__UcStrCounterAndAccountVM != null)
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                Set(() => UcStrCounterAndAccountVM, ref __UcStrCounterAndAccountVM, value);
                __UcStrCounterAndAccountVM.IsShowDepositAmt = false;

                if (__UcStrCounterAndAccountVM != null)
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
            }
        }

        //UC TaskSheetLst
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                if (__ucTaskSheetLstViewModel == null) {
                    __ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel();
                    __ucTaskSheetLstViewModel.PropertyChanged += __ucTaskSheetLstViewModel_PropertyChanged;
                }

                return __ucTaskSheetLstViewModel;
            }
        }

        private UcTravelPackageViewModel __ucTravelPackageVM;
        public UcTravelPackageViewModel UcTravelPackageVM {
            get {
                if (__ucTravelPackageVM == null) {
                    __ucTravelPackageVM = new UcTravelPackageViewModel();
                    __ucTravelPackageVM.PropertyChanged += __ucTravelPackageVM_PropertyChanged;
                }
                return __ucTravelPackageVM;
            }
            set {
                Set(() => UcTravelPackageVM, ref __ucTravelPackageVM, value);
            }
        }

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __IsVisAddMode, value);
            }
        }

        private Visibility _isShowCopy;
        public Visibility IsShowCopy {
            get { return _isShowCopy; }
            set { Set(() => IsShowCopy, ref _isShowCopy, value); }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public BookingRestaurantDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        /// <summary>
        /// 用于更新擴展Button(e.g.Ext1Command)之前的判斷，某些條件下才更新UpdateActionBarStausButtonHandler
        /// 是從Set_ViewModel提取出來，因為放到Set_ViewModel時，Data還沒Get到，會導致擴展Button一直不可見.
        /// Updated @2017-8-18
        /// </summary>
        protected override void PreCheckUpdateActionBar() {
            if (ActionBookingRestaurantResultData != null && ActionBookingRestaurantResultData.pSetBookingRestaurantResult != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.RESTAURANT;
                BookingStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
                base.UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/
            }
            base.PreCheckUpdateActionBar();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldSetBookingRestaurantResult != null) {
                    if (__oldSetBookingRestaurantResult.wBookingDt != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt ||
                       __oldSetBookingRestaurantResult.wNoOfPpl != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wNoOfPpl ||
                       __oldSetBookingRestaurantResult.wReserveName != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReserveName ||
                       __oldSetBookingRestaurantResult.wIsMinCharge != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge ||
                       __oldSetBookingRestaurantResult.wMinCharge != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wMinCharge ||
                       __oldSetBookingRestaurantResult.wDiningArea != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wDiningArea ||
                       __oldSetBookingRestaurantResult.wRemark != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark)
                        IsDirty = true;
                }
            }
            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            // TODO: need to code add code for validation
            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidateRestaurantObject()) {
                return false;
            }
            return base.Before_SaveCommand();
        }

        public async override void Preload() {
            //Convert GetBookingRestaurant_MasterResult to GetBookingRestaurantResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetBookingRestaurantResult>(ParamIn.bData);

            //工作日誌、不達標【相關訂務】
            if (ParamIn.bActionType == ActionType.UPDATE && new[] { "TaskSheetDtl", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
                ParamIn.bData = null;
                var result = await Task.Factory.StartNew(() => this.__repository.GetBookingRestaurant(new GetBookingRestaurantRt {
                    pBookingRid = ParamIn.bRowID,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp

                }));
                if (result.msg == "OK") {
                    if (result.wLst?.Any() == true) {
                        ParamIn.bData = result.wLst.FirstOrDefault();
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, result.msg);
                }

                //No Record, close the detail window
                if (ParamIn.bData == null) {
                    base.PopupClose();
                    return;
                }
            }

            //Set_CommandEnable(CommandLst.SaveCommand, true);
            ActionBookingRestaurantResultData = new ActionBookingRestaurantSubRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingRestaurantResultData.pBookingResult = new SetBookingResult();
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult = new GetBookingRestaurantResult();

            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadTravelAgency()));
            LoadDropDownData();
            _taskList.Add(Task.Factory.StartNew(() => LoadRestaurantList()));
            Task.WaitAll(_taskList.ToArray());

            UCDebitDateVM.UcUpdatedbyVM.IsShow = false;
            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;
            if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("RestaurantTravelPackage")) {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    EnableRestaurantFieldsForTravelPkg();
                    //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Collapsed, false, false);
                    UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
                    UcStrCounterAndAccountVM.IsUpdate = false;
                    UcStrCounterAndAccountVM.LoadData(false);
                    UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                    UcStrCounterAndAccountVM.IsUpdate = false;
                    IsBookingRestDetails = true;
                    IsNotCancelled = true;
                    if (ParamIn != null && ParamIn.bData != null) {
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (ActionBookingTravelPkgResultData != null) {
                            UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            ActionBookingRestaurantResultData.pBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            await LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = RollsMary.Share.Utils.Now;
                        }
                    }
                    StatusText = GetStatusTextFromCode("P");
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Collapsed, false, false);
                    UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
                    UcStrCounterAndAccountVM.IsUpdate = false;
                    UcStrCounterAndAccountVM.LoadData(false);
                    UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
                    UcStrCounterAndAccountVM.IsUpdate = false;
                    IsBookingRestDetails = true;
                    IsNotCancelled = true;
                    StatusText = GetStatusTextFromCode("P");
                    ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = RollsMary.Share.Utils.Now;
                } else {
                    //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Collapsed, true, false);
                    UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
                    UcStrCounterAndAccountVM.IsUpdate = true;
                    UcStrCounterAndAccountVM.LoadData(true);
                    UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
                    UcStrCounterAndAccountVM.IsUpdate = false;
                }
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    ////暂时隐藏
                    if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                        IsShowCopy = Visibility.Visible;
                    }
                    var existingData = __repository.GetBookingRestaurant(new GetBookingRestaurantRt() { pBookingRid = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }).wLst.FirstOrDefault();

                    // Load data from the data featched from the database.
                    if (existingData != null) {
                        ////Travel Package Id
                        ActionBookingRestaurantResultData.pBookingResult.wTravePkgRid = existingData.wTravePkgRid;

                        GetDocumentByRefTableRt.pRefRID = existingData.wBookingRid;
                        GetDocumentByRefTableRt.pRefTable = "eBooking";
                        //// Main Booking
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.RowID = existingData.RowID;
                        //ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = existingData.wBookingDt;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = Convert.ToDateTime(existingData.wBookingDateTime);
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid = existingData.wBookingRid;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wDiningArea = existingData.wDiningArea;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReserveName = existingData.wReserveName;
                        wReservePhoneNo = existingData.wReservePhoneNo;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReservePhoneNo = existingData.wReservePhoneNo;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wNoOfPpl = existingData.wNoOfPpl;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark = existingData.wRemark;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid = existingData.wRestaurantRid;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wCrtBy = existingData.wCrtBy;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = existingData.wBookingStatus;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge = existingData.wIsMinCharge;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wMinCharge = existingData.wMinCharge;
                        //ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAcceptBTM = existingData.wAcceptBTM;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAdditionalExp = existingData.wAdditionalExp;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid = existingData.wTravelAgencyRid;
                        if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid.ToString() != null && TravelAgencyLst != null && TravelAgencyLst.Count > 0) {
                            SelectedSupplier = TravelAgencyLst.Where(dl => dl.Key == ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid.ToString()).FirstOrDefault();
                        }
                        //ActionBookingRestaurantResultData.pBookingResult.wTravelAgencyRid = existingData.wTravelAgencyRid;

                        RestaurantBookingStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
                        StatusText = GetStatusTextFromCode(RestaurantBookingStatus);
                        LoadCancelReasonDropDown();

                        if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid != 0) {
                            getRestaurantSettingDetails(string.Empty, existingData.wRestaurantRid);
                            SelectedRestaurant = GetRestaurantSettingByNameResultData.RowID.ToString();
                        }

                        LoadAdditionalExpenseDetails(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid);

                        UCDebitDateVM.Status = existingData.wBookingStatus;
                        UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = existingData.wUpdByCName;
                        UCDebitDateVM.UcUpdatedbyVM.wUpdDt = existingData.wUpdDt;
                        UCDebitDateVM.UcUpdatedbyVM.wCreateDate = existingData.wCrtDt;
                        UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = existingData.wCreatedByCName;
                        UCDebitDateVM.UcUpdatedbyVM.IsShow = true;

                        IsBusy = true;
                        try {
                            // To load the booking data.
                            GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = existingData.wBookingRid, bIp = LoginInfo.wCurrentIp });
                            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                                BookingResultData = _rp.wLst.FirstOrDefault();
                                ActionBookingRestaurantResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                                await LoadBookingDetailData();
                            }
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), ex.Message));
                        } finally {
                            IsBusy = false;
                        }
                        //UC TaskSheetLst
                        if (BookingResultData.RowID > 0) {
                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                            TaskSheetLstRt.pRelatedType = "eBooking";

                            #region Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = BookingResultData.RowID;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();
                            #endregion Booking Related Expenses Transaction
                        }
                    }
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Collapsed, false, false);
                    UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
                    UcStrCounterAndAccountVM.IsUpdate = false;
                    UcStrCounterAndAccountVM.LoadData(false);
                    UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                    UcStrCounterAndAccountVM.IsUpdate = false;
                    IsBookingRestDetails = true;
                    IsNotCancelled = true;
                    BookingResultData = new GetBookingResult();
                    ActionBookingRestaurantSubRt tempActionBookingRestaurantResultDataCopy = (ParamIn.bData as ActionBookingRestaurantSubRt);
                    if (tempActionBookingRestaurantResultDataCopy != null) {
                        //Load 场馆及户口
                        await LoadBookingDetailDataCopy(tempActionBookingRestaurantResultDataCopy);
                        //Load 旅游套票
                        if (tempActionBookingRestaurantResultDataCopy.pBookingResult != null) {
                            UcTravelPackageVM.IsUseTravelPackage = tempActionBookingRestaurantResultDataCopy.pBookingResult.wUseTravelPkg == 'Y' ? true : false;
                            UcTravelPackageVM.wTravePkgRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wTravePkgRid.ToString();
                            UcTravelPackageVM.wEventCodeRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wEventCodeRid;
                            if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                            }
                        }
                        //Load 预订资料
                        if (tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult != null) {
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wRestaurantRid;
                            //ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wBookingDt;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = Convert.ToDateTime(tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wBookingDateTime);
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReserveName = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wReserveName;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wIsMinCharge;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wDiningArea = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wDiningArea;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wRemark;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wTravelAgencyRid;
                            if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid.ToString() != null && TravelAgencyLst != null && TravelAgencyLst.Count > 0) {
                                SelectedSupplier = TravelAgencyLst.Where(dl => dl.Key == ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid.ToString()).FirstOrDefault();
                            }
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wNoOfPpl = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wNoOfPpl;
                            wReservePhoneNo = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wReservePhoneNo;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReservePhoneNo = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wReservePhoneNo;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wMinCharge = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wMinCharge;
                        }
                        //Load 餐厅资料
                        if (tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult != null && tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wRestaurantRid != 0) {
                            getRestaurantSettingDetailsCopy(string.Empty, tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wRestaurantRid);
                        }
                    }
                    StatusText = GetStatusTextFromCode("P");
                    ParamIn.bActionType = ActionType.INSERT;
                }
            }
            LockUnLockFields(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus);
            __originalBookingStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
            KeepOldObject();

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }
            if (RestaurantLst != null && RestaurantLst.Count > 0) {
                ObservableCollection<Option> restaurantOPtionLst = new ObservableCollection<Option>();
                foreach (GetRestaurantSettings_BookingResult result in RestaurantLst) {
                    restaurantOPtionLst.Add(new Option { Title = result.wName, Key = result.RowID.ToString() });
                }
                RestaurantOPtionLst = restaurantOPtionLst;
            }
            if (RestaurantOPtionLst != null && RestaurantOPtionLst.Count > 0 && GetRestaurantSettingByNameResultData != null && GetRestaurantSettingByNameResultData.RowID.ToString() != null) {
                SelectedRestaurantName = RestaurantOPtionLst.Where(obj => obj.Key == GetRestaurantSettingByNameResultData.RowID.ToString()).FirstOrDefault();
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            UcStrCounterAndAccountVM.IsInitState = false;
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = RestaurantBookingStatus = "CL";
            LoadCancelReasonDropDown();
            UCDebitDateVM.Status = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
            UCDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;
            //StatusUpdate(RestaurantBookingStatus);
            UCDebitDateVM.IsCancelDebitVisible = false;
            UCDebitDateVM.IsCancelVisible = true;
            StatusText = GetStatusTextFromCode(RestaurantBookingStatus);
            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = "C";
            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;

            if (ValidateCommonBookingObject()) {
                RestaurantBookingStatus = "C";
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                //StatusUpdate(RestaurantBookingStatus);
                UCDebitDateVM.IsOtherReasonVisible = false;
                UCDebitDateVM.IsCancelVisible = false;
                StatusText = GetStatusTextFromCode(RestaurantBookingStatus);
            } else {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = tempStatus;
            }
            base.Run_ConfirmPaymentCommand();
        }

        public override void Run_DelCommand() {
            try {
                GetBookingRestaurantResult result = __oldSetBookingRestaurantResult;
                ActionBookingRestaurantRt _rt = new ActionBookingRestaurantRt();
                ActionBookingRestaurantResultData = new ActionBookingRestaurantSubRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingRestaurantResultData.pBookingResult = new SetBookingResult();
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult = new GetBookingRestaurantResult();

                SetRestaurantBookingDetails(result);
                SetBookingRestaurantActivityLogForDelete(result);

                _rt.pResult = ActionBookingRestaurantResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingRestaurantRp _rp = __repository.ActionBookingRestaurant(_rt, result.wBookingRid, ActionType.DELETE);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Restaurant Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Restaurant  Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override async void Run_SaveCommand() {
            SetBookingDetailObject();
            setRestaurantBookingDetail();
            ShowAddionalExpInProgressMsg(true);

            IsBusy = true;
            try {
                bool isNoError = await SaveBookingRestaurantRestults();
                if (isNoError) {
                    ResetActionBarStatusButton();
                    Set_ViewModel();
                    LockUnLockFields(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus);
                    PreCheckUpdateActionBar();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override void Run_UnqualifiedCommand() {
            if (this.BookingResultData?.RowID > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResultData.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTDETAIL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);
                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = RestaurantBookingStatus = "UQ";
                    UCDebitDateVM.Status = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
                    LoadCancelReasonDropDown();
                    //StatusUpdate(RestaurantBookingStatus);
                    UCDebitDateVM.IsOtherReasonVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                    StatusText = GetStatusTextFromCode(RestaurantBookingStatus);
                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGRESTAURANTDETAIL;
            ModuleTitle = "BOOKINGRESTAURANTDETAIL";
            TitleName = Lang.typeRESTAURANTBOOKINGLIST_Core;
            LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = LabelExt5 = string.Empty;
            UCDebitDateVM.IsRestaurant = true;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __ucAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void __UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = __UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void _ucDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async void LoadRestaurantList() {
            IsBusy = true;
            try {
                var _u = await __repository.GetRestaurantSettingAsync(new BookingService.GetRestaurantSettingsRt() { pLangCd = LoginInfo.wUsrSysLang, bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = 999, pStatus = "A", bIp = LoginInfo.wCurrentIp });
                if (_u.wLst != null && _u.wLst.Count() > 0)
                    RestaurantLst = __tmpRestaurantLst = _u.wLst.ToList();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private async Task<AdditionalExpenseServiceCounter> GetAdditionalExpenseServiceCounterDetails(long wBookingRefRid) {
            AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

            GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();

            GetBookingRp _rp = await GetBookingDetails(wBookingRefRid);
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult != null) {
                if (!string.IsNullOrEmpty(BookingResultData.wReqAgentCodeIn)) {
                    var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode1 = objDetails.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName1 = objDetails.wLst[0].ChName;
                    }
                }

                if (!string.IsNullOrEmpty(BookingResultData.wDebitAgentCodeIn)) {
                    var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode2 = objDetails.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName2 = objDetails.wLst[0].ChName;
                        additionalExpenseServiceCounter.wDebitAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                    var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wClientRequestedName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                    var objDetails = await __repository.GetAgentAuthList_ByAgentCodeInForPassengerAsync(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbDebitClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wDebitClientAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                    var objDetails = await __repository.GetMUsr_ByIdAsync(new BookingService.GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbStaffReqText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wStaffRequestedName = objDetails.wLst[0].wCName;
                    }
                }
                additionalExpenseServiceCounter.wAccountRequested = AdditionalExpBookingResultData.wReqAgentCodeIn;
                additionalExpenseServiceCounter.wDebitStrCounter = AdditionalExpBookingResultData.wDebitCounterRid.ToString();

                additionalExpenseServiceCounter.wAssistantBooker = AdditionalExpBookingResultData.wAsstBooker;
                additionalExpenseServiceCounter.wAssistantBookerPhn = AdditionalExpBookingResultData.wAssBookerTel;

                additionalExpenseServiceCounter.wDebitAccount = AdditionalExpBookingResultData.wDebitAgentCodeIn;
                additionalExpenseServiceCounter.wClientRequested = AdditionalExpBookingResultData.wReqCustomerRid.ToString();
                additionalExpenseServiceCounter.wDebitClientAccount = AdditionalExpBookingResultData.wDebitCustomerRid.ToString();
                additionalExpenseServiceCounter.wDepartmentRequested = AdditionalExpBookingResultData.wReqDepartment;
                additionalExpenseServiceCounter.wReqStrCounter = AdditionalExpBookingResultData.wReqCounterRid.ToString();
                additionalExpenseServiceCounter.wStaffRequested = AdditionalExpBookingResultData.wReqUserRid.ToString();
                additionalExpenseServiceCounter.wDebitDate = RollsMary.Share.Utils.Now;
                additionalExpenseServiceCounter.wEventCodeRid = AdditionalExpBookingResultData.wEventCodeRid;
                additionalExpenseServiceCounter.wTravePkgRid = AdditionalExpBookingResultData.wTravePkgRid;
                additionalExpenseServiceCounter.wDeptFollwedCd = AdditionalExpBookingResultData.wDeptFollwedCd;
                additionalExpenseServiceCounter.wStaffTelephone = AdditionalExpBookingResultData.wStaffTelephone;
                additionalExpenseServiceCounter.wStaffFollwedRid = AdditionalExpBookingResultData.wStaffFollwedRid;
                additionalExpenseServiceCounter.wOwnerAuthTelephone = AdditionalExpBookingResultData.wOwnerAuthTelephone;
                additionalExpenseServiceCounter.wAsstBookerEmail = AdditionalExpBookingResultData.wAsstBookerEmail;
            }
            return additionalExpenseServiceCounter;
        }

        private async Task<GetBookingRp> GetBookingDetails(long wBookingRid) {
            return await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = wBookingRid, bIp = LoginInfo.wCurrentIp });
        }

        private async void LoadAdditionalExpenseDetails(long wBookingRid) {
            IsBusy = true;
            try {
                if (wBookingRid > 0) {
                    AdditionalExpensesDetails tmpAdditionalExpenseInfo;

                    GetAdditionalExpensesByBookingIdRp _additionalExpenseList = __repository.GetAdditionalExpensesByBookingId(new GetAdditionalExpensesByBookingIdRt() { pwBookingId = wBookingRid, pLangcd = LoginInfo.wUsrSysLang });

                    if (_additionalExpenseList.msg.Equals("OK") && _additionalExpenseList.wRecordCount > 0) {
                        List<AdditionalExpensesDetails> tmpAdditionalExpenseLst = new List<AdditionalExpensesDetails>();
                        if (ucAdditionalExpensesLstVM.AdditionalExpensesList == null) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = new List<AdditionalExpensesDetails>();
                        }
                        foreach (GetAdditionalExpensesByBookingIdResult result in _additionalExpenseList.wLst) {
                            tmpAdditionalExpenseInfo = new AdditionalExpensesDetails();

                            tmpAdditionalExpenseInfo.RowID = result.RowID;

                            tmpAdditionalExpenseInfo.wDebitDate = result.wDebitDate; //DateTime.Now;

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                            tmpAdditionalExpenseInfo.wDebitAccount = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wDebitClient = result.wDebitClient;

                            tmpAdditionalExpenseInfo.PaymentMethodName = result.PaymentMethodName;
                            tmpAdditionalExpenseInfo.wExpenseTypeName = result.wExpenseTypeName;
                            tmpAdditionalExpenseInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                            tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;

                            tmpAdditionalExpenseInfo.wTotalAmt = result.wTotalAmt;
                            //tmpAdditionalExpenseInfo.wOrderNo = result.OrderNo;
                            tmpAdditionalExpenseInfo.wOrderNo = result.wOrderNo;
                            tmpAdditionalExpenseInfo.wBookingId = result.wBookingRid;
                            tmpAdditionalExpenseInfo.wIsUseBlackCard = result.wIsUseBlackCard == 'Y' ? 'Y' : 'N';
                            tmpAdditionalExpenseInfo.wCost = result.wCost;
                            tmpAdditionalExpenseInfo.wCrtBy = result.wCrtBy;
                            tmpAdditionalExpenseInfo.wCrtDt = result.wCrtDt;
                            tmpAdditionalExpenseInfo.wCurrcode = result.wCurrcode;
                            tmpAdditionalExpenseInfo.wCurrencyName = result.wCurrencyName;
                            tmpAdditionalExpenseInfo.wExpAmt = result.wExpAmt;
                            tmpAdditionalExpenseInfo.wExpenseSubtype = result.wExpenseSubtype;
                            tmpAdditionalExpenseInfo.wExpenseType = result.wExpenseType;
                            tmpAdditionalExpenseInfo.wPaymentMethod = result.wPaymentMethod;
                            tmpAdditionalExpenseInfo.wReceiptNo = result.wReceiptNo;
                            tmpAdditionalExpenseInfo.wBookingStatus = result.wBookingStatus;
                            tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;
                            tmpAdditionalExpenseInfo.wUpdBy = result.wUpdBy;
                            tmpAdditionalExpenseInfo.wUpdDt = result.wUpdDt;
                            tmpAdditionalExpenseInfo.wRemarks = result.wRemark;
                            tmpAdditionalExpenseInfo.wSeqNo = result.wSeqNo;
                            tmpAdditionalExpenseInfo.wCreatedByCName = result.wCreatedByCName;
                            tmpAdditionalExpenseInfo.wUpdByCName = result.wUpdByCName;
                            tmpAdditionalExpenseInfo.wAgentCode_Display = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wSpaRid = result.wSpaRid;
                            tmpAdditionalExpenseInfo.wRestaurantRid = result.wRestaurantRid;
                            tmpAdditionalExpenseInfo.wTravelAgencyRid = result.wTravelAgencyRid;
                            if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                                tmpAdditionalExpenseInfo.wCancelReason = result.wCancelReasonCd;
                                tmpAdditionalExpenseInfo.wCancelDt = result.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDt);
                                tmpAdditionalExpenseInfo.wCancelDebitDt = result.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDebitDt);
                                tmpAdditionalExpenseInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                            }

                            tmpAdditionalExpenseInfo.wRefNo = result.wRefNo;
                            tmpAdditionalExpenseInfo.wBookingRefRid = result.wBookingRefRid;
                            if (result.wBookingRefRid > 0) {
                                tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = await GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                            }

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;

                            GeteVoucherRp _eVoucherLst = await __repository.GeteVoucherAsync(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid, bIp = LoginInfo.wCurrentIp });
                            tmpAdditionalExpenseInfo.pVoucherList = Utils.GetVoucherLst(_eVoucherLst);
                            tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                        }

                        if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                        }

                        ShowAddionalExpInProgressMsg();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async Task<bool> SaveBookingRestaurantRestults() {
            try {
                this.IsBusy = true;
                ActionBookingRestaurantRt _rt = new ActionBookingRestaurantRt();
                _rt.pResult = ActionBookingRestaurantResultData;
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAcceptBTM = 'N';
                // set Additional Expenses Lst Data
                if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0)
                    _rt.pResult.pAdditionalExpenses = SetAdditionalExpensesList();

                //_rt.pBookingResult.wAgentCode =
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                SetDefualtValue(_rt);

                //datime 转string 转到WCF 解决时区
                _rt.pResult.pBookingResult.wCancelDate = _rt.pResult.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME) ?? null;
                _rt.pResult.pBookingResult.wDepositDebitDate = _rt.pResult.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pResult.pBookingResult.wCancelDebitDate = _rt.pResult.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pResult.pBookingResult.wDebitDate = _rt.pResult.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pResult.pSetBookingRestaurantResult.wBookingDateTime = _rt.pResult.pSetBookingRestaurantResult.wBookingDt.ToString(ConstantString.STR_DATETIME) ?? null;
                _rt.pResult.pBookingResult.wExpDateTime = _rt.pResult.pBookingResult.wExpDt.ToString(ConstantString.STR_DATETIME) ?? null;

                ActionBookingRestaurantRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingRestaurant(_rt, ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = (long)_rp.wBookingRId;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                    GetDocumentByRefTableRt.pRefRID = (long)_rp.wBookingRId;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    #region Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = (long)_rp.wBookingRId;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();
                    #endregion Booking Related Expenses Transaction
                    if (ActionBookingRestaurantResultData.pBookingResult != null) {
                        ActionBookingRestaurantResultData.pBookingResult.RowID = _rp.wBookingRId.GetValueOrDefault();
                        ActionBookingRestaurantResultData.pBookingResult.wRefNo = _rp.wRefNo;
                    }
                    if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult != null) {
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.RowID = _rp.wBookingRestaurantId.GetValueOrDefault();
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid = _rp.wBookingRId.GetValueOrDefault();
                    }
                    if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult != null && ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus != null)
                        StatusText = GetStatusTextFromCode(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus);
                    if (BookingResultData != null) {
                        BookingResultData.wRefNo = _rp.wRefNo;
                    }

                    GetBookingRp _rp1 = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = ActionBookingRestaurantResultData.pBookingResult.RowID, bIp = LoginInfo.wCurrentIp }));
                    if (_rp1.msg.Equals("OK") && _rp1.wRecordCount > 0) {
                        BookingResultData = _rp1.wLst.FirstOrDefault();
                    }
                    KeepOldObject();
                    await LoadBookingDetailData();
                    LoadAdditionalExpenseDetails(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid);

                    //----------------------------------------------------------
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        __originalBookingStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
                    }

                    // Send SMS
                    //----------------------------------------------------------
                    if (ParamIn.bActionType != ActionType.INSERT) {
                        if (__originalBookingStatus != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus &&
                        (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "C" || ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "RF")) {
                            string _smsTemplateType = "";
                            if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "C")
                                _smsTemplateType = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING;
                            else if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "RF")
                                _smsTemplateType = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING_CANCEL;

                            try {
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsTemplateType,
                                    bRowID = _rp.wBookingRId.GetValueOrDefault(),
                                    bRefNo = "SMS_CRM_RESTAURANTBOOKING",
                                    bGuid = __nonceGuid
                                }, true);

                                __originalBookingStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                        }
                    }
                    //------------------------------------
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }
            return true;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void AdditionalDetailsCmd() {
            if (BookingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
                return;
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, null, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Restaurant";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);

                LoadAdditionalExpenseDetails(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid);
            }
        }

        private bool CheckBookingRestaurantChanges() {
            if (__oldSetBookingRestaurantResult.RowID != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.RowID) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wBookingDt != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wBookingRid != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wDiningArea != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wDiningArea) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wReserveName != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReserveName) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wReservePhoneNo != wReservePhoneNo) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wNoOfPpl != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wNoOfPpl) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wRemark != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wRestaurantRid != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wBookingStatus != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wIsMinCharge != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge) {
                return true;
            } else if (__oldSetBookingRestaurantResult.wMinCharge != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wMinCharge) {
                return true;
            }
            //else if (__oldSetBookingRestaurantResult.wAcceptBTM != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAcceptBTM) {
            //    return true;
            //}
            return false;
        }

        private bool CompareBookingChanges() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__oldBookingResult.wTravePkgRid != _travelPckRid)
                return true;
            else if (__oldBookingResult.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                return true;
            else if (__oldBookingResult.wOtherReason != UCDebitDateVM.wOtherReason)
                return true;
            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (BookingResultData == null || BookingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
                return;
            }

            SetBookingDetailObject();
            setRestaurantBookingDetail();
            Before_CloseCommand();
            base.Run_CloseCommand();

            ModelBase _param = new ModelBase() { bData = ActionBookingRestaurantResultData, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTLIST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingRestaurantDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Restaurant";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid);
        }

        private void EnableRestaurantFieldsForTravelPkg() {
            //UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            UcStrCounterAndAccountVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;
            UCDebitDateVM.IsEnable = true;
        }

        private void getRestaurantSettingDetails(string restaurantName, long rowId) {
            var _ticketCollection = __repository.GetRestaurantSettingByName(new BookingService.GetRestaurantSettingByNameRt() { pRestaurantName = restaurantName, pRowId = rowId, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            GetRestaurantSettingByNameResultData = new GetRestaurantSettingByName_BookingResult();
            if (_ticketCollection.wRecordCount > 0) {
                GetRestaurantSettingByNameResultData = _ticketCollection.wLst.FirstOrDefault();
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid = GetRestaurantSettingByNameResultData.RowID;
            }
        }

        private void getRestaurantSettingDetailsCopy(string restaurantName, long rowId) {
            var _ticketCollection = __repository.GetRestaurantSettingByName(new BookingService.GetRestaurantSettingByNameRt() { pRestaurantName = restaurantName, pRowId = rowId, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            var tempGetRestaurantSettingByNameResultData = new GetRestaurantSettingByName_BookingResult();
            GetRestaurantSettingByNameResultData = tempGetRestaurantSettingByNameResultData;
            if (_ticketCollection.wRecordCount > 0) {
                tempGetRestaurantSettingByNameResultData = _ticketCollection.wLst.FirstOrDefault();
                GetRestaurantSettingByNameResultData.wName = tempGetRestaurantSettingByNameResultData.wName;
                GetRestaurantSettingByNameResultData.wRegion = tempGetRestaurantSettingByNameResultData.wRegion;
                GetRestaurantSettingByNameResultData.wPhone = tempGetRestaurantSettingByNameResultData.wPhone;
                GetRestaurantSettingByNameResultData.wCuisine = tempGetRestaurantSettingByNameResultData.wCuisine;
                GetRestaurantSettingByNameResultData.wIsSign = tempGetRestaurantSettingByNameResultData.wIsSign;
                GetRestaurantSettingByNameResultData.wIsBtm = tempGetRestaurantSettingByNameResultData.wIsBtm;
                GetRestaurantSettingByNameResultData.wAwards = tempGetRestaurantSettingByNameResultData.wAwards;
                GetRestaurantSettingByNameResultData.wAddress = tempGetRestaurantSettingByNameResultData.wAddress;
                GetRestaurantSettingByNameResultData.wWorkHours = tempGetRestaurantSettingByNameResultData.wWorkHours;
                GetRestaurantSettingByNameResultData.RowID = tempGetRestaurantSettingByNameResultData.RowID;
                SelectedRestaurant = GetRestaurantSettingByNameResultData.RowID.ToString();
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid = GetRestaurantSettingByNameResultData.RowID;
            }
        }

        private string GetStatusTextFromCode(string pStatusCode) {
            string statusFullText = pStatusCode;
            if (!string.IsNullOrEmpty(pStatusCode)) {
                Option selectedStatus = RestaurantStatusLst.Where(pbs => pbs.Key.Trim().ToLower().Equals(pStatusCode.Trim().ToLower())).FirstOrDefault();
                if (selectedStatus != null) {
                    statusFullText = selectedStatus.Title;
                }
            }
            return statusFullText;
        }

        private void KeepOldObject() {
            __oldSetBookingRestaurantResult = (GetBookingRestaurantResult)RollsMary.Share.Utils.CloneObject(ActionBookingRestaurantResultData.pSetBookingRestaurantResult);
            __oldBookingResult = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionBookingRestaurantResultData.pBookingResult);
        }

        private async Task LoadBookingDetailData() {
            if (BookingResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                // assign values to service counter user control
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                if ((ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "CL" || ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "RF")) {
                    UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                    UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                    UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                    if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "RF") {
                        wCancelDebitDate = BookingResultData.wCancelDebitDt;
                    }
                }
                //Assign Travel Package Id
                UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }
            }
        }

        private async Task LoadBookingDetailDataCopy(ActionBookingRestaurantSubRt tempActionBookingRestaurantResultDataCopy) {
            if (tempActionBookingRestaurantResultDataCopy.pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                // assign values to service counter user control
                BookingResultData.wDebitCounterRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wDebitCounterRid;
                BookingResultData.wReqCounterRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wReqCounterRid;
                BookingResultData.wReqAgentCodeIn = tempActionBookingRestaurantResultDataCopy.pBookingResult.wReqAgentCodeIn;
                BookingResultData.wDebitAgentCodeIn = tempActionBookingRestaurantResultDataCopy.pBookingResult.wDebitAgentCodeIn;
                BookingResultData.wAsstBooker = tempActionBookingRestaurantResultDataCopy.pBookingResult.wAsstBooker;
                BookingResultData.wAssBookerTel = tempActionBookingRestaurantResultDataCopy.pBookingResult.wAssBookerTel;
                BookingResultData.wReqCustomerRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wReqCustomerRid;
                BookingResultData.wReqDepartment = tempActionBookingRestaurantResultDataCopy.pBookingResult.wReqDepartment;
                BookingResultData.wReqUserRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wReqUserRid;
                BookingResultData.wDebitCustomerRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wDebitCustomerRid;
                BookingResultData.wApprovalAgentCodeIn = tempActionBookingRestaurantResultDataCopy.pBookingResult.wApprovalAgentCodeIn;
                BookingResultData.wAsstBookerEmail = tempActionBookingRestaurantResultDataCopy.pBookingResult.wAsstBookerEmail;
                BookingResultData.wDeptFollwedCd = tempActionBookingRestaurantResultDataCopy.pBookingResult.wDeptFollwedCd;
                BookingResultData.wStaffFollwedRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wStaffFollwedRid;
                BookingResultData.wStaffTelephone = tempActionBookingRestaurantResultDataCopy.pBookingResult.wStaffTelephone;
                BookingResultData.wOwnerAuthTelephone = tempActionBookingRestaurantResultDataCopy.pBookingResult.wOwnerAuthTelephone;
                BookingResultData.wDepositAmt = tempActionBookingRestaurantResultDataCopy.pBookingResult.wDepositAmt;
                BookingResultData.wEventCodeRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wEventCodeRid;
                BookingResultData.wTravePkgRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wTravePkgRid;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
            }
        }

        private async Task LoadBookingDetailsByTravelPackage(ActionBookingTravelPackageRt objTravelPackage) {
            UcStrCounterAndAccountVM.IsEditMode = true;
            await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(objTravelPackage.pBookingResult.wDebitCounterRid,
                objTravelPackage.pBookingResult.wReqCounterRid,
                objTravelPackage.pBookingResult.wReqAgentCodeIn, objTravelPackage.pBookingResult.wDebitAgentCodeIn,
                objTravelPackage.pBookingResult.wAsstBooker, objTravelPackage.pBookingResult.wAssBookerTel,
                objTravelPackage.pBookingResult.wReqCustomerRid, objTravelPackage.pBookingResult.wReqDepartment,
                objTravelPackage.pBookingResult.wReqUserRid,
                objTravelPackage.pBookingResult.wDebitCustomerRid, objTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                objTravelPackage.pBookingResult.wAsstBookerEmail, objTravelPackage.pBookingResult.wDeptFollwedCd, objTravelPackage.pBookingResult.wStaffFollwedRid, objTravelPackage.pBookingResult.wStaffTelephone, objTravelPackage.pBookingResult.wOwnerAuthTelephone);
        }

        private void LoadCancelReasonDropDown() {
            string reasonTypeName = reasonTypeName = "UNQUALIFIED_REASON";
            List<Option> _unQualifiedReasonLst = new List<Option>();
            if (!string.IsNullOrEmpty(RestaurantBookingStatus)) {
                switch (RestaurantBookingStatus.Trim().ToUpper()) {
                    case "UQ":
                        reasonTypeName = "UNQUALIFIED_REASON";
                        break;

                    case "CL":
                    case "RF":
                    case "R":
                        reasonTypeName = "CANCEL_REASON";
                        break;
                }
            }
            _unQualifiedReasonLst.Add(new Option { Title = string.Empty, Key = " " });
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == reasonTypeName).ToList())
                    _unQualifiedReasonLst.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
            }
            UnQualifiedReasonLst = _unQualifiedReasonLst;
        }

        private void LoadDropDownData() {
            RestaurantStatusLst = Helper.Utils.GetLookupList("RESTAURANT_BOOKING_STATUS", true, false);
            DiningAreaLst = Helper.Utils.GetLookupList("DINING_AREA", false);
        }

        private void LoadTravelAgency() {
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsRestaurant == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            TravelAgencyLst = travelAgencyList;
        }

        private void LockUnLockFields(string Status) {
            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction
            if (!string.IsNullOrEmpty(Status)) {
                UpdateGridVisibilityHandler(Status);
                ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
                ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
                ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
                switch (Status.ToUpper()) {
                    case "IN PROGRESS":
                    case "P":
                        SetLockUnlockControlsForInProgress();
                        IsAdditionalEnable = true;
                        break;

                    case "COMPLETED":
                    case "C":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = false; //Requested Agent
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsStaffReqEnable = true; //Staff Requested
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcTravelPackageVM.IsEnable = true;

                        //Booking Details Fields
                        IsBookingRestDetails = false;
                        IsNotCancelled = true;

                        //Booking Date
                        UCDebitDateVM.IsCancelVisible = false;
                        IsAdditionalEnable = true;
                        break;

                    case "CANCELLED":
                    case "CL":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcTravelPackageVM.IsEnable = false;

                        //Booking Details Fields
                        IsBookingRestDetails = false;
                        IsNotCancelled = false;
                        SetControlLockForCancelled();
                        IsAdditionalEnable = true;
                        break;

                    //#needModify#餐廳預訂沒有這個狀態
                    case "REFUNDED":
                    case "RF":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcTravelPackageVM.IsEnable = false;

                        //Booking Details Fields
                        IsBookingRestDetails = false;
                        UCDebitDateVM.IsCancelDebitVisible = true;
                        IsNotCancelled = false;
                        SetControlLockForRefunded();
                        IsAdditionalEnable = true;
                        break;

                    case "UNQUALIFIED":
                    case "UQ":
                        //Service Counter and Account Fields
                        UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true; //Service Counter Requested
                        UcStrCounterAndAccountVM.IsDeptReqEnable = true; //Department Requested
                        UcStrCounterAndAccountVM.IsClientReqEnable = true; //Requested Agent
                        UcStrCounterAndAccountVM.IsAsstBookerEnable = true; //Assistant Booker
                        UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true; //Assistant Booker Phone
                        UcStrCounterAndAccountVM.IsOwnerEnable = true;
                        UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false; //Debit Service Counter
                        UcStrCounterAndAccountVM.IsAccReqEnable = false; //Account Requested
                        UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false; //Debit Account
                        UcStrCounterAndAccountVM.IsDebitClientEnable = false; //Debit Agent
                        UcStrCounterAndAccountVM.IsStaffReqEnable = false; //Staff Requested
                        UcTravelPackageVM.IsEnable = false;

                        //Booking Details Fields
                        IsBookingRestDetails = false;
                        IsNotCancelled = false;
                        SetControlLockForUnqualified();
                        IsAdditionalEnable = true;
                        break;

                    case "DELETE":
                    case "DL":
                        IsucCounterEnable = false;
                        IsBookingEnable = false;
                        IsRestaurantDetailEnable = false;
                        IsAdditionalEnable = false;
                        IsRelatedDocumentEnable = false;
                        IsShowCopy = Visibility.Hidden;
                        break;

                    default:
                        break;
                }
                StatusText = GetStatusTextFromCode(Status);
            }
        }

        private void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails pRecord) {
            AdditionalExpensesDetails result = pRecord;
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt() { bIp = LoginInfo.wCurrentIp };
            ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref ActionAdditionalExpensesResultData);
            VoucherLstData = Utils.LoadVoucherForDelete(result.wBookingRefRid, __repository);
            if (VoucherLstData != null && VoucherLstData.Count > 0) {
                ActionAdditionalExpensesResultData.pVoucherResult = VoucherLstData.ToArray();
            }
            _rt = ActionAdditionalExpensesResultData;
            _rt.bActionType = 'D';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;

            ActionBookingAdditionalExpensesRp _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingId, ActionType.DELETE);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            }
            LoadAdditionalExpenseDetails(result.wBookingRefRid);
            SetAdditionalFee();
        }

        private AdditionalExpensesResult[] SetAdditionalExpensesList() {
            List<AdditionalExpensesResult> additionalExpenseResult = new List<AdditionalExpensesResult>();
            AdditionalExpensesResult objAdditionalExpensesResult;

            if (ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                foreach (AdditionalExpensesDetails result in ucAdditionalExpensesLstVM.AdditionalExpensesList) {
                    objAdditionalExpensesResult = new AdditionalExpensesResult();
                    objAdditionalExpensesResult.SetAdditionalExpenses = new SetAdditionalExpensesResult();

                    objAdditionalExpensesResult.SetAdditionalExpenses.RowID = result.RowID;
                    objAdditionalExpensesResult.SetAdditionalExpenses.PaymentMethodName = result.PaymentMethodName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = result.wBookingId;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRefRid = result.wBookingRefRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCost = result.wCost;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCrtBy = result.wCrtBy;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCrtDt = result.wCrtDt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wCurrcode = result.wCurrcode;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpAmt = result.wExpAmt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseSubtype = result.wExpenseSubtype;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseSubtypeName = result.wExpenseSubtypeName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseType = result.wExpenseType;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wExpenseTypeName = result.wExpenseTypeName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard == 'Y' ? 'Y' : 'N';
                    objAdditionalExpensesResult.SetAdditionalExpenses.wOrderNo = result.wOrderNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wPaymentMethod = result.wPaymentMethod;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wReceiptNo = result.wReceiptNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wRemark = result.wRemarks;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wSeqNo = result.wSeqNo;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingStatus = result.wBookingStatus;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wStatusName = result.wStatusName;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wTotalAmt = result.wTotalAmt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdBy = result.wUpdBy;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdDt = result.wUpdDt;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wSpaRid = result.wSpaRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wRestaurantRid = result.wRestaurantRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wTravelAgencyRid = result.wTravelAgencyRid;
                    if (result.pAdditionalExpensesServiceCounter != null) {
                        objAdditionalExpensesResult.wSetBookingResult = SetBookingDetailsFromAdditionalExpensesServiceCounter(result.pAdditionalExpensesServiceCounter);
                        objAdditionalExpensesResult.wSetBookingResult.wOtherReason = string.Empty;
                        if (objAdditionalExpensesResult.wSetBookingResult.RowID == 0) {
                            if (result.wBookingRefRid == 0) {
                                objAdditionalExpensesResult.wSetBookingResult.RowID = result.RowID;
                            } else {
                                objAdditionalExpensesResult.wSetBookingResult.RowID = result.wBookingRefRid;
                            }
                        }
                        // Set cancel reson and date
                        if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                            objAdditionalExpensesResult.wSetBookingResult.wCancelDt = result.wCancelDt;
                            objAdditionalExpensesResult.wSetBookingResult.wCancelReasonCd = result.wCancelReason;
                            objAdditionalExpensesResult.wSetBookingResult.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                        }
                    }

                    List<SeteVoucherResult> setVoucherList = new List<SeteVoucherResult>();
                    if (result.pVoucherList != null) {
                        foreach (VoucherDetails item in result.pVoucherList) {
                            SeteVoucherResult objVoucher = new SeteVoucherResult();
                            objVoucher.RowID = result.RowID;
                            objVoucher.wVoucherRid = item.wVoucherRid;
                            objVoucher.wVoucherNo = item.wVoucherNo;
                            objVoucher.wVoucherType = item.wVoucherType;
                            objVoucher.wAmount = item.wAmount;
                            objVoucher.wServiceCounterName = item.wServiceCounterName;
                            objVoucher.wServiceCounterRid = item.wServiceCounterRid;
                            objVoucher.wLineGrp = item.wLineGrp;//CurrentLineGrp;
                            objVoucher.wCurrCode = item.wCurrCode;
                            objVoucher.wRemark = item.wRemark;
                            objVoucher.wTicketType = item.wVoucherType;
                            objVoucher.wSeqNo = 1;
                            objVoucher.wStatus = item.wStatus;
                            objVoucher.wCrtDt = item.wCrtDt;
                            objVoucher.wCrtBy = item.wCrtBy;
                            objVoucher.wUpdBy = item.wUpdBy;
                            objVoucher.wUpdDt = item.wUpdDt;
                            if (result != null && result.wBookingRefRid > 0) {
                                objVoucher.wBookingRid = result.wBookingRefRid;
                            }
                            setVoucherList.Add(objVoucher);
                        }
                    }
                    objAdditionalExpensesResult.wSeteVoucherList = setVoucherList.ToArray();
                    additionalExpenseResult.Add(objAdditionalExpensesResult);
                }
            }
            return additionalExpenseResult.ToArray();
        }

        private void SetAdditionalFee() {
            if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult != null) {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAdditionalExp = 0;
                if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAdditionalExp = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
                }
            }
        }

        private BookingService.SetBookingResult SetBookingDetailObject() {
            ActionBookingRestaurantResultData.pBookingResult.wBookingType = "RESTAURANT";

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                ActionBookingRestaurantResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                ActionBookingRestaurantResultData.pBookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            ActionBookingRestaurantResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;

            ActionBookingRestaurantResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            ActionBookingRestaurantResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            ActionBookingRestaurantResultData.pBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                ActionBookingRestaurantResultData.pBookingResult.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                ActionBookingRestaurantResultData.pBookingResult.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            ActionBookingRestaurantResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested))
                ActionBookingRestaurantResultData.pBookingResult.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            else
                ActionBookingRestaurantResultData.pBookingResult.wReqUserRid = 0;

            ActionBookingRestaurantResultData.pBookingResult.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;
            ActionBookingRestaurantResultData.pBookingResult.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;

            ActionBookingRestaurantResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingRestaurantResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
            //ActionBookingRestaurantResultData.pBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionBookingRestaurantResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingRestaurantResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            ActionBookingRestaurantResultData.pBookingResult.wDebitDt = RollsMary.Share.Utils.Now;
            ActionBookingRestaurantResultData.pBookingResult.wExpDt = RollsMary.Share.Utils.Now;

            if (BookingResultData != null && BookingResultData.RowID > 0) {
                ActionBookingRestaurantResultData.pBookingResult.RowID = BookingResultData.RowID;
            }
            if ((ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "CL" || ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "RF")) {
                ActionBookingRestaurantResultData.pBookingResult.wCancelDt = UCDebitDateVM.wCancelDate;
                ActionBookingRestaurantResultData.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                ActionBookingRestaurantResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
            }
            if (string.IsNullOrWhiteSpace(UCDebitDateVM.wOtherReason)) {
                ActionBookingRestaurantResultData.pBookingResult.wOtherReason = string.Empty;
            } else {
                ActionBookingRestaurantResultData.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason;
            }
            if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "RF") {
                ActionBookingRestaurantResultData.pBookingResult.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
            }
            if (BookingResultData != null && BookingResultData.wTravePkgRid > 0) {
                ActionBookingRestaurantResultData.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
            }
            ActionBookingRestaurantResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            ActionBookingRestaurantResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;
            ActionBookingRestaurantResultData.pBookingResult.wUseTravelPkg = ((UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';

            ActionBookingRestaurantResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionBookingRestaurantResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            ActionBookingRestaurantResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionBookingRestaurantResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionBookingRestaurantResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            ActionBookingRestaurantResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;

            return ActionBookingRestaurantResultData.pBookingResult;
        }

        private SetBookingResult SetBookingDetailsFromAdditionalExpensesServiceCounter(AdditionalExpenseServiceCounter pAdditionalExpensesServiceCounter) {
            SetBookingResult wSetBookingResult = new SetBookingResult();
            if (pAdditionalExpensesServiceCounter != null) {
                wSetBookingResult = new SetBookingResult {
                    wAgentCode = pAdditionalExpensesServiceCounter.wAgentCode1,
                    wBookingType = "ADDITIONALEXPENSES",
                    wDebitCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitStrCounter) : 0,
                    wReqCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wReqStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wReqStrCounter) : 0,
                    wReqAgentCodeIn = pAdditionalExpensesServiceCounter.wAccountRequested,
                    wDebitAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wApprovalAgentCodeIn = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wOwnerCode) ? pAdditionalExpensesServiceCounter.wOwnerCode : string.Empty,
                    wReqCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wClientRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wClientRequested) : 0,
                    wDebitCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitClientAccount) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitClientAccount) : 0,
                    wReqDepartment = pAdditionalExpensesServiceCounter.wDepartmentRequested,
                    wReqUserRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wStaffRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wStaffRequested) : 0,
                    wAsstBooker = pAdditionalExpensesServiceCounter.wAssistantBooker,
                    wAssBookerTel = pAdditionalExpensesServiceCounter.wAssistantBookerPhn,
                    wDebitDt = pAdditionalExpensesServiceCounter.wDebitDate != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wDebitDate) : RollsMary.Share.Utils.Now,
                    wExpDt = pAdditionalExpensesServiceCounter.wExpDt != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wExpDt) : RollsMary.Share.Utils.Now,
                    wEventCodeRid = pAdditionalExpensesServiceCounter.wEventCodeRid,
                    wTravePkgRid = pAdditionalExpensesServiceCounter.wTravePkgRid,
                    wDeptFollwedCd = pAdditionalExpensesServiceCounter.wDeptFollwedCd,
                    wStaffFollwedRid = pAdditionalExpensesServiceCounter.wStaffFollwedRid,
                    wStaffTelephone = pAdditionalExpensesServiceCounter.wStaffTelephone,
                    wAsstBookerEmail = pAdditionalExpensesServiceCounter.wAsstBookerEmail,
                    wOwnerAuthTelephone = pAdditionalExpensesServiceCounter.wOwnerAuthTelephone
                };
            }
            return wSetBookingResult;
        }

        private void SetBookingRestaurantActivityLogForDelete(GetBookingRestaurantResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("RESTAURANT BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }

            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "RESTAURANT BOOKING";
            }
        }

        private void SetControlLockForCancelled() {
            UCDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = false;

            IsCancelDebitVisible = false;
        }

        private void SetControlLockForInProgress() {
            //IsBookingDetailExpenseAmtDisable = true;
            //IsBookingDetailCurrencyDisable = true;
        }

        private void SetControlLockForRefunded() {
            UCDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;
            wCancelDebitDate = RollsMary.Share.Utils.Now;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;

            IsCancelDebitVisible = true;
        }

        private void SetControlLockForUnqualified() {
            SetControlLockForCancelled();
            IsCancelDebitVisible = false;
        }

        private void SetLockUnlockControlsForInProgress() {
            //Service Counter Fields
            UcStrCounterAndAccountVM.IsEnable = true;
            UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true;
            UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
            UcStrCounterAndAccountVM.IsAccReqEnable = true;
            UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true;
            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;
            UcStrCounterAndAccountVM.IsDeptReqEnable = true;
            UcStrCounterAndAccountVM.IsStaffReqEnable = true;
            UcStrCounterAndAccountVM.IsOwnerEnable = true;
            UcTravelPackageVM.IsEnable = true;

            //Booking Details Fields
            UcStrCounterAndAccountVM.IsEnable = true;

            //Booking Details Fields
            IsBookingRestDetails = true;
            IsNotCancelled = true;
        }

        private void setRestaurantBookingDetail() {
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark == null ? string.Empty : ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark;
            //ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUpdDt = RollsMary.Share.Utils.Now;
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = RestaurantBookingStatus;
            if (string.IsNullOrWhiteSpace(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wDiningArea)) {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wDiningArea = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReserveName)) {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReserveName = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(wReservePhoneNo)) {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReservePhoneNo = wReservePhoneNo = string.Empty;
            } else {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReservePhoneNo = wReservePhoneNo;
            }
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wCrtBy = base.UpdateUserRid ?? 0;
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wCrtDt = RollsMary.Share.Utils.Now;
            }
            if (string.IsNullOrEmpty(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus))
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = "P";
            if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge == '\0') {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge = 'N';
            }
        }

        private void SetRestaurantBookingDetails(GetBookingRestaurantResult result) {
            if (result != null) {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.RowID = result.RowID;
                //ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = "CL";
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge = result.wIsMinCharge == 'Y' ? 'Y' : 'N';
                //ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAcceptBTM = 'N';

                ActionBookingRestaurantResultData.pBookingResult = new SetBookingResult();
                ActionBookingRestaurantResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionBookingRestaurantResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingRestaurantResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingRestaurantResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "C" && ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList != null && _additionalExpensesList.Count > 0) {
                    if (pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _additionalExpensesList.Count);
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        private void UpdateUIbyBookingStatus() {
            switch (RestaurantBookingStatus) {
                default:
                    SetControlLockForInProgress();
                    break;
            }
        }

        private bool ValidateCommonBookingObject() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (ActionBookingRestaurantResultData?.pSetBookingRestaurantResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = ActionBookingRestaurantResultData?.pSetBookingRestaurantResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wTravelPackage)));
                    return false;
                }
            }
            if (UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.Where(obj => obj.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
                }
            }
            return true;
        }
        private bool ValidateAutoComplete() {
            //要求同事
            if (UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffReqName) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffReqLst.Where(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffReqName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedStaffReq = UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcStrCounterAndAccountVM.StaffReqName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffReqName) && (UcStrCounterAndAccountVM.StaffReqLst == null || UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                    return false;
                }
            }
            //跟進同事
            if (UcStrCounterAndAccountVM.SelectStaffFoll == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && UcStrCounterAndAccountVM.StaffFollLst != null && UcStrCounterAndAccountVM.StaffFollLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffFollLst.Where(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffFollName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectStaffFoll = UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcStrCounterAndAccountVM.StaffFollName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && (UcStrCounterAndAccountVM.StaffFollLst == null || UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                    return false;
                }
            }
            //要求部門
            if (UcStrCounterAndAccountVM.SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst != null && UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.DepartmentName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcStrCounterAndAccountVM.DepartmentName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                    return false;
                }
            }
            //跟進部門
            if (UcStrCounterAndAccountVM.FollowUpDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst != null && UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.FollowUpDeptName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcStrCounterAndAccountVM.FollowUpDeptName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                    return false;
                }
            }
            //扣數服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedDebitStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst != null && UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.DebitStrCounterName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcStrCounterAndAccountVM.DebitStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                    return false;
                }
            }
            //使用服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst != null && UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == UcStrCounterAndAccountVM.RequestedStrCounterName).ToList().Count == 0) {
                        UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcStrCounterAndAccountVM.RequestedStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            //餐廳名稱
            if (SelectedRestaurantName == null) {
                if (!string.IsNullOrWhiteSpace(RestaurantTextName) && RestaurantOPtionLst != null && RestaurantOPtionLst.Count > 0) {
                    if (RestaurantOPtionLst.Where(obj => obj.Title == RestaurantTextName).ToList().Count == 0) {
                        RestaurantTextName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                        return false;
                    } else {
                        SelectedRestaurantName = RestaurantOPtionLst.Where(dl => dl.Title == RestaurantTextName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RestaurantTextName) && (RestaurantOPtionLst == null || RestaurantOPtionLst.Count == 0)) {
                    RestaurantTextName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                    return false;
                }
            }
            //供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && TravelAgencyLst != null && TravelAgencyLst.Count > 0) {
                    if (TravelAgencyLst.Where(obj => obj.Title == SupplierName).ToList().Count == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = TravelAgencyLst.Where(dl => dl.Title == SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SupplierName) && (TravelAgencyLst == null || TravelAgencyLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            return true;
        }

        private bool ValidateRestaurantObject() {
            if (!UCDebitDateVM.ValidateCancelStatus(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus, Lang.wBookingRestaurant)) {
                return false;
            }
            if (ActionBookingRestaurantResultData != null && ActionBookingRestaurantResultData.pSetBookingRestaurantResult != null
                && ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge == 'Y' && ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wMinCharge <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wMinCharge)));
                return false;
            }
            return true;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void NumberValidationTextBox(object sender, TextCompositionEventArgs e) {
            Regex regex = new Regex("[^0-9]+");
            e.Handled = regex.IsMatch(e.Text);
        }

        public void SetDefualtValue(ActionBookingRestaurantRt rt) {
            string tempStatus = ActionBookingRestaurantResultData?.pSetBookingRestaurantResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "RF" || tempStatus == "CL" || tempStatus == "UQ") {
                rt.pResult.pBookingResult.wReqDepartment = (rt.pResult.pBookingResult.wReqDepartment = rt.pResult.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pResult.pBookingResult.wReqDepartment;
                rt.pResult.pSetBookingRestaurantResult.wBookingDt = rt.pResult.pSetBookingRestaurantResult.wBookingDt.ToString("yyyy-MM-dd") == "0001-01-01" ? RollsMary.Share.Utils.Now : rt.pResult.pSetBookingRestaurantResult.wBookingDt;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}