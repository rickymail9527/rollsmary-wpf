using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel.UserControls;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Booking.ViewModel {
    /// <summary>
    /// 
    /// </summary>
    public class AdditionalExpenesDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucStrCounterAndAccountVM != null) {
                __ucStrCounterAndAccountVM.Cleanup();
            }
            if (__ucDebitDateVM != null) {
                __ucDebitDateVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AdditionalExpenesDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IBookingRepository __repository;
        #endregion private properties

        public AdditionalExpenesDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        private UcStrCounterAndAccountViewModel __ucStrCounterAndAccountVM;
        public UcStrCounterAndAccountViewModel UcStrCounterAndAccountVM {
            get {
                //Load when using control
                if (__ucStrCounterAndAccountVM == null) {
                    __ucStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(true, false);
                }
                return __ucStrCounterAndAccountVM;
            }
        }

        private UcDebitDateViewModel __ucDebitDateVM;
        public UcDebitDateViewModel UcDebitDateVM {
            get {
                //Load when using control
                if (__ucDebitDateVM == null) {
                    __ucDebitDateVM = new UcDebitDateViewModel();
                }
                return __ucDebitDateVM;
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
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

        private ObservableCollection<Option> __expenseTypeLst;
        public ObservableCollection<Option> ExpenseTypeLst {
            get { return this.__expenseTypeLst; }
            set {
                Set(() => ExpenseTypeLst, ref __expenseTypeLst, value);
            }
        }

        private ObservableCollection<Option> __expenseSubTypeLst;
        public ObservableCollection<Option> ExpenseSubTypeLst {
            get { return this.__expenseSubTypeLst; }
            set {
                Set(() => ExpenseSubTypeLst, ref __expenseSubTypeLst, value);
            }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return __createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }

        private string __expenseStatusId;
        public string ExpenseStatusId {
            get { return __expenseStatusId; }
            set {
                Set(() => ExpenseStatusId, ref __expenseStatusId, value);
                if (!string.IsNullOrEmpty(__expenseStatusId) && StatusLst != null && StatusLst.Count > 1 && StatusLst.Where(objStatus => objStatus.Key.Equals(__expenseStatusId)).FirstOrDefault() != null) {
                    ExpenseStatusName = StatusLst.Where(objStatus => objStatus.Key.Equals(__expenseStatusId)).FirstOrDefault().Title;
                } else {
                    ExpenseStatusName = string.Empty;
                }
            }
        }

        private string __expenseStatusName;
        public string ExpenseStatusName {
            get { return __expenseStatusName; }
            set {
                Set(() => ExpenseStatusName, ref __expenseStatusName, value);
            }
        }

        private Int64 __expenseTypeId;
        public Int64 ExpenseTypeId {
            get { return __expenseTypeId; }
            set {
                Set(() => ExpenseTypeId, ref __expenseTypeId, value);
                if (__expenseTypeId > 0 && ExpenseTypeLst != null && ExpenseTypeLst.Count > 0) {
                    if (ExpenseTypeLst.Where(objExpenseType => objExpenseType.Key.Equals(__expenseTypeId.ToString())).FirstOrDefault() != null) {
                        ExpenseTypeName = ExpenseTypeLst.Where(objExpenseType => objExpenseType.Key.Equals(__expenseTypeId.ToString())).FirstOrDefault().Title;
                    } else {
                        ExpenseTypeName = string.Empty;
                    }
                }
                LoadExpenseSubType(__expenseTypeId);
            }
        }

        private string __expenseTypeName;
        public string ExpenseTypeName {
            get { return __expenseTypeName; }
            set {
                Set(() => ExpenseTypeName, ref __expenseTypeName, value);
            }
        }

        private Int64 __expenseSubTypeId;
        public Int64 ExpenseSubTypeId {
            get { return __expenseSubTypeId; }
            set {
                Set(() => ExpenseSubTypeId, ref __expenseSubTypeId, value);
                if (__expenseSubTypeId > 0 && ExpenseSubTypeLst != null && ExpenseSubTypeLst.Count > 0) {
                    if (ExpenseSubTypeLst.Where(objExpenseSubType => objExpenseSubType.Key.Equals(__expenseSubTypeId.ToString())).FirstOrDefault() != null) {
                        ExpenseSubTypeName = ExpenseSubTypeLst.Where(objExpenseSubType => objExpenseSubType.Key.Equals(__expenseSubTypeId.ToString())).FirstOrDefault().Title;
                    } else {
                        ExpenseSubTypeName = string.Empty;
                    }
                }
            }
        }

        private string __expenseSubTypeName;
        public string ExpenseSubTypeName {
            get { return __expenseSubTypeName; }
            set {
                Set(() => ExpenseSubTypeName, ref __expenseSubTypeName, value);
            }
        }

        private string __paymentMethod;
        public string PaymentMethod {
            get { return __paymentMethod; }
            set {
                Set(() => PaymentMethod, ref __paymentMethod, value);
                if (!string.IsNullOrEmpty(__paymentMethod) && !string.IsNullOrEmpty(__paymentMethod.Trim()) && PaymentMethodLst != null && PaymentMethodLst.Count > 0) {
                    if (PaymentMethodLst.Where(objPaymentMethod => objPaymentMethod.Key.Equals(__paymentMethod)).FirstOrDefault() != null) {
                        PaymentMethodName = PaymentMethodLst.Where(objPaymentMethod => objPaymentMethod.Key.Equals(__paymentMethod)).FirstOrDefault().Title;
                    }
                }
            }
        }

        private string __paymentMethodName;
        public string PaymentMethodName {
            get { return __paymentMethodName; }
            set {
                Set(() => PaymentMethodName, ref __paymentMethodName, value);
            }
        }

        private ActionBookingHeliRt __actionBookingHelicopterResultData;
        public ActionBookingHeliRt ActionBookingHelicopterResultData {
            get { return __actionBookingHelicopterResultData; }
            set {
                Set(() => ActionBookingHelicopterResultData, ref __actionBookingHelicopterResultData, value);
            }
        }

        private ActionBookingAirTicketResult __actionBookingAirTicketResultData;
        public ActionBookingAirTicketResult ActionBookingAirTicketResultData {
            get { return __actionBookingAirTicketResultData; }
            set {
                Set(() => ActionBookingAirTicketResultData, ref __actionBookingAirTicketResultData, value);
            }
        }

        private AdditionalExpensesResult __additionalExpensesResultData;
        public AdditionalExpensesResult AdditionalExpensesResultData {
            get { return __additionalExpensesResultData; }
            set {
                Set(() => AdditionalExpensesResultData, ref __additionalExpensesResultData, value);
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADDITIONALEXPENSESDTL;
            ModuleTitle = "ADDITIONALEXPENSESDTL";
            TitleName = Lang.typeADDITIONALEXPENSESDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            ActionBookingHelicopterResultData = new ActionBookingHeliRt();
            ActionBookingHelicopterResultData.pBookingResult = new SetBookingResult();
            ActionBookingHelicopterResultData.pBookingHeliResult = new GetBookingHeliResult();
            AdditionalExpensesResultData = new AdditionalExpensesResult();
            AdditionalExpensesResultData.SetAdditionalExpenses = new SetAdditionalExpensesResult();

            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadData()));

            UcDebitDateVM.IsEnable = false;
            CreatedBy = LoginInfo.wUserId;

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                //Set_CommandEnable(CommandLst.ResetCommand, true);
                IsEnable = true;
                if (ParamIn.bData as ActionBookingHeliRt != null) {
                    ActionBookingHelicopterResultData = (ParamIn.bData as ActionBookingHeliRt);

                    //Bind Service counter and Debit Date
                    BindServiceCounterAndDebiDate(ActionBookingHelicopterResultData);
                }
                BindDefaultData();
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                Set_CommandEnable(CommandLst.ResetCommand, false);
                IsEnable = true;
                //Opend Additional ExpensePage from booking page to update data
                ActionBookingHeliRt objActionBookingHelicopterResultData = (ParamIn.bData as ActionBookingHeliRt);
                LoadServiceCounter(objActionBookingHelicopterResultData);

                AdditionalExpensesResult result = objActionBookingHelicopterResultData.pAdditionalExpenses.FirstOrDefault(obj => obj.SetAdditionalExpenses.RowID == ParamIn.bRowID);
                LoadAdditionalExpenseDetails(result);
            }

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (UcStrCounterAndAccountVM != null)
                    UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            Task.WaitAll(_taskList.ToArray());
            IsInitState = false;
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {

            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (!ValidateAdditionalExpenses()) {
                return false;
            }

            SetExpenseDetails();
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {

                ParamIn.bPageActionType = "AdditionalExpense";
                ParamIn.bData = AdditionalExpensesResultData;
                ParamOut = ParamIn;

                Run_CloseCommand(true);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Helicopter Passenger Info Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #endregion

        #region Private Functions.

        private void BindDefaultData() {
            ExpenseStatusId = "P";
            PaymentMethod = "DA";
            AdditionalExpensesResultData.SetAdditionalExpenses.wCurrcode = "HKD";
        }

        private void BindServiceCounterAndDebiDate(ActionBookingHeliRt bookingResult) {

            if (ActionBookingHelicopterResultData.pBookingResult != null) {

                UcStrCounterAndAccountVM.wAccountRequested = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAccountRequested;
                UcStrCounterAndAccountVM.wAssistantBooker = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAssistantBooker;
                UcStrCounterAndAccountVM.wAssistantBookerPhn = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAssistantBookerPhn;
                UcStrCounterAndAccountVM.wClientRequested = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wClientRequested;
                UcStrCounterAndAccountVM.wClientRequestedName = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wClientRequestedName;
                UcStrCounterAndAccountVM.wDebitAccount = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitAccount;
                UcStrCounterAndAccountVM.wDebitAccountName = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitAccountName;
                UcStrCounterAndAccountVM.wDebitClientAccount = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitClientAccount;
                UcStrCounterAndAccountVM.wDebitClientAccountName = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitClientAccountName;
                UcStrCounterAndAccountVM.wDebitStrCounter = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDebitStrCounter;
                UcStrCounterAndAccountVM.wDepartmentRequested = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wDepartmentRequested;
                UcStrCounterAndAccountVM.wReqStrCounter = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wReqStrCounter;
                UcStrCounterAndAccountVM.wStaffRequested = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wStaffRequested;
                UcStrCounterAndAccountVM.wStaffRequestedName = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wStaffRequestedName;

                UcStrCounterAndAccountVM.UcAgentVM.wAgentCode = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAgentCode1;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAgentCode2;
                UcStrCounterAndAccountVM.UcAgentVM.wAgentCName = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAgentCName1;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName = ActionBookingHelicopterResultData.pAdditionalExpenseServiceCounter.wAgentCName2;

                UcDebitDateVM.wDebitDate = ActionBookingHelicopterResultData.pBookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = ActionBookingHelicopterResultData.pBookingResult.wExpDt;
            }

        }

        private void LoadData() {

            StatusLst = Helper.Utils.GetLookupList(CRMConstant.AdditionalExpensesStatus, true, false);

            ObservableCollection<Option> expenseTypeList = new ObservableCollection<Option>();
            var response = __repository.GetExpenseType(new GetExpenseTypeRt() { pName = null, pwCode = null, pwExpenseCategory = null, pStatus = "A" });
            expenseTypeList.Add(new Option { Title = string.Empty, Key = "0" });
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                foreach (var item in response.wLst)
                    expenseTypeList.Add(new Option { Title = item.wName, Key = item.RowID.ToString() });
            }
            ExpenseTypeLst = expenseTypeList;

            PaymentMethodLst = Helper.Utils.GetLookupList(CRMConstant.PaymentType);
            CurrencyLst = Helper.Utils.GetLookupList(CRMConstant.Currency);

        }

        private void LoadExpenseSubType(Int64 expenseTypeId) {
            if (expenseTypeId > 0) {
                ObservableCollection<Option> expenseSubTypeList = new ObservableCollection<Option>();
                var response = __repository.GetExpenseSubtype(new GetExpenseSubtypeRt() { wExpenseTypeId = expenseTypeId });
                expenseSubTypeList.Add(new Option { Title = string.Empty, Key = "0" });
                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                    response.wLst = response.wLst.OrderBy(q => q.wName).ToArray();
                    foreach (var result in response.wLst)
                        expenseSubTypeList.Add(new Option { Title = result.wName, Key = result.RowID.ToString() });
                }
                ExpenseSubTypeLst = expenseSubTypeList;
            }
        }

        private bool ValidateAdditionalExpenses() {

            if (string.IsNullOrEmpty(ExpenseStatusId) || string.IsNullOrEmpty(ExpenseStatusId.Trim())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wStatus)));
                return false;
            } else if (ExpenseTypeId <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wExpenseType)));
                return false;
            } else if (ExpenseSubTypeId <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wExpenseSubtype)));
                return false;
            } else if (string.IsNullOrEmpty(PaymentMethod) || string.IsNullOrEmpty(PaymentMethod.Trim())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wPaymentMethod)));
                return false;
            } else if (string.IsNullOrEmpty(AdditionalExpensesResultData.SetAdditionalExpenses.wCurrcode) || string.IsNullOrEmpty(AdditionalExpensesResultData.SetAdditionalExpenses.wCurrcode.Trim())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wCurrCode)));
                return false;
            } else if (AdditionalExpensesResultData.SetAdditionalExpenses.wExpAmt < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wExpenseAmount)));
                return false;
            } else if (AdditionalExpensesResultData.SetAdditionalExpenses.wTotalAmt < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wTotalAmount)));
                return false;
            } else if (AdditionalExpensesResultData.SetAdditionalExpenses.wCost < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wCost)));
                return false;
            } else if (string.IsNullOrEmpty(AdditionalExpensesResultData.SetAdditionalExpenses.wRemark) || string.IsNullOrEmpty(AdditionalExpensesResultData.SetAdditionalExpenses.wRemark.Trim())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wRemark)));
                return false;
            } else if (string.IsNullOrEmpty(ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAdditionalExp, " " + Lang.wOrderNumber)));
                return false;
            }

            return true;
        }

        private void SetExpenseDetails() {

            if (ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid > 0) {
                AdditionalExpensesResultData.SetAdditionalExpenses.wBookingRid = ActionBookingHelicopterResultData.pBookingHeliResult.wBookingRid;
            }

            AdditionalExpensesResultData.SetAdditionalExpenses.wBookingStatus = ExpenseStatusId;
            AdditionalExpensesResultData.SetAdditionalExpenses.wOrderNo = ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo;
            AdditionalExpensesResultData.SetAdditionalExpenses.wExpenseType = ExpenseTypeId;
            AdditionalExpensesResultData.SetAdditionalExpenses.wExpenseSubtype = ExpenseSubTypeId;
            AdditionalExpensesResultData.SetAdditionalExpenses.wPaymentMethod = PaymentMethod;
            AdditionalExpensesResultData.SetAdditionalExpenses.wCrtDt = DateTime.Now;
            AdditionalExpensesResultData.SetAdditionalExpenses.wCrtBy = base.UpdateUserRid ?? 0;
            AdditionalExpensesResultData.SetAdditionalExpenses.wUpdDt = DateTime.Now;
            AdditionalExpensesResultData.SetAdditionalExpenses.wUpdBy = base.UpdateUserRid ?? 0;

            if (PaymentMethodLst.Where(objPaymentMethod => objPaymentMethod.Key.Equals(PaymentMethod.ToString())).FirstOrDefault() != null) {
                PaymentMethodName = PaymentMethodLst.Where(objPaymentMethod => objPaymentMethod.Key.Equals(PaymentMethod.ToString())).FirstOrDefault().Title;
                AdditionalExpensesResultData.SetAdditionalExpenses.PaymentMethodName = PaymentMethodName;
            }

            if (ExpenseSubTypeLst.Where(objExpenseSubType => objExpenseSubType.Key.Equals(ExpenseSubTypeId.ToString())).FirstOrDefault() != null) {
                ExpenseSubTypeName = ExpenseSubTypeLst.Where(objExpenseSubType => objExpenseSubType.Key.Equals(ExpenseSubTypeId.ToString())).FirstOrDefault().Title;
                AdditionalExpensesResultData.SetAdditionalExpenses.wExpenseSubtypeName = ExpenseSubTypeName;
            }

            if (ExpenseTypeLst.Where(objExpenseType => objExpenseType.Key.Equals(ExpenseTypeId.ToString())).FirstOrDefault() != null) {
                ExpenseTypeName = ExpenseTypeLst.Where(objExpenseType => objExpenseType.Key.Equals(ExpenseTypeId.ToString())).FirstOrDefault().Title;
                AdditionalExpensesResultData.SetAdditionalExpenses.wExpenseTypeName = ExpenseTypeName;
            }

            if (StatusLst.Where(objStatus => objStatus.Key.Equals(ExpenseStatusId.ToString())).FirstOrDefault() != null) {
                ExpenseStatusName = StatusLst.Where(objStatus => objStatus.Key.Equals(ExpenseStatusId.ToString())).FirstOrDefault().Title;
                AdditionalExpensesResultData.SetAdditionalExpenses.wStatusName = ExpenseStatusName;
            }

            if (AdditionalExpensesResultData.SetAdditionalExpenses.wIsUseBlackCard == null || AdditionalExpensesResultData.SetAdditionalExpenses.wIsUseBlackCard == '\0') {
                AdditionalExpensesResultData.SetAdditionalExpenses.wIsUseBlackCard = 'F';
            }

            AdditionalExpensesResultData.wDebitAccount = UcStrCounterAndAccountVM.wDebitAccountName;
            AdditionalExpensesResultData.wDebitClient = UcStrCounterAndAccountVM.wDebitClientAccountName;
            AdditionalExpensesResultData.wDebitDate = UcDebitDateVM.wDebitDate;
            AdditionalExpensesResultData.wDebitServiceCounter = UcStrCounterAndAccountVM.wDebitStrCounter;

            AdditionalExpensesResultData.wDebitServiceCounter = UcStrCounterAndAccountVM.SelectedDebitStrCounter.Title;
        }

        private void LoadServiceCounter(ActionBookingHeliRt bookingResult) {
            if (bookingResult != null && bookingResult.pAdditionalExpenseServiceCounter != null && bookingResult.pBookingResult != null) {

                UcStrCounterAndAccountVM.wAccountRequested = bookingResult.pAdditionalExpenseServiceCounter.wAccountRequested;
                UcStrCounterAndAccountVM.wAssistantBooker = bookingResult.pAdditionalExpenseServiceCounter.wAssistantBooker;
                UcStrCounterAndAccountVM.wAssistantBookerPhn = bookingResult.pAdditionalExpenseServiceCounter.wAssistantBookerPhn;
                UcStrCounterAndAccountVM.wClientRequested = bookingResult.pAdditionalExpenseServiceCounter.wClientRequested;
                UcStrCounterAndAccountVM.wClientRequestedName = bookingResult.pAdditionalExpenseServiceCounter.wClientRequestedName;
                UcStrCounterAndAccountVM.wDebitAccount = bookingResult.pAdditionalExpenseServiceCounter.wDebitAccount;
                UcStrCounterAndAccountVM.wDebitAccountName = bookingResult.pAdditionalExpenseServiceCounter.wDebitAccountName;
                UcStrCounterAndAccountVM.wDebitClientAccount = bookingResult.pAdditionalExpenseServiceCounter.wDebitClientAccount;
                UcStrCounterAndAccountVM.wDebitClientAccountName = bookingResult.pAdditionalExpenseServiceCounter.wDebitClientAccountName;
                UcStrCounterAndAccountVM.wDebitStrCounter = bookingResult.pAdditionalExpenseServiceCounter.wDebitStrCounter;
                UcStrCounterAndAccountVM.wDepartmentRequested = bookingResult.pAdditionalExpenseServiceCounter.wDepartmentRequested;
                UcStrCounterAndAccountVM.wReqStrCounter = bookingResult.pAdditionalExpenseServiceCounter.wReqStrCounter;
                UcStrCounterAndAccountVM.wStaffRequested = bookingResult.pAdditionalExpenseServiceCounter.wStaffRequested;
                UcStrCounterAndAccountVM.wStaffRequestedName = bookingResult.pAdditionalExpenseServiceCounter.wStaffRequestedName;

                UcStrCounterAndAccountVM.UcAgentVM.wAgentCode = bookingResult.pAdditionalExpenseServiceCounter.wAgentCode1;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = bookingResult.pAdditionalExpenseServiceCounter.wAgentCode2;
                UcStrCounterAndAccountVM.UcAgentVM.wAgentCName = bookingResult.pAdditionalExpenseServiceCounter.wAgentCName1;
                UcStrCounterAndAccountVM.UcAgentVM1.wAgentCName = bookingResult.pAdditionalExpenseServiceCounter.wAgentCName2;

                UcDebitDateVM.wDebitDate = bookingResult.pBookingResult.wDebitDt;
                UcDebitDateVM.wExpenseDateTime = bookingResult.pBookingResult.wExpDt;
            }
        }

        private void LoadAdditionalExpenseDetails(AdditionalExpensesResult result) {
            if (result == null) {
                return;
            }

            AdditionalExpensesResultData.SetAdditionalExpenses.RowID = result.SetAdditionalExpenses.RowID;
            AdditionalExpensesResultData.SetAdditionalExpenses.wBookingRid = result.SetAdditionalExpenses.wBookingRid;
            AdditionalExpensesResultData.SetAdditionalExpenses.wCost = result.SetAdditionalExpenses.wCost;
            AdditionalExpensesResultData.SetAdditionalExpenses.wCrtBy = result.SetAdditionalExpenses.wCrtBy;
            AdditionalExpensesResultData.SetAdditionalExpenses.wCrtDt = result.SetAdditionalExpenses.wCrtDt;
            AdditionalExpensesResultData.SetAdditionalExpenses.wCurrcode = result.SetAdditionalExpenses.wCurrcode;
            AdditionalExpensesResultData.SetAdditionalExpenses.wExpAmt = result.SetAdditionalExpenses.wExpAmt;
            AdditionalExpensesResultData.SetAdditionalExpenses.wExpenseSubtype = result.SetAdditionalExpenses.wExpenseSubtype;
            AdditionalExpensesResultData.SetAdditionalExpenses.wExpenseSubtypeName = result.SetAdditionalExpenses.wExpenseSubtypeName;
            AdditionalExpensesResultData.SetAdditionalExpenses.wExpenseType = result.SetAdditionalExpenses.wExpenseType;
            AdditionalExpensesResultData.SetAdditionalExpenses.wExpenseTypeName = result.SetAdditionalExpenses.wExpenseTypeName;
            AdditionalExpensesResultData.SetAdditionalExpenses.wIsUseBlackCard = result.SetAdditionalExpenses.wIsUseBlackCard;
            AdditionalExpensesResultData.SetAdditionalExpenses.wOrderNo = result.SetAdditionalExpenses.wOrderNo;
            AdditionalExpensesResultData.SetAdditionalExpenses.wPaymentMethod = result.SetAdditionalExpenses.wPaymentMethod;
            AdditionalExpensesResultData.SetAdditionalExpenses.wReceiptNo = result.SetAdditionalExpenses.wReceiptNo;
            AdditionalExpensesResultData.SetAdditionalExpenses.wRemark = result.SetAdditionalExpenses.wRemark;
            AdditionalExpensesResultData.SetAdditionalExpenses.wSeqNo = result.SetAdditionalExpenses.wSeqNo;
            AdditionalExpensesResultData.SetAdditionalExpenses.wBookingStatus = result.SetAdditionalExpenses.wBookingStatus;
            AdditionalExpensesResultData.SetAdditionalExpenses.wStatusName = result.SetAdditionalExpenses.wStatusName;
            AdditionalExpensesResultData.SetAdditionalExpenses.wTotalAmt = result.SetAdditionalExpenses.wTotalAmt;
            AdditionalExpensesResultData.SetAdditionalExpenses.wUpdBy = result.SetAdditionalExpenses.wUpdBy;
            AdditionalExpensesResultData.SetAdditionalExpenses.wUpdDt = result.SetAdditionalExpenses.wUpdDt;

            ExpenseStatusId = result.SetAdditionalExpenses.wBookingStatus;
            PaymentMethod = result.SetAdditionalExpenses.wPaymentMethod;
            ExpenseTypeId = result.SetAdditionalExpenses.wExpenseType;
            ExpenseSubTypeId = result.SetAdditionalExpenses.wExpenseSubtype;

            ActionBookingHelicopterResultData.pBookingHeliResult.wOrderNo = result.SetAdditionalExpenses.wOrderNo;
        }

        #endregion
    }
}
