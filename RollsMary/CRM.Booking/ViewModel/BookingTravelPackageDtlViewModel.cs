using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Provider;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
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
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    public class BookingTravelPackageDtlViewModel : BookingBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_ucStrCounterAndAccountVM != null) {
                _ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                _ucStrCounterAndAccountVM.PropertyChanged -= _ucStrCounterAndAccountVM_PropertyChanged;
                _ucStrCounterAndAccountVM.Cleanup();
            }
            if (__UcDebitDateVM != null) {
                __UcDebitDateVM.PropertyChanged -= __UcDebitDateVM_PropertyChanged;
                __UcDebitDateVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }

            if (__ucAdditionalExpensesLstVM != null)
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;

            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= __ucDocumentLstViewModel_PropertyChanged;

            if (__ucCashTransferVM != null) {
                __ucCashTransferVM.PropertyChanged -= __ucCashTransferVM_PropertyChanged;
                __ucCashTransferVM.Cleanup();
                __ucCashTransferVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingTravelPackageDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;
        private ObservableCollection<SeteVoucherResult> __oldVoucherLstData;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        private bool __isFisrtLoad = true;
        #endregion PRIVATE VARIABLES

        #region PROPERTY        
        private ActionBookingAdditionalExpensesRt __actionBookingAddExpResultData;
        public ActionBookingAdditionalExpensesRt ActionBookingAddExpResultData {
            get { return __actionBookingAddExpResultData; }
            set { Set(() => ActionBookingAddExpResultData, ref __actionBookingAddExpResultData, value); }
        }

        private ActionBookingAirTicketRt __actionBookingAirTicketResultData;
        public ActionBookingAirTicketRt ActionBookingAirTicketResultData {
            get { return __actionBookingAirTicketResultData; }
            set { Set(() => ActionBookingAirTicketResultData, ref __actionBookingAirTicketResultData, value); }
        }

        private ActionBookingFerryRt __actionBookingFerryResultData;
        public ActionBookingFerryRt ActionBookingFerryResultData {
            get { return __actionBookingFerryResultData; }
            set { Set(() => ActionBookingFerryResultData, ref __actionBookingFerryResultData, value); }
        }

        private ActionBookingHeliRt __actionBookingHeliResultData;
        public ActionBookingHeliRt ActionBookingHeliResultData {
            get { return __actionBookingHeliResultData; }
            set { Set(() => ActionBookingHeliResultData, ref __actionBookingHeliResultData, value); }
        }

        private ActionBookingLeadingRt __actionLeadingBookingResultData;
        public ActionBookingLeadingRt ActionLeadingBookingResultData {
            get { return __actionLeadingBookingResultData; }
            set { Set(() => ActionLeadingBookingResultData, ref __actionLeadingBookingResultData, value); }
        }

        private ActionBookingPickUpRt __actionPickUpBookingResultData;
        public ActionBookingPickUpRt ActionPickUpBookingResultData {
            get { return __actionPickUpBookingResultData; }
            set { Set(() => ActionPickUpBookingResultData, ref __actionPickUpBookingResultData, value); }
        }

        private ActionBookingPrivatePlaneRt __actionBookingPrivatePlaneResultData;
        public ActionBookingPrivatePlaneRt ActionBookingPrivatePlaneResultData {
            get { return __actionBookingPrivatePlaneResultData; }
            set { Set(() => ActionBookingPrivatePlaneResultData, ref __actionBookingPrivatePlaneResultData, value); }
        }

        private ActionBookingRestaurantSubRt __actionBookingRestaurantResultData;
        public ActionBookingRestaurantSubRt ActionBookingRestaurantResultData {
            get { return __actionBookingRestaurantResultData; }
            set { Set(() => ActionBookingRestaurantResultData, ref __actionBookingRestaurantResultData, value); }
        }

        private ActionBookingShowTicketRt __actionBookingShowTicketResultData;
        public ActionBookingShowTicketRt ActionBookingShowTicketResultData {
            get { return __actionBookingShowTicketResultData; }
            set { Set(() => ActionBookingShowTicketResultData, ref __actionBookingShowTicketResultData, value); }
        }

        private ActionBookingTourRt __actionBookingTourResultData;
        public ActionBookingTourRt ActionBookingTourResultData {
            get { return __actionBookingTourResultData; }
            set { Set(() => ActionBookingTourResultData, ref __actionBookingTourResultData, value); }
        }

        private ActionBookingTravelPackageRt __actionBookingTravelPackageResultData;
        public ActionBookingTravelPackageRt ActionBookingTravelPackageResultData {
            get { return __actionBookingTravelPackageResultData; }
            set { Set(() => ActionBookingTravelPackageResultData, ref __actionBookingTravelPackageResultData, value); }
        }

        private ActionBookingVisaRt __actionBookingVisaDtlResultData;
        public ActionBookingVisaRt ActionBookingVisaDtlResultData {
            get { return __actionBookingVisaDtlResultData; }
            set { Set(() => ActionBookingVisaDtlResultData, ref __actionBookingVisaDtlResultData, value); }
        }

        private ActionCheckInServiceRt __actionCheckInServiceResultData;
        public ActionCheckInServiceRt ActionCheckInServiceResultData {
            get { return __actionCheckInServiceResultData; }
            set { Set(() => ActionCheckInServiceResultData, ref __actionCheckInServiceResultData, value); }
        }

        private bool __isAdditionalEnable = false;
        public bool IsAdditionalEnable {
            get { return this.__isAdditionalEnable; }
            set { Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value); }
        }

        private bool __isAdditonalExpenseBusy;
        public bool IsAdditonalExpenseBusy {
            get { return __isAdditonalExpenseBusy; }
            set { Set(() => IsAdditonalExpenseBusy, ref __isAdditonalExpenseBusy, value); }
        }

        private bool __isAirTicketBusy;
        public bool IsAirTicketBusy {
            get { return __isAirTicketBusy; }
            set { Set(() => IsAirTicketBusy, ref __isAirTicketBusy, value); }
        }

        private bool __isAirTicketListEnable = true;
        public bool IsAirTicketListEnable {
            get { return this.__isAirTicketListEnable; }
            set { Set(() => IsAirTicketListEnable, ref __isAirTicketListEnable, value); }
        }

        private bool __isBookingSectionEnable;
        public bool IsBookingSectionEnable {
            get { return this.__isBookingSectionEnable; }
            set { Set(() => IsBookingSectionEnable, ref __isBookingSectionEnable, value); }
        }
        private bool __isPaymentMethod_DC = true;
        public bool IsPaymentMethod_DC {
            get { return this.__isPaymentMethod_DC; }
            set { Set(() => IsPaymentMethod_DC, ref __isPaymentMethod_DC, value); }
        }
        private bool __isCheckInServiceBusy;
        public bool IsCheckInServiceBusy {
            get { return __isCheckInServiceBusy; }
            set { Set(() => IsCheckInServiceBusy, ref __isCheckInServiceBusy, value); }
        }

        private bool __isCheckInServiceListEnable = true;
        public bool IsCheckInServiceListEnable {
            get { return this.__isCheckInServiceListEnable; }
            set { Set(() => IsCheckInServiceListEnable, ref __isCheckInServiceListEnable, value); }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set { Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isFerryBusy;
        public bool IsFerryBusy {
            get { return __isFerryBusy; }
            set { Set(() => IsFerryBusy, ref __isFerryBusy, value); }
        }

        private bool __isFerryListEnable = true;
        public bool IsFerryListEnable {
            get { return this.__isFerryListEnable; }
            set { Set(() => IsFerryListEnable, ref __isFerryListEnable, value); }
        }

        private bool __isHeliBusy;
        public bool IsHeliBusy {
            get { return __isHeliBusy; }
            set { Set(() => IsHeliBusy, ref __isHeliBusy, value); }
        }

        private bool __isHeliListEnable = true;
        public bool IsHeliListEnable {
            get { return this.__isHeliListEnable; }
            set { Set(() => IsHeliListEnable, ref __isHeliListEnable, value); }
        }

        private bool __isLeadingBusy;
        public bool IsLeadingBusy {
            get { return __isLeadingBusy; }
            set { Set(() => IsLeadingBusy, ref __isLeadingBusy, value); }
        }

        private bool __isLeadingServiceListEnable = true;
        public bool IsLeadingServiceListEnable {
            get { return this.__isLeadingServiceListEnable; }
            set { Set(() => IsLeadingServiceListEnable, ref __isLeadingServiceListEnable, value); }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set { Set(() => IsNotCancelled, ref __isNotCancelled, value); }
        }

        private bool __isPaymentInProgress;
        public bool IsPaymentInProgress {
            get { return __isPaymentInProgress; }
            set { Set(() => IsPaymentInProgress, ref __isPaymentInProgress, value); }
        }

        private bool __isPickupServiceEnable = true;
        public bool IsPickupServiceEnable {
            get { return this.__isPickupServiceEnable; }
            set { Set(() => IsPickupServiceEnable, ref __isPickupServiceEnable, value); }
        }

        private bool __isPrivatePlaneBookingEnable = true;
        public bool IsPrivatePlaneBookingEnable {
            get { return this.__isPrivatePlaneBookingEnable; }
            set { Set(() => IsPrivatePlaneBookingEnable, ref __isPrivatePlaneBookingEnable, value); }
        }

        private bool __isReceiptShow;
        public bool IsReceiptShow {
            get { return this.__isReceiptShow; }
            set { Set(() => IsReceiptShow, ref __isReceiptShow, value); }
        }

        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return this.__isRelatedDocumentEnable; }
            set { Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value); }
        }

        private bool __isRestaurantEnable = true;
        public bool IsRestaurantEnable {
            get { return this.__isRestaurantEnable; }
            set { Set(() => IsRestaurantEnable, ref __isRestaurantEnable, value); }
        }

        private bool __isRoomBookingEnable = true;
        public bool IsRoomBookingEnable {
            get { return this.__isRoomBookingEnable; }
            set { Set(() => IsRoomBookingEnable, ref __isRoomBookingEnable, value); }
        }

        private bool __isServiceCounterEnable = true;
        public bool IsServiceCounterEnable {
            get { return this.__isServiceCounterEnable; }
            set { Set(() => IsServiceCounterEnable, ref __isServiceCounterEnable, value); }
        }

        private bool __isShowGrid;
        public bool IsShowGrid {
            get { return __isShowGrid; }
            set { Set(() => IsShowGrid, ref __isShowGrid, value); }
        }

        private bool __isShowTicketBusy;
        public bool IsShowTicketBusy {
            get { return __isShowTicketBusy; }
            set { Set(() => IsShowTicketBusy, ref __isShowTicketBusy, value); }
        }

        private bool __isShowTicketListEnable = true;
        public bool IsShowTicketListEnable {
            get { return this.__isShowTicketListEnable; }
            set { Set(() => IsShowTicketListEnable, ref __isShowTicketListEnable, value); }
        }

        private bool __isTourGuideBusy;
        public bool IsTourGuideBusy {
            get { return __isTourGuideBusy; }
            set { Set(() => IsTourGuideBusy, ref __isTourGuideBusy, value); }
        }

        private bool __isTourGuideListEnable = true;
        public bool IsTourGuideListEnable {
            get { return this.__isTourGuideListEnable; }
            set { Set(() => IsTourGuideListEnable, ref __isTourGuideListEnable, value); }
        }

        private bool __isVisaBookingEnable = true;
        public bool IsVisaBookingEnable {
            get { return this.__isVisaBookingEnable; }
            set { Set(() => IsVisaBookingEnable, ref __isVisaBookingEnable, value); }
        }
        private bool __isPackageEnable;
        public bool IsPackageEnable {
            get { return this.__isPackageEnable; }
            set { Set(() => IsPackageEnable, ref __isPackageEnable, value); }
        }


        private DateTime? __wEndDate;
        public DateTime? wEndDate {
            get { return this.__wEndDate; }
            set { Set(() => wEndDate, ref __wEndDate, value); }
        }

        private DateTime? __wStartDate;
        public DateTime? wStartDate {
            get { return this.__wStartDate; }
            set { Set(() => wStartDate, ref __wStartDate, value); }
        }

        private decimal __handlingFee;
        private decimal HandlingFee {
            get { return this.__handlingFee; }
            set { Set(() => HandlingFee, ref __handlingFee, value); }
        }

        private decimal __totalAmount;
        public decimal TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                switch (PaymentMethod) {
                    case "DA": //Debit in account
                    case "GC": //Gifts from company
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingTravelPackageResultData.wExpAmt = TotalAmount;
                        break;

                    default:
                        BookingTravelPackageResultData.wExpAmt = 0;
                        break;
                }
            }
        }

        private decimal __TotalCost;
        public decimal TotalCost {
            get { return __TotalCost; }
            set { Set(() => TotalCost, ref __TotalCost, value); }
        }

        private GetAddExpDetailsByPackageIdResult __getAddExpDetailsByPackageIdResult;
        public GetAddExpDetailsByPackageIdResult GetAddExpDetailsByPackageIdResult {
            get {
                if (__getAddExpDetailsByPackageIdResult == null) {
                    __getAddExpDetailsByPackageIdResult = new GetAddExpDetailsByPackageIdResult();
                }
                return __getAddExpDetailsByPackageIdResult;
            }
            set { Set(() => GetAddExpDetailsByPackageIdResult, ref __getAddExpDetailsByPackageIdResult, value); }
        }

        private GetAddExpDetailsByPackageIdResult[] __lstAddExpResult;
        public GetAddExpDetailsByPackageIdResult[] LstAddExpResult {
            get { return __lstAddExpResult; }
            set { Set(() => LstAddExpResult, ref __lstAddExpResult, value); }
        }

        private GetAirTicketDetailsByPackageIdResult __getAirTicketDetailsByPackageIdResult;
        public GetAirTicketDetailsByPackageIdResult GetAirTicketDetailsByPackageIdResult {
            get {
                if (__getAirTicketDetailsByPackageIdResult == null) {
                    __getAirTicketDetailsByPackageIdResult = new GetAirTicketDetailsByPackageIdResult();
                }
                return __getAirTicketDetailsByPackageIdResult;
            }
            set { Set(() => GetAirTicketDetailsByPackageIdResult, ref __getAirTicketDetailsByPackageIdResult, value); }
        }

        private GetAirTicketDetailsByPackageIdResult[] __lstAirTicketResult;
        public GetAirTicketDetailsByPackageIdResult[] LstAirTicketResult {
            get { return __lstAirTicketResult; }
            set { Set(() => LstAirTicketResult, ref __lstAirTicketResult, value); }
        }

        private GetBookingLeadingResult __BookingLeadingResultData;
        public GetBookingLeadingResult BookingLeadingResultData {
            get { return __BookingLeadingResultData; }
            set { Set(() => BookingLeadingResultData, ref __BookingLeadingResultData, value); }
        }

        private GetBookingLeadingResult __getBookingLeadingDetailsByPackageIdResult;
        public GetBookingLeadingResult GetBookingLeadingDetailsByPackageIdResult {
            get {
                if (__getBookingLeadingDetailsByPackageIdResult == null) {
                    __getBookingLeadingDetailsByPackageIdResult = new GetBookingLeadingResult();
                }
                return __getBookingLeadingDetailsByPackageIdResult;
            }
            set { Set(() => GetBookingLeadingDetailsByPackageIdResult, ref __getBookingLeadingDetailsByPackageIdResult, value); }
        }

        private GetBookingLeadingResult[] __lstLeadingResult;
        public GetBookingLeadingResult[] LstLeadingResult {
            get { return __lstLeadingResult; }
            set { Set(() => LstLeadingResult, ref __lstLeadingResult, value); }
        }

        private GetBookingPickUpResult __getBookingPickUpResult;
        public GetBookingPickUpResult GetBookingPickUpResult {
            get {
                if (__getBookingPickUpResult == null) {
                    __getBookingPickUpResult = new GetBookingPickUpResult();
                }
                return __getBookingPickUpResult;
            }
            set { Set(() => GetBookingPickUpResult, ref __getBookingPickUpResult, value); }
        }

        private GetBookingPickUpResult[] __getBookingPickUpResultData;
        public GetBookingPickUpResult[] GetBookingPickUpResultData {
            get { return __getBookingPickUpResultData; }
            set { Set(() => GetBookingPickUpResultData, ref __getBookingPickUpResultData, value); }
        }

        private GetBookingPrivatePlaneResult __getBookingPrivatePlaneResult;
        public GetBookingPrivatePlaneResult GetBookingPrivatePlaneResult {
            get {
                if (__getBookingPrivatePlaneResult == null) {
                    __getBookingPrivatePlaneResult = new GetBookingPrivatePlaneResult();
                }
                return __getBookingPrivatePlaneResult;
            }
            set { Set(() => GetBookingPrivatePlaneResult, ref __getBookingPrivatePlaneResult, value); }
        }

        private GetBookingPrivatePlaneResult[] __getBookingPrivatePlaneResultData;
        public GetBookingPrivatePlaneResult[] GetBookingPrivatePlaneResultData {
            get { return __getBookingPrivatePlaneResultData; }
            set { Set(() => GetBookingPrivatePlaneResultData, ref __getBookingPrivatePlaneResultData, value); }
        }

        private GetBookingRestaurantResult __getBookingRestaurantResult;
        public GetBookingRestaurantResult GetBookingRestaurantResult {
            get {
                if (__getBookingRestaurantResult == null) {
                    __getBookingRestaurantResult = new GetBookingRestaurantResult();
                }
                return __getBookingRestaurantResult;
            }
            set { Set(() => GetBookingRestaurantResult, ref __getBookingRestaurantResult, value); }
        }

        private GetBookingRestaurantResult[] __getBookingRestaurantResultData;
        public GetBookingRestaurantResult[] GetBookingRestaurantResultData {
            get { return __getBookingRestaurantResultData; }
            set { Set(() => GetBookingRestaurantResultData, ref __getBookingRestaurantResultData, value); }
        }

        private GetBookingResult __bookingResultData;
        public GetBookingResult BookingResultData {
            get { return __bookingResultData; }
            set { Set(() => BookingResultData, ref __bookingResultData, value); }
        }

        private GetBookingResult __objBookingResultData;
        public GetBookingResult ObjBookingResultData {
            get { return __objBookingResultData; }
            set { Set(() => ObjBookingResultData, ref __objBookingResultData, value); }
        }

        private GetBookingShowTicketResult __getShowTicketBookingDetailsByPkgIdResult;
        public GetBookingShowTicketResult GetShowTicketBookingDetailsByPkgIdResult {
            get {
                if (__getShowTicketBookingDetailsByPkgIdResult == null) {
                    __getShowTicketBookingDetailsByPkgIdResult = new GetBookingShowTicketResult();
                }
                return __getShowTicketBookingDetailsByPkgIdResult;
            }
            set { Set(() => GetShowTicketBookingDetailsByPkgIdResult, ref __getShowTicketBookingDetailsByPkgIdResult, value); }
        }

        private GetBookingShowTicketResult[] __lstShowTikcetBookingResult;
        public GetBookingShowTicketResult[] LstShowTikcetBookingResult {
            get { return __lstShowTikcetBookingResult; }
            set { Set(() => LstShowTikcetBookingResult, ref __lstShowTikcetBookingResult, value); }
        }

        private GetBookingTourDetailsByPackageIdResult[] __lstTourGuideResult;
        public GetBookingTourDetailsByPackageIdResult[] LstTourGuideResult {
            get { return __lstTourGuideResult; }
            set { Set(() => LstTourGuideResult, ref __lstTourGuideResult, value); }
        }

        private GetBookingTourGuideResult __BookingTourResultData;
        public GetBookingTourGuideResult BookingTourResultData {
            get { return __BookingTourResultData; }
            set { Set(() => BookingTourResultData, ref __BookingTourResultData, value); }
        }

        private GetBookingTravelPackageResult __BookingTravelPackageResultData;
        public GetBookingTravelPackageResult BookingTravelPackageResultData {
            get { return __BookingTravelPackageResultData; }
            set { Set(() => BookingTravelPackageResultData, ref __BookingTravelPackageResultData, value); }
        }

        private GetBookingTravelPackageResult __getBookingTravelPackageOldResult { get; set; }

        private GetBookingVisaResult __getBookingVisaResult;
        public GetBookingVisaResult GetBookingVisaResult {
            get {
                if (__getBookingVisaResult == null) {
                    __getBookingVisaResult = new GetBookingVisaResult();
                }
                return __getBookingVisaResult;
            }
            set { Set(() => GetBookingVisaResult, ref __getBookingVisaResult, value); }
        }

        private GetBookingVisaResult[] __getBookingVisaResultData;
        public GetBookingVisaResult[] GetBookingVisaResultData {
            get { return __getBookingVisaResultData; }
            set { Set(() => GetBookingVisaResultData, ref __getBookingVisaResultData, value); }
        }

        private GetCheckInServiceResult[] __lstCheckInServiceResult;
        public GetCheckInServiceResult[] LstCheckInServiceResult {
            get { return __lstCheckInServiceResult; }
            set { Set(() => LstCheckInServiceResult, ref __lstCheckInServiceResult, value); }
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }

        private GetFerryDetailsByPackageIdResult __getFerryDetailsByPackageIdResult;
        public GetFerryDetailsByPackageIdResult GetFerryDetailsByPackageIdResult {
            get {
                if (__getFerryDetailsByPackageIdResult == null) {
                    __getFerryDetailsByPackageIdResult = new GetFerryDetailsByPackageIdResult();
                }
                return __getFerryDetailsByPackageIdResult;
            }
            set { Set(() => GetFerryDetailsByPackageIdResult, ref __getFerryDetailsByPackageIdResult, value); }
        }

        private GetFerryDetailsByPackageIdResult[] __lstFerryResult;
        public GetFerryDetailsByPackageIdResult[] LstFerryResult {
            get { return __lstFerryResult; }
            set { Set(() => LstFerryResult, ref __lstFerryResult, value); }
        }

        private GetHeliDetailsByPackageIdResult __getHeliDetailsByPackageIdResult;
        public GetHeliDetailsByPackageIdResult GetHeliDetailsByPackageIdResult {
            get {
                if (__getHeliDetailsByPackageIdResult == null) {
                    __getHeliDetailsByPackageIdResult = new GetHeliDetailsByPackageIdResult();
                }
                return __getHeliDetailsByPackageIdResult;
            }
            set { Set(() => GetHeliDetailsByPackageIdResult, ref __getHeliDetailsByPackageIdResult, value); }
        }

        private GetHeliDetailsByPackageIdResult[] __lstHeliResult;
        public GetHeliDetailsByPackageIdResult[] LstHeliResult {
            get { return __lstHeliResult; }
            set { Set(() => LstHeliResult, ref __lstHeliResult, value); }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private ICommand __addAirTicketCmd;
        public ICommand AddAirTicketCmd {
            get { return __addAirTicketCmd ?? (__addAirTicketCmd = new RelayCommand(() => AddAirTicket())); }
        }

        private ICommand __addCheckInServiceCmd;
        public ICommand AddCheckInServiceCmd {
            get { return __addCheckInServiceCmd ?? (__addCheckInServiceCmd = new RelayCommand(() => AddCheckInService())); }
        }

        private ICommand __addFerryTicketCmd;
        public ICommand AddFerryTicketCmd {
            get { return __addFerryTicketCmd ?? (__addFerryTicketCmd = new RelayCommand(() => AddFerryTicket())); }
        }

        private ICommand __addHeliTicketCmd;
        public ICommand AddHeliTicketCmd {
            get { return __addHeliTicketCmd ?? (__addHeliTicketCmd = new RelayCommand(() => AddHeliTicket())); }
        }

        private ICommand __addLeadingCmd;
        public ICommand AddLeadingCmd {
            get { return __addLeadingCmd ?? (__addLeadingCmd = new RelayCommand(() => AddLeadingDetails())); }
        }

        private ICommand __addPassengerInfocmd;
        public ICommand AddPassengerInfoCmd {
            get { return __addPassengerInfocmd ?? (__addPassengerInfocmd = new RelayCommand(() => AddPassengerInfo())); }
        }

        private ICommand __addPickupServiceCmd;
        public ICommand AddPickupServiceCmd {
            get { return __addPickupServiceCmd ?? (__addPickupServiceCmd = new RelayCommand(() => AddPickupService())); }
        }

        private ICommand __addPrivatePlaneBookingCmd;
        public ICommand AddPrivatePlaneBookingCmd {
            get { return __addPrivatePlaneBookingCmd ?? (__addPrivatePlaneBookingCmd = new RelayCommand(() => AddPrivatePlaneBooking())); }
        }

        private ICommand __addRestaurantCmd;
        public ICommand AddRestaurantCmd {
            get { return __addRestaurantCmd ?? (__addRestaurantCmd = new RelayCommand(() => AddRestaurant())); }
        }

        private ICommand __addShowTicketTicketCmd;
        public ICommand AddShowTicketTicketCmd {
            get { return __addShowTicketTicketCmd ?? (__addShowTicketTicketCmd = new RelayCommand(() => AddShowTicketTicket())); }
        }

        private ICommand __addTourGuideCmd;
        public ICommand AddTourGuideCmd {
            get { return __addTourGuideCmd ?? (__addTourGuideCmd = new RelayCommand(() => AddTourGuide())); }
        }

        private ICommand __addVisaBookingCmd;
        public ICommand AddVisaBookingCmd {
            get { return __addVisaBookingCmd ?? (__addVisaBookingCmd = new RelayCommand(() => AddVisaBooking())); }
        }

        private ICommand __addVoucherCmd;
        public ICommand AddVoucherCmd {
            get { return __addVoucherCmd ?? (__addVoucherCmd = new RelayCommand(() => AddVoucher())); }
        }

        private ICommand __deleteAirTicketInfoCmd;
        public ICommand DeleteAirTicketInfoCmd {
            get { return __deleteAirTicketInfoCmd ?? (__deleteAirTicketInfoCmd = new RelayCommand<object>((param) => DeleteAirTicket(param))); }
        }

        private ICommand __deleteCheckInServiceCmd;
        public ICommand deleteCheckInServiceCmd {
            get { return __deleteCheckInServiceCmd ?? (__deleteCheckInServiceCmd = new RelayCommand<object>((param) => DeleteCheckInService(param))); }
        }

        private ICommand __deleteFerryInfoCmd;
        public ICommand DeleteFerryInfoCmd {
            get { return __deleteFerryInfoCmd ?? (__deleteFerryInfoCmd = new RelayCommand<object>((param) => DeleteFerryTicket(param))); }
        }

        private ICommand __deleteHeliInfoCmd;
        public ICommand DeleteHeliInfoCmd {
            get { return __deleteHeliInfoCmd ?? (__deleteHeliInfoCmd = new RelayCommand<object>((param) => DeleteHeliTicket(param))); }
        }

        private ICommand __deleteLeadingCmd;
        public ICommand DeleteLeadingCmd {
            get { return __deleteLeadingCmd ?? (__deleteLeadingCmd = new RelayCommand<object>((param) => DeleteLeadingDetails(param))); }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get { return __deletePassengerInfocmd ?? (__deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerInfo(param))); }
        }

        private ICommand __deleteShowTicketInfoCmd;
        public ICommand DeleteShowTicketInfoCmd {
            get { return __deleteShowTicketInfoCmd ?? (__deleteShowTicketInfoCmd = new RelayCommand<object>((param) => DeleteShowTicketTicket(param))); }
        }

        private ICommand __deleteTourGuideInfoCmd;
        public ICommand DeleteTourGuideInfoCmd {
            get { return __deleteTourGuideInfoCmd ?? (__deleteTourGuideInfoCmd = new RelayCommand<object>((param) => DeleteTourGuide(param))); }
        }

        private ICommand __editAirTicketInfoCmd;
        public ICommand EditAirTicketInfoCmd {
            get { return __editAirTicketInfoCmd ?? (__editAirTicketInfoCmd = new RelayCommand<object>((param) => EditAirTicket(param))); }
        }

        private ICommand __editBookingPickUpCmd;
        public ICommand EditBookingPickUpCmd {
            get { return __editBookingPickUpCmd ?? (__editBookingPickUpCmd = new RelayCommand<object>((param) => EditBookingPickUp(param))); }
        }

        private ICommand __editBookingPrivatePlaneCmd;
        public ICommand editBookingPrivatePlaneCmd {
            get { return __editBookingPrivatePlaneCmd ?? (__editBookingPrivatePlaneCmd = new RelayCommand<object>((param) => EditPrivatePlaneBooking(param))); }
        }

        private ICommand __editBookingRestaurantCmd;
        public ICommand EditBookingRestaurantCmd {
            get { return __editBookingRestaurantCmd ?? (__editBookingRestaurantCmd = new RelayCommand<object>((param) => EditBookingRestaurant(param))); }
        }

        private ICommand __editCheckInServiceRecord;
        public ICommand editCheckInServiceRecord {
            get { return __editCheckInServiceRecord ?? (__editCheckInServiceRecord = new RelayCommand<object>((param) => EditCheckInServiceRecord(param))); }
        }

        private ICommand __editFerryInfoCmd;
        public ICommand EditFerryInfoCmd {
            get { return __editFerryInfoCmd ?? (__editFerryInfoCmd = new RelayCommand<object>((param) => EditFerryTicket(param))); }
        }

        private ICommand __editHeliInfoCmd;
        public ICommand EditHeliInfoCmd {
            get { return __editHeliInfoCmd ?? (__editHeliInfoCmd = new RelayCommand<object>((param) => EditHeliTicket(param))); }
        }

        private ICommand __editLeadingCmd;
        public ICommand EditLeadingCmd {
            get { return __editLeadingCmd ?? (__editLeadingCmd = new RelayCommand<object>((param) => EditLeadingDetails(param))); }
        }

        private ICommand __editPassengerInfocmd;
        public ICommand EditPassengerInfoCmd {
            get { return __editPassengerInfocmd ?? (__editPassengerInfocmd = new RelayCommand<object>((param) => EditPassengerInfo(param))); }
        }

        private ICommand __editRoomRoomBookingRecord;
        public ICommand editRoomRoomBookingRecord {
            get { return __editRoomRoomBookingRecord ?? (__editRoomRoomBookingRecord = new RelayCommand<object>((param) => EditRoomRoomBookingRecord(param))); }
        }

        private ICommand __editShowTicketInfoCmd;
        public ICommand EditShowTicketInfoCmd {
            get { return __editShowTicketInfoCmd ?? (__editShowTicketInfoCmd = new RelayCommand<object>((param) => EditShowTicketTicket(param))); }
        }

        private ICommand __editTourGuideInfoCmd;
        public ICommand EditTourGuideInfoCmd {
            get { return __editTourGuideInfoCmd ?? (__editTourGuideInfoCmd = new RelayCommand<object>((param) => EditTourGuide(param))); }
        }

        private ICommand __editVisaBookingCmd;
        public ICommand EditVisaBookingCmd {
            get { return __editVisaBookingCmd ?? (__editVisaBookingCmd = new RelayCommand<object>((param) => EditVisaBooking(param))); }
        }

        private ICommand __removeBookingPickUpCmd;
        public ICommand RemoveBookingPickUpCmd {
            get { return __removeBookingPickUpCmd ?? (__removeBookingPickUpCmd = new RelayCommand<object>((param) => RemoveBookingPickUp(param))); }
        }

        private ICommand __removeBookingPrivatePlaneCmd;
        public ICommand removeBookingPrivatePlaneCmd {
            get { return __removeBookingPrivatePlaneCmd ?? (__removeBookingPrivatePlaneCmd = new RelayCommand<object>((param) => RemoveBookingPrivatePlane(param))); }
        }

        private ICommand __removeBookingRestaurantCmd;
        public ICommand RemoveBookingRestaurantCmd {
            get { return __removeBookingRestaurantCmd ?? (__removeBookingRestaurantCmd = new RelayCommand<object>((param) => RemoveBookingRestaurant(param))); }
        }

        private ICommand __removeBookingVisaCmd;
        public ICommand RemoveBookingVisaCmd {
            get { return __removeBookingVisaCmd ?? (__removeBookingVisaCmd = new RelayCommand<object>((param) => RemoveBookingVisa(param))); }
        }

        private ICommand __removeVoucher;
        public ICommand removeVoucher {
            get { return __removeVoucher ?? (__removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param))); }
        }

        private ICommand _copyOrder;
        public ICommand CopyOrder {
            get { return _copyOrder ?? (_copyOrder = new RelayCommand<object>((param) => CopyOrderData(param))); }
        }
        private ICommand __changeTravelPackageCmd;
        public ICommand ChangeTravelPackageCmd {
            get { return __changeTravelPackageCmd ?? (__changeTravelPackageCmd = new RelayCommand(() => IsShowPackage())); }
        }
        private ICommand __openRelatedCashTransferCommand;
        public ICommand OpenRelatedCashTransferCommand {
            get { return __openRelatedCashTransferCommand ?? (__openRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer())); }
        }

        private int __addExpCount { get; set; }

        private int __airTicketCount { get; set; }

        private int __checkInServiceCount { get; set; }

        private int __ferryCount { get; set; }

        private int __heliCount { get; set; }

        private int __leadingServiceCount { get; set; }

        private int __pickupServiceCount { get; set; }

        private int __privatePlaneBookingCount { get; set; }

        private int __restaurantCount { get; set; }

        private int __showTicketCount { get; set; }

        private int __tourGuideCount { get; set; }

        private int __visaBookingCount { get; set; }

        private int __wNoOfClient;
        public int wNoOfClient {
            get { return this.__wNoOfClient; }
            set { Set(() => wNoOfClient, ref __wNoOfClient, value); }
        }

        private List<GetRoomBookingLstResult> __roomBookingDetailsResult;
        public List<GetRoomBookingLstResult> RoomBookingDetailsResult {
            get { return __roomBookingDetailsResult; }
            set { Set(() => RoomBookingDetailsResult, ref __roomBookingDetailsResult, value); }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __GetPassengerDetailsByBookingIdResult;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> GetPassengerDetailsByBookingIdResult {
            get { return this.__GetPassengerDetailsByBookingIdResult; }
            set { Set(() => GetPassengerDetailsByBookingIdResult, ref __GetPassengerDetailsByBookingIdResult, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __DepartureCityLst;
        public ObservableCollection<Option> DepartureCityLst {
            get { return this.__DepartureCityLst; }
            set { Set(() => DepartureCityLst, ref __DepartureCityLst, value); }
        }

        private ObservableCollection<Option> __DestinationCityLst;
        public ObservableCollection<Option> DestinationCityLst {
            get { return this.__DestinationCityLst; }
            set { Set(() => DestinationCityLst, ref __DestinationCityLst, value); }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set { Set(() => GiftReasonLst, ref __giftReasonLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this.__paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyLst;
        public ObservableCollection<Option> TravelAgencyLst {
            get { return this.__travelAgencyLst; }
            set { Set(() => TravelAgencyLst, ref __travelAgencyLst, value); }
        }

        private ObservableCollection<Option> __TravelPackageLst;
        public ObservableCollection<Option> TravelPackageLst {
            get { return this.__TravelPackageLst; }
            set { Set(() => TravelPackageLst, ref __TravelPackageLst, value); }
        }

        private ObservableCollection<Option> __TravelPackageStatusLst;
        public ObservableCollection<Option> TravelPackageStatusLst {
            get { return this.__TravelPackageStatusLst; }
            set { Set(() => TravelPackageStatusLst, ref __TravelPackageStatusLst, value); }
        }

        private ObservableCollection<Option> __travelPackageTypeLst;
        public ObservableCollection<Option> TravelPackageTypeLst {
            get { return this.__travelPackageTypeLst; }
            set { Set(() => TravelPackageTypeLst, ref __travelPackageTypeLst, value); }
        }

        private ObservableCollection<SeteVoucherResult> __removeVoucherLstData;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLstData {
            get { return __removeVoucherLstData; }
            set { Set(() => RemoveVoucherLstData, ref __removeVoucherLstData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        private DepartureSuggestionProvider __departureSuggestionProvider;
        public DepartureSuggestionProvider DepartureSuggestionProvider {
            get { return __departureSuggestionProvider ?? (__departureSuggestionProvider = new DepartureSuggestionProvider()); }
        }

        private Option __selectedDeparture;
        public Option SelectedDeparture {
            get {
                return __selectedDeparture;
            }
            set {
                Set(() => SelectedDeparture, ref __selectedDeparture, value);
                if (BookingTravelPackageResultData != null) {
                    BookingTravelPackageResultData.wDeptCd = value != null ? value.Key : string.Empty;
                }
            }
        }

        private Option __selectedDestination;
        public Option SelectedDestination {
            get {
                return __selectedDestination;
            }
            set {
                Set(() => SelectedDestination, ref __selectedDestination, value);
                if (BookingTravelPackageResultData != null) {
                    BookingTravelPackageResultData.wDestCd = value != null ? value.Key : string.Empty;
                }
            }
        }

        private TravelPackageTypeSuggestionProvider __travelPackageTypeProvider;
        public TravelPackageTypeSuggestionProvider TravelPackageTypeProvider {
            get { return __travelPackageTypeProvider ?? (__travelPackageTypeProvider = new TravelPackageTypeSuggestionProvider()); }
        }

        private Option __selectedTravelPackageType;
        public Option SelectedTravelPackageType {
            get {
                return __selectedTravelPackageType;
            }
            set {
                Set(() => SelectedTravelPackageType, ref __selectedTravelPackageType, value);
                if (BookingTravelPackageResultData != null) {
                    BookingTravelPackageResultData.wTravelPkgTypeRid = (value != null && value.Key != "") ? Convert.ToInt64(value.Key) : 0;
                }
            }
        }
        private TeavelPackageSupplierSuggestionProvider __supplierSuggestionProvider;
        public TeavelPackageSupplierSuggestionProvider SupplierSuggestionProvider {
            get { return __supplierSuggestionProvider ?? (__supplierSuggestionProvider = new TeavelPackageSupplierSuggestionProvider()); }
        }

        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get { return this.__selectedSupplier; }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (BookingTravelPackageResultData != null) {
                    BookingTravelPackageResultData.wTravelAgencyRid = value != null ? Convert.ToInt64(value.Key) : 0;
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

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set { Set(() => CreatedBy, ref __createdBy, value); }
        }

        private string CurrentLineGrp {
            get { return string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp; }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                switch (PaymentMethod) {
                    case "DC":
                    case "BT":
                    case "CASH":
                    case "AP": //Alipay
                    case "OS": //Oversea
                        BookingTravelPackageResultData.wExpAmt = 0;
                        break;

                    case "DA": //Debit in account
                    case "ST-CASH": //Sun Travel-Cash
                    case "ST-AP": //Sun Travel-Alipay
                    case "ST-BT": //Sun Travel-Bank Transfer
                    case "ST-CC": //Sun Travel-Credit Card
                        BookingTravelPackageResultData.wExpAmt = TotalAmount;
                        break;

                    case "GC": //Gifts from company
                        BookingTravelPackageResultData.wExpAmt = TotalAmount;
                        break;

                    default:
                        BookingTravelPackageResultData.wExpAmt = 0;
                        break;
                }

                if (PaymentMethod == "GC") {
                    IsVisPaymentMethod_GC = Visibility.Visible;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                } else if (PaymentMethod == "DC") {
                    IsVisPaymentMethod_DC = Visibility.Visible;
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                } else {
                    IsVisPaymentMethod_GC = Visibility.Collapsed;
                    IsVisPaymentMethod_DC = Visibility.Collapsed;
                    SelectedGiftReasonCd = "";
                }
            }
        }

        private string __selectedGiftReasonCd = "";
        public string SelectedGiftReasonCd {
            get { return this.__selectedGiftReasonCd; }
            set { Set(() => SelectedGiftReasonCd, ref __selectedGiftReasonCd, value); }
        }

        private string __statusName;
        public string StatusName {
            get { return __statusName; }
            set { Set(() => StatusName, ref __statusName, value); }
        }

        private string __ticketNo;
        public string TicketNo {
            get { return __ticketNo; }
            set { Set(() => TicketNo, ref __ticketNo, value); }
        }

        private string __wRefNo;
        public string wRefNo {
            get { return __wRefNo; }
            set { Set(() => wRefNo, ref __wRefNo, value); }
        }
        private string __departureName;
        public string DepartureName {
            get { return __departureName; }
            set { Set(() => DepartureName, ref __departureName, value); }
        }
        private string __destinationName;
        public string DestinationName {
            get { return __destinationName; }
            set { Set(() => DestinationName, ref __destinationName, value); }
        }
        private string __travelPackageTypeName;
        public string TravelPackageTypeName {
            get { return __travelPackageTypeName; }
            set { Set(() => TravelPackageTypeName, ref __travelPackageTypeName, value); }
        }
        private string __supplierName;
        public string SupplierName {
            get { return __supplierName; }
            set { Set(() => SupplierName, ref __supplierName, value); }
        }

        private UcAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public UcAdditionalExpensesLstViewModel ucAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new UcAdditionalExpensesLstViewModel() {
                        wOtherExpText = Lang.wAddExp,
                        AddAdditonalExpensesCmd = new RelayCommand(() => AddAdditonalExpenses()),
                        EditAdditionalExpCmd = new RelayCommand<object>((param) => EditAdditonalExpenses(param)),
                        DeleteAdditionalExpCmd = new RelayCommand<object>((param) => DeleteAdditonalExpenses(param))
                    };
                    __ucAdditionalExpensesLstVM.PropertyChanged += __ucAdditionalExpensesLstVM_PropertyChanged;
                }
                return __ucAdditionalExpensesLstVM;
            }
            set { Set(() => ucAdditionalExpensesLstVM, ref __ucAdditionalExpensesLstVM, value); }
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

        private UcCashTransferViewModel __ucCashTransferVM;
        public UcCashTransferViewModel UcCashTransferVM {
            get {
                if (__ucCashTransferVM == null) {
                    __ucCashTransferVM = new UcCashTransferViewModel {
                        AddCashTransferCmd = new RelayCommand(() => AddCashTransfer()),
                        EditCashTransferCmd = new RelayCommand<object>((param) => EditCashTransfer(param))
                    };
                    __ucCashTransferVM.PropertyChanged += __ucCashTransferVM_PropertyChanged;
                }

                return __ucCashTransferVM;
            }
        }

        private UcDebitDateViewModel __UcDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
                //Load when using control
                if (__UcDebitDateVM == null) {
                    __UcDebitDateVM = new UcDebitDateViewModel();
                    __UcDebitDateVM.PropertyChanged += __UcDebitDateVM_PropertyChanged;
                }
                return __UcDebitDateVM;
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

        private UcPassengerInfoModel _passengerInfoModelData;
        public UcPassengerInfoModel PassengerInfoModelData {
            get { return _passengerInfoModelData; }
            set { Set(() => PassengerInfoModelData, ref _passengerInfoModelData, value); }
        }

        private UcStrCounterAndAccountViewModel _ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (_ucStrCounterAndAccountVM == null) {
                    _ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    _ucStrCounterAndAccountVM.PropertyChanged += _ucStrCounterAndAccountVM_PropertyChanged;
                    _ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                }
                return _ucStrCounterAndAccountVM;
            }
            set {
                if (_ucStrCounterAndAccountVM != null)
                    _ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                Set(() => UcStrCounterAndAccountVM, ref _ucStrCounterAndAccountVM, value);

                if (_ucStrCounterAndAccountVM != null)
                    _ucStrCounterAndAccountVM.UcAgentVM.PropertyChanged += _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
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

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set { Set(() => IsVisAddMode, ref __IsVisAddMode, value); }
        }

        private Visibility __isVisPaymentMethod_DC = Visibility.Collapsed;
        public Visibility IsVisPaymentMethod_DC {
            get { return __isVisPaymentMethod_DC; }
            set { Set(() => IsVisPaymentMethod_DC, ref __isVisPaymentMethod_DC, value); }
        }

        private Visibility _isShowCopy;
        public Visibility IsShowCopy {
            get { return _isShowCopy; }
            set { Set(() => IsShowCopy, ref _isShowCopy, value); }
        }

        private Visibility _isVisPaymentMethod_GC = Visibility.Hidden;
        public Visibility IsVisPaymentMethod_GC {
            get { return _isVisPaymentMethod_GC; }
            set { Set(() => IsVisPaymentMethod_GC, ref _isVisPaymentMethod_GC, value); }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public BookingTravelPackageDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        protected override long? BookingRefRid => this.BookingTravelPackageResultData?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            var ferry = this.LstFerryResult?.Select(item => new BookingFerryInfo {
                ServiceType = Lang.wFerryTicket,
                TicketType = item.wTicketType,
                DepartureDateTime = item.wDepartDt,
                Route = item.wRoute,
                TravalClass = item.wClassCd
            });
            var heli = this.LstHeliResult?.Select(item => new BookingHeliInfo {
                ServiceType = Lang.wHelicopter,
                Route = item.wRoute,
                DepartureDateTime = item.wDepartDt,
                BookerName = this.UcStrCounterAndAccountVM.wOwnerName
            });
            var checkin = this.LstCheckInServiceResult?.Select(item => new BookingCheckInInfo {
                ServiceType = Lang.wCheckInService,
                BookerName = item.wPassengerName,
                FlightNo = item.wFlightNo,
                DateTime = item.wDepartDt
            });
            var air = this.LstAirTicketResult?.Select(item => new BookingFlightInfo {
                ServiceType = Lang.wAirTicket,
                BookerName = item.wCName,
                TravalClass = item.wClassCd,
                FlightNo = item.wDepartFlightNo,
                DepartureDateTime = item.wTakeOffDatetime,
                ReturnDateTime = item.wArrivalDateTime,
                Route = $"{item.DepartureAirport} <> {item.wArrivalDateTime}"
            });
            var room = this.RoomBookingDetailsResult?.Select(item => new BookingRoomInfo {
                ServiceType = Lang.wHotelName,
                BookerName = item.wAsstBooker,
                RoomType = item.wHotelRoomName,
                StartDateTime = item.wStartDate,
                EndDataTime = item.wEndtDate
            });
            var show = this.LstShowTikcetBookingResult?.Select(item => new BookingShowTicketInfo {
                ServiceType = Lang.wShow,
                BookerName = this.UcStrCounterAndAccountVM.wOwnerName,
                ShowName = item.wShowName,
                ShowTime = item.wShowDt
            });
            var leading = this.LstLeadingResult?.Select(item => new BookingLeadingServiceInfo {
                ServiceType = Lang.wBookingLeadingService,
                NoOfPolice = item.wNoofPolice,
                Region = item.wRegion
            });
            var tours = this.LstTourGuideResult?.Select(item => new BookingTourGuideInfo {
                ServiceType = Lang.wIsTourGuide,
                Region = item.wRegion,
                DateTime = item.wStartDt
            });
            var pickup = this.GetBookingPickUpResultData?.Select(item => new BookingPickupInfo {
                ServiceType = Lang.wPickupService,
                DateTime = item.wApplyDt
            });
            //var restaurant = this.GetBookingRestaurantResultData;
            var visa = this.GetBookingVisaResultData?.Select(item => new BookingVisaInfo {
                ServiceType = Lang.typeVISA_APPLICATION_Core,
                BookerName = this.UcStrCounterAndAccountVM.wOwnerName
            });
            var privatePlane = this.GetBookingPrivatePlaneResultData?.Select(item => new BookingPrivatePlaneInfo {
                ServiceType = Lang.typePRIVATEPLANETICKET_Core,
                BookerName = this.UcStrCounterAndAccountVM.wOwnerName,
                Route = $"{item.DepartureAirport} <> {item.ArrivalAirport}",
                DepartureDateTime = item.wTakeOffDt,
                ReturnDateTime = item.wReturnDepartureDateTime
            });

            List<BookingInfo> bookings = new List<BookingInfo>();
            bookings.AddRange(ferry);
            bookings.AddRange(heli);
            bookings.AddRange(checkin);
            bookings.AddRange(air);
            bookings.AddRange(room);
            bookings.AddRange(show);
            bookings.AddRange(leading);
            bookings.AddRange(tours);
            bookings.AddRange(pickup);
            bookings.AddRange(visa);
            bookings.AddRange(privatePlane);

            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.BookingTravelPackageResultData.wCreatedByCName,
                UpdateUsrName = this.BookingTravelPackageResultData.wUpdByCName,
                ReceitNo = this.BookingTravelPackageResultData.wReceiptNo,
                CurrencyType = this.BookingTravelPackageResultData.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.BookingTravelPackageResultData.wRefNo,
                        BookingType = Lang.wTravelPackage,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UcDebitDateVM.wDebitDate,
                        Contents = bookings.ToArray()
                    }
                }
            };
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                if (__getBookingTravelPackageOldResult != null) {
                    if (__getBookingTravelPackageOldResult.wRefNo != BookingTravelPackageResultData.wRefNo ||
                       __getBookingTravelPackageOldResult.wPkgTypeCd != BookingTravelPackageResultData.wPkgTypeCd ||
                       __getBookingTravelPackageOldResult.wReceiptNo != BookingTravelPackageResultData.wReceiptNo ||
                       __getBookingTravelPackageOldResult.wRemark != BookingTravelPackageResultData.wRemark ||
                       __getBookingTravelPackageOldResult.wBookingStatus != BookingTravelPackageResultData.wBookingStatus ||
                       __getBookingTravelPackageOldResult.wOrderNo != BookingTravelPackageResultData.wOrderNo)
                        IsDirty = true;
                }
            }
            if (!IsDirty) IsDirty = CompareVoucherChanges();
            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            string locationName = LoginInfo.wLocationName;
            string location = LoginInfo.wLocation;
            if (!ValidateBooking()) {
                return false;
            }
            if (!UcDebitDateVM.ValidateCancelStatus(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus, Lang.wTravelPackage)) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);
            return base.Before_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (!pRtnType.Equals(PopupResultType.Cancel)) {
                if (pFunctionCd.ToUpper().Equals(ViewModelCode.UCPASSENGERINFO)) {
                    //BindPersonDetails(pRtn);
                }
            }
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                    AddVoucherLstData(pRtn);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }
        private async void OnLoaded() {
            this.IsBusy = true;
            __isFisrtLoad = true;
            UcDebitDateVM.IsEnable = true;
            UcDebitDateVM.wExpenseDateTime = DateTime.Now;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;

            ActionBookingTravelPackageResultData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp };
            ActionBookingTravelPackageResultData.pBookingResult = new BookingService.SetBookingResult();
            ActionBookingTravelPackageResultData.pBookingTravelPackageResult = new GetBookingTravelPackageResult();

            BookingTravelPackageResultData = new GetBookingTravelPackageResult();
            PaymentMethod = "DA";
            wRefNo = "K";
            BookingTravelPackageResultData.wCurrCode = "HKD";
            CreatedBy = LoginInfo.wUserId;
            IsVisAddMode = Visibility.Collapsed;
            IsShowCopy = Visibility.Hidden;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                long pBookingRid = 0;

                if (ParamIn.bMsg?.ToLower() == "voucher") {
                    BookingTravelPackageResultData = Utils.CopyTo<object, GetBookingTravelPackageResult>(ParamIn.bData);
                    ParamIn.bRowID = BookingTravelPackageResultData.wBookingRid;
                    UcDebitDateVM.Status = BookingTravelPackageResultData.wBookingStatus;
                }

                pBookingRid = ParamIn.bRowID;

                var hasError = await this.LoadData(pBookingRid);

                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;
            UcStrCounterAndAccountVM.IsVisibleEventCode = true;

            if (ParamIn.bActionType == ActionType.INSERT) {
                IsEnable = true;
                IsBookingSectionEnable = true;
                BookingTravelPackageResultData.wBookingStatus = "P";
                wStartDate = DateTime.Now.Date;
                wEndDate = DateTime.Now.Date;
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                //暂时隐藏
                if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                    IsShowCopy = Visibility.Visible;
                }
                IsEnable = false;

                //// TravelPackage Booking
                if (BookingTravelPackageResultData != null) {
                    if (!string.IsNullOrEmpty(BookingTravelPackageResultData.wPkgTypeCd) && BookingTravelPackageResultData.wPkgTypeCd == "PACKAGE")
                        IsPackageEnable = true;
                    GetDocumentByRefTableRt.pRefRID = BookingTravelPackageResultData.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID = BookingTravelPackageResultData.RowID;
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wTravelAgencyRid = BookingTravelPackageResultData.wTravelAgencyRid;
                    LockUnLockFields(BookingTravelPackageResultData.wBookingStatus);
                    LoadTravelPackageDetailData();
                }
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = BookingTravelPackageResultData.wBookingStatus;
                await LoadBookingDetailData(BookingTravelPackageResultData.wBookingStatus);
                //UC TaskSheetLst
                if (BookingResultData != null && BookingResultData.RowID > 0) {
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                    TaskSheetLstRt.pRelatedType = "eBooking";
                }
            } else if (ParamIn.bActionType == ActionType.COPY) {
                IsEnable = true;
                IsBookingSectionEnable = true;
                BookingTravelPackageResultData.wBookingStatus = "P";
                BookingResultData = new GetBookingResult();
                ActionBookingTravelPackageRt tempActionBookingTravelPackageResultDataCopy = (ParamIn.bData as ActionBookingTravelPackageRt);
                if (tempActionBookingTravelPackageResultDataCopy != null) {
                    //Load 场馆及户口
                    await LoadBookingDetailDataCopy(tempActionBookingTravelPackageResultDataCopy);
                    //Load 预订资料
                    if (tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult != null) {
                        BookingTravelPackageResultData.wRefNo = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wRefNo;
                        BookingTravelPackageResultData.wExpAmt = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wExpAmt;
                        BookingTravelPackageResultData.wDeptCd = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wDeptCd;
                        BookingTravelPackageResultData.wDestCd = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wDestCd;
                        BookingTravelPackageResultData.wPkgTypeCd = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wPkgTypeCd;
                        BookingTravelPackageResultData.wReceiptNo = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wReceiptNo;
                        BookingTravelPackageResultData.wOrderNo = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wOrderNo;
                        BookingTravelPackageResultData.wTravelAgencyRid = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wTravelAgencyRid;
                        BookingTravelPackageResultData.wRemark = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wRemark;
                        BookingTravelPackageResultData.wCurrCode = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wCurrCode;
                        if (!string.IsNullOrEmpty(BookingTravelPackageResultData.wDeptCd) && DepartureCityLst?.Count > 0) {
                            SelectedDeparture = DepartureCityLst.FirstOrDefault(dl => dl.Key == BookingTravelPackageResultData.wDeptCd);
                        }
                        if (!string.IsNullOrEmpty(BookingTravelPackageResultData.wDestCd) && DepartureCityLst?.Count > 0) {
                            SelectedDestination = DepartureCityLst.FirstOrDefault(dl => dl.Key == BookingTravelPackageResultData.wDestCd);
                        }
                        wStartDate = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wStartDt;
                        wEndDate = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wEndDt;
                        TotalAmount = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wTotalAmt;
                        TotalCost = tempActionBookingTravelPackageResultDataCopy.pBookingTravelPackageResult.wTotalCost;
                        wNoOfClient = 0;
                    }
                }
                ParamIn.bActionType = ActionType.INSERT;
            }

            KeepOldValues();
            this.Set_ViewModel();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }
            if (PaymentMethod == "DC" && UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                IsPaymentMethod_DC = false;
            if (TravelPackageTypeLst?.Count > 0 && BookingTravelPackageResultData.wTravelPkgTypeRid > 0) {
                SelectedTravelPackageType = TravelPackageTypeLst.FirstOrDefault(obj => obj.Key == BookingTravelPackageResultData.wTravelPkgTypeRid.ToString());
            }
            if (TravelAgencyLst?.Count > 0 && BookingTravelPackageResultData.wTravelAgencyRid > 0) {
                SelectedSupplier = TravelAgencyLst.FirstOrDefault(obj => obj.Key == BookingTravelPackageResultData.wTravelAgencyRid.ToString());
            }
            UcStrCounterAndAccountVM.IsInitState = false;
            __originalBookingStatus = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus;
            __isFisrtLoad = false;
            base.Preload();
            this.IsBusy = false;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "ADDITIONALEXPENSESLST":
                    OnDeleteAdditionalExpenseData(pParam.bData as AdditionalExpensesDetails);
                    break;

                case "BOOKINGCHECKINPASSENGERLST":
                    OnDeletePassengerInfoData(pParam.bData as GetPassengerDetailsByBookingId_BookingResult);
                    break;

                case "VOUCHERLST":
                    OnDeleteVoucherData(pParam.bData as SeteVoucherResult);
                    break;

                case "BOOKINGFERRYLST":
                    OnDeleteFerryTicketData(pParam.bData as GetFerryDetailsByPackageIdResult);
                    break;

                case "HELICOPTERTICKETBOOKINGLST":
                    OnDeleteHeliTicketData(pParam.bData as GetHeliDetailsByPackageIdResult);
                    break;

                case "BOOKINGAIRTICKETLST":
                    OnDeleteAirTicketData(pParam.bData as GetAirTicketDetailsByPackageIdResult);
                    break;

                case "BOOKINGSHOWTICKETLST":
                    OnDeleteShowTicketData(pParam.bData as GetBookingShowTicketResult);
                    break;

                case "LEADINGSERVICELST":
                    OnDeleteLeadingData(pParam.bData as GetBookingLeadingResult);
                    break;

                case "TOURGUIDELST":
                    OnDeleteTourGuideData(pParam.bData as GetBookingTourDetailsByPackageIdResult);
                    break;

                case "PICKUPPASSENGERLIST":
                    OnDeletePickUpData(pParam.bData as GetBookingPickUpResult);
                    break;

                case "BOOKINGRESTAURANTLIST":
                    OnDeleteRestaurantData(pParam.bData as GetBookingRestaurantResult);
                    break;

                case "VISAAPPLICATIONBOOKINGLST":
                    OnDeleteBookingVisaData(pParam.bData as GetBookingVisaResult);
                    break;

                case "PRIVATEPLANETICKETBOOKINGLST":
                    OnDeletePrivatePlaneData(pParam.bData as GetBookingPrivatePlaneResult);
                    break;

                case "BOOKINGCHECKINLST":
                    OnDeleteCheckInServiceData(pParam.bData as GetCheckInServiceResult);
                    break;
            }
        }

        public override void Run_CancelCommand() {
            BookingTravelPackageResultData.wBookingStatus = UcDebitDateVM.Status = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "CL";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            SetPassangerStatus();
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelDebitVisible = false;
            UcDebitDateVM.IsCancelVisible = true;

            base.Run_CancelCommand();
        }

        public override void Run_ConfirmPaymentCommand() {
            string tempwBookingStatus = BookingTravelPackageResultData.wBookingStatus;
            string temwPBookingStatus = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus;
            BookingTravelPackageResultData.wBookingStatus = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "C";
            //取消按金金額
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            if (!ValidateBookingTravelPackageObject() || !ValidateCommonBookingObject()) {
                //如果缺少必填值 就返回原来的状态
                BookingTravelPackageResultData.wBookingStatus = tempwBookingStatus;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = temwPBookingStatus;
                return;
            }

            SetPassangerStatus();
            UcDebitDateVM.IsOtherReasonVisible = false;
            UcDebitDateVM.IsCancelVisible = false;
            base.Run_ConfirmPaymentCommand();
        }

        public override async void Run_DelCommand() {
            this.IsBusy = true;
            try {
                GetBookingTravelPackageResult result = BookingTravelPackageResultData;
                ActionBookingTravelPackageRt _rt = new ActionBookingTravelPackageRt();
                ActionBookingTravelPackageResultData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp };

                ActionBookingTravelPackageResultData.pBookingTravelPackageResult = new GetBookingTravelPackageResult();

                SetBookingTravelPackage(result);
                SetTravelPackageActivityLogForDelete(result);

                _rt = ActionBookingTravelPackageResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingTravelPackageRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTravelPackage(_rt, ActionType.DELETE));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Travel Package Booking Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        public override void Run_RefundCommand() {
            BookingTravelPackageResultData.wBookingStatus = UcDebitDateVM.Status = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "RF";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            SetPassangerStatus();
            UcDebitDateVM.wCancelDate = DateTime.Now.Date;
            UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
            UcDebitDateVM.IsCancelVisible = true;
            UcDebitDateVM.IsCancelDebitVisible = true;
            base.Run_RefundCommand();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            try {
                SaveBookingResults();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Ferry Detail", ParamIn.bActionType.ToString(), ex.Message));
            }
            base.Run_SaveCommand();
        }

        public override void Run_UnqualifiedCommand() {
            if (this.BookingResultData?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount,
                    wBookingRid = this.BookingResultData.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGTRAVELPACKAGEDTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    BookingTravelPackageResultData.wBookingStatus = UcDebitDateVM.Status = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "UQ";
                    UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    SetPassangerStatus();
                    UcDebitDateVM.IsOtherReasonVisible = false;
                    UcDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGTRAVELPACKAGEDTL;
            ModuleTitle = "BOOKINGTRAVELPACKAGEDTL";
            TitleName = Lang.typeTRAVELPACKAGEDTL_Core;

            TypeOfBooking = BookingType.TRAVEL_PACKAGE;
            if (ActionBookingTravelPackageResultData?.pBookingTravelPackageResult != null) {
                BookingStatus = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus;
                UpdateActionBarStausButtonHandler();
                LockUnLockFields(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus);
                if (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsEnableCancelDebitDate = false;
                }
            }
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

        private void __ucCashTransferVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcCashTransferViewModel" + "_" + e.PropertyName);
        }

        private void __UcDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private void __ucDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private void _ucStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private void _ucStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = _ucStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }

        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wDate":
                    //UpdateUnitPrice();
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;
            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetBookingTravelPackageRp _travelPackageRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = LoadBookingData(pBookingRid),
                            () => _travelPackageRp = LoadTravelPackageData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadTravelPackageDataCallback(_travelPackageRp);

                    // 上面load 失敗，不再load其他數據
                    if (!hasError) {
                        GeteVoucherRp _voucherRp = null;
                        GetPassengerDetailsByBookingIdRp _passengerRp = null;
                        GetFerryDetailsByPackageIdRp _ferryRp = null;
                        GetHeliDetailsByPackageIdRp _heliRp = null;
                        GetAirTicketDetailsByPackageIdRp _airTicketRp = null;
                        GetAdditionalExpensesByBookingIdRp _addExpRp = null;
                        GetShowTicketBookingInfoRp _showTicketRp = null;
                        GetRoomBookingLstRp _roomRp = null;
                        GetBookingLeadingRp _leadingRp = null;
                        GetBookingTourDetailsByPackageIdRp _tourRp = null;
                        GetBookingPickUpRp _pickUpRp = null;
                        GetBookingRestaurantRp _restaurantRp = null;
                        GetBookingVisaRp _visaRp = null;
                        GetBookingPrivatePlaneRp _privatePlaneRp = null;
                        GetCheckInServiceRp _checkInRp = null;

                        await Task.Factory.StartNew(() => {
                            Parallel.Invoke(
                                () => _voucherRp = LoadVoucherData(pBookingRid),
                                () => _passengerRp = LoadPassengerData(pBookingRid),
                                () => _ferryRp = LoadFerryTicketData(BookingTravelPackageResultData.RowID),
                                () => _heliRp = LoadHeliData(BookingTravelPackageResultData.RowID),
                                () => _airTicketRp = LoadAirTicketData(BookingTravelPackageResultData.RowID),
                                () => _addExpRp = LoadAdditionalExpenseData(pBookingRid),
                                () => _showTicketRp = LoadShowTicketData(BookingTravelPackageResultData.RowID),
                                () => _roomRp = LoadRoomBookingData(BookingTravelPackageResultData.RowID),
                                () => _leadingRp = LoadLeadingData(BookingTravelPackageResultData.RowID),
                                () => _tourRp = LoadTourData(BookingTravelPackageResultData.RowID),
                                () => _pickUpRp = LoadPickUpData(BookingTravelPackageResultData.RowID),
                                () => _restaurantRp = LoadRestaurantData(BookingTravelPackageResultData.RowID),
                                () => _visaRp = LoadVisaData(BookingTravelPackageResultData.RowID),
                                () => _privatePlaneRp = LoadPrivatePlaneData(BookingTravelPackageResultData.RowID),
                                () => _checkInRp = LoadCheckInServiceData(BookingTravelPackageResultData.RowID));
                        });

                        this.LoadVoucherDataCallback(_voucherRp);
                        this.LoadPassengerDataCallback(_passengerRp);
                        this.LoadFerryTicketDataCallback(_ferryRp, true);
                        this.LoadHeliDataCallback(_heliRp, true);
                        this.LoadAirTicketDataCallback(_airTicketRp, true);
                        this.LoadAdditionalExpenseDataCallback(_addExpRp);
                        this.LoadShowTicketDataCallback(_showTicketRp, true);
                        this.LoadRoomBookingDataCallback(_roomRp);
                        this.LoadLeadingDataCallback(_leadingRp, true);
                        this.LoadTourDataCallback(_tourRp, true);
                        this.LoadPickUpDataCallback(_pickUpRp, true);
                        this.LoadRestaurantDataCallback(_restaurantRp, true);
                        this.LoadVisaDataCallback(_visaRp, true);
                        this.LoadPrivatePlaneDataCallback(_privatePlaneRp, true);
                        this.LoadCheckInServiceDataCallback(_checkInRp, true);

                        this.LoadBookingRelatedExpTran(pBookingRid);
                        this.LoadCashTransfer(pBookingRid);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackage, ParamIn.bActionType.ToString(), e.Message));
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
        private GetBookingTravelPackageRp LoadTravelPackageData(long pBookingRid) {
            var _rt = new GetBookingTravelPackageRt() {
                pwBookingId = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBookingTravelPackage(_rt);
        }
        private bool LoadTravelPackageDataCallback(GetBookingTravelPackageRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingTravelPackageResultData = _rp.wLst.First(); // eBookingAirTicket Record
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
        private GeteVoucherRp LoadVoucherData(long pBookingRid) {
            var _rt = new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GeteVoucher(_rt);
        }
        private void LoadVoucherDataCallback(GeteVoucherRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>(_rp.wLst.Select(item => new SeteVoucherResult {
                    RowID = item.RowID,
                    wBookingRid = item.wBookingRid,
                    wVoucherRid = item.wVoucherRid,
                    wVoucherNo = item.wVoucherNo,
                    wVoucherType = item.wVoucherType,
                    wAmount = item.wAmount,
                    wServiceCounterName = item.wServiceCounterName,
                    wServiceCounterRid = item.wServiceCounterRid,
                    wLineGrp = string.IsNullOrEmpty(item.wLineGrp) ? string.Empty : item.wLineGrp,
                    wCurrCode = item.wCurrCode,
                    wRemark = item.wRemark,
                    wTicketType = item.wVoucherType,
                    wSeqNo = item.wSeqNo,
                    wStatus = item.wStatus,
                    wCrtDt = item.wCrtDt,
                    wCrtBy = item.wCrtBy,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt
                }));
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }

            __oldVoucherLstData = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
        }
        private GetPassengerDetailsByBookingIdRp LoadPassengerData(long pBookingRid) {
            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = pBookingRid,
                pwType = BookingType.TRAVEL_PACKAGE.ToString(),
                pwLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            return pBookingRid <= 0 ? null : __repository.GetPassengerDetailsId(_rt);
        }
        private void LoadPassengerDataCallback(GetPassengerDetailsByBookingIdRp _rp) {
            var _setPassengerDetailsLst = new List<SetPassengerDetailsResult>();
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_rp.wLst);
                foreach (var result in GetPassengerDetailsByBookingIdResult) {
                    result.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == result.wPersonRole.Trim())?.wTitle;
                    var _setPassengerDetailsResult = new SetPassengerDetailsResult();
                    _setPassengerDetailsResult.RowID = result.RowID;
                    _setPassengerDetailsResult.wBookingRid = result.wBookingRid;
                    _setPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                    _setPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                    _setPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                    _setPassengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                    _setPassengerDetailsResult.wAirlineId = result.wAirlineId;
                    _setPassengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                    _setPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                    _setPassengerDetailsResult.wDestination = result.wDestination;
                    _setPassengerDetailsResult.wPrivatePlaneBookingId = result.wPrivatePlaneBookingId;
                    _setPassengerDetailsResult.wClientBookingId = result.wClientBookingId;
                    _setPassengerDetailsResult.wRequesterAcc = result.wRequesterAcc;
                    _setPassengerDetailsResult.wPersonRid = result.wPersonRid;
                    _setPassengerDetailsResult.wPersonTravelDocRid = result.wPersonTravelDocRid;
                    _setPassengerDetailsResult.wRemark = result.wRemark;
                    _setPassengerDetailsResult.wStatus = result.wStatus;
                    _setPassengerDetailsResult.wCrtBy = result.wCrtBy;
                    _setPassengerDetailsResult.wCrtDt = result.wCrtDt;
                    _setPassengerDetailsResult.wUpdDt = result.wUpdDt;
                    _setPassengerDetailsResult.wUpdBy = result.wUpdBy;
                    _setPassengerDetailsResult.wType = result.wType;
                    _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                    _setPassengerDetailsResult.wIsWaiting = 'N';
                    _setPassengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                    _setPassengerDetailsResult.wRefRid = result.wRefRid;
                    _setPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                    _setPassengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                    _setPassengerDetailsResult.wRouteRid = -1;
                    _setPassengerDetailsResult.wOrderNo = string.Empty;
                    _setPassengerDetailsLst.Add(_setPassengerDetailsResult);
                }
                ActionBookingTravelPackageResultData.pPassengerDetailsResult = _setPassengerDetailsLst.ToArray();
            }
            if (GetPassengerDetailsByBookingIdResult != null)
                wNoOfClient = GetPassengerDetailsByBookingIdResult.Count(item => item.wPassengerBookingStatus != "DL");
        }
        private GetFerryDetailsByPackageIdRp LoadFerryTicketData(long pPackageId) {
            var _rt = new GetFerryDetailsByPackageIdRt() {
                pwTravelPackageId = pPackageId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            return pPackageId <= 0 ? null : __repository.GetFerryDetailsByPackageId(_rt);
        }
        private void LoadFerryTicketDataCallback(GetFerryDetailsByPackageIdRp _rp, bool pIsFirstLoad = false) {
            LstFerryResult = new GetFerryDetailsByPackageIdResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                LstFerryResult = _rp.wLst;
                if (pIsFirstLoad)
                    __ferryCount = LstFerryResult == null ? 0 : LstFerryResult.Length;
            }
        }
        private GetHeliDetailsByPackageIdRp LoadHeliData(long pPackageId) {
            var _rt = new GetHeliDetailsByPackageIdRt() {
                pwTravelPackageId = pPackageId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            return pPackageId <= 0 ? null : __repository.GetHeliDetailsByPackageId(_rt);
        }
        private void LoadHeliDataCallback(GetHeliDetailsByPackageIdRp _rp, bool pIsFirstLoad = false) {
            LstHeliResult = new GetHeliDetailsByPackageIdResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                LstHeliResult = _rp.wLst;
                if (pIsFirstLoad) {
                    __heliCount = LstHeliResult == null ? 0 : LstHeliResult.Length;
                }
            }
        }
        private GetAirTicketDetailsByPackageIdRp LoadAirTicketData(long pPackageId) {
            var _rt = new GetAirTicketDetailsByPackageIdRt() {
                pwTravelPackageId = pPackageId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            return pPackageId <= 0 ? null : __repository.GetAirTicketDetailsByPackageId(_rt);
        }
        private void LoadAirTicketDataCallback(GetAirTicketDetailsByPackageIdRp _rp, bool pIsFirstLoad = false) {
            LstAirTicketResult = new GetAirTicketDetailsByPackageIdResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                LstAirTicketResult = _rp.wLst;
            }
            if (pIsFirstLoad) {
                __airTicketCount = LstAirTicketResult == null ? 0 : LstAirTicketResult.Length;
            }
        }
        private GetShowTicketBookingInfoRp LoadShowTicketData(long pPackageId) {
            var _rt = new GetShowTicketBookingLstRt {
                pTravelPkgRid = pPackageId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            return pPackageId <= 0 ? null : __repository.GetShowTicketBooking(_rt);
        }
        private void LoadShowTicketDataCallback(GetShowTicketBookingInfoRp _rp, bool pIsFirstLoad = false) {
            LstShowTikcetBookingResult = new GetBookingShowTicketResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                LstShowTikcetBookingResult = _rp.wLst;
            }
            if (pIsFirstLoad)
                __showTicketCount = LstShowTikcetBookingResult == null ? 0 : LstShowTikcetBookingResult.Length;
        }
        private GetRoomBookingLstRp LoadRoomBookingData(long pPackageId) {
            var _rt = new GetRoomBookingLstRt {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                pTravelPkgRid = pPackageId,
                bIp = LoginInfo.wCurrentIp
            };
            return pPackageId <= 0 ? null : __repository.GetRoomBookingLst(_rt);
        }
        private void LoadRoomBookingDataCallback(GetRoomBookingLstRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                RoomBookingDetailsResult = new List<GetRoomBookingLstResult>(_rp.wLst);
            } else {
                RoomBookingDetailsResult = new List<GetRoomBookingLstResult>();
            }
        }
        private GetBookingLeadingRp LoadLeadingData(long pPackageId) {
            var _rt = new GetBookingLeadingRt() {
                pTravelPackageRid = pPackageId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            return pPackageId <= 0 ? null : __repository.GetBookingLeading(_rt);
        }
        private void LoadLeadingDataCallback(GetBookingLeadingRp _rp, bool pIsFirstLoad = false) {
            LstLeadingResult = new GetBookingLeadingResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                LstLeadingResult = _rp.wLst;
            }
            if (pIsFirstLoad)
                __leadingServiceCount = LstLeadingResult == null ? 0 : LstLeadingResult.Length;
        }
        private GetBookingTourDetailsByPackageIdRp LoadTourData(long pPackageId) {
            var _rt = new GetBookingTourDetailsByPackageIdRt() {
                pwTravelPackageId = pPackageId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            return pPackageId <= 0 ? null : __repository.GetBookingTourDetailsByPackageId(_rt);
        }
        private void LoadTourDataCallback(GetBookingTourDetailsByPackageIdRp _rp, bool pIsFirstLoad = false) {
            LstTourGuideResult = new GetBookingTourDetailsByPackageIdResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                LstTourGuideResult = _rp.wLst;
            }
            if (pIsFirstLoad)
                __tourGuideCount = LstTourGuideResult == null ? 0 : LstTourGuideResult.Length;
        }
        private GetBookingPickUpRp LoadPickUpData(long pPackageId) {
            var _rt = new GetBookingPickUpRt() { pTravelPackageRid = pPackageId, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp };
            return pPackageId <= 0 ? null : __repository.GetBookingPickUp(_rt);
        }
        private void LoadPickUpDataCallback(GetBookingPickUpRp _rp, bool pIsFirstLoad = false) {
            GetBookingPickUpResultData = new GetBookingPickUpResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                GetBookingPickUpResultData = _rp.wLst;
                if (pIsFirstLoad)
                    __pickupServiceCount = GetBookingPickUpResultData == null ? 0 : GetBookingPickUpResultData.Length;
                foreach (var result in GetBookingPickUpResultData) {
                    if (result.wServiceType == "PU") {
                        result.wServiceTypeTitle = Lang.txtPickUpTitle;
                    } else if (result.wServiceType == "DO") {
                        result.wServiceTypeTitle = Lang.txtDropOfTitle;
                    } else if (result.wServiceType == "EC") {
                        result.wServiceTypeTitle = Lang.txtExpeditedClearance;
                    } else {
                        result.wServiceTypeTitle = string.Empty;
                    }
                }
            }
        }
        private GetBookingRestaurantRp LoadRestaurantData(long pPackageId) {
            var _rt = new GetBookingRestaurantRt() { pTravelPackageRid = pPackageId, bLangCd = LoginInfo.wUsrSysLang, pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp };
            return pPackageId <= 0 ? null : __repository.GetBookingRestaurant(_rt);
        }
        private void LoadRestaurantDataCallback(GetBookingRestaurantRp _rp, bool pIsFirstLoad = false) {
            GetBookingRestaurantResultData = new GetBookingRestaurantResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                GetBookingRestaurantResultData = _rp.wLst;
                if (pIsFirstLoad)
                    __restaurantCount = GetBookingRestaurantResultData == null ? 0 : GetBookingRestaurantResultData.Length;
            }
        }
        private GetBookingVisaRp LoadVisaData(long pPackageId) {
            var _rt = new GetBookingVisaRt() { pBookingStatus = "", pwTravelPackageRid = pPackageId, bLangCd = LoginInfo.wUsrSysLang, pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp };
            return pPackageId <= 0 ? null : __repository.GetBookingVisaResult(_rt);
        }
        private void LoadVisaDataCallback(GetBookingVisaRp _rp, bool pIsFirstLoad = false) {
            GetBookingVisaResultData = new GetBookingVisaResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                GetBookingVisaResultData = _rp.wLst;
                if (pIsFirstLoad)
                    __visaBookingCount = GetBookingVisaResultData == null ? 0 : GetBookingVisaResultData.Length;
            }
        }
        private GetBookingPrivatePlaneRp LoadPrivatePlaneData(long pPackageId) {
            var _rt = new GetBookingPrivatePlaneRt() { pTravelPackageRid = pPackageId, bLangCd = LoginInfo.wUsrSysLang, pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp };
            return pPackageId <= 0 ? null : __repository.GetBookingPrivatePlane(_rt);
        }
        private void LoadPrivatePlaneDataCallback(GetBookingPrivatePlaneRp _rp, bool pIsFirstLoad = false) {
            GetBookingPrivatePlaneResultData = new GetBookingPrivatePlaneResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                GetBookingPrivatePlaneResultData = _rp.wLst;
                if (pIsFirstLoad)
                    __privatePlaneBookingCount = GetBookingPrivatePlaneResultData == null ? 0 : GetBookingPrivatePlaneResultData.Length;
            }
        }
        private GetCheckInServiceRp LoadCheckInServiceData(long pPackageId) {
            var _rt = new GetCheckInServiceRt() {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                pBookingRid = 0,
                pPackageId = pPackageId,
                bIp = LoginInfo.wCurrentIp
            };
            return pPackageId <= 0 ? null : __repository.GetCheckinServiceAirTicket(_rt);
        }
        private void LoadCheckInServiceDataCallback(GetCheckInServiceRp _rp, bool pIsFirstLoad = false) {
            LstCheckInServiceResult = new GetCheckInServiceResult[0];
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                LstCheckInServiceResult = _rp.wLst;
                if (pIsFirstLoad)
                    __checkInServiceCount = LstCheckInServiceResult == null ? 0 : LstCheckInServiceResult.Length;
            }
        }
        private GetAdditionalExpensesByBookingIdRp LoadAdditionalExpenseData(long pBookingRid) {
            var _rt = new GetAdditionalExpensesByBookingIdRt() { pwBookingId = pBookingRid, pLangcd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp };

            return pBookingRid <= 0 ? null : __repository.GetAdditionalExpensesByBookingId(_rt);
        }
        private async void LoadAdditionalExpenseDataCallback(GetAdditionalExpensesByBookingIdRp _rp) {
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
                    addExpInfo.wIsUseBlackCard = result.wIsUseBlackCard;
                    addExpInfo.wCost = result.wCost;
                    addExpInfo.wCrtBy = result.wCrtBy;
                    addExpInfo.wCrtDt = result.wCrtDt;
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
                ucAdditionalExpensesLstVM.AdditionalExpensesList = addExpLst;
            }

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
                    additionalExpenseServiceCounter.wDebitDate = bookingResult.wDebitDt;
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
        private async void SaveBookingResults() {
            this.IsBusy = true;
            try {
                if (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus == null) {
                    BookingTravelPackageResultData.wBookingStatus = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "P";
                }
                if (string.IsNullOrWhiteSpace(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wReceiptNo)) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wReceiptNo = string.Empty;
                }

                if (RemoveVoucherLstData?.Count > 0) {
                    foreach (var _rec in RemoveVoucherLstData) {
                        VoucherLstData.Add(_rec);
                    }
                }
                if (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus.Equals("CL") || ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus.Equals("RF") || ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus.Equals("UQ")) {
                    if (VoucherLstData?.Count > 0) {
                        VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                    if (ActionBookingTravelPackageResultData.pPassengerDetailsResult?.Count() > 0) {
                        foreach (var _rec in ActionBookingTravelPackageResultData.pPassengerDetailsResult) {
                            if (_rec.wStatus == "A") {
                                _rec.wPassengerBookingStatus = "CL";
                            }
                        }
                    }
                }
                if (VoucherLstData != null)
                    ActionBookingTravelPackageResultData.pVoucherResult = VoucherLstData.ToArray();

                if (ParamIn.bActionType == ActionType.INSERT) {
                    ActionBookingTravelPackageResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                    ActionBookingTravelPackageResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                } else if (ParamIn.bActionType == ActionType.UPDATE) {
                    ActionBookingTravelPackageResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                }

                ActionBookingTravelPackageResultData.pAdditionalExpenses = SetAdditionalExpensesList();
                //获取扣數櫃台的貨幣
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionBookingTravelPackageResultData.pBookingResult.wDebitCounterRid);
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wUpdBy = base.UpdateUserRid ?? 0;//获取经手人

                //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
                //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
                if (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus != "P" && ActionBookingTravelPackageResultData.pPassengerDetailsResult?.Length > 0) {
                    foreach (var item in ActionBookingTravelPackageResultData.pPassengerDetailsResult.Where(item => item.wStatus == "A")) {
                        switch (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus) {
                            case "CL":
                            case "UQ":
                                item.wPassengerBookingStatus = "CL";
                                break;
                            case "C": // C狀態，只改變P的情況，其他狀態不變
                                if (item.wPassengerBookingStatus == "P")
                                    item.wPassengerBookingStatus = "C";
                                break;
                            case "RF":// RF狀態，只改變P的情況，其他狀態不變
                                if (item.wPassengerBookingStatus == "P")
                                    item.wPassengerBookingStatus = "RF";
                                break;
                            default:
                                break;
                        }

                    }
                }

                ActionBookingTravelPackageRt _rt = new ActionBookingTravelPackageRt();
                _rt = ActionBookingTravelPackageResultData;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;
                SetDefualtValue(_rt);
                _rt.pBookingResult.wExpDateTime = _rt.pBookingResult.wExpDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME);

                ActionBookingTravelPackageRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingTravelPackage(_rt, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Package Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    IsInitState = true;
                    await this.ReloadBookingData(_rp.wBookingRid, _rp.wTravelPackageRowID);

                    // Send SMS
                    //----------------------------------------------------------
                    if (ParamIn.bActionType != ActionType.INSERT && ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wPkgTypeCd == "PACKAGE") {
                        if (__originalBookingStatus != ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus &&
                        (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus == "C" || ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus == "RF")) {
                            string _smsTemplateType = "";
                            if (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus == "C")
                                _smsTemplateType = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING;
                            else if (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus == "RF")
                                _smsTemplateType = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND;

                            try {
                                CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsTemplateType,
                                    bRowID = ActionBookingTravelPackageResultData.pBookingResult.RowID,
                                    bRefNo = "SMS_CRM_TRAVELPACKAGEBOOKING",
                                    bGuid = __nonceGuid
                                }, true);

                                __originalBookingStatus = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus;
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                        }
                    }
                    //------------------------------------
                    IsInitState = false;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Travel Package Booking Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }
        private async Task ReloadBookingData(long? pBookingRid, long? pTravelPkgRid) {
            if (pTravelPkgRid != null && pTravelPkgRid > 0 && pBookingRid != null && pBookingRid > 0) {
                BookingTravelPackageResultData.RowID = (Int64)pTravelPkgRid;
                ActionBookingTravelPackageResultData.pBookingResult.RowID = (Int64)pBookingRid;
                GetDocumentByRefTableRt.pRefRID = (long)pBookingRid;
                GetDocumentByRefTableRt.pRefTable = "eBooking";

                #region Booking Related Expenses Transaction
                UcBookingRelatedExpTranVM.BookingRid = (long)pBookingRid;
                UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                UcBookingRelatedExpTranVM.Status = 'A';
                UcBookingRelatedExpTranVM.LoadData();
                #endregion Booking Related Expenses Transaction

                UcCashTransferVM.BookingRid = (long)pBookingRid;
                await UcCashTransferVM.LoadData();

                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID = (Int64)pTravelPkgRid;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingRid = (Int64)pBookingRid;
                ParamIn.bActionType = ActionType.UPDATE;
            }
            if (BookingStatus != null && (BookingStatus.ToUpper().Equals("CL") || BookingStatus.ToUpper().Equals("RF") || BookingStatus.ToUpper().Equals("UQ")))
                ClearAllList();

            Set_ViewModel();

            this.LoadVoucherDataCallback(LoadVoucherData((long)pBookingRid));
            this.LoadBookingDataCallback(LoadBookingData((long)pBookingRid));
            await LoadBookingDetailData(BookingStatus);
            var _AdditionalExpenseDataRp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(pBookingRid.GetValueOrDefault(0)));
            this.LoadAdditionalExpenseDataCallback(_AdditionalExpenseDataRp);
            KeepOldValues();
            this.LoadPassengerDataCallback(LoadPassengerData((long)pBookingRid));
            if (ParamIn.bActionType == ActionType.INSERT)
                ParamIn.bActionType = ActionType.UPDATE;

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
        (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
        string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
        string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

            IsVisAddMode = Visibility.Visible;
            TaskSheetLstRt.pRelatedRid = (long)pBookingRid;
            TaskSheetLstRt.pRelatedType = "eBooking";
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private async void AddAdditonalExpenses() {
            if (BookingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
                return;
            } else {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    SetBookingDetailObject();
                }
                ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bData = ActionBookingTravelPackageResultData;
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Travel Package";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
                this.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingTravelPackageResultData.wBookingRid));
                this.LoadAdditionalExpenseDataCallback(_rp);
                this.IsBusy = false;
            }
        }

        private void AddAirTicket() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AirTicketTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(BookingAirTicketDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadAirTicketDataCallback(LoadAirTicketData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private async void AddCashTransfer() {
            if (__getBookingTravelPackageOldResult.wPaymentMethod == PaymentMethod &&
                UcStrCounterAndAccountVM != null &&
                BookingResultData != null && BookingResultData.RowID > 0 &&
                BookingResultData?.wDebitAgentCodeIn == UcStrCounterAndAccountVM.wDebitAccount &&
                BookingResultData?.wDebitCounterRid == UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()) {
                GetBookingByCashTransferResult _item = new GetBookingByCashTransferResult() {
                    RowID = BookingResultData.RowID,
                    wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn,
                    wDebitCounterRid = UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>()
                };
                ModelBase _param = new ModelBase() { bData = _item, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
                UcCashTransferVM.BookingRid = BookingResultData.RowID;
                await UcCashTransferVM.LoadData();
                if (UcCashTransferVM != null && UcCashTransferVM.CashTransferLst_UserControlData != null && UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    BookingTravelPackageResultData.wReceiptNo = string.Join(",", UcCashTransferVM.CashTransferLst_UserControlData.Select(obj => obj.wRefNo));
                    IsPaymentMethod_DC = false;
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
            }
        }

        private void AddCheckInService() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "CheckInServiceTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(BookingCheckInDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadCheckInServiceDataCallback(LoadCheckInServiceData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddFerryTicket() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "FerryTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(BookingFerryDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadFerryTicketDataCallback(LoadFerryTicketData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddHeliTicket() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "HeliTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(BookingHeliDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadHeliDataCallback(LoadHeliData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddLeadingDetails() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "LeadingServiceTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(LeadingServiceDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadLeadingDataCallback(LoadLeadingData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddPassengerInfo() {
            if (BookingResultData != null && BookingResultData.RowID > 0 && BookingTravelPackageResultData.wBookingRid > 0) {
                UcPassengerInfoModel _passModel = DoSetupPassengerInfoDetails(new UcPassengerInfoModel(), null, true);
                if (GetPassengerDetailsByBookingIdResult != null) {
                    _passModel.GetPassengerDetailsResult.wPassengerSeqNo = (GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo) + 1) > 0 ? (GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo) + 1) : 1;
                } else {
                    _passModel.GetPassengerDetailsResult.wPassengerSeqNo = 1;
                }
                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                _param.bData = _passModel;
                CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.INSERT, true, false);
                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    BindPersonDetails(_param);
                }
                if (GetPassengerDetailsByBookingIdResult != null)
                    wNoOfClient = GetPassengerDetailsByBookingIdResult.Count(item => item.wPassengerBookingStatus != "DL");
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
                return;
            }
        }

        private void AddPickupService() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PICKUPSERVICEDTL };
            _param.bPageActionType = "PickupServiceTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(PickupServiceDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadPickUpDataCallback(LoadPickUpData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddPrivatePlaneBooking() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "PrivatePlaneTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(BookingPrivatePlaneDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadPrivatePlaneDataCallback(LoadPrivatePlaneData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddRestaurant() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTLIST };
            _param.bPageActionType = "RestaurantTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(BookingRestaurantDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadRestaurantDataCallback(LoadRestaurantData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddShowTicketTicket() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "ShowTicketTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(BookingShowTicketInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadShowTicketDataCallback(LoadShowTicketData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddTourGuide() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "TourGuideTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(TourGuideDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadTourDataCallback(LoadTourData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddVisaBooking() {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                SetBookingDetailObject();
            }
            ModelBase _param = new ModelBase() { bData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "VisaTravelPackage";
            _param.bData = ActionBookingTravelPackageResultData;
            CreatePopup(typeof(BookingVisaApplicationDtlView), "", _param, true, ActionType.INSERT, true, false);
            this.LoadVisaDataCallback(LoadVisaData(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID));
        }

        private void AddVoucher() {
            if (BookingResultData.RowID > 0) {
                ModelBase _param = new ModelBase() { bData = null, bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveTravelPackageBookingFirst);
            }
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            var result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;

            if (result != null && result.Count > 0) {
                foreach (var item in result) {
                    rt = new SeteVoucherResult();
                    rt.wVoucherRid = item.RowID;
                    rt.wVoucherNo = item.wVoucherRefNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wVoucherValue;
                    rt.wServiceCounterName = item.wCounterCName;
                    rt.wServiceCounterRid = item.wCounterRID;
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName;//CurrentLineGrp;
                    rt.wCurrCode = item.wVoucherCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = item.wVoucherType;
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";//item.wStatus;
                    rt.wCrtDt = RollsMary.Share.Utils.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;
                    if (BookingTravelPackageResultData != null && BookingTravelPackageResultData.wBookingRid > 0) {
                        rt.wBookingRid = BookingTravelPackageResultData.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private void BindPersonDetails(ModelBase pRtn) {
            List<SetPassengerDetailsResult> result = new List<SetPassengerDetailsResult>();
            if (ActionBookingTravelPackageResultData != null && ActionBookingTravelPackageResultData.pPassengerDetailsResult != null && ActionBookingTravelPackageResultData.pPassengerDetailsResult.Count() > 0) {
                result = ActionBookingTravelPackageResultData.pPassengerDetailsResult.ToList();
            }
            PassengerInfoModelData = pRtn.bData as UcPassengerInfoModel;
            if (PassengerInfoModelData != null) {
                SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                _setPassengerDetailsResult.RowID = PassengerInfoModelData.GetPassengerDetailsResult.RowID == -1 ? 0 : PassengerInfoModelData.GetPassengerDetailsResult.RowID;
                if (GetPassengerDetailsByBookingIdResult == null) {
                    GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                }
                if (PassengerInfoModelData.GetPassengerDetailsResult.RowID > 0) {
                    result.Remove(result.FirstOrDefault(r => r.RowID == PassengerInfoModelData.GetPassengerDetailsResult.RowID));
                    GetPassengerDetailsByBookingIdResult.Remove(GetPassengerDetailsByBookingIdResult.FirstOrDefault(r => r.RowID == PassengerInfoModelData.GetPassengerDetailsResult.RowID));
                } else if (GetPassengerDetailsByBookingIdResult.Count > 0) {
                    GetPassengerDetailsByBookingId_BookingResult _item = GetPassengerDetailsByBookingIdResult.FirstOrDefault(r => r.wPassengerSeqNo == PassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo);
                    if (_item != null) {
                        GetPassengerDetailsByBookingIdResult.Remove(_item);
                        result.Remove(result.FirstOrDefault(r => r.wPassengerSeqNo == PassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo));
                    }
                }

                _setPassengerDetailsResult.RowID = PassengerInfoModelData.GetPassengerDetailsResult.RowID == -1 ? 0 : PassengerInfoModelData.GetPassengerDetailsResult.RowID;
                _setPassengerDetailsResult.wBookingRid = PassengerInfoModelData.GetPassengerDetailsResult.wBookingRid;
                _setPassengerDetailsResult.wCheckInServiceBookingRid = 0;
                _setPassengerDetailsResult.wAirTicketGroupBookingRid = 0;
                _setPassengerDetailsResult.wAirTicketBookingRid = 0;
                _setPassengerDetailsResult.wClientTicketNo = "";
                _setPassengerDetailsResult.wAirlineId = "";
                _setPassengerDetailsResult.wDepartFlightNo = "";
                _setPassengerDetailsResult.wTakeOffDt = DateTime.Now;
                _setPassengerDetailsResult.wDestination = "";
                _setPassengerDetailsResult.wPrivatePlaneBookingId = 0;
                _setPassengerDetailsResult.wClientBookingId = 0;
                _setPassengerDetailsResult.wRequesterAcc = PassengerInfoModelData.GetPassengerDetailsResult.wRequesterAcc;
                _setPassengerDetailsResult.wPersonRid = PassengerInfoModelData.GetPassengerDetailsResult.wPersonRid;
                _setPassengerDetailsResult.wPersonTravelDocRid = PassengerInfoModelData.GetPassengerDetailsResult.wPersonTravelDocRid;
                _setPassengerDetailsResult.wRemark = PassengerInfoModelData.GetPassengerDetailsResult.wRemark;
                _setPassengerDetailsResult.wStatus = PassengerInfoModelData.GetPassengerDetailsResult.wStatus;
                _setPassengerDetailsResult.wCrtBy = PassengerInfoModelData.GetPassengerDetailsResult.wCrtBy;
                _setPassengerDetailsResult.wCrtDt = PassengerInfoModelData.GetPassengerDetailsResult.wCrtDt;
                _setPassengerDetailsResult.wUpdDt = PassengerInfoModelData.GetPassengerDetailsResult.wUpdDt;
                _setPassengerDetailsResult.wUpdBy = PassengerInfoModelData.GetPassengerDetailsResult.wUpdBy;
                _setPassengerDetailsResult.wType = PassengerInfoModelData.GetPassengerDetailsResult.wType;
                _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = 'N';
                _setPassengerDetailsResult.wOtherReason = PassengerInfoModelData.GetPassengerDetailsResult.wOtherReason == null ? string.Empty : PassengerInfoModelData.GetPassengerDetailsResult.wOtherReason;
                _setPassengerDetailsResult.wIsWaiting = 'N';
                _setPassengerDetailsResult.wRouteRid = -1;
                _setPassengerDetailsResult.wOrderNo = string.Empty;
                _setPassengerDetailsResult.wRefRid = PassengerInfoModelData.GetPassengerDetailsResult.wRefRid;
                _setPassengerDetailsResult.wPassengerSeqNo = PassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo;
                _setPassengerDetailsResult.wPassengerBookingStatus = PassengerInfoModelData.GetPassengerDetailsResult.wPassengerBookingStatus;
                GetPassengerDetailsByBookingIdResult.Add(PassengerInfoModelData.GetPassengerDetailsResult);
                result.Add(_setPassengerDetailsResult);
                if (PassengerInfoModelData.SetPassengerTravelDocResult != null && PassengerInfoModelData.SetPassengerTravelDocResult.Count > 0) {
                    List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult != null && ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult.Length > 0) {
                        _passengerTravelDocLst = ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult.ToList();
                        SetPassengerTravelDocResult _item = _passengerTravelDocLst.FirstOrDefault(p => p.wSeqNo == PassengerInfoModelData.SetPassengerTravelDocResult[0].wSeqNo);
                        if (_item != null) {
                            _passengerTravelDocLst.Remove(_item);
                        }
                    }
                    _passengerTravelDocLst.Add(PassengerInfoModelData.SetPassengerTravelDocResult[0]);

                    ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult = _passengerTravelDocLst.ToArray();
                }
            }
            ActionBookingTravelPackageResultData.pPassengerDetailsResult = result.ToArray();
            UpdateBookingByPassengerActions();
            SetPassangerStatus();
        }

        private void CalculateTotalAmt() {
            //TotalAmount = UnitPrice > 0 ? (Quantity > 0 ? (UnitPrice * Quantity) : 0) : 0;
        }

        private void ClearAllList() {
            LstFerryResult = new GetFerryDetailsByPackageIdResult[0];
            LstHeliResult = new GetHeliDetailsByPackageIdResult[0];
            LstAirTicketResult = new GetAirTicketDetailsByPackageIdResult[0];
            LstShowTikcetBookingResult = new GetBookingShowTicketResult[0];
            LstLeadingResult = new GetBookingLeadingResult[0];
            LstAddExpResult = new GetAddExpDetailsByPackageIdResult[0];
            LstTourGuideResult = new GetBookingTourDetailsByPackageIdResult[0];
            GetBookingPickUpResultData = new GetBookingPickUpResult[0];
            GetBookingRestaurantResultData = new GetBookingRestaurantResult[0];
            GetBookingVisaResultData = new GetBookingVisaResult[0];
            GetBookingPrivatePlaneResultData = new GetBookingPrivatePlaneResult[0];
            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.Cleanup();
            }
        }

        private bool CompareTravelPackageChanges() {
            if (__getBookingTravelPackageOldResult.wCurrCode != ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wCurrCode) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wDeptCd != ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wDeptCd) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wDestCd != ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wDestCd) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wEndDt != wEndDate.GetValueOrDefault()) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wExpAmt != ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wExpAmt) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wPaymentMethod != PaymentMethod) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wPkgTypeCd != ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wPkgTypeCd) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wReceiptNo != ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wReceiptNo) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wRemark != ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wRemark) {
                return true;
            } else if (__getBookingTravelPackageOldResult.wStartDt != wStartDate.GetValueOrDefault()) {
                return true;
            }

            if (__ferryCount != (LstFerryResult == null ? 0 : LstFerryResult.Length)) return true;
            if (__heliCount != (LstHeliResult == null ? 0 : LstHeliResult.Length)) return true;
            if (__airTicketCount != (LstAirTicketResult == null ? 0 : LstAirTicketResult.Length)) return true;
            if (__addExpCount != (LstAddExpResult == null ? 0 : LstAddExpResult.Length)) return true;
            if (__showTicketCount != (LstShowTikcetBookingResult == null ? 0 : LstShowTikcetBookingResult.Length)) return true;
            if (__leadingServiceCount != (LstLeadingResult == null ? 0 : LstLeadingResult.Length)) return true;
            if (__tourGuideCount != (LstTourGuideResult == null ? 0 : LstTourGuideResult.Length)) return true;
            if (__pickupServiceCount != (GetBookingPickUpResultData == null ? 0 : GetBookingPickUpResultData.Length)) return true;
            if (__restaurantCount != (GetBookingRestaurantResultData == null ? 0 : GetBookingRestaurantResultData.Length)) return true;
            if (__visaBookingCount != (GetBookingVisaResultData == null ? 0 : GetBookingVisaResultData.Length)) return true;
            if (__privatePlaneBookingCount != (GetBookingPrivatePlaneResultData == null ? 0 : GetBookingPrivatePlaneResultData.Length)) return true;

            return false;
        }

        private bool CompareVoucherChanges() {
            // Voucher check
            if (VoucherLstData != null && __oldVoucherLstData != null && __oldVoucherLstData.Count != VoucherLstData.Count)
                return true;

            return false;
        }

        private void CopyOrderData(Object pRecord) {
            if (!ValidateBookingForTravelPackage()) {
                return;
            }
            SetBookingDetailObject();
            SetBookingTravelPackageDatailObject();
            Before_CloseCommand();
            base.Run_CloseCommand();
            ModelBase _param = new ModelBase() { bData = ActionBookingTravelPackageResultData, bActionType = ActionType.COPY, bFunctionCd = FunctionCd, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingTravelPackageDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private void DeleteAdditonalExpenses(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void DeleteAirTicket(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGAIRTICKETLST");
            }
        }

        private void DeleteCheckInService(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINLST");
            }
        }

        private void DeleteFerryTicket(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGFERRYLST");
            }
        }

        private void DeleteHeliTicket(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "HELICOPTERTICKETBOOKINGLST");
            }
        }

        private void DeleteLeadingDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "LEADINGSERVICELST");
            }
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
        }

        private void DeleteShowTicketTicket(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGSHOWTICKETLST");
            }
        }

        private void DeleteTourGuide(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "TOURGUIDELST");
            }
        }

        private UcPassengerInfoModel DoSetupPassengerInfoDetails(UcPassengerInfoModel pUcPassengerInfoModel,
            GetPassengerDetailsByBookingId_BookingResult result, bool isNew) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            if (!isNew && pUcPassengerInfoModel != null) {
                if (ActionBookingTravelPackageResultData != null && result != null) {
                    //Open Passenger Info Page from booking page to update data
                    _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                    _ucPassengerInfoModel.GetPassengerDetailsResult = result;
                    _ucPassengerInfoModel.BookingClientStatus = result.wStatus;
                    _ucPassengerInfoModel.ReqAgentCodeIn = result.wRequesterAcc;
                    if (BookingResultData != null && !string.IsNullOrEmpty(BookingResultData.wRefNo)) {
                        _ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", BookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.ToString().PadLeft(3, '0'));
                    } else if (ObjBookingResultData != null && !string.IsNullOrEmpty(ObjBookingResultData.wRefNo)) {
                        _ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", ObjBookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.ToString().PadLeft(3, '0'));
                    }
                    List<SetPassengerTravelDocResult> _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    if (ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult != null) {
                        List<SetPassengerTravelDocResult> _passengerTravelDocLst = ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult.ToList();
                        foreach (var item in _passengerTravelDocLst) {
                            if (item.wSeqNo == result.wPassengerSeqNo) {
                                _setPassengerTravelDocLst.Add(item);
                            }
                            _ucPassengerInfoModel.SetPassengerTravelDocResult = _setPassengerTravelDocLst;
                        }
                    }
                }
            } else {
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = "A";
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            }

            _ucPassengerInfoModel.wDebitDt = UcDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UcDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingType = BookingType.TRAVEL_PACKAGE;

            if (ActionBookingTravelPackageResultData != null && BookingTravelPackageResultData != null && BookingResultData != null) {
                _ucPassengerInfoModel.BookingRid = BookingTravelPackageResultData.wBookingRid;
                _ucPassengerInfoModel.BookingStatus = BookingTravelPackageResultData.wBookingStatus;//wStatusCode.ToString();
            }
            return _ucPassengerInfoModel;
        }

        private async void EditAdditonalExpenses(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(BookingTravelPackageResultData.wBookingRid));
            this.LoadAdditionalExpenseDataCallback(_rp);
            this.IsBusy = false;
        }

        private void EditAirTicket(object pRecord) {
            GetAirTicketDetailsByPackageIdResult result = pRecord as GetAirTicketDetailsByPackageIdResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AirTicketTravelPackage";
            CreatePopup(typeof(BookingAirTicketDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadAirTicketDataCallback(LoadAirTicketData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditBookingPickUp(object pRecord) {
            GetBookingPickUpResult result = pRecord as GetBookingPickUpResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PICKUPSERVICEDTL };
            _param.bPageActionType = "PickupServiceTravelPackage";
            CreatePopup(typeof(PickupServiceDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadPickUpDataCallback(LoadPickUpData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditBookingRestaurant(object pRecord) {
            GetBookingRestaurantResult result = pRecord as GetBookingRestaurantResult;
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTLIST };
            CreatePopup(typeof(BookingRestaurantDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadRestaurantDataCallback(LoadRestaurantData(BookingTravelPackageResultData.RowID));
            }
        }

        private async void EditCashTransfer(object pRecord) {
            GetCashTransferLst_UserControlResult _rec = pRecord as GetCashTransferLst_UserControlResult;
            ModelBase _param = new ModelBase() { bRowID = _rec.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(CashTransferDtlView), "", _param, true, ActionType.UPDATE);
            UcCashTransferVM.BookingRid = BookingTravelPackageResultData.wBookingRid;
            await UcCashTransferVM.LoadData();
        }
        private void EditCheckInServiceRecord(object pRecord) {
            GetCheckInServiceResult _result = pRecord as GetCheckInServiceResult;
            ModelBase _param = new ModelBase() { bRowID = _result.wBookingRid, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "CheckInServiceTravelPackage";
            CreatePopup(typeof(BookingCheckInDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadCheckInServiceDataCallback(LoadCheckInServiceData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditFerryTicket(object pRecord) {
            GetFerryDetailsByPackageIdResult result = pRecord as GetFerryDetailsByPackageIdResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "FerryTravelPackage";
            CreatePopup(typeof(BookingFerryDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadFerryTicketDataCallback(LoadFerryTicketData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditHeliTicket(object pRecord) {
            GetHeliDetailsByPackageIdResult result = pRecord as GetHeliDetailsByPackageIdResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "HeliTravelPackage";
            CreatePopup(typeof(BookingHeliDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadHeliDataCallback(LoadHeliData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditLeadingDetails(object pRecord) {
            GetBookingLeadingResult result = pRecord as GetBookingLeadingResult;
            SetLeadingDetailsObject(result);

            ModelBase _param = new ModelBase() { bRowID = BookingLeadingResultData.wBookingRid, bData = BookingLeadingResultData, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            //_param.bPageActionType = "LeadingServiceTravelPackage";
            CreatePopup(typeof(LeadingServiceDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadLeadingDataCallback(LoadLeadingData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditPassengerInfo(object pRecord) {
            GetPassengerDetailsByBookingId_BookingResult result = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = DoSetupPassengerInfoDetails(new UcPassengerInfoModel(), result, false);
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                BindPersonDetails(_param);
            }
            if (GetPassengerDetailsByBookingIdResult != null)
                wNoOfClient = GetPassengerDetailsByBookingIdResult.Count(item => item.wPassengerBookingStatus != "DL");
        }

        private void EditPrivatePlaneBooking(object pRecord) {
            GetBookingPrivatePlaneResult result = pRecord as GetBookingPrivatePlaneResult;
            //此處的bRowId是wBookingRid而非RowId
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingPrivatePlaneDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadPrivatePlaneDataCallback(LoadPrivatePlaneData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditRoomRoomBookingRecord(object pRecord) {
            GetRoomBookingLstResult _result = pRecord as GetRoomBookingLstResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
            CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                LoadRoomBookingData(BookingTravelPackageResultData.RowID);
            }
        }

        private void EditShowTicketTicket(object pRecord) {
            GetBookingShowTicketResult result = pRecord as GetBookingShowTicketResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "ShowTicketTravelPackage";
            CreatePopup(typeof(BookingShowTicketInfoDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadShowTicketDataCallback(LoadShowTicketData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditTourGuide(object pRecord) {
            //GetBookingTourDetailsByPackageIdResult
            GetBookingTourDetailsByPackageIdResult result = pRecord as GetBookingTourDetailsByPackageIdResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "TourGuideTravelPackage";
            CreatePopup(typeof(TourGuideDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadTourDataCallback(LoadTourData(BookingTravelPackageResultData.RowID));
            }
        }

        private void EditVisaBooking(object pRecord) {
            GetBookingVisaResult result = pRecord as GetBookingVisaResult;
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(BookingVisaApplicationDtlView), "", _param, true, ActionType.UPDATE);
            if (BookingTravelPackageResultData != null) {
                this.LoadVisaDataCallback(LoadVisaData(BookingTravelPackageResultData.RowID));
            }
        }

        //#needModify#現在改成所有狀態都可以編輯，所以這個方法及其涉及到的屬性都可以刪除了，再去掉界面中的引用
        private void EnableDisableBookings(bool pIsTrue) {
            IsFerryListEnable = pIsTrue;
            IsHeliListEnable = pIsTrue;
            IsAirTicketListEnable = pIsTrue;
            IsRoomBookingEnable = pIsTrue;
            IsAdditionalEnable = pIsTrue;
            IsShowTicketListEnable = pIsTrue;
            IsLeadingServiceListEnable = pIsTrue;
            IsTourGuideListEnable = pIsTrue;
            IsPickupServiceEnable = pIsTrue;
            IsRestaurantEnable = pIsTrue;
            IsVisaBookingEnable = pIsTrue;
            IsPrivatePlaneBookingEnable = pIsTrue;
            IsCheckInServiceListEnable = pIsTrue;
        }

        private void KeepOldValues() {
            __getBookingTravelPackageOldResult = (GetBookingTravelPackageResult)RollsMary.Share.Utils.CloneObject(BookingTravelPackageResultData);
            __getBookingTravelPackageOldResult.wBookingStatus = BookingTravelPackageResultData.wBookingStatus;
            __getBookingTravelPackageOldResult.wTotalAmt = TotalAmount;
            __getBookingTravelPackageOldResult.wPaymentMethod = PaymentMethod;
            __getBookingTravelPackageOldResult.wStartDt = wStartDate.GetValueOrDefault();
            __getBookingTravelPackageOldResult.wEndDt = wEndDate.GetValueOrDefault();
            UcStrCounterAndAccountVM.SetOldObject();
            __ferryCount = (LstFerryResult == null ? 0 : LstFerryResult.Length);
            __heliCount = (LstHeliResult == null ? 0 : LstHeliResult.Length);
            __airTicketCount = (LstAirTicketResult == null ? 0 : LstAirTicketResult.Length);
            __addExpCount = (LstAddExpResult == null ? 0 : LstAddExpResult.Length);
            __showTicketCount = (LstShowTikcetBookingResult == null ? 0 : LstShowTikcetBookingResult.Length);
            __leadingServiceCount = (LstLeadingResult == null ? 0 : LstLeadingResult.Length);
            __tourGuideCount = (LstTourGuideResult == null ? 0 : LstTourGuideResult.Length);
            __pickupServiceCount = (GetBookingPickUpResultData == null ? 0 : GetBookingPickUpResultData.Length);
            __restaurantCount = (GetBookingRestaurantResultData == null ? 0 : GetBookingRestaurantResultData.Length);
            __visaBookingCount = (GetBookingVisaResultData == null ? 0 : GetBookingVisaResultData.Length);
            __privatePlaneBookingCount = (GetBookingPrivatePlaneResultData == null ? 0 : GetBookingPrivatePlaneResultData.Length);
            UcStrCounterAndAccountVM.SetOldObject();
        }
        private async Task LoadBookingDetailData(string pStatus) {
            if (BookingResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                if (BookingResultData?.wDepositAmt == 0 && BookingTravelPackageResultData?.wBookingStatus == "P" && __isFisrtLoad) {
                    BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                    UcStrCounterAndAccountVM.wDepositDebitDate = DateTime.Now.Date;
                }
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);

                UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UcStrCounterAndAccountVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                UcDebitDateVM.Status = pStatus;
                UcDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                SelectedGiftReasonCd = BookingResultData.wGiftReasonCd;

                if (!string.IsNullOrWhiteSpace(BookingResultData.wRefNo)) {
                    TicketNo = Lang.wBookingRefNo + " " + BookingResultData.wRefNo;
                    BookingTravelPackageResultData.wRefNo = BookingResultData.wRefNo;
                }
                BookingTravelPackageResultData.wBookingRid = BookingResultData.RowID;
            }
        }

        private async Task LoadBookingDetailDataCopy(ActionBookingTravelPackageRt tempActionBookingTravelPackageResultDataCopy) {
            if (tempActionBookingTravelPackageResultDataCopy.pBookingResult != null) {
                BookingResultData.wDebitCounterRid = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wDebitCounterRid;
                BookingResultData.wReqCounterRid = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wReqCounterRid;
                BookingResultData.wReqAgentCodeIn = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wReqAgentCodeIn;
                BookingResultData.wDebitAgentCodeIn = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wDebitAgentCodeIn;
                BookingResultData.wAsstBooker = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wAsstBooker;
                BookingResultData.wAssBookerTel = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wAssBookerTel;
                BookingResultData.wReqCustomerRid = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wReqCustomerRid;
                BookingResultData.wReqDepartment = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wReqDepartment;
                BookingResultData.wReqUserRid = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wReqUserRid;
                BookingResultData.wDebitCustomerRid = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wDebitCustomerRid;
                BookingResultData.wApprovalAgentCodeIn = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wApprovalAgentCodeIn;
                BookingResultData.wAsstBookerEmail = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wAsstBookerEmail;
                BookingResultData.wDeptFollwedCd = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wDeptFollwedCd;
                BookingResultData.wStaffFollwedRid = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wStaffFollwedRid;
                BookingResultData.wStaffTelephone = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wStaffTelephone;
                BookingResultData.wOwnerAuthTelephone = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wOwnerAuthTelephone;
                BookingResultData.wDepositAmt = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wDepositAmt;
                BookingResultData.wEventCodeRid = tempActionBookingTravelPackageResultDataCopy.pBookingResult.wEventCodeRid;
                await UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);
                UcStrCounterAndAccountVM.wEventCodeRid = BookingResultData.wEventCodeRid;//活动代码
            }
        }
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _destinationCityLst = null;
                ObservableCollection<Option> _travelPackageStatusLst = null;
                ObservableCollection<Option> _travelPackageLst = null;
                ObservableCollection<Option> _giftReasonLst = null;
                ObservableCollection<Option> _travelPackageTypeLst = null;
                ObservableCollection<Option> _travelAgencyList = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                         () => _currencyLst = Helper.Utils.GetLookupList(CRMConstant.Currency),
                         () => _paymentMethodLst = Helper.Utils.GetLookupList(CRMConstant.PaymentType),
                         () => _destinationCityLst = Helper.Utils.GetLookupList(CRMConstant.City),
                         () => _travelPackageStatusLst = Helper.Utils.GetLookupList(CRMConstant.TravelPackageStatus, true, false),
                         () => _travelPackageLst = Helper.Utils.GetLookupList(CRMConstant.PackageType),
                         () => _giftReasonLst = Helper.Utils.GetLookupList(CRMConstant.GiftReason),
                         () => _travelPackageTypeLst = LoadTravelPackageType(),
                         () => _travelAgencyList = LoadTravelAgency(),
                         () => this.DepartureSuggestionProvider.LoadData(),
                         () => this.SupplierSuggestionProvider.LoadData(),
                         () => this.TravelPackageTypeProvider.LoadData()
                        );
                });

                CurrencyLst = _currencyLst;
                PaymentMethodLst = _paymentMethodLst;
                DestinationCityLst = _destinationCityLst;
                DepartureCityLst = _destinationCityLst;
                TravelPackageStatusLst = _travelPackageStatusLst;
                TravelPackageLst = _travelPackageLst;
                GiftReasonLst = _giftReasonLst;
                TravelPackageTypeLst = _travelPackageTypeLst;
                TravelAgencyLst = _travelAgencyList;

            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wTravelPackage, ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private void LoadPersonDetailsCopy(long pBookingRid) {
            var response = __repository.GetPassengerDetailsId(new GetPassengerDetailsByBookingIdRt() { pBookingRid = pBookingRid, pwType = "TRAVEL_PACKAGE", pwLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            List<SetPassengerDetailsResult> _setPassengerDetailsLst = new List<SetPassengerDetailsResult>();
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                wNoOfClient = response.wLst.Count();
            }
        }
        private ObservableCollection<Option> LoadTravelAgency() {
            var travelAgencyList = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "-1" } };
            var rp = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            if (rp.msg == "OK" && rp.wLst?.Length > 0) {
                foreach (var result in rp.wLst.Where(obj => obj.wIsTravelPac == 'Y'))
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            return travelAgencyList;
        }
        private void LoadTravelPackageDetailData() {
            if (BookingTravelPackageResultData != null) {
                TotalAmount = BookingTravelPackageResultData.wTotalAmt;
                TotalCost = BookingTravelPackageResultData.wTotalCost;

                PaymentMethod = BookingTravelPackageResultData.wPaymentMethod;

                if (BookingTravelPackageResultData.wStartDt != null && (!BookingTravelPackageResultData.wStartDt.Equals(DateTime.MinValue))) {
                    wStartDate = BookingTravelPackageResultData.wStartDt;
                }

                if (BookingTravelPackageResultData.wEndDt != null && (!BookingTravelPackageResultData.wEndDt.Equals(DateTime.MinValue))) {
                    wEndDate = BookingTravelPackageResultData.wEndDt;
                }

                if (!string.IsNullOrEmpty(BookingTravelPackageResultData.wRefNo)) {
                    TicketNo = Lang.wBookingRefNo + " " + BookingTravelPackageResultData.wRefNo;
                }
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = BookingTravelPackageResultData.wBookingStatus;
                UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = BookingTravelPackageResultData.wUpdByCName;
                UcDebitDateVM.UcUpdatedbyVM.wUpdDt = BookingTravelPackageResultData.wUpdDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreateDate = BookingTravelPackageResultData.wCrtDt;
                UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = BookingTravelPackageResultData.wCreatedByCName;

                UcDebitDateVM.UcUpdatedbyVM.IsShow = true;
                if (!string.IsNullOrEmpty(BookingTravelPackageResultData.wDeptCd) && DepartureCityLst?.Count > 0) {
                    SelectedDeparture = DepartureCityLst.FirstOrDefault(dl => dl.Key == BookingTravelPackageResultData.wDeptCd);
                }
                if (!string.IsNullOrEmpty(BookingTravelPackageResultData.wDestCd) && DepartureCityLst?.Count > 0) {
                    SelectedDestination = DepartureCityLst.FirstOrDefault(dl => dl.Key == BookingTravelPackageResultData.wDestCd);
                }
            }
        }
        private void LockUnLockFields(string status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(status);
            //暫時任何情況下都讓用戶加入訂務
            //ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            //ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */

            IsNotCancelled = true;
            IsReceiptShow = false;
            IsBookingSectionEnable = true;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion Booking Related Expenses Transaction

            if (status == null) {
                IsPaymentInProgress = true;
                IsShowGrid = true;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "P";
                IsReceiptShow = true;
                return;
            }
            if (status.ToLower().Equals("p")) { // In progress
                IsShowGrid = true;
                IsReceiptShow = true;

                BookingTravelPackageResultData.wBookingStatus = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "P";                 //Service Counter Fields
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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = true;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = true;
                UcDebitDateVM.IsDebitDateEnable = true;
                IsPaymentInProgress = true;

                //List Functions
                EnableDisableBookings(true);
            } else if (status.ToLower().Equals("c")) { // Completed
                                                       // UcDateVM.IsEnable = false;
                IsPaymentInProgress = false;
                IsShowGrid = false;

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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking General Section
                IsBookingSectionEnable = false;
                IsPaymentMethod_DC = false;

                //List Functions
                EnableDisableBookings(true);
            } else if (status.ToLower().Equals("cl")) { // Cancelled
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsShowGrid = false;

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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = true;

                //Booking General Section
                IsBookingSectionEnable = false;
                IsPaymentMethod_DC = false;

                //List Functions
                EnableDisableBookings(true);
            } else if (status.ToLower().Equals("rf")) { // Refund
                IsShowGrid = false;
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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Debit Date Control
                UcDebitDateVM.IsCancelVisible = true;
                if (status.ToLower().Equals("rf")) {
                    UcDebitDateVM.IsCancelDebitVisible = true;
                }

                ////Debit Date Control
                //UcDebitDateVM.IsCancelVisible = true;

                //Booking General Section
                IsBookingSectionEnable = false;
                IsPaymentMethod_DC = false;

                //List Functions
                EnableDisableBookings(true);
            } else if (status.ToLower().Equals("uq")) { // unqualified
                IsNotCancelled = false;
                IsPaymentInProgress = false;
                IsShowGrid = false;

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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking General Section
                IsBookingSectionEnable = false;
                IsPaymentMethod_DC = false;

                //List Functions
                EnableDisableBookings(true);
            } else if (status.ToLower().Equals("dl")) {//delete
                IsPaymentInProgress = false;
                IsShowGrid = false;

                //Service Counter Fields
                IsServiceCounterEnable = false;

                //Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;

                //Booking General Section
                IsBookingSectionEnable = false;
                IsPaymentMethod_DC = false;

                //List Functions
                EnableDisableBookings(true);
                IsRelatedDocumentEnable = false;

                //copy button
                IsShowCopy = Visibility.Collapsed;
            } else {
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
                UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                // Booking Date fields
                UcDebitDateVM.IsExpenseDateEnable = false;
                UcDebitDateVM.IsDebitDateEnable = false;
            }
        }

        private async void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails pRecord) {
            this.IsBusy = true;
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
            var _addRp = await Task.Factory.StartNew(() => LoadAdditionalExpenseData(result.wBookingRefRid));
            this.LoadAdditionalExpenseDataCallback(_addRp);
            this.IsBusy = false;
        }

        private void OnDeleteAirTicketData(GetAirTicketDetailsByPackageIdResult pRecord) {
            try {
                GetAirTicketDetailsByPackageIdResult result = pRecord;
                ActionBookingAirTicketResultData = new BookingService.ActionBookingAirTicketRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingAirTicketResultData.pBookingAirTicketResult = new GetBookingAirTicketResult();
                SetAirTicketBookingDetails(result);
                ActionBookingAirTicketResultData.bActionType = 'D';
                ActionBookingAirTicketResultData.bMainCompNo = LoginInfo.wCompMainNo;
                ActionBookingAirTicketResultData.bNonceToken = __nonceGuid;
                ActionBookingAirTicketRp _rp = __repository.ActionBookingAirTicket(ActionBookingAirTicketResultData, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Air Ticket Delete", ex.Message));
            }
            this.LoadAirTicketDataCallback(LoadAirTicketData(BookingTravelPackageResultData.RowID));
        }

        private void OnDeleteBookingVisaData(GetBookingVisaResult pRecord) {
            try {
                GetBookingVisaResult result = pRecord;
                ActionBookingVisaRt _rt = new ActionBookingVisaRt();
                ActionBookingVisaDtlResultData = new ActionBookingVisaRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingVisaDtlResultData.pBookingVisaResult = new GetBookingVisaResult();

                SetVisaBookingDetails(result);
                SetBookingActivityLogForDelete(result);

                _rt = ActionBookingVisaDtlResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.pBookingVisaResult.wStatus = 'T';
                _rt.pBookingVisaResult.wUseBlackCard = 'N';
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingVisaRp _rp = __repository.ActionBookingVisaListResult(_rt, result.wBookingRid, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Visa Application Delete", ex.Message));
            }
            this.LoadVisaDataCallback(LoadVisaData(BookingTravelPackageResultData.RowID));
        }

        private void OnDeleteCheckInServiceData(GetCheckInServiceResult pRecord) {
            IsBusy = true;
            try {
                GetCheckInServiceResult result = pRecord;
                ActionCheckInServiceRt _rt = new ActionCheckInServiceRt();
                ActionCheckInServiceResultData = new ActionCheckInServiceRt() { bIp = LoginInfo.wCurrentIp };
                ActionCheckInServiceResultData.pGetCheckInServiceResult = new GetCheckInServiceResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                SetCheckInServiceDetails(result);
                this.LoadVoucherDataCallback(LoadVoucherData(result.wBookingRid));
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionCheckInServiceResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                ActionCheckInServiceResultData.pGetCheckInServiceResult.wCrtDt = RollsMary.Share.Utils.Now;  //TO DO
                _rt = ActionCheckInServiceResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionCheckInServiceRp _rp = __repository.ActionCheckInService(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service  Delete", ex.Message));
            }
            this.LoadCheckInServiceDataCallback(LoadCheckInServiceData(BookingTravelPackageResultData.RowID));
        }

        private void OnDeleteFerryTicketData(GetFerryDetailsByPackageIdResult pRecord) {
            IsFerryBusy = true;
            try {
                GetFerryDetailsByPackageIdResult result = pRecord;
                ActionBookingFerryRt _rt = new ActionBookingFerryRt();
                ActionBookingFerryResultData = new ActionBookingFerryRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingFerryResultData.pBookingFerryResult = new GetBookingFerryResult();

                SetFerryBookingDetails(result);
                SetBookingFerryActivityLogForDelete(result);

                _rt = ActionBookingFerryResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.pBookingFerryResult.wStatus = 'T';
                _rt.pBookingFerryResult.wWaived = 'N';
                _rt.pBookingFerryResult.wUseBlackCard = 'N';
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingFerryRp _rp = __repository.ActionBookingFerry(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Ferry Delete", ex.Message));
            }
            this.LoadFerryTicketDataCallback(LoadFerryTicketData(BookingTravelPackageResultData.RowID));
            IsFerryBusy = false;
        }

        private void OnDeleteHeliTicketData(GetHeliDetailsByPackageIdResult pRecord) {
            IsHeliBusy = true;
            try {
                GetHeliDetailsByPackageIdResult result = pRecord;
                ActionBookingHeliRt _rt = new ActionBookingHeliRt();
                ActionBookingHeliResultData = new ActionBookingHeliRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingHeliResultData.pBookingHeliResult = new GetBookingHeliResult();

                SetHeliBookingDetails(result);
                SetBookingHeliActivityLogForDelete(result);

                _rt = ActionBookingHeliResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingHeliRp _rp = __repository.ActionBookingHeli(_rt, 0, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Heli Delete", ex.Message));
            }
            this.LoadHeliDataCallback(LoadHeliData(BookingTravelPackageResultData.RowID));
            IsHeliBusy = false;
        }

        private void OnDeleteLeadingData(GetBookingLeadingResult pRecord) {
            this.IsBusy = true;
            try {
                GetBookingLeadingResult result = pRecord;
                ActionBookingLeadingRt _rt = new ActionBookingLeadingRt();
                ActionLeadingBookingResultData = new ActionBookingLeadingRt() { bIp = LoginInfo.wCurrentIp };
                ActionLeadingBookingResultData.pBookingLeadingResult = new GetBookingLeadingResult();
                ActionLeadingBookingResultData.pBookingResult = new SetBookingResult();
                ActionLeadingBookingResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();
                ActionLeadingBookingResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();

                ActionLeadingBookingResultData.pBookingResult.RowID = result.wBookingRid;
                ActionLeadingBookingResultData.pBookingResult.wCancelDt = DateTime.Now.Date;

                SetBookingLeadingDetails(result);
                SetBookingLeadingActivityLogForDelete(result);

                _rt = ActionLeadingBookingResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingLeadingRp _rp = __repository.ActionBookingLeading(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking Leading Details Delete", ex.Message));
            }
            this.LoadLeadingDataCallback(LoadLeadingData(BookingTravelPackageResultData.RowID));
            this.IsBusy = false;
        }

        private void OnDeletePassengerInfoData(GetPassengerDetailsByBookingId_BookingResult pRecord) {
            List<SetPassengerDetailsResult> _passengerList = new List<SetPassengerDetailsResult>();
            if (ActionBookingTravelPackageResultData.pPassengerDetailsResult != null) {
                _passengerList = ActionBookingTravelPackageResultData.pPassengerDetailsResult.ToList();
            }
            if (ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult == null) {
                ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult = new List<SetPassengerTravelDocResult>().ToArray();
            }
            List<SetPassengerTravelDocResult> _passengerTravelDocList = new List<SetPassengerTravelDocResult>();
            if (ActionBookingFerryResultData != null && ActionBookingFerryResultData.pSetPassengerTravelDocResult != null) {
                _passengerTravelDocList = ActionBookingFerryResultData.pSetPassengerTravelDocResult.ToList();
            }
            //_passengerList.Remove(_passengerList.FirstOrDefault(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo));
            _passengerList.FindAll(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo).ForEach(x => x.wStatus = "T");
            _passengerList.FindAll(r => r.wPassengerSeqNo == pRecord.wPassengerSeqNo).ForEach(x => x.wPassengerBookingStatus = "DL");
            //GetPassengerDetailsByBookingIdResult.Remove(pRecord);
            int infoIndex = GetPassengerDetailsByBookingIdResult.IndexOf(pRecord);
            if (infoIndex > -1) {
                GetPassengerDetailsByBookingIdResult[infoIndex].wPassengerBookingStatus = "DL";
                GetPassengerDetailsByBookingIdResult[infoIndex].wStatus = "T";
            }
            if (_passengerTravelDocList != null && _passengerTravelDocList.Count > 0) {
                _passengerTravelDocList.Remove(_passengerTravelDocList.FirstOrDefault(r => r.wSeqNo == pRecord.wPassengerSeqNo));
            }
            ActionBookingTravelPackageResultData.pPassengerDetailsResult = _passengerList.ToArray();
            ActionBookingTravelPackageResultData.pSetPassengerTravelDocResult = _passengerTravelDocList.ToArray();
            if (GetPassengerDetailsByBookingIdResult != null)
                wNoOfClient = GetPassengerDetailsByBookingIdResult.Count(item => item.wPassengerBookingStatus != "DL");
        }

        private void OnDeletePickUpData(GetBookingPickUpResult pRecord) {
            try {
                ActionPickUpBookingResultData = new ActionBookingPickUpRt() { bIp = LoginInfo.wCurrentIp };
                GetBookingPickUpResult result = pRecord;
                ActionBookingPickUpRt _rt = new ActionBookingPickUpRt();
                ActionPickUpBookingResultData.pBookingPickUpResult = new GetBookingPickUpResult();
                //ActionPickUpBookingResultData.pBookingPickUpResult.wUpdBy = (long)LoginInfo.wUserRid;
                ActionPickUpBookingResultData.pBookingPickUpResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionPickUpBookingResultData.pBookingPickUpResult.RowID = result.RowID;
                ActionPickUpBookingResultData.pBookingPickUpResult.wBookingStatus = "CL";
                ActionPickUpBookingResultData.pBookingPickUpResult.wStatus = 'A';
                ActionPickUpBookingResultData.pBookingPickUpResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionPickUpBookingResultData.pBookingPickUpResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionPickUpBookingResultData.pBookingPickUpResult.wUseBlackCard = 'N';
                ActionPickUpBookingResultData.pBookingResult = new BookingService.SetBookingResult();
                ActionPickUpBookingResultData.pBookingResult.RowID = result.wBookingRid;
                ActionPickUpBookingResultData.pBookingResult.wCancelDt = DateTime.Now.Date;
                ActionPickUpBookingResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();
                SetBookingPickUpActivityLogForDelete(result);
                ActionPickUpBookingResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();
                _rt = ActionPickUpBookingResultData;
                _rt.bActionType = 'D';
                ParamIn.bActionType = ActionType.DELETE;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingPickUpRp _rp = __repository.ActionBookingPickUp(_rt, ParamIn.bActionType);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "PickUp Booking", ex.Message));
            }
            this.LoadPickUpDataCallback(LoadPickUpData(BookingTravelPackageResultData.RowID));
        }

        private void OnDeletePrivatePlaneData(GetBookingPrivatePlaneResult pRecord) {
            try {
                GetBookingPrivatePlaneResult result = pRecord;
                ActionBookingPrivatePlaneRt _rt = new ActionBookingPrivatePlaneRt();
                ActionBookingPrivatePlaneResultData = new ActionBookingPrivatePlaneRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult = new GetBookingPrivatePlaneResult();

                SetPrivatPlaneBookingDetails(result);
                SetBookingPrivatePlaneActivityLogForDelete(result);

                _rt = ActionBookingPrivatePlaneResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pBookingPrivatePlaneResult.wIsUseBlackCard = 'N';

                if (_rt.pBookingPrivatePlaneResult.wStatus == '\0') {
                    _rt.pBookingPrivatePlaneResult.wStatus = 'T';
                }

                ActionBookingPrivatePlaneRp _rp = __repository.ActionBookingPrivatePlane(_rt, result.wBookingRid, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", ex.Message));
            }
            this.LoadPrivatePlaneDataCallback(LoadPrivatePlaneData(BookingTravelPackageResultData.RowID));
        }

        private void OnDeleteRestaurantData(GetBookingRestaurantResult pRecord) {
            try {
                GetBookingRestaurantResult result = pRecord;
                ActionBookingRestaurantRt _rt = new ActionBookingRestaurantRt();
                ActionBookingRestaurantResultData = new ActionBookingRestaurantSubRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult = new GetBookingRestaurantResult();

                SetRestaurantBookingDetails(result);

                _rt.pResult = ActionBookingRestaurantResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.pResult.pSetBookingRestaurantResult.wAcceptBTM = 'N';
                _rt.pResult.pSetBookingRestaurantResult.wIsMinCharge = 'N';
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingRestaurantRp _rp = __repository.ActionBookingRestaurant(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Restaurant  Delete", ex.Message));
            }
            this.LoadRestaurantDataCallback(LoadRestaurantData(BookingTravelPackageResultData.RowID));
        }

        private void OnDeleteShowTicketData(GetBookingShowTicketResult pRecord) {
            this.IsBusy = true;
            try {
                GetBookingShowTicketResult result = pRecord;
                ActionBookingShowTicketRt _rt = new ActionBookingShowTicketRt();
                ActionBookingShowTicketResultData = new ActionBookingShowTicketRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingShowTicketResultData.pBookingShowTicketResult = new GetBookingShowTicketResult();

                SetShowTicketBookingDetails(result);
                SetBookingShowTicketActivityLogForDelete(result);

                _rt.pResult = ActionBookingShowTicketResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingShowTicketRp _rp = __repository.ActionBookingShowTicket(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking ShowTicket Delete", ex.Message));
            }
            this.LoadShowTicketDataCallback(LoadShowTicketData(BookingTravelPackageResultData.RowID));
            this.IsBusy = false;
        }

        private void OnDeleteTourGuideData(GetBookingTourDetailsByPackageIdResult pRecord) {
            this.IsBusy = true;
            try {
                GetBookingTourDetailsByPackageIdResult result = pRecord;
                ActionBookingTourRt _rt = new ActionBookingTourRt();
                ActionBookingTourResultData = new ActionBookingTourRt() { bIp = LoginInfo.wCurrentIp };
                ActionBookingTourResultData.pBookingTourResult = new GetBookingTourGuideResult();
                ActionBookingTourResultData.pBookingResult = new SetBookingResult();
                ActionBookingTourResultData.pAdditionalExpenses = new List<AdditionalExpensesResult>().ToArray();
                ActionBookingTourResultData.pVoucherResult = new List<SeteVoucherResult>().ToArray();

                SetTourGuideDetails(result);
                SetTourGuideActivityLogForDelete(result);

                _rt = ActionBookingTourResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingTourRp _rp = __repository.ActionBookingTour(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Booking TourGuide Delete", ex.Message));
            }
            this.LoadTourDataCallback(LoadTourData(BookingTravelPackageResultData.RowID));
            this.IsBusy = false;
        }

        private void OnDeleteVoucherData(SeteVoucherResult pRecord) {
            if (VoucherLstData != null && pRecord != null) {
                VoucherLstData.Remove(pRecord);
                pRecord.wStatus = "T";
                if (RemoveVoucherLstData == null)
                    RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
                RemoveVoucherLstData.Add(pRecord);
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (BookingResultData != null && BookingResultData.RowID > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = BookingResultData.wDebitAgentCodeIn, wCrtDt = BookingResultData.wDebitDt };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = BookingResultData.RowID, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (BookingTravelPackageResultData != null && !string.IsNullOrEmpty(_param.bRefNo) && BookingTravelPackageResultData.wReceiptNo != _param.bRefNo)
                    BookingTravelPackageResultData.wReceiptNo = _param.bRefNo;
                UcCashTransferVM.BookingRid = BookingResultData.RowID;
                await UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private void RemoveBookingPickUp(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmCancelBooking, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "PICKUPPASSENGERLIST");
            }
        }

        private void RemoveBookingPrivatePlane(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "PRIVATEPLANETICKETBOOKINGLST");
            }
        }

        private void RemoveBookingRestaurant(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGRESTAURANTLIST");
            }
        }

        private void RemoveBookingVisa(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VISAAPPLICATIONBOOKINGLST");
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }

        private void SetAdditionalExpensesBookingDetails(GetAddExpDetailsByPackageIdResult result) {
            if (result != null) {
                ActionBookingAddExpResultData.pAdditionalExpenses.RowID = result.RowID;

                if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingAddExpResultData.pAdditionalExpenses.wBookingStatus = "RF";
                } else {
                    ActionBookingAddExpResultData.pAdditionalExpenses.wBookingStatus = "CL";
                }
                //ActionBookingAddExpResultData.pAdditionalExpenses.wUpdBy = (Int64)LoginInfo.wUserRid;
                ActionBookingAddExpResultData.pAdditionalExpenses.wUpdBy = base.UpdateUserRid ?? 0;

                if (ActionBookingAddExpResultData.pAdditionalExpenses.wIsUseBlackCard == '\0') {
                    ActionBookingAddExpResultData.pAdditionalExpenses.wIsUseBlackCard = 'F';
                }
            }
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wBookingRid = ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID;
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
                    objAdditionalExpensesResult.SetAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard;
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
                        objAdditionalExpensesResult.wSetBookingResult.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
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
                            //objVoucher.wBookingRid = result.wBookingRefRid;
                            objVoucher.wVoucherType = item.wVoucherType;
                            objVoucher.wAmount = item.wAmount;
                            objVoucher.wServiceCounterName = item.wServiceCounterName;
                            objVoucher.wServiceCounterRid = item.wServiceCounterRid;
                            objVoucher.wLineGrp = string.IsNullOrEmpty(item.wLineGrp) ? string.Empty : item.wLineGrp;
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

        private void SetAirTicketActivityLogForDelete(GetAirTicketDetailsByPackageIdResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("AIR BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "AIR BOOKING";
            }
        }

        private void SetAirTicketBookingDetails(GetAirTicketDetailsByPackageIdResult result) {
            if (result != null) {
                ActionBookingAirTicketResultData.pBookingAirTicketResult.RowID = result.RowID;
                //ActionBookingAirTicketResultData.pBookingAirResult.wIsDomesticFlight = result.wIsDomesticFlight;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund = result.wIsRefund;
                //ActionBookingAirTicketResultData.pBookingAirResult.wIsReturn = result.wIsReturn;
                //ActionBookingAirTicketResultData.pBookingAirResult.wDepartureTerminal = result.wDepartureTerminal;
                //ActionBookingAirTicketResultData.pBookingAirResult.wDepartureAirport = result.wDepartureAirport;
                ///ActionBookingAirTicketResultData.pBookingAirResult.wArrivalAirport = result.wArrivalAirport;
                //ActionBookingAirTicketResultData.pBookingAirResult.wClassCd = result.wClassCd;
                //ActionBookingAirTicketResultData.pBookingAirResult.wArrivalDateTime = result.wArrivalDateTime;
                //ActionBookingAirTicketResultData.pBookingAirResult.wTakeOffDateTime = result.wTakeOffDatetime;
                //ActionBookingAirTicketResultData.pBookingAirResult.wExpiryDate = result.wExpiryDate;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wStatus = 'A';
                if (!string.IsNullOrEmpty(result.wStatusCode) && result.wStatusCode.ToLower().Equals("c")) {
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "RF";
                } else {
                    ActionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "CL";
                }
                //ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdBy = (Int64)LoginInfo.wUserRid;
                ActionBookingAirTicketResultData.pBookingAirTicketResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
        }

        private void SetBookingActivityLogForDelete(GetBookingVisaResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("VISA APPLICATION")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "Visa";
            }
        }

        private void SetBookingAddExpActivityLogForDelete(GetAddExpDetailsByPackageIdResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("ADDEXP BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "ADDEXP BOOKING";
            }
        }

        private BookingService.SetBookingResult SetBookingDetailObject() {
            if (BookingResultData != null && BookingResultData.RowID > 0) {
                ActionBookingTravelPackageResultData.pBookingResult.RowID = BookingResultData.RowID;
            }
            ActionBookingTravelPackageResultData.pBookingResult.wRefNo = this.BookingResultData?.wRefNo;
            ActionBookingTravelPackageResultData.pBookingResult.wGUID = Guid.NewGuid();
            ActionBookingTravelPackageResultData.pBookingResult.wBookingType = "TRAVEL_PACKAGE";// booking type is Helicopter need to modified with enum or mLookup table

            ActionBookingTravelPackageResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);
            ActionBookingTravelPackageResultData.pBookingResult.wReqCounterRid = UcStrCounterAndAccountVM.wReqStrCounter == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);
            ActionBookingTravelPackageResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;

            ActionBookingTravelPackageResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

            ActionBookingTravelPackageResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;

            ActionBookingTravelPackageResultData.pBookingResult.wReqCustomerRid = UcStrCounterAndAccountVM.wClientRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);
            ActionBookingTravelPackageResultData.pBookingResult.wDebitCustomerRid = UcStrCounterAndAccountVM.wDebitClientAccount == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

            ActionBookingTravelPackageResultData.pBookingResult.wEventCodeRid = UcStrCounterAndAccountVM.wEventCodeRid;
            ActionBookingTravelPackageResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

            ActionBookingTravelPackageResultData.pBookingResult.wReqUserRid = 0;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        var staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            ActionBookingTravelPackageResultData.pBookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    ActionBookingTravelPackageResultData.pBookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}

            ActionBookingTravelPackageResultData.pBookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            ActionBookingTravelPackageResultData.pBookingResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText == null ? "" : UcStrCounterAndAccountVM.ComboText;
            ActionBookingTravelPackageResultData.pBookingResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? "" : UcStrCounterAndAccountVM.wAssistantBookerPhn;

            ActionBookingTravelPackageResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionBookingTravelPackageResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
            //ActionBookingTravelPackageResultData.pBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionBookingTravelPackageResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionBookingTravelPackageResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;

            ActionBookingTravelPackageResultData.pBookingResult.wDebitDt = (DateTime)UcDebitDateVM.wDebitDate;
            ActionBookingTravelPackageResultData.pBookingResult.wDebitDate = UcDebitDateVM.wDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
            ActionBookingTravelPackageResultData.pBookingResult.wExpDt = (DateTime)UcDebitDateVM.wExpenseDateTime;

            ActionBookingTravelPackageResultData.pBookingResult.wOtherReason = string.Empty;
            if (new string[] { "RF", "CL" }.Contains(ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus)) {
                ActionBookingTravelPackageResultData.pBookingResult.wCancelDt = UcDebitDateVM.wCancelDate;
                ActionBookingTravelPackageResultData.pBookingResult.wCancelDate = UcDebitDateVM.wCancelDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                ActionBookingTravelPackageResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
                ActionBookingTravelPackageResultData.pBookingResult.wCancelReasonCd = UcDebitDateVM.wCancelReason;
                ActionBookingTravelPackageResultData.pBookingResult.wOtherReason = UcDebitDateVM.wOtherReason == null ? string.Empty : UcDebitDateVM.wOtherReason;
                if (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus == "RF") {
                    ActionBookingTravelPackageResultData.pBookingResult.wCancelDebitDt = UcDebitDateVM.wCancelDebitDate;
                    ActionBookingTravelPackageResultData.pBookingResult.wCancelDebitDate = UcDebitDateVM.wCancelDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                }
            }

            ActionBookingTravelPackageResultData.pBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wOwnerCode;

            ActionBookingTravelPackageResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionBookingTravelPackageResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
            ActionBookingTravelPackageResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionBookingTravelPackageResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionBookingTravelPackageResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;

            ActionBookingTravelPackageResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            ActionBookingTravelPackageResultData.pBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            ActionBookingTravelPackageResultData.pBookingResult.wDepositDebitDate = UcStrCounterAndAccountVM.wDepositDebitDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? DateTime.Today.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
            ActionBookingTravelPackageResultData.pBookingResult.wGiftReasonCd = SelectedGiftReasonCd;
            ActionBookingTravelPackageResultData.pBookingResult.wBookingStatus = BookingTravelPackageResultData.wBookingStatus;

            return ActionBookingTravelPackageResultData.pBookingResult;
        }

        private SetBookingResult SetBookingDetailsFromAdditionalExpensesServiceCounter(AdditionalExpenseServiceCounter pAdditionalExpensesServiceCounter) {
            SetBookingResult wSetBookingResult = new SetBookingResult();
            if (pAdditionalExpensesServiceCounter != null) {
                wSetBookingResult = new SetBookingResult {
                    wAgentCode = pAdditionalExpensesServiceCounter.wAgentCode1,
                    wBookingType = "ADDITIONALEXPENSES",
                    wDebitCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitStrCounter) : -1,
                    wReqCounterRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wReqStrCounter) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wReqStrCounter) : -1,
                    wReqAgentCodeIn = pAdditionalExpensesServiceCounter.wAccountRequested,
                    wDebitAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wApprovalAgentCodeIn = pAdditionalExpensesServiceCounter.wDebitAccount,
                    wReqCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wClientRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wClientRequested) : -1,
                    wDebitCustomerRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wDebitClientAccount) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wDebitClientAccount) : -1,
                    wReqDepartment = pAdditionalExpensesServiceCounter.wDepartmentRequested,
                    wReqUserRid = !string.IsNullOrEmpty(pAdditionalExpensesServiceCounter.wStaffRequested) ? Convert.ToInt64(pAdditionalExpensesServiceCounter.wStaffRequested) : -1,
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

        private void SetBookingFerryActivityLogForDelete(GetFerryDetailsByPackageIdResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("FERRY BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "FERRY BOOKING";
            }
        }

        private void SetBookingHeliActivityLogForDelete(GetHeliDetailsByPackageIdResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("HELI BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "HELI BOOKING";
            }
        }

        private void SetBookingLeadingActivityLogForDelete(GetBookingLeadingResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("Leading Service")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "LeadingService";
            }
        }

        private void SetBookingLeadingDetails(GetBookingLeadingResult result) {
            if (result != null) {
                if (result != null) {
                    ActionLeadingBookingResultData.pBookingLeadingResult.RowID = result.RowID;

                    if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus.ToLower().Equals("c")) {
                        ActionLeadingBookingResultData.pBookingLeadingResult.wBookingStatus = "RF";
                    } else {
                        ActionLeadingBookingResultData.pBookingLeadingResult.wBookingStatus = "CL";
                    }

                    ActionLeadingBookingResultData.pBookingLeadingResult.wStatus = 'A';
                    //ActionLeadingBookingResultData.pBookingLeadingResult.wUpdBy = (Int64)LoginInfo.wUserRid;
                    ActionLeadingBookingResultData.pBookingLeadingResult.wUpdBy = base.UpdateUserRid ?? 0;
                    ActionLeadingBookingResultData.pBookingLeadingResult.wUseBlackCard = 'N';
                }
            }
        }

        private void SetBookingPickUpActivityLogForDelete(GetBookingPickUpResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("PickUp Service")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "PickUpService";
            }
        }

        private void SetBookingPrivatePlaneActivityLogForDelete(GetBookingPrivatePlaneResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("FERRY BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "FERRY BOOKING";
            }
        }

        private void SetBookingShowTicketActivityLogForDelete(GetBookingShowTicketResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("SHOW TICKET")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "SHOW TICKET";
            }
        }

        private void SetBookingTravelPackage(GetBookingTravelPackageResult result) {
            if (result != null) {
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID = result.RowID;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wStatus = 'T';
                if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "RF";
                } else {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus = "CL";
                }

                ActionBookingTravelPackageResultData.pBookingResult = new SetBookingResult();
                ActionBookingTravelPackageResultData.pBookingResult.RowID = result.wBookingRid;
                ActionBookingTravelPackageResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingTravelPackageResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
        }

        private void SetBookingTravelPackageDatailObject() {
            if (BookingTravelPackageResultData != null) {
                if (BookingTravelPackageResultData.RowID > 0) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID = BookingTravelPackageResultData.RowID;
                }

                if (BookingResultData != null && BookingResultData.RowID > 0) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingRid = BookingResultData.RowID;
                }

                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wReceiptNo = BookingTravelPackageResultData.wReceiptNo;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wOrderNo = BookingTravelPackageResultData.wOrderNo;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wExpAmt = BookingTravelPackageResultData.wExpAmt;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wTotalAmt = TotalAmount;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wTotalCost = TotalCost;

                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wRemark = BookingTravelPackageResultData.wRemark;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wDeptCd = BookingTravelPackageResultData.wDeptCd;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wDestCd = BookingTravelPackageResultData.wDestCd;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wCurrCode = BookingTravelPackageResultData.wCurrCode;

                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wSeqNo = BookingTravelPackageResultData.wSeqNo;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wPaymentMethod = PaymentMethod;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wCrtBy = base.UpdateUserRid ?? 0;
                //ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wUpdBy = (long)LoginInfo.wUserRid;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wUpdDt = RollsMary.Share.Utils.Now;
                // ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wTravelPackageStatus = BookingTravelPackageResultData.wTravelPackageStatus;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wPkgTypeCd = BookingTravelPackageResultData.wPkgTypeCd;

                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wPaymentMethod = PaymentMethod;
                ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wStatus = 'A';
                if (BookingTravelPackageResultData.wTravelAgencyRid > 0) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wTravelAgencyRid = BookingTravelPackageResultData.wTravelAgencyRid;
                }

                if ((wStartDate != null) && (!(wStartDate.Equals(DateTime.MinValue)))) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wStartDt = (DateTime)wStartDate;
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wStartDate = wStartDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                }

                if ((wEndDate != null) && (!(wEndDate.Equals(DateTime.MinValue)))) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wEndDt = (DateTime)wEndDate;
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wEndDate = wEndDate?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                }

                if (BookingTravelPackageResultData.wRemark == null) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wRemark = string.Empty;
                }

                if (BookingTravelPackageResultData.wDeptCd == null) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wDeptCd = string.Empty;
                }

                if (BookingTravelPackageResultData.wDestCd == null) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wDestCd = string.Empty;
                }

                if (BookingTravelPackageResultData.wPkgTypeCd == null) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wPkgTypeCd = string.Empty;
                }
                if (BookingTravelPackageResultData.wTravelPkgTypeRid > 0) {
                    ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wTravelPkgTypeRid = BookingTravelPackageResultData.wTravelPkgTypeRid;
                }
            }
        }

        private void SetCheckInServiceDetails(GetCheckInServiceResult result) {
            if (result != null) {
                ActionCheckInServiceResultData.pGetCheckInServiceResult.RowID = result.RowID;
                ActionCheckInServiceResultData.pGetCheckInServiceResult.wBookingStatus = "DL";
                //ActionCheckInServiceResultData.pGetCheckInServiceResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionCheckInServiceResultData.pGetCheckInServiceResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceResultData.pGetCheckInServiceResult.wUpdDt = RollsMary.Share.Utils.Now;
                ActionCheckInServiceResultData.pGetCheckInServiceResult.wVIPRoom = 'N';
                ActionCheckInServiceResultData.pGetCheckInServiceResult.wStatus = 'T';
                ActionCheckInServiceResultData.pBookingResult = new SetBookingResult();
                ActionCheckInServiceResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionCheckInServiceResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionCheckInServiceResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
            }
        }

        private void SetFerryBookingDetails(GetFerryDetailsByPackageIdResult result) {
            if (result != null) {
                ActionBookingFerryResultData.pBookingFerryResult.RowID = result.RowID;
                if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingFerryResultData.pBookingFerryResult.wBookingStatus = "RF";
                } else {
                    ActionBookingFerryResultData.pBookingFerryResult.wBookingStatus = "CL";
                }
                //ActionBookingFerryResultData.pBookingFerryResult.wUpdBy = (Int64)LoginInfo.wUserRid;
                ActionBookingFerryResultData.pBookingFerryResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
        }

        private void SetHeliBookingDetails(GetHeliDetailsByPackageIdResult result) {
            if (result != null) {
                ActionBookingHeliResultData.pBookingHeliResult.RowID = result.RowID;

                if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingHeliResultData.pBookingHeliResult.wBookingStatus = "RF";
                } else {
                    ActionBookingHeliResultData.pBookingHeliResult.wBookingStatus = "CL";
                }
                ActionBookingHeliResultData.pBookingHeliResult.wStatus = 'A';
                ActionBookingHeliResultData.pBookingHeliResult.wIsCharteredFlight = 'N';
                //ActionBookingHeliResultData.pBookingHeliResult.wUpdBy = (Int64)LoginInfo.wUserRid;
                ActionBookingHeliResultData.pBookingHeliResult.wUpdBy = base.UpdateUserRid ?? 0;

                if (ActionBookingHeliResultData.pBookingHeliResult.wUseBlackCardFlag == '\0') {
                    ActionBookingHeliResultData.pBookingHeliResult.wUseBlackCardFlag = 'F';
                }
            }
        }

        private void SetLeadingDetailsObject(GetBookingLeadingResult GetBookingLeadingDetailsByPackageId) {
            BookingLeadingResultData = new GetBookingLeadingResult();

            if (BookingLeadingResultData != null && GetBookingLeadingDetailsByPackageId != null) {
                BookingLeadingResultData.RowID = GetBookingLeadingDetailsByPackageId.RowID;
                BookingLeadingResultData.wBookingRid = GetBookingLeadingDetailsByPackageId.wBookingRid;

                BookingLeadingResultData.wRefNo = GetBookingLeadingDetailsByPackageId.wRefNo;
                BookingLeadingResultData.wRegion = GetBookingLeadingDetailsByPackageId.wRegion;
                BookingLeadingResultData.wTravelAgencyRid = GetBookingLeadingDetailsByPackageId.wTravelAgencyRid;
                BookingLeadingResultData.wRemark = GetBookingLeadingDetailsByPackageId.wRemark;
                BookingLeadingResultData.wOrderNo = GetBookingLeadingDetailsByPackageId.wOrderNo;
                BookingLeadingResultData.wNoofPolice = GetBookingLeadingDetailsByPackageId.wNoofPolice;
                BookingLeadingResultData.wStartDt = GetBookingLeadingDetailsByPackageId.wStartDt;
                BookingLeadingResultData.wPaymentMethod = GetBookingLeadingDetailsByPackageId.wPaymentMethod;
                BookingLeadingResultData.wCurrCode = GetBookingLeadingDetailsByPackageId.wCurrCode;
                BookingLeadingResultData.wReceiptNo = GetBookingLeadingDetailsByPackageId.wReceiptNo;
                BookingLeadingResultData.wExpenseAmt = GetBookingLeadingDetailsByPackageId.wExpenseAmt;
                BookingLeadingResultData.wTotalAmt = GetBookingLeadingDetailsByPackageId.wTotalAmt;
                BookingLeadingResultData.wTotalCost = GetBookingLeadingDetailsByPackageId.wTotalCost;
                //BookingLeadingResultData.wBookingLeadingStatusTitle = GetBookingLeadingDetailsByPackageId.wBookingLeadingStatusTitle;
                BookingLeadingResultData.wBookingStatus = GetBookingLeadingDetailsByPackageId.wBookingStatus;

                BookingLeadingResultData.wUpdByCName = GetBookingLeadingDetailsByPackageId.wUpdByCName;
                BookingLeadingResultData.wUpdDt = GetBookingLeadingDetailsByPackageId.wUpdDt;
                BookingLeadingResultData.wCrtDt = GetBookingLeadingDetailsByPackageId.wCrtDt;
                BookingLeadingResultData.wCreatedByCName = GetBookingLeadingDetailsByPackageId.wCreatedByCName;
            }
        }

        private void SetPassangerStatus() {
            if (ActionBookingTravelPackageResultData != null) {
                string _status = BookingStatus == "UQ" ? "CL" : BookingStatus;
                if (ActionBookingTravelPackageResultData.pPassengerDetailsResult != null && ActionBookingTravelPackageResultData.pPassengerDetailsResult.Count() > 0) {
                    ActionBookingTravelPackageResultData.pPassengerDetailsResult.ToList().Where(c => c.wPassengerBookingStatus != "DL").Select(c => { c.wPassengerBookingStatus = _status; return c; }).ToList();
                    GetPassengerDetailsByBookingIdResult.Where(c => c.wPassengerBookingStatus != "DL").Select(c => { c.wPassengerBookingStatus = _status; return c; }).ToList();
                }
            }
        }

        private void SetPrivatPlaneBookingDetails(GetBookingPrivatePlaneResult result) {
            if (result != null) {
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.RowID = result.RowID;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wBookingStatus = "CL";
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wUpdBy = result.wUpdBy;
                ActionBookingPrivatePlaneResultData.pBookingPrivatePlaneResult.wUpdDt = RollsMary.Share.Utils.Now;
            }
        }

        private void SetRestaurantBookingDetails(GetBookingRestaurantResult result) {
            if (result != null) {
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.RowID = result.RowID;
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wBookingStatus = "CL";
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUpdBy = result.wUpdBy;
                ActionBookingRestaurantResultData.pSetBookingRestaurantResult.wUpdDt = RollsMary.Share.Utils.Now;
            }
        }

        private void SetShowTicketBookingDetails(GetBookingShowTicketResult result) {
            if (result != null) {
                ActionBookingShowTicketResultData.pBookingShowTicketResult.RowID = result.RowID;

                if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "RF";
                } else {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wBookingStatus = "CL";
                }
                //ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = (Int64)LoginInfo.wUserRid;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdBy = base.UpdateUserRid ?? 0;

                if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard == '\0') {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wUseBlackCard = 'F';
                }
                if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus == '\0') {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wStatus = 'T';
                }
                if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket == '\0') {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wHaveTicket = 'N';
                }
                if (ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket == '\0') {
                    ActionBookingShowTicketResultData.pBookingShowTicketResult.wScalpedTicket = 'N';
                }
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wShowDt = DateTime.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wCrtDt = RollsMary.Share.Utils.Now;
                ActionBookingShowTicketResultData.pBookingShowTicketResult.wUpdDt = RollsMary.Share.Utils.Now;
            }
        }

        private void SetTourGuideActivityLogForDelete(GetBookingTourDetailsByPackageIdResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("TOURGUIDE BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "TOURGUIDE BOOKING";
            }
        }

        private void SetTourGuideDetails(GetBookingTourDetailsByPackageIdResult result) {
            if (result != null) {
                ActionBookingTourResultData.pBookingTourResult = new GetBookingTourGuideResult {
                    RowID = result.RowID,
                    wBookingRid = result.wBookingRid,
                    wRegion = result.wRegion,
                    wTravelAgencyRid = result.wTravelAgencyRid,
                    wOrderNo = result.wOrderNo,
                    wEndtDt = result.wEndtDt,
                    wBookingStatus = "CL",
                    wStartDt = (DateTime)result.wStartDt,
                    wCurrCode = result.wCurrCode,
                    wPaymentMethod = result.wPaymentMethod,
                    wReceiptNo = result.wReceiptNo,
                    wExpenseAmt = result.wExpenseAmt,
                    wTotalAmt = result.wTotalAmt,
                    wLang = result.wLang,
                    wRemark = result.wRemark,
                    wStatus = 'A',
                    wCrtDt = RollsMary.Share.Utils.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    //wUpdBy = (long)LoginInfo.wUserRid,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = RollsMary.Share.Utils.Now,
                    wIsUseBlackCard = 'N'
                };
                if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus.ToLower().Equals("c")) {
                    ActionBookingTourResultData.pBookingTourResult.wBookingStatus = "RF";
                } else {
                    ActionBookingTourResultData.pBookingTourResult.wBookingStatus = "CL";
                }
                //BookingResultData.wUpdBy = (Int64)LoginInfo.wUserRid;
                BookingResultData.wUpdBy = base.UpdateUserRid ?? 0;

                //if (BookingTourResultData.wUseBlackCard == null || BookingTourResultData.wUseBlackCard == '\0')
                //{
                //    BookingTourResultData.wUseBlackCard = 'F';
                //}
                if (ActionBookingTourResultData.pBookingTourResult.wStatus == '\0') {
                    ActionBookingTourResultData.pBookingTourResult.wStatus = 'T';
                }
            }
        }

        private void SetTravelPackageActivityLogForDelete(GetBookingTravelPackageResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY")) {
                    if (item.wTitle.ToUpper().Equals("TRAVEL PACKAGE BOOKING")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "TRAVEL PACKAGE BOOKING";
            }
        }

        private void SetVisaBookingDetails(GetBookingVisaResult pGetBookingVisaResult) {
            if (pGetBookingVisaResult != null) {
                ActionBookingVisaDtlResultData.pBookingVisaResult.RowId = pGetBookingVisaResult.RowId;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingRid = pGetBookingVisaResult.wBookingRid;

                ActionBookingVisaDtlResultData.pBookingVisaResult.wBookingStatus = "CL";
                ActionBookingVisaDtlResultData.pBookingVisaResult.wOrderNo = pGetBookingVisaResult.wOrderNo;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wApplyDt = pGetBookingVisaResult.wApplyDt;

                ActionBookingVisaDtlResultData.pBookingVisaResult.wPlaceOfIssue = pGetBookingVisaResult.wPlaceOfIssue;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wPaymentMethod = pGetBookingVisaResult.wPaymentMethodCode;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wCurrCode = pGetBookingVisaResult.wCurrCode;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wExpAmt = pGetBookingVisaResult.wExpAmt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wTotalAmt = pGetBookingVisaResult.wTotalAmt;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdBy = pGetBookingVisaResult.wUpdBy;
                ActionBookingVisaDtlResultData.pBookingVisaResult.wUpdDt = RollsMary.Share.Utils.Now;
            }
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (ucAdditionalExpensesLstVM?.AdditionalExpensesList?.Count > 0) {
                List<AdditionalExpensesDetails> _expenseList = ucAdditionalExpensesLstVM.AdditionalExpensesList.ToList().FindAll(x => x.wBookingStatus == "P");
                if (_expenseList != null && _expenseList.Count > 0) {
                    if (ActionBookingTravelPackageResultData.pBookingTravelPackageResult.wBookingStatus == "C" && pDisplayMsg)
                        ShowMessage(DialogType.Information, string.Format(Lang.Msg_AdditionalExpensesInInProgress, _expenseList.Count));
                    else
                        AddionalExpInProgressMsg = string.Format(Lang.Msg_AdditionalExpensesInInProgress, _expenseList.Count);
                    _expenseList = null;
                } else
                    AddionalExpInProgressMsg = string.Empty;
            } else
                AddionalExpInProgressMsg = string.Empty;
        }

        private void UpdateBookingByPassengerActions() {
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count > 0) {
                if (GetPassengerDetailsByBookingIdResult.Where(y => y.wStatus == "A") != null && GetPassengerDetailsByBookingIdResult.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && GetPassengerDetailsByBookingIdResult.Where(y => y.wStatus == "A").Count() == GetPassengerDetailsByBookingIdResult.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
                    Run_RefundCommand();
                }
            }
        }

        private bool ValidateBooking() {
            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidateBookingTravelPackageObject()) {
                return false;
            }
            SetBookingDetailObject();
            SetBookingTravelPackageDatailObject();
            return true;
        }

        private bool ValidateBookingForTravelPackage() {
            if (ActionBookingTravelPackageResultData == null || ActionBookingTravelPackageResultData.pBookingTravelPackageResult == null || ActionBookingTravelPackageResultData.pBookingTravelPackageResult.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveTravelPackageBookingFirst);
                return false;
            }
            return true;
        }

        private bool ValidateBookingTravelPackageObject() {
            if (wStartDate > wEndDate) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wTravelPackage, " " + Lang.wStartDate, " " + Lang.wEndDate)));
                return false;
            }
            string tempStatus = ActionBookingTravelPackageResultData?.pBookingTravelPackageResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "UQ" && tempStatus != "CL") {
                if (wStartDate == null || wStartDate == DateTime.MinValue) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wStartDate)));
                    return false;
                } else if (wEndDate == null || wEndDate == DateTime.MinValue) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wEndDate)));
                    return false;
                } else if (string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (string.IsNullOrEmpty(BookingTravelPackageResultData.wCurrCode) || BookingTravelPackageResultData.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wCurrCode)));
                    return false;
                }
                if (PaymentMethod == "GC" && tempStatus != "" && UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wStaffReqForBooking)));
                    return false;
                }
            }
            if (!string.IsNullOrEmpty(BookingTravelPackageResultData.wDeptCd) && !string.IsNullOrEmpty(BookingTravelPackageResultData.wDestCd) && !string.IsNullOrEmpty(BookingTravelPackageResultData.wDeptCd.Trim()) && !string.IsNullOrEmpty(BookingTravelPackageResultData.wDestCd.Trim())) {
                if (BookingTravelPackageResultData.wDeptCd == BookingTravelPackageResultData.wDestCd) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wTravelPackage, " " + Lang.wDeparture, " " + Lang.wDestination)));
                    return false;
                }
            }

            return true;
        }

        private bool ValidateCommonBookingObject() {
            Int64 debitCounterRid;
            Int64 reqStrCounter;
            Int64 clientRequested;
            Int64 debitClientAccount;
            Int64 staffRequested;

            Int64.TryParse(UcStrCounterAndAccountVM.wDebitStrCounter, out debitCounterRid);
            Int64.TryParse(UcStrCounterAndAccountVM.wReqStrCounter, out reqStrCounter);
            Int64.TryParse(UcStrCounterAndAccountVM.wClientRequested, out clientRequested);
            Int64.TryParse(UcStrCounterAndAccountVM.wDebitClientAccount, out debitClientAccount);
            Int64.TryParse(UcStrCounterAndAccountVM.wStaffRequested, out staffRequested);

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        var staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            staffRequested = staff.RowID;
            //    }
            //} else {
            //    staffRequested = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}
            if (!ValidateAutoComplete()) return false;
            staffRequested = UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wDebitAccount)));
                return false;
            }
            //确认消费时要check確認戶主/授權人
            if (ActionBookingTravelPackageResultData?.pBookingTravelPackageResult?.wBookingStatus == "C" && UcStrCounterAndAccountVM.UcAgentVM.AgentData?.wType == "AGENT" && string.IsNullOrEmpty(UcStrCounterAndAccountVM.cmbOwnerText)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wAccOwnerAuthorizer)));
                return false;
            }
            string tempStatus = ActionBookingTravelPackageResultData?.pBookingTravelPackageResult?.wBookingStatus ?? "P";
            if (tempStatus != "P" && tempStatus != "RF" && tempStatus != "CL" && tempStatus != "UQ") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if (UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UcDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTravelPackage, " " + Lang.txtDebitDate)));
                    return false;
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
            //出發城市
            if (SelectedDeparture == null) {
                if (!string.IsNullOrWhiteSpace(DepartureName) && DepartureCityLst?.Count > 0) {
                    if (DepartureCityLst.Count(obj => obj.Title == DepartureName) == 0) {
                        DepartureName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDepartureCityError);
                        return false;
                    } else {
                        SelectedDeparture = DepartureCityLst.FirstOrDefault(dl => dl.Title == DepartureName);
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartureName) && (DepartureCityLst == null || DepartureCityLst.Count == 0)) {
                    DepartureName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgDepartureCityError);
                    return false;
                }
            }
            //目的地
            if (SelectedDestination == null) {
                if (!string.IsNullOrWhiteSpace(DestinationName) && DepartureCityLst?.Count > 0) {
                    if (DepartureCityLst.Count(obj => obj.Title == DestinationName) == 0) {
                        DestinationName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                        return false;
                    } else {
                        SelectedDestination = DepartureCityLst.FirstOrDefault(dl => dl.Title == DestinationName);
                    }
                } else if (!string.IsNullOrWhiteSpace(DestinationName) && (DepartureCityLst == null || DepartureCityLst.Count == 0)) {
                    DestinationName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgDestinationError);
                    return false;
                }
            }
            //套票
            if (SelectedTravelPackageType == null) {
                if (!string.IsNullOrWhiteSpace(TravelPackageTypeName) && TravelPackageTypeLst != null) {
                    if (TravelPackageTypeLst.Count(obj => obj.Title == TravelPackageTypeName && obj.wDescr == "A") == 0) {
                        TravelPackageTypeName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgPackageTypeError);
                        return false;
                    } else {
                        SelectedTravelPackageType = TravelPackageTypeLst.FirstOrDefault(dl => dl.Title == TravelPackageTypeName && dl.wDescr == "A");
                    }
                } else if (!string.IsNullOrWhiteSpace(TravelPackageTypeName) && TravelPackageTypeLst == null) {
                    TravelPackageTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgPackageTypeError);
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

        private void IsShowPackage() {
            if (!string.IsNullOrEmpty(BookingTravelPackageResultData.wPkgTypeCd) && BookingTravelPackageResultData.wPkgTypeCd == "PACKAGE") {
                IsPackageEnable = true;
            } else {
                IsPackageEnable = false;
            }
            if (!IsPackageEnable)
                BookingTravelPackageResultData.wTravelPkgTypeRid = 0;
        }
        private ObservableCollection<Option> LoadTravelPackageType() {
            var List = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            var rp = __repository.GetTravelPackageTypeLst(new BookingService.GetTravelPackageTypeLstRt() { pStatus = ' ', bLangCd = LoginInfo.wUsrSysLang, bPageSize = int.MaxValue, bPageNum = 1, bIp = LoginInfo.wCurrentIp });
            if (rp.msg == "OK" && rp.wLst?.Length > 0) {
                foreach (var result in rp.wLst)
                    List.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString(), wDescr = result.wStatus.ToString() });
            }
            return List;
        }
        #endregion PRIVATE FUNCTIONS

        #region PUBLIC FUNCTIONS
        public void SetDefualtValue(ActionBookingTravelPackageRt rt) {
            string tempStatus = rt.pBookingTravelPackageResult?.wBookingStatus ?? "P";
            if (tempStatus == "P" || tempStatus == "CL" || tempStatus == "UQ" || tempStatus == "RF") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "-1" : rt.pBookingResult.wReqDepartment;
                rt.pBookingTravelPackageResult.wPaymentMethod = (rt.pBookingTravelPackageResult.wPaymentMethod = rt.pBookingTravelPackageResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pBookingTravelPackageResult.wPaymentMethod;
                rt.pBookingResult.wDebitDt = rt.pBookingResult.wDebitDt.ToString("yyyy-MM-dd") == "0001-01-01" ? DateTime.Now.Date : rt.pBookingResult.wDebitDt;
                rt.pBookingResult.wExpDt = rt.pBookingResult.wExpDt.ToString("yyyy-MM-dd") == "0001-01-01" ? DateTime.Now : rt.pBookingResult.wExpDt;
            }
        }
        #endregion PUBLIC FUNCTIONS
    }
}