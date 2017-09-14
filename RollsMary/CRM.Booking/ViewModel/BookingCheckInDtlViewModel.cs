using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
using CRM.Share.View.UserControls;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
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
    public class BookingCheckInDtlViewModel : BookingBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            if (__CancalDateVM != null) {
                __CancalDateVM.PropertyChanged -= __CancalDateVM_PropertyChanged;
                __CancalDateVM.Cleanup();
            }

            if (__ucTravelPackageVM != null) {
                __ucTravelPackageVM.Cleanup();
            }

            if (__ucAdditionalExpensesLstVM != null) {
                __ucAdditionalExpensesLstVM.PropertyChanged -= __ucAdditionalExpensesLstVM_PropertyChanged;
                __ucAdditionalExpensesLstVM.Cleanup();
            }

            if (__UcStrCounterAndAccountVM != null) {
                __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                __UcStrCounterAndAccountVM.PropertyChanged -= __UcStrCounterAndAccountVM_PropertyChanged;
                __UcStrCounterAndAccountVM.Cleanup();
            }
            if (__ucDepartDateVM != null) {
                __ucDepartDateVM.PropertyChanged -= __ucDepartDateVM_PropertyChanged;
                __ucDepartDateVM.Cleanup();
            }
            if (__ucArrivalDateVM != null) {
                __ucArrivalDateVM.PropertyChanged -= __ucArrivalDateVM_PropertyChanged;
                __ucArrivalDateVM.Cleanup();
            }
            if (__ucArrivalG15G16DtVM != null) {
                __ucArrivalG15G16DtVM.PropertyChanged -= __ucArrivalG15G16DtVM_PropertyChanged;
                __ucArrivalG15G16DtVM.Cleanup();
            }
            if (_UCDebitDateVM != null) {
                _UCDebitDateVM.PropertyChanged -= _UCDebitDateVM_PropertyChanged;
                _UCDebitDateVM.Cleanup();
            }
            if (__ucDepDateVM != null) {
                __ucDepDateVM.Cleanup();
            }
            if (_UCTicketCollectionVM != null) {
                _UCTicketCollectionVM.Cleanup();
            }
            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.PropertyChanged -= __ucTaskSheetLstViewModel_PropertyChanged;
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }

            if (__ucBookingRelatedExpTranLstVM != null)
                __ucBookingRelatedExpTranLstVM.PropertyChanged -= __ucBookingRelatedExpTranLstVM_PropertyChanged;

            if (__ucDocumentLstViewModel != null)
                __ucDocumentLstViewModel.PropertyChanged -= __ucDocumentLstViewModel_PropertyChanged;

            #region Booking Related Expenses Transaction
            if (__ucBookingRelatedExpTranLstVM != null) {
                __ucBookingRelatedExpTranLstVM.Cleanup();
                __ucBookingRelatedExpTranLstVM = null;
            }
            #endregion
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingCheckInDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IBookingRepository __repository;
        private AdditionalExpensesResult __additionalExpenses;
        private readonly string __additionalExpToken;
        private readonly string __additionalExpEditToken;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private bool __isFirstLoad = true;

        public BookingCheckInDtlViewModel(IBookingRepository pRepository) {
            __additionalExpToken = "ADDITIONALEXPENSEDTL";
            __additionalExpEditToken = "ADDITIONALEXPENSEDTLEDITCHK";
            __repository = pRepository;

        }

        #endregion private properties

        #region Commands

        public override void Run_ConfirmPaymentCommand() {
            string tempBookingStatus = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "C";
            if (!ValidateCommonBookingObject()) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = tempBookingStatus;
                return;
            } else if (!ValidateAirBookingObject()) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = tempBookingStatus;
                return;
            } else if (!ValidateTicketCollectionObject()) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = tempBookingStatus;
                return;
            }
            //取消按金金額
            ActionCheckInServiceDtlResultData.pBookingResult.wDepositAmt = 0;
            UcStrCounterAndAccountVM.wDepositAmt = 0;

            SetPassangerStatus("C");
            Status = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "C";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            //if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult != null)
            //    LockUnlockProperty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus);
            base.Run_ConfirmPaymentCommand();
        }

        private void SetPassangerStatus(string pStatus) {
            if (ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult != null) {
                string _stauts = Status == "UQ" ? "CL" : Status;
                if (ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult.Count() > 0) {
                    ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult.Where(c => c.wPassengerBookingStatus == _stauts).ToList().Select(c => { c.wPassengerBookingStatus = pStatus; return c; }).ToList();
                    GetPassengerDetailsByBookingIdResult.Where(c => c.wPassengerBookingStatus == _stauts).ToList().Select(c => { c.wPassengerBookingStatus = pStatus; return c; }).ToList();
                }
            }
        }

        public override void Run_CancelCommand() {
            SetPassangerStatus("CL");
            Status = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "CL";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UCDebitDateVM.Status = Status;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = DateTime.Now;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = DateTime.Now;
            if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult != null) {
                LockUnlockProperty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus);
            }
            base.Run_CancelCommand();
        }
        public override void Run_UnqualifiedCommand() {

            GetUnqualifiedResult _result = new GetUnqualifiedResult();
            _result.wAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
            ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.BOOKINGCHECKINDTLVIEW };
            CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);
            if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUnqualifiedRid = _param.bRowID;
                Set_CommandEnable(CommandLst.Ext1Command, false);
                Set_CommandEnable(CommandLst.Ext2Command, false);
                Set_CommandEnable(CommandLst.Ext3Command, false);

                SetPassangerStatus("CL");
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "UQ";
                UcStrCounterAndAccountVM.wDepositAmt = 0;
                Status = "UQ";
                UCDebitDateVM.Status = Status;
                if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult != null) {
                    LockUnlockProperty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus);
                }
            }
            base.Run_UnqualifiedCommand();
        }
        public override void Run_RefundCommand() {
            SetPassangerStatus("RF");
            Status = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "RF";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            UCDebitDateVM.Status = Status;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = DateTime.Now;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = DateTime.Now;
            UCDebitDateVM.wCancelDate = ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt;
            UCDebitDateVM.wCancelDebitDate = ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt;
            ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult != null) {
                LockUnlockProperty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus);
            }
            base.Run_RefundCommand();
        }

        public override void Run_TicketCollectionCommand() {
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                return;
            }
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected = "true";
            Status = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "C";
            UcStrCounterAndAccountVM.wDepositAmt = 0;
            IsTicketCollectionEnabled = true;
            IsTicketCollectedEnable = true;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate = DateTime.Now;
            TicketCollectionResultData.wIsCollected = "true";
            ValidateTicketCollectionObject();
            if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult != null) {
                LockUnlockProperty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus);
            }
        }

        #endregion

        private bool __isEnableCancelReason;
        public bool IsEnableCancelReason {
            get { return __isEnableCancelReason; }
            set {
                Set(() => IsEnableCancelReason, ref __isEnableCancelReason, value);
            }
        }

        private bool __isNotCancelled;
        public bool IsNotCancelled {
            get { return __isNotCancelled; }
            set {
                Set(() => IsNotCancelled, ref __isNotCancelled, value);
            }
        }

        private string __status;
        public string Status {
            get { return this.__status; }
            set {
                Set(() => Status, ref __status, value);
                if (Status == "CL" || Status == "RF" || Status == "UQ") {
                    if (!ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt.HasValue) {
                        ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = DateTime.Now;
                        UCDebitDateVM.wCancelDate = DateTime.Now.Date;
                        UCDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                    }
                    UCDebitDateVM.wCancelReason = ActionCheckInServiceDtlResultData.pBookingResult.wCancelReasonCd;
                    UCDebitDateVM.wOtherReason = ActionCheckInServiceDtlResultData.pBookingResult.wOtherReason;
                    CancalDateVM.wDate = ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt;
                    CancalDateVM.wTime = ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt;
                    LockUnlockProperty(Status);
                } else if (Status == "UQ") {
                    IsEnableCancelGroup = false;
                } else if (Status == "C") {
                    IsEnable = false;
                    IsReceiptShow = false;
                }

                var selectedItem = StatusLst.Find(x => x.Key == Status);

                if (selectedItem != null && CheckInServiceResult != null)
                    CheckInServiceResult.wBookingStatus = selectedItem.Title;
            }
        }

        private bool __isDisplayAddionalExpenseMsg;
        public bool IsDisplayAddionalExpenseMsg {
            get { return __isDisplayAddionalExpenseMsg; }
            set {
                Set(() => IsDisplayAddionalExpenseMsg, ref __isDisplayAddionalExpenseMsg, value);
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

        private List<Option> __unQualifiedReasonLst;
        public List<Option> UnQualifiedReasonLst {
            get { return __unQualifiedReasonLst; }
            set {
                Set(() => UnQualifiedReasonLst, ref __unQualifiedReasonLst, value);
            }
        }

        private bool __isTicketCollectionEnabled;
        public bool IsTicketCollectionEnabled {
            get {
                return __isTicketCollectionEnabled;
            }
            set {
                Set(() => IsTicketCollectionEnabled, ref __isTicketCollectionEnabled, value);
            }
        }

        private bool __isEnableCancelGroup;
        public bool IsEnableCancelGroup {
            get {
                return __isEnableCancelGroup;
            }
            set {
                Set(() => IsEnableCancelGroup, ref __isEnableCancelGroup, value);
            }
        }

        private void LoadCancellationInfo() {
            if (Status == "CL" || Status == "RF" || Status == "UQ") {
                UCDebitDateVM.IsEnable = true;
                UCDebitDateVM.IsCancelReasonEnable = true;
                UCDebitDateVM.IsCancelVisible = true;
                //Alfred
                //UCDebitDateVM.IsDebitDateEnable = false;
                UCDebitDateVM.IsDebitDateEnable = false;
                UCDebitDateVM.IsExpenseDateEnable = false;
                IsEnableCancelReason = true;
                IsEnable = false;
                IsReceiptShow = false;
            } else if (Status == "UQ") {
            } else {
                IsEnableCancelGroup = false;
            }
        }


        private UcDateViewModel __CancalDateVM;
        public UcDateViewModel CancalDateVM {
            get {
                //Load when using control
                if (__CancalDateVM == null) {
                    __CancalDateVM = new UcDateViewModel();
                    __CancalDateVM.PropertyChanged += __CancalDateVM_PropertyChanged;
                    __CancalDateVM.IsShowYear = false;
                    __CancalDateVM.IsShowYearMth = false;
                    __CancalDateVM.IsShowDateText = false;
                    __CancalDateVM.IsShowDate = true;
                    __CancalDateVM.IsShowTime = true;
                }
                return __CancalDateVM;
            }
        }

        private void __CancalDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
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

        void __ucTravelPackageVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsUseTravelPackage":
                    if (__ucTravelPackageVM.IsUseTravelPackage) {
                        if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus == null || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus == "P") {
                            PaymentMethod = "TP";
                            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wExpAmt = 0;
                        }
                    }
                    break;
            }

            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGCHECKINDTLVIEW;
            ModuleTitle = "BOOKINGCHECKINDTLVIEW";
            TitleName = Lang.typeBookingCheckInSvcDtl_Core;

            /*------- Status Management Common Code Started ----*/
            if (TicketCollectionResultData != null && TicketCollectionResultData.wIsCollected == null)
                IsCollected = false;
            else
                IsCollected = true;

            TypeOfBooking = BookingType.CHECKINSERVICE;
            if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult != null) {
                BookingStatus = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus;
                LockUnlockProperty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus);
                if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("RF")) {
                    UCDebitDateVM.IsEnableCancelDebitDate = false;
                }
            }

            /*------- Status Management Common Code Ended ----*/
            base.Set_ViewModel();
            Set_CommandEnable(CommandLst.ResetCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
        }

        public async override void Preload() {
            //Convert GetCheckInService_MasterResult to GetCheckInServiceResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetCheckInServiceResult>(ParamIn.bData);

            UcStrCounterAndAccountVM.IsVisibleDebitAccount = Visibility.Visible;
            UcStrCounterAndAccountVM.IsUpdate = false;
            UcStrCounterAndAccountVM.LoadData(false);
            UcStrCounterAndAccountVM.IsDebitAgentEnabled = false;

            UcStrCounterAndAccountVM.IsUpdate = false;

            TaskSheetLstRt.pRelatedType = "eBooking";

            RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ActionCheckInServiceDtlResultData = new BookingService.ActionCheckInServiceRt();
            ActionCheckInServiceDtlResultData.pBookingResult = new BookingService.SetBookingResult();
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult = new BookingService.GetCheckInServiceResult();
            ActionCheckInServiceDtlResultData.pTicketCollectionResult = new SetTicketCollectionResult();

            this.IsCheckInServiceId = false;
            CreatedBy = LoginInfo.wUserId;
            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadDropDownData()));
            ActionCheckInServiceDtlResultData.pBookingResult.wCrtDt = DateTime.Now;
            _taskList.Add(Task.Factory.StartNew(() => LoadTicketCollectionPoint()));
            Task.WaitAll(_taskList.ToArray());

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                if (ParamIn.bPageActionType != null && ParamIn.bPageActionType.Equals("CheckInServiceTravelPackage")) {
                    if (ParamIn != null && ParamIn.bData != null) {
                        ActionBookingTravelPackageRt _actionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (_actionBookingTravelPkgResultData != null && _actionBookingTravelPkgResultData.pBookingTravelPackageResult != null) {
                            UcTravelPackageVM.wTravePkgRid = _actionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            ActionCheckInServiceDtlResultData.pBookingResult.wTravePkgRid = _actionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            LoadBookingDetailsByTravelPackage(_actionBookingTravelPkgResultData);
                        }
                    }
                }
                Status = "P";
                UcStrCounterAndAccountVM.IsEnable = true;
                UCDebitDateVM.IsEnable = true;
                if (string.IsNullOrEmpty(PaymentMethod)) {
                    PaymentMethod = "DA";
                }
                UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                // Set the Currency of the Logged In User's service counter's currency code.
                //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                //if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode == null) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode = "HKD";
                //}
                CheckInServiceResult = new GetCheckInServiceResult();
                IsCurrencyEnable = true;
                IsEnable = true;
                IsReceiptShow = true;
                UCDebitDateVM.IsEnable = true;
                UcDepDateVM.wIsEnabled = true;
                IsTicketCollectedEnable = true;
                IsGridEnable = false;
                IsExpAmtEnable = true;
                IsRemarkEnable = true;
                IsTicketCollectionEnabled = true;
                CheckInServiceResult.wDepartDt = DateTime.Now;
                CheckInServiceResult.wArrivalTimeToG15nG16 = DateTime.Now;
                CheckInServiceResult.wArrivalDt = DateTime.Now;
                TotalAmount = 1000;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                // To get Check-In Service list data.
                //暂时隐藏
                //IsShowCopy = Visibility.Visible;
                GetCheckInServiceRp _rpChekinService = __repository.GetCheckinServiceAirTicket(new GetCheckInServiceRt() { pBookingRid = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang });
                if (_rpChekinService.msg.Equals("OK") && _rpChekinService.wRecordCount > 0) {
                    CheckInServiceResult = _rpChekinService.wLst.FirstOrDefault();
                    ParamIn.bData = CheckInServiceResult;
                    GetDocumentByRefTableRt.pRefRID = CheckInServiceResult.wBookingRid;
                    GetDocumentByRefTableRt.pRefTable = "eBooking";
                    #region Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = CheckInServiceResult.wBookingRid;
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();
                    #endregion
                }

                IsBusy = true;
                try {
                    if (ParamIn.bMsg == null || ParamIn.bMsg.ToLower() != "voucher") {
                        GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = (ParamIn.bData as GetCheckInServiceResult).wBookingRid });
                        if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                            BookingResultData = _rp.wLst.FirstOrDefault();
                            UCDebitDateVM.Status = CheckInServiceResult.wStatusCode;
                            LoadBookingDetailData();
                            PaymentMethod = CheckInServiceResult.wPaymentMethod;
                        }
                    } else {
                        GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = ParamIn.bRowID });
                        if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                            BookingResultData = _rp.wLst.FirstOrDefault();
                            UCDebitDateVM.Status = CheckInServiceResult.wStatusCode;
                            LoadBookingDetailData();
                            PaymentMethod = CheckInServiceResult.wPaymentMethod;
                        }
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
                } finally {
                    IsBusy = false;
                }


                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.RowID = CheckInServiceResult.RowID;
                _taskList = new List<Task>();
                _taskList.Add(Task.Factory.StartNew(() => LoadTicketCollectionData(CheckInServiceResult)));
                LoadAirTicketBookingDetailData(CheckInServiceResult);
                _taskList.Add(Task.Factory.StartNew(() => LoadPersonDetails(CheckInServiceResult.wBookingRid)));
                _taskList.Add(Task.Factory.StartNew(() => LoadAdditioalExpensesDetails(CheckInServiceResult.wBookingRid)));
                SetDatePanel();
                PaymentMethod = CheckInServiceResult.wPaymentMethod;
                ReceiptNo = CheckInServiceResult.wReceiptNo;
                _taskList.Add(Task.Factory.StartNew(() => LoadVoucher(CheckInServiceResult.wBookingRid)));
                Task.WaitAll(_taskList.ToArray());
            } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                //set control is enable
                UcStrCounterAndAccountVM.IsEnable = true;
                UCDebitDateVM.IsEnable = true;
                PaymentMethod = "DA";
                UCDebitDateVM.wExpenseDateTime = DateTime.Now;
                CheckInServiceResult = new GetCheckInServiceResult();
                IsCurrencyEnable = true;
                IsEnable = true;
                IsReceiptShow = true;
                UCDebitDateVM.IsEnable = true;
                UcDepDateVM.wIsEnabled = true;
                IsTicketCollectedEnable = true;
                IsGridEnable = true;
                IsExpAmtEnable = true;
                IsRemarkEnable = true;
                IsTicketCollectionEnabled = true;

                GetCheckInServiceResult tempCheckInServiceResult = new GetCheckInServiceResult();
                GetCheckInServiceRp _rpChekinService = __repository.GetCheckinServiceAirTicket(new GetCheckInServiceRt() { pBookingRid = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang });
                if (_rpChekinService.msg.Equals("OK") && _rpChekinService.wRecordCount > 0) {
                    tempCheckInServiceResult = _rpChekinService.wLst.FirstOrDefault();
                    ParamIn.bData = tempCheckInServiceResult;
                }

                IsBusy = true;
                try {
                    GetBookingResult temBookingResultData = new GetBookingResult();
                    BookingResultData = temBookingResultData;
                    if (ParamIn.bMsg == null || ParamIn.bMsg.ToLower() != "voucher") {
                        GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = (ParamIn.bData as GetCheckInServiceResult).wBookingRid });
                        if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                            temBookingResultData = _rp.wLst.FirstOrDefault();
                            LoadBookingDetailDataCopy(temBookingResultData);
                            CheckInServiceResult.wPaymentMethod = tempCheckInServiceResult.wPaymentMethod;
                            PaymentMethod = CheckInServiceResult.wPaymentMethod;
                        }
                    } else {
                        GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = ParamIn.bRowID });
                        if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                            temBookingResultData = _rp.wLst.FirstOrDefault();
                            LoadBookingDetailDataCopy(temBookingResultData);
                            CheckInServiceResult.wPaymentMethod = tempCheckInServiceResult.wPaymentMethod;
                            PaymentMethod = CheckInServiceResult.wPaymentMethod;
                        }
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
                } finally {
                    IsBusy = false;
                }

                LoadTicketCollectionDataCopy(tempCheckInServiceResult);
                LoadAirTicketBookingDetailDataCopy(tempCheckInServiceResult);
                CheckInServiceResult.wReceiptNo = tempCheckInServiceResult.wReceiptNo;
                ReceiptNo = CheckInServiceResult.wReceiptNo;
                CheckInServiceResult.wBookingStatus = "p";
                Status = "P";
                Quantity = 0;
                ParamIn.bActionType = ActionType.INSERT;
            }
            if (string.IsNullOrEmpty(Status))
                Status = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus;
            Set_ViewModel();

            if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.RowID.ToString()) || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.RowID > 0) {
                this.IsCheckInServiceId = true;
            }

            Set_CommandEnable(CommandLst.ResetCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            KeepOldValues();

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(this.BookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(this.BookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            UcStrCounterAndAccountVM.IsInitState = false;
            __isFirstLoad = false;
            base.Preload();
        }

        private void LoadBookingDetailsByTravelPackage(ActionBookingTravelPackageRt objTravelPackage) {
            if (objTravelPackage != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                UcStrCounterAndAccountVM.SetServiceCounterAndAccount(objTravelPackage.pBookingResult.wDebitCounterRid,
                    objTravelPackage.pBookingResult.wReqCounterRid, objTravelPackage.pBookingResult.wReqAgentCodeIn,
                    objTravelPackage.pBookingResult.wDebitAgentCodeIn, objTravelPackage.pBookingResult.wAsstBooker,
                    objTravelPackage.pBookingResult.wAssBookerTel, objTravelPackage.pBookingResult.wReqCustomerRid,
                    objTravelPackage.pBookingResult.wReqDepartment, objTravelPackage.pBookingResult.wReqUserRid,
                    objTravelPackage.pBookingResult.wDebitCustomerRid, objTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                    objTravelPackage.pBookingResult.wAsstBookerEmail, objTravelPackage.pBookingResult.wDeptFollwedCd, objTravelPackage.pBookingResult.wStaffFollwedRid, objTravelPackage.pBookingResult.wStaffTelephone, objTravelPackage.pBookingResult.wOwnerAuthTelephone);

                UCDebitDateVM.wDebitDate = objTravelPackage.pBookingResult.wDebitDt;
                UCDebitDateVM.wExpenseDateTime = objTravelPackage.pBookingResult.wExpDt;
                UCDebitDateVM.wCancelDate = objTravelPackage.pBookingResult.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = objTravelPackage.pBookingResult.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = objTravelPackage.pBookingResult.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = objTravelPackage.pBookingResult.wOtherReason == null ? string.Empty : objTravelPackage.pBookingResult.wOtherReason;
            }
        }

        private void LockUnlockProperty(string statusNm) {
            // Grid Visibility Common Code  
            UpdateGridVisibilityHandler(statusNm);
            ucAdditionalExpensesLstVM.IsVisibleAddAdditionalExpBtn = AdditionalExpGridStatusHandler.AddVisibility;
            ucAdditionalExpensesLstVM.IsVisibleDeleteAdditionalExpBtn = AdditionalExpGridStatusHandler.DeleteVisibility;
            ucAdditionalExpensesLstVM.IsVisibleEditAdditionalExpBtn = AdditionalExpGridStatusHandler.EditVisibility;

            #region Booking Related Expenses Transaction
            UcBookingRelatedExpTranVM.IsVisible = true;
            #endregion

            if (statusNm == null) {
                IsNotCancelled = true;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "P";
                IsReceiptShow = true;
                statusNm = "P";
                return;
            }

            switch (statusNm) {
                case "P":
                    IsNotCancelled = true;
                    IsEnable = true;
                    IsReceiptShow = true;
                    IsCurrencyEnable = false;
                    IsRemarkEnable = true;
                    IsGridEnable = !ParamIn.bActionType.Equals(ActionType.INSERT);
                    IsExpAmtEnable = false;
                    IsTicketCollectedEnable = true;
                    IsTicketCollectionEnabled = true;
                    IsEnableCancelGroup = false;

                    //Service Counter Fields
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
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = true;
                    UcTravelPackageVM.IsEnable = true;

                    // Booking Date fields
                    UCDebitDateVM.IsEnable = true;
                    UcDepDateVM.wIsEnabled = true;
                    UCDebitDateVM.IsExpenseDateEnable = true;
                    UCDebitDateVM.IsDebitDateEnable = true;
                    IsAdditionalEnable = true;
                    break;
                case "C":

                    IsNotCancelled = true;
                    // This is required if we continuously change the state of booking in single trasaction. 
                    // We need to show the Ticket Collection button if Booking Status is complete.
                    if (TicketCollectionResultData == null) {
                        TicketCollectionResultData = new GetTicketCollectionResult() {
                            wIsCollected = "false",
                            wTicCollPoint = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint,
                            wCollDate = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate,
                            wCollStaff = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollStaff,
                            wCollRemark = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark
                        };
                    }

                    IsCollected = false;
                    IsEnable = false;
                    IsReceiptShow = false;
                    UCDebitDateVM.IsEnable = false;
                    IsCurrencyEnable = false;
                    IsGridEnable = true;
                    IsExpAmtEnable = false;
                    IsRemarkEnable = true;
                    UCTicketCollectionVM.IsEnable = true;

                    IsTicketCollectedEnable = true;
                    IsTicketCollectionEnabled = true;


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
                    UcTravelPackageVM.IsEnable = true;
                    UcStrCounterAndAccountVM.IsOwnerEnable = true;
                    UcStrCounterAndAccountVM.IsEnableDepositAmt = false;

                    // Booking Date fields
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsCancelDebitVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                    IsAdditionalEnable = true;
                    break;
                case "RF":
                    IsNotCancelled = false;
                    IsEnable = false;
                    IsReceiptShow = false;
                    IsTicketCollectedEnable = true;

                    IsCurrencyEnable = false;
                    IsExpAmtEnable = false;
                    IsRemarkEnable = false;
                    UcDepDateVM.wIsEnabled = false;
                    UCDebitDateVM.IsEnable = true;
                    IsGridEnable = false;
                    UCDebitDateVM.IsCancelDebitVisible = true;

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
                    UcDepDateVM.wIsEnabled = false;
                    UcTravelPackageVM.IsEnable = false;

                    // Booking Date fields
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    //Alfred
                    //UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsCancelReasonEnable = true;

                    //Debit Date Control
                    UCDebitDateVM.IsCancelVisible = true;
                    if (statusNm.ToLower().Equals("rf")) {
                        UCDebitDateVM.IsCancelDebitVisible = true;
                    }

                    IsCurrencyEnable = false;
                    IsRemarkEnable = false;
                    IsExpAmtEnable = false;
                    IsAdditionalEnable = true;
                    break;
                case "CL":
                    IsNotCancelled = false;
                    IsEnable = false;
                    IsReceiptShow = false;
                    IsTicketCollectedEnable = true;
                    UCDebitDateVM.IsEnable = true;
                    UCDebitDateVM.IsCancelReasonEnable = true;
                    IsCurrencyEnable = false;
                    IsExpAmtEnable = false;
                    IsRemarkEnable = false;
                    UcDepDateVM.wIsEnabled = false;
                    IsGridEnable = false;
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
                    UcDepDateVM.wIsEnabled = false;
                    UcTravelPackageVM.IsEnable = false;

                    // Booking Date fields
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    //Alfred
                    //UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsDebitDateEnable = false;

                    //Debit Date Control
                    UCDebitDateVM.IsCancelVisible = true;
                    if (statusNm.ToLower().Equals("rf")) {
                        UCDebitDateVM.IsCancelDebitVisible = true;
                    }
                    IsAdditionalEnable = true;
                    break;
                case "UQ":
                    IsNotCancelled = false;
                    IsEnable = false;
                    IsReceiptShow = false;
                    IsEnableCancelGroup = false;
                    UcDepDateVM.wIsEnabled = false;
                    UCDebitDateVM.IsEnable = false;
                    IsCurrencyEnable = false;
                    IsExpAmtEnable = false;
                    IsGridEnable = false;
                    IsRemarkEnable = false;
                    IsTicketCollectedEnable = true;
                    IsVisibleDateCtr = "Visible";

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
                    UcDepDateVM.wIsEnabled = false;
                    UcTravelPackageVM.IsEnable = false;


                    // Booking Date fields
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    //Alfred
                    //UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsCancelDebitVisible = false;
                    UCDebitDateVM.IsCancelVisible = false;
                    IsAdditionalEnable = true;
                    break;
                case "DL":
                    IsucCounterEnable = false;
                    IsBookingEnable = false;
                    IsTicketCollectionEnabled = false;
                    IsClientEnable = false;
                    IsVoucherEnable = false;
                    IsAdditionalEnable = false;
                    IsRelatedDocumentEnable = false;
                    IsShowCopy = Visibility.Hidden;
                    break;

                default:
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

                    // Booking Date fields
                    UCDebitDateVM.IsExpenseDateEnable = false;
                    //Alfred
                    //UCDebitDateVM.IsDebitDateEnable = false;
                    UCDebitDateVM.IsDebitDateEnable = false;

                    IsCurrencyEnable = false;
                    IsRemarkEnable = false;
                    IsExpAmtEnable = false;
                    IsAdditionalEnable = true;
                    break;
            }
        }

        private bool _isCheckInServiceId;
        private bool IsCheckInServiceId {
            get { return _isCheckInServiceId; }
            set {
                Set(() => IsCheckInServiceId, ref _isCheckInServiceId, value);
            }
        }

        private bool _isCheckInServiceCompleted;
        public bool IsCheckInServiceCompleted {
            get { return _isCheckInServiceCompleted; }
            set {
                Set(() => IsCheckInServiceCompleted, ref _isCheckInServiceCompleted, value);
            }
        }

        private void SetDatePanel() {
            if (!string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus)) {
                if ((ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("CL") || (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("UQ") && (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("RF"))))) {
                    IsGridEnable = false;
                } else {
                    IsGridEnable = true;
                }
            }
        }

        private bool __isGridEnable;
        public bool IsGridEnable {
            get { return __isGridEnable; }
            set {
                Set(() => IsGridEnable, ref __isGridEnable, value);
            }
        }

        private bool __isRemarkEnable;
        public bool IsRemarkEnable {
            get { return __isRemarkEnable; }
            set {
                Set(() => IsRemarkEnable, ref __isRemarkEnable, value);
            }
        }

        #region Passenger Info
        private ICommand __addPassengerInfocmd;
        public ICommand AddPassengerInfoCmd {
            get {
                if (__addPassengerInfocmd == null) {
                    __addPassengerInfocmd = new RelayCommand(() => AddPassengerInfo());
                }
                return __addPassengerInfocmd;
            }
        }

        private ICommand __editPassengerInfocmd;
        public ICommand EditPassengerInfoCmd {
            get {
                if (__editPassengerInfocmd == null) {
                    __editPassengerInfocmd = new RelayCommand<object>((param) => EditPassengerInfo(param));
                }
                return __editPassengerInfocmd;
            }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get {
                if (__deletePassengerInfocmd == null) {
                    __deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerInfo(param));
                }
                return __deletePassengerInfocmd;
            }
        }

        private void UpdateBookingByPassengerActions() {
            if (GetPassengerDetailsByBookingIdResult != null && GetPassengerDetailsByBookingIdResult.Count > 0) {
                if (GetPassengerDetailsByBookingIdResult.Where(y => y.wStatus == "A") != null && GetPassengerDetailsByBookingIdResult.ToList().FindAll(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A") != null && GetPassengerDetailsByBookingIdResult.Where(y => y.wStatus == "A").Count() == GetPassengerDetailsByBookingIdResult.Where(x => x.wPassengerBookingStatus == "RF" && x.wStatus == "A").Count()) {
                    Run_RefundCommand();
                }
            }
        }

        #endregion

        #region Additional Expense User Control code
        private ucAdditionalExpensesLstViewModel __ucAdditionalExpensesLstVM;
        public ucAdditionalExpensesLstViewModel ucAdditionalExpensesLstVM {
            get {
                if (__ucAdditionalExpensesLstVM == null) {
                    __ucAdditionalExpensesLstVM = new ucAdditionalExpensesLstViewModel();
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

        private void __ucAdditionalExpensesLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesLstViewModel" + "_" + e.PropertyName);
        }

        private AdditionalExpensesDetails __additionalExpense;
        public AdditionalExpensesDetails AdditionalExpense {
            get { return this.__additionalExpense; }
            set {
                Set(() => AdditionalExpense, ref __additionalExpense, value);
            }
        }

        private bool __isAdditionalExpCancel = false;
        public bool IsAdditionalExpCancel {
            get { return this.__isAdditionalExpCancel; }
            set {
                Set(() => IsAdditionalExpCancel, ref __isAdditionalExpCancel, value);
            }
        }

        private void AdditionalDetailsCmd() {
            if (BookingResultData.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveBookingFirst);
                return;
            } else {
                ModelBase _param = new ModelBase() { bData = Utils.SetAdditionalExpensesServiceCounter(UcStrCounterAndAccountVM, UCDebitDateVM, UcTravelPackageVM.wEventCodeRid), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AdditionalExpenseDetails";
                _param.bRowID = BookingResultData.RowID;
                _param.bMsg = "Check In Services";
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT, true, false);
                LoadAdditionalExpenseDetails(CheckInServiceResult.wBookingRid);
            }
        }

        private void EditAdditonalExpenseDetails(object pRecord) {
            AdditionalExpensesDetails result = pRecord as AdditionalExpensesDetails;

            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseResult(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bPageActionType = "AdditionalExpenseDetails";
            _param.bRowID = result.wBookingRefRid;
            _param.bMsg = "Check In Services";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.UPDATE, true, false);
            LoadAdditionalExpenseDetails(CheckInServiceResult.wBookingRid);
        }

        private void DeleteAdditonalExpenseDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "ADDITIONALEXPENSESLST");
            }
        }

        private void OnDeleteAdditionalExpenseData(AdditionalExpensesDetails pRecord) {
            AdditionalExpensesDetails result = pRecord;
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt();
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

            ActionBookingAdditionalExpensesRp _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingId, ActionType.DELETE);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
            }
            LoadAdditionalExpenseDetails(result.wBookingRefRid);
            SetAdditionalFee();
        }

        private void SetAdditionalFee() {
            if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult != null) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wAdditionalFee = 0;
                if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
                    var _additionalExpensesLst = ucAdditionalExpensesLstVM.AdditionalExpensesList.Where(a => a.wBookingStatus.ToUpper().Equals("C") || a.wBookingStatus.ToUpper().Equals("P"));
                    if (_additionalExpensesLst != null) {
                        ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wAdditionalFee = _additionalExpensesLst.Sum(a => a.wTotalAmt);
                    }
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
                        if (result.wBookingStatus == "CL" || result.wBookingStatus == "R" || result.wBookingStatus == "RF") {
                            objAdditionalExpensesResult.wSetBookingResult.wCancelDt = result.wCancelDt;
                            objAdditionalExpensesResult.wSetBookingResult.wCancelReasonCd = result.wCancelReason;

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
                    wDebitDt = pAdditionalExpensesServiceCounter.wDebitDate != null ? Convert.ToDateTime(pAdditionalExpensesServiceCounter.wDebitDate) : DateTime.Now,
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

        private AdditionalExpenseServiceCounter GetAdditionalExpenseServiceCounterDetails(long wBookingRefRid) {
            AdditionalExpenseServiceCounter additionalExpenseServiceCounter = new AdditionalExpenseServiceCounter();

            GetBookingResult AdditionalExpBookingResultData = new GetBookingResult();
            GetBookingRp _rp = GetBookingDetails(wBookingRefRid);
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                AdditionalExpBookingResultData = _rp.wLst.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            if (ActionCheckInServiceDtlResultData != null) {
                if (!string.IsNullOrEmpty(BookingResultData.wReqAgentCodeIn)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode1 = objDetails.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName1 = objDetails.wLst[0].ChName;
                    }
                }

                if (!string.IsNullOrEmpty(BookingResultData.wDebitAgentCodeIn)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        additionalExpenseServiceCounter.wAgentCode2 = objDetails.wLst[0].wAgentCode;
                        additionalExpenseServiceCounter.wAgentCName2 = objDetails.wLst[0].ChName;
                        additionalExpenseServiceCounter.wDebitAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wReqCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wClientRequestedName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount)) {
                    var objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new BookingService.GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AdditionalExpBookingResultData.wDebitCustomerRid.ToString(), pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        //UcStrCounterAndAccountVM2.cmbDebitClientText = objDetails.wLst[0].wCName;
                        additionalExpenseServiceCounter.wDebitClientAccountName = objDetails.wLst[0].wCName;
                    }
                }

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) {
                    var objDetails = __repository.GetMUsr_ById(new BookingService.GetMUsr_ByIdRt() { pRowId = AdditionalExpBookingResultData.wReqUserRid, bLangCd = LoginInfo.wUsrSysLang });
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
                additionalExpenseServiceCounter.wDebitDate = DateTime.Now;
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

        private async void LoadAdditionalExpenseDetails(long wBookingRid) {
            IsBusy = true;
            try {
                if (wBookingRid > 0) {
                    AdditionalExpensesDetails tmpAdditionalExpenseInfo;

                    GetAdditionalExpensesByBookingIdRp _additionalExpenseList = await __repository.GetAdditionalExpensesByBookingIdAsync(new GetAdditionalExpensesByBookingIdRt() { pwBookingId = wBookingRid, pLangcd = LoginInfo.wUsrSysLang });

                    if (_additionalExpenseList.msg.Equals("OK") && _additionalExpenseList.wRecordCount > 0) {
                        List<AdditionalExpensesDetails> tmpAdditionalExpenseLst = new List<AdditionalExpensesDetails>();
                        if (ucAdditionalExpensesLstVM.AdditionalExpensesList == null) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = new List<AdditionalExpensesDetails>();
                        }
                        foreach (GetAdditionalExpensesByBookingIdResult result in _additionalExpenseList.wLst) {
                            tmpAdditionalExpenseInfo = new AdditionalExpensesDetails();

                            tmpAdditionalExpenseInfo.RowID = result.RowID;

                            tmpAdditionalExpenseInfo.wDebitDate = DateTime.Now;

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                            tmpAdditionalExpenseInfo.wDebitAccount = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wDebitClient = result.wDebitClient;

                            tmpAdditionalExpenseInfo.PaymentMethodName = result.PaymentMethodName;
                            tmpAdditionalExpenseInfo.wExpenseTypeName = result.wExpenseTypeName;
                            tmpAdditionalExpenseInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                            tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;

                            tmpAdditionalExpenseInfo.wTotalAmt = result.wTotalAmt;
                            tmpAdditionalExpenseInfo.wOrderNo = result.wOrderNo;
                            tmpAdditionalExpenseInfo.wBookingId = result.wBookingRid;
                            tmpAdditionalExpenseInfo.wIsUseBlackCard = result.wIsUseBlackCard;
                            tmpAdditionalExpenseInfo.wCost = result.wCost;
                            tmpAdditionalExpenseInfo.wCrtBy = result.wCrtBy;
                            tmpAdditionalExpenseInfo.wCrtDt = result.wCrtDt;
                            tmpAdditionalExpenseInfo.wCurrcode = result.wCurrcode;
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
                            tmpAdditionalExpenseInfo.wSpaRid = Convert.ToInt64(result.wSpaRid == null ? -1 : result.wSpaRid);
                            tmpAdditionalExpenseInfo.wRestaurantRid = Convert.ToInt64(result.wRestaurantRid == null ? -1 : result.wRestaurantRid);
                            tmpAdditionalExpenseInfo.wTravelAgencyRid = Convert.ToInt64(result.wTravelAgencyRid == null ? -1 : result.wTravelAgencyRid);
                            tmpAdditionalExpenseInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                            if (result.wBookingStatus == "CL" || result.wBookingStatus == "RF") {
                                tmpAdditionalExpenseInfo.wCancelReason = result.wCancelReasonCd;
                                tmpAdditionalExpenseInfo.wCancelDt = result.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDt);
                                tmpAdditionalExpenseInfo.wCancelDebitDt = result.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDebitDt);

                            }

                            tmpAdditionalExpenseInfo.wRefNo = result.wRefNo;
                            tmpAdditionalExpenseInfo.wBookingRefRid = result.wBookingRefRid;
                            if (result.wBookingRefRid > 0) {
                                tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                            }

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;

                            GeteVoucherRp _eVoucherLst = await __repository.GeteVoucherAsync(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid });
                            tmpAdditionalExpenseInfo.pVoucherList = Utils.GetVoucherLst(_eVoucherLst);
                            tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                        }
                        if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                        }
                    }
                    SetAdditionalFee();
                    ShowAddionalExpInProgressMsg();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
            } finally {
                IsBusy = false;
            }
        }

        #endregion

        private GetBookingRp GetBookingDetails(long wBookingRid) {
            return __repository.GetBooking(new GetBookingRt() { pBookingId = wBookingRid });
        }

        private void AddAdditionalExpLstData(object pRtn) {
            List<AdditionalExpensesDetails> tmpGridList = new List<AdditionalExpensesDetails>();
            if (ucAdditionalExpensesLstVM.AdditionalExpensesList != null) {
                tmpGridList = ucAdditionalExpensesLstVM.AdditionalExpensesList;
            }
            ucAdditionalExpensesLstVM.AdditionalExpensesList = null;

            if (AdditionalExpense != null && tmpGridList != null) {
                tmpGridList.Remove(AdditionalExpense);
            }

            AdditionalExpensesModel output = pRtn as AdditionalExpensesModel;
            // output.pAdditionalExpensesDetails.wDebitAccount = output.pAdditionalExpensesServiceCounter.wDebitAccount;
            output.pAdditionalExpensesDetails.pVoucherList = output.pVoucherDetails;
            tmpGridList.Add(output.pAdditionalExpensesDetails);
            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpGridList;
            SetAdditionalFee();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        #region RemoveVoucherCommand

        private ICommand __addVoucherCmd;
        public ICommand AddVoucherCmd {
            get {
                if (__addVoucherCmd == null) {
                    __addVoucherCmd = new RelayCommand(() => AddVoucher());
                }
                return __addVoucherCmd;
            }
        }

        private ICommand __removeVoucher;
        public ICommand removeVoucher {
            get {
                if (__removeVoucher == null)
                    __removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param));
                return __removeVoucher;
            }
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (!ValidateBooking()) {
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            try {
                SetBookingDetailObject();
                SetBookingAirDatailObject();

                bool isNoError = await SaveBookingResults();
                if (isNoError) {
                    Set_ViewModel();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region Data Binding
        private UcDebitDateViewModel _UCDebitDateVM;
        public UcDebitDateViewModel UCDebitDateVM {
            get {
                //Load when using control
                if (_UCDebitDateVM == null) {
                    _UCDebitDateVM = new UcDebitDateViewModel();
                    _UCDebitDateVM.PropertyChanged += _UCDebitDateVM_PropertyChanged;
                }
                return _UCDebitDateVM;
            }
        }

        private void _UCDebitDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDebitDateViewModel" + "_" + e.PropertyName);
        }

        private UcTicketCollectionViewModel _UCTicketCollectionVM;
        public UcTicketCollectionViewModel UCTicketCollectionVM {
            get {
                //Load when using control
                if (_UCTicketCollectionVM == null) {
                    _UCTicketCollectionVM = new UcTicketCollectionViewModel();
                    _UCTicketCollectionVM.PropertyChanged += _UCTicketCollectionVM_PropertyChanged;
                }
                return _UCTicketCollectionVM;
            }
        }

        private void _UCTicketCollectionVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTicketCollectionViewModel" + "_" + e.PropertyName);
        }

        private UcStrCounterAndAccountViewModel __UcStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__UcStrCounterAndAccountVM == null) {
                    __UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;
                    __UcStrCounterAndAccountVM.PropertyChanged += __UcStrCounterAndAccountVM_PropertyChanged;
                }
                return __UcStrCounterAndAccountVM;
            }
            set {
                if (__UcStrCounterAndAccountVM != null)
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                Set(() => UcStrCounterAndAccountVM, ref __UcStrCounterAndAccountVM, value);

                if (__UcStrCounterAndAccountVM != null)
                    __UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged;

                RaisePropertyChanged("UcStrCounterAndAccountVM");
            }
        }

        private void __UcStrCounterAndAccountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcStrCounterAndAccountViewModel" + "_" + e.PropertyName);
        }

        private UcDateViewModel __ucDepDateVM;
        public UcDateViewModel UcDepDateVM {
            get {
                //Load when using control
                if (__ucDepDateVM == null) {
                    __ucDepDateVM = new UcDateViewModel();
                    __ucDepDateVM.PropertyChanged += __ucDepDateVM_PropertyChanged;
                    __ucDepDateVM.IsShowYear = false;
                    __ucDepDateVM.IsShowYearMth = false;
                    __ucDepDateVM.IsShowDateText = false;
                    __ucDepDateVM.IsShowDate = true;
                    __ucDepDateVM.IsShowTime = true;
                    __ucDepDateVM.CanShowDefaultTime = true;

                }
                return __ucDepDateVM;
            }
        }

        private void __ucDepDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        void UcArrivalG15G16DtVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (UcArrivalG15G16DtVM.wTime == null && UcArrivalG15G16DtVM.wDate != null) {
                UcArrivalG15G16DtVM.wTime = UcArrivalG15G16DtVM.wDate.Value.AddHours(8);
            }
        }

        //UC TaskSheetLst
        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                if (__ucTaskSheetLstViewModel == null) {
                    __ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel(new Share.Service.ShareRepository());
                    __ucTaskSheetLstViewModel.PropertyChanged += __ucTaskSheetLstViewModel_PropertyChanged;
                }

                return __ucTaskSheetLstViewModel;
            }
        }

        private void __ucTaskSheetLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTaskSheetLstViewModel" + "_" + e.PropertyName);
        }

        private Visibility __IsVisAddMode = Visibility.Collapsed;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __IsVisAddMode, value);
            }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return this.__paymentMethodLst; }
            set {
                Set(() => PaymentMethodLst, ref __paymentMethodLst, value);
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        // Property for get set CheckIn Service Result Data.
        private BookingService.ActionCheckInServiceRt _actionCheckInServiceDtlResult;
        public BookingService.ActionCheckInServiceRt ActionCheckInServiceDtlResultData {
            get { return _actionCheckInServiceDtlResult; }
            set {
                Set(() => ActionCheckInServiceDtlResultData, ref _actionCheckInServiceDtlResult, value);
            }
        }

        private PassengerInfoModel _passengerInfoModelData;
        public PassengerInfoModel PassengerInfoModelData {
            get { return _passengerInfoModelData; }
            set {
                Set(() => PassengerInfoModelData, ref _passengerInfoModelData, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }

        private bool __isTicketCollectedEnable;
        public bool IsTicketCollectedEnable {
            get { return __isTicketCollectedEnable; }
            set {
                Set(() => IsTicketCollectedEnable, ref __isTicketCollectedEnable, value);
            }
        }

        private bool __isCurrencyEnable;
        public bool IsCurrencyEnable {
            get { return __isCurrencyEnable; }
            set {
                Set(() => IsCurrencyEnable, ref __isCurrencyEnable, value);
            }
        }

        private bool __isExpAmtEnable;
        public bool IsExpAmtEnable {
            get { return __isExpAmtEnable; }
            set {
                Set(() => IsExpAmtEnable, ref __isExpAmtEnable, value);
            }
        }


        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                switch (PaymentMethod) {
                    case "GC":

                        var objDetails = __repository.CRM_GetAgentAuthList_ByAgentCode(new BookingService.CRM_GetAgentAuthList_ByAgentCodeRt { pAgentCode = "ZZ2936", bLangCd = LoginInfo.wUsrSysLang });
                        if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                            UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = "ZZ2936";
                            UcStrCounterAndAccountVM.wDebitAccount = objDetails.wLst[0].wAgentCodeIn;
                            UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName = objDetails.wLst[0].ChName;
                            UcStrCounterAndAccountVM.wDebitAccountName = objDetails.wLst[0].wCName;
                            ActionCheckInServiceDtlResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
                            ActionCheckInServiceDtlResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
                        }
                        break;
                }
                CalculateExpAmt();
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wPaymentMethod = PaymentMethod;
            }
        }

        private decimal? __totalAmount;
        public decimal? TotalAmount {
            get { return __totalAmount; }
            set {
                Set(() => TotalAmount, ref __totalAmount, value);
                CalculateExpAmt();
            }
        }

        private decimal __unitPrice;
        public decimal UnitPrice {
            get { return __unitPrice; }
            set {
                Set(() => UnitPrice, ref __unitPrice, value);
                //TotalAmount = value;
            }
        }

        private int __quantity;
        public int Quantity {
            get { return __quantity; }
            set {
                Set(() => Quantity, ref __quantity, value);
            }
        }

        private string __relatedOrderNo = string.Empty;
        public string RelatedOrderNo {
            get { return __relatedOrderNo; }
            set {
                if (__relatedOrderNo != value && !__isFirstLoad) {
                    LoadAirTicketDetails(RelatedOrderNo);
                }
                Set(() => RelatedOrderNo, ref __relatedOrderNo, value);
            }
        }
        private string __departAirport;
        public string DepartAirport {
            get { return __departAirport; }
            set {
                Set(() => DepartAirport, ref __departAirport, value);
            }
        }

        private string __destination;
        public string Destination {
            get { return __destination; }
            set {
                Set(() => Destination, ref __destination, value);
            }
        }

        private string __flightNo;
        public string FlightNo {
            get { return __flightNo; }
            set {
                Set(() => FlightNo, ref __flightNo, value);
            }
        }

        private string __passangerPhoneNo;
        public string PassangerPhoneNo {
            get { return __passangerPhoneNo; }
            set {
                //string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                //if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                //    Set(() => PassangerPhoneNo, ref __passangerPhoneNo, value);
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    Utils.SetTelCountryCode(ref value);
                }
                Set(() => PassangerPhoneNo, ref __passangerPhoneNo, value);
            }
        }

        private GetAirticketDetailsByOrderNoResult __getAirticketDetailsResult;
        public GetAirticketDetailsByOrderNoResult GetAirticketDetailsResult {
            get { return __getAirticketDetailsResult; }
            set {
                Set(() => GetAirticketDetailsResult, ref __getAirticketDetailsResult, value);
            }
        }

        private UcDateViewModel __ucDepartDateVM;
        public UcDateViewModel UcDepartDt {
            get {
                //Load when using control
                if (__ucDepartDateVM == null) {
                    __ucDepartDateVM = new UcDateViewModel();
                    __ucDepartDateVM.PropertyChanged += __ucDepartDateVM_PropertyChanged;
                    __ucDepartDateVM.wDate = null;
                    __ucDepartDateVM.IsShowYear = false;
                    __ucDepartDateVM.IsShowYearMth = false;
                    __ucDepartDateVM.IsShowDateText = false;
                    __ucDepartDateVM.IsShowDate = true;
                    __ucDepartDateVM.IsShowTime = true;
                }
                return __ucDepartDateVM;
            }
        }

        private void __ucDepartDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private UcDateViewModel __ucArrivalG15G16DtVM;
        public UcDateViewModel UcArrivalG15G16DtVM {
            get {
                //Load when using control
                if (__ucArrivalG15G16DtVM == null) {
                    __ucArrivalG15G16DtVM = new UcDateViewModel();
                    __ucArrivalG15G16DtVM.PropertyChanged += __ucArrivalG15G16DtVM_PropertyChanged;
                    __ucArrivalG15G16DtVM.IsShowYear = false;
                    __ucArrivalG15G16DtVM.IsShowYearMth = false;
                    __ucArrivalG15G16DtVM.IsShowDateText = false;
                    __ucArrivalG15G16DtVM.IsShowDate = true;
                    __ucArrivalG15G16DtVM.IsShowTime = true;
                    __ucArrivalG15G16DtVM.PropertyChanged += UcArrivalG15G16DtVM_PropertyChanged;
                }
                return __ucArrivalG15G16DtVM;
            }
        }

        private void __ucArrivalG15G16DtVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private UcDateViewModel __ucArrivalDateVM;
        public UcDateViewModel UcArrivalDt {
            get {
                //Load when using control
                if (__ucArrivalDateVM == null) {
                    __ucArrivalDateVM = new UcDateViewModel();
                    __ucArrivalDateVM.PropertyChanged += __ucArrivalDateVM_PropertyChanged;
                    __ucArrivalDateVM.wDate = null;
                    __ucArrivalDateVM.IsShowYear = false;
                    __ucArrivalDateVM.IsShowYearMth = false;
                    __ucArrivalDateVM.IsShowDateText = false;
                    __ucArrivalDateVM.IsShowDate = true;
                    __ucArrivalDateVM.IsShowTime = true;
                }
                return __ucArrivalDateVM;
            }
        }

        private void __ucArrivalDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcTravelPackageViewModel" + "_" + e.PropertyName);
        }

        private bool __isReceiptShow;
        public bool IsReceiptShow {
            get { return this.__isReceiptShow; }
            set {
                Set(() => IsReceiptShow, ref __isReceiptShow, value);
            }
        }

        private string __receiptNo = string.Empty;
        public string ReceiptNo {
            get { return this.__receiptNo; }
            set {
                Set(() => ReceiptNo, ref __receiptNo, value);
            }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        string CurrentLineGrp {
            get { return string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp; }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set {
                Set(() => BookingResultData, ref __BookingResultData, value);
            }
        }

        private GetCheckInServiceResult __checkInServiceResult;
        public GetCheckInServiceResult CheckInServiceResult {
            get { return __checkInServiceResult; }
            set {
                Set(() => CheckInServiceResult, ref __checkInServiceResult, value);
            }
        }

        private string __ticketNo;
        public string TicketNo {
            get { return __ticketNo; }
            set {
                Set(() => TicketNo, ref __ticketNo, value);
            }
        }

        private ObservableCollection<Option> __supplierLst;
        public ObservableCollection<Option> SupplierLst {
            get { return this.__supplierLst; }
            set {
                Set(() => SupplierLst, ref __supplierLst, value);
            }
        }

        private ObservableCollection<Option> __airportLst;
        public ObservableCollection<Option> AirportLst {
            get { return __airportLst; }
            set { Set(() => AirportLst, ref __airportLst, value); }
        }

        private Option __selectedDestination;
        public Option SelectedDestination {
            get { return this.__selectedDestination; }
            set {
                Set(() => SelectedDestination, ref __selectedDestination, value);
                Destination = value != null ? value.Key : string.Empty;
            }
        }

        private Option __selectedDepartAirport;
        public Option SelectedDepartAirport {
            get { return this.__selectedDepartAirport; }
            set {
                Set(() => SelectedDepartAirport, ref __selectedDepartAirport, value);
                DepartAirport = value != null ? value.Key : string.Empty;
            }
        }
        private Option __selectedSupplier;
        public Option SelectedSupplier {
            get {
                return __selectedSupplier;
            }
            set {
                Set(() => SelectedSupplier, ref __selectedSupplier, value);
                if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult != null) {
                    if (value != null) { ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wSupplier = long.Parse(value.Key); }
                }
            }
        }

        private Option __selectedCollPoint;
        public Option SelectedCollPoint {
            get {
                return __selectedCollPoint;
            }
            set {
                Set(() => SelectedCollPoint, ref __selectedCollPoint, value);
                if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pTicketCollectionResult != null) {
                    ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint = value != null ? value.Key : string.Empty;
                }
            }
        }

        #region Booking Related Expenses Transaction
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

        private void __ucBookingRelatedExpTranLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcBookingRelatedExpTranLstViewModel" + "_" + e.PropertyName);
        }
        #endregion
        #endregion

        #region Function
        private void LoadVoucher(long pBookingRid) {
            IsBusy = true;
            try {
                GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid });
                if (_eVoucherLst.wRecordCount > 0) {
                    LoadVocherLst(_eVoucherLst.wLst.ToList());
                    __setVoucherResultOldList = new ObservableCollection<SeteVoucherResult>(VoucherLstData);
                } else {
                    VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                    __setVoucherResultOldList = new ObservableCollection<SeteVoucherResult>();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
            } finally {
                IsBusy = false;
            }
        }

        private void CalculateExpAmt() {
            switch (PaymentMethod) {
                case "DA": //Debit in account
                case "GC": //Gifts from company
                case "ST-CASH": //Sun Travel-Cash
                case "ST-AP": //Sun Travel-Alipay
                case "ST-BT": //Sun Travel-Bank Transfer
                case "ST-CC": //Sun Travel-Credit Card
                    ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wExpAmt = TotalAmount != null ? (decimal)TotalAmount : 0;
                    break;
                default:
                    ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wExpAmt = 0;
                    break;
            }
        }

        private void LoadSupplier() {
            IsBusy = true;
            try {
                ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
                GetTravelAgencyListRp _u = __repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
                travelAgencyList.Add(new Option { Title = string.Empty, Key = "0" });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetTravelAgencyList_BookingResult result in _u.wLst.Where(obj => obj.wIsCheckIn == 'Y'))
                        travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
                SupplierLst = travelAgencyList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
            } finally {
                IsBusy = false;
            }
        }

        private void GetAirportList() {
            GetAirportListForBookingRp _u = __repository.GetAirportList(new GetAirportListForBookingRt());
            ObservableCollection<Option> _airportLst = new ObservableCollection<Option>();
            _airportLst.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetAirportListForBookingResult result in _u.wLst.Where(obj => obj.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && obj.wStatus != 'T'))
                    _airportLst.Add(new Option { Title = result.wCode.Trim() + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? result.wCName : result.wEName) + ", " + result.wCity.Trim(), Key = result.RowID.ToString() });
            }
            AirportLst = _airportLst;
        }

        private void LoadDropDownData() {

            PaymentMethodLst = Helper.Utils.GetLookupList("PAYMENT_TYPE");
            CurrencyLst = Helper.Utils.GetLookupList("CURRENCY");
            StatusLst = Helper.Utils.GetLookupList("PRIVATE_PLANE_BOOKING_STATUS", true, false).ToList();
            UnQualifiedReasonLst = Helper.Utils.GetLookupList("UNQUALIFIED_REASON").ToList();

            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadSupplier()));
            _taskList.Add(Task.Factory.StartNew(() => GetAirportList()));
            Task.WaitAll(_taskList.ToArray());
        }

        private string _isVisibleDateCtr;
        public string IsVisibleDateCtr {
            get { return _isVisibleDateCtr; }
            set {
                Set(() => IsVisibleDateCtr, ref _isVisibleDateCtr, value);
            }
        }

        private void AddVoucher() {
            if (ActionCheckInServiceDtlResultData.pBookingResult.RowID > 0 && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid > 0) {
                if (!ValidateBooking()) {
                    return;
                }
                ModelBase _param = new ModelBase() { bData = Utils.GeTempUsedVoucherNo(VoucherLstData, ucAdditionalExpensesLstVM), bFunctionCd = ViewModelCode.VOUCHERLST };
                CreatePopup(typeof(eVoucherLstView), "", _param, true);
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wCheckInService)));
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "VOUCHERLST");
            }
        }

        private void OnDeleteVoucherData(SeteVoucherResult pRecord) {
            SeteVoucherResult _temp = pRecord;
            if (VoucherLstData != null && _temp != null) {
                VoucherLstData.Remove(_temp);
                _temp.wStatus = "T";
                RemoveVoucherLstData.Add(_temp);
            }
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
            }
        }

        #region Passenger Info

        private void AddPassengerInfo() {
            if (GetPassengerDetailsByBookingIdResult == null)
                GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
            //_passModel.wPassengerSeqNo = GetPassengerDetailsByBookingIdResult.Count + 1;
            if (ActionCheckInServiceDtlResultData.pBookingResult != null && !string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn)) {
                UcPassengerInfoModel _passModel = CreatePassengerInfoDetails(null, true);
                ModelBase _param = new ModelBase() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "AddPassengerInfoPageGridDetails";
                if (_passModel.ReqAgentCodeIn.ToString() != UcStrCounterAndAccountVM.wAccountRequested) {
                    _passModel.ReqAgentCodeIn = !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wAccountRequested) ? Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested) : _passModel.ReqAgentCodeIn;
                }
                _param.bData = _passModel;
                _param.bMsg = BookingType.CHECKINSERVICE.ToString();
                CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.INSERT, true, false);
                if (_param.bPageActionType.Equals("AddPassengerInfoPageGridDetails") && _param.bData != null) {
                    BindPassengerDetails(_param);
                }
                Quantity = GetPassengerDetailsByBookingIdResult.Count;
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, Lang.msg_saveBookingDetailBeforeAddingPassangerInfo)));
                return;
            }
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult pResult, bool isNew) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            _ucPassengerInfoModel.ReqAgentCode = UcStrCounterAndAccountVM.wAccountRequested;
            if (!isNew && ActionCheckInServiceDtlResultData != null && pResult != null) {
                _ucPassengerInfoModel.BookingRefNo = pResult.wRefNo;
                //Open Passenger Info Page from booking page to update data
                _ucPassengerInfoModel.GetPassengerDetailsResult = pResult;
                if (ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn != UcStrCounterAndAccountVM.wAccountRequested) {
                    _ucPassengerInfoModel.ReqAgentCodeIn = !string.IsNullOrEmpty(UcStrCounterAndAccountVM.wAccountRequested) ? Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested) : _ucPassengerInfoModel.ReqAgentCodeIn;
                } else {
                    _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn);
                }
                _ucPassengerInfoModel.BookingClientStatus = _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus;
                if (ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult != null) {
                    var _passengerInfoLst = ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult.ToList();
                    List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                    foreach (var item in _passengerInfoLst) {
                        if (item.wSeqNo == pResult.wPassengerSeqNo)
                            _passengerTravelDocLst.Add(item);
                    }
                    _ucPassengerInfoModel.SetPassengerTravelDocResult = _passengerTravelDocLst;
                }
            }

            if (isNew) {
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = DateTime.Now;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = base.UpdateUserRid ?? 0;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = "A";
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowId = 0;
                if (GetPassengerDetailsByBookingIdResult == null || GetPassengerDetailsByBookingIdResult.Count == 0)
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = 1;
                else
                    _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = GetPassengerDetailsByBookingIdResult.Max(x => x.wPassengerSeqNo) + 1;
                _ucPassengerInfoModel.BookingRefNo = Utils.GetPassengerRefNo(BookingResultData.wRefNo, _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo);
            }
            _ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            _ucPassengerInfoModel.wExpDt = UCDebitDateVM.wExpenseDateTime;
            _ucPassengerInfoModel.BookingStatus = Status;
            _ucPassengerInfoModel.BookingType = BookingType.CHECKINSERVICE;
            _ucPassengerInfoModel.BookingRid = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid;

            return _ucPassengerInfoModel;
        }

        private void EditPassengerInfo(object pRecord) {

            GetPassengerDetailsByBookingId_BookingResult result = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = CreatePassengerInfoDetails(result, false);
            _param.bMsg = BookingType.CHECKINSERVICE.ToString();
            CreatePopup(typeof(View.UserControls.UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
            if (_param.bPageActionType.Equals("UpdatePassengerInfoPageGridDetails") && _param.bData != null) {
                BindPassengerDetails(_param);
            }
            Quantity = GetPassengerDetailsByBookingIdResult.Count;
        }

        private void DeletePassengerInfo(object pRecord) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "BOOKINGCHECKINPASSENGERLST");
        }

        private void OnDeletePassengerInfoData(GetPassengerDetailsByBookingId_BookingResult pRecord) {
            GetPassengerDetailsByBookingId_BookingResult result = pRecord as GetPassengerDetailsByBookingId_BookingResult;
            var _passengerList = ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult.ToList();
            if (ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult == null)
                ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult = new List<SetPassengerTravelDocResult>().ToArray();
            var _passengerTravelDocList = ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult.ToList();
            //_passengerList.Remove(_passengerList.FirstOrDefault(r => r.wPassengerSeqNo == result.wPassengerSeqNo));
            if (_passengerList != null && _passengerList.Count > 0) {
                _passengerList.FindAll(x => x.wPassengerSeqNo == result.wPassengerSeqNo).ForEach(y => y.wStatus = "T");
            }
            //GetPassengerDetailsByBookingIdResult.Remove(result);
            int infoIndex = GetPassengerDetailsByBookingIdResult.IndexOf(result);
            if (infoIndex > -1) {
                GetPassengerDetailsByBookingIdResult[infoIndex].wPassengerBookingStatus = "DL";
                GetPassengerDetailsByBookingIdResult[infoIndex].wStatus = "T";
            }
            if (_passengerTravelDocList != null && _passengerTravelDocList.Count > 0) {
                _passengerTravelDocList.Remove(_passengerTravelDocList.FirstOrDefault(r => r.wSeqNo == result.wPassengerSeqNo));
            }
            ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult = _passengerList.ToArray();
            ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult = _passengerTravelDocList.ToArray();
        }

        #endregion

        private void AddAdditonalExpenses() {
            if (ActionCheckInServiceDtlResultData.pBookingResult.RowID > 0 && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid > 0) {
                if (!ValidateBooking()) {
                    return;
                }
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
                ActionCheckInServiceDtlResultData.pBookingResult.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;
                SetAdditionalExpenseServiceCounter();

                ModelBase _param = new ModelBase() { bData = new ucAdditionalExpensesDtlView() { }, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "CheckInAdditionalExpenseDetails";
                _param.bData = DoSetupAdditionExpenseDetails(new AdditionalExpensesResult(), true);
                doRegisterMesssage();
                CreatePopup(typeof(ucAdditionalExpensesDtlView), __additionalExpToken, _param, true, ActionType.INSERT);
            } else {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wCheckInService)));
            }
        }

        private void doRegisterMesssage() {
            Messenger.Default.Register<RollsMary.Base.Model.PopupReturnMessage>(this, __additionalExpToken, m => {
                Messenger.Default.Unregister<RollsMary.Base.Model.PopupReturnMessage>(this);
                if (m.pResult == PopupResultType.Success) {
                    if (m.pFunctionCd == __additionalExpToken && m.pResult == PopupResultType.Success) {
                        AdditionalExpensesModel mod = m.pResultModel.bData as AdditionalExpensesModel;
                        if (mod != null) {
                            if (ActionCheckInServiceDtlResultData.pAdditionalExpenses == null) {
                                ActionCheckInServiceDtlResultData.pAdditionalExpenses = new AdditionalExpensesResult[1];
                                ActionCheckInServiceDtlResultData.pAdditionalExpenses[0] = getAdditionalExpensesResult(mod);
                            } else {
                                AdditionalExpensesResult[] additionalList = new AdditionalExpensesResult[ActionCheckInServiceDtlResultData.pAdditionalExpenses.Count() + 1];
                                for (int index = 0; index < ActionCheckInServiceDtlResultData.pAdditionalExpenses.Count(); index++) {
                                    additionalList[index] = ActionCheckInServiceDtlResultData.pAdditionalExpenses[index];
                                }
                                additionalList[additionalList.Length - 1] = getAdditionalExpensesResult(mod);
                                ActionCheckInServiceDtlResultData.pAdditionalExpenses = additionalList;
                            }
                        }
                    }
                }
            });
        }

        private void doRegisterEditMesssage() {
            Messenger.Default.Register<RollsMary.Base.Model.PopupReturnMessage>(this, __additionalExpEditToken, m => {
                Messenger.Default.Unregister<RollsMary.Base.Model.PopupReturnMessage>(this);
                if (m.pResult == PopupResultType.Success) {
                    if (m.pFunctionCd == __additionalExpToken && m.pResult == PopupResultType.Success) {
                        AdditionalExpensesModel mod = m.pResultModel.bData as AdditionalExpensesModel;
                        if (mod != null) {
                            if (ActionCheckInServiceDtlResultData.pAdditionalExpenses != null) {
                                AdditionalExpensesResult additionalExDetail = getAdditionalExpensesResult(mod);
                                AdditionalExpensesResult[] tempList = new AdditionalExpensesResult[ActionCheckInServiceDtlResultData.pAdditionalExpenses.Length];
                                int count = 0;
                                //ActionBookingPrivatePlaneResultData.pAdditionalExpenses.
                                foreach (var item in ActionCheckInServiceDtlResultData.pAdditionalExpenses) {
                                    if (item != null && (item.SetAdditionalExpenses.RowID == mod.pAdditionalExpensesDetails.RowID && mod.pAdditionalExpensesDetails.RowID != 0)) {
                                        tempList[count] = additionalExDetail;
                                    } else
                                        tempList[count] = item;

                                    count++;
                                }

                                if (tempList.Count() > 0)
                                    ActionCheckInServiceDtlResultData.pAdditionalExpenses = tempList;
                            }
                        }
                    }
                }
            });
        }

        private AdditionalExpensesResult getAdditionalExpensesResult(AdditionalExpensesModel mod) {
            AdditionalExpensesResult tmpAdditionalExpenseInfo = new AdditionalExpensesResult();

            if (mod != null) {
                tmpAdditionalExpenseInfo.SetAdditionalExpenses = new SetAdditionalExpensesResult();

                tmpAdditionalExpenseInfo.SetAdditionalExpenses.RowID = mod.pAdditionalExpensesDetails.RowID;

                tmpAdditionalExpenseInfo.wDebitDate = DateTime.Now;
                tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.wDebitStrCounter;
                tmpAdditionalExpenseInfo.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccountName;
                tmpAdditionalExpenseInfo.wDebitClient = UcStrCounterAndAccountVM.wDebitClientAccountName;

                tmpAdditionalExpenseInfo.SetAdditionalExpenses.PaymentMethodName = mod.pAdditionalExpensesDetails.PaymentMethodName;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpenseTypeName = mod.pAdditionalExpensesDetails.wExpenseTypeName;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpenseSubtypeName = mod.pAdditionalExpensesDetails.wExpenseSubtypeName;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wStatusName = mod.pAdditionalExpensesDetails.wBookingStatus;

                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wTotalAmt = mod.pAdditionalExpensesDetails.wTotalAmt;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wOrderNo = mod.pAdditionalExpensesDetails.wOrderNo;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wBookingRid = mod.pAdditionalExpensesDetails.wBookingId;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wIsUseBlackCard = mod.pAdditionalExpensesDetails.wIsUseBlackCard;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wCost = mod.pAdditionalExpensesDetails.wCost;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wCrtBy = mod.pAdditionalExpensesDetails.wCrtBy;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wCrtDt = mod.pAdditionalExpensesDetails.wCrtDt;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wCurrcode = mod.pAdditionalExpensesDetails.wCurrcode;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpAmt = mod.pAdditionalExpensesDetails.wExpAmt;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpenseSubtype = mod.pAdditionalExpensesDetails.wExpenseSubtype;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wExpenseType = mod.pAdditionalExpensesDetails.wExpenseType;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wPaymentMethod = mod.pAdditionalExpensesDetails.wPaymentMethod;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wReceiptNo = mod.pAdditionalExpensesDetails.wReceiptNo;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wBookingStatus = mod.pAdditionalExpensesDetails.wBookingStatus;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wUpdBy = mod.pAdditionalExpensesDetails.wUpdBy;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wUpdDt = mod.pAdditionalExpensesDetails.wUpdDt;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wRemark = mod.pAdditionalExpensesDetails.wRemarks;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wSeqNo = mod.pAdditionalExpensesDetails.wSeqNo;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wSpaRid = mod.pAdditionalExpensesDetails.wSpaRid;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wRestaurantRid = mod.pAdditionalExpensesDetails.wRestaurantRid;
                tmpAdditionalExpenseInfo.SetAdditionalExpenses.wTravelAgencyRid = mod.pAdditionalExpensesDetails.wTravelAgencyRid;
            }
            return tmpAdditionalExpenseInfo;
        }

        private AdditionalExpensesModel DoSetupAdditionExpenseDetails(AdditionalExpensesResult additionalExpensesResult, bool isNew) {
            AdditionalExpensesModel toReturn = new AdditionalExpensesModel();
            if (toReturn != null) {
                if (toReturn.pAdditionalExpensesServiceCounter == null)
                    toReturn.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter();

                if (toReturn.pAdditionalExpensesDetails == null)
                    toReturn.pAdditionalExpensesDetails = new AdditionalExpensesDetails();

                if (!isNew && additionalExpensesResult.SetAdditionalExpenses != null) {

                    toReturn.pAdditionalExpensesDetails.RowID = additionalExpensesResult.SetAdditionalExpenses.RowID;

                    toReturn.pAdditionalExpensesDetails.PaymentMethodName = additionalExpensesResult.SetAdditionalExpenses.PaymentMethodName;
                    toReturn.pAdditionalExpensesDetails.wExpenseTypeName = additionalExpensesResult.SetAdditionalExpenses.wExpenseTypeName;
                    toReturn.pAdditionalExpensesDetails.wExpenseSubtypeName = additionalExpensesResult.SetAdditionalExpenses.wExpenseSubtypeName;
                    toReturn.pAdditionalExpensesDetails.wStatusName = additionalExpensesResult.SetAdditionalExpenses.wStatusName;

                    toReturn.pAdditionalExpensesDetails.wTotalAmt = additionalExpensesResult.SetAdditionalExpenses.wTotalAmt;

                    toReturn.pAdditionalExpensesDetails.wBookingId = additionalExpensesResult.SetAdditionalExpenses.wBookingRid;
                    toReturn.pAdditionalExpensesDetails.wIsUseBlackCard = additionalExpensesResult.SetAdditionalExpenses.wIsUseBlackCard;
                    toReturn.pAdditionalExpensesDetails.wCost = additionalExpensesResult.SetAdditionalExpenses.wCost;
                    toReturn.pAdditionalExpensesDetails.wCrtBy = additionalExpensesResult.SetAdditionalExpenses.wCrtBy;
                    toReturn.pAdditionalExpensesDetails.wCrtDt = additionalExpensesResult.SetAdditionalExpenses.wCrtDt;
                    toReturn.pAdditionalExpensesDetails.wCurrcode = additionalExpensesResult.SetAdditionalExpenses.wCurrcode;
                    toReturn.pAdditionalExpensesDetails.wExpAmt = additionalExpensesResult.SetAdditionalExpenses.wExpAmt;
                    toReturn.pAdditionalExpensesDetails.wExpenseSubtype = additionalExpensesResult.SetAdditionalExpenses.wExpenseSubtype;
                    toReturn.pAdditionalExpensesDetails.wExpenseType = additionalExpensesResult.SetAdditionalExpenses.wExpenseType;
                    toReturn.pAdditionalExpensesDetails.wPaymentMethod = additionalExpensesResult.SetAdditionalExpenses.wPaymentMethod;
                    toReturn.pAdditionalExpensesDetails.wReceiptNo = additionalExpensesResult.SetAdditionalExpenses.wReceiptNo;
                    toReturn.pAdditionalExpensesDetails.wBookingStatus = additionalExpensesResult.SetAdditionalExpenses.wBookingStatus;
                    toReturn.pAdditionalExpensesDetails.wUpdBy = additionalExpensesResult.SetAdditionalExpenses.wUpdBy;
                    toReturn.pAdditionalExpensesDetails.wUpdDt = additionalExpensesResult.SetAdditionalExpenses.wUpdDt;
                    toReturn.pAdditionalExpensesDetails.wRemarks = additionalExpensesResult.SetAdditionalExpenses.wRemark;
                    toReturn.pAdditionalExpensesDetails.wSeqNo = additionalExpensesResult.SetAdditionalExpenses.wSeqNo;
                    toReturn.pAdditionalExpensesDetails.wOrderNo = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wOrderNo;
                    toReturn.pAdditionalExpensesDetails.wDebitDate = additionalExpensesResult.wDebitDate;
                    toReturn.pAdditionalExpensesDetails.wSpaRid = Convert.ToInt64(additionalExpensesResult.SetAdditionalExpenses.wSpaRid == null ? -1 : additionalExpensesResult.SetAdditionalExpenses.wSpaRid);
                    toReturn.pAdditionalExpensesDetails.wRestaurantRid = Convert.ToInt64(additionalExpensesResult.SetAdditionalExpenses.wRestaurantRid == null ? -1 : additionalExpensesResult.SetAdditionalExpenses.wRestaurantRid);
                    toReturn.pAdditionalExpensesDetails.wTravelAgencyRid = Convert.ToInt64(additionalExpensesResult.SetAdditionalExpenses.wTravelAgencyRid == null ? -1 : additionalExpensesResult.SetAdditionalExpenses.wTravelAgencyRid);
                } else {
                    toReturn.pAdditionalExpensesDetails.wOrderNo = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wOrderNo;
                }

                toReturn.pAdditionalExpensesServiceCounter.wAccountRequested = UcStrCounterAndAccountVM.wAccountRequested;
                toReturn.pAdditionalExpensesServiceCounter.wDebitStrCounter = UcStrCounterAndAccountVM.wDebitStrCounter;

                toReturn.pAdditionalExpensesServiceCounter.wAssistantBooker = UcStrCounterAndAccountVM.ComboText;
                toReturn.pAdditionalExpensesServiceCounter.wAssistantBookerPhn = UcStrCounterAndAccountVM.wAssistantBookerPhn;

                toReturn.pAdditionalExpensesServiceCounter.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccount;
                toReturn.pAdditionalExpensesServiceCounter.wDebitAccountName = UcStrCounterAndAccountVM.wDebitAccountName;

                toReturn.pAdditionalExpensesServiceCounter.wClientRequested = UcStrCounterAndAccountVM.wClientRequested;
                toReturn.pAdditionalExpensesServiceCounter.wClientRequestedName = UcStrCounterAndAccountVM.wClientRequestedName;

                toReturn.pAdditionalExpensesServiceCounter.wDebitClientAccount = UcStrCounterAndAccountVM.wDebitClientAccount;
                toReturn.pAdditionalExpensesServiceCounter.wDebitClientAccountName = UcStrCounterAndAccountVM.wDebitClientAccountName;

                toReturn.pAdditionalExpensesServiceCounter.wDepartmentRequested = UcStrCounterAndAccountVM.wDepartmentRequested;
                toReturn.pAdditionalExpensesServiceCounter.wReqStrCounter = UcStrCounterAndAccountVM.wReqStrCounter;
                toReturn.pAdditionalExpensesServiceCounter.wStaffRequested = UcStrCounterAndAccountVM.wStaffRequested;
                toReturn.pAdditionalExpensesServiceCounter.wStaffRequestedName = UcStrCounterAndAccountVM.wStaffRequestedName;

                toReturn.pAdditionalExpensesServiceCounter.wAgentCode1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
                toReturn.pAdditionalExpensesServiceCounter.wAgentCode2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode;
                toReturn.pAdditionalExpensesServiceCounter.wAgentCName1 = UcStrCounterAndAccountVM.UcAgentVM.wAgentCName;
                toReturn.pAdditionalExpensesServiceCounter.wAgentCName2 = UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName;

            }

            // This code is going to use for edit functionality only if records are new.
            // We need to remove all Row Ids before save which are having value < 0 and reest it to 0.
            if (toReturn.pAdditionalExpensesDetails.RowID == 0) {
                toReturn.pAdditionalExpensesDetails.RowID = getNextRowId();
            }
            return toReturn;
        }

        private ObservableCollection<Option> _ticketCollectionPointLst;
        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return this._ticketCollectionPointLst; }
            set {
                Set(() => TicketCollectionPointLst, ref _ticketCollectionPointLst, value);
            }
        }

        private ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __getPassengerDetailsByBookingIdResult;
        public ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> GetPassengerDetailsByBookingIdResult {
            get { return this.__getPassengerDetailsByBookingIdResult; }
            set {
                Set(() => GetPassengerDetailsByBookingIdResult, ref __getPassengerDetailsByBookingIdResult, value);
            }
        }

        private void LoadTicketCollectionPoint() {
            ObservableCollection<Option> ticketCollectionPointList = new ObservableCollection<Option>();
            var _u = __repository.GetTicketCollectionPoint(new BookingService.GetTicketCollectionPointRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, pBookingType = "CHECKINSERVICE" });
            ticketCollectionPointList.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (var result in _u.wLst)
                    ticketCollectionPointList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.wCode.ToString() });
            }
            TicketCollectionPointLst = ticketCollectionPointList;
        }

        private long getNextRowId() {
            long nextRowId = -1;
            if (ActionCheckInServiceDtlResultData != null && ActionCheckInServiceDtlResultData.pAdditionalExpenses != null && ActionCheckInServiceDtlResultData.pAdditionalExpenses.Count() > 0)
                nextRowId = -((-ActionCheckInServiceDtlResultData.pAdditionalExpenses.Min(p => p.SetAdditionalExpenses.RowID)) + 1);
            return (nextRowId);
        }

        private void EditAdditonalExpenses(object pRecord) {
            if (!ValidateBooking()) {
                return;
            }

            SetAdditionalExpenseServiceCounter();

            AdditionalExpensesResult result = pRecord as AdditionalExpensesResult;
            __additionalExpenses = result;
            ModelBase _param = new ModelBase() { bData = new ucAdditionalExpensesDtlView() { }, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.SetAdditionalExpenses.RowID;
            _param.bPageActionType = "CheckInAdditionalExpenseDetails";
            _param.bData = DoSetupAdditionExpenseDetails(result, false);
            doRegisterEditMesssage();
            CreatePopup(typeof(ucAdditionalExpensesDtlView), __additionalExpEditToken, _param, true, ActionType.UPDATE);
        }

        private void DeleteAdditonalExpenses(object pRecord) {
            AdditionalExpensesResult result = pRecord as AdditionalExpensesResult;
            var additionalExpenseList = ActionCheckInServiceDtlResultData.pAdditionalExpenses.ToList();
            additionalExpenseList.Remove(result);
            ActionCheckInServiceDtlResultData.pAdditionalExpenses = additionalExpenseList.ToArray();
        }

        private void LoadAirTicketDetails(string pOrderNo) {
            GetAirTicketDetailsByOrderNoRt __rt = new GetAirTicketDetailsByOrderNoRt() {
                pOrderNo = pOrderNo,
                bLangCd = LoginInfo.wUsrSysLang
            };
            GetAirTicketDetailsByOrderNoRp __rp = __repository.GetAirticketDetailsByOrderNo(__rt);
            if (__rp.wRecordCount > 0) {
                GetAirticketDetailsResult = new GetAirticketDetailsByOrderNoResult();
                GetAirticketDetailsResult = __rp.wLst[0];
                DepartAirport = GetAirticketDetailsResult.wDepartureAirportRid.ToString();
                if (DepartAirport != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDepartAirport = AirportLst.Where(dl => dl.Key == DepartAirport).FirstOrDefault();
                }
                Destination = GetAirticketDetailsResult.wArrivalAirportRid.ToString();
                if (Destination != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDestination = AirportLst.Where(dl => dl.Key == Destination).FirstOrDefault();
                }

                if (GetAirticketDetailsResult.wDepartureDateTime != null) {
                    CheckInServiceResult.wDepartDt = (DateTime)GetAirticketDetailsResult.wDepartureDateTime;
                }

                if (GetAirticketDetailsResult.wArrivalDateTime != null) {
                    CheckInServiceResult.wArrivalDt = (DateTime)GetAirticketDetailsResult.wArrivalDateTime;
                }

                FlightNo = GetAirticketDetailsResult.wFlightNo;
                //UcArrivalDt.wDate = GetAirticketDetailsResult.wArrivalDateTime;
                //UcArrivalDt.wTime = GetAirticketDetailsResult.wArrivalDateTime;
                //UcDepartDt.wDate = GetAirticketDetailsResult.wDepartureDateTime;
                //UcDepartDt.wTime = GetAirticketDetailsResult.wDepartureDateTime;

            } else {
                GetAirticketDetailsResult = null;
                //UcArrivalDt.wDate = null;
                //UcArrivalDt.wTime = null;
                //UcDepartDt.wDate = null;
                //UcDepartDt.wTime = null;
                DepartAirport = null;
                Destination = null;
                SelectedDepartAirport = null;
                SelectedDestination = null;
                CheckInServiceResult.wDepartDt = DateTime.Now;
                CheckInServiceResult.wArrivalDt = DateTime.Now;
                FlightNo = null;
            }
        }

        private bool ValidateBooking() {

            if (!ValidateCommonBookingObject()) {
                return false;
            } else if (!ValidateAirBookingObject()) {
                return false;
            } else if (!ValidateTicketCollectionObject()) {
                return false;
            }
            if (!UCDebitDateVM.ValidateCancelStatus(Status, Lang.wCheckInServiceDtl)) {
                return false;
            }

            ShowAddionalExpInProgressMsg(true);
            return true;
        }

        private void ShowAddionalExpInProgressMsg(bool pDisplayMsg = false) {
            if (Status == "C" && ucAdditionalExpensesLstVM != null && ucAdditionalExpensesLstVM.AdditionalExpensesList != null && ucAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0) {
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
        private bool ValidateCommonBookingObject() {
            if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDebitAccount)));
                return false;
            }
            if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Trim() != "P") {
                if (string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDepartmentRequested) || UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInService, " " + Lang.wDepReqForBooking)));
                    return false;
                }
            }
            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.DeptFollwedCdText)) {
                if (UcStrCounterAndAccountVM.DepartmentLst != null && UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title.ToString() == UcStrCounterAndAccountVM.DeptFollwedCdText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgDeptFollwedError));
                        return false;
                    }
                }
            }
            if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.StaffFollwedText)) {
                if (UcStrCounterAndAccountVM.StaffFollLst != null && UcStrCounterAndAccountVM.StaffFollLst.Count > 0) {
                    if (UcStrCounterAndAccountVM.StaffFollLst.Where(obj => obj.wCName.ToString() == UcStrCounterAndAccountVM.StaffFollwedText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgStaffFollwedError));
                        return false;
                    }
                }
            }
            if (!string.IsNullOrEmpty(UcTravelPackageVM.EventCodeText)) {
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0) {
                    if (UcTravelPackageVM.EventCodeLst.Where(obj => obj.Title.ToString() == UcTravelPackageVM.EventCodeText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
                }
            }
            return true;
        }

        private bool ValidateAirBookingObject() {
            //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wStatus = this.StatusName;
            if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Trim() != "P") {
                if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus) || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wStatus)));
                    return false;
                } else if (string.IsNullOrEmpty(PaymentMethod) || PaymentMethod.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                    return false;
                } else if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wExpAmt < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wExpAmt)));
                    return false;
                } else if (string.IsNullOrEmpty(CheckInServiceResult.wArrivalTimeToG15nG16.ToString())) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wArrivalTimeToG15G16)));
                    return false;
                } else if (!(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wSupplier > 0)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wSupplier)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wOrderNo)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wOrderNo)));
                    return false;
                } else if (string.IsNullOrEmpty(FlightNo) || FlightNo.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wFlightNo)));
                    return false;
                } else if (string.IsNullOrEmpty(Destination) || Destination.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wDestination)));
                    return false;
                } else if (string.IsNullOrEmpty(DepartAirport) || DepartAirport.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCheckInServiceDtl, " " + Lang.wPlaceOfDeparture)));
                    return false;
                }
            }

            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wRemark)) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wRemark = string.Empty;
            }

            return true;
        }

        private bool ValidateTicketCollectionObject() {
            // Validate if the Status of the booking is complete 
            if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus != null && ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Trim() != "P") {
                if (ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected == "true") {
                    if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint) || ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint.Trim() == "") {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wTicketCollectionPoint)));
                        return false;
                    }
                    if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark)) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketCollection, " " + Lang.wRemarks)));
                        return false;
                    }
                }
            }
            return true;
        }

        private BookingService.SetBookingResult SetBookingDetailObject() {
            if (ActionCheckInServiceDtlResultData.pBookingResult != null) {
                ActionCheckInServiceDtlResultData.pBookingResult.wRefNo = "C";
                ActionCheckInServiceDtlResultData.pBookingResult.wGUID = Guid.NewGuid();
                ActionCheckInServiceDtlResultData.pBookingResult.wBookingType = "CHK_IN_SVC";// booking type is air ticket need to modified with enum or mLookup table

                if (CheckInServiceResult != null) {
                    ActionCheckInServiceDtlResultData.pBookingResult.RowID = CheckInServiceResult.wBookingRid;
                }

                ActionCheckInServiceDtlResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitStrCounter);
                ActionCheckInServiceDtlResultData.pBookingResult.wReqCounterRid = Convert.ToInt64(UcStrCounterAndAccountVM.wReqStrCounter);
                ActionCheckInServiceDtlResultData.pBookingResult.wAgentCode = UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = UcStrCounterAndAccountVM.wAccountRequested;

                ActionCheckInServiceDtlResultData.pBookingResult.wDebitAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount;
                ActionCheckInServiceDtlResultData.pBookingResult.wApprovalAgentCodeIn = UcStrCounterAndAccountVM.wDebitAccount; // need to change Acount Owner/Authorizier - query how to get

                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wClientRequested))
                    ActionCheckInServiceDtlResultData.pBookingResult.wReqCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wClientRequested);
                if (!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wDebitClientAccount))
                    ActionCheckInServiceDtlResultData.pBookingResult.wDebitCustomerRid = Convert.ToInt64(UcStrCounterAndAccountVM.wDebitClientAccount);

                ActionCheckInServiceDtlResultData.pBookingResult.wReqDepartment = UcStrCounterAndAccountVM.wDepartmentRequested;

                if (UcStrCounterAndAccountVM.IsEnable) {
                    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
                        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
                        GetUsers_ByDeptResult staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
                        if (staff != null)
                            ActionCheckInServiceDtlResultData.pBookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
                    }
                } else {
                    ActionCheckInServiceDtlResultData.pBookingResult.wReqUserRid = Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
                }
                ActionCheckInServiceDtlResultData.pBookingResult.wAsstBooker = UcStrCounterAndAccountVM.ComboText == null ? string.Empty : UcStrCounterAndAccountVM.ComboText;
                ActionCheckInServiceDtlResultData.pBookingResult.wAssBookerTel = UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? string.Empty : UcStrCounterAndAccountVM.wAssistantBookerPhn;
                ActionCheckInServiceDtlResultData.pBookingResult.wCrtDt = DateTime.Now;
                ActionCheckInServiceDtlResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                //ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = (long)LoginInfo.wUserRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdDt = DateTime.Now;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitDt = (DateTime)UCDebitDateVM.wDebitDate;
                ActionCheckInServiceDtlResultData.pBookingResult.wExpDt = (DateTime)UCDebitDateVM.wExpenseDateTime;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = UCDebitDateVM.wCancelDate;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = UCDebitDateVM.wCancelDebitDate;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelReasonCd = UCDebitDateVM.wCancelReason;
                ActionCheckInServiceDtlResultData.pBookingResult.wOtherReason = UCDebitDateVM.wOtherReason == null ? string.Empty : UCDebitDateVM.wOtherReason;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCrtBy = base.UpdateUserRid ?? 0;
                //ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdBy = (long)LoginInfo.wUserRid;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdDt = DateTime.Now;
                ActionCheckInServiceDtlResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
                ActionCheckInServiceDtlResultData.pBookingResult.wEventCodeRid = ((UcTravelPackageVM.wEventCodeRid) == 0) ? 0 : UcTravelPackageVM.wEventCodeRid;

                ActionCheckInServiceDtlResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcStrCounterAndAccountVM.wDeptFollwedCd;
                ActionCheckInServiceDtlResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcStrCounterAndAccountVM.wStaffTelephone;
                ActionCheckInServiceDtlResultData.pBookingResult.wStaffFollwedRid = UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
                ActionCheckInServiceDtlResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcStrCounterAndAccountVM.wAsstBookerEmail;
                ActionCheckInServiceDtlResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcStrCounterAndAccountVM.wOwnerAuthTelephone;
                ActionCheckInServiceDtlResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
                return ActionCheckInServiceDtlResultData.pBookingResult;
            } else {
                return ActionCheckInServiceDtlResultData.pBookingResult;
            }
        }

        private void SetTicketCollectionData() {
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wBookingRid = CheckInServiceResult.wBookingRid;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.RowID = CheckInServiceResult.RowID;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate = UCTicketCollectionVM.CollDate;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark = UCTicketCollectionVM.CollRemark;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollStaff = UCTicketCollectionVM.CollStaff;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCrtBy = base.UpdateUserRid ?? 0;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCrtDt = DateTime.Now;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected = UCTicketCollectionVM.IsCollected;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wSeqNo = UCTicketCollectionVM.SeqNo;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint = UCTicketCollectionVM.TicCollPoint;
            //ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wUpdDt = DateTime.Now;
        }

        private void LoadTicketCollection() {
            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate = ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate == null ? DateTime.Now : ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate;
        }

        private void SetBookingAirDatailObject() {
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wTotalAmt = TotalAmount == null ? 0 : (decimal)TotalAmount;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wPaymentMethod = PaymentMethod;
            //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalTimeToG15nG16 = UcArrivalG15G16DtVM.wDateTime != null ? (DateTime)UcArrivalG15G16DtVM.wDateTime : DateTime.Now;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalTimeToG15nG16 = CheckInServiceResult.wArrivalTimeToG15nG16;

            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCrtBy = base.UpdateUserRid ?? 0;
            //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUpdBy = (long)LoginInfo.wUserRid;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUpdDt = DateTime.Now;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wRelatedOrderNo = RelatedOrderNo;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartAirport = DepartAirport = string.IsNullOrEmpty(DepartAirport) ? string.Empty : DepartAirport;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDestination = Destination = string.IsNullOrEmpty(Destination) ? string.Empty : Destination;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wFlightNo = FlightNo = string.IsNullOrEmpty(FlightNo) ? string.Empty : FlightNo;
            //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalDt = UcArrivalDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcArrivalDt.wDateTime;
            //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartDt = UcDepartDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcDepartDt.wDateTime;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalDt = CheckInServiceResult.wArrivalDt;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartDt = CheckInServiceResult.wDepartDt;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUnitPrice = UnitPrice;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wQuantity = Quantity;
            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wStatus = 'A';
            if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wVIPRoom == '\0')
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wVIPRoom = 'N';
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wSeatRequest)) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wSeatRequest = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCheckInRemarks)) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCheckInRemarks = string.Empty;
            }
            if (string.IsNullOrWhiteSpace(PassangerPhoneNo)) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wPassengerPhoneTel = string.Empty;
            } else {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wPassengerPhoneTel = PassangerPhoneNo;
            }
            if (string.IsNullOrWhiteSpace(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wPassengerName)) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wPassengerName = string.Empty;
            }
        }

        private void SetBookingActivityLog() {
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "BOOKING_CATEGORY" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("AIR TICKET")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
        }

        private ObservableCollection<Option> __ticketChangeOptionLst;
        public ObservableCollection<Option> TicketChangeOptionLst {
            get { return this.__ticketChangeOptionLst; }
            set {
                Set(() => TicketChangeOptionLst, ref __ticketChangeOptionLst, value);
            }
        }

        // Voucher List
        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __removeVoucherLstData;
        public ObservableCollection<SeteVoucherResult> RemoveVoucherLstData {
            get { return __removeVoucherLstData; }
            set { Set(() => RemoveVoucherLstData, ref __removeVoucherLstData, value); }
        }

        private void SetBookingActivityLogForUpdate() {
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "CheckIn_Service_Category" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("Check-In Service")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "Check-In";
            }
        }

        private void SetAdditionalExpenseServiceCounter() {
            ActionCheckInServiceDtlResultData.pAdditionalExpenses = SetAdditionalExpensesList();
        }

        private GetTicketCollectionResult __TicketCollectionResultData;
        public GetTicketCollectionResult TicketCollectionResultData {
            get { return __TicketCollectionResultData; }
            set {
                Set(() => TicketCollectionResultData, ref __TicketCollectionResultData, value);
            }
        }

        private void LoadTicketCollectionData(GetCheckInServiceResult BookingAirTicketResultData) {
            IsBusy = true;
            try {
                if (BookingAirTicketResultData != null && BookingAirTicketResultData.wBookingRid > 0) {
                    GetTicketCollectionRp _ticketCollection = __repository.GetTicketCollection(new GetTicketCollectionRt() { pwBookingRid = BookingAirTicketResultData.wBookingRid });
                    if (_ticketCollection.wRecordCount > 0) {
                        TicketCollectionResultData = _ticketCollection.wLst.FirstOrDefault();
                        ActionCheckInServiceDtlResultData.pTicketCollectionResult.RowID = TicketCollectionResultData.RowID;
                        ActionCheckInServiceDtlResultData.pTicketCollectionResult.wBookingRid = TicketCollectionResultData.wBookingRid;
                        ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint = TicketCollectionResultData.wTicCollPoint;
                        if (TicketCollectionResultData != null && !string.IsNullOrEmpty(TicketCollectionResultData.wTicCollPoint)) {
                            SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == TicketCollectionResultData.wTicCollPoint).FirstOrDefault();
                        }
                        if (TicketCollectionResultData.wIsCollected == "true") {
                            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate = TicketCollectionResultData.wCollDate;
                            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected = "true";
                            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollStaff = TicketCollectionResultData.wCollStaff;
                        }
                    }
                    ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark = TicketCollectionResultData.wCollRemark;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
            } finally {
                IsBusy = false;
            }
        }

        private void LoadTicketCollectionDataCopy(GetCheckInServiceResult tempBookingAirTicketResultData) {
            IsBusy = true;
            try {
                if (tempBookingAirTicketResultData != null && tempBookingAirTicketResultData.wBookingRid > 0) {
                    GetTicketCollectionRp _ticketCollection = __repository.GetTicketCollection(new GetTicketCollectionRt() { pwBookingRid = tempBookingAirTicketResultData.wBookingRid });
                    GetTicketCollectionResult tempTicketCollectionResultData = new GetTicketCollectionResult();
                    if (_ticketCollection.wRecordCount > 0) {
                        tempTicketCollectionResultData = _ticketCollection.wLst.FirstOrDefault();
                        ActionCheckInServiceDtlResultData.pTicketCollectionResult.RowID = tempTicketCollectionResultData.RowID;
                        ActionCheckInServiceDtlResultData.pTicketCollectionResult.wBookingRid = tempTicketCollectionResultData.wBookingRid;
                        ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint = tempTicketCollectionResultData.wTicCollPoint;
                        if (tempTicketCollectionResultData.wIsCollected == "true") {
                            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollDate = tempTicketCollectionResultData.wCollDate;
                            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected = "true";
                            ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollStaff = tempTicketCollectionResultData.wCollStaff;
                        }
                    }
                    ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark = tempTicketCollectionResultData.wCollRemark;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
            } finally {
                IsBusy = false;
            }
        }

        private async Task<bool> SaveBookingResults() {
            this.IsBusy = true;
            try {
                ActionCheckInServiceRt _rt = new ActionCheckInServiceRt();

                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    SetBookingActivityLogForUpdate();
                } else {
                    SetBookingActivityLog();
                }
                // Set Voucher List data
                if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0) {
                    foreach (var _rec in RemoveVoucherLstData) {
                        VoucherLstData.Add(_rec);
                    }
                }
                if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("CL") || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("RF") || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("UQ")) {
                    if (VoucherLstData != null && VoucherLstData.Count > 0) {
                        VoucherLstData.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                }
                if (VoucherLstData != null) {
                    ActionCheckInServiceDtlResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookDt = UcDepDateVM.wDateTime ?? DateTime.MinValue;

                if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCrtDt == null || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCrtDt == DateTime.MinValue)
                    ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCrtDt = DateTime.Now;

                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUpdDt = DateTime.Now;

                if (Status == null) {
                    Status = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "P";
                    CheckInServiceResult.wBookingStatus = StatusLst.Find(x => x.Key == Status).Title;
                }

                if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode))
                    ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode = "HKD";

                if (string.IsNullOrEmpty(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wOrderNo))
                    ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wOrderNo = string.Empty;

                if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookDt == null)
                    ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookDt = DateTime.MinValue;

                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wReceiptNo = ReceiptNo == null ? string.Empty : ReceiptNo;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wExtraFee = 0;
                ActionCheckInServiceDtlResultData.pAdditionalExpenses = SetAdditionalExpensesList();
                //获取扣數櫃台的貨幣
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode = this.GetDebitCounterCurrrCode(ActionCheckInServiceDtlResultData.pBookingResult.wDebitCounterRid);
                _rt = ActionCheckInServiceDtlResultData;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;

                SetDefualtValue(_rt);
                this.SetPersonDetails();
                if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("CL") || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("RF") || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus.Equals("UQ")) {
                    if (ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult != null && ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult.Count() > 0) {
                        foreach (SetPassengerDetailsResult _rec in ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult) {
                            if (_rec.wStatus == "A") {
                                _rec.wPassengerBookingStatus = "CL";
                            }
                        }
                    }
                }

                ActionCheckInServiceRp _rp = await Task.Factory.StartNew(() => __repository.ActionCheckInService(_rt, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.msgCheckInServiceBookingDetails, ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    ShowMessage(DialogType.Information, Lang.booking_Show_Save_Success);
                    if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {

                        GetBookingRp _rp1 = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = (long)_rp.pBookingRID }));

                        if (_rp1.msg.Equals("OK") && _rp1.wRecordCount > 0) {
                            BookingResultData = _rp1.wLst.FirstOrDefault();
                            TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                        }

                        BookingStatus = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus;

                        ActionCheckInServiceDtlResultData.pBookingResult.RowID = _rp.pBookingRID.GetValueOrDefault();
                        ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid = _rp.pBookingRID.GetValueOrDefault();
                        ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                        CheckInServiceResult.wBookingRid = _rp.pBookingRID.GetValueOrDefault();
                        LoadPersonDetails(CheckInServiceResult.wBookingRid);
                        LoadAdditionalExpenseDetails(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid);
                        LoadVoucher(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid);
                        RemoveVoucherLstData = new ObservableCollection<SeteVoucherResult>();
                        //related Document
                        GetDocumentByRefTableRt.pRefRID = _rp.pBookingRID.GetValueOrDefault();
                        GetDocumentByRefTableRt.pRefTable = "eBooking";

                        // Send SMS
                        //----------------------------------------------------------
                        if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus == "C" ||
                            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus == "RF") {

                            // Send SMS
                            //---------------------------------------------------------- 
                            string _smsType = "";

                            if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus == "C")
                                _smsType = SMSTemplateType.SMS_CRM_CHECKINBOOKING;
                            else if (ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus == "RF")
                                _smsType = SMSTemplateType.SMS_CRM_CHECKINBOOKING_CANCEL;

                            try {
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsType,
                                    bRowID = _rp.pBookingRID.GetValueOrDefault(),
                                    bRefNo = "SMS_CRM_CHECKINBOOKING",
                                    bGuid = __nonceGuid
                                }, true);
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                            Run_CloseCommand();
                        }
                        //------------------------------------

                    } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                        ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid = (long)_rp.pBookingRID;
                        ActionCheckInServiceDtlResultData.pTicketCollectionResult.wBookingRid = (long)_rp.pBookingRID;

                        //related document
                        GetDocumentByRefTableRt.pRefRID = _rp.pBookingRID.GetValueOrDefault();
                        GetDocumentByRefTableRt.pRefTable = "eBooking";

                        GetBookingRp _rp1 = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = (long)_rp.pBookingRID }));
                        if (_rp1.msg.Equals("OK") && _rp1.wRecordCount > 0) {
                            BookingResultData = _rp1.wLst.FirstOrDefault();
                            LoadBookingDetailData();
                            ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                            ActionCheckInServiceDtlResultData.pTicketCollectionResult.RowID = _rp.pTicketCollRId.GetValueOrDefault();
                            ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.RowID = _rp.pCheckinServiceRid.GetValueOrDefault();
                            CheckInServiceResult.wReferenceNumber = BookingResultData.wRefNo;
                            CheckInServiceResult.wBookingRid = _rp.pBookingRID.GetValueOrDefault();
                        }
                        SetDatePanel();
                        ParamIn.bActionType = ActionType.UPDATE;
                    }

                    #region Booking Related Expenses Transaction
                    UcBookingRelatedExpTranVM.BookingRid = _rp.pBookingRID.GetValueOrDefault();
                    UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                    UcBookingRelatedExpTranVM.Status = 'A';
                    UcBookingRelatedExpTranVM.LoadData();
                    #endregion
                    IsGridEnable = true;
                    KeepOldValues();
                    Set_ViewModel();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgCheckInServiceBookingDetails, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
            }
            return true;
        }

        private void BindPassengerDetails(ModelBase pRtn) {

            List<SetPassengerDetailsResult> result = new List<SetPassengerDetailsResult>();

            if (ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult != null && ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult.Length > 0) {
                result = ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult.ToList();
            }

            if (pRtn != null && pRtn.bData != null) {
                UcPassengerInfoModel UcPassengerInfoModelData = pRtn.bData as UcPassengerInfoModel;
                if (UcPassengerInfoModelData != null) {
                    //SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                    //_setPassengerDetailsResult.RowID = UcPassengerInfoModelData.GetPassengerDetailsResult.RowId == -1 ? 0 : UcPassengerInfoModelData.GetPassengerDetailsResult.RowId;
                    if (UcPassengerInfoModelData.GetPassengerDetailsResult.RowId > 0) {
                        GetPassengerDetailsByBookingId_BookingResult _item = GetPassengerDetailsByBookingIdResult.FirstOrDefault(r => r.RowId == UcPassengerInfoModelData.GetPassengerDetailsResult.RowId);
                        if (_item != null) {
                            GetPassengerDetailsByBookingIdResult.Remove(_item);
                        }
                        result.Remove(result.FirstOrDefault(r => r.RowID == UcPassengerInfoModelData.GetPassengerDetailsResult.RowId));
                    } else if (result.Count > 0) {
                        GetPassengerDetailsByBookingId_BookingResult _item = GetPassengerDetailsByBookingIdResult.FirstOrDefault(r => r.wPassengerSeqNo == UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo);
                        if (_item != null) {
                            GetPassengerDetailsByBookingIdResult.Remove(_item);
                            result.Remove(result.FirstOrDefault(r => r.wPassengerSeqNo == UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo));
                        }
                    }
                    //_setPassengerDetailsResult.wBookingRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wCheckInServiceBookingRid;
                    //_setPassengerDetailsResult.wCheckInServiceBookingRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wCheckInServiceBookingRid;
                    //_setPassengerDetailsResult.wAirTicketGroupBookingRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wAirTicketGroupBookingRid;
                    //_setPassengerDetailsResult.wAirTicketBookingRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wAirTicketBookingRid;
                    //_setPassengerDetailsResult.wClientTicketNo = UcPassengerInfoModelData.GetPassengerDetailsResult.wClientTicketNo;
                    //_setPassengerDetailsResult.wAirlineId = UcPassengerInfoModelData.GetPassengerDetailsResult.wAirlineId;
                    //_setPassengerDetailsResult.wDepartFlightNo = UcPassengerInfoModelData.GetPassengerDetailsResult.wDepartFlightNo;
                    //_setPassengerDetailsResult.wTakeOffDt = UcPassengerInfoModelData.GetPassengerDetailsResult.wTakeOffDt;
                    //_setPassengerDetailsResult.wDestination = UcPassengerInfoModelData.GetPassengerDetailsResult.wDestination;
                    //_setPassengerDetailsResult.wPrivatePlaneBookingId = UcPassengerInfoModelData.GetPassengerDetailsResult.wPrivatePlaneBookingId;
                    //_setPassengerDetailsResult.wClientBookingId = UcPassengerInfoModelData.GetPassengerDetailsResult.wClientBookingId;
                    //_setPassengerDetailsResult.wRequesterAcc = UcPassengerInfoModelData.GetPassengerDetailsResult.wRequesterAcc;
                    //_setPassengerDetailsResult.wPersonRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wPersonRid;
                    //_setPassengerDetailsResult.wPersonTravelDocRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wPersonTravelDocRid;
                    //_setPassengerDetailsResult.wRemark = UcPassengerInfoModelData.GetPassengerDetailsResult.wRemark;
                    //_setPassengerDetailsResult.wStatus = UcPassengerInfoModelData.GetPassengerDetailsResult.wStatus;
                    //_setPassengerDetailsResult.wCrtBy = UcPassengerInfoModelData.GetPassengerDetailsResult.wCrtBy;
                    //_setPassengerDetailsResult.wCrtDt = UcPassengerInfoModelData.GetPassengerDetailsResult.wCrtDt;
                    //_setPassengerDetailsResult.wUpdDt = UcPassengerInfoModelData.GetPassengerDetailsResult.wUpdDt;
                    //_setPassengerDetailsResult.wUpdBy = UcPassengerInfoModelData.GetPassengerDetailsResult.wUpdBy;
                    //_setPassengerDetailsResult.wType = UcPassengerInfoModelData.GetPassengerDetailsResult.wType;
                    //_setPassengerDetailsResult.wIsValidDateLessThanSixMnth = 'N';
                    //_setPassengerDetailsResult.wRefRid = UcPassengerInfoModelData.GetPassengerDetailsResult.wRefRid;
                    //_setPassengerDetailsResult.wPassengerSeqNo = UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerSeqNo;
                    //_setPassengerDetailsResult.wPassengerBookingStatus = UcPassengerInfoModelData.GetPassengerDetailsResult.wPassengerBookingStatus;
                    //_setPassengerDetailsResult.wIsWaiting = UcPassengerInfoModelData.GetPassengerDetailsResult.wIsWaiting;
                    //_setPassengerDetailsResult.wOtherReason = UcPassengerInfoModelData.GetPassengerDetailsResult.wOtherReason == null ? string.Empty : UcPassengerInfoModelData.GetPassengerDetailsResult.wOtherReason;
                    //_setPassengerDetailsResult.wRouteRid = -1;
                    //_setPassengerDetailsResult.wType = PASSENGER_TYPE.CHECKIN_SERVICE.ToString();
                    //_setPassengerDetailsResult.wOrderNo = UcPassengerInfoModelData.GetPassengerDetailsResult.wCheckInServiceOrderNo;

                    UcPassengerInfoModelData.GetPassengerDetailsResult.wType = PASSENGER_TYPE.CHECKIN_SERVICE.ToString();
                    if (UcPassengerInfoModelData.SetPassengerTravelDocResult != null && UcPassengerInfoModelData.SetPassengerTravelDocResult.Count > 0) {
                        List<SetPassengerTravelDocResult> _passengerTravelDocLst = new List<SetPassengerTravelDocResult>();
                        if (ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult != null && ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult.Length > 0) {
                            _passengerTravelDocLst = ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult.ToList();
                            List<SetPassengerTravelDocResult> _itemLst = _passengerTravelDocLst.Where(p => p.wSeqNo == UcPassengerInfoModelData.SetPassengerTravelDocResult[0].wSeqNo).ToList();
                            if (_itemLst != null) {
                                _passengerTravelDocLst = _passengerTravelDocLst.Except(_itemLst).ToList();
                            }
                        }
                        _passengerTravelDocLst.AddRange(UcPassengerInfoModelData.SetPassengerTravelDocResult);
                        ActionCheckInServiceDtlResultData.pSetPassengerTravelDocResult = _passengerTravelDocLst.ToArray();
                    }
                    if (UcPassengerInfoModelData != null && UcPassengerInfoModelData.GetPassengerDetailsResult != null) {
                        if (GetPassengerDetailsByBookingIdResult == null)
                            GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>();
                        GetPassengerDetailsByBookingIdResult.Add(UcPassengerInfoModelData.GetPassengerDetailsResult);
                    }
                    result.ForEach(q => q.wType = PASSENGER_TYPE.CHECKIN_SERVICE.ToString());
                    ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult = result.ToArray();
                    UpdateBookingByPassengerActions();
                }
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            IsAdditionalExpCancel = false;
            //   if (!pRtnType.Equals(PopupResultType.Cancel)) {
            if (pRtn != null && pRtn.bData != null && string.Equals(pFunctionCd, "VOUCHERLST") && ((string.IsNullOrEmpty(pRtn.bFunctionCd)) || (!pRtn.bFunctionCd.ToLower().Equals("additionalexpensedtl")))) {
                AddVoucherLstData(pRtn);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionCheckInServiceDtlResultData.pVoucherResult = VoucherLstData.ToArray();
                }
            }
            //  }
            if (pRtnType == PopupResultType.Cancel && string.Equals(pFunctionCd, "ADDITIONALEXPENSEDTL")) {
                IsAdditionalExpCancel = true;
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void AddVoucherLstData(ModelBase pRtn) {
            List<GetVoucherResult> result = pRtn.bData as List<GetVoucherResult>;

            if (VoucherLstData == null)
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;

            if (result != null && result.Count > 0) {
                foreach (GetVoucherResult item in result) {
                    rt = new SeteVoucherResult();
                    rt.wVoucherRid = item.RowID;
                    rt.wVoucherNo = item.wVoucherRefNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wVoucherValue;
                    rt.wServiceCounterName = item.wCounterCName;
                    rt.wServiceCounterRid = item.wCounterRID;
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wCorporateCName) ? string.Empty : item.wCorporateCName; //CurrentLineGrp;
                    rt.wCurrCode = item.wVoucherCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = "HELI";
                    rt.wSeqNo = 1;
                    rt.wStatus = "I";//item.wStatus;
                    rt.wCrtDt = DateTime.Now;
                    rt.wCrtBy = base.UpdateUserRid ?? 0;
                    //rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdBy = base.UpdateUserRid ?? 0;
                    rt.wUpdDt = DateTime.Now;

                    if (CheckInServiceResult != null && CheckInServiceResult.wBookingRid > 0) {
                        rt.wBookingRid = CheckInServiceResult.wBookingRid;
                    }

                    var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    if (q > -1) {
                    } else
                        VoucherLstData.Add(rt);
                }
            }
        }

        private void LoadVocherLst(List<GeteVoucherResult> pResult) {
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;
            if (pResult != null && pResult.Count > 0) {
                foreach (GeteVoucherResult item in pResult) {
                    rt = new SeteVoucherResult();
                    rt.RowID = item.RowID;
                    rt.wBookingRid = item.wBookingRid;
                    rt.wVoucherRid = item.wVoucherRid;
                    rt.wVoucherNo = item.wVoucherNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wAmount;
                    rt.wServiceCounterName = item.wServiceCounterName;
                    rt.wServiceCounterRid = item.wServiceCounterRid;
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp;//item.wLineGrp;
                    rt.wCurrCode = item.wCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = item.wVoucherType;
                    rt.wSeqNo = item.wSeqNo;
                    rt.wStatus = item.wStatus;
                    rt.wCrtDt = item.wCrtDt;
                    rt.wCrtBy = item.wCrtBy;
                    rt.wUpdBy = item.wUpdBy;
                    rt.wUpdDt = item.wUpdDt;

                    VoucherLstData.Add(rt);
                }
            }
        }

        private void LoadBookingDetailData() {
            if (BookingResultData != null) {
                // assign values to service counter user control
                UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);

                UcStrCounterAndAccountVM.wAssistantBooker = BookingResultData.wAsstBooker;
                UcStrCounterAndAccountVM.ComboText = BookingResultData.wAsstBooker;
                UcStrCounterAndAccountVM.wAssistantBookerPhn = BookingResultData.wAssBookerTel;
                UcStrCounterAndAccountVM.IsEditMode = true;
                UCDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                UCDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UCDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UCDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UCDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                //Assign Travel Package Id
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }

                ActionCheckInServiceDtlResultData.pBookingResult.RowID = BookingResultData.RowID;
                ActionCheckInServiceDtlResultData.pBookingResult.wApprovalAgentCodeIn = BookingResultData.wApprovalAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wAssBookerTel = BookingResultData.wAssBookerTel;
                ActionCheckInServiceDtlResultData.pBookingResult.wAsstBooker = BookingResultData.wAsstBooker;
                ActionCheckInServiceDtlResultData.pBookingResult.wBookingType = BookingResultData.wBookingType;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = BookingResultData.wCancelBy;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = BookingResultData.wCancelDebitDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = BookingResultData.wCancelDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelReasonCd = BookingResultData.wCancelReasonCd;
                ActionCheckInServiceDtlResultData.pBookingResult.wOtherReason = BookingResultData.wOtherReason == null ? string.Empty : BookingResultData.wOtherReason;
                ActionCheckInServiceDtlResultData.pBookingResult.wCrtBy = BookingResultData.wCrtBy;
                ActionCheckInServiceDtlResultData.pBookingResult.wCrtDt = BookingResultData.wCrtDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitCounterRid = BookingResultData.wDebitCounterRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitCustomerRid = BookingResultData.wDebitCustomerRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitDt = BookingResultData.wDebitDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wExpDt = BookingResultData.wExpDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wGUID = BookingResultData.wGUID;
                ActionCheckInServiceDtlResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqCounterRid = BookingResultData.wReqCounterRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqCustomerRid = BookingResultData.wReqCustomerRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqDepartment = BookingResultData.wReqDepartment;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqUserRid = BookingResultData.wReqUserRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wEventCodeRid = BookingResultData.wEventCodeRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = BookingResultData.wUpdBy;
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdDt = BookingResultData.wUpdDt;
            }
        }

        private void LoadBookingDetailDataCopy(GetBookingResult tempBookingResultData) {
            if (BookingResultData != null) {
                UcStrCounterAndAccountVM.IsEditMode = true;
                BookingResultData.wDebitCounterRid = tempBookingResultData.wDebitCounterRid;
                BookingResultData.wReqCounterRid = tempBookingResultData.wReqCounterRid;
                BookingResultData.wReqAgentCodeIn = tempBookingResultData.wReqAgentCodeIn;
                BookingResultData.wDebitAgentCodeIn = tempBookingResultData.wDebitAgentCodeIn;
                BookingResultData.wAsstBooker = tempBookingResultData.wAsstBooker;
                BookingResultData.wAssBookerTel = tempBookingResultData.wAssBookerTel;
                BookingResultData.wReqCustomerRid = tempBookingResultData.wReqCustomerRid;
                BookingResultData.wReqDepartment = tempBookingResultData.wReqDepartment;
                BookingResultData.wReqUserRid = tempBookingResultData.wReqUserRid;
                BookingResultData.wDebitCustomerRid = tempBookingResultData.wDebitCustomerRid;
                BookingResultData.wApprovalAgentCodeIn = tempBookingResultData.wApprovalAgentCodeIn;
                BookingResultData.wAsstBookerEmail = tempBookingResultData.wAsstBookerEmail;
                BookingResultData.wDeptFollwedCd = tempBookingResultData.wDeptFollwedCd;
                BookingResultData.wStaffFollwedRid = tempBookingResultData.wStaffFollwedRid;
                BookingResultData.wStaffTelephone = tempBookingResultData.wStaffTelephone;
                BookingResultData.wOwnerAuthTelephone = tempBookingResultData.wOwnerAuthTelephone;
                BookingResultData.wDepositAmt = tempBookingResultData.wDepositAmt;
                BookingResultData.wEventCodeRid = tempBookingResultData.wEventCodeRid;
                BookingResultData.wTravePkgRid = tempBookingResultData.wTravePkgRid;
                // assign values to service counter user control
                UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker,
                    BookingResultData.wAssBookerTel, BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment,
                    BookingResultData.wReqUserRid, BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid,
                    BookingResultData.wStaffTelephone, BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt);

                //Assign Travel Package Id
                UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcTravelPackageVM.EventCodeLst != null && UcTravelPackageVM.EventCodeLst.Count > 0 && UcTravelPackageVM.wEventCodeRid > 0) {
                    UcTravelPackageVM.SelectedEventCode = UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }


                BookingResultData.wDebitDt = tempBookingResultData.wDebitDt;
                BookingResultData.wBookingType = tempBookingResultData.wBookingType;
                BookingResultData.wExpDt = tempBookingResultData.wExpDt;
                BookingResultData.wGUID = tempBookingResultData.wGUID;

                ActionCheckInServiceDtlResultData.pBookingResult.wApprovalAgentCodeIn = BookingResultData.wApprovalAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wAssBookerTel = BookingResultData.wAssBookerTel;
                ActionCheckInServiceDtlResultData.pBookingResult.wAsstBooker = BookingResultData.wAsstBooker;
                ActionCheckInServiceDtlResultData.pBookingResult.wBookingType = BookingResultData.wBookingType;
                //ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = BookingResultData.wCancelBy;
                //ActionCheckInServiceDtlResultData.pBookingResult.wCancelDebitDt = BookingResultData.wCancelDebitDt;
                //ActionCheckInServiceDtlResultData.pBookingResult.wCancelDt = BookingResultData.wCancelDt;
                //ActionCheckInServiceDtlResultData.pBookingResult.wCancelReasonCd = BookingResultData.wCancelReasonCd;
                ActionCheckInServiceDtlResultData.pBookingResult.wOtherReason = BookingResultData.wOtherReason == null ? string.Empty : BookingResultData.wOtherReason;
                //ActionCheckInServiceDtlResultData.pBookingResult.wCrtBy = BookingResultData.wCrtBy;
                //ActionCheckInServiceDtlResultData.pBookingResult.wCrtDt = BookingResultData.wCrtDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitCounterRid = BookingResultData.wDebitCounterRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitCustomerRid = BookingResultData.wDebitCustomerRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wDebitDt = BookingResultData.wDebitDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wExpDt = BookingResultData.wExpDt;
                ActionCheckInServiceDtlResultData.pBookingResult.wGUID = BookingResultData.wGUID;
                ActionCheckInServiceDtlResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqCounterRid = BookingResultData.wReqCounterRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqCustomerRid = BookingResultData.wReqCustomerRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqDepartment = BookingResultData.wReqDepartment;
                ActionCheckInServiceDtlResultData.pBookingResult.wReqUserRid = BookingResultData.wReqUserRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wTravePkgRid = BookingResultData.wTravePkgRid;
                ActionCheckInServiceDtlResultData.pBookingResult.wEventCodeRid = BookingResultData.wEventCodeRid;
                //ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = BookingResultData.wUpdBy;
                //ActionCheckInServiceDtlResultData.pBookingResult.wUpdDt = BookingResultData.wUpdDt;
            }
        }

        private void LoadAirTicketBookingDetailData(GetCheckInServiceResult BookingAirTicketResultData) {
            if (BookingAirTicketResultData != null && ParamIn != null) {
                ActionCheckInServiceDtlResultData.pBookingResult.RowID = (ParamIn.bData as GetCheckInServiceResult).RowID;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid = (ParamIn.bData as GetCheckInServiceResult).wBookingRid;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = BookingAirTicketResultData.wStatusCode;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wReceiptNo = BookingAirTicketResultData.wReceiptNo;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wOrderNo = BookingAirTicketResultData.wOrderNo;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode = BookingAirTicketResultData.wCurrCode;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wRemark = BookingAirTicketResultData.wRemark;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wRelatedOrderNo = RelatedOrderNo = BookingAirTicketResultData.wRelatedOrderNo;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartAirport = DepartAirport = BookingAirTicketResultData.wDepartAirport;
                if (DepartAirport != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDepartAirport = AirportLst.Where(dl => dl.Key == DepartAirport).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDestination = Destination = BookingAirTicketResultData.wDestination;
                if (Destination != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDestination = AirportLst.Where(dl => dl.Key == Destination).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wFlightNo = FlightNo = BookingAirTicketResultData.wFlightNo;
                //UcArrivalDt.wDate = BookingAirTicketResultData.wArrivalDt;
                //UcArrivalDt.wTime = BookingAirTicketResultData.wArrivalDt;
                //UcDepartDt.wDate = BookingAirTicketResultData.wDepartDt;
                //UcDepartDt.wTime = BookingAirTicketResultData.wDepartDt;

                //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalDt = UcArrivalDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcArrivalDt.wDateTime;
                //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartDt = UcDepartDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcDepartDt.wDateTime;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalDt = CheckInServiceResult.wArrivalDt;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartDt = CheckInServiceResult.wDepartDt;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wPassengerName = BookingAirTicketResultData.wPassengerName;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wVIPRoom = BookingAirTicketResultData.wVIPRoom;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wVIPRoomPrice = BookingAirTicketResultData.wVIPRoomPrice;
                UnitPrice = BookingAirTicketResultData.wUnitPrice;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wSeatRequest = BookingAirTicketResultData.wSeatRequest;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wAdditionalFee = BookingAirTicketResultData.wAdditionalFee;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCheckInRemarks = BookingAirTicketResultData.wCheckInRemarks;
                Quantity = Convert.ToInt32(BookingAirTicketResultData.wQuantity);
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalTimeToG15nG16 = BookingAirTicketResultData.wArrivalTimeToG15nG16;
                PassangerPhoneNo = BookingAirTicketResultData.wPassengerPhoneTel;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wSupplier = BookingAirTicketResultData.wSupplier;
                if (BookingAirTicketResultData.wSupplier.ToString() != null && SupplierLst != null && SupplierLst.Count > 0) {
                    SelectedSupplier = SupplierLst.Where(dl => dl.Key == BookingAirTicketResultData.wSupplier.ToString()).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wNoOfBaggage = BookingAirTicketResultData.wNoOfBaggage;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCost = BookingAirTicketResultData.wCost;
                //if (BookingAirTicketResultData.wArrivalTimeToG15nG16 != null && BookingAirTicketResultData.wArrivalTimeToG15nG16 > DateTime.MinValue) {
                //    UcArrivalG15G16DtVM.wDate = BookingAirTicketResultData.wArrivalTimeToG15nG16;
                //    UcArrivalG15G16DtVM.wTime = BookingAirTicketResultData.wArrivalTimeToG15nG16;
                //}
                if (BookingAirTicketResultData.wBookDt != null && BookingAirTicketResultData.wBookDt > DateTime.MinValue) {
                    UcDepDateVM.wDate = BookingAirTicketResultData.wBookDt;
                    UcDepDateVM.wTime = BookingAirTicketResultData.wBookDt;
                }
                TotalAmount = BookingAirTicketResultData.wTotalAmt;
                TicketNo = "C" + BookingAirTicketResultData.wBookingRid.ToString();
                UCDebitDateVM.UcUpdatedbyVM.wUpdByCName = (ParamIn.bData as GetCheckInServiceResult).wUpdByCName;
                UCDebitDateVM.UcUpdatedbyVM.wUpdDt = (ParamIn.bData as GetCheckInServiceResult).wUpdDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreateDate = (ParamIn.bData as GetCheckInServiceResult).wCrtDt;
                UCDebitDateVM.UcUpdatedbyVM.wCreatedByCName = (ParamIn.bData as GetCheckInServiceResult).wCreatedByCName;
                UCDebitDateVM.UcUpdatedbyVM.IsShow = true;
                UCDebitDateVM.wCancelDate = BookingAirTicketResultData.wCancelDt == null ? DateTime.Now : BookingAirTicketResultData.wCancelDt;
                UCDebitDateVM.wCancelDebitDate = BookingAirTicketResultData.wCancelDt == null ? DateTime.Now : BookingAirTicketResultData.wCancelDt;
                UCDebitDateVM.wCancelReason = BookingAirTicketResultData.wCancelReasonCd;
            }
        }

        private void LoadAirTicketBookingDetailDataCopy(GetCheckInServiceResult tempBookingAirTicketResultData) {
            if (tempBookingAirTicketResultData != null && ParamIn != null) {
                ActionCheckInServiceDtlResultData.pBookingResult.RowID = (ParamIn.bData as GetCheckInServiceResult).RowID;
                //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid = (ParamIn.bData as GetCheckInServiceResult).wBookingRid;
                //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = tempBookingAirTicketResultData.wStatusCode;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wReceiptNo = tempBookingAirTicketResultData.wReceiptNo;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wOrderNo = tempBookingAirTicketResultData.wOrderNo;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode = tempBookingAirTicketResultData.wCurrCode;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wRemark = tempBookingAirTicketResultData.wRemark;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wRelatedOrderNo = RelatedOrderNo = tempBookingAirTicketResultData.wRelatedOrderNo;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartAirport = DepartAirport = tempBookingAirTicketResultData.wDepartAirport;
                if (DepartAirport != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDepartAirport = AirportLst.Where(dl => dl.Key == DepartAirport).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDestination = Destination = tempBookingAirTicketResultData.wDestination;
                if (Destination != null && AirportLst != null && AirportLst.Count > 0) {
                    SelectedDestination = AirportLst.Where(dl => dl.Key == Destination).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wFlightNo = FlightNo = tempBookingAirTicketResultData.wFlightNo;
                //UcArrivalDt.wDate = tempBookingAirTicketResultData.wArrivalDt;
                //UcArrivalDt.wTime = tempBookingAirTicketResultData.wArrivalDt;
                //UcDepartDt.wDate = tempBookingAirTicketResultData.wDepartDt;
                //UcDepartDt.wTime = tempBookingAirTicketResultData.wDepartDt;

                //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalDt = UcArrivalDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcArrivalDt.wDateTime;
                //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartDt = UcDepartDt.wDateTime == null ? DateTime.MinValue : (DateTime)UcDepartDt.wDateTime;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalDt = CheckInServiceResult.wArrivalDt;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wDepartDt = CheckInServiceResult.wDepartDt;

                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wPassengerName = tempBookingAirTicketResultData.wPassengerName;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wVIPRoom = tempBookingAirTicketResultData.wVIPRoom;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wVIPRoomPrice = tempBookingAirTicketResultData.wVIPRoomPrice;
                UnitPrice = tempBookingAirTicketResultData.wUnitPrice;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wSeatRequest = tempBookingAirTicketResultData.wSeatRequest;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wAdditionalFee = tempBookingAirTicketResultData.wAdditionalFee;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCheckInRemarks = tempBookingAirTicketResultData.wCheckInRemarks;
                Quantity = Convert.ToInt32(tempBookingAirTicketResultData.wQuantity);
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wArrivalTimeToG15nG16 = tempBookingAirTicketResultData.wArrivalTimeToG15nG16;
                PassangerPhoneNo = tempBookingAirTicketResultData.wPassengerPhoneTel;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wSupplier = tempBookingAirTicketResultData.wSupplier;
                if (tempBookingAirTicketResultData.wSupplier.ToString() != null && SupplierLst != null && SupplierLst.Count > 0) {
                    SelectedSupplier = SupplierLst.Where(dl => dl.Key == tempBookingAirTicketResultData.wSupplier.ToString()).FirstOrDefault();
                }
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wNoOfBaggage = tempBookingAirTicketResultData.wNoOfBaggage;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCost = tempBookingAirTicketResultData.wCost;
                //if (tempBookingAirTicketResultData.wArrivalTimeToG15nG16 != null && tempBookingAirTicketResultData.wArrivalTimeToG15nG16 > DateTime.MinValue) {
                //    UcArrivalG15G16DtVM.wDate = tempBookingAirTicketResultData.wArrivalTimeToG15nG16;
                //    UcArrivalG15G16DtVM.wTime = tempBookingAirTicketResultData.wArrivalTimeToG15nG16;
                //}
                if (tempBookingAirTicketResultData.wBookDt != null && tempBookingAirTicketResultData.wBookDt > DateTime.MinValue) {
                    UcDepDateVM.wDate = tempBookingAirTicketResultData.wBookDt;
                    UcDepDateVM.wTime = tempBookingAirTicketResultData.wBookDt;
                }
                TotalAmount = tempBookingAirTicketResultData.wTotalAmt;
            }
        }

        private async void LoadPersonDetails(long wBookingRid) {
            if (wBookingRid > 0) {
                var _clientList = await __repository.GetPassengerDetailsIdAsync(new BookingService.GetPassengerDetailsByBookingIdRt() { pBookingRid = wBookingRid, pwType = PASSENGER_TYPE.CHECKIN_SERVICE, pwLangCd = LoginInfo.wUsrSysLang });


                if (_clientList.msg.Equals("OK") && _clientList.wRecordCount > 0) {
                    GetPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingId_BookingResult>(_clientList.wLst);
                    this.SetPersonDetails();
                }
            }
        }

        private void SetPersonDetails() {
            if (GetPassengerDetailsByBookingIdResult?.Any() == true) {
                List<SetPassengerDetailsResult> _setPassengerDetailsLst = new List<SetPassengerDetailsResult>();
                foreach (GetPassengerDetailsByBookingId_BookingResult result in GetPassengerDetailsByBookingIdResult) {
                    SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                    _setPassengerDetailsResult = new SetPassengerDetailsResult();
                    _setPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                    _setPassengerDetailsResult.wBookingRid = result.wBookingRid;
                    _setPassengerDetailsResult.RowID = result.RowId;
                    _setPassengerDetailsResult.wPersonRid = result.wPersonRid;
                    _setPassengerDetailsResult.wPersonTravelDocRid = result.wPersonTravelDocRid;
                    _setPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                    _setPassengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                    _setPassengerDetailsResult.wStatus = result.wStatus;
                    _setPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                    _setPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                    _setPassengerDetailsResult.wDestination = result.wDestination;
                    _setPassengerDetailsResult.wRemark = result.wRemark;
                    _setPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                    _setPassengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                    _setPassengerDetailsResult.wAirlineId = result.wAirlineId;
                    _setPassengerDetailsResult.wPrivatePlaneBookingId = 0;
                    //_setPassengerDetailsResult.wRequesterAcc = 0;
                    _setPassengerDetailsResult.wClientBookingId = 0;
                    _setPassengerDetailsResult.wUpdBy = result.wUpdBy;
                    _setPassengerDetailsResult.wUpdDt = result.wUpdDt;
                    _setPassengerDetailsResult.wCrtBy = result.wCrtBy;
                    _setPassengerDetailsResult.wCrtDt = result.wCrtDt;
                    _setPassengerDetailsResult.wType = result.wType;
                    _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                    _setPassengerDetailsResult.wRefRid = result.wRefRid;
                    _setPassengerDetailsResult.wRequesterAcc = result.wRequesterAcc;
                    _setPassengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                    _setPassengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                    _setPassengerDetailsResult.wIsWaiting = 'N';
                    _setPassengerDetailsResult.wRouteRid = -1;
                    _setPassengerDetailsResult.wOrderNo = string.Empty;
                    //如果大单状态是 完成  小单的状态 也要变为 完成
                    _setPassengerDetailsResult.wPassengerBookingStatus = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus == "C" ? "C" : result.wPassengerBookingStatus;
                    _setPassengerDetailsLst.Add(_setPassengerDetailsResult);
                }
                ActionCheckInServiceDtlResultData.pSetPassengerDetailsResult = _setPassengerDetailsLst.ToArray();
            }
        }

        private void LoadAdditioalExpensesDetails(long wBookingRid) {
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

                            tmpAdditionalExpenseInfo.wDebitDate = DateTime.Now;

                            tmpAdditionalExpenseInfo.wDebitServiceCounter = result.wDebitServiceCounter;
                            tmpAdditionalExpenseInfo.wDebitAccount = result.wDebitAccount;
                            tmpAdditionalExpenseInfo.wDebitClient = result.wDebitClient;

                            tmpAdditionalExpenseInfo.PaymentMethodName = result.PaymentMethodName;
                            tmpAdditionalExpenseInfo.wExpenseTypeName = result.wExpenseTypeName;
                            tmpAdditionalExpenseInfo.wExpenseSubtypeName = result.wExpenseSubtypeName;
                            tmpAdditionalExpenseInfo.wStatusName = result.wStatusName;

                            tmpAdditionalExpenseInfo.wTotalAmt = result.wTotalAmt;
                            tmpAdditionalExpenseInfo.wOrderNo = result.wOrderNo;
                            tmpAdditionalExpenseInfo.wBookingId = result.wBookingRid;
                            tmpAdditionalExpenseInfo.wIsUseBlackCard = result.wIsUseBlackCard;
                            tmpAdditionalExpenseInfo.wCost = result.wCost;
                            tmpAdditionalExpenseInfo.wCrtBy = result.wCrtBy;
                            tmpAdditionalExpenseInfo.wCrtDt = result.wCrtDt;
                            tmpAdditionalExpenseInfo.wCurrcode = result.wCurrcode;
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
                            tmpAdditionalExpenseInfo.wSpaRid = Convert.ToInt64(result.wSpaRid == null ? -1 : result.wSpaRid);
                            tmpAdditionalExpenseInfo.wRestaurantRid = Convert.ToInt64(result.wRestaurantRid == null ? -1 : result.wRestaurantRid);
                            tmpAdditionalExpenseInfo.wOtherReason = (result.wOtherReason == null ? string.Empty : result.wOtherReason);
                            tmpAdditionalExpenseInfo.wTravelAgencyRid = Convert.ToInt64(result.wTravelAgencyRid == null ? -1 : result.wTravelAgencyRid);
                            if (result.wBookingStatus == "CL" || result.wBookingStatus == "R" || result.wBookingStatus == "RF") {
                                tmpAdditionalExpenseInfo.wCancelReason = result.wCancelReasonCd;
                                tmpAdditionalExpenseInfo.wCancelDt = result.wCancelDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDt);
                                tmpAdditionalExpenseInfo.wCancelDebitDt = result.wCancelDebitDt == null ? DateTime.MinValue : Convert.ToDateTime(result.wCancelDebitDt);

                            }

                            tmpAdditionalExpenseInfo.wRefNo = result.wRefNo;
                            tmpAdditionalExpenseInfo.wBookingRefRid = result.wBookingRefRid;
                            if (result.wBookingRefRid > 0) {
                                tmpAdditionalExpenseInfo.pAdditionalExpensesServiceCounter = GetAdditionalExpenseServiceCounterDetails(result.wBookingRefRid);
                            }

                            //if (UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(obj => obj.Key == UcStrCounterAndAccountVM.wDebitStrCounter) != null) {
                            //    tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.ServiceCountLst.FirstOrDefault(obj => obj.Key == UcStrCounterAndAccountVM.wDebitStrCounter).Title;
                            //}
                            tmpAdditionalExpenseInfo.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;

                            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = tmpAdditionalExpenseInfo.wBookingRefRid });
                            if (_eVoucherLst != null && _eVoucherLst.wLst != null) {
                                List<VoucherDetails> additionalExpVoucherLst = new List<VoucherDetails>();
                                VoucherDetails _vd;
                                foreach (GeteVoucherResult item in _eVoucherLst.wLst) {
                                    _vd = new VoucherDetails();
                                    _vd.RowID = item.RowID;
                                    _vd.wBookingRid = item.wBookingRid;
                                    _vd.wVoucherRid = item.wVoucherRid;
                                    _vd.wVoucherNo = item.wVoucherNo;
                                    _vd.wVoucherType = item.wVoucherType;
                                    _vd.wAmount = item.wAmount;
                                    _vd.wServiceCounterName = item.wServiceCounterName;
                                    _vd.wServiceCounterRid = item.wServiceCounterRid;
                                    _vd.wLineGrp = item.wLineGrp;
                                    _vd.wCurrCode = item.wCurrCode;
                                    _vd.wRemark = item.wRemark;
                                    _vd.wTicketType = item.wVoucherType;
                                    _vd.wSeqNo = item.wSeqNo;
                                    _vd.wStatus = item.wStatus;
                                    _vd.wCrtDt = item.wCrtDt;
                                    _vd.wCrtBy = item.wCrtBy;
                                    _vd.wUpdBy = item.wUpdBy;
                                    _vd.wUpdDt = item.wUpdDt;
                                    additionalExpVoucherLst.Add(_vd);
                                }
                                tmpAdditionalExpenseInfo.pVoucherList = additionalExpVoucherLst;
                            }
                            tmpAdditionalExpenseLst.Add(tmpAdditionalExpenseInfo);
                        }
                        if (tmpAdditionalExpenseLst != null && tmpAdditionalExpenseLst.Count > 0) {
                            ucAdditionalExpensesLstVM.AdditionalExpensesList = tmpAdditionalExpenseLst;
                        }
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(ParamIn.bActionType.ToString(), " " + ex.Message)));
            } finally {
                IsBusy = false;
            }
        }


        #endregion

        #region Close Command

        private SetBookingResult __setBookingResultOldData { get; set; }
        private GetCheckInServiceResult __setCheckInServiceOldData { get; set; }
        private SetTicketCollectionResult __setTicketCollectionOldData { get; set; }
        private ObservableCollection<SeteVoucherResult> __setVoucherResultOldList { get; set; }

        public override bool Before_CloseCommand() {
            return base.Before_CloseCommand();
        }

        private void KeepOldValues() {
            __setCheckInServiceOldData = (GetCheckInServiceResult)RollsMary.Share.Utils.CloneObject(ActionCheckInServiceDtlResultData.pGetCheckInServiceResult);
            __setCheckInServiceOldData.wBookingStatus = ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus;
            __setCheckInServiceOldData.wTotalAmt = TotalAmount.GetValueOrDefault();
            __setCheckInServiceOldData.wPaymentMethod = PaymentMethod;
            __setBookingResultOldData = (SetBookingResult)RollsMary.Share.Utils.CloneObject(ActionCheckInServiceDtlResultData.pBookingResult);
            __setBookingResultOldData.wTravePkgRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            __setTicketCollectionOldData = (SetTicketCollectionResult)RollsMary.Share.Utils.CloneObject(ActionCheckInServiceDtlResultData.pTicketCollectionResult);
            UcStrCounterAndAccountVM.SetOldObject();
        }

        private bool CompareCheckInServiceBookingChanges() {
            if (__setCheckInServiceOldData.wOrderNo != ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wOrderNo)
                return true;
            else if (__setCheckInServiceOldData.wBookDt != ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookDt)
                return true;
            else if (__setCheckInServiceOldData.wExpAmt != ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wExpAmt)
                return true;
            else if (__setCheckInServiceOldData.wTotalAmt != TotalAmount.GetValueOrDefault())
                return true;
            else if (__setCheckInServiceOldData.wRemark != ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wRemark)
                return true;
            else if (__setCheckInServiceOldData.wPaymentMethod != PaymentMethod)
                return true;
            else if (__setCheckInServiceOldData.wCurrCode != ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCurrCode)
                return true;
            else if (!string.IsNullOrWhiteSpace(ReceiptNo) && __setCheckInServiceOldData.wReceiptNo != ReceiptNo)
                return true;
            else if (__setCheckInServiceOldData.wBookingStatus != ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus)
                return true;
            else if (CompareVoucherChanges())
                return true;
            return false;
        }

        private bool CompareTicketCollectionChanges() {
            if (__setTicketCollectionOldData.wCollRemark != null && __setTicketCollectionOldData.wCollRemark != ActionCheckInServiceDtlResultData.pTicketCollectionResult.wCollRemark)
                return true;
            else if (__setTicketCollectionOldData.wIsCollected != ActionCheckInServiceDtlResultData.pTicketCollectionResult.wIsCollected)
                return true;
            else if (__setTicketCollectionOldData.wTicCollPoint != null && __setTicketCollectionOldData.wTicCollPoint != ActionCheckInServiceDtlResultData.pTicketCollectionResult.wTicCollPoint)
                return true;
            return false;
        }

        private bool CompareBookingChanges() {
            long _travelPckRid = (string.IsNullOrWhiteSpace(UcTravelPackageVM.wTravePkgRid) || !UcTravelPackageVM.IsUseTravelPackage) ? -1 : Convert.ToInt64(UcTravelPackageVM.wTravePkgRid);
            if (__setBookingResultOldData.wTravePkgRid != _travelPckRid)
                return true;
            else if (__setBookingResultOldData.wCancelReasonCd != UCDebitDateVM.wCancelReason)
                return true;
            else if (__setBookingResultOldData.wOtherReason != UCDebitDateVM.wOtherReason)
                return true;

            return false;
        }

        private bool CompareVoucherChanges() {
            if (__setVoucherResultOldList != null && VoucherLstData != null && __setVoucherResultOldList.Count != VoucherLstData.Count)
                return true;
            else {
                if (RemoveVoucherLstData != null && RemoveVoucherLstData.Count > 0)
                    return true;
            }
            return false;
        }

        #endregion

        #region Related Document
        private UcDocumentLstViewModel __ucDocumentLstViewModel;
        public UcDocumentLstViewModel UcDocumentLstViewModel {
            get {
                if (__ucDocumentLstViewModel == null) {
                    __ucDocumentLstViewModel = new UcDocumentLstViewModel(new Share.Service.ShareRepository());
                    __ucDocumentLstViewModel.PropertyChanged += __ucDocumentLstViewModel_PropertyChanged;
                }

                return __ucDocumentLstViewModel;
            }
        }

        private void __ucDocumentLstViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDocumentLstViewModel" + "_" + e.PropertyName);
        }

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;
        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get { return __getDocumentByRefTableRt ?? (__getDocumentByRefTableRt = UcDocumentLstViewModel.GetDocumentByRefTableRt); }
        }
        #endregion

        #region Print Receipt
        protected override long? BookingRefRid => this.CheckInServiceResult?.wBookingRid;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.CheckInServiceResult.wCreatedByCName,
                ReceitNo = this.CheckInServiceResult.wReferenceNumber,//發票單號為eBooking.wRefNo
                CurrencyType = this.CheckInServiceResult.wCurrCode,
                PayMethod = this.PaymentMethodLst.FirstOrDefault(item => item.Key == this.PaymentMethod)?.Title?.Replace($"{this.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.CheckInServiceResult.wReferenceNumber,
                        BookingType = Lang.typeCHECK_IN_SERVICE_Core,
                        UnitPrice = this.TotalAmount,
                        Quantity = 1,
                        DebitDate = this.UCDebitDateVM.wDebitDate,
                        Contents = new BookingCheckInInfo[] {
                            new BookingCheckInInfo {
                                BookerName =this.GetPassengerDetailsByBookingIdResult?.Any() == true ? string.Join("，", this.GetPassengerDetailsByBookingIdResult?.Select(item=> item.wCName)) : null,
                                FlightNo = this.FlightNo,
                                DeptName = DepartmentLst.OptionsForRealDept.FirstOrDefault(item => item.Key == this.CheckInServiceResult.wReqDepartment)?.Title,
                                DateTime = this.CheckInServiceResult.wDepartDt
                            }
                        }
                    }
                }
            };
        }
        #endregion

        #region CopyOder

        private Visibility _isShowCopy = Visibility.Hidden;
        public Visibility IsShowCopy {
            get { return _isShowCopy; }
            set { Set(() => IsShowCopy, ref _isShowCopy, value); }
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

        private void CopyOrderData(Object pRecord) {
            if (ActionCheckInServiceDtlResultData.pBookingResult == null || ActionCheckInServiceDtlResultData.pBookingResult.RowID <= 0 || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult == null || ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingRid <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_SaveBookingDetailsFirst, string.Concat(Lang.wCheckInService)));
                return;
            }

            Before_CloseCommand();
            base.Run_CloseCommand();

            ModelBase _param = new ModelBase() { bData = ParamIn.bData, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGCHECKINLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(BookingCheckInDtlView), string.Empty, _param, true, _param.bActionType);
        }

        #endregion


        #region delete Command
        public override void Run_DelCommand() {
            try {
                GetCheckInServiceResult result = CheckInServiceResult;
                ActionCheckInServiceRt _rt = new ActionCheckInServiceRt();
                ActionCheckInServiceDtlResultData = new ActionCheckInServiceRt();
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult = new GetCheckInServiceResult();
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                SetCheckInServiceDetails(result);
                SetCheckInServiceActivityLogForDelete(result);
                LoadVoucher(result.wBookingRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionCheckInServiceDtlResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wCrtDt = DateTime.Now;  //TO DO
                _rt = ActionCheckInServiceDtlResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;

                ActionCheckInServiceRp _rp = __repository.ActionCheckInService(_rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service  Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }

        private void SetCheckInServiceDetails(GetCheckInServiceResult result) {
            if (result != null) {
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.RowID = result.RowID;
                if (result.wStatusCode == "C")
                    ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "R";
                else
                    ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wBookingStatus = "CL";
                //ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wUpdDt = DateTime.Now;
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wVIPRoom = 'N';
                ActionCheckInServiceDtlResultData.pGetCheckInServiceResult.wStatus = 'T';
                ActionCheckInServiceDtlResultData.pBookingResult = new SetBookingResult();
                ActionCheckInServiceDtlResultData.pBookingResult.RowID = result.wBookingRid;
                //ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                ActionCheckInServiceDtlResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                ActionCheckInServiceDtlResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
            }
        }

        private void SetCheckInServiceActivityLogForDelete(GetCheckInServiceResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "CheckIn_Service_Category" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("Check-In Service")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "Check-In";
            }
        }
        #endregion

        #region Set default value
        public void SetDefualtValue(ActionCheckInServiceRt rt) {
            if (rt.pGetCheckInServiceResult.wBookingStatus == null || rt.pGetCheckInServiceResult.wBookingStatus == "P") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment = rt.pBookingResult.wReqDepartment ?? "") == "" ? "-1" : rt.pBookingResult.wReqDepartment;
                rt.pGetCheckInServiceResult.wPaymentMethod = (rt.pGetCheckInServiceResult.wPaymentMethod = rt.pGetCheckInServiceResult.wPaymentMethod ?? "DA") == "" ? "DA" : rt.pGetCheckInServiceResult.wPaymentMethod;
                rt.pGetCheckInServiceResult.wArrivalDt = rt.pGetCheckInServiceResult.wArrivalDt.ToString("yyyy-MM-dd") == "0001-01-01" ? DateTime.Now : rt.pGetCheckInServiceResult.wArrivalDt;
                //rt.pGetCheckInServiceResult.wOrderNo = string.IsNullOrEmpty(rt.pGetCheckInServiceResult.wOrderNo) ? "0" : rt.pGetCheckInServiceResult.wOrderNo;
                rt.pGetCheckInServiceResult.wRelatedOrderNo = string.IsNullOrEmpty(rt.pGetCheckInServiceResult.wRelatedOrderNo) ? "0" : rt.pGetCheckInServiceResult.wRelatedOrderNo;
            }
        }
        #endregion

        private void __UcStrCounterAndAccountVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    TaskSheetLstRt.pRelateAgentCodeIn = __UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }
        }
        #region ControlEnable
        private bool __isucCounterEnable = true;
        public bool IsucCounterEnable {
            get { return this.__isucCounterEnable; }
            set {
                Set(() => IsucCounterEnable, ref __isucCounterEnable, value);
            }
        }
        private bool __isBookingEnable = true;
        public bool IsBookingEnable {
            get { return this.__isBookingEnable; }
            set {
                Set(() => IsBookingEnable, ref __isBookingEnable, value);
            }
        }

        private bool __isClientEnable = true;
        public bool IsClientEnable {
            get { return this.__isClientEnable; }
            set {
                Set(() => IsClientEnable, ref __isClientEnable, value);
            }
        }
        private bool __isVoucherEnable = true;
        public bool IsVoucherEnable {
            get { return this.__isVoucherEnable; }
            set {
                Set(() => IsVoucherEnable, ref __isVoucherEnable, value);
            }
        }
        private bool __isAdditionalEnable = false;
        public bool IsAdditionalEnable {
            get { return this.__isAdditionalEnable; }
            set {
                Set(() => IsAdditionalEnable, ref __isAdditionalEnable, value);
            }
        }
        private bool __isRelatedDocumentEnable = true;
        public bool IsRelatedDocumentEnable {
            get { return this.__isRelatedDocumentEnable; }
            set {
                Set(() => IsRelatedDocumentEnable, ref __isRelatedDocumentEnable, value);
            }
        }
        #endregion
    }
}
