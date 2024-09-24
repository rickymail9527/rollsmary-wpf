using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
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
using RollsMary.Share.Global.OptionLst;

namespace CRM.Booking.ViewModel {
    public class GolfBookingDtlViewModel : BookingBase {
        #region CLEAN UP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.PropertyChanged -= UcStrCounterAndAccountVM_PropertyChanged;
                __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __ucStrCounterAndAccountVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= UcAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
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
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= UcBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucDocumentLstVM != null)
                __ucDocumentLstVM.PropertyChanged -= UcDocumentLstVM_PropertyChanged;

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= UcCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GolfBookingDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadBookingGolfDataCallback，其他地方禁止设置此值 

        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;

        private IBookingRepository __repository;

        private decimal? __oldDepositAmt;
        private GetBookingResult __oldBookingResult;
        private GetBookingGolfCourseByBookingRidResult __oldBookingGolfCourseResult;

        private List<SetPassengerTravelDocResult> __setPassengerTravelDocLst;
        private ReadOnlyCollection<GetProgramAgentLstResult> __programAgentLst;
        #endregion

        #region PROPERTY
        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __ucStrCounterAndAccountVM.PropertyChanged += UcStrCounterAndAccountVM_PropertyChanged;
                    __ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }

                return __ucStrCounterAndAccountVM;
            }
        }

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

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel UcAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel();
                    __ucAdditionalExpensesLstVM.PropertyChanged += UcAdditionalExpensesLstVM_PropertyChanged;
                    __ucAdditionalExpensesLstVM.wOtherExpText = Lang.txtGolfOtherExp;
                    __ucAdditionalExpensesLstVM.AddAdditonalExpensesCmd = new RelayCommand(AddAdditonalExpense);
                    __ucAdditionalExpensesLstVM.EditAdditionalExpCmd = new RelayCommand<object>(EditAdditonalExpense);
                    __ucAdditionalExpensesLstVM.DeleteAdditionalExpCmd = new RelayCommand<object>(DeleteAdditonalExpense);
                }

                return __ucAdditionalExpensesLstVM;
            }
        }

        private UcBookingRelatedExpTranLstViewModel __ucBookingRelatedExpTranLstVM;
        public UcBookingRelatedExpTranLstViewModel UcBookingRelatedExpTranVM {
            get {
                if (__ucBookingRelatedExpTranLstVM == null) {
                    __ucBookingRelatedExpTranLstVM = new UcBookingRelatedExpTranLstViewModel();
                    __ucBookingRelatedExpTranLstVM.PropertyChanged += UcBookingRelatedExpTranLstVM_PropertyChanged;
                }

                return __ucBookingRelatedExpTranLstVM;
            }
        }

        private UcCashTransferViewModel __ucCashTransferVM;
        public UcCashTransferViewModel UcCashTransferVM {
            get {
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel();
                    __ucCashTransferVM.PropertyChanged += UcCashTransferVM_PropertyChanged;
                    __ucCashTransferVM.AddCashTransferCmd = new RelayCommand(AddCashTransfer);
                    __ucCashTransferVM.EditCashTransferCmd = new RelayCommand<object>(EditCashTransfer);
                }

                return __ucCashTransferVM;
            }
        }

        public UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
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
                    __ucDocumentLstVM.PropertyChanged += UcDocumentLstVM_PropertyChanged;
                }

                return __ucDocumentLstVM;
            }
        }

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetBookingGolfCourseByBookingRidResult __bookingGolfCourseResult;
        public GetBookingGolfCourseByBookingRidResult BookingGolfCourseResult {
            get { return __bookingGolfCourseResult ?? (__bookingGolfCourseResult = new GetBookingGolfCourseByBookingRidResult()); }
            set { Set(() => BookingGolfCourseResult, ref __bookingGolfCourseResult, value); }
        }

        private ObservableCollection<Option> __golfCourseLst;
        public ObservableCollection<Option> GolfCourseLst {
            get { return __golfCourseLst; }
            set { Set(() => GolfCourseLst, ref __golfCourseLst, value); }
        }

        public Option __selectedGolfCourse;
        public Option SelectedGolfCourse {
            get { return __selectedGolfCourse; }
            set {
                Set(() => SelectedGolfCourse, ref __selectedGolfCourse, value);
                GolfCourse = (value?.Key).IsNull(string.Empty);
            }
        }

        private ObservableCollection<Option> __golfExpTypeLst;
        public ObservableCollection<Option> GolfExpTypeLst {
            get { return __golfExpTypeLst; }
            set { Set(() => GolfExpTypeLst, ref __golfExpTypeLst, value); }
        }

        private Option __selectedGolfExpType;
        public Option SelectedGolfExpType {
            get { return __selectedGolfExpType; }
            set {
                Set(() => SelectedGolfExpType, ref __selectedGolfExpType, value);
                GolfExpType = (value?.Key).IsNull(string.Empty);
            }
        }

        private ObservableCollection<GetPassengerByBookingRidResult> __passengerLst;
        public ObservableCollection<GetPassengerByBookingRidResult> PassengerLst {
            get { return __passengerLst ?? (__passengerLst = new ObservableCollection<GetPassengerByBookingRidResult>()); }
            set { Set(() => PassengerLst, ref __passengerLst, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstVM.GetDocumentByRefTableRt); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstVM.TaskSheetLstRt); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return __giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return __supplierLst; }
            set { Set(() => SupplierLst, ref __supplierLst, value); }
        }

        private ObservableCollection<Option> __programLst;
        public ObservableCollection<Option> ProgramLst {
            get { return __programLst; }
            set { Set(() => ProgramLst, ref __programLst, value); }
        }



        private Option __selectedDestination;
        public Option SelectedDestination {
            get { return __selectedDestination; }
            set {
                Set(() => SelectedDestination, ref __selectedDestination, value);
                Destination = (value?.Key).IsNull(string.Empty);
            }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return __selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);

                if (value != null)
                    BookingGolfCourseResult.wTravelAgencyRid = long.Parse(value.Key);
            }
        }

        private Option __selectedProgram;
        public Option SelectedProgram {
            get { return __selectedProgram; }
            set {
                Set(() => SelectedProgram, ref __selectedProgram, value);
                BookingResult.wProgramCentreRid = (value?.Key).TryParse<long>();
            }
        }

        private string __programName;
        public string ProgramName {
            get { return __programName; }
            set { Set(() => ProgramName, ref __programName, value); }
        }


        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private string __golfCourse;
        public string GolfCourse {
            get { return __golfCourse; }
            set { Set(() => GolfCourse, ref __golfCourse, value); }
        }

        private string __golfCourseName;
        public string GolfCourseName {
            get { return __golfCourseName; }
            set { Set(() => GolfCourseName, ref __golfCourseName, value); }
        }

        private string __golfExpType;
        public string GolfExpType {
            get { return __golfExpType; }
            set { Set(() => GolfExpType, ref __golfExpType, value); }
        }

        private string __destination;
        public string Destination {
            get { return __destination; }
            set { Set(() => Destination, ref __destination, value); }
        }

        private bool __isAdditionalEnable = true;
        public bool IsAdditionalEnable {
            get { return __isAdditionalEnable; }
            set { Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value); }
        }

        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return __isBookingEnable; }
            set { Set(() => IsBookingEnable, ref __isBookingEnable, value); }
        }

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return __isClientEnable; }
            set { Set(() => IsClientEnable, ref __isClientEnable, value); }
        }

        private bool __isApplyDtValid = true;
        public bool IsApplyDtValid {
            get { return __isApplyDtValid; }
            set { Set(() => IsApplyDtValid, ref __isApplyDtValid, value); }
        }

        private bool __isFieldDisable = true;
        public bool IsFieldDisable {
            get { return __isFieldDisable; }
            set { Set(() => IsFieldDisable, ref __isFieldDisable, value); }
        }

        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return __isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }

        private bool __isCounterViewEnable = true;
        public bool IsCounterViewEnable {
            get { return __isCounterViewEnable; }
            set { Set(() => IsCounterViewEnable, ref __isCounterViewEnable, value); }
        }

        private bool __isBookingCompleted = true;
        public bool IsBookingCompleted {
            get { return __isBookingCompleted; }
            set { Set(() => IsBookingCompleted, ref __isBookingCompleted, value); }
        }

        private bool __isProgramIDEnabled;
        public bool IsProgramIDEnabled {
            get { return __isProgramIDEnabled; }
            set { Set(() => IsProgramIDEnabled, ref __isProgramIDEnabled, value); }
        }

        private decimal? __totalAmount = 0;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                SetExpAmt();
            }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set { Set(() => Quantity, ref __quantity, value); }
        }

        private string __addionalExpInProgressMsg;
        public string AddionalExpInProgressMsg {
            get { return __addionalExpInProgressMsg; }
            set { Set(() => AddionalExpInProgressMsg, ref __addionalExpInProgressMsg, value); }
        }

        private string __flightNo;
        public string FlightNo {
            get { return __flightNo; }
            set { Set(() => FlightNo, ref __flightNo, value); }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                var _oldValue = __paymentMethod;
                Set(() => PaymentMethod, ref __paymentMethod, value);
                SetExpAmt();

                if (PaymentMethod == "GC" || PaymentMethod == "GC0") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                }
                else if (PaymentMethod == "DA" || PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                }
                else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;

                    if (!this.IsInitState)
                        SelectedGiftReasonCd = string.Empty;
                }

                // Program付款方式Lock住扣數戶口唔比改
                if (!this.IsInitState) {
                    this.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                }

                // 由Program付款方式切換到其他付款方式，扣數戶口自動切換回使用戶口
                if (_oldValue == "PR" && value != "PR" && !this.IsInitState) {
                    this.SelectedProgram = null;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wAgentCode_Old;
                    UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                }

                // 由其他付款方式切換到Program付款方式，扣數戶口自動切換回公司戶口，默認選中首個Program ID
                if (_oldValue != "PR" && value == "PR" && !this.IsInitState) {
                    this.SetProgramPaymentMethodValue();
                }
            }
        }

        private string __receiptNo;
        public string ReceiptNo {
            get { return __receiptNo; }
            set { Set(() => ReceiptNo, ref __receiptNo, value); }
        }

        private string __relatedOrderNo = string.Empty;
        public string RelatedOrderNo {
            get { return __relatedOrderNo; }
            set {
                Set(() => RelatedOrderNo, ref __relatedOrderNo, value);
            }
        }

        private string __selectedGiftReasonCd;
        public string SelectedGiftReasonCd {
            get { return __selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private Visibility __isVisPaymentMethod_DC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_DC {
            get { return __isVisPaymentMethod_DC; }
            set { Set(() => IsVisPaymentMethod_DC, ref __isVisPaymentMethod_DC, value); }
        }

        private Visibility __isVisPaymentMethod_GC = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC {
            get { return __isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref __isVisPaymentMethod_GC, value); }
        }

        private ObservableCollection<Option> _holeLst;
        public ObservableCollection<Option> HoleLst {
            get { return _holeLst; }
            set { Set(() => HoleLst, ref _holeLst, value); }
        }

        private Option __selectedHole;
        public Option SelectedHole {
            get { return __selectedHole; }
            set {
                Set(() => SelectedHole, ref __selectedHole, value);
                Hole = (value?.Key).IsNull(string.Empty);
            }
        }
        private string __hole;
        public string Hole {
            get { return __hole; }
            set { Set(() => Hole, ref __hole, value); }
        }

        private ObservableCollection<Option> __otherExpLst;
        public ObservableCollection<Option> OtherExpLst {
            get { return __otherExpLst; }
            set { Set(() => OtherExpLst, ref __otherExpLst, value); }
        }
        private Option __selectedOtherExp;
        public Option SelectedOtherExp {
            get { return __selectedOtherExp; }
            set {
                Set(() => SelectedOtherExp, ref __selectedOtherExp, value);
                OtherExp = (value?.Key).IsNull(string.Empty);
            }
        }
        private string __otherExp;
        public string OtherExp {
            get { return __otherExp; }
            set { Set(() => OtherExp, ref __otherExp, value); }
        }
        // 外館球場
        private bool __useAgencyCourse;
        public bool UseAgencyCourse {
            get { return __useAgencyCourse; }
            set {
                Set(() => UseAgencyCourse, ref __useAgencyCourse, value);
                if (!UseAgencyCourse) {
                    DisplayAgencyCourse = false;
                }
            }
        }
        private bool __displayAgencyCourse = true;
        public bool DisplayAgencyCourse {
            get { return __displayAgencyCourse; }
            set { Set(() => DisplayAgencyCourse, ref __displayAgencyCourse, value); }
        }
        private bool __extendCart = true;
        public bool ExtendCart {
            get { return __extendCart; }
            set { Set(() => ExtendCart, ref __extendCart, value); }
        }
        private bool __drivingRange = true;
        public bool DrivingRange {
            get { return __drivingRange; }
            set { Set(() => DrivingRange, ref __drivingRange, value); }
        }
        private bool __specificCaddie = true;
        public bool SpecificCaddie {
            get { return __specificCaddie; }
            set { Set(() => SpecificCaddie, ref __specificCaddie, value); }
        }
        private bool __rentShaft = true;
        public bool RentShaft {
            get { return __rentShaft; }
            set { Set(() => RentShaft, ref __rentShaft, value); }
        }
        private bool __noShareGroup = true;
        public bool NoShareGroup {
            get { return __noShareGroup; }
            set { Set(() => NoShareGroup, ref __noShareGroup, value); }
        }
        #endregion
        #region Property Change Event
        private void UcAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAdditionalExpensesLstVM" + "_" + e.PropertyName);
        }

        private void UcBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAdditionalExpensesLstVM" + "_" + e.PropertyName);
        }

        private void UcCashTransferVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferVM" + "_" + e.PropertyName);
        }

        private void UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateVM" + "_" + e.PropertyName);
        }

        private void UcDocumentLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstVM" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountVM" + "_" + e.PropertyName);
        }

        private void UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;

                    // 是否可以揀選Program付款方式
                    var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
                    this.PaymentMethodLst.Where(item => item.Key == "PR").Foreach(item => item.IsEnabled = _programAgent != null);

                    // 2020-02-12：不需要Default付款方式為Program，如果付款方式原來如果是PR，使用戶口不支持PR，付款方式Default為DA
                    if (!this.IsInitState && _programAgent == null && this.PaymentMethod == "PR") {
                        this.PaymentMethod = "DA";
                    }
                    break;
            }
        }

        private void UcTaskSheetLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstVM" + "_" + e.PropertyName);
        }

        private void UcTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (BookingGolfCourseResult.wBookingStatus.IsNull("P") == "P" && !UcTravelPackageVM.IsInitState) {
                        if (UcTravelPackageVM.IsUseTravelPackage) {
                            PaymentMethod = "TP";
                            BookingGolfCourseResult.wExpenseAmt = 0;
                        }
                        else if (PaymentMethod == "TP") {
                            PaymentMethod = "DA";
                        }
                    }
                    break;
            }
            if (UcTravelPackageVM.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcTravelPackageVM.wEventCodeRid.ToString());
            }

            RaisePropertyChanged("UcTravelPackageVM" + "_" + e.PropertyName);
        }
        #endregion

        #region ICOMMAND
        private ICommand __addPassengerCommand;
        public ICommand AddPassengerCommand {
            get { return __addPassengerCommand ?? (__addPassengerCommand = new RelayCommand(AddPassenger)); }
        }

        private ICommand __editPassengerCommand;
        public ICommand EditPassengerCommand {
            get { return __editPassengerCommand ?? (__editPassengerCommand = new RelayCommand<GetPassengerByBookingRidResult>(EditPassenger)); }
        }

        private ICommand __deletePassengerCommand;
        public ICommand DeletePassengerCommand {
            get { return __deletePassengerCommand ?? (__deletePassengerCommand = new RelayCommand<GetPassengerByBookingRidResult>(DeletePassenger)); }
        }

        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(OpenRelatedCashTransfer)); }
        }

        private ICommand __copyBookingCommand;
        public ICommand CopyBookingCommand {
            get { return __copyBookingCommand ?? (__copyBookingCommand = new RelayCommand<object>(CopyBooking)); }
        }
        #endregion

        #region CONSTRUCTOR
        public GolfBookingDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.GOLFBOOKINGDTL;
            ModuleTitle = "GOLFBOOKINGDTL";
            TitleName = Lang.typeGOLFBOOKINGDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.PrintCommand, false);
            Set_CommandEnable(CommandLst.SMSCommand, false);
            Set_CommandEnable(CommandLst.PreviewCommand, false);
            Set_CommandEnable(CommandLst.SpecialCommand, false);
            Set_CommandEnable(CommandLst.ExportCommand, false);
            Set_CommandEnable(CommandLst.ApproveCommand, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            __oldBookingResult = new GetBookingResult();
            __oldBookingGolfCourseResult = new GetBookingGolfCourseByBookingRidResult();

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                //工作日誌、不達標【相關訂務】、消费券： pBookingRid = ParamIn.bRowID;
                long pBookingRid = ParamIn.bRowID;

                bool hasError = await this.LoadData(pBookingRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            if (ParamIn.bPageActionType?.ToString() == "GolfCourseTravelPackage") {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    SetDefaultValueForTravelPkg();

                    BookingGolfCourseResult.wApplyDate = DateTime.Now;
                    BookingGolfCourseResult.wTeeOffDate = DateTime.Now;

                    var _travelPkg = ParamIn.bData as ActionBookingTravelPkgRt;
                    if (_travelPkg != null) {
                        UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID.ToString();
                        BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID;
                        await UpdateBookingDetailByTravelPkg(_travelPkg);

                        PaymentMethod = "DA";
                        BookingGolfCourseResult.wCurrCode = "HKD";
                        BookingGolfCourseResult.wPaymentMethod = "DA";
                    }
                }
            }
            else {
                UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
                UcStrCounterAndAccountVM.IsUpdate = false;
                UcStrCounterAndAccountVM.LoadData(false);
                UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcStrCounterAndAccountVM.IsUser = true;

                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;

                    PaymentMethod = "DA";
                    RelatedOrderNo = string.Empty;

                    BookingGolfCourseResult.wCurrCode = "HKD";
                    BookingGolfCourseResult.wPaymentMethod = "DA";
                    BookingGolfCourseResult.wOrderNo = string.Empty;
                    BookingGolfCourseResult.wRelatedOrderNo = string.Empty;
                    BookingGolfCourseResult.wApplyDate = DateTime.Now;
                    BookingGolfCourseResult.wTeeOffDate = DateTime.Now;
                    BookingGolfCourseResult.wBookingStatus = "P";
                    //要增加欄位
                    DisplayAgencyCourse = BookingGolfCourseResult.wDisplayAgencyCourse == 'Y';
                    UseAgencyCourse = BookingGolfCourseResult.wUseAgencyCourse == 'Y';
                    DrivingRange = BookingGolfCourseResult.wDrivingRange == 'Y';
                    RentShaft = BookingGolfCourseResult.wRentShaft == 'Y';
                    SpecificCaddie = BookingGolfCourseResult.wSpecificCaddie == 'Y';
                    ExtendCart = BookingGolfCourseResult.wExtendCart == 'Y';
                    NoShareGroup = BookingGolfCourseResult.wNoShareGroup == 'Y';
                }
                else if (ParamIn.bActionType == ActionType.UPDATE) {
                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResult.wDepositAmt == 0 && BookingGolfCourseResult.wBookingStatus == "P") {
                        BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await UpdateBookingData();
                    UpdateBookingGolfCourseData();
                    DisplayAgencyCourse = BookingGolfCourseResult.wDisplayAgencyCourse == 'Y';
                    UseAgencyCourse = BookingGolfCourseResult.wUseAgencyCourse == 'Y';
                    GetDocumentByRefTableRt.pRefRID = BookingGolfCourseResult.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";

                    TaskSheetLstRt.pRelatedRid = BookingGolfCourseResult.wBookingRid;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                }
                else if (ParamIn.bActionType == ActionType.COPY) {
                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;

                    var actionBooking = ParamIn.bData as ActionBookingGolfCourseRt;
                    var _bookingResult = new GetBookingResult();
                    var _bookingGolfCourseResult = new GetBookingGolfCourseByBookingRidResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref _bookingResult);
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingGolfCourseResult, ref _bookingGolfCourseResult);
                    BookingResult = _bookingResult;
                    BookingGolfCourseResult = _bookingGolfCourseResult;

                    await UpdateBookingData();
                    UpdateBookingGolfCourseData();

                    UcStrCounterAndAccountVM.IsEnable = true;
                    UcDebitDateVM.IsEnable = true;
                    UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                    // Copy時不能有狀態，否則確認消費Button就會看得見（必須要保證保存一次之後才能確認）
                    BookingGolfCourseResult.wBookingStatus = string.Empty;

                    ParamIn.bActionType = ActionType.INSERT;
                }
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingGolfCourseResult.wBookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (PaymentMethod == "DC" && UcCashTransferVM.CashTransferLst_UserControlData?.Count > 0) {
                IsPaymentMethod_DC = false;
            }

            // 使用戶口Program Setting
            if (BookingGolfCourseResult.wPaymentMethod == "PR") {
                await this.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }

            if (BookingGolfCourseResult.wTravelAgencyRid > 0) {
                SelectedSupplier = this.SupplierLst?.FirstOrDefault(x => x.Key == BookingGolfCourseResult.wTravelAgencyRid.ToString());
            }

            // SMS keep status for checking
            __originalBookingStatus = BookingGolfCourseResult.wBookingStatus;
            __oldDepositAmt = BookingResult.wDepositAmt;

            KeepOldBookingResult();
            KeepOldBookingGolfCourseResult();

            base.Preload();

            UcStrCounterAndAccountVM.IsInitState = false;
            UcTravelPackageVM.IsInitState = false;
            this.IsDirty = false;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            if (BookingGolfCourseResult != null) {
                /*------- Status Management Comman Code Started ----*/
                TypeOfBooking = BookingType.GOLFCOURSE;
                BookingStatus = BookingGolfCourseResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                /*------- Status Management Comman Code Ended ----*/

                LockUnLockFields(BookingGolfCourseResult.wBookingStatus);

                if (BookingGolfCourseResult.wBookingStatus?.ToUpper() == "RF")
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            if (this.IsBusy) return false;

            string _bookingStatus = BookingGolfCourseResult.wBookingStatus.IsNull("P");
            if (_bookingStatus == "C" && __originalBookingStatus != "C"
                && BookingResult.wDepositAmt > 0
                && Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }
            if (_bookingStatus == "C"
                && __oldDepositAmt > 0
                && UcDebitDateVM.wDebitDate.GetValueOrDefault().Date != UcStrCounterAndAccountVM.wDepositDebitDate.GetValueOrDefault().Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            if (!BeforeSaveBookingResult()) {
                return false;
            }
            else if (!BeforeSaveBookingGolfCourseResult()) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (BookingResult != null && BookingGolfCourseResult != null && !this.IsBusy) {
                var hasError = await SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    this.PreCheckUpdateActionBar();
                    base.Run_SaveCommand();
                }
            }
        }

        public override void Run_CancelCommand() {
            BookingGolfCourseResult.wBookingStatus = "CL";
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;
        }

        public override async void Run_UnqualifiedCommand() {
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (__oldBookingResult != null && __oldBookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcDebitDateVM.wDebitDate).Date < __oldBookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }

            if (this.BookingResult.RowID > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResult.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.GOLFBOOKINGDTL };
                CreatePopup(typeof(UnqualifiedDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingGolfCourseResult.wUnqualifiedRid = _param.bRowID;
                    BookingGolfCourseResult.wBookingStatus = "UQ";
                    UcDebitDateVM.Status = BookingGolfCourseResult.wBookingStatus;
                    UcDebitDateVM.IsDebitDateEnable = false;
                    UcDebitDateVM.IsExpenseDateEnable = true;
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                    this.UpdatePassengerStatus(BookingGolfCourseResult.wBookingStatus);

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Update this.BookingResult
                        this.SetBookingResult();
                        // Save Result
                        var hasError = await this.SaveBookingResult(_result.wUpdBy);
                        if (!hasError) {
                            this.PreCheckUpdateActionBar();
                            base.Run_SaveCommand();
                        }
                    }
                }
            }
        }

        public override void Run_ConfirmPaymentCommand() {
            string _oldBookingStatus = BookingGolfCourseResult.wBookingStatus;
            BookingGolfCourseResult.wBookingStatus = "C";

            if (!BeforeSaveBookingResult() || !BeforeSaveBookingGolfCourseResult()) {
                BookingGolfCourseResult.wBookingStatus = _oldBookingStatus;
            }
            else {
                //取消按金金額
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcDebitDateVM.IsOtherReasonVisible = false;
                UcDebitDateVM.IsCancelVisible = false;

                this.UpdatePassengerStatus(BookingGolfCourseResult.wBookingStatus);
            }
        }

        public override void Run_RefundCommand() {
            BookingGolfCourseResult.wBookingStatus = "RF";
            UcDebitDateVM.Status = BookingGolfCourseResult.wBookingStatus;
            UcDebitDateVM.IsDebitDateEnable = false;
            UcDebitDateVM.IsExpenseDateEnable = true;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelReasonEnable = true;
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

            this.UpdatePassengerStatus(BookingGolfCourseResult.wBookingStatus);
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__oldBookingGolfCourseResult != null) {
                    if (__oldBookingGolfCourseResult.wOrderNo != BookingGolfCourseResult.wOrderNo ||
                        __oldBookingGolfCourseResult.wGolfCourse != BookingGolfCourseResult.wGolfCourse ||
                       __oldBookingGolfCourseResult.wApplyDate != BookingGolfCourseResult.wApplyDate ||
                       __oldBookingGolfCourseResult.wGolfExpType != BookingGolfCourseResult.wGolfExpType ||
                       __oldBookingGolfCourseResult.wHoles != BookingGolfCourseResult.wHoles ||
                       __oldBookingGolfCourseResult.wDisplayName != BookingGolfCourseResult.wDisplayName ||
                       __oldBookingGolfCourseResult.wTotalCost != BookingGolfCourseResult.wTotalCost ||
                       __oldBookingGolfCourseResult.wUseBlackCard != BookingGolfCourseResult.wUseBlackCard ||
                       __oldBookingGolfCourseResult.wUseAgencyCourse != BookingGolfCourseResult.wUseAgencyCourse ||
                       __oldBookingGolfCourseResult.wDisplayAgencyCourse != BookingGolfCourseResult.wDisplayAgencyCourse ||
                       __oldBookingGolfCourseResult.wRemark != BookingGolfCourseResult.wRemark ||
                       __oldBookingGolfCourseResult.wBookingStatus != BookingGolfCourseResult.wBookingStatus)
                        IsDirty = true;
                }
            }
            return base.Before_CloseCommand();
        }

        public override async void Run_DelCommand() {
            var hasError = await this.DeleteBookingResult();
            if (!hasError) {
                base.Run_DelCommand();
                base.Run_CloseCommand();
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpense(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "ROOMBOOKINGDETAILS":
                    OnDeletePassenger(pParam.bData as GetPassengerByBookingRidResult);
                    break;
            }
        }
        #endregion

        #region Load DropDown
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _supplierLst = null;
                ObservableCollection<Option> _holeLst = null;
                ObservableCollection<Option> _golfCourseLst = null;
                ObservableCollection<Option> _otherExpLst = null;
                ObservableCollection<Option> _golfExpTypeLst = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                         () => this.LoadProgramAgentLst(),
                         () => _golfCourseLst = GolfCourseList.GetGolfCourseLst(false),
                         () => _paymentMethodLst = Utils.GetLookupList("PAYMENT_TYPE"),
                         () => _giftReasonLst = Utils.GetLookupList(CRMConstant.GiftReason),
                         () => _holeLst = new ObservableCollection<Option>(CRMGolfHoleLst.Options),
                         () => _otherExpLst = Utils.GetLookupList("GOLF_OTHER_EXP"),
                         //GolfCourse Tranvel would fix
                         () => _supplierLst = TravelAgencyList.GetGolfCoursTravelAgencyLst(),
                         () => _golfExpTypeLst = new ObservableCollection<Option>(CRMGolfExpTypeLst.Options));
                });

                PaymentMethodLst = new ObservableCollection<Option>(_paymentMethodLst.Foreach(item => item.IsEnabled = item.Key != "PR"));
                GiftReasonLst = _giftReasonLst;
                GolfCourseLst = _golfCourseLst;
                SupplierLst = _supplierLst;
                HoleLst = _holeLst;
                OtherExpLst = _otherExpLst;
                GolfExpTypeLst = _golfExpTypeLst;
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }
        private void LoadProgramAgentLst() {
            var _rt = new GetProgramAgentLstRt { bIp = LoginInfo.wCurrentIp };
            var _rp = this.__repository.GetProgramAgentLst(_rt);
            var _lst = new ObservableCollection<GetProgramAgentLstResult>();
            _lst.AddRange(_rp.wLst);

            this.__programAgentLst = new ReadOnlyCollection<GetProgramAgentLstResult>(_lst);
        }

        private async Task LoadProgramLst(string pAgentCodeIn) {
            var _rt = new GetProgramLstRt { pAgentCodeIn = pAgentCodeIn, bIp = LoginInfo.wCurrentIp };
            var _rp = await Task.Run(() => this.__repository.GetProgramLst(_rt));
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Key = item.RowID.ToString(), KeyID = item.RowID, Title = $"{item.wRefNo} - {item.wName}", IsEnabled = item.wStatus == "A" }).OrderBy(item => item.Title));

            this.ProgramLst = new ObservableCollection<Option>(_lst);
        }
        #endregion

        #region Load Booking
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;

            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingGolfCourseByBookingRidRp _golfCourseRp = null;

                    await Task.Run(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _golfCourseRp = this.LoadBookingGolfCourseData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadBookingGolfCourseDataCallback(_golfCourseRp);

                    // load eBooking、eBookingGolfCourse失敗，不再load其他數據
                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                }
                catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wGolfCourseBookingNo, ParamIn.bActionType.ToString(), e.Message));
                }
            }
            else {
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
                    }
                    else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        private GetBookingGolfCourseByBookingRidRp LoadBookingGolfCourseData(long pBookingRid) {
            var _rt = new GetBookingGolfCourseByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingGolfCourseByBookingRid(_rt);
        }

        private bool LoadBookingGolfCourseDataCallback(GetBookingGolfCourseByBookingRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingGolfCourseResult = _rp.wLst.First();

                        BookingGolfCourseResult.wApplyDate = BookingGolfCourseResult.wApplyDateTime.TryParse<DateTime>(BookingGolfCourseResult.wApplyDate);
                        BookingGolfCourseResult.wTeeOffDate = BookingGolfCourseResult.wTeeOffDateTime.TryParse<DateTime>(BookingGolfCourseResult.wTeeOffDate);

                        this.__oldBookingStatus = BookingGolfCourseResult.wBookingStatus; // 唯一设置此值的地方

                        hasError = false;
                    }
                    else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }

            return hasError;
        }

        private async Task LoadBookingRelatedData(long pBookingRid) {
            GetPassengerByBookingRidRp _passengerRp = null;
            GetAdditionalExpenseByBookingRidRp _addExpRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                     () => _passengerRp = LoadPassengerData(pBookingRid),
                     () => _addExpRp = LoadAdditionalExpenseData(pBookingRid));
            });

            this.LoadAdditionalExpenseDataCallback(_addExpRp);
            this.LoadPassengerDataCallback(_passengerRp);

            this.LoadBookingRelatedExpTran(pBookingRid);
            this.LoadCashTransfer(pBookingRid);
        }

        private GetPassengerByBookingRidRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = pBookingRid,
                pType = BookingType.GOLFCOURSE.ToString(),
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerDataCallback(GetPassengerByBookingRidRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _rp.wLst.Foreach(item => item.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == item.wPersonRole.Trim())?.wTitle);

                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>(_rp.wLst);
            }
            else {
                PassengerLst = new ObservableCollection<GetPassengerByBookingRidResult>();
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
                        wCurrencyName = item.wCurrencyName,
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
                        wCreatedByCName = item.wCreatedByCName,
                        wUpdByCName = item.wUpdByCName,
                        wAgentCode_Display = item.wDebitAccount,
                        wAgentCodeIn = item.wAgentCodeIn,
                        wSpaRid = item.wSpaRid,
                        wRestaurantRid = item.wRestaurantRid,
                        wOtherReason = item.wOtherReason.IsNull(string.Empty),
                        wTravelAgencyRid = item.wTravelAgencyRid,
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

            bool _oldIsInitState = IsInitState;
            this.IsInitState = true;
            this.UpdateAdditionalFee();
            this.ShowAddionalExpInProgressMsg();
            this.IsInitState = _oldIsInitState;
        }

        private void LoadBookingRelatedExpTran(long pBookingRid) {
            UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
            UcBookingRelatedExpTranVM.Status = 'A';
            UcBookingRelatedExpTranVM.LoadData();
        }

        private async void LoadCashTransfer(long pBookingRid) {
            UcCashTransferVM.BookingRid = pBookingRid;
            await UcCashTransferVM.LoadData();
        }

        #endregion

        #region Save Booking
        private async Task<bool> SaveBookingResult(long pUpdBy) {
            var hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new ActionBookingGolfCourseRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pBookingResult = this.SetBookingResult(BookingGolfCourseResult.wBookingStatus, pUpdBy);
                    _rt.pBookingGolfCourseResult = this.SetBookingGolfCourseResult(BookingGolfCourseResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerLst = this.SetPassengerResult(BookingGolfCourseResult.wBookingStatus, pUpdBy);
                    _rt.pPassengerTravelDocLst = this.SetPassengerTravelDocResult(pUpdBy);
                    //获取扣數櫃台的貨幣
                    _rt.pBookingGolfCourseResult.wCurrCode = this.GetDebitCounterCurrrCode(BookingResult.wDebitCounterRid);

                    _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    //_rt.pBookingGolfCourseResult.wApplyDateTime = _rt.pBookingGolfCourseResult.wApplyDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    //_rt.pBookingGolfCourseResult.wArrivalDateTime = _rt.pBookingGolfCourseResult.wArrivalDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);
                    //_rt.pBookingGolfCourseResult.wDepartDateTime = _rt.pBookingGolfCourseResult.wDepartDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                    this.SetDefualtValue(_rt);

                    var _rp = await Task.Run(() => __repository.ActionBookingGolfCourse(_rt, ParamIn.bActionType));

                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking GolfCourse", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                    else {
                        hasError = false;

                        var pBookingRid = _rp.wBookingRid;

                        if (pBookingRid > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                            IsInitState = true;

                            await this.LoadData(pBookingRid);
                            await UpdateBookingData();
                            UcDebitDateVM.Status = BookingGolfCourseResult.wBookingStatus;
                            PaymentMethod = BookingGolfCourseResult.wPaymentMethod;

                            TaskSheetLstRt.pRelatedRid = pBookingRid;
                            TaskSheetLstRt.pRelatedType = "eBooking";

                            GetDocumentByRefTableRt.pRefRID = pBookingRid;
                            GetDocumentByRefTableRt.pRefTable = "eBooking";

                            // Booking Related Expenses Transaction
                            UcBookingRelatedExpTranVM.BookingRid = pBookingRid;
                            UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            UcBookingRelatedExpTranVM.Status = 'A';
                            UcBookingRelatedExpTranVM.LoadData();

                            UcCashTransferVM.BookingRid = pBookingRid;
                            await UcCashTransferVM.LoadData();

                            __oldDepositAmt = BookingResult.wDepositAmt;
                            this.KeepOldBookingResult();
                            this.KeepOldBookingGolfCourseResult();

                            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(BookingGolfCourseResult.wBookingStatus));

                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                            if (ParamIn.bActionType == ActionType.INSERT) {
                                ParamIn.bActionType = ActionType.UPDATE;
                            }

                            this.IsInitState = false;
                            this.IsDirty = false;

                            // Send SMS
                            //----------------------------------------------------------
                            if (ParamIn.bActionType != ActionType.INSERT) {
                                if (BookingGolfCourseResult.wBookingStatus != __originalBookingStatus &&
                                    (BookingGolfCourseResult.wBookingStatus == "C" || BookingGolfCourseResult.wBookingStatus == "RF")) {
                                    string _smsTemplateType = "";

                                    if (BookingGolfCourseResult.wBookingStatus == "C")
                                        //TODO : sms template
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_GOLFCOURSEBOOKING;
                                    else if (BookingGolfCourseResult.wBookingStatus == "RF")
                                        _smsTemplateType = SMSTemplateType.SMS_CRM_GOLFCOURSEBOOKING_REFUND;

                                    try {
                                        CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                            bPageActionType = _smsTemplateType,
                                            bRowID = pBookingRid,
                                            bRefNo = "SMS_CRM_GOLFCOURSEBOOKING",
                                            bGuid = __nonceGuid
                                        }, true);

                                        __originalBookingStatus = BookingGolfCourseResult.wBookingStatus;
                                    }
                                    catch (Exception e) {
                                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), e.Message));
                                    }
                                }
                            }
                        }
                    }
                }
                catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking GolfCourse", ParamIn.bActionType.ToString(), e.Message));
                }
                finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _bookingResult = new SetBookingResult() {
                RowID = BookingResult.RowID,
                wBookingType = "Golf_Course",
                wRefNo = BookingResult.wRefNo,
                wGUID = Guid.NewGuid(),
                wReqCounterRid = BookingResult.wReqCounterRid,
                wDebitCounterRid = BookingResult.wDebitCounterRid,
                wReqAgentCodeIn = BookingResult.wReqAgentCodeIn,
                wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                wReqCustomerRid = BookingResult.wReqCustomerRid,
                wDebitCustomerRid = BookingResult.wDebitCustomerRid,
                wReqDepartment = BookingResult.wReqDepartment,
                wReqUserRid = BookingResult.wReqUserRid,
                wAsstBooker = BookingResult.wAsstBooker.IsNull(string.Empty),
                wAssBookerTel = BookingResult.wAssBookerTel.IsNull(string.Empty),
                wApprovalAgentCodeIn = BookingResult.wApprovalAgentCodeIn,
                wDebitDt = BookingResult.wDebitDt,
                wDebitDate = UcDebitDateVM.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wExpDt = BookingResult.wExpDt,
                wExpDateTime = UcDebitDateVM.wExpenseDateTime?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME),
                wCancelDt = BookingResult.wCancelDt,
                wCancelDate = UcDebitDateVM.wCancelDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wCancelBy = pUpdBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDebitDate = UcDebitDateVM.wCancelDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE),
                wCancelReasonCd = BookingResult.wCancelReasonCd,
                wOtherReason = BookingResult.wOtherReason.IsNull(string.Empty),
                wCrtBy = BookingResult.RowID > 0 ? BookingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingResult.RowID > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = !UcTravelPackageVM.IsUseTravelPackage ? 0 : UcTravelPackageVM.wTravePkgRid.TryParse<long>(0),
                wEventCodeRid = UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = BookingResult.wDepositAmt,
                wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today,
                wGiftReasonCd = SelectedGiftReasonCd,
                wBookingStatus = pBookingStatus,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
            };

            _bookingResult.wDepositDebitDate = _bookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);

            return _bookingResult;
        }
        private SetBookingResult SetBookingResult(GetBookingGolfCourseByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetBookingGolfCourseResult SetBookingGolfCourseResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            return new GetBookingGolfCourseResult {
                RowID = BookingGolfCourseResult.RowID,
                wBookingRid = BookingGolfCourseResult.wBookingRid,
                wGolfCourse = BookingGolfCourseResult.wGolfCourse,
                wHoles = BookingGolfCourseResult.wHoles,
                wTravelAgencyRid = BookingGolfCourseResult.wTravelAgencyRid,
                wOrderNo = BookingGolfCourseResult.wOrderNo.IsNull(string.Empty),
                wRelatedOrderNo = RelatedOrderNo.IsNull(string.Empty),
                wApplyDate = BookingGolfCourseResult.wApplyDate,
                wTeeOffDate = BookingGolfCourseResult.wTeeOffDate,
                wDisplayName = BookingGolfCourseResult.wDisplayName.IsNull(string.Empty),
                wConfirmCode = BookingGolfCourseResult.wConfirmCode.IsNull(string.Empty),
                wCarNo = BookingGolfCourseResult.wCarNo.IsNull(string.Empty),
                wGolfExpType = BookingGolfCourseResult.wGolfExpType,
                wOtherExpType = BookingGolfCourseResult.wOtherExpType,
                wOccupancy = BookingGolfCourseResult.wOccupancy,
                wCurrCode = BookingGolfCourseResult.wCurrCode,
                wPaymentMethod = PaymentMethod.IsNull(string.Empty),
                wReceiptNo = ReceiptNo.IsNull(string.Empty),
                wExpenseAmt = BookingGolfCourseResult.wExpenseAmt,
                wTotalAmt = TotalAmount.GetValueOrDefault(0),
                wTotalCost = BookingGolfCourseResult.wTotalCost,
                wAdditionalExp = BookingGolfCourseResult.wAdditionalExp,
                wQuantity = Quantity,
                wRemark = BookingGolfCourseResult.wRemark.IsNull(string.Empty),
                wUseBlackCard = BookingGolfCourseResult.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wUnqualifiedRid = BookingGolfCourseResult.wUnqualifiedRid,
                wStatus = 'A',
                wBookingStatus = pBookingStatus,
                wOldBookingStatus = this.__oldBookingStatus, // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                wCrtBy = BookingGolfCourseResult.RowID > 0 ? BookingGolfCourseResult.wCrtBy : pUpdBy,
                wCrtDt = BookingGolfCourseResult.RowID > 0 ? BookingGolfCourseResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wUseAgencyCourse = UseAgencyCourse ? 'Y' : 'N',
                wDisplayAgencyCourse = DisplayAgencyCourse ? 'Y' : 'N',
                wDrivingRange = BookingGolfCourseResult.wDrivingRange == 'Y' ? 'Y' : 'N',
                wRentShaft = BookingGolfCourseResult.wRentShaft == 'Y' ? 'Y' : 'N',
                wSpecificCaddie = BookingGolfCourseResult.wSpecificCaddie == 'Y' ? 'Y' : 'N',
                wNoShareGroup = BookingGolfCourseResult.wNoShareGroup == 'Y' ? 'Y' : 'N',
                wExtendCart = BookingGolfCourseResult.wExtendCart == 'Y' ? 'Y' : 'N'
            };
        }
        public GetBookingGolfCourseResult SetBookingGolfCourseResult(GetBookingGolfCourseByBookingRidResult result, long pUpdBy) {
            return result == null ? null : new GetBookingGolfCourseResult {
                RowID = result.RowID,
                wBookingRid = result.wBookingRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus, // 此值不能为空
                wStatus = 'T',
                wUpdBy = pUpdBy
            };
        }

        private GetPassengerDetailsResult[] SetPassengerResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var _passengerLst = new List<GetPassengerDetailsResult>();
            _passengerLst.AddRange(PassengerLst.Select(item => new GetPassengerDetailsResult() {
                RowID = item.RowID,
                wBookingRid = item.wBookingRid,
                wRoomBookingRid = -1,
                wPersonRid = item.wPersonRid,
                wClientTicketNo = item.wClientTicketNo.IsNull(string.Empty),
                wStatus = item.wStatus.IsNull(string.Empty),
                wRemark = item.wRemark.IsNull(string.Empty),
                wRequesterAcc = item.wRequesterAcc > 0 ? item.wRequesterAcc : -1,
                wTakeOffDt = item.wTakeOffDt,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCrtBy = pUpdBy,
                wCrtDt = RollsMary.Share.Utils.Now,
                wType = PASSENGER_TYPE.GOLFCOURSE,
                wAmount = item.wAmount,
                wCost = item.wCost,
                wPassengerSeqNo = item.wPassengerSeqNo,
                wCancelBy = item.wCancelBy,
                wCancelDebitDt = item.wCancelDebitDt,
                wCancelDt = item.wCancelDt,
                wChangeOrderCount = item.wChangeOrderCount,
                wIsWaiting = 'N',
                wRouteRid = -1,
                wCancelReasonCd = item.wCancelReasonCd.IsNull(string.Empty),
                wOtherReason = item.wOtherReason.IsNull(string.Empty),
                wPassengerBookingStatus = item.wPassengerBookingStatus,
                //2024-09-23 Osborn add, CasinoCardRid
                wCasinoCardRid=item.wCasinoCardRid
            }));

            // 如果大单状态是 完成  小单的状态 也要变为 完成
            // 如果大单状态是 取消、退款、不達標  小单的状态 也要变为 取消
            //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
            //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
            var _passengerBookingStatus = new[] { "CL", "RF", "UQ" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            _passengerLst.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = _passengerBookingStatus);

            return _passengerLst.ToArray();
        }

        private SetPassengerTravelDocResult[] SetPassengerTravelDocResult(long pUpdBy) {
            return this.__setPassengerTravelDocLst?.Foreach(item => {
                item.wUpdBy = pUpdBy.ToString();
                item.wUpdDt = RollsMary.Share.Utils.Now;
            }).ToArray();
        }

        public void SetDefualtValue(ActionBookingGolfCourseRt rt) {
            string _bookingStatus = rt.pBookingGolfCourseResult.wBookingStatus.IsNull("P");

            if (_bookingStatus == "P" || _bookingStatus == "UQ" || _bookingStatus == "CL" || _bookingStatus == "RF") {
                rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment.IsNull("0");
                rt.pBookingGolfCourseResult.wPaymentMethod = rt.pBookingGolfCourseResult.wPaymentMethod.IsNull("DA");
                rt.pBookingGolfCourseResult.wOrderNo = rt.pBookingGolfCourseResult.wOrderNo.IsNull("0");
                rt.pBookingGolfCourseResult.wTravelAgencyRid = rt.pBookingGolfCourseResult.wTravelAgencyRid <= 0 ? 0 : rt.pBookingGolfCourseResult.wTravelAgencyRid;
                rt.pBookingGolfCourseResult.wGolfExpType = rt.pBookingGolfCourseResult.wGolfExpType.IsNull("COURSE");
                rt.pBookingGolfCourseResult.wApplyDate = rt.pBookingGolfCourseResult.wApplyDate.Date == DateTime.MinValue.Date ? DateTime.Now : rt.pBookingGolfCourseResult.wApplyDate;
                rt.pBookingGolfCourseResult.wCurrCode = rt.pBookingGolfCourseResult.wCurrCode.IsNull("HKD");
            }
        }
        #endregion

        #region Delete Booking
        private async Task<bool> DeleteBookingResult() {
            var hasError = true;

            try {
                // 檢查是否輸入經手人
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var result = __oldBookingGolfCourseResult;

                var _rt = new ActionBookingGolfCourseRt {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pBookingGolfCourseResult = SetBookingGolfCourseResult(result, _wUpdBy);

                var _rp = await Task.Run(() => __repository.ActionBookingGolfCourse(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Golf Course Delete", _rp.msg));
                }
                else {
                    hasError = false;
                }
            }
            catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Golf Course Delete", e.Message));
            }
            finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        //private SetBookingResult SetBookingResult(GetBookingGolfCourseByBookingRidResult result, long pUpdBy) {
        //    return result == null ? null : new SetBookingResult {
        //        RowID = result.wBookingRid,
        //        wCancelBy = pUpdBy,
        //        wUpdBy = pUpdBy,
        //        wBookingStatus = "DL"
        //    };
        //}

        //public GetBookingGolfCourseResult SetBookingGolfCourseResult(GetBookingGolfCourseByBookingRidResult result, long pUpdBy) {
        //    return result == null ? null : new GetBookingGolfCourseResult {
        //        RowID = result.RowID,
        //        wBookingRid = result.wBookingRid,
        //        wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
        //        wOldBookingStatus = result.wBookingStatus, // 此值不能为空
        //        wStatus = 'T',
        //        wUpdBy = pUpdBy
        //    };
        //}
        #endregion

        #region Copy Booking
        private void CopyBooking(object pRecord) {
            if (BookingGolfCourseResult.RowID < 1) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingLeadingFirst);
                return;
            }
            Before_CloseCommand();
            base.Run_CloseCommand();

            var actionBooking = new ActionBookingGolfCourseRt() { bIp = LoginInfo.wCurrentIp };
            actionBooking.pBookingResult = new SetBookingResult() {
                wBookingType = BookingResult.wBookingType,
                wRefNo = string.Empty,
                wReqCounterRid = BookingResult.wReqCounterRid,
                wDebitCounterRid = BookingResult.wDebitCounterRid,
                wReqAgentCodeIn = BookingResult.wReqAgentCodeIn,
                wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                wReqCustomerRid = BookingResult.wReqCustomerRid,
                wDebitCustomerRid = BookingResult.wDebitCustomerRid,
                wReqDepartment = BookingResult.wReqDepartment,
                wReqUserRid = BookingResult.wReqUserRid,
                wAsstBooker = BookingResult.wAsstBooker.IsNull(string.Empty),
                wAssBookerTel = BookingResult.wAssBookerTel.IsNull(string.Empty),
                wApprovalAgentCodeIn = BookingResult.wApprovalAgentCodeIn,
                wDebitDt = BookingResult.wDebitDt,
                wExpDt = BookingResult.wExpDt,
                wUseTravelPkg = UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = UcTravelPackageVM.IsUseTravelPackage ? UcTravelPackageVM.wTravePkgRid.TryParse<long>(0) : 0,
                wEventCodeRid = UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wDepositAmt = 0,
                wDepositDebitDt = DateTime.Now.Date,
                wCoordinator = UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = BookingResult.wProgramCentreRid
            };
            actionBooking.pBookingGolfCourseResult = new GetBookingGolfCourseResult() {
                RowID = -1,
                wBookingRid = -1,
                wTravelAgencyRid = BookingGolfCourseResult.wTravelAgencyRid == 0 ? -1 : BookingGolfCourseResult.wTravelAgencyRid,
                wOrderNo = BookingGolfCourseResult.wOrderNo.IsNull(string.Empty),
                wRelatedOrderNo = RelatedOrderNo.IsNull(string.Empty),
                wApplyDate = BookingGolfCourseResult.wApplyDate,
                wTeeOffDate = BookingGolfCourseResult.wTeeOffDate,
                wDisplayName = BookingGolfCourseResult.wDisplayName.IsNull(string.Empty),
                wCarNo = BookingGolfCourseResult.wCarNo.IsNull(string.Empty),
                wGolfExpType = BookingGolfCourseResult.wGolfExpType,
                wOtherExpType = BookingGolfCourseResult.wOtherExpType,
                wOccupancy = BookingGolfCourseResult.wOccupancy,
                wCurrCode = BookingGolfCourseResult.wCurrCode,
                wPaymentMethod = PaymentMethod,
                wReceiptNo = ReceiptNo.IsNull(string.Empty),
                wExpenseAmt = BookingGolfCourseResult.wExpenseAmt,
                wTotalAmt = TotalAmount.GetValueOrDefault(0),
                wTotalCost = BookingGolfCourseResult.wTotalCost,
                wAdditionalExp = 0,
                wQuantity = Quantity,
                wRemark = BookingGolfCourseResult.wRemark.IsNull(string.Empty),
                wUseBlackCard = BookingGolfCourseResult.wUseBlackCard == 'Y' ? 'Y' : 'N',
                wStatus = 'A',
                wBookingStatus = "P"
            };

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(GolfBookingDtlView), string.Empty, _param, true, _param.bActionType);
        }
        #endregion

        #region CashTransfer
        private async void AddCashTransfer() {
            if (__oldBookingGolfCourseResult.wPaymentMethod == PaymentMethod &&
                BookingResult.RowID > 0 &&
                BookingResult.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResult.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                var _result = new GetBookingByCashTransferResult() {
                    RowID = BookingResult.RowID,
                    wDebitAgentCodeIn = BookingResult.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();

                if (UcCashTransferVM.CashTransferLst_UserControlData?.Count() > 0) {
                    ReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(item => item.wRefNo));
                    IsPaymentMethod_DC = false;
                }
            }
            else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingPickUpFirst);
            }
        }

        private async void EditCashTransfer(object pRecord) {
            var _result = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), string.Empty, _param, true, ActionType.UPDATE);

            UcCashTransferVM.BookingRid = BookingGolfCourseResult.wBookingRid;
            await UcCashTransferVM.LoadData();
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResult.RowID > 0) {
                var _result = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResult.wDebitAgentCodeIn, wCrtDt = BookingResult.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _result, bFunctionCd = FunctionCd, bRowID = BookingResult.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);

                if (!string.IsNullOrEmpty(_param.bRefNo) && ReceiptNo != _param.bRefNo)
                    ReceiptNo = _param.bRefNo;

                UcCashTransferVM.BookingRid = BookingResult.RowID;
                await UcCashTransferVM.LoadData();
            }
            else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }
        #endregion

        #region AdditonalExpense
        private async void AddAdditonalExpense() {
            if (BookingGolfCourseResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingPickUpFirst);
            }
            else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, null, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResult.RowID;
                _param.bMsg = "Pick Up";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.INSERT, true, false);

                this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingGolfCourseResult.wBookingRid)));
            }
        }

        private async void EditAdditonalExpense(object pRecord) {
            var _result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = _result.wBookingRefRid;
            _param.bMsg = "Pick Up";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, ActionType.UPDATE, true, false);

            this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingGolfCourseResult.wBookingRid)));
        }

        private void DeleteAdditonalExpense(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private async void OnDeleteAdditionalExpense(AdditionalExpensesDetails result) {
            // Check經手人，如果沒有，提示經手人錯誤
            long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
            if (_wUpdBy <= 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissActionCode);
            }
            else {
                var _rt = new ActionBookingAdditionalExpensesRt() {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(result, _wUpdBy);
                _rt.pVoucherLst = null;

                var _rp = await Task.Run(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ActionType.DELETE.ToString(), _rp.msg));
                }
                else {
                    this.LoadAdditionalExpenseDataCallback(await Task.Run(() => LoadAdditionalExpenseData(BookingGolfCourseResult.wBookingRid)));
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
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }

        private void UpdateAdditionalFee() {
            if (UcAdditionalExpensesLstVM.AdditionalExpensesList?.Count > 0) {
                var _lst = UcAdditionalExpensesLstVM.AdditionalExpensesList.Where(x => x.wBookingStatus.ToUpper().Equals("C") || x.wBookingStatus.ToUpper().Equals("P"));
                BookingGolfCourseResult.wAdditionalExp = _lst.Sum(x => x.wTotalAmt);
            }
            else {
                BookingGolfCourseResult.wAdditionalExp = 0;
            }
        }

        // 未完成其他消费数量
        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            var _unCompletedCount = UcAdditionalExpensesLstVM?.AdditionalExpensesList?.Count(x => x.wBookingStatus == "P");
            if (_unCompletedCount > 0) {
                if (pDisplayMsg && BookingGolfCourseResult.wBookingStatus == "C")
                    ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount));
                else
                    AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _unCompletedCount);
            }
            else
                AddionalExpInProgressMsg = string.Empty;
        }
        #endregion

        #region Passenger
        private void AddPassenger() {
            if (BookingResult.RowID > 0 && BookingGolfCourseResult.wBookingRid > 0) {
                UcPassengerInfoModel _passenger = SetPassengerDetails(null);
                _passenger.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.ReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested.TryParse<long>();

                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bData = _passenger;
                _param.bMsg = BookingType.GOLFCOURSE.ToString();
                _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
                CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.INSERT, true, false);

                if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                    SetPassengerLst(_param);
                }
            }
            else {
                ShowMessage(DialogType.Information, Lang.Msg_SaveBookingValidationMessage);
            }
        }

        private void EditPassenger(GetPassengerByBookingRidResult result) {
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bData = SetPassengerDetails(result);
            _param.bMsg = BookingType.GOLFCOURSE.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), string.Empty, _param, true, ActionType.UPDATE);

            if (_param.bPageActionType.Equals(ViewModelCode.UCPASSENGERINFO) && _param.bData != null) {
                SetPassengerLst(_param);
            }
        }

        private UcPassengerInfoModel SetPassengerDetails(GetPassengerByBookingRidResult result) {
            var _passenger = new UcPassengerInfoModel();

            _passenger.UcAirTicketRouteModelList = new List<UcAirTicketRouteModel>();
            _passenger.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;

            if (result != null) {
                //Opend Passenger Info Page from booking page to update data
                _passenger.GetPassengerDetailsResult = (GetPassengerByBookingRidResult)RollsMary.Share.Utils.CloneObject(result);
                _passenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                _passenger.ReqAgentCodeIn = result.wRequesterAcc;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, result.wPassengerSeqNo);
                _passenger.wPassengerSeqNo = result.wPassengerSeqNo.GetValueOrDefault(0);

                var _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                if (this.__setPassengerTravelDocLst?.Count > 0)
                    _setPassengerTravelDocLst.AddRange(this.__setPassengerTravelDocLst.Where(x => x.wPassengerDetailsRid == result.RowID || x.wPassengerDetailsRid == result.wPassengerSeqNo));

                _passenger.SetPassengerTravelDocResult = _setPassengerTravelDocLst;
            }
            else {
                _passenger.GetPassengerDetailsResult = new GetPassengerByBookingRidResult() {
                    RowID = 0,
                    wStatus = "A",
                    wPassengerBookingStatus = string.Empty,
                    wCrtDt = RollsMary.Share.Utils.Now
                };

                _passenger.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = (PassengerLst.Max(x => x.wPassengerSeqNo) ?? 0) + 1;
                _passenger.BookingRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);
            }

            _passenger.BookingType = BookingType.GOLFCOURSE;
            _passenger.wDebitDt = UcDebitDateVM.wDebitDate;
            _passenger.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _passenger.BookingRid = BookingGolfCourseResult.wBookingRid;
            _passenger.BookingStatus = BookingGolfCourseResult.wBookingStatus;

            return _passenger;
        }

        private void SetPassengerLst(ModelBase pRtn) {
            var _passenger = pRtn.bData as UcPassengerInfoModel;

            if (_passenger != null) {
                // 刪除舊的緩存記錄
                if (_passenger.GetPassengerDetailsResult.RowID > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.RowID == _passenger.GetPassengerDetailsResult.RowID));
                }
                else if (PassengerLst.Count > 0) {
                    PassengerLst.Remove(PassengerLst.FirstOrDefault(x => x.wPassengerSeqNo == _passenger.GetPassengerDetailsResult.wPassengerSeqNo));
                }

                _passenger.GetPassengerDetailsResult.wBookingRid = BookingGolfCourseResult.wBookingRid;
                _passenger.GetPassengerDetailsResult.wRefNo = Utils.GetPassengerRefNo(BookingResult.wRefNo, _passenger.GetPassengerDetailsResult.wPassengerSeqNo);

                PassengerLst.Add(_passenger.GetPassengerDetailsResult);

                // 旅遊證件
                if (_passenger.SetPassengerTravelDocResult?.Count > 0) {
                    var _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (this.__setPassengerTravelDocLst?.Count > 0) {
                        _passengerTravelDocLst = this.__setPassengerTravelDocLst;
                        SetPassengerTravelDocResult doc = null;
                        while ((doc = _passengerTravelDocLst.FirstOrDefault(x => x.wSeqNo == _passenger.SetPassengerTravelDocResult[0].wSeqNo)) != null) {
                            _passengerTravelDocLst.Remove(doc);
                        }
                    }
                    _passengerTravelDocLst.AddRange(_passenger.SetPassengerTravelDocResult);

                    this.__setPassengerTravelDocLst = _passengerTravelDocLst;
                }

                Quantity = PassengerLst.Count;
                RefundBookingByPassengerBookingStatus();
            }
        }

        private void DeletePassenger(GetPassengerByBookingRidResult result) {
            Check_ActionCodeProcess("DELPASSENGER", new ModelBase() { bData = result }, "GOLFBOOKINGDTL");
        }

        private void OnDeletePassenger(GetPassengerByBookingRidResult result) {
            // 删除乘客
            int index = PassengerLst.IndexOf(result);
            if (index > -1) {
                PassengerLst[index].wPassengerBookingStatus = "DL";
                PassengerLst[index].wStatus = "T";
            }

            // 删除乘客旅游证件
            SetPassengerTravelDocResult doc = null;
            while ((doc = __setPassengerTravelDocLst?.FirstOrDefault(x => x.wSeqNo == result.wPassengerSeqNo)) != null) {
                __setPassengerTravelDocLst.Remove(doc);
            }

            RefundBookingByPassengerBookingStatus();
        }

        private void UpdatePassengerStatus(string pBookingStatus) {
            pBookingStatus = pBookingStatus.IsNull("P").ToUpper();

            var passengerBookingStatus = new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus) ? "CL" : pBookingStatus;
            this.PassengerLst.Where(item => item.wStatus == "A" && item.wPassengerBookingStatus != "DL").Foreach(item => item.wPassengerBookingStatus = passengerBookingStatus);
        }

        private void RefundBookingByPassengerBookingStatus() {
            if (PassengerLst.Count > 0 && PassengerLst.Count(x => x.wStatus == "A") == PassengerLst.Count(x => x.wStatus == "A" && x.wPassengerBookingStatus == "RF")) {
                Run_RefundCommand();
            }
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void SetExpAmt() {
            switch (PaymentMethod) {
                case "DA":
                //case "ST-CASH": //Sun Travel-Cash
                //case "ST-AP": //Sun Travel-Alipay
                //case "ST-BT": //Sun Travel-Bank Transfer
                //case "ST-CC": //Sun Travel-Credit Card
                //case "ST-WC": // Sun Travel-WeChat
                case "PR": //Program
                    BookingGolfCourseResult.wExpenseAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                case "GC": //Gifts from company
                    BookingGolfCourseResult.wExpenseAmt = TotalAmount.GetValueOrDefault(0);
                    break;
                default:
                    BookingGolfCourseResult.wExpenseAmt = 0;
                    break;
            }
        }
        private async void SetProgramPaymentMethodValue() {
            var _programAgent = this.__programAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
            if (_programAgent != null) {
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = this.PRDebitAgentCode;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                await this.LoadProgramLst(_programAgent.wAgentCodeIn);
            }
            else {
                this.ProgramLst?.Clear();
            }
            this.SelectedProgram = this.ProgramLst?.Where(item => item.Key.TryParse<long>() > 0 && item.IsEnabled).FirstOrDefault();
        }
        private async Task UpdateBookingData() {
            UcStrCounterAndAccountVM.IsEditMode = true;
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
                BookingResult.wDepositAmt,
                BookingResult.wDepositDebitDt);
            UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
            UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

            UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
            UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
            UcDebitDateVM.Status = BookingGolfCourseResult.wBookingStatus;
            UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
            UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
            UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;
            SelectedGiftReasonCd = BookingResult.wGiftReasonCd;

            //Assign Travel Package Id
            UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y';
            UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
            UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
            if (UcTravelPackageVM?.EventCodeLst?.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.FirstOrDefault(x => x.Key == UcTravelPackageVM.wEventCodeRid.ToString());
            }

        }

        private void UpdateBookingGolfCourseData() {
            Quantity = BookingGolfCourseResult.wQuantity;
            RelatedOrderNo = BookingGolfCourseResult.wRelatedOrderNo;

            PaymentMethod = BookingGolfCourseResult.wPaymentMethod;
            ReceiptNo = BookingGolfCourseResult.wReceiptNo;
            TotalAmount = BookingGolfCourseResult.wTotalAmt;


            UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingGolfCourseResult.wUpdByCName;
            UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingGolfCourseResult.wUpdDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingGolfCourseResult.wCrtDt;
            UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingGolfCourseResult.wCreatedByCName;
            UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
        }

        private async Task UpdateBookingDetailByTravelPkg(ActionBookingTravelPkgRt pTravelPkg) {
            var pBookingResult = pTravelPkg?.pBookingResult;

            if (pBookingResult != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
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
                    pBookingResult.wCoordinator,
                    pBookingResult.wIsUser,
                    pBookingResult.wUser,
                    pBookingResult.wAsstBookerEmail,
                    pBookingResult.wDeptFollwedCd,
                    pBookingResult.wStaffFollwedRid,
                    pBookingResult.wStaffTelephone,
                    pBookingResult.wOwnerAuthTelephone);

                UcDebitDateVM.wDebitDate = pBookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = pBookingResult.wExpDt;
            }
        }

        private void SetDefaultValueForTravelPkg() {
            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsEnable = true;
            UcDebitDateVM.IsEnable = true;

            UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            PaymentMethod = "DA";
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void LockUnLockFields(string pBookingStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            UcAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            UcAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            if (ParamIn.bActionType == ActionType.UPDATE)
                this.SetCopyButtonVisible();

            // Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;

            if (string.IsNullOrEmpty(pBookingStatus)) {
                IsAdditionalEnable = true;
                //copy 時無設置狀態
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                IsPaymentMethod_DC = true;
                IsProgramIDEnabled = true;
                return;
            }
            // In progress
            if (pBookingStatus.ToLower().Equals("p")) {
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = true;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = this.PaymentMethod != "PR";
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = true;
                UcStrCounterAndAccountVM.IsDebitClientEnable = true;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = true;
                UcTravelPackageVM.IsEnable = true;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;

                //Common Details
                IsFieldDisable = true;
                IsBookingCompleted = true;
                IsAdditionalEnable = true;
                IsPaymentMethod_DC = true;
                IsProgramIDEnabled = true;
            }
            else if (pBookingStatus.ToLower().Equals("c")) { // Completed
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = true;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                // Cancel control visible
                UcDebitDateVM.IsCancelVisible = false;

                //Common Fields
                IsFieldDisable = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = true;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            }
            else if (pBookingStatus.ToLower().Equals("cl") || pBookingStatus.ToLower().Equals("rf")) { // Cancelled or Refunded
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                //Debit Date Control
                UcDebitDateVM.IsCancelReasonEnable = true;
                UcDebitDateVM.IsCancelVisible = true;

                if (pBookingStatus.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
                }

                //Common Details
                IsFieldDisable = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = false;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            }
            else if (pBookingStatus.ToLower().Equals("uq")) { // unqualified
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcTravelPackageVM.IsEnable = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
                //Debit Date Control
                UcDebitDateVM.IsCancelReasonEnable = false;
                UcDebitDateVM.IsCancelVisible = false;

                // common Details
                IsFieldDisable = false;
                IsPaymentMethod_DC = false;
                IsBookingCompleted = false;
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            }
            else if (pBookingStatus.ToLower().Equals("dl")) {//delete
                IsCounterViewEnable = false;
                IsBookingEnable = false;
                IsClientEnable = false;
                IsAdditionalEnable = false;
                IsProgramIDEnabled = false;
            }
            else {
                //Service Counter Fields
                UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Common Fields
                IsAdditionalEnable = true;
                IsProgramIDEnabled = false;
            }
        }

        private void KeepOldBookingResult() {
            UcStrCounterAndAccountVM.SetOldObject();
            __oldBookingResult = (GetBookingResult)RollsMary.Share.Utils.CloneObject(BookingResult);
            if (__oldBookingResult != null)
                __oldBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
        }

        private void KeepOldBookingGolfCourseResult() {
            __oldBookingGolfCourseResult = (GetBookingGolfCourseByBookingRidResult)RollsMary.Share.Utils.CloneObject(BookingGolfCourseResult);
            __oldBookingGolfCourseResult.wCurrCode = BookingGolfCourseResult.wCurrCode;
            __oldBookingGolfCourseResult.wApplyDate = BookingGolfCourseResult.wApplyDate;
            __oldBookingGolfCourseResult.wTeeOffDate = BookingGolfCourseResult.wTeeOffDate;
            __oldBookingGolfCourseResult.wTotalAmt = TotalAmount.GetValueOrDefault(0);
            __oldBookingGolfCourseResult.wRelatedOrderNo = RelatedOrderNo;
            __oldBookingGolfCourseResult.wOccupancy = BookingGolfCourseResult.wOccupancy;
            __oldBookingGolfCourseResult.wQuantity = Quantity;
            __oldBookingGolfCourseResult.wReceiptNo = ReceiptNo;
            __oldBookingGolfCourseResult.wPaymentMethod = PaymentMethod;
            __oldBookingGolfCourseResult.wBookingStatus = BookingGolfCourseResult.wBookingStatus;
            __oldBookingGolfCourseResult.wGolfExpType = BookingGolfCourseResult.wGolfExpType;
            __oldBookingGolfCourseResult.wOtherExpType = BookingGolfCourseResult.wOtherExpType;
        }
        #endregion

        #region Validate Or Compare
        private void SetBookingResult() {
            long _rowId = BookingResult.RowID;
            string _refno = BookingResult.wRefNo;
            long _travelPackageId = BookingResult.wTravePkgRid;
            BookingResult = new GetBookingResult();
            BookingResult.RowID = _rowId;
            BookingResult.wRefNo = _refno;
            BookingResult.wTravePkgRid = _travelPackageId;
            BookingResult.wGUID = Guid.NewGuid();
            BookingResult.wBookingType = "Golf_Course";

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitStrCounter))
                BookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wReqStrCounter))
                BookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);

            BookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            BookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            BookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                BookingResult.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);

            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                BookingResult.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            BookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null
            //        && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        var staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            BookingResultData.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    BookingResultData.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            BookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            BookingResult.wAsstBooker = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.ComboText) ? string.Empty : UcStrCounterAndAccountVM.ComboText;
            BookingResult.wAssBookerTel = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAssistantBookerPhn) ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;
            BookingResult.wOtherReason = string.Empty;
            if (UcDebitDateVM.IsEnable) {
                BookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
                BookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;

                if ((BookingGolfCourseResult.wBookingStatus == "CL" || BookingGolfCourseResult.wBookingStatus == "RF")) {
                    BookingResult.wCancelDt = (DateTime)(UcDebitDateVM.wCancelDate);
                    BookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                    BookingResult.wCancelBy = LoginInfo.wUserRid;
                    BookingResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;
                }
                if (BookingGolfCourseResult.wBookingStatus == "RF") {
                    BookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
                }
            }
            //BookingResultData.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;

            BookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            BookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            BookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            BookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            BookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
            BookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            BookingResult.wDepositDebitDt = (DateTime)UcStrCounterAndAccountVM.wDepositDebitDate;
            BookingResult.wCoordinator = UcStrCounterAndAccountVM.wCoordinator;
            BookingResult.wIsUser = UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N';
            BookingResult.wUser = UcStrCounterAndAccountVM.wUser;
            BookingResult.wProgramCentreRid = (this.SelectedProgram?.Key).TryParse<long>();
        }

        private bool BeforeSaveBookingResult() {
            if (!ValidateAutoComplete()) return false;

            SetBookingResult();

            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wDebitServiceCounter)));
                return false;
            }
            else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            }
            else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wAccountRequest)));
                return false;
            }
            else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (BookingGolfCourseResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVisaApplication, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = BookingGolfCourseResult?.wBookingStatus ?? "P";
            if (tempStatus != "" && tempStatus != "P" && tempStatus != "UQ" && tempStatus != "CL" && tempStatus != "RF") {
                if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wDepReqForBooking)));
                    return false;
                }
                if ((!((!string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wTravelPackage)));
                    return false;
                }
                if ((PaymentMethod == "GC" || PaymentMethod == "GC0") && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
                if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wCoordinator)));
                    return false;
                }
                else if ((string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wUser)));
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

        private bool BeforeSaveBookingGolfCourseResult() {
            string tempStatus = BookingGolfCourseResult?.wBookingStatus ?? "P";
            if (tempStatus != "" && tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                if (string.IsNullOrWhiteSpace(PaymentMethod)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                }
                else if (string.IsNullOrWhiteSpace(BookingGolfCourseResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wOrderNo)));
                    return false;
                }
                else if (!(BookingGolfCourseResult.wTravelAgencyRid > 0)) {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.msgSupplierError)));
                    return false;
                }
                else if (!IsApplyDtValid) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wApplyDateTime)));
                    return false;
                }
                else if (string.IsNullOrWhiteSpace(BookingGolfCourseResult.wGolfExpType)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wGolfExpType)));
                    return false;
                }
                else if (TotalAmount == null || TotalAmount < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wTotalAmount)));
                    return false;
                }
                else if (BookingGolfCourseResult.wExpenseAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wExpAmount)));
                    return false;
                }
                else if (PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeGOLFBOOKING_Core, " " + Lang.wProgramID)));
                    return false;
                }
            }

            if (this.PaymentMethod == "PR" && UcStrCounterAndAccountVM.UcAgentVM1.AgentData?.wAgentCode_Old != this.PRDebitAgentCode) {
                ShowMessage(DialogType.Caution, Lang.msgProgramPayDebitAgentError);
                return false;
            }

            if (!UcDebitDateVM.ValidateCancelStatus(BookingGolfCourseResult.wBookingStatus, Lang.typeGOLFBOOKING_Core)) {
                return false;
            }

            if (string.IsNullOrEmpty(BookingGolfCourseResult.wGolfExpType)) {
                BookingGolfCourseResult.wGolfExpType = string.Empty;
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedStaffReq = UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().FirstOrDefault(obj => obj.Title == UcStrCounterAndAccountVM.StaffReqName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffReqName) && (UcStrCounterAndAccountVM.StaffReqLst == null || UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectStaffFoll = UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().FirstOrDefault(obj => obj.Title == UcStrCounterAndAccountVM.StaffFollName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.StaffFollName) && (UcStrCounterAndAccountVM.StaffFollLst == null || UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedDepartment = UcStrCounterAndAccountVM.DepartmentLst.FirstOrDefault(w => w.Title == UcStrCounterAndAccountVM.DepartmentName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DepartmentName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.FollowUpDeptCd = UcStrCounterAndAccountVM.DepartmentLst.FirstOrDefault(w => w.Title == UcStrCounterAndAccountVM.FollowUpDeptName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.FollowUpDeptName) && UcStrCounterAndAccountVM.DepartmentLst == null) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(dl => dl.Title == UcStrCounterAndAccountVM.DebitStrCounterName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.DebitStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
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
                    }
                    else {
                        UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(dl => dl.Title == UcStrCounterAndAccountVM.RequestedStrCounterName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.RequestedStrCounterName) && (UcStrCounterAndAccountVM.ServiceCountLst == null || UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            // 供應商
            if (SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(SupplierName) && SupplierLst?.Count > 0) {
                    if (SupplierLst.Count(obj => obj.Title == SupplierName) == 0) {
                        SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    }
                    else {
                        SelectedSupplier = SupplierLst.FirstOrDefault(dl => dl.Title == SupplierName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(SupplierName) && (SupplierLst == null || SupplierLst.Count == 0)) {
                    SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //球場
            if (SelectedGolfCourse == null) {
                if (!string.IsNullOrWhiteSpace(GolfCourseName) && GolfCourseLst?.Count > 0) {
                    if (GolfCourseLst.Count(obj => obj.Title == GolfCourseName) == 0) {
                        GolfCourseName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgGolfCourseError);
                        return false;
                    }
                    else {
                        SelectedGolfCourse = GolfCourseLst.FirstOrDefault(dl => dl.Title == GolfCourseName);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(GolfCourseName) && (GolfCourseLst == null || GolfCourseLst.Count == 0)) {
                    GolfCourseName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgGolfCourseError);
                    return false;
                }
            }
            // Program ID
            if (SelectedProgram == null) {
                if (!string.IsNullOrWhiteSpace(ProgramName)) {
                    SelectedProgram = ProgramLst?.FirstOrDefault(item => item.Title == ProgramName);
                    if (SelectedProgram == null) {
                        ProgramName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgProgramIDError);
                        return false;
                    }
                }
            }
            return true;
        }
        #endregion
    }
}
