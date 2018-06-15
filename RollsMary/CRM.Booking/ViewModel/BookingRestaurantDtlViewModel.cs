using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Provider;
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
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.PropertyChanged -= UcDebitDateVM_PropertyChanged;
                __ucDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstVM != null) {
                __ucTaskSheetLstVM.PropertyChanged -= UcTaskSheetLstVM_PropertyChanged;
                __ucTaskSheetLstVM.Cleanup();
                __ucTaskSheetLstVM = null;
            }
            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.PropertyChanged -= UcTravelPackageVM_PropertyChanged;
                __ucTravelPackageVM.Cleanup();
            }
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucDocumentLstVM != null)
                __ucDocumentLstVM.PropertyChanged -= UcDocumentLstViewModel_PropertyChanged;

            if (__ucAdditionalExpensesLstVM != null)
                __ucAdditionalExpensesLstVM.PropertyChanged -= UcAdditionalExpensesLstVM_PropertyChanged;

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingRestaurantDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;
        private SetBookingResult __oldBookingResult;
        private GetBookingRestaurantResult __oldSetBookingRestaurantResult;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel() {
                        wOtherExpText = Lang.wAddExp,
                        AddAdditonalExpensesCmd = new RelayCommand(() => AdditionalDetailsCmd()),
                        EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenseDetails(param)),
                        DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenseDetails(param))
                    };
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                }

                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get {
                //Load when using control
                if (__ucBookingRelatedExpTranLstVM == null) {
                    __ucBookingRelatedExpTranLstVM = new UcBookingRelatedExpTranLstViewModel();
                    __ucBookingRelatedExpTranLstVM.PropertyChanged += UcBookingRelatedExpTranLstVM_PropertyChanged;
                }

                return __ucBookingRelatedExpTranLstVM;
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (__ucDebitDateVM == null) {
                    __ucDebitDateVM = new UcDebitDateViewModel();
                    __ucDebitDateVM.PropertyChanged += UcDebitDateVM_PropertyChanged;
                }

                return __ucDebitDateVM;
            }
        }

        private UcDocumentLstViewModel __ucDocumentLstVM;
        public UcDocumentLstViewModel UcDocumentLstVM {
            get {
                if (__ucDocumentLstVM == null) {
                    __ucDocumentLstVM = new UcDocumentLstViewModel();
                    __ucDocumentLstVM.PropertyChanged += UcDocumentLstViewModel_PropertyChanged;
                }

                return __ucDocumentLstVM;
            }
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.IsShowDepositAmt = false;
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

        //UC TaskSheetLst
        private UcTaskSheetLstViewModel __ucTaskSheetLstVM;
        public UcTaskSheetLstViewModel UcTaskSheetLstVM {
            get {
                if (__ucTaskSheetLstVM == null) {
                    __ucTaskSheetLstVM = new UcTaskSheetLstViewModel();
                    __ucTaskSheetLstVM.PropertyChanged += UcTaskSheetLstVM_PropertyChanged;
                }

                return __ucTaskSheetLstVM;
            }
        }

        private UcTravelPackageViewModel __ucTravelPackageVM;
        public UcTravelPackageViewModel UcTravelPackageVM {
            get {
                if (__ucTravelPackageVM == null) {
                    __ucTravelPackageVM = new UcTravelPackageViewModel();
                    __ucTravelPackageVM.PropertyChanged += UcTravelPackageVM_PropertyChanged;
                }
                return __ucTravelPackageVM;
            }
        }

        private ActionBookingRestaurantSubRt __actionBookingRestaurantResultData;
        public ActionBookingRestaurantSubRt ActionBookingRestaurantResultData {
            get { return __actionBookingRestaurantResultData; }
            set { Set(() => ActionBookingRestaurantResultData, ref __actionBookingRestaurantResultData, value); }
        }

        private ActionBookingTravelPackageRt __actionBookingTravelPkgResultData;
        public ActionBookingTravelPackageRt ActionBookingTravelPkgResultData {
            get { return __actionBookingTravelPkgResultData ?? (__actionBookingTravelPkgResultData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }); }
            set { Set(() => ActionBookingTravelPkgResultData, ref __actionBookingTravelPkgResultData, value); }
        }

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return __additionalExpense; }
            set { Set(() => AdditionalExpense, ref __additionalExpense, value); }
        }

        private bool __isBookingRestDetails;
        public bool IsBookingRestDetails {
            get { return __isBookingRestDetails; }
            set { Set(() => IsBookingRestDetails, ref __isBookingRestDetails, value); }
        }

        private bool __isAdditionalEnable;
        public bool IsAdditionalEnable {
            get { return __isAdditionalEnable; }
            set { Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        //#needModify#no more use
        private bool __isCancelDebitVisible;
        public bool IsCancelDebitVisible {
            get { return __isCancelDebitVisible; }
            set { Set(() => IsCancelDebitVisible, ref __isCancelDebitVisible, value); }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set { Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value); }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set { Set(() => IsNotCancelled, ref __isNotCancelled, value); }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return __isRelatedDocumentEnable; }
            set { Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value); }
        }

        private bool __isRestaurantDetailEnable = true;
        public bool IsRestaurantDetailEnable {
            get { return __isRestaurantDetailEnable; }
            set { Set(() => IsRestaurantDetailEnable, ref __isRestaurantDetailEnable, value); }
        }

        private bool __isUcCounterEnable = true;
        public bool IsUcCounterEnable {
            get { return __isUcCounterEnable; }
            set { Set(() => IsUcCounterEnable, ref __isUcCounterEnable, value); }
        }

        private DateTime? __wCancelDebitDate;
        public DateTime? wCancelDebitDate {
            get { return __wCancelDebitDate; }
            set { Set(() => wCancelDebitDate, ref __wCancelDebitDate, value); }
        }

        private GetBookingResult __bookingResultData;
        public GetBookingResult BookingResultData {
            get { return __bookingResultData; }
            set { Set(() => BookingResultData, ref __bookingResultData, value); }
        }

        private GetBookingRestaurantResult __bookingRestaurantResultData;
        private GetBookingRestaurantResult BookingRestaurantResultData {
            get { return __bookingRestaurantResultData; }
            set { Set(() => BookingRestaurantResultData, ref __bookingRestaurantResultData, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetRestaurantSettingByName_BookingResult __getRestaurantSettingByNameResultData;
        public GetRestaurantSettingByName_BookingResult GetRestaurantSettingByNameResultData {
            get { return __getRestaurantSettingByNameResultData; }
            set { Set(() => GetRestaurantSettingByNameResultData, ref __getRestaurantSettingByNameResultData, value); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private List<Option> __unQualifiedReasonLst;
        public List<Option> UnQualifiedReasonLst {
            get { return __unQualifiedReasonLst; }
            set { Set(() => UnQualifiedReasonLst, ref __unQualifiedReasonLst, value); }
        }

        private ObservableCollection<Option> __diningAreaLst;
        public ObservableCollection<Option> DiningAreaLst {
            get { return __diningAreaLst; }
            set {
                Set(() => DiningAreaLst, ref __diningAreaLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private RestaurantSuggestionProvider __restaurantSuggestionProvider;
        public RestaurantSuggestionProvider RestaurantSuggestionProvider {
            get { return __restaurantSuggestionProvider; }
            set { Set(() => RestaurantSuggestionProvider, ref __restaurantSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __allRestaurantLst;

        private ObservableCollection<Option> __restaurantLst;
        public ObservableCollection<Option> RestaurantLst {
            get { return __restaurantLst; }
            set {
                Set(() => RestaurantLst, ref __restaurantLst, value);
                this.RestaurantSuggestionProvider = new RestaurantSuggestionProvider(value);
            }
        }

        private RestaurantSupplierSuggestionProvider __supplierSuggestionProvider;
        public RestaurantSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider; }
            set { Set(() => SupplierSuggestionProvider, ref __supplierSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
                this.SupplierSuggestionProvider = new RestaurantSupplierSuggestionProvider(value);
            }
        }

        private ObservableCollection<Option> __restaurantStatusLst;
        public ObservableCollection<Option> RestaurantStatusLst {
            get { return __restaurantStatusLst; }
            set { Set(() => RestaurantStatusLst, ref __restaurantStatusLst, value); }
        }

        private Option __selectedRestaurant;
        public Option SelectedRestaurant {
            get { return __selectedRestaurant; }
            set {
                Set(() => SelectedRestaurant, ref __selectedRestaurant, value);
                if (value?.Key != null && Convert.ToInt64(value.Key) > 0) {
                    LoadRestaurantSettingDetailsDataCallback(LoadRestaurantSettingDetailsData(Convert.ToInt64(value.Key)));
                    if (GetRestaurantSettingByNameResultData != null)
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid = GetRestaurantSettingByNameResultData.RowID;
                }
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (ActionBookingRestaurantResultData?.pSetBookingRestaurantResult != null && value != null) {
                    ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid = value.Key.TryParse<long>();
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

        private string __statusText;
        public string StatusText {
            get { return __statusText; }
            set { Set(() => StatusText, ref __statusText, value); }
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
            set { Set(() => RestaurantTextName, ref __restaurantTextName, value); }
        }

        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private Visibility __isVisAddMode;
        public Visibility IsVisAddMode {
            get { return __isVisAddMode; }
            set { Set(() => IsVisAddMode, ref __isVisAddMode, value); }
        }

        private Visibility __isShowCopy;
        public Visibility IsShowCopy {
            get { return __isShowCopy; }
            set { Set(() => IsShowCopy, ref __isShowCopy, value); }
        }
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __copyOrder;
        public ICommand CopyOrder {
            get { return __copyOrder ?? (__copyOrder = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingRestaurantDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGRESTAURANTDETAIL;
            ModuleTitle = "BOOKINGRESTAURANTDETAIL";
            TitleName = Lang.typeRESTAURANTBOOKINGLIST_Core;
            LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = LabelExt5 = string.Empty;
            UCDebitDateVM.IsRestaurant = true;

            base.Set_ViewModel();
        }

        public override void Preload() {
            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            ActionBookingRestaurantResultData = new ActionBookingRestaurantSubRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingRestaurantResultData.pBookingResult = new SetBookingResult();
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult = new GetBookingRestaurantResult();
            UCDebitDateVM.UcUpdatedbyVM.IsShow = false;
            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                //工作日誌、不達標【相關訂務】： pBookingRid = ParamIn.bRowID;
                long pBookingRid = ParamIn.bRowID;

                var hasError = await this.LoadData(pBookingRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            if (ParamIn.bPageActionType?.ToString() == "RestaurantTravelPackage") {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    EnableRestaurantFieldsForTravelPkg();
                    IsBookingRestDetails = true;
                    IsNotCancelled = true;
                    if (ParamIn?.bData != null) {
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (ActionBookingTravelPkgResultData != null) {
                            UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            ActionBookingRestaurantResultData.pBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            await LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = DateTime.Now;
                        }
                    }
                    StatusText = GetStatusTextFromCode("P");
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    IsBookingRestDetails = true;
                    IsNotCancelled = true;
                    StatusText = GetStatusTextFromCode("P");
                    ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = DateTime.Now;
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    ////暂时隐藏
                    if (LoginInfo.RoleFunctionList.Any(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY")) {
                        IsShowCopy = Visibility.Visible;
                    }

                    // Load data from the data featched from the database.
                    if (BookingRestaurantResultData != null) {
                        ////Travel Package Id
                        ActionBookingRestaurantResultData.pBookingResult.wTravePkgRid = BookingRestaurantResultData.wTravePkgRid;

                        GetDocumentByRefTableRt.pRefRID = BookingRestaurantResultData.wBookingRid;
                        GetDocumentByRefTableRt.pRefTable = "eBooking";
                        //// Main Booking
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.RowID = BookingRestaurantResultData.RowID;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = BookingRestaurantResultData.wBookingDateTime.TryParse<DateTime>(BookingRestaurantResultData.wBookingDt);
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid = BookingRestaurantResultData.wBookingRid;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wDiningArea = BookingRestaurantResultData.wDiningArea;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReserveName = BookingRestaurantResultData.wReserveName;
                        wReservePhoneNo = BookingRestaurantResultData.wReservePhoneNo;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReservePhoneNo = BookingRestaurantResultData.wReservePhoneNo;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wNoOfPpl = BookingRestaurantResultData.wNoOfPpl;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark = BookingRestaurantResultData.wRemark;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid = BookingRestaurantResultData.wRestaurantRid;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wCrtBy = BookingRestaurantResultData.wCrtBy;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = BookingRestaurantResultData.wBookingStatus;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge = BookingRestaurantResultData.wIsMinCharge;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wMinCharge = BookingRestaurantResultData.wMinCharge;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAdditionalExp = BookingRestaurantResultData.wAdditionalExp;
                        ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid = BookingRestaurantResultData.wTravelAgencyRid;

                        RestaurantBookingStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
                        StatusText = GetStatusTextFromCode(RestaurantBookingStatus);
                        LoadCancelReasonDropDown();

                        this.UpdateUCDebitDateVM();

                        ActionBookingRestaurantResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                        await LoadBookingDetailData();

                        //UC TaskSheetLst
                        IsVisAddMode = Visibility.Visible;
                        TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                        TaskSheetLstRt.pRelatedType = "eBooking";

                    }
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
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
                            if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString());
                            }
                        }
                        //Load 预订资料
                        if (tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult != null) {
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wRestaurantRid;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingDt = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wBookingDt;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReserveName = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wReserveName;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wIsMinCharge = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wIsMinCharge;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wDiningArea = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wDiningArea;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRemark = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wRemark;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wTravelAgencyRid;

                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wNoOfPpl = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wNoOfPpl;
                            wReservePhoneNo = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wReservePhoneNo;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wReservePhoneNo = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wReservePhoneNo;
                            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wMinCharge = tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult.wMinCharge;
                        }
                        //Load 餐厅资料
                        if (tempActionBookingRestaurantResultDataCopy.pSetBookingRestaurantResult?.wRestaurantRid != 0) {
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

            if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid.ToString() != null) {
                var _supplierLst = CRM.Share.Global.OptionLst.TravelAgency.GetRestaurantTravelAgencyLst(true);
                SelectedSupplier = _supplierLst.FirstOrDefault(dl => dl.Key == ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wTravelAgencyRid.ToString());
            }
            if (__allRestaurantLst?.Count > 0 && GetRestaurantSettingByNameResultData?.RowID > 0) {
                SelectedRestaurant = __allRestaurantLst.FirstOrDefault(obj => obj.Key == GetRestaurantSettingByNameResultData.RowID.ToString());
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        /// <summary>
        /// 用于更新擴展Button(e.g.Ext1Command)之前的判斷，某些條件下才更新UpdateActionBarStausButtonHandler
        /// 是從Set_ViewModel提取出來，因為放到Set_ViewModel時，Data還沒Get到，會導致擴展Button一直不可見.
        /// Updated @2017-8-18
        /// </summary>
        protected override void PreCheckUpdateActionBar() {
            if (ActionBookingRestaurantResultData?.pSetBookingRestaurantResult != null) {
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
            UCDebitDateVM.wCancelDate = DateTime.Now.Date;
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

        public override async void Run_DelCommand() {
            try {
                this.IsBusy = true;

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

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingRestaurant(_rt, result.wBookingRid, ActionType.DELETE));

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Restaurant Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Restaurant  Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                SetBookingDetailObject();
                setRestaurantBookingDetail();
                ShowAddionalExpInProgressMsg(true);

                try {
                    this.IsBusy = true;

                    bool isNoError = await SaveBookingRestaurantRestults(base.UpdateUserRid.GetValueOrDefault(0));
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
        }

        public async override void Run_UnqualifiedCommand() {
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

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingDetailObject();
                        this.setRestaurantBookingDetail();

                        // Save Result
                        await this.SaveBookingRestaurantRestults(_result.wUpdBy);
                    }
                }
            }
        }

        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void UcAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private void UcBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }

        private void UcDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = __ucStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }

        private void UcTaskSheetLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;
            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingRestaurantRp _restaurantRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _restaurantRp = LoadBookingRestaurantData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingRestaurantDataCallback(_restaurantRp);

                    // load 上面的數據失敗，不再load其他數據
                    if (!hasError) {
                        GetRestaurantSettingByNameRp _restaurantSettingRp = null;
                        GetAdditionalExpenseByBookingRidRp _addExpRp = null;

                        await Task.Factory.StartNew(() => {
                            Parallel.Invoke(
                                () => _restaurantSettingRp = LoadRestaurantSettingDetailsData(BookingRestaurantResultData.wRestaurantRid),
                                () => _addExpRp = LoadAdditionalExpenseData(pBookingRid));
                        });

                        this.LoadRestaurantSettingDetailsDataCallback(_restaurantSettingRp);
                        this.LoadAdditionalExpenseDataCallback(_addExpRp);

                        this.LoadBookingRelatedExpTran(pBookingRid);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingRestaurant, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRid));
            }

            return hasError;
        }

        private GetBookingRp LoadBookingData(long pBookingRid) {
            var _rt = new GetBookingRt() { pBookingId = pBookingRid, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GetBooking(_rt);
        }

        private bool LoadBookingDataCallback(GetBookingRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingResultData = _rp.wLst.First(); // eBooking Record
                        hasError = false;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }
        private GetBookingRestaurantRp LoadBookingRestaurantData(long pBookingRid) {
            var _rt = new GetBookingRestaurantRt() {
                pBookingRid = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingRestaurant(_rt);
        }
        private bool LoadBookingRestaurantDataCallback(GetBookingRestaurantRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingRestaurantResultData = _rp.wLst.First(); // eBookingAirTicket Record
                        hasError = false;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }
        private GetRestaurantSettingByNameRp LoadRestaurantSettingDetailsData(long rowId) {
            var _rt = new GetRestaurantSettingByNameRt() {
                pRestaurantName = "",
                pRowId = rowId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return rowId <= 0 ? null : __repository.GetRestaurantSettingByName(_rt);
        }
        private void LoadRestaurantSettingDetailsDataCallback(GetRestaurantSettingByNameRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                GetRestaurantSettingByNameResultData = _rp.wLst.First();
            }
        }
        private GetAdditionalExpenseByBookingRidRp LoadAdditionalExpenseData(long pBookingRid) {
            var _rt = new GetAdditionalExpenseByBookingRidRt() {
                pBookingRid = pBookingRid,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetAdditionalExpenseByBookingRid(_rt);
        }
        private async void LoadAdditionalExpenseDataCallback(GetAdditionalExpenseByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();
                foreach (var result in _rp.wLst) {
                    var addExpInfo = new AdditionalExpensesDetails();

                    addExpInfo.RowID = result.RowID;
                    addExpInfo.wDebitDate = result.wDebitDate;
                    addExpInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                    addExpInfo.wDebitAccount = result.wDebitAccount;
                    addExpInfo.wDebitClient = result.wDebitClient;

                    addExpInfo.PaymentMethodName = result.PaymentMethodName;
                    addExpInfo.wExpenseTypeName = result.wExpenseTypeName;
                    addExpInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                    addExpInfo.wStatusName = result.wStatusName;

                    addExpInfo.wTotalAmt = result.wTotalAmt;
                    addExpInfo.wOrderNo = result.wOrderNo;
                    addExpInfo.wBookingId = result.wBookingRid;
                    addExpInfo.wIsUseBlackCard = result.wIsUseBlackCard == 'Y' ? 'Y' : 'N';
                    addExpInfo.wCost = result.wCost;
                    addExpInfo.wCrtBy = result.wCrtBy;
                    addExpInfo.wCrtDt = result.wCrtDt;
                    addExpInfo.wCurrencyName = result.wCurrencyName;
                    addExpInfo.wCurrcode = result.wCurrcode;
                    addExpInfo.wExpAmt = result.wExpAmt;
                    addExpInfo.wExpenseSubtype = result.wExpenseSubtype;
                    addExpInfo.wExpenseType = result.wExpenseType;
                    addExpInfo.wPaymentMethod = result.wPaymentMethod;
                    addExpInfo.wReceiptNo = result.wReceiptNo;
                    addExpInfo.wBookingStatus = result.wBookingStatus;
                    addExpInfo.wStatusName = result.wStatusName;
                    addExpInfo.wUpdBy = result.wUpdBy;
                    addExpInfo.wUpdDt = result.wUpdDt;
                    addExpInfo.wRemarks = result.wRemark;
                    addExpInfo.wSeqNo = result.wSeqNo;
                    addExpInfo.wAgentCode_Display = result.wDebitAccount;

                    addExpInfo.wCreatedByCName = result.wCreatedByCName;
                    addExpInfo.wUpdByCName = result.wUpdByCName;
                    addExpInfo.wSpaRid = result.wSpaRid;
                    addExpInfo.wRestaurantRid = result.wRestaurantRid;
                    addExpInfo.wTravelAgencyRid = result.wTravelAgencyRid;
                    addExpInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                    if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                        addExpInfo.wCancelReason = result.wCancelReasonCd;
                        addExpInfo.wCancelDt = result.wCancelDt.GetValueOrDefault(DateTime.MinValue);
                        addExpInfo.wCancelDebitDt = result.wCancelDebitDt.GetValueOrDefault(DateTime.MinValue);
                    }

                    addExpInfo.wRefNo = result.wRefNo;
                    addExpInfo.wBookingRefRid = result.wBookingRefRid;
                    addExpInfo.pAdditionalExpensesServiceCounter = await this.LoadAdditionalExpenseServiceCounterData(result.wBookingRefRid);
                    addExpInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;
                    addExpInfo.pVoucherList = Utils.GetVoucherLst(await Task.Factory.StartNew(() => this.LoadVoucherData(addExpInfo.wBookingRefRid)));
                    addExpLst.Add(addExpInfo);
                }
                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            SetAdditionalFee();
            ShowAddionalExpInProgressMsg();
        }
        private async Task<AdditionalExpenseServiceCounter> LoadAdditionalExpenseServiceCounterData(long pBookingRefRid) {
            var additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();
            if (pBookingRefRid > 0) {
                var _rp = await Task.Factory.StartNew(() => this.LoadBookingData(pBookingRefRid));

                GetBookingResult bookingResult = null;
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    bookingResult = _rp.wLst.First();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

                if (bookingResult != null) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp _reqAgentRp = null;
                    GetAgentAuthList_ByAgentCodeInForPassengerRp _debitAgentRp = null;
                    GetAgentAuthList_ByAgentCodeInForPassengerRp _reqCustomerRp = null;
                    GetAgentAuthList_ByAgentCodeInForPassengerRp _debitCustomerRp = null;
                    GetMUsr_ByIdRp _mUsrRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _reqAgentRp = this.LoadAgentAuthData(bookingResult.wReqAgentCodeIn),
                            () => _debitAgentRp = this.LoadAgentAuthData(bookingResult.wDebitAgentCodeIn),
                            () => _reqCustomerRp = bookingResult.wReqCustomerRid <= 0 ? null : this.LoadAgentAuthData(bookingResult.wReqCustomerRid.ToString()),
                            () => _debitCustomerRp = bookingResult.wDebitCustomerRid <= 0 ? null : this.LoadAgentAuthData(bookingResult.wDebitCustomerRid.ToString()),
                            () => _mUsrRp = bookingResult.wReqUserRid <= 0 ? null : __repository.GetMUsr_ById(new GetMUsr_ByIdRt() { pRowId = bookingResult.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }));
                    });

                    if (_reqAgentRp?.msg == "OK" && _reqAgentRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode1 = _reqAgentRp.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName1 = _reqAgentRp.wLst[0].ChName;
                    }

                    if (_debitAgentRp?.msg == "OK" && _debitAgentRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode2 = _debitAgentRp.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName2 = _debitAgentRp.wLst[0].ChName;
                        additionalExpenseServiceCounter.wDebitAccountName = _debitAgentRp.wLst[0].wCName;
                    }

                    if (_reqCustomerRp?.msg == "OK" && _reqCustomerRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wClientRequestedName = _reqCustomerRp.wLst[0].wCName;
                    }

                    if (_debitCustomerRp?.msg == "OK" && _debitCustomerRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wDebitClientAccountName = _debitCustomerRp.wLst[0].wCName;
                    }

                    if (_mUsrRp?.msg == "OK" && _mUsrRp.wLst?.Length > 0) {
                        additionalExpenseServiceCounter.wStaffRequestedName = _mUsrRp.wLst[0].wCName;
                    }

                    additionalExpenseServiceCounter.wAccountRequested = bookingResult.wReqAgentCodeIn;
                    additionalExpenseServiceCounter.wDebitStrCounter = bookingResult.wDebitCounterRid.ToString();

                    additionalExpenseServiceCounter.wAssistantBooker = bookingResult.wAsstBooker;
                    additionalExpenseServiceCounter.wAssistantBookerPhn = bookingResult.wAssBookerTel;

                    additionalExpenseServiceCounter.wDebitAccount = bookingResult.wDebitAgentCodeIn;
                    additionalExpenseServiceCounter.wClientRequested = bookingResult.wReqCustomerRid.ToString();
                    additionalExpenseServiceCounter.wDebitClientAccount = bookingResult.wDebitCustomerRid.ToString();
                    additionalExpenseServiceCounter.wDepartmentRequested = bookingResult.wReqDepartment;
                    additionalExpenseServiceCounter.wReqStrCounter = bookingResult.wReqCounterRid.ToString();
                    additionalExpenseServiceCounter.wStaffRequested = bookingResult.wReqUserRid.ToString();
                    additionalExpenseServiceCounter.wDebitDate = DateTime.Now.Date;
                    additionalExpenseServiceCounter.wExpDt = bookingResult.wExpDt;
                    additionalExpenseServiceCounter.wDeptFollwedCd = bookingResult.wDeptFollwedCd;
                    additionalExpenseServiceCounter.wStaffTelephone = bookingResult.wStaffTelephone;
                    additionalExpenseServiceCounter.wStaffFollwedRid = bookingResult.wStaffFollwedRid;
                    additionalExpenseServiceCounter.wOwnerAuthTelephone = bookingResult.wOwnerAuthTelephone;
                    additionalExpenseServiceCounter.wAsstBookerEmail = bookingResult.wAsstBookerEmail;
                    additionalExpenseServiceCounter.wEventCodeRid = bookingResult.wEventCodeRid;
                    additionalExpenseServiceCounter.wTravePkgRid = bookingResult.wTravePkgRid;
                }
            }

            return additionalExpenseServiceCounter;
        }
        private GetAgentAuthList_ByAgentCodeInForPassengerRp LoadAgentAuthData(string pAgentCodeIn) {
            var _rt = new GetAgentAuthList_ByAgentCodeInForPassengerRt() {
                pAgentCodeIn = pAgentCodeIn,
                pwType = string.Empty,
                pwStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : __repository.GetAgentAuthList_ByAgentCodeInForPassenger(_rt);
        }
        private GeteVoucherRp LoadVoucherData(long pBookingRid) {
            var _rt = new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GeteVoucher(_rt);
        }
        private void LoadBookingRelatedExpTran(long pBookingRid) {
            UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
            UcBookingRelatedExpTranVM.Status = 'A';
            UcBookingRelatedExpTranVM.LoadData();
        }

        private async Task<bool> SaveBookingRestaurantRestults(long pUpdBy) {

            // 如果沒有經手人，拋出異常
            if (pUpdBy <= 0)
                throw new ArgumentException(Lang.global_msgMissActionCode);

            ActionBookingRestaurantRt _rt = new ActionBookingRestaurantRt();
            _rt.pResult = ActionBookingRestaurantResultData;
            ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAcceptBTM = 'N';
            // set Additional Expenses Lst Data
            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0)
                _rt.pResult.pAdditionalExpenses = SetAdditionalExpensesList(pUpdBy);

            //_rt.pBookingResult.wAgentCode =
            _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;

            SetDefualtValue(_rt);

            //datime 转string 转到WCF 解决时区
            _rt.pResult.pBookingResult.wCancelDate = _rt.pResult.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME);
            _rt.pResult.pBookingResult.wDepositDebitDate = _rt.pResult.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);
            _rt.pResult.pBookingResult.wCancelDebitDate = _rt.pResult.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE);
            _rt.pResult.pBookingResult.wDebitDate = _rt.pResult.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE);
            _rt.pResult.pSetBookingRestaurantResult.wBookingDateTime = _rt.pResult.pSetBookingRestaurantResult.wBookingDt.ToString(ConstantString.STR_DATETIME);
            _rt.pResult.pBookingResult.wExpDateTime = _rt.pResult.pBookingResult.wExpDt.ToString(ConstantString.STR_DATETIME);

            _rt.pResult.pBookingResult.wUpdBy = pUpdBy;
            _rt.pResult.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            _rt.pResult.pSetBookingRestaurantResult.wUpdBy = pUpdBy;
            _rt.pResult.pSetBookingRestaurantResult.wUpdDt = RollsMary.Share.Utils.Now;

            var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingRestaurant(_rt, ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid, ParamIn.bActionType));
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
                #endregion

                if (ActionBookingRestaurantResultData.pBookingResult != null) {
                    ActionBookingRestaurantResultData.pBookingResult.RowID = _rp.wBookingRId.GetValueOrDefault();
                    ActionBookingRestaurantResultData.pBookingResult.wRefNo = _rp.wRefNo;
                }

                if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult != null) {
                    ActionBookingRestaurantResultData.pSetBookingRestaurantResult.RowID = _rp.wBookingRestaurantId.GetValueOrDefault();
                    ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid = _rp.wBookingRId.GetValueOrDefault();
                }

                if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult?.wBookingStatus != null)
                    StatusText = GetStatusTextFromCode(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus);

                #region Update BookingDetail
                GetBookingRp _bookingRp = null;
                GetBookingRestaurantRp _restaurantRp = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _bookingRp = LoadBookingData(_rp.wBookingRId.GetValueOrDefault(0)),
                        () => _restaurantRp = LoadBookingRestaurantData(_rp.wBookingRId.GetValueOrDefault(0)));
                });

                this.LoadBookingDataCallback(_bookingRp);
                this.LoadBookingRestaurantDataCallback(_restaurantRp);

                this.UpdateUCDebitDateVM();
                #endregion


                KeepOldObject();
                await LoadBookingDetailData();
                this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(_rp.wBookingRId.GetValueOrDefault(0)));
                //----------------------------------------------------------
                if (ParamIn.bActionType == ActionType.INSERT) {
                    ParamIn.bActionType = ActionType.UPDATE;
                    __originalBookingStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus;
                }

                // Send SMS
                //----------------------------------------------------------
                if (ParamIn.bActionType != ActionType.INSERT) {
                    if (__originalBookingStatus != ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus &&
                    (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "C" || (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "CL" && __originalBookingStatus == "C"))) {
                        string _smsTemplateType = "";
                        if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "C")
                            _smsTemplateType = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING;
                        else if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "CL")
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

            return true;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        //更新经手人
        private void UpdateUCDebitDateVM() {
            UCDebitDateVM.Status = BookingRestaurantResultData.wBookingStatus;
            UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingRestaurantResultData.wUpdByCName;
            UCDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingRestaurantResultData.wUpdDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingRestaurantResultData.wCrtDt;
            UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingRestaurantResultData.wCreatedByCName;
            UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
        }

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

                this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid));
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
            this.LoadAdditionalExpenseDataCallback(LoadAdditionalExpenseData(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid));
        }

        private void EnableRestaurantFieldsForTravelPkg() {
            UcStrCounterAndAccountVM.IsUpdate = false;

            UcStrCounterAndAccountVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;
            UCDebitDateVM.IsEnable = true;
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
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wRestaurantRid = GetRestaurantSettingByNameResultData.RowID;
            }
        }

        private string GetStatusTextFromCode(string pStatusCode) {
            string statusFullText = pStatusCode;
            if (!string.IsNullOrEmpty(pStatusCode)) {
                Option selectedStatus = RestaurantStatusLst.FirstOrDefault(pbs => pbs.Key.Trim().ToLower() == pStatusCode.Trim().ToLower());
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
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    BookingResultData.wDebitCounterRid,
                    BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn,
                    BookingResultData.wDebitAgentCodeIn,
                    BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid,
                    BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid,
                    BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wCoordinator,
                    BookingResultData.wIsUser,
                    BookingResultData.wUser,
                    BookingResultData.wAsstBookerEmail,
                    BookingResultData.wDeptFollwedCd,
                    BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone,
                    BookingResultData.wOwnerAuthTelephone,
                    BookingResultData.wDepositAmt);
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
                if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString());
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
                BookingResultData.wDepositAmt = 0;
                BookingResultData.wEventCodeRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wEventCodeRid;
                BookingResultData.wTravePkgRid = tempActionBookingRestaurantResultDataCopy.pBookingResult.wTravePkgRid;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wCoordinator, BookingResultData.wIsUser, BookingResultData.wUser,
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
                objTravelPackage.pBookingResult.wCoordinator, objTravelPackage.pBookingResult.wIsUser, objTravelPackage.pBookingResult.wUser,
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
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == reasonTypeName))
                    _unQualifiedReasonLst.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
            }
            UnQualifiedReasonLst = _unQualifiedReasonLst;
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _restaurantStatusLst = null;
                ObservableCollection<Option> _diningAreaLst = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<Option> _restaurantLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _restaurantStatusLst = Utils.GetLookupList("RESTAURANT_BOOKING_STATUS", true, false),
                        () => _diningAreaLst = Utils.GetLookupList("DINING_AREA", false),
                        () => _travelAgencyList = LoadTravelAgency(),
                        () => _restaurantLst = LoadRestaurantList());
                });

                RestaurantStatusLst = _restaurantStatusLst;
                DiningAreaLst = _diningAreaLst;
                TravelAgencyLst = _travelAgencyList;
                RestaurantLst = _restaurantLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingRestaurant, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgency.GetRestaurantTravelAgencyLst(false);
        }

        private ObservableCollection<Option> LoadRestaurantList() {
            var restaurantLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            __allRestaurantLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };

            var _rt = new GetRestaurantSettingsRt() {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pStatus = "",
                pLangCd = LoginInfo.wUsrSysLang,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetRestaurantSetting(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                restaurantLst.AddRange(_rp.wLst.Where(obj => obj.wStatus == "A").Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }));
                __allRestaurantLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }));
            }

            return restaurantLst;
        }

        private void LockUnLockFields(string Status) {
            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction
            if (!string.IsNullOrEmpty(Status)) {
                UpdateGridVisibilityHandler(Status);
                UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
                UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
                UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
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
                        IsUcCounterEnable = false;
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

        private async void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails result) {
            var _rt = new ActionBookingAdditionalExpensesRt();

            Utils.SetAdditionalExpensesDetailsForDelete(result, ref _rt);
            _rt.pBookingResult.wBookingStatus = "DL";
            _rt.bActionType = 'D';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = __nonceGuid;
            _rt.bIp = LoginInfo.wCurrentIp;

            var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            } else {
                this.LoadAdditionalExpenseDataCallback(await Task.Factory.StartNew(() => LoadAdditionalExpenseData(ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingRid)));
            }
        }

        private AdditionalExpensesResult[] SetAdditionalExpensesList(long pUpdBy) {
            List<AdditionalExpensesResult> additionalExpenseResult = new List<AdditionalExpensesResult>();
            AdditionalExpensesResult objAdditionalExpensesResult;

            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                foreach (var result in UcAdditionalExpensesLstVM.AdditionalExpensesList) {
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdBy = pUpdBy;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wUpdDt = RollsMary.Share.Utils.Now;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wSpaRid = result.wSpaRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wRestaurantRid = result.wRestaurantRid;
                    objAdditionalExpensesResult.SetAdditionalExpenses.wTravelAgencyRid = result.wTravelAgencyRid;
                    if (result.pAdditionalExpensesServiceCounter != null) {
                        objAdditionalExpensesResult.wSetBookingResult = SetBookingDetailsFromAdditionalExpensesServiceCounter(result.pAdditionalExpensesServiceCounter);
                        objAdditionalExpensesResult.wSetBookingResult.wOtherReason = string.Empty;
                        objAdditionalExpensesResult.wSetBookingResult.wBookingStatus = result.wBookingStatus;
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
                            objVoucher.wUpdBy = pUpdBy;
                            objVoucher.wUpdDt = RollsMary.Share.Utils.Now;
                            if (result?.wBookingRefRid > 0) {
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
                if (UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count > 0) {
                    var _additionalExpensesLst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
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
            ActionBookingRestaurantResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingRestaurantResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            ActionBookingRestaurantResultData.pBookingResult.wDebitDt = DateTime.Now.Date;
            ActionBookingRestaurantResultData.pBookingResult.wExpDt = DateTime.Now;

            if (BookingResultData?.RowID > 0) {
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
            if (BookingResultData?.wTravePkgRid > 0) {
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
            ActionBookingRestaurantResultData.pBookingResult.wBookingStatus = ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus ?? "P";
            ActionBookingRestaurantResultData.pBookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            ActionBookingRestaurantResultData.pBookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            ActionBookingRestaurantResultData.pBookingResult.wUser = UcStrCounterAndAccountVM.wUser;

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
                    wDebitDt = pAdditionalExpensesServiceCounter.wDebitDate != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wDebitDate) : DateTime.Now.Date,
                    wExpDt = pAdditionalExpensesServiceCounter.wExpDt != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wExpDt) : DateTime.Now,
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
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper() == "RESTAURANT BOOKING") {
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
            UCDebitDateVM.wCancelDate = DateTime.Now;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = false;

            IsCancelDebitVisible = false;
        }

        private void SetControlLockForInProgress() {
            //IsBookingDetailExpenseAmtDisable = true;
            //IsBookingDetailCurrencyDisable = true;
        }

        private void SetControlLockForRefunded() {
            UCDebitDateVM.wCancelDate = DateTime.Now;
            wCancelDebitDate = DateTime.Now;
            UCDebitDateVM.IsCancelVisible = true;
            UCDebitDateVM.IsCancelDebitVisible = true;

            IsCancelDebitVisible = true;
        }

        private void SetControlLockForUnqualified() {
            //SetControlLockForCancelled();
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
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wAcceptBTM = 'N';

                ActionBookingRestaurantResultData.pBookingResult = new SetBookingResult();
                ActionBookingRestaurantResultData.pBookingResult.RowID = result.wBookingRid;
                ActionBookingRestaurantResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingRestaurantResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingRestaurantResultData.pBookingResult.wBookingStatus = "DL";
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                List<AdditionalExpensesDetails> _additionalExpensesList = UcAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_additionalExpensesList?.Count > 0) {
                    if (ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus == "C" && pDisplayMsg)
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
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wCoordinator)));
                return false;
            } else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wUser)));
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
                    if (UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()) == null) {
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
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffReqName) && UcStrCounterAndAccountVM.StaffReqLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffReqLst.Count(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffReqName) == 0) {
                        UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedStaffReq = UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().FirstOrDefault(obj => obj.Title == UcStrCounterAndAccountVM.StaffReqName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffReqName) && (UcStrCounterAndAccountVM.StaffReqLst == null || UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                    return false;
                }
            }
            //跟進同事
            if (UcStrCounterAndAccountVM.SelectStaffFoll == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && UcStrCounterAndAccountVM.StaffFollLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffFollLst.Count(obj => obj.wCName + obj.Ename == UcStrCounterAndAccountVM.StaffFollName) == 0) {
                        UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectStaffFoll = UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().FirstOrDefault(obj => obj.Title == UcStrCounterAndAccountVM.StaffFollName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && (UcStrCounterAndAccountVM.StaffFollLst == null || UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
                    UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                    return false;
                }
            }
            //要求部門
            if (UcStrCounterAndAccountVM.SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.DepartmentName) == 0) {
                        UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst.FirstOrDefault(w => w.Title == UcStrCounterAndAccountVM.DepartmentName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                    return false;
                }
            }
            //跟進部門
            if (UcStrCounterAndAccountVM.FollowUpDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.FollowUpDeptName) == 0) {
                        UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst.FirstOrDefault(w => w.Title == UcStrCounterAndAccountVM.FollowUpDeptName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                    return false;
                }
            }
            //扣數服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedDebitStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.DebitStrCounterName) == 0) {
                        UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(dl => dl.Title == UcStrCounterAndAccountVM.DebitStrCounterName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                    return false;
                }
            }
            //使用服務櫃檯
            if (UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && UcStrCounterAndAccountVM.ServiceCountLst?.Count > 0) {
                    if (UcStrCounterAndAccountVM.ServiceCountLst.Count(obj => obj.Title == UcStrCounterAndAccountVM.RequestedStrCounterName) == 0) {
                        UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                        return false;
                    } else {
                        UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(dl => dl.Title == UcStrCounterAndAccountVM.RequestedStrCounterName);
                    }
                } else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            //餐廳名稱
            if (SelectedRestaurant == null) {
                if (!string.IsNullOrWhiteSpace(RestaurantTextName) && RestaurantLst?.Count > 0) {
                    if (RestaurantLst.Count(obj => obj.Title == RestaurantTextName) == 0) {
                        RestaurantTextName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                        return false;
                    } else {
                        SelectedRestaurant = RestaurantLst.FirstOrDefault(dl => dl.Title == RestaurantTextName);
                    }
                } else if (!string.IsNullOrWhiteSpace(RestaurantTextName) && (RestaurantLst == null || RestaurantLst.Count == 0)) {
                    RestaurantTextName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                    return false;
                }
            }
            //供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && TravelAgencyLst?.Count > 0) {
                    if (TravelAgencyLst.Count(obj => obj.Title == SupplierName) == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        SelectedSupplier = TravelAgencyLst.FirstOrDefault(dl => dl.Title == SupplierName);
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
            if (ActionBookingRestaurantResultData?.pSetBookingRestaurantResult != null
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