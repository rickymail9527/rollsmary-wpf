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
using RollsMary.Share.Helper;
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
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingAirTicketDataCallback，其他地方禁止设置此值 

        private IBookingRepository __repository;

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private GetBookingResult __oldBookingResult;
        private GetBookingRestaurantByBookingRidResult __oldBookingRestaurantResult;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel() {
                        wOtherExpText = Lang.wAddExp,
                        AddAdditonalExpensesCmd = new RelayCommand(AddAdditionalExpense),
                        EditAdditionalExpCmd = new RelayCommand<AdditionalExpensesDetails>(EditAdditionalExpense),
                        DeleteAdditionalExpCmd = new RelayCommand<AdditionalExpensesDetails>(DeleteAdditionalExpense)
                    };
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                }

                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
                //Load when using control
                if (__ucDebitDateVM == null) {
                    __ucDebitDateVM = new UcDebitDateViewModel() { IsRestaurant = true };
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

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingRestaurantByBookingRidResult __bookingRestaurantResult;
        public GetBookingRestaurantByBookingRidResult BookingRestaurantResult {
            get { return __bookingRestaurantResult ?? (__bookingRestaurantResult = new GetBookingRestaurantByBookingRidResult()); }
            set { Set(() => BookingRestaurantResult, ref __bookingRestaurantResult, value); }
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

        private bool __isBookingRestaurantEnable = true;
        public bool IsBookingRestaurantEnable {
            get { return __isBookingRestaurantEnable; }
            set { Set(() => IsBookingRestaurantEnable, ref __isBookingRestaurantEnable, value); }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set { Set(() => IsNotCancelled, ref __isNotCancelled, value); }
        }

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetRestaurantSettingByName_BookingResult __restaurantSettingResult;
        public GetRestaurantSettingByName_BookingResult RestaurantSettingResult {
            get { return __restaurantSettingResult; }
            set { Set(() => RestaurantSettingResult, ref __restaurantSettingResult, value); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private ObservableCollection<Option> __diningAreaLst;
        public ObservableCollection<Option> DiningAreaLst {
            get { return __diningAreaLst; }
            set { Set(() => DiningAreaLst, ref __diningAreaLst, value); }
        }

        private RestaurantSuggestionProvider __restaurantSuggestionProvider;
        public RestaurantSuggestionProvider RestaurantSuggestionProvider {
            get { return __restaurantSuggestionProvider; }
            private set { Set(() => RestaurantSuggestionProvider, ref __restaurantSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __restaurantLst;
        public ObservableCollection<Option> RestaurantLst {
            get { return __restaurantLst; }
            set {
                Set(() => RestaurantLst, ref __restaurantLst, value);
                this.RestaurantSuggestionProvider = new RestaurantSuggestionProvider(value?.Where(item => item.IsEnabled));
            }
        }

        private RestaurantSupplierSuggestionProvider __supplierSuggestionProvider;
        public RestaurantSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider; }
            private set { Set(() => SupplierSuggestionProvider, ref __supplierSuggestionProvider, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return __travelAgencyLst; }
            set {
                Set(() => TravelAgencyLst, ref __travelAgencyLst, value);
                this.SupplierSuggestionProvider = new RestaurantSupplierSuggestionProvider(value?.Where(item => item.IsEnabled));
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private Option __selectedRestaurant;
        public Option SelectedRestaurant {
            get { return __selectedRestaurant; }
            set {
                Set(() => SelectedRestaurant, ref __selectedRestaurant, value);
                if (value?.Key.TryParse<long>() > 0) {

                    LoadRestaurantSettingDetailsDataCallback(LoadRestaurantSettingDetailsData(Convert.ToInt64(value.Key)));

                    BookingRestaurantResult.wRestaurantRid = RestaurantSettingResult == null ? 0 : RestaurantSettingResult.RowID;
                }
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                BookingRestaurantResult.wTravelAgencyRid = value == null ? 0 : value.Key.TryParse<long>();
            }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set { Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value); }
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
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand(CopyBooking)); }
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

            base.Set_ViewModel();
        }

        public override void Preload() {
            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            BookingResult = new GetBookingResult();
            BookingRestaurantResult = new GetBookingRestaurantByBookingRidResult() { wBookingStatus = "P" };

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Collapsed;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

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

            if (ParamIn.bActionType == ActionType.INSERT && ParamIn.bPageActionType?.ToString() == "RestaurantTravelPackage") {
                EnableRestaurantFieldsForTravelPkg();
                IsNotCancelled = true;

                var _actionBookingTravelPkgResult = (ParamIn?.bData as ActionBookingTravelPkgRt);
                if (_actionBookingTravelPkgResult != null) {
                    UcTravelPackageVM.wTravePkgRid = _actionBookingTravelPkgResult.pBookingTravelPkgResult.RowID.ToString();
                    BookingResult.wTravePkgRid = _actionBookingTravelPkgResult.pBookingTravelPkgResult.RowID;
                    await LoadBookingDataByTravelPkg(_actionBookingTravelPkgResult.pBookingResult);
                }

                BookingRestaurantResult.wBookingDt = DateTime.Now;
                BookingRestaurantResult.wCurrCode = "MOP";

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsNotCancelled = true;
                BookingRestaurantResult.wBookingDt = DateTime.Now;
                UcStrCounterAndAccountVM.IsUser = true;
                BookingRestaurantResult.wCurrCode = "MOP";

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                wReservePhoneNo = BookingRestaurantResult.wReservePhoneNo;
                BookingRestaurantResult.wBookingDt = BookingRestaurantResult.wBookingDateTime.TryParse<DateTime>(BookingRestaurantResult.wBookingDt);

                this.UpdateUCDebitDateVM();
                await UpdateBookingDData();

                GetDocumentByRefTableRt.pRefRID = BookingRestaurantResult.wBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                TaskSheetLstRt.pRelatedRid = BookingRestaurantResult.wBookingRid;
                TaskSheetLstRt.pRelatedType = "eBooking";

            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                IsNotCancelled = true;
                BookingResult = new GetBookingResult();
                var _copyActionBookingRestaurantResult = (ParamIn.bData as ActionBookingRestaurantRt);
                if (_copyActionBookingRestaurantResult != null) {
                    SetBookingResult _bookingResult = _copyActionBookingRestaurantResult.pBookingResult;
                    GetBookingRestaurantResult _bookingRestaurantResult = _copyActionBookingRestaurantResult.pBookingRestaurantResult;

                    //Load 场馆及户口
                    await UpdateBookingDataByCopy(_bookingResult);

                    //Load 旅游套票
                    if (_bookingResult != null) {
                        UcTravelPackageVM.IsUseTravelPackage = _bookingResult.wUseTravelPkg == 'Y' ? true : false;
                        UcTravelPackageVM.wTravePkgRid = _bookingResult.wTravePkgRid.ToString();
                        UcTravelPackageVM.wEventCodeRid = _bookingResult.wEventCodeRid;
                        if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                            UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());
                        }
                    }

                    //Load 预订资料
                    if (_bookingRestaurantResult != null) {
                        BookingRestaurantResult.wRestaurantRid = _bookingRestaurantResult.wRestaurantRid;
                        BookingRestaurantResult.wBookingDt = _bookingRestaurantResult.wBookingDt;
                        BookingRestaurantResult.wReserveName = _bookingRestaurantResult.wReserveName;
                        BookingRestaurantResult.wIsMinCharge = _bookingRestaurantResult.wIsMinCharge;
                        BookingRestaurantResult.wDiningArea = _bookingRestaurantResult.wDiningArea;
                        BookingRestaurantResult.wRemark = _bookingRestaurantResult.wRemark;
                        BookingRestaurantResult.wTravelAgencyRid = _bookingRestaurantResult.wTravelAgencyRid;
                        BookingRestaurantResult.wNoOfPpl = _bookingRestaurantResult.wNoOfPpl;
                        BookingRestaurantResult.wReservePhoneNo = _bookingRestaurantResult.wReservePhoneNo;
                        BookingRestaurantResult.wMinCharge = _bookingRestaurantResult.wMinCharge;
                        BookingRestaurantResult.wCurrCode = _bookingRestaurantResult.wCurrCode;

                        wReservePhoneNo = _bookingRestaurantResult.wReservePhoneNo;

                        this.LoadRestaurantSettingDetailsDataCallback(await Task.Run(() => this.LoadRestaurantSettingDetailsData(_bookingRestaurantResult.wRestaurantRid)));
                        BookingRestaurantResult.wRestaurantRid = RestaurantSettingResult?.RowID ?? 0;
                    }
                }

                ParamIn.bActionType = ActionType.INSERT;
            }

            KeepOldValues();

            // SMS keep status for checking
            __originalBookingStatus = BookingRestaurantResult.wBookingStatus;

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (BookingRestaurantResult.wTravelAgencyRid > 0)
                SelectedSupplier = this.TravelAgencyLst.FirstOrDefault(x => x.Key == BookingRestaurantResult.wTravelAgencyRid.ToString());

            if (RestaurantSettingResult?.RowID > 0)
                SelectedRestaurant = this.RestaurantLst?.FirstOrDefault(x => x.Key == RestaurantSettingResult.RowID.ToString());

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingRestaurantResult.wBookingStatus));

            this.PreCheckUpdateActionBar();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            this.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            /*------- Status Management Comman Code Started ----*/
            TypeOfBooking = BookingType.RESTAURANT;
            BookingStatus = BookingRestaurantResult.wBookingStatus;
            base.UpdateActionBarStausButtonHandler();
            /*------- Status Management Comman Code Ended ----*/

            LockUnLockFields(BookingRestaurantResult.wBookingStatus);

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingRestaurantResult != null) {
                    if (__oldBookingRestaurantResult.wBookingDt != BookingRestaurantResult.wBookingDt ||
                       __oldBookingRestaurantResult.wNoOfPpl != BookingRestaurantResult.wNoOfPpl ||
                       __oldBookingRestaurantResult.wReserveName != BookingRestaurantResult.wReserveName ||
                       __oldBookingRestaurantResult.wIsMinCharge != BookingRestaurantResult.wIsMinCharge ||
                       __oldBookingRestaurantResult.wMinCharge != BookingRestaurantResult.wMinCharge ||
                       __oldBookingRestaurantResult.wDiningArea != BookingRestaurantResult.wDiningArea ||
                       __oldBookingRestaurantResult.wRemark != BookingRestaurantResult.wRemark ||
                       __oldBookingRestaurantResult.wCurrCode != BookingRestaurantResult.wCurrCode)
                        IsDirty = true;
                }
            }

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            // TODO: need to code add code for validation
            if (!IsBookingValid()) {
                return false;
            } else if (!IsBookingRestaurantValid()) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string _oldBookingStatus = BookingRestaurantResult.wBookingStatus;
            BookingRestaurantResult.wBookingStatus = "C";
            if (IsBookingValid()) {
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;
            } else {
                BookingRestaurantResult.wBookingStatus = _oldBookingStatus;
            }
        }

        public override async void Run_DelCommand() {
            var hasError = await this.DeleteBookingResult();
            if (!hasError) {
                base.Run_DelCommand();
                base.Run_CloseCommand();
            }
        }

        public override void Run_CancelCommand() {
            BookingRestaurantResult.wBookingStatus = "CL";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcDebitDateVM.Status = BookingRestaurantResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                bool hasError = await SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public async override void Run_UnqualifiedCommand() {
            if (this.BookingResult?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResult.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTDETAIL };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);
                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    BookingRestaurantResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingRestaurantResult.wBookingStatus = "UQ";
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcDebitDateVM.Status = BookingRestaurantResult.wBookingStatus;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;

                    result = _param.bData as GetUnqualifiedResult;
                    if (result?.wUpdBy > 0) {
                        // Save Result
                        var hasError = await this.SaveBookingResult(result.wUpdBy);
                        if (!hasError) {
                            this.PreCheckUpdateActionBar();
                            base.Run_SaveCommand();
                        }
                    }
                }
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpense(pParam.bData as AdditionalExpensesDetails);
                    break;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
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
                    TaskSheetLstRt.pRelateAgentCodeIn = UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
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
        #endregion

        #region LOADDROPDOWN
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _diningAreaLst = null;
                ObservableCollection<Option> _travelAgencyList = null;
                ObservableCollection<Option> _restaurantLst = null;
                ObservableCollection<Option> _currencyLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _diningAreaLst = Utils.GetLookupList("DINING_AREA", false),
                        () => _travelAgencyList = LoadTravelAgency(),
                        () => _restaurantLst = LoadRestaurant(),
                        () => _currencyLst = Utils.GetLookupList("CURRENCY"));
                });

                DiningAreaLst = _diningAreaLst;
                TravelAgencyLst = _travelAgencyList;
                RestaurantLst = _restaurantLst;
                CurrencyLst = _currencyLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingRestaurant, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private ObservableCollection<Option> LoadTravelAgency() {
            return CRM.Share.Global.OptionLst.TravelAgencyList.GetRestaurantTravelAgencyLst(true);
        }

        private ObservableCollection<Option> LoadRestaurant() {
            var _restaurantLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };

            var _rt = new GetRestaurantSettingsRt() {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pStatus = string.Empty,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetRestaurantSettings(_rt);
            _restaurantLst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == "A" }));

            return _restaurantLst;
        }
        #endregion

        #region LOAD BOOKING
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingRestaurantByBookingRidRp _restaurantRp = null;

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
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid, BookingRestaurantResult.wRestaurantRid);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingRestaurant, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRid));
            }

            return hasError;
        }

        private GetBookingRp LoadBookingData(long pBookingRid) {
            var _rt = new GetBookingRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBooking(_rt);
        }

        private bool LoadBookingDataCallback(GetBookingRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingResult = _rp.wLst.First(); // eBooking Record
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

        private GetBookingRestaurantByBookingRidRp LoadBookingRestaurantData(long pBookingRid) {
            var _rt = new GetBookingRestaurantByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingRestaurantByBookingRid(_rt);
        }

        private bool LoadBookingRestaurantDataCallback(GetBookingRestaurantByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingRestaurantResult = _rp.wLst.First(); // eBookingFerry Record
                        this.__oldBookingStatus = BookingRestaurantResult.wBookingStatus; // 唯一设置此值的地方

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

        private async Task LoadBookingRelatedData(long pBookingRid, long pRestaurantRid) {
            GetRestaurantSettingByNameRp _restaurantSettingRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _restaurantSettingRp = LoadRestaurantSettingDetailsData(pRestaurantRid),
                    () => _addExpRp = LoadAdditionalExpenseData(pBookingRid));
            });

            this.LoadRestaurantSettingDetailsDataCallback(_restaurantSettingRp);
            this.LoadAdditionalExpenseDataCallback(_addExpRp);
        }

        private GetRestaurantSettingByNameRp LoadRestaurantSettingDetailsData(long pRestaurantRid) {
            var _rt = new GetRestaurantSettingByNameRt() {
                pRestaurantName = "",
                pRowId = pRestaurantRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pRestaurantRid <= 0 ? null : __repository.GetRestaurantSettingByName(_rt);
        }

        private void LoadRestaurantSettingDetailsDataCallback(GetRestaurantSettingByNameRp _rp) {
            if (_rp?.wLst?.Length > 0)
                RestaurantSettingResult = _rp.wLst.First();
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

        private void LoadAdditionalExpenseDataCallback(GetAdditionalExpenseByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var addExpLst = new List<AdditionalExpensesDetails>();
                foreach (var item in _rp.wLst) {
                    var addExp = new AdditionalExpensesDetails {
                        RowID = item.RowID,
                        wDebitDate = item.wDebitDate,
                        wDebitServiceCounter = item.wDebitServiceCounter,
                        wDebitAccount = item.wDebitAccount,
                        wDebitClient = item.wDebitClient,
                        PaymentMethodName = item.PaymentMethodName,
                        wExpenseTypeName = item.wExpenseTypeName,
                        wExpenseSubtypeName = item.wExpenseSubtypeName,
                        wTotalAmt = item.wTotalAmt,
                        wOrderNo = item.wOrderNo,
                        wBookingId = item.wBookingRid,
                        wIsUseBlackCard = item.wIsUseBlackCard == 'Y' ? 'Y' : 'N',
                        wCost = item.wCost,
                        wCrtBy = item.wCrtBy,
                        wCrtDt = item.wCrtDt,
                        wCurrcode = item.wCurrcode,
                        wExpAmt = item.wExpAmt,
                        wExpenseSubtype = item.wExpenseSubtype,
                        wExpenseType = item.wExpenseType,
                        wPaymentMethod = item.wPaymentMethod,
                        wReceiptNo = item.wReceiptNo,
                        wBookingStatus = item.wBookingStatus,
                        wStatusName = item.wStatusName,
                        wUpdBy = item.wUpdBy,
                        wUpdDt = item.wUpdDt,
                        wRemarks = item.wRemark,
                        wSeqNo = item.wSeqNo,
                        wAgentCode_Display = item.wDebitAccount,
                        wAgentCodeIn = item.wAgentCodeIn,
                        wCreatedByCName = item.wCreatedByCName,
                        wUpdByCName = item.wUpdByCName,
                        wSpaRid = item.wSpaRid <= 0 ? -1 : item.wSpaRid,
                        wRestaurantRid = item.wRestaurantRid <= 0 ? -1 : item.wRestaurantRid,
                        wOtherReason = item.wOtherReason.IsNull(string.Empty),
                        wTravelAgencyRid = item.wTravelAgencyRid <= 0 ? -1 : item.wTravelAgencyRid,
                        wGiftReasonCd = item.wGiftReasonCd,
                        wRefNo = item.wRefNo,
                        wBookingRefRid = item.wBookingRefRid
                    };

                    if (item.wBookingStatus == "CL" || item.wBookingStatus == "RF") {
                        addExp.wCancelReason = item.wCancelReasonCd;
                        addExp.wCancelDt = item.wCancelDt.GetValueOrDefault(DateTime.MinValue);
                        addExp.wCancelDebitDt = item.wCancelDebitDt.GetValueOrDefault(DateTime.MinValue);
                    }

                    addExpLst.Add(addExp);
                }

                UcAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

            this.UpdateAdditionalFee();
            this.ShowAddionalExpInProgressMsg();
        }
        #endregion

        #region AdditinalExpense
        private async void AddAdditionalExpense() {
            if (BookingRestaurantResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            } else {
                ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingRestaurantResult.wBookingRid;
                _param.bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, null, UcTravelPackageVM.wEventCodeRid);
                _param.bMsg = "Restaurant";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                GetAdditionalExpenseByBookingRidRp _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingRestaurantResult.wBookingRid));
                this.LoadAdditionalExpenseDataCallback(_rp);
            }
        }

        private async void EditAdditionalExpense(AdditionalExpensesDetails result) {
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Restaurant";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            GetAdditionalExpenseByBookingRidRp _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingRestaurantResult.wBookingRid));
            this.LoadAdditionalExpenseDataCallback(_rp);
        }

        private void DeleteAdditionalExpense(AdditionalExpensesDetails result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "ADDITIONALEXPENSESLST");
            }
        }

        private async void OnDeleteAdditionalExpense(AdditionalExpensesDetails result) {
            // Check經手人，如果沒有，提示經手人錯誤
            long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
            if (_wUpdBy <= 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissActionCode);
            } else {
                var _rt = new ActionBookingAdditionalExpensesRt() {
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = __nonceGuid,
                    bIp = LoginInfo.wCurrentIp
                };

                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(result, _wUpdBy);
                _rt.pVoucherLst = null;

                var _rp0 = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                if (string.Compare(_rp0?.msg, "OK", true) != 0) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ActionType.DELETE.ToString(), _rp0.msg));
                } else {
                    GetAdditionalExpenseByBookingRidRp _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingRestaurantResult.wBookingRid));
                    this.LoadAdditionalExpenseDataCallback(_rp);
                }
            }
        }

        private SetBookingResult SetBookingResult(AdditionalExpensesDetails result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRefRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetAdditionalExpenseResult SetAdditionalExpenseResult(AdditionalExpensesDetails result, long pUpdBy) {
            return result == null ? null : new GetAdditionalExpenseResult() {
                RowID = result.RowID,
                wBookingRefRid = result.wBookingRefRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus,
                wStatus = 'T',
                wIsUseBlackCard = result.wIsUseBlackCard,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        private void UpdateAdditionalFee() {
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count > 0) {
                var _list = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(item => string.Compare(item.wBookingStatus, "C", true) == 0 || string.Compare(item.wBookingStatus, "P", true) == 0);
                BookingRestaurantResult.wAdditionalExp = _list.Sum(x => x.wTotalAmt);
            } else {
                BookingRestaurantResult.wAdditionalExp = 0;
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            // 未完成其他消费数量
            var _unCompletedCount = UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingRestaurantResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            } else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Save Booking
        private async Task<bool> SaveBookingResult(long pUpdBy) {
            var hasError = false;

            try {
                // 如果沒有經手人，拋出異常
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new ActionBookingRestaurantRt() {
                    bActionType = ParamIn.bActionType.ToString()[0],
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = __nonceGuid,
                    bIp = LoginInfo.wCurrentIp
                };

                _rt.pBookingResult = SetBookingResult(BookingRestaurantResult.wBookingStatus, pUpdBy);
                _rt.pBookingRestaurantResult = SetBookingRestaurantResult(BookingRestaurantResult.wBookingStatus, pUpdBy);

                SetDefualtValue(_rt, BookingRestaurantResult.wBookingStatus);

                //datime 转string 转到WCF 解决时区
                _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME);
                _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);
                _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE);
                _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE);
                _rt.pBookingRestaurantResult.wBookingDateTime = _rt.pBookingRestaurantResult.wBookingDt.ToString(ConstantString.STR_DATETIME);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(ConstantString.STR_DATETIME);

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingRestaurant(_rt, BookingRestaurantResult.wBookingRid, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgBookingDetailsCaption, ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    await this.LoadData(_rp.wBookingRid);

                    TaskSheetLstRt.pRelatedRid = _rp.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";

                    GetDocumentByRefTableRt.pRefRID = _rp.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);

                    this.UpdateUCDebitDateVM();
                    await UpdateBookingDData();

                    this.SendSMS();

                    ParamIn.bActionType = ActionType.UPDATE;

                    KeepOldValues();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingRestaurant, ParamIn.bActionType.ToString(), e.Message));
            } finally {
                this.IsBusy = false;
            }


            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();
            var _oldBookingStatus = __oldBookingResult.wBookingStatus.IsNull("P").ToUpper();

            var _bookingResult = new SetBookingResult {
                RowID = BookingResult.RowID,
                wBookingType = "RESTAURANT",
                wRefNo = BookingResult.wRefNo,
                wGUID = Guid.NewGuid(),
                wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(),
                wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(),
                wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested.TryParse<long>(),
                wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>(),
                wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode,
                wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested,
                wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(),
                wAsstBooker = UcStrCounterAndAccountVM.ComboText.IsNull(string.Empty),
                wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn.IsNull(string.Empty),
                wCrtBy = BookingResult.RowID > 0 ? BookingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingResult.RowID > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wDebitDt = _oldBookingStatus == "P" ? DateTime.Now.Date : BookingResult.wDebitDt,
                wExpDt = _oldBookingStatus == "P" ? DateTime.Now.Date : BookingResult.wExpDt,
                wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? 0 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(),
                wEventCodeRid = UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid <= 0 ? -1 : UcStrCounterAndAccountVM.wStaffFollwedRid,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt,
                wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate.GetValueOrDefault(DateTime.Today),
                wBookingStatus = pBookingStatus,
                wCancelBy = BookingResult.wCancelBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDt = BookingResult.wCancelDt,
                wCancelReasonCd = string.Empty,
                wOtherReason = string.Empty,
                wGiftReasonCd = BookingResult.wGiftReasonCd,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser
            };

            //根據狀態設置eBooking中取消相關的屬性，避免在界面上操作多個按鈕時會把這些保存起來
            //e.g.狀態處理中，點擊取消后不保存再點擊確認消費，會把取消日期原因等保存進去
            if (new string[] { "RF", "CL", "UQ" }.Contains(pBookingStatus)) {
                _bookingResult.wCancelBy = pUpdBy;
                _bookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                _bookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;

                _bookingResult.wOtherReason = UcDebitDateVM.wOtherReason ?? string.Empty;
                _bookingResult.wCancelReasonCd = new[] { "CL", "RF" }.Contains(pBookingStatus) ? UcDebitDateVM.wCancelReason : string.Empty;
            }

            return _bookingResult;
        }

        private GetBookingRestaurantResult SetBookingRestaurantResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _restaurantResult = new GetBookingRestaurantResult {
                RowID = BookingRestaurantResult.RowID,
                wBookingRid = BookingRestaurantResult.wBookingRid,
                wAcceptBTM = RestaurantSettingResult?.wIsBtm == 'Y' ? 'Y' : 'N',
                wAdditionalExp = BookingRestaurantResult.wAdditionalExp,
                wBookingDt = BookingRestaurantResult.wBookingDt,
                wDiningArea = BookingRestaurantResult.wDiningArea.IsNull(string.Empty),
                wIsMinCharge = BookingRestaurantResult.wIsMinCharge == 'Y' ? 'Y' : 'N',
                wMinCharge = BookingRestaurantResult.wIsMinCharge == 'Y' ? BookingRestaurantResult.wMinCharge : 0,
                wNoOfPpl = BookingRestaurantResult.wNoOfPpl,
                wRemark = BookingRestaurantResult.wRemark.IsNull(string.Empty),
                wReserveName = BookingRestaurantResult.wReserveName.IsNull(string.Empty),
                wReservePhoneNo = wReservePhoneNo.IsNull(string.Empty),
                wRestaurantRid = BookingRestaurantResult.wRestaurantRid,
                wStatus = 'A',
                wTravelAgencyRid = BookingRestaurantResult.wTravelAgencyRid,
                wUnqualifiedRid = BookingRestaurantResult.wUnqualifiedRid,
                wCrtBy = BookingRestaurantResult.RowID > 0 ? BookingRestaurantResult.wCrtBy : pUpdBy,
                wCrtDt = BookingRestaurantResult.RowID > 0 ? BookingRestaurantResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCurrCode = BookingRestaurantResult.wCurrCode
            };

            return _restaurantResult;
        }

        public void SetDefualtValue(ActionBookingRestaurantRt rt, string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            if (new[] { "P", "UQ", "RF", "CL" }.Contains(pBookingStatus)) {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingRestaurantResult.wBookingDt = rt.pBookingRestaurantResult.wBookingDt.Date == DateTime.MinValue ? RollsMary.Share.Utils.Now : rt.pBookingRestaurantResult.wBookingDt;
            }
        }

        private void SendSMS() {
            if (ParamIn.bActionType != ActionType.INSERT) {
                if (BookingRestaurantResult.wBookingStatus != __originalBookingStatus &&
                    BookingRestaurantResult.wBookingStatus == "C" ||
                    (BookingRestaurantResult.wBookingStatus == "CL" && __originalBookingStatus == "C")) {
                    string _smsTemplateType = "";
                    if (BookingRestaurantResult.wBookingStatus == "C")
                        _smsTemplateType = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING;
                    else if (BookingRestaurantResult.wBookingStatus == "CL")
                        _smsTemplateType = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING_CANCEL;

                    try {
                        CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                            bPageActionType = _smsTemplateType,
                            bRowID = BookingRestaurantResult.wBookingRid,
                            bRefNo = "SMS_CRM_RESTAURANTBOOKING",
                            bGuid = __nonceGuid
                        }, true);

                        __originalBookingStatus = BookingRestaurantResult.wBookingStatus;
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                    }
                }
            }
        }
        #endregion

        #region Delete Booking
        private async Task<bool> DeleteBookingResult() {
            bool hasError = true;

            try {
                // 檢查是否輸入經手人
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var result = __oldBookingRestaurantResult;
                var _rt = new ActionBookingRestaurantRt {
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = __nonceGuid,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = this.SetBookingResult(result, _wUpdBy);
                _rt.pBookingRestaurantResult = this.SetBookingRestaurantResult(result, _wUpdBy);

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingRestaurant(_rt, result.wBookingRid, ActionType.DELETE));

                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Restaurant Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Restaurant  Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetBookingRestaurantByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wUpdBy = pUpdBy,
                wCancelBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingRestaurantResult SetBookingRestaurantResult(GetBookingRestaurantByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingRestaurantResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能為空
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
            };
        }
        #endregion

        #region Copy Booking
        private void CopyBooking() {
            if (BookingRestaurantResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            } else {

            }

            var _rt = new ActionBookingRestaurantRt {
                bMainCompNo = LoginInfo.wCompMainNo,
                bNonceToken = Guid.NewGuid().ToString(),
                bIp = LoginInfo.wCurrentIp
            };
            _rt.pBookingResult = this.SetBookingResult("P", 0);
            _rt.pBookingRestaurantResult = this.SetBookingRestaurantResult("P", 0);

            Before_CloseCommand();
            base.Run_CloseCommand();

            ModelBase _param = new ModelBase() { bData = _rt, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTLIST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingRestaurantDtlView), string.Empty, _param, true, _param.bActionType);
        }
        #endregion

        #region Update Booking
        //更新经手人
        private void UpdateUCDebitDateVM() {
            UcDebitDateVM.Status = BookingRestaurantResult.wBookingStatus;
            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingRestaurantResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingRestaurantResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingRestaurantResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingRestaurantResult.wCreatedByCName;
            UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
        }

        private async Task UpdateBookingDData() {
            if (BookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;

                // assign values to service counter user control
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    BookingResult.wDebitCounterRid,
                    BookingResult.wReqCounterRid,
                    BookingResult.wReqAgentCodeIn,
                    BookingResult.wDebitAgentCodeIn,
                    BookingResult.wAsstBooker,
                    BookingResult.wAssBookerTel,
                    BookingResult.wReqCustomerRid,
                    BookingResult.wReqDepartment,
                    BookingResult.wReqUserRid,
                    BookingResult.wDebitCustomerRid,
                    BookingResult.wApprovalAgentCodeIn,
                    BookingResult.wCoordinator,
                    BookingResult.wIsUser,
                    BookingResult.wUser,
                    BookingResult.wAsstBookerEmail,
                    BookingResult.wDeptFollwedCd,
                    BookingResult.wStaffFollwedRid,
                    BookingResult.wStaffTelephone,
                    BookingResult.wOwnerAuthTelephone,
                    BookingResult.wDepositAmt);
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

                if ((BookingRestaurantResult.wBookingStatus == "CL" || BookingRestaurantResult.wBookingStatus == "RF")) {
                    UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
                    UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
                    UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;
                    if (BookingRestaurantResult.wBookingStatus == "RF") {
                        UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
                    }
                }
                //Assign Travel Package Id
                UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y' ? true : false;
                UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString());
                }
            }
        }

        private async Task LoadBookingDataByTravelPkg(SetBookingResult pBookingResult) {
            UcStrCounterAndAccountVM.IsEditMode = true;

            if (pBookingResult != null) {
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    pBookingResult.wDebitCounterRid,
                    pBookingResult.wReqCounterRid,
                    pBookingResult.wReqAgentCodeIn,
                    pBookingResult.wDebitAgentCodeIn,
                    pBookingResult.wAsstBooker,
                    pBookingResult.wAssBookerTel,
                    pBookingResult.wReqCustomerRid,
                    pBookingResult.wReqDepartment,
                    pBookingResult.wReqUserRid,
                    pBookingResult.wDebitCustomerRid,
                    pBookingResult.wApprovalAgentCodeIn,
                    BookingResult.wCoordinator,
                    BookingResult.wIsUser,
                    BookingResult.wUser,
                    pBookingResult.wAsstBookerEmail,
                    pBookingResult.wDeptFollwedCd,
                    pBookingResult.wStaffFollwedRid,
                    pBookingResult.wStaffTelephone,
                    pBookingResult.wOwnerAuthTelephone);
            }
        }

        private async Task UpdateBookingDataByCopy(SetBookingResult pBookingResult) {
            if (pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                // assign values to service counter user control
                BookingResult.wDebitCounterRid = pBookingResult.wDebitCounterRid;
                BookingResult.wReqCounterRid = pBookingResult.wReqCounterRid;
                BookingResult.wReqAgentCodeIn = pBookingResult.wReqAgentCodeIn;
                BookingResult.wDebitAgentCodeIn = pBookingResult.wDebitAgentCodeIn;
                BookingResult.wAsstBooker = pBookingResult.wAsstBooker;
                BookingResult.wAssBookerTel = pBookingResult.wAssBookerTel;
                BookingResult.wReqCustomerRid = pBookingResult.wReqCustomerRid;
                BookingResult.wReqDepartment = pBookingResult.wReqDepartment;
                BookingResult.wReqUserRid = pBookingResult.wReqUserRid;
                BookingResult.wDebitCustomerRid = pBookingResult.wDebitCustomerRid;
                BookingResult.wApprovalAgentCodeIn = pBookingResult.wApprovalAgentCodeIn;
                BookingResult.wAsstBookerEmail = pBookingResult.wAsstBookerEmail;
                BookingResult.wDeptFollwedCd = pBookingResult.wDeptFollwedCd;
                BookingResult.wStaffFollwedRid = pBookingResult.wStaffFollwedRid;
                BookingResult.wStaffTelephone = pBookingResult.wStaffTelephone;
                BookingResult.wOwnerAuthTelephone = pBookingResult.wOwnerAuthTelephone;
                BookingResult.wDepositAmt = 0;
                BookingResult.wEventCodeRid = pBookingResult.wEventCodeRid;
                BookingResult.wTravePkgRid = pBookingResult.wTravePkgRid;
                BookingResult.wCoordinator = pBookingResult.wCoordinator;
                BookingResult.wIsUser = pBookingResult.wIsUser;
                BookingResult.wUser = pBookingResult.wUser;

                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    BookingResult.wDebitCounterRid,
                    BookingResult.wReqCounterRid,
                    BookingResult.wReqAgentCodeIn,
                    BookingResult.wDebitAgentCodeIn,
                    BookingResult.wAsstBooker,
                    BookingResult.wAssBookerTel,
                    BookingResult.wReqCustomerRid,
                    BookingResult.wReqDepartment,
                    BookingResult.wReqUserRid,
                    BookingResult.wDebitCustomerRid,
                    BookingResult.wApprovalAgentCodeIn,
                    BookingResult.wCoordinator,
                    BookingResult.wIsUser,
                    BookingResult.wUser,
                    BookingResult.wAsstBookerEmail,
                    BookingResult.wDeptFollwedCd,
                    BookingResult.wStaffFollwedRid,
                    BookingResult.wStaffTelephone,
                    BookingResult.wOwnerAuthTelephone,
                    BookingResult.wDepositAmt);
            }
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void EnableRestaurantFieldsForTravelPkg() {
            UcStrCounterAndAccountVM.IsUpdate = false;

            UcStrCounterAndAccountVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;
            UcDebitDateVM.IsEnable = true;
        }

        private void SetControlLockForCancelled() {
            UcDebitDateVM.wCancelDate = DateTime.Now;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = false;
        }

        private void SetControlLockForRefunded() {
            UcDebitDateVM.wCancelDate = DateTime.Now;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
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
            IsNotCancelled = true;
        }

        private void LockUnLockFields(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P");

            UpdateGridVisibilityHandler(pBookingStatus);

            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            switch (pBookingStatus.ToUpper()) {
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
                    IsNotCancelled = true;

                    //Booking Date
                    UcDebitDateVM.IsCancelVisible = false;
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
                    UcDebitDateVM.IsCancelDebitVisible = true;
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
                    IsNotCancelled = false;
                    IsAdditionalEnable = true;
                    break;

                case "DELETE":
                case "DL":
                    IsCounterViewEnable = false;
                    IsBookingEnable = false;
                    IsBookingRestaurantEnable = false;
                    IsAdditionalEnable = false;
                    break;

                default:
                    break;
            }
        }
        #endregion

        #region PUBLIC FUNCTIONS
        public void NumberValidationTextBox(object sender, TextCompositionEventArgs e) {
            Regex regex = new Regex("[^0-9]+");
            e.Handled = regex.IsMatch(e.Text);
        }


        #endregion PUBLIC FUNCTIONS

        #region VALIDATE OR COMPARE
        private void KeepOldValues() {
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            __oldBookingRestaurantResult = (GetBookingRestaurantByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingRestaurantResult);
        }

        private bool IsBookingValid() {
            if (!IsAutoCompleteTextBoxValid()) return false;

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
            if (BookingRestaurantResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingRestaurantResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wTravelPackage)));
                    return false;
                }
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wUser)));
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

        private bool IsBookingRestaurantValid() {
            if (!UcDebitDateVM.ValidateCancelStatus(BookingRestaurantResult.wBookingStatus, Lang.wBookingRestaurant)) {
                return false;
            }
            if (BookingRestaurantResult.wIsMinCharge == 'Y' && BookingRestaurantResult.wMinCharge <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.wMinCharge)));
                return false;
            } else if (BookingRestaurantResult.wIsMinCharge == 'Y' && string.IsNullOrEmpty(BookingRestaurantResult.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wBookingRestaurant, " " + Lang.txtCurrency)));
                return false;
            }
            return true;
        }

        private bool IsAutoCompleteTextBoxValid() {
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
        #endregion
    }
}