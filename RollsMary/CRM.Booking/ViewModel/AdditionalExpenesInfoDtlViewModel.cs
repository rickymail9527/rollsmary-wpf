using CRM.Booking.BookingReceipt;
using CRM.Booking.BookingReceipt.BookingModels;
using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Booking.View.UserControls;
using CRM.Booking.ViewModel.UserControls;
using CRM.Share.Model;
using CRM.Share.ShareService;
using CRM.Share.View;
using CRM.Share.View.Popup;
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

namespace CRM.Booking.ViewModel {
    /// <summary>
    /// 
    /// </summary>
    public class AdditionalExpenesInfoDtlViewModel : BookingBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucAdditionalExpensesDtlVM != null) {
                __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;
                __ucAdditionalExpensesDtlVM.PropertyChanged -= UcAdditionalExpensesDtlVM_PropertyChanged;
                __ucAdditionalExpensesDtlVM.Cleanup();
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AdditionalExpenesInfoDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __originalBookingStatus = string.Empty;
        private long? __originalBookingRid = null;
        private long? __bookingRid = null;
        private GetAdditionalExpenseResult __oldAdditionalExpenseResult = new GetAdditionalExpenseResult();
        private ObservableCollection<VoucherDetails> __oldVoucherLstData = new ObservableCollection<VoucherDetails>();
        private const string __errorMessageFormat = "Additional Expense Detail {0} - {1}";
        private GetRoomBookingDetailsResult __getRoomBookingResult;
        #endregion private properties

        #region PROPERTY
        private ucAdditionalExpensesDtlViewModel __ucAdditionalExpensesDtlVM;
        public ucAdditionalExpensesDtlViewModel UcAdditionalExpensesDtlVM {
            get {
                //Load when using control
                if (__ucAdditionalExpensesDtlVM == null) {
                    __ucAdditionalExpensesDtlVM = new ucAdditionalExpensesDtlViewModel();
                    __ucAdditionalExpensesDtlVM.AdditionalExpensesModel = new AdditionalExpensesModel();
                    __ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails = new AdditionalExpensesDetails();
                    __ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter();
                    __ucAdditionalExpensesDtlVM.OpenBookingCmd = new RelayCommand(OpenBookingPopup);
                    __ucAdditionalExpensesDtlVM.OpenPassengerBookingCmd = new RelayCommand<object>(OpenPassengerPopup);
                    __ucAdditionalExpensesDtlVM.OpenRelatedCashTransferCommand = new RelayCommand(OpenRelatedCashTransfer);
                    __ucAdditionalExpensesDtlVM.PageActionType = this.PageActionType;

                    __ucAdditionalExpensesDtlVM.PropertyChanged += UcAdditionalExpensesDtlVM_PropertyChanged;
                    __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;
                }

                return __ucAdditionalExpensesDtlVM;
            }
            set {
                if (__ucAdditionalExpensesDtlVM != null)
                    __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= UcAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;

                Set(() => UcAdditionalExpensesDtlVM, ref __ucAdditionalExpensesDtlVM, value);

                if (__ucAdditionalExpensesDtlVM != null)
                    __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;
            }
        }

        private ActionBookingAdditionalExpensesRt __actionAdditionalExpensesResultData;
        public ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData {
            get { return __actionAdditionalExpensesResultData; }
            set { Set(() => ActionAdditionalExpensesResultData, ref __actionAdditionalExpensesResultData, value); }
        }

        private GetBookingResult __BookingResultData;
        public GetBookingResult BookingResultData {
            get { return __BookingResultData; }
            set { Set(() => BookingResultData, ref __BookingResultData, value); }
        }

        private GetAdditionalExpenseResult __getAdditionalExpensesResultData;
        public GetAdditionalExpenseResult GetAdditionalExpensesResultData {
            get { return __getAdditionalExpensesResultData; }
            set { Set(() => GetAdditionalExpensesResultData, ref __getAdditionalExpensesResultData, value); }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        private ActionBookingTravelPackageRt __actionBookingTravelPkgResultData;
        public ActionBookingTravelPackageRt ActionBookingTravelPkgResultData {
            get { return __actionBookingTravelPkgResultData ?? (__actionBookingTravelPkgResultData = new ActionBookingTravelPackageRt() { bIp = LoginInfo.wCurrentIp }); }
            set { Set(() => ActionBookingTravelPkgResultData, ref __actionBookingTravelPkgResultData, value); }
        }

        private GetAddExpDetailsByPackageIdResult __getAddExpDetailsByPackageIdResult;
        public GetAddExpDetailsByPackageIdResult GetAddExpDetailsByPackageIdResult {
            get { return __getAddExpDetailsByPackageIdResult ?? (__getAddExpDetailsByPackageIdResult = new GetAddExpDetailsByPackageIdResult()); }
            set { Set(() => GetAddExpDetailsByPackageIdResult, ref __getAddExpDetailsByPackageIdResult, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public AdditionalExpenesInfoDtlViewModel() {
            __repository = new BookingRepository();
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADDITIONALEXPENESINFODTL;
            ModuleTitle = "ADDITIONALEXPENESINFODTL";
            TitleName = Lang.typeADDITIONALEXPENSESDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt();
            ActionAdditionalExpensesResultData.pBookingResult = new SetBookingResult();
            ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsUpdate = false;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsInitState = true;
            UcAdditionalExpensesDtlVM.IsVoucherEnable = false;
            UcAdditionalExpensesDtlVM.IsOrderEnable = true;
            UcAdditionalExpensesDtlVM.IsVisAddMode = Visibility.Collapsed;
            UcAdditionalExpensesDtlVM.IsShowCopy = Visibility.Hidden;

            await UcAdditionalExpensesDtlVM.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                long pBookingRid = ParamIn.bRowID;

                var hasError = await this.LoadData(pBookingRid);

                //No Record, close the detail window
                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            if (ParamIn?.bActionType == ActionType.INSERT && ParamIn.bRowID > 0) {
                if (new[] { "Room", "Heli", "Passanger", "Private Plane", "Air Ticket" }.Contains(ParamIn.bMsg)) {
                    var _additionalExpensesDetails = ParamIn.bData as AdditionalExpensesDetails;
                    if (_additionalExpensesDetails != null) {
                        UcAdditionalExpensesDtlVM.OldPaymentMethod = _additionalExpensesDetails.wPaymentMethod;
                        UcAdditionalExpensesDtlVM.PaymentMethod = _additionalExpensesDetails.wPaymentMethod;
                        UcAdditionalExpensesDtlVM.OrderNo = _additionalExpensesDetails.wOrderNo;
                        UcAdditionalExpensesDtlVM.TotalAmoumt = _additionalExpensesDetails.wTotalAmt;
                        UcAdditionalExpensesDtlVM.ExpenseSubTypeId = _additionalExpensesDetails.wExpenseSubtype;
                        UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid = _additionalExpensesDetails.wRoomBookingRid;
                        await SetServiceCounterAndAccountForRelatedBooking((_additionalExpensesDetails.pAdditionalExpensesServiceCounter));
                    }
                } else if (ParamIn.bMsg != "Travel Package") {
                    await SetServiceCounterAndAccountForRelatedBooking((ParamIn.bData as AdditionalExpenseServiceCounter));
                }

                // 根據【預訂類型】設置默認消費類型
                UcAdditionalExpensesDtlVM.SetExpenseTypeValue(ParamIn.bMsg);
                // 【相關訂務】.wBookingRid
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = ParamIn.bRowID;
                // 【其他消費】默認跟【相關訂務】的服務櫃檯等信息一致
                await SetServiceCounterAndAccount(ParamIn.bData as AdditionalExpenseServiceCounter);

                // 保存一份Comapre緩存信息
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                SetOldValues();
            }

            if (ParamIn.bMsg == "Travel Package") {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    SetDefaultData();
                    EnableAddExpFieldsForTravelPkg();

                    if (ParamIn?.bData != null) {
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (ActionBookingTravelPkgResultData != null) {
                            UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            ActionAdditionalExpensesResultData.pBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            await SetBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                        }
                    }

                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                    SetOldValues();
                } else if (ParamIn.bActionType == ActionType.UPDATE) { // 以下代碼沒用，Debug沒有進到這裡
                    //EnableAddExpFieldsForTravelPkg();

                    //GetAddExpDetailsByPackageIdResult = (ParamIn.bData as GetAddExpDetailsByPackageIdResult);
                    //UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefRID = GetAdditionalExpensesResultData.wBookingRefRid;
                    //UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";
                    //UcAdditionalExpensesDtlVM.ExpenseStatusId = GetAddExpDetailsByPackageIdResult.wBookingStatus;
                    //if (!string.IsNullOrEmpty(GetAddExpDetailsByPackageIdResult.wRefNo)) {
                    //    RelatedBookingTicketNo = Lang.wBookingRefNo + " " + GetAddExpDetailsByPackageIdResult.wRefNo;
                    //}

                    //UcAdditionalExpensesDtlVM.BookingRefNo = RelatedBookingTicketNo;
                    //UcAdditionalExpensesDtlVM.ExpenseStatusId = GetAddExpDetailsByPackageIdResult.wBookingStatus;
                    //if (GetAddExpDetailsByPackageIdResult != null) {
                    //    ActionAdditionalExpensesResultData.pBookingResult.wTravePkgRid = GetAddExpDetailsByPackageIdResult.wTravePkgRid;
                    //    UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;

                    //    await LoadBookingDetailsByTravelPackage(GetAddExpDetailsByPackageIdResult);

                    //    List<Task> _taskList = new List<Task>();
                    //    _taskList.Add(Task.Factory.StartNew(() => LoadAddExpBookingDetailsByTravelPkg(GetAddExpDetailsByPackageIdResult)));
                    //    _taskList.Add(Task.Factory.StartNew(() => LoadOtherDataByTravelPkg(GetAddExpDetailsByPackageIdResult)));
                    //    Task.WaitAll(_taskList.ToArray());
                    //}

                    //__originalBookingStatus = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
                    //__originalBookingRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
                    //ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = UcAdditionalExpensesDtlVM.ExpenseStatusId;
                    //UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                    //SetOldValues();
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                    SetDefaultData();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    __originalBookingStatus = GetAdditionalExpensesResultData.wBookingStatus;
                    __originalBookingRid = GetAdditionalExpensesResultData.wBookingRefRid;

                    if (!string.IsNullOrEmpty(GetAdditionalExpensesResultData.wRefNo))
                        RelatedBookingTicketNo = Lang.wBookingRefNo + " " + GetAdditionalExpensesResultData.wRefNo;

                    UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefRID = GetAdditionalExpensesResultData.wBookingRefRid;
                    UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";
                    UcAdditionalExpensesDtlVM.ExpenseStatusId = GetAdditionalExpensesResultData.wBookingStatus;

                    // 是否顯示【相關預訂】
                    // GetAdditionalExpensesResultData.wBookingRid == GetAdditionalExpensesResultData.wBookingRefRid 非預訂產生的【其他消費】
                    // 預訂 --> Edit【其他消費】： ParamIn.bPageActionType = "additionalexpensedetails"
                    // 【其他消費管理】 --> Edit: ParamIn.bPageActionType = "ActionAdditionalExpenses"
                    if ((!string.IsNullOrEmpty(GetAdditionalExpensesResultData.wBookingType) && GetAdditionalExpensesResultData.wBookingRid == GetAdditionalExpensesResultData.wBookingRefRid)
                            || (ParamIn.bPageActionType?.ToString().ToLower() == "additionalexpensedetails")) {
                        UcAdditionalExpensesDtlVM.IsRelatedBookingVisible = false;
                    } else {
                        UcAdditionalExpensesDtlVM.IsRelatedBookingVisible = true;
                        UcAdditionalExpensesDtlVM.TicketPassengerNo = GetAdditionalExpensesResultData.wRefNo;
                        UcAdditionalExpensesDtlVM.BookingType = GetAdditionalExpensesResultData.wBookingType;
                        UcAdditionalExpensesDtlVM.BookingId = GetAdditionalExpensesResultData.wBookingRid;
                    }

                    UcAdditionalExpensesDtlVM.BookingRefNo = RelatedBookingTicketNo;
                    UcAdditionalExpensesDtlVM.RelatedBookingTicketNo = GetAdditionalExpensesResultData.wParentRefNo;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = GetAdditionalExpensesResultData.wBookingStatus;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = GetAdditionalExpensesResultData.wUpdByCName;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wUpdDt = GetAdditionalExpensesResultData.wUpdDt;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wCreateDate = GetAdditionalExpensesResultData.wCrtDt;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = GetAdditionalExpensesResultData.wCreatedByCName;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.IsShow = true;

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResultData?.wDepositAmt == 0 && GetAdditionalExpensesResultData?.wBookingStatus == "P") {
                        BookingResultData.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await UpdateBookingDetailData();
                    UpdateAdditionalExpenseData();

                    if (UcAdditionalExpensesDtlVM.VoucherLstData != null)
                        __oldVoucherLstData = UcAdditionalExpensesDtlVM.VoucherLstData;

                    UcAdditionalExpensesDtlVM.ReceiptNo = GetAdditionalExpensesResultData.wReceiptNo;

                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = UcAdditionalExpensesDtlVM.ExpenseStatusId;

                    //UC TaskSheetLst
                    if (BookingResultData.RowID > 0) {
                        UcAdditionalExpensesDtlVM.IsVisAddMode = Visibility.Visible;
                        UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                        UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedType = "eBooking";

                        #region Booking Related Expenses Transaction
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.IsVisible = true;
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.Status = 'A';
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.BookingRid = BookingResultData.RowID;
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.LoadData();
                        #endregion

                        UcAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = BookingResultData.RowID;
                        await UcAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();
                    }

                    // Not Finished, Pls don't delete, by Alfred
                    #region Copy Order
                    if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == "COPY" && q.wActionType != "MENU").Any()) {
                        UcAdditionalExpensesDtlVM.IsShowCopy = Visibility.Visible;
                    }
                    UcAdditionalExpensesDtlVM.CopyOrder = new RelayCommand<object>((param) => CopyOrderData(param));
                    #endregion
                    // Not Finished, Pls don't delete, by Alfred
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    ActionBookingAdditionalExpensesRt actionBooking = ParamIn.bData as ActionBookingAdditionalExpensesRt;
                    GetBookingResult tempResult = new GetBookingResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref tempResult);
                    BookingResultData = tempResult;
                    ParamIn.bData = GetAdditionalExpensesResultData = actionBooking.pAdditionalExpenses;

                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                    await UpdateBookingDetailData();
                    UpdateAdditionalExpenseData();

                    UcAdditionalExpensesDtlVM.ExpenseStatusId = "P";
                    UcAdditionalExpensesDtlVM.ReceiptNo = GetAdditionalExpensesResultData.wReceiptNo;
                    UcAdditionalExpensesDtlVM.BookingRefNo = Lang.wBookingRefNo;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                    ParamIn.bActionType = ActionType.INSERT;
                }

                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                SetOldValues();
            }


            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                               (string.Equals(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                               string.Equals(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                               string.Equals(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcAdditionalExpensesDtlVM.PageActionType = ParamIn.bActionType;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
            }

            if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus?.ToLower() == "rf") {
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            if (UcAdditionalExpensesDtlVM.PaymentMethod == "DC" && UcAdditionalExpensesDtlVM.UcCashTransferVM != null
                && UcAdditionalExpensesDtlVM.UcCashTransferVM.CashTransferLst_UserControlData != null
                && UcAdditionalExpensesDtlVM.UcCashTransferVM.CashTransferLst_UserControlData.Count > 0)
                UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = false;

            base.Preload();

            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsInitState = false;
            this.IsBusy = false;
        }

        public override bool Before_SaveCommand() {
            if (!ValidateCommonBooking()) {
                return false;
            } else if (!ValidateAdditionalExpensesDtl()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            try {
                this.IsBusy = true;

                //Set All Booking Details....
                SetBookingDetailObject();
                SetAdditionalExpensesDetails();
                SetVoucherList();

                // Update the Check UserRid
                if (ActionAdditionalExpensesResultData.pBookingResult != null) {
                    ActionAdditionalExpensesResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
                    ActionAdditionalExpensesResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
                }

                if (ActionAdditionalExpensesResultData.pAdditionalExpenses != null)
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdBy = base.UpdateUserRid ?? 0;
                //------------------------------------------------------------------------------------------------

                if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus == null) {
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "P";
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "In Progress";
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "P";
                }

                if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus.Equals("CL") || ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus.Equals("RF") || ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus.Equals("UQ")) {
                    if (ActionAdditionalExpensesResultData.pVoucherResult != null && ActionAdditionalExpensesResultData.pVoucherResult.Length > 0) {
                        ActionAdditionalExpensesResultData.pVoucherResult.Select(c => { c.wStatus = "T"; return c; }).ToList();
                    }
                }

                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    SetBookingActivityLogForUpdate();
                } else {
                    SetBookingActivityLog();
                }

                //获取扣數櫃台的貨
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode = this.GetDebitCounterCurrrCode(ActionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid);
                ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
                _rt = ActionAdditionalExpensesResultData;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                if (_rt.pAdditionalExpenses.wStatus == '\0') {
                    _rt.pAdditionalExpenses.wStatus = 'A';
                }

                //if status is P
                SetDefualtValue(_rt);

                //其它消费 关联到小单（客户、房间）
                var ade = ParamIn.bData as AdditionalExpensesDetails;
                if (!string.IsNullOrEmpty(ade?.wPersonRid)) {
                    _rt.pAdditionalExpenses.wPersonRid = ade.wPersonRid;
                } else {
                    _rt.pAdditionalExpenses.wPersonRid = (ParamIn.bData as GetAdditionalExpenseResult)?.wPersonRid ?? string.Empty;
                }

                //datime 转string 转到WCF 解决时区
                _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME) ?? null;
                _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE) ?? null;
                _rt.pBookingResult.wExpDateTime = UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime?.ToString(ConstantString.STR_DATETIME) ?? null;

                ActionBookingAdditionalExpensesRp _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingRefRid, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp.wBookingId > 0) { //For Insert case need to update the bookingid values, while updating it is not required
                        if (_rt != null && _rt.pAdditionalExpenses != null)
                            BookingStatus = _rt.pAdditionalExpenses.wBookingStatus;

                        ActionAdditionalExpensesResultData.pBookingResult.RowID = _rp.wBookingId;
                        ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingRid = _rp.wBookingId;
                        ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingRefRid = _rp.wBookingId;
                        UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid = _rp.wBookingId;
                        UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = _rp.wBookingId;
                        GetBookingRp _BookingRp = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = _rp.wBookingId, bIp = LoginInfo.wCurrentIp }));
                        if (_BookingRp.msg.Equals("OK") && _BookingRp.wRecordCount > 0) {
                            BookingResultData = _BookingRp.wLst.FirstOrDefault();
                            RelatedBookingTicketNo = Lang.wBookingRefNo + " " + BookingResultData.wRefNo;
                            UcAdditionalExpensesDtlVM.BookingRefNo = RelatedBookingTicketNo;

                            if (GetAdditionalExpensesResultData != null && GetAdditionalExpensesResultData.wParentBookingType != null && GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("hotel")) {
                                UcAdditionalExpensesDtlVM.IsRelatedBookingVisible = true;
                                var rp = await Task.Factory.StartNew(() => LoadRoomBookingData(GetAdditionalExpensesResultData.wRoomBookingRid));
                                this.LoadRoomBookingDataCallback(rp);
                            }
                        }

                        UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefRID = _rp.wBookingId;
                        UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";

                        #region Booking Related Expenses Transaction
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.BookingRid = _rp.wBookingId;
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.Status = 'A';
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.LoadData();
                        #endregion

                        UcAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = _rp.wBookingId;
                        await UcAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();

                        if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus.ToLower().Equals("rf")) {
                            UcAdditionalExpensesDtlVM.UcDebitDateVM.IsEnableCancelDebitDate = false;
                        }

                        Set_ViewModel();
                        await UpdateBookingDetailData();

                        UcAdditionalExpensesDtlVM.OldPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod = ActionAdditionalExpensesResultData.pAdditionalExpenses.wPaymentMethod;
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                        SetOldValues();
                    }

                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    UcAdditionalExpensesDtlVM.IsVisAddMode = Visibility.Visible;
                    UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedRid = (long)_rp.wBookingId;
                    UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedType = "eBooking";

                    // Send SMS
                    //----------------------------------------------------------
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        __bookingRid = _rp.wBookingId;
                        __originalBookingStatus = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
                    }

                    if (ParamIn.bActionType != ActionType.INSERT && !(ParamIn.bMsg != null && (ParamIn.bMsg.Equals("Heli") || ParamIn.bMsg.Equals("Air Ticket")))) {
                        // Send SMS
                        //----------------------------------------------------------                        
                        if (__originalBookingStatus != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus &&
                                      (UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "C" ||
                                       UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "RF")) {
                            string _smsTemplateType = "";
                            if (UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "C") {
                                _smsTemplateType = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING;
                            } else if (UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "RF") {
                                _smsTemplateType = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND;
                            }

                            long _rid = 0;
                            if (!string.IsNullOrEmpty(ParamIn.bMsg)) {
                                _rid = -1;
                            } else {
                                if ((__originalBookingRid) > 0) {
                                    _rid = (long)__originalBookingRid;
                                } else {
                                    _rid = _rp.wBookingId == 0 ? (long)__bookingRid : _rp.wBookingId;
                                }
                            }
                            try {
                                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                    bPageActionType = _smsTemplateType,
                                    bRowID = _rid,
                                    bRefNo = "SMS_CRM_ADDITIONALEXPENSESBOOKING",
                                    bGuid = __nonceGuid
                                }, true);

                                __originalBookingStatus = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                            }
                            //}
                            //------------------------------------
                        }
                    }

                    this.PreCheckUpdateActionBar();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Info Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }

            ParamOut = ParamIn;
            ParamOut.bGuid = __nonceGuid;

            base.Run_SaveCommand();
        }

        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "CONFIRMPAYMENT":
                    string tempBookingStatus = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
                    string tempStatusName = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName;
                    string tempWBookingStatus = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
                    string tempExpenseStatusId = UcAdditionalExpensesDtlVM.ExpenseStatusId;

                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "C";
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "Completed";
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "C";
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcAdditionalExpensesDtlVM.ExpenseStatusId = "C";
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    //CHECKE 必填项
                    if (!ValidateCommonBooking() || !ValidateAdditionalExpensesDtl()) {
                        UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = tempBookingStatus;
                        UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = tempStatusName;
                        ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = tempWBookingStatus;
                        UcAdditionalExpensesDtlVM.ExpenseStatusId = tempExpenseStatusId;
                        return;
                    }
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsOtherReasonVisible = false;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;

                    break;
                case "REFUND":
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "RF";
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "RF";
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
                    UcAdditionalExpensesDtlVM.ExpenseStatusId = "RF";
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "Refunded";
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                    ActionAdditionalExpensesResultData.pBookingResult.wCancelDt = RollsMary.Share.Utils.Now;
                    UcAdditionalExpensesDtlVM.IsEnable = true;
                    BookingResultData.wCancelBy = (long)LoginInfo.wUserRid;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = true;
                    break;
            }
        }

        public override void Run_Ext2Command() {
            UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "CL";
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "CL";
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
            UcAdditionalExpensesDtlVM.ExpenseStatusId = "CL";
            UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "Cancelled";
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;

            ActionAdditionalExpensesResultData.pBookingResult.wCancelDt = RollsMary.Share.Utils.Now;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = false;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
        }

        public override void Run_Ext3Command() {
            if (this.BookingResultData?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn,
                    wBookingRid = BookingResultData.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ADDITIONALEXPENESINFODTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "UQ";
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "UQ";
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
                    UcAdditionalExpensesDtlVM.ExpenseStatusId = "UQ";
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "Unqualified";

                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsOtherReasonVisible = false;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        public override void Run_DelCommand() {
            try {
                GetAdditionalExpenseResult result = this.GetAdditionalExpensesResultData;
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
                ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt();
                ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

                SetAdditionalExpensesDetails(result);
                SetBookingActivityLogForDelete(result);
                ActionAdditionalExpensesResultData.pVoucherResult = LoadVoucher(result.wBookingRefRid);
                _rt = ActionAdditionalExpensesResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.bIp = LoginInfo.wCurrentIp;

                ActionBookingAdditionalExpensesRp _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Additional Expenses Booking", e.Message));
            }
        }

        /// <summary>
        /// 用于更新擴展Button(e.g.Ext1Command)之前的判斷，某些條件下才更新UpdateActionBarStausButtonHandler
        /// 是從Set_ViewModel提取出來，因為放到Set_ViewModel時，Data還沒Get到，會導致擴展Button一直不可見.
        /// Updated @2017-8-18
        /// </summary>
        protected override void PreCheckUpdateActionBar() {
            if (ActionAdditionalExpensesResultData != null && ActionAdditionalExpensesResultData.pAdditionalExpenses != null && !string.IsNullOrEmpty(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus)) {
                LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = LabelExt5 = string.Empty;

                if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus.ToLower().Equals("p")) { // In progress
                    var uriSourceCP = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                    ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP);
                    LabelExt1 = Lang.Action_ConfirmPayment;
                    Ext1ActionType = "CONFIRMPAYMENT";
                    Set_CommandVisibilty(CommandLst.Ext1Command);

                    var uriSourceCL = new Uri(@"/RollsMary.Share;Component/Resources/images/cancel_booking.png", UriKind.Relative);
                    ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCL);
                    LabelExt2 = Lang.Action_CancelBooking;
                    Ext2ActionType = "CANCELLED";
                    Set_CommandVisibilty(CommandLst.Ext2Command);

                    var uriSourceUQ = new Uri(@"/RollsMary.Share;Component/Resources/images/Unqualified.png", UriKind.Relative);
                    ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceUQ);
                    LabelExt3 = Lang.Action_Unqualified;
                    Ext3ActionType = "UNQUALIFIED";
                    Set_CommandVisibilty(CommandLst.Ext3Command);
                } else if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus.ToLower().Equals("c")) { // Completed                                  
                    var uriSourceRF = new Uri(@"/RollsMary.Share;Component/Resources/images/refund.png", UriKind.Relative);
                    ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceRF);
                    LabelExt1 = Lang.Action_Refund;
                    Ext1ActionType = "REFUND";
                    Set_CommandVisibilty(CommandLst.Ext1Command);

                    LabelExt2 = string.Empty;
                    Set_CommandVisibilty(CommandLst.Ext2Command);

                    LabelExt3 = string.Empty;
                    Set_CommandVisibilty(CommandLst.Ext3Command);
                }
            }

            if (ActionAdditionalExpensesResultData != null && ActionAdditionalExpensesResultData.pAdditionalExpenses != null) {
                LockUnLockFields(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus);
            }

            base.PreCheckUpdateActionBar();
        }
        #endregion

        #region ASYNC CALL
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;
            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetAdditionalExpenseRp _additionExpRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _additionExpRp = this.LoadAdditionalExpense(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadAdditionalExpenseCallback(_additionExpRp);

                    if (!hasError) {
                        GeteVoucherRp _voucherRp = null;
                        GetRoomBookingDetailsRp _roomBookingRp = null;
                        GetPassengerDetailsByBookingIdRp _passengerDtlRp = null;

                        await Task.Factory.StartNew(() => {
                            Parallel.Invoke(
                                () => _voucherRp = this.LoadVoucherData(pBookingRid),
                                () => _passengerDtlRp = this.LoadPassengerLink(GetAdditionalExpensesResultData, ParamIn.bPageActionType?.ToString()),
                                // hotel --> room（如果不是房間預訂，pRoomBookingRid = 0，pRoomBookingRid <= 0，不Call api，直接返回null）
                                () => _roomBookingRp = this.LoadRoomBookingData(string.Compare(GetAdditionalExpensesResultData.wParentBookingType, "room", true) == 0 ? GetAdditionalExpensesResultData.wRoomBookingRid : 0));
                        });

                        this.LoadRoomBookingDataCallback(_roomBookingRp);
                        this.LoadVoucherDataCallback(_voucherRp);
                        this.LoadPassengerLinkCallback(_passengerDtlRp, GetAdditionalExpensesResultData?.wPersonRid);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingAirTicket, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pBookingRid));
            }

            return hasError;
        }

        private GetBookingRp LoadBookingData(long pBookingRid) {
            var _rt = new GetBookingRt() {
                pBookingId = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetBooking(_rt);
        }

        private bool LoadBookingDataCallback(GetBookingRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        BookingResultData = _rp.wLst.First();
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

        private GetAdditionalExpenseRp LoadAdditionalExpense(long pBookingRid) {
            var _rt = new GetAdditionalExpenseRt() {
                pwBookingId = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetAdditionalExpense(_rt);
        }

        private bool LoadAdditionalExpenseCallback(GetAdditionalExpenseRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        GetAdditionalExpensesResultData = _rp.wLst.First();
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
            var _rt = new GeteVoucherRt() {
                pwBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GeteVoucher(_rt);
        }

        private void LoadVoucherDataCallback(GeteVoucherRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                UcAdditionalExpensesDtlVM.VoucherLstData = new ObservableCollection<VoucherDetails>(_rp.wLst.Select(item =>
                        new VoucherDetails {
                            RowID = item.RowID,
                            wBookingRid = item.wBookingRid,
                            wVoucherRid = item.wVoucherRid,
                            wVoucherNo = item.wVoucherNo,
                            wVoucherType = item.wVoucherType,
                            wAmount = item.wAmount,
                            wServiceCounterName = item.wServiceCounterName,
                            wServiceCounterRid = item.wServiceCounterRid,
                            wLineGrp = item.wLineGrp,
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
                UcAdditionalExpensesDtlVM.VoucherLstData = new ObservableCollection<VoucherDetails>();
            }
        }

        private GetPassengerDetailsByBookingIdRp LoadPassengerLink(GetAdditionalExpenseResult getAdditionalExpenseResult, string pPageActionType) {
            if (getAdditionalExpenseResult == null
                || getAdditionalExpenseResult.wBookingRid <= 0
                || getAdditionalExpenseResult.wBookingRefRid <= 0
                || string.IsNullOrWhiteSpace(getAdditionalExpenseResult.wPersonRid) // 沒有關聯到客人，不Call api
                || getAdditionalExpenseResult.wPersonRid == "0"
                || getAdditionalExpenseResult.wPersonRid == "-1"
                || (!string.IsNullOrEmpty(getAdditionalExpenseResult.wBookingType) && getAdditionalExpenseResult.wBookingRid == getAdditionalExpenseResult.wBookingRefRid)
                || (string.Compare(pPageActionType, "additionalexpensedetails", true) == 0))
                return null;

            long _bookingRid = getAdditionalExpenseResult.wBookingRid;
            string _bookingType = getAdditionalExpenseResult.wParentBookingType;

            if (getAdditionalExpenseResult.wParentBookingType == "CHK_IN_SVC")
                _bookingType = "CS";
            else if (getAdditionalExpenseResult.wParentBookingType == "TOUR")
                _bookingType = "TOURGUIDE";
            else if (getAdditionalExpenseResult.wParentBookingType == "HOTEL")
                _bookingRid = getAdditionalExpenseResult.wRoomBookingRid;


            var _rt = new GetPassengerDetailsByBookingIdRt() {
                pBookingRid = _bookingRid,
                pwType = _bookingType,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetPassengerDetailsId(_rt);
        }

        private void LoadPassengerLinkCallback(GetPassengerDetailsByBookingIdRp _rp, string pPersonRidStr) {
            if (_rp?.wLst?.Length > 0 && !string.IsNullOrWhiteSpace(pPersonRidStr)) {
                string[] bookingType = new[] { "AIRTICKET", "CS", "HELI", "FERRY", "TRAVEL_PACKAGE", "PP", "VISA", "PICKUPSERVICE", "TOURGUIDE", "HOTEL" };
                foreach (var result in _rp.wLst) {
                    result.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == result.wPersonRole.Trim())?.wTitle;
                    result.wPersonTravelDocTypeName = bookingType.Contains(result.wPersonTravelDocTypeName) ? result.wPersonTravelDocTypeName : SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "ID_TYPE" && x.wCode == result.wPersonTravelDocTypeName.Trim())?.wTitle;
                }

                //过滤非本消费的客户
                UcAdditionalExpensesDtlVM.RelatedPassengerBookingTicketNo = _rp.wLst?.Where(item => pPersonRidStr.Contains(item.wPersonRid.ToString()) == true).Select(item => new GetPassengerDetailsByBookingId_BookingResult {
                    ExtensionData = item.ExtensionData,
                    RowID = item.RowID,
                    wAccount = item.wAccount,
                    wAgentCode_Display = item.wAgentCode_Display,
                    wAirlineId = item.wAirlineId,
                    wAirportTravelClass = item.wAirportTravelClass,
                    wAirTicketBookingRid = item.wAirTicketBookingRid,
                    wAirTicketGroupBookingRid = item.wAirTicketGroupBookingRid,
                    wAmount = item.wAmount,
                    wApplicationStatus = item.wApplicationStatus,
                    wApplicationType = item.wApplicationType,
                    wArrivalAirport = item.wArrivalAirport,
                    wArrivalTime = item.wArrivalTime,
                    wBookingRid = item.wBookingRid,
                    wCancelBy = item.wCancelBy,
                    wCancelDebitDt = item.wCancelDebitDt,
                    wCancelDt = item.wCancelDt,
                    wCancelReasonCd = item.wCancelReasonCd,
                    wCasinoCardRid = item.wCasinoCardRid,
                    wChangeOrderCount = item.wChangeOrderCount,
                    wChangeOrderStatus = item.wChangeOrderStatus,
                    wCheckInServiceBookingRid = item.wCheckInServiceBookingRid,
                    wCheckInServiceOrderNo = item.wCheckInServiceOrderNo,
                    wClientBookingId = item.wClientBookingId,
                    wClientTicketNo = item.wClientTicketNo,
                    wCName = item.wCName,
                    wCost = item.wCost,
                    wCrtBy = item.wCrtBy,
                    wCrtDt = item.wCrtDt,
                    wDepartFlightNo = item.wDepartFlightNo,
                    wDepartureAirport = item.wDepartureAirport,
                    wDepartureTime = item.wDepartureTime,
                    wDestination = item.wDestination,
                    wEName = item.wEName,
                    wExpiryDt = item.wExpiryDt,
                    wGender = item.wGender,
                    wIsLessThanHalfYear = item.wIsLessThanHalfYear,
                    wIsValidDateLessThanSixMnth = item.wIsValidDateLessThanSixMnth,
                    wIsWaiting = item.wIsWaiting,
                    wNickname = item.wNickname,
                    WOrderNo = item.WOrderNo,
                    wOtherReason = item.wOtherReason,
                    wPassengerBookingStatus = item.wPassengerBookingStatus,
                    wPassengerSeqNo = item.wPassengerSeqNo,
                    wPersonRid = item.wPersonRid,
                    wPersonRole = item.wPersonRole,
                    wPersonStatus = item.wPersonStatus,
                    wPersonTravelDocNo = item.wPersonTravelDocNo,
                    wPersonTravelDocRid = item.wPersonTravelDocRid,
                    wPersonTravelDocTypeName = item.wPersonTravelDocTypeName,
                    wPrivatePlaneBookingId = item.wPrivatePlaneBookingId,
                    wRecordCount = item.wRecordCount,
                    wRefNo = item.wRefNo,
                    wRefRid = item.wRefRid,
                    wRemark = item.wRemark,
                    wRequesterAcc = item.wRequesterAcc,
                    wReturnDepartureTime = item.wReturnDepartureTime,
                    wRoomBookingRid = item.wRoomBookingRid,
                    wRouteRid = item.wRouteRid,
                    wSeqNo = item.wSeqNo,
                    wStatus = item.wStatus,
                    wTakeOffDt = item.wTakeOffDt,
                    wType = item.wType,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt
                }).ToArray();
            }
        }

        private GetRoomBookingDetailsRp LoadRoomBookingData(long pRoomBookingRid) {
            var _rt = new GetRoomBookingDetailsRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pRoomBookingRID = pRoomBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pRoomBookingRid <= 0 ? null : __repository.GetRoomBookingDetails(_rt);
        }

        private void LoadRoomBookingDataCallback(GetRoomBookingDetailsRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                __getRoomBookingResult = _rp.wLst.First();
                RelatedBookingTicketNo = __getRoomBookingResult.wRefNo;
                UcAdditionalExpensesDtlVM.IsShowRoomBookingRelatedSection = true;
                UcAdditionalExpensesDtlVM.RoomNo = __getRoomBookingResult.wRoomNo;
                UcAdditionalExpensesDtlVM.CheckInDate = __getRoomBookingResult.wStartDate.ToString(ConstantString.STR_DATE);
                UcAdditionalExpensesDtlVM.CheckOutDate = __getRoomBookingResult.wEndtDate.ToString(ConstantString.STR_DATE);
                UcAdditionalExpensesDtlVM.RelatedBookingTicketNo = RelatedBookingTicketNo;
            }
        }
        #endregion

        #region Private Functions.

        private void UcAdditionalExpensesDtlVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesDtlViewModel" + "_" + e.PropertyName);
        }

        private void SetAdditionalExpensesDetails(GetAdditionalExpenseResult result) {
            ActionAdditionalExpensesResultData.pAdditionalExpenses.RowID = result.RowID;
            if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus == "C") {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "RF";
            } else {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "CL";
            }

            ActionAdditionalExpensesResultData.pAdditionalExpenses.wStatus = 'T';
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdDt = RollsMary.Share.Utils.Now;
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard;

            ActionAdditionalExpensesResultData.pBookingResult = new SetBookingResult();
            ActionAdditionalExpensesResultData.pBookingResult.RowID = result.bookingRowID;
            ActionAdditionalExpensesResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
        }

        private void SetBookingActivityLogForDelete(GetAdditionalExpenseResult result) {
            if (result == null) {
                return;
            }

            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "BOOKING_CATEGORY" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("ADDITIONALEXPENSES")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }

            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "ADDITIONALEXPENSES";
            }
        }

        private SeteVoucherResult[] LoadVoucher(long pBookingRid) {
            SeteVoucherResult[] list = null;
            if (pBookingRid > 0) {
                var response = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid, bIp = LoginInfo.wCurrentIp });
                list = response.wLst?.Select(item => new SeteVoucherResult {
                    RowID = item.RowID,
                    wBookingRid = item.wBookingRid,
                    wVoucherRid = item.wVoucherRid,
                    wStatus = "T",
                    wUpdBy = item.wUpdBy
                }).ToArray();
            }

            return list;
        }

        private async Task SetServiceCounterAndAccountForRelatedBooking(AdditionalExpenseServiceCounter pAddExpServiceCounter) {
            long wReqStrCounter = 0;
            long wDebitStrCounter = 0;
            long wDebitClientAccount = 0;
            long wClientRequested = 0;
            long wStaffRequested = 0;

            if (!string.IsNullOrEmpty(pAddExpServiceCounter.wReqStrCounter))
                wReqStrCounter = Convert.ToInt64(pAddExpServiceCounter.wReqStrCounter);

            if (!string.IsNullOrEmpty(pAddExpServiceCounter.wDebitStrCounter))
                wDebitStrCounter = Convert.ToInt64(pAddExpServiceCounter.wDebitStrCounter);

            if (!string.IsNullOrEmpty(pAddExpServiceCounter.wDebitClientAccount))
                wDebitClientAccount = Convert.ToInt64(pAddExpServiceCounter.wDebitClientAccount);

            if (!string.IsNullOrEmpty(pAddExpServiceCounter.wClientRequested))
                wClientRequested = Convert.ToInt64(pAddExpServiceCounter.wClientRequested);

            if (!string.IsNullOrEmpty(pAddExpServiceCounter.wStaffRequested))
                wStaffRequested = Convert.ToInt64(pAddExpServiceCounter.wStaffRequested);

            await UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(wDebitStrCounter, wReqStrCounter,
                       pAddExpServiceCounter.wAccountRequested, pAddExpServiceCounter.wDebitAccount, pAddExpServiceCounter.wAssistantBooker, pAddExpServiceCounter.wAssistantBookerPhn,
                       wClientRequested, pAddExpServiceCounter.wDepartmentRequested, wStaffRequested, wDebitClientAccount, pAddExpServiceCounter.wOwnerCode,
                       pAddExpServiceCounter.wAsstBookerEmail, pAddExpServiceCounter.wDeptFollwedCd, pAddExpServiceCounter.wStaffFollwedRid, pAddExpServiceCounter.wStaffTelephone,
                       pAddExpServiceCounter.wOwnerAuthTelephone, 0);
        }

        private void SetDefaultData() {
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = RollsMary.Share.Utils.Now;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
            UcAdditionalExpensesDtlVM.ExpenseStatusId = "P";
            if (string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.PaymentMethod))
                UcAdditionalExpensesDtlVM.OldPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod = "DA";
            UcAdditionalExpensesDtlVM.BookingRefNo = Lang.wBookingRefNo;
            UcAdditionalExpensesDtlVM.Currency = "HKD";
        }

        private bool ValidateCommonBooking() {
            if (!ValiAutoCompleteData()) return false;

            if (string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wDebitAccount)));
                return false;
            }

            string tempStatus = UcAdditionalExpensesDtlVM.ExpenseStatusId;
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                //确认消费时要check確認戶主/授權人 
                if (UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails?.wBookingStatus == "C" && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.AgentData.wType == "AGENT" && string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.cmbOwnerText)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wAccOwnerAuthorizer)));
                    return false;
                }
                if (string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested) || UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if ((!((!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid) : 0) > 0) && UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterAndAccount, " " + Lang.wTravelPackage)));
                    return false;
                }
            }

            if (tempStatus != "P") {
                if (UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterAndAccount, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterAndAccount, " " + Lang.txtDebitDate)));
                    return false;
                }
            }
            return true;
        }

        private bool ValiAutoCompleteData() {
            //要求同事
            if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                if (!string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName) && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst != null && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Where(obj => obj.wCName + obj.Ename == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName).ToList().Count == 0) {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedStaffReq = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName) && (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst == null || UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                    return false;
                }
            }
            //跟進同事
            if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectStaffFoll == null) {
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName) && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst != null && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst.Where(obj => obj.wCName + obj.Ename == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName).ToList().Count == 0) {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectStaffFoll = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName) && (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst == null || UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                    return false;
                }
            }
            //要求部門
            if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName) && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst != null && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName).ToList().Count == 0) {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDepartment = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName) && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                    return false;
                }
            }
            //跟進部門
            if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName) && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst != null && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName).ToList().Count == 0) {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptCd = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName) && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst == null) {
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                    return false;
                }
            }
            //扣數服務櫃檯
            if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDebitStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName) && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst != null && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName).ToList().Count == 0) {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDebitStrCounter = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName) && (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst == null || UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                    return false;
                }
            }
            //使用服務櫃檯
            if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName) && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst != null && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName).ToList().Count == 0) {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedRequestedStrCounter = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName) && (UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst == null || UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            //活動代碼
            if (UcAdditionalExpensesDtlVM.UcTravelPackageVM.SelectedEventCode == null && !string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeText)) {
                if (UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst?.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst.FirstOrDefault(obj => obj.Title.ToString() == UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeText.ToString()) == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
                }
            }
            //供應商
            if (UcAdditionalExpensesDtlVM.SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.SupplierName) && UcAdditionalExpensesDtlVM.SupplierLst != null && UcAdditionalExpensesDtlVM.SupplierLst.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.SupplierLst.Where(obj => obj.Title == UcAdditionalExpensesDtlVM.SupplierName).ToList().Count == 0) {
                        UcAdditionalExpensesDtlVM.SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.SelectedSupplier = UcAdditionalExpensesDtlVM.SupplierLst.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.SupplierName) && (UcAdditionalExpensesDtlVM.SupplierLst == null || UcAdditionalExpensesDtlVM.SupplierLst.Count == 0)) {
                    UcAdditionalExpensesDtlVM.SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //消費類型
            if (UcAdditionalExpensesDtlVM.ExpenseTypeOption == null) {
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.ExpenseTypeTextName) && UcAdditionalExpensesDtlVM.ExpenseTypeLst != null && UcAdditionalExpensesDtlVM.ExpenseTypeLst.Count > 0) {
                    if (UcAdditionalExpensesDtlVM.ExpenseTypeLst.Where(obj => obj.Title == UcAdditionalExpensesDtlVM.ExpenseTypeTextName).ToList().Count == 0) {
                        UcAdditionalExpensesDtlVM.ExpenseTypeTextName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgExpenseTypeError);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.ExpenseTypeOption = UcAdditionalExpensesDtlVM.ExpenseTypeLst.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.ExpenseTypeTextName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.ExpenseTypeTextName) && (UcAdditionalExpensesDtlVM.ExpenseTypeLst == null || UcAdditionalExpensesDtlVM.ExpenseTypeLst.Count == 0)) {
                    UcAdditionalExpensesDtlVM.ExpenseTypeTextName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgExpenseTypeError);
                    return false;
                }
            }
            //餐廳
            if (UcAdditionalExpensesDtlVM.RestaurantOption == null) {
                Provider.RestaurantOptionProvider _restauranOptionLst = UcAdditionalExpensesDtlVM.RestaurantOptionProvider;
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.RestaurantName) && _restauranOptionLst.RestaurantTypeList != null) {
                    if (!_restauranOptionLst.RestaurantTypeList.Where(w => w.Title == UcAdditionalExpensesDtlVM.RestaurantName).Any()) {
                        UcAdditionalExpensesDtlVM.RestaurantName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.RestaurantOption = _restauranOptionLst.RestaurantTypeList.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.RestaurantName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.RestaurantName) && (_restauranOptionLst.RestaurantTypeList == null)) {
                    UcAdditionalExpensesDtlVM.RestaurantName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                    return false;
                }
            }
            //spa
            if (UcAdditionalExpensesDtlVM.SpaOption == null) {
                Provider.SpaOptionProvider _spaTypeList = UcAdditionalExpensesDtlVM.SpaOptionProvider;
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.SpaName) && _spaTypeList.SpaTypeList != null) {
                    if (!_spaTypeList.SpaTypeList.Where(w => w.Title == UcAdditionalExpensesDtlVM.SpaName).Any()) {
                        UcAdditionalExpensesDtlVM.SpaName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSpaError);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.SpaOption = _spaTypeList.SpaTypeList.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.SpaName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.SpaName) && (_spaTypeList.SpaTypeList == null)) {
                    UcAdditionalExpensesDtlVM.SpaName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSpaError);
                    return false;
                }
            }
            return true;
        }

        private bool ValidateAdditionalExpensesDtl() {
            //status is 'P'  not need checking
            if ((UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus ?? "p") != "P") {
                if (UcAdditionalExpensesDtlVM == null || UcAdditionalExpensesDtlVM.AdditionalExpensesModel == null || UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wBookingDetails)));
                    return false;
                }

                string strStatus = UcAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails?.wBookingStatus ?? "P";

                if (strStatus != "P" && strStatus != "CL" && strStatus != "UQ" && strStatus != "RF") {
                    if (string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.PaymentMethod) || UcAdditionalExpensesDtlVM.PaymentMethod.Trim() == "") {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                        return false;
                    }
                    if (UcAdditionalExpensesDtlVM.PaymentMethod == "GC" && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wStaffReqForBooking)));
                        return false;
                    }
                    //現在成本可以為負數
                    // else if (ucAdditionalExpensesDtlVM.Cost < 0) {
                    // ShowMessage(DialogType.Caution, Lang.msgCostMustBeGreaterThanZero);
                    // return false;
                    // }
                    if (string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.ExpenseStatusId) || UcAdditionalExpensesDtlVM.ExpenseStatusId.Trim() == "")
                        UcAdditionalExpensesDtlVM.ExpenseStatusId = "P";
                    if (string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.ReceiptNo)) {
                        UcAdditionalExpensesDtlVM.ReceiptNo = string.Empty;
                    }
                }
                if (UcAdditionalExpensesDtlVM.ExpenseTypeId <= 0 && strStatus != "CL" && strStatus != "UQ") {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wAddExp, " " + Lang.msgExpenseTypeError)));
                    return false;
                } else if (!UcAdditionalExpensesDtlVM.UcDebitDateVM.ValidateCancelStatus(strStatus, Lang.wAddExp)) {
                    return false;
                }
            }

            return true;
        }

        private SetBookingResult SetBookingDetailObject() {
            ActionAdditionalExpensesResultData.pBookingResult.wRefNo = this.BookingResultData?.wRefNo;

            ActionAdditionalExpensesResultData.pBookingResult.wGUID = Guid.NewGuid();
            ActionAdditionalExpensesResultData.pBookingResult.wBookingType = BookingType.ADDITIONALEXPENSES.ToString();

            ActionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter);
            ActionAdditionalExpensesResultData.pBookingResult.wReqCounterRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter == "" ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter);
            ActionAdditionalExpensesResultData.pBookingResult.wAgentCode = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;

            ActionAdditionalExpensesResultData.pBookingResult.wReqAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAccountRequested;

            ActionAdditionalExpensesResultData.pBookingResult.wDebitAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount;
            ActionAdditionalExpensesResultData.pBookingResult.wApprovalAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerCode;

            ActionAdditionalExpensesResultData.pBookingResult.wReqCustomerRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested == "" ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested);
            ActionAdditionalExpensesResultData.pBookingResult.wDebitCustomerRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount == "" ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount);

            ActionAdditionalExpensesResultData.pBookingResult.wReqDepartment = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested;

            ActionAdditionalExpensesResultData.pBookingResult.wReqUserRid = 0;
            ActionAdditionalExpensesResultData.pBookingResult.wReqUserRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested);

            ActionAdditionalExpensesResultData.pBookingResult.wAsstBooker = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText == null ? "" : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText;
            ActionAdditionalExpensesResultData.pBookingResult.wAssBookerTel = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? "" : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn;
            ActionAdditionalExpensesResultData.pBookingResult.wDepositAmt = new[] { "C", "CL", "UQ", "RF" }.Contains(UcAdditionalExpensesDtlVM.ExpenseStatusId) ? 0 : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt;
            ActionAdditionalExpensesResultData.pBookingResult.wDepositDebitDt = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            ActionAdditionalExpensesResultData.pBookingResult.wBookingStatus = UcAdditionalExpensesDtlVM.ExpenseStatusId;

            ActionAdditionalExpensesResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionAdditionalExpensesResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;

            ActionAdditionalExpensesResultData.pBookingResult.wDebitDt = (DateTime)UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate;
            ActionAdditionalExpensesResultData.pBookingResult.wExpDt = (DateTime)UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime;
            ActionAdditionalExpensesResultData.pBookingResult.wGiftReasonCd = UcAdditionalExpensesDtlVM.SelectedGiftReasonCd;

            ActionAdditionalExpensesResultData.pBookingResult.wOtherReason = string.Empty;
            if (new string[] { "RF", "CL" }.Contains(UcAdditionalExpensesDtlVM.ExpenseStatusId)) {
                ActionAdditionalExpensesResultData.pBookingResult.wCancelDt = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate;
                ActionAdditionalExpensesResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
                ActionAdditionalExpensesResultData.pBookingResult.wCancelReasonCd = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason;
                ActionAdditionalExpensesResultData.pBookingResult.wOtherReason = UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason == null ? string.Empty : UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason;
                if (UcAdditionalExpensesDtlVM.ExpenseStatusId == "RF") {
                    ActionAdditionalExpensesResultData.pBookingResult.wCancelDebitDt = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate;
                }
            }

            ActionAdditionalExpensesResultData.pBookingResult.wUseTravelPkg = ((UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';
            ActionAdditionalExpensesResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid) || !UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid);
            ActionAdditionalExpensesResultData.pBookingResult.wEventCodeRid = UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid == 0 ? 0 : UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid;

            ActionAdditionalExpensesResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionAdditionalExpensesResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone;
            ActionAdditionalExpensesResultData.pBookingResult.wStaffFollwedRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionAdditionalExpensesResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionAdditionalExpensesResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone;

            return ActionAdditionalExpensesResultData.pBookingResult;
        }

        private void SetAdditionalExpensesDetails() {
            if (UcAdditionalExpensesDtlVM != null && UcAdditionalExpensesDtlVM.AdditionalExpensesModel != null && UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails != null) {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.RowID = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wRoomBookingRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid > 0 ? UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid : -1;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingRefRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid; // for this Additional Exp wBookingRefRid = wBookingId
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wUnqualifiedRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wStatus = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCost = UcAdditionalExpensesDtlVM.Cost;

                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode = UcAdditionalExpensesDtlVM.Currency;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wExpAmt = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wExpenseSubtype = UcAdditionalExpensesDtlVM.ExpenseSubTypeId;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wExpenseType = UcAdditionalExpensesDtlVM.ExpenseTypeId;

                if (UcAdditionalExpensesDtlVM.IsUseBlackCard == '\0') {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wIsUseBlackCard = 'N';
                } else {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wIsUseBlackCard = UcAdditionalExpensesDtlVM.IsUseBlackCard;
                }

                ActionAdditionalExpensesResultData.pAdditionalExpenses.wOrderNo = UcAdditionalExpensesDtlVM.OrderNo;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wReceiptNo = UcAdditionalExpensesDtlVM.ReceiptNo;
                if (UcAdditionalExpensesDtlVM.IsShowExpenseTypeSetting) {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wSpaRid = UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? -1 : UcAdditionalExpensesDtlVM.ExpenseTypeSettingId;
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wRestaurantRid = UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? UcAdditionalExpensesDtlVM.ExpenseTypeSettingId : -1;
                } else {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wSpaRid = -1;
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wRestaurantRid = -1;
                }

                ActionAdditionalExpensesResultData.pAdditionalExpenses.wTravelAgencyRid = UcAdditionalExpensesDtlVM.TravelAgencyRid;

                if (string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.Remarks)) {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wRemark = "";
                } else {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wRemark = UcAdditionalExpensesDtlVM.Remarks;
                }

                if (string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.ReceiptNo)) {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wReceiptNo = string.Empty;
                } else {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wReceiptNo = UcAdditionalExpensesDtlVM.ReceiptNo;
                }

                ActionAdditionalExpensesResultData.pAdditionalExpenses.wSeqNo = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = UcAdditionalExpensesDtlVM.ExpenseStatusId;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wTotalAmt = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wTotalAmt = UcAdditionalExpensesDtlVM.TotalAmoumt;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCrtBy = base.UpdateUserRid ?? 0;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCrtDt = RollsMary.Share.Utils.Now;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdBy = base.UpdateUserRid ?? 0;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdDt = RollsMary.Share.Utils.Now;
                AdditionalExpensesSetDefault();
            }
        }

        private void SetVoucherList() {
            if (UcAdditionalExpensesDtlVM != null && UcAdditionalExpensesDtlVM.VoucherLstData != null && UcAdditionalExpensesDtlVM.VoucherLstData.Count > 0) {
                List<SeteVoucherResult> tmpSeteVoucherResult = new List<SeteVoucherResult>();
                SeteVoucherResult seteVoucherResult = null;

                foreach (VoucherDetails item in UcAdditionalExpensesDtlVM.VoucherLstData) {
                    seteVoucherResult = new SeteVoucherResult();
                    seteVoucherResult.RowID = item.RowID;
                    seteVoucherResult.wVoucherRid = item.wVoucherRid;
                    seteVoucherResult.wVoucherNo = item.wVoucherNo;
                    seteVoucherResult.wVoucherType = item.wVoucherType;
                    seteVoucherResult.wAmount = item.wAmount;
                    seteVoucherResult.wServiceCounterName = item.wServiceCounterName;
                    seteVoucherResult.wServiceCounterRid = item.wServiceCounterRid;
                    seteVoucherResult.wLineGrp = item.wLineGrp;
                    seteVoucherResult.wCurrCode = item.wCurrCode;
                    seteVoucherResult.wRemark = item.wRemark;
                    seteVoucherResult.wTicketType = item.wTicketType;
                    seteVoucherResult.wSeqNo = item.wSeqNo;
                    seteVoucherResult.wStatus = item.wStatus;
                    seteVoucherResult.wCrtDt = item.wCrtDt;
                    seteVoucherResult.wCrtBy = item.wCrtBy;
                    seteVoucherResult.wUpdBy = item.wUpdBy;
                    seteVoucherResult.wUpdDt = item.wUpdDt;
                    seteVoucherResult.wBookingRid = item.wBookingRid;

                    tmpSeteVoucherResult.Add(seteVoucherResult);
                }

                ActionAdditionalExpensesResultData.pVoucherResult = tmpSeteVoucherResult.ToArray();
            }
        }

        private void SetBookingActivityLog() {
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "BOOKING_CATEGORY" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("ADDITIONALEXPENSES"))
                        wCategory = item.wCode;
                }
            }

            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "ADDITIONALEXPENSES";
            }
        }

        private void SetBookingActivityLogForUpdate() {
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "BOOKING_CATEGORY").ToList()) {
                    if (item.wTitle.ToUpper().Equals("ADDITIONALEXPENSES")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }

            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "ADDITIONALEXPENSES";
            }
        }

        private async Task UpdateBookingDetailData() {
            if (BookingResultData != null) {
                ActionAdditionalExpensesResultData.pBookingResult.RowID = BookingResultData.RowID;
                ActionAdditionalExpensesResultData.pBookingResult.wApprovalAgentCodeIn = BookingResultData.wApprovalAgentCodeIn;
                ActionAdditionalExpensesResultData.pBookingResult.wAssBookerTel = BookingResultData.wAssBookerTel;
                ActionAdditionalExpensesResultData.pBookingResult.wAsstBooker = BookingResultData.wAsstBooker;
                ActionAdditionalExpensesResultData.pBookingResult.wBookingType = BookingResultData.wBookingType;
                ActionAdditionalExpensesResultData.pBookingResult.wCancelBy = BookingResultData.wCancelBy;
                ActionAdditionalExpensesResultData.pBookingResult.wCancelDebitDt = BookingResultData.wCancelDebitDt;
                ActionAdditionalExpensesResultData.pBookingResult.wCancelDt = BookingResultData.wCancelDt;
                ActionAdditionalExpensesResultData.pBookingResult.wCancelReasonCd = BookingResultData.wCancelReasonCd;
                ActionAdditionalExpensesResultData.pBookingResult.wOtherReason = BookingResultData.wOtherReason == null ? string.Empty : BookingResultData.wOtherReason;
                ActionAdditionalExpensesResultData.pBookingResult.wCrtBy = BookingResultData.wCrtBy;
                ActionAdditionalExpensesResultData.pBookingResult.wCrtDt = BookingResultData.wCrtDt;
                ActionAdditionalExpensesResultData.pBookingResult.wDebitAgentCodeIn = BookingResultData.wDebitAgentCodeIn;
                ActionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid = BookingResultData.wDebitCounterRid;
                ActionAdditionalExpensesResultData.pBookingResult.wDebitCustomerRid = BookingResultData.wDebitCustomerRid;
                ActionAdditionalExpensesResultData.pBookingResult.wDebitDt = BookingResultData.wDebitDt;
                ActionAdditionalExpensesResultData.pBookingResult.wExpDt = BookingResultData.wExpDt;
                ActionAdditionalExpensesResultData.pBookingResult.wGUID = BookingResultData.wGUID;
                ActionAdditionalExpensesResultData.pBookingResult.wRefNo = BookingResultData.wRefNo;
                ActionAdditionalExpensesResultData.pBookingResult.wReqAgentCodeIn = BookingResultData.wReqAgentCodeIn;
                ActionAdditionalExpensesResultData.pBookingResult.wReqCounterRid = BookingResultData.wReqCounterRid;
                ActionAdditionalExpensesResultData.pBookingResult.wReqCustomerRid = BookingResultData.wReqCustomerRid;
                ActionAdditionalExpensesResultData.pBookingResult.wReqDepartment = BookingResultData.wReqDepartment;
                ActionAdditionalExpensesResultData.pBookingResult.wReqUserRid = BookingResultData.wReqUserRid;
                ActionAdditionalExpensesResultData.pBookingResult.wUpdBy = BookingResultData.wUpdBy;
                ActionAdditionalExpensesResultData.pBookingResult.wUpdDt = BookingResultData.wUpdDt;

                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitAccount = BookingResultData.wDebitAgentCodeIn;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitStrCounter = BookingResultData.wDebitCounterRid.ToString();
                await UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid, BookingResultData.wStaffTelephone,
                    BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);

                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                //UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = string.IsNullOrEmpty(BookingResultData.wExpDateTime) ? BookingResultData.wExpDt : Convert.ToDateTime(BookingResultData.wExpDateTime);
                UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = UcAdditionalExpensesDtlVM.ExpenseStatusId;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                UcAdditionalExpensesDtlVM.SelectedGiftReasonCd = BookingResultData.wGiftReasonCd;

                ActionAdditionalExpensesResultData.pBookingResult.wCancelReasonCd = BookingResultData.wCancelReasonCd;

                //Assign Travel Package Id
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst != null && UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst.Count > 0 && UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid > 0) {
                    UcAdditionalExpensesDtlVM.UcTravelPackageVM.SelectedEventCode = UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid.ToString());
                }
            }
        }

        private void UpdateAdditionalExpenseData() {
            if (GetAdditionalExpensesResultData != null && UcAdditionalExpensesDtlVM != null && UcAdditionalExpensesDtlVM.AdditionalExpensesModel != null && UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails != null) {
                // Not Finished, Pls don't delete, by Alfred
                if (!ParamIn.bActionType.Equals(ActionType.COPY)) {
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID = GetAdditionalExpensesResultData.RowID;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo = GetAdditionalExpensesResultData.wSeqNo;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = GetAdditionalExpensesResultData.wBookingStatus;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus = GetAdditionalExpensesResultData.wStatus;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = GetAdditionalExpensesResultData.wBookingStatus;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdBy = GetAdditionalExpensesResultData.wUpdBy;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdDt = GetAdditionalExpensesResultData.wUpdDt;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtDt = GetAdditionalExpensesResultData.wCrtDt;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtBy = GetAdditionalExpensesResultData.wCrtBy;

                    UcAdditionalExpensesDtlVM.ExpenseStatusId = GetAdditionalExpensesResultData.wBookingStatus;
                    //ucAdditionalExpensesDtlVM.ExpenseStatusName = GetAdditionalExpensesResultData.wBookingStatus;
                }

                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.PaymentMethodName = GetAdditionalExpensesResultData.wPaymentMethod;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = GetAdditionalExpensesResultData.wBookingRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid = GetAdditionalExpensesResultData.wRoomBookingRid > 0 ? GetAdditionalExpensesResultData.wRoomBookingRid : -1;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid = GetAdditionalExpensesResultData.wBookingRefRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost = GetAdditionalExpensesResultData.wCost;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCurrcode = GetAdditionalExpensesResultData.wCurrcode;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitAccount = GetAdditionalExpensesResultData.wAgentCode_Display;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitClient = GetAdditionalExpensesResultData.wDebitClientName;
                //ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitDate = GetAdditionalExpensesResultData.wDebitDt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitServiceCounter = GetAdditionalExpensesResultData.wDebitServiceCounter;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = GetAdditionalExpensesResultData.wExpAmt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtype = GetAdditionalExpensesResultData.wExpenseSubtype;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtypeName = GetAdditionalExpensesResultData.wExpenseSubtypeName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseType = GetAdditionalExpensesResultData.wExpenseType;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseTypeName = GetAdditionalExpensesResultData.wExpenseTypeName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard = GetAdditionalExpensesResultData.wIsUseBlackCard;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = GetAdditionalExpensesResultData.wOrderNo;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wPaymentMethod = GetAdditionalExpensesResultData.wPaymentMethod;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo = GetAdditionalExpensesResultData.wReceiptNo;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks = GetAdditionalExpensesResultData.wRemark;

                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = GetAdditionalExpensesResultData.wTotalAmt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid = Convert.ToInt64(GetAdditionalExpensesResultData.wSpaRid <= 0 ? -1 : GetAdditionalExpensesResultData.wSpaRid);
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid = Convert.ToInt64(GetAdditionalExpensesResultData.wRestaurantRid <= 0 ? -1 : GetAdditionalExpensesResultData.wRestaurantRid);
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid = GetAdditionalExpensesResultData.wTravelAgencyRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid = GetAdditionalExpensesResultData.wUnqualifiedRid;
                //ActionAdditionalExpensesResultData.pAdditionalExpenses.wStatus = ucAdditionalExpensesDtlVM.ExpenseStatusId;
                UcAdditionalExpensesDtlVM.ExpenseStatusId = GetAdditionalExpensesResultData.wBookingStatus;

                UcAdditionalExpensesDtlVM.OldPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod = GetAdditionalExpensesResultData.wPaymentMethod;
                UcAdditionalExpensesDtlVM.PaymentMethodName = GetAdditionalExpensesResultData.wPaymentMethod;

                UcAdditionalExpensesDtlVM.ExpenseTypeId = GetAdditionalExpensesResultData.wExpenseType;
                UcAdditionalExpensesDtlVM.ExpenseTypeName = GetAdditionalExpensesResultData.wExpenseTypeName;
                if (UcAdditionalExpensesDtlVM.ExpenseTypeLst != null && UcAdditionalExpensesDtlVM.ExpenseTypeLst.Count > 0 && UcAdditionalExpensesDtlVM.ExpenseTypeId > 0) {
                    UcAdditionalExpensesDtlVM.ExpenseTypeOption = UcAdditionalExpensesDtlVM.ExpenseTypeLst.Where(obj => obj.Key == UcAdditionalExpensesDtlVM.ExpenseTypeId.ToString()).FirstOrDefault();
                }

                UcAdditionalExpensesDtlVM.ExpenseSubTypeId = GetAdditionalExpensesResultData.wExpenseSubtype;
                UcAdditionalExpensesDtlVM.ExpenseSubTypeName = GetAdditionalExpensesResultData.wExpenseSubtypeName;
                if (UcAdditionalExpensesDtlVM.IsShowExpenseTypeSetting) {
                    if (UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant) {
                        UcAdditionalExpensesDtlVM.ExpenseTypeSettingId = Convert.ToInt64(GetAdditionalExpensesResultData.wRestaurantRid);
                    } else {
                        UcAdditionalExpensesDtlVM.ExpenseTypeSettingId = Convert.ToInt64(GetAdditionalExpensesResultData.wSpaRid);
                    }
                }

                UcAdditionalExpensesDtlVM.Currency = GetAdditionalExpensesResultData.wCurrcode;

                UcAdditionalExpensesDtlVM.TotalAmoumt = GetAdditionalExpensesResultData.wTotalAmt;
                UcAdditionalExpensesDtlVM.ExpAmount = GetAdditionalExpensesResultData.wExpAmt;

                UcAdditionalExpensesDtlVM.RefreshAdditionalExpensesDtlModel(UcAdditionalExpensesDtlVM.AdditionalExpensesModel);

                UcAdditionalExpensesDtlVM.OrderNo = GetAdditionalExpensesResultData.wOrderNo;
                UcAdditionalExpensesDtlVM.TravelAgencyRid = GetAdditionalExpensesResultData.wTravelAgencyRid;
                if (UcAdditionalExpensesDtlVM.SupplierLst != null && UcAdditionalExpensesDtlVM.SupplierLst.Count > 0 && UcAdditionalExpensesDtlVM.TravelAgencyRid > 0) {
                    UcAdditionalExpensesDtlVM.SelectedSupplier = UcAdditionalExpensesDtlVM.SupplierLst.Where(obj => obj.Key == UcAdditionalExpensesDtlVM.TravelAgencyRid.ToString()).FirstOrDefault();
                }

                UcAdditionalExpensesDtlVM.Remarks = GetAdditionalExpensesResultData.wRemark;
                UcAdditionalExpensesDtlVM.IsUseBlackCard = GetAdditionalExpensesResultData.wIsUseBlackCard;
                UcAdditionalExpensesDtlVM.Cost = GetAdditionalExpensesResultData.wCost;
            }
        }

        private bool CheckBookingDetailChange() {
            if (__oldAdditionalExpenseResult.wReceiptNo == null)
                __oldAdditionalExpenseResult.wReceiptNo = string.Empty;
            if (__oldAdditionalExpenseResult.RowID != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID)
                return true;
            else if (__oldAdditionalExpenseResult.wCost != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost)
                return true;
            else if (__oldAdditionalExpenseResult.wCurrcode != UcAdditionalExpensesDtlVM.Currency)
                return true;
            else if (__oldAdditionalExpenseResult.wExpAmt != UcAdditionalExpensesDtlVM.ExpAmount)
                return true;
            else if (__oldAdditionalExpenseResult.wExpenseSubtype != UcAdditionalExpensesDtlVM.ExpenseSubTypeId)
                return true;
            else if (__oldAdditionalExpenseResult.wExpenseType != UcAdditionalExpensesDtlVM.ExpenseTypeId)
                return true;
            else if (__oldAdditionalExpenseResult.wIsUseBlackCard != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard)
                return true;
            else if (__oldAdditionalExpenseResult.wOrderNo != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo)
                return true;
            else if (__oldAdditionalExpenseResult.wPaymentMethod != UcAdditionalExpensesDtlVM.PaymentMethod)
                return true;
            else if (UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo != null && __oldAdditionalExpenseResult.wReceiptNo != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo)
                return true;
            else if (__oldAdditionalExpenseResult.wRemark != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks)
                return true;
            else if (__oldAdditionalExpenseResult.wSeqNo != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo)
                return true;
            else if (__oldAdditionalExpenseResult.wBookingStatus != UcAdditionalExpensesDtlVM.ExpenseStatusId)
                return true;
            else if (__oldAdditionalExpenseResult.wTotalAmt != UcAdditionalExpensesDtlVM.TotalAmoumt)
                return true;
            else if (__oldAdditionalExpenseResult.wSpaRid != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid)
                return true;
            else if (__oldAdditionalExpenseResult.wRestaurantRid != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid)
                return true;
            else if (__oldAdditionalExpenseResult.wTravelAgencyRid != UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid)
                return true;
            return false;
        }

        private void SetOldValues() {
            if (__oldAdditionalExpenseResult == null)
                __oldAdditionalExpenseResult = (GetAdditionalExpenseResult)RollsMary.Share.Utils.CloneObject(GetAdditionalExpensesResultData);
            __oldAdditionalExpenseResult.RowID = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID;
            __oldAdditionalExpenseResult.wCost = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost;
            __oldAdditionalExpenseResult.wCurrcode = UcAdditionalExpensesDtlVM.Currency;
            __oldAdditionalExpenseResult.wExpAmt = UcAdditionalExpensesDtlVM.ExpAmount;
            __oldAdditionalExpenseResult.wExpenseSubtype = UcAdditionalExpensesDtlVM.ExpenseSubTypeId;
            __oldAdditionalExpenseResult.wExpenseType = UcAdditionalExpensesDtlVM.ExpenseTypeId;
            __oldAdditionalExpenseResult.wIsUseBlackCard = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard;
            __oldAdditionalExpenseResult.wOrderNo = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo;
            __oldAdditionalExpenseResult.wPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod;
            __oldAdditionalExpenseResult.wReceiptNo = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo;
            __oldAdditionalExpenseResult.wRemark = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks;
            __oldAdditionalExpenseResult.wSeqNo = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo;
            __oldAdditionalExpenseResult.wBookingStatus = UcAdditionalExpensesDtlVM.ExpenseStatusId;
            __oldAdditionalExpenseResult.wTotalAmt = UcAdditionalExpensesDtlVM.TotalAmoumt;
            __oldAdditionalExpenseResult.wSpaRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid;
            __oldAdditionalExpenseResult.wRestaurantRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid;
            __oldAdditionalExpenseResult.wTravelAgencyRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid;
            __oldVoucherLstData = UcAdditionalExpensesDtlVM.VoucherLstData;
        }

        private bool CheckVoucherChanges() {
            // Voucher check
            if (__oldVoucherLstData == null && UcAdditionalExpensesDtlVM.VoucherLstData != null && UcAdditionalExpensesDtlVM.VoucherLstData.Count > 0)
                return true;
            if (__oldVoucherLstData != null && UcAdditionalExpensesDtlVM.VoucherLstData != null && __oldVoucherLstData.Count != UcAdditionalExpensesDtlVM.VoucherLstData.Count)
                return true;
            return false;
        }

        #endregion

        private void AdditionalExpensesSetDefault() {
            if (string.IsNullOrEmpty(ActionAdditionalExpensesResultData.pAdditionalExpenses.wOrderNo)) {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wOrderNo = "";
            }

            if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wExpenseSubtype <= 0) {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wExpenseSubtype = 0;
            }
        }

        #region allbookingPopUp

        private GetBookingAirTicketResult LoadAirTicket() {
            var request = new GetBookingAirTicketRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                pBookingRid = GetAdditionalExpensesResultData.wBookingRid,
                bIp = LoginInfo.wCurrentIp
            };
            var response = __repository.GetBookingAirTicket(request);
            return response.msg == "OK" ? response.wLst?.FirstOrDefault() : null;
        }

        private GetBookingHeliResult LoadHeliTicket() {
            var request = new GetBookingHeliRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                pBookingRefRid = GetAdditionalExpensesResultData.wBookingRid,
                bIp = LoginInfo.wCurrentIp
            };
            var response = __repository.GetBookingHeli(request);
            return response.msg == "OK" ? response.wLst?.FirstOrDefault() : null;
        }

        private async void OpenPassengerPopup(object pRecord) {
            GetPassengerDetailsByBookingId_BookingResult result = Utils.CopyTo<object, GetPassengerDetailsByBookingId_BookingResult>(pRecord);
            UcPassengerInfoModel passenger = SetPassengerInfoDetails(result);

            this.IsBusy = true;
            switch (passenger.BookingType) {
                case BookingType.AIRTICKET:
                    GetBookingAirTicketResult airTicket = await Task.Factory.StartNew(() => this.LoadAirTicket());
                    if (airTicket != null) {
                        passenger.BookingFlightTypeName = Utils.GetLookupList("AIR_TICKET_TYPE").FirstOrDefault(x => x.Key == airTicket.wFlightType)?.Title;
                        passenger.Currency = Utils.GetLookupList("CURRENCY", false).FirstOrDefault(x => x.Key == airTicket.wCurrCode)?.Title;
                    }

                    break;
                case BookingType.HELI:
                    this.IsBusy = true;
                    GetBookingHeliResult heliTicket = await Task.Factory.StartNew(() => this.LoadHeliTicket());
                    if (heliTicket != null) {
                        passenger.wRouteRid = heliTicket.wRouteRid;
                        passenger.wTicketPrice = heliTicket.wUnitAmt;
                        passenger.wDepartDt = heliTicket.wDepartDt;
                    }

                    break;
                default:
                    break;
            }

            this.IsBusy = false;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = passenger;
            _param.bMsg = BookingType.AIRTICKET.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
        }

        private async void OpenBookingPopup() {
            this.IsBusy = true;
            try {
                if (GetAdditionalExpensesResultData == null || string.IsNullOrEmpty(GetAdditionalExpensesResultData.wBookingType) || GetAdditionalExpensesResultData.wBookingRid <= 0) {
                    return;
                }

                // 相關訂務 pBookingRefRid = eBooking.RowID
                long pBookingRefRid = GetAdditionalExpensesResultData.wBookingRid;

                if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("heli")) {
                    GetBookingHeliResult result = await Task.Factory.StartNew(() => this.LoadHeliTicket());
                    this.IsBusy = false;
                    if (result != null) {
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST };
                        CreatePopup(typeof(BookingHeliDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("airticket")) {
                    this.IsBusy = false;
                    // 只需要傳機票wBookingRid，不需要在此處再get一次機票Detail
                    ModelBase _param = new ModelBase() { bRowID = pBookingRefRid, bData = null, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGAIRTICKETLST };
                    CreatePopup(typeof(BookingAirTicketDtlView), "", _param, true, ActionType.UPDATE);
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("ferry")) {
                    GetBookingFerryRt _rt = new GetBookingFerryRt() {
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRefRid = GetAdditionalExpensesResultData.wBookingRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetBookingFerryRp _ul = await __repository.GetBookingFerryAsync(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingFerryResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGAIRTICKETLST };
                        CreatePopup(typeof(BookingFerryDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("showticket")) {
                    GetShowTicketBookingLstRt _rt = new GetShowTicketBookingLstRt() {
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRefRid = GetAdditionalExpensesResultData.wBookingRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetShowTicketBookingInfoRp _ul = await __repository.GetShowTicketBookingAsync(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingShowTicketResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETLST };
                        CreatePopup(typeof(BookingShowTicketInfoDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("leading_service")) {
                    GetBookingLeadingRt _rt = new GetBookingLeadingRt() {
                        bLangCd = RollsMary.Share.Global.LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetBookingLeadingRp _ul = await __repository.GetBookingLeadingAsync(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingLeadingResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.LEADINGSERVICELST };
                        CreatePopup(typeof(LeadingServiceDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("tour")) {
                    GetBookingTourGuideRt _rt = new GetBookingTourGuideRt() {
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetBookingTourGuideRp _ul = await __repository.GetBookingTourGuideAsync(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingTourGuideResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TOURGUIDELST };
                        CreatePopup(typeof(TourGuideDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("pickup_service")) {
                    GetBookingPickUpRt _rt = new GetBookingPickUpRt() {
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid,
                        bLangCd = RollsMary.Share.Global.LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetBookingPickUpRp _ul = await __repository.GetBookingPickUpAsync(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingPickUpResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PICKUPSERVICEDTL };
                        CreatePopup(typeof(PickupServiceDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("pp")) {
                    GetBookingPrivatePlaneRt _rt = new GetBookingPrivatePlaneRt() {
                        bLangCd = RollsMary.Share.Global.LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid,
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetBookingPrivatePlaneRp _ul = await __repository.GetBookingPrivatePlaneAsync(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingPrivatePlaneResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGDTL };
                        CreatePopup(typeof(BookingPrivatePlaneDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("chk_in_svc")) {
                    GetCheckInServiceRt _rt = new GetCheckInServiceRt() {
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetCheckInServiceRp _ul = __repository.GetCheckinServiceAirTicket(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetCheckInServiceResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGCHECKINDTL };
                        CreatePopup(typeof(BookingCheckInDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("visa")) {
                    GetBookingVisaRt _rt = new GetBookingVisaRt() {
                        pBookingStatus = string.Empty,
                        bPageNum = 1,
                        bPageSize = 999,
                        pwLangCd = RollsMary.Share.Global.LoginInfo.wUsrSysLang,
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetBookingVisaRp _ul = __repository.GetBookingVisaResult(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingVisaResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGDTL };
                        CreatePopup(typeof(BookingVisaApplicationDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("restaurant")) {
                    GetBookingRestaurantRt _rt = new GetBookingRestaurantRt() {
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetBookingRestaurantRp _ul = __repository.GetBookingRestaurant(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingRestaurantResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGRESTAURANTDETAIL };
                        CreatePopup(typeof(BookingRestaurantDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("travel_package")) {
                    GetBookingTravelPackageRt _rt = new GetBookingTravelPackageRt() {
                        bLangCd = RollsMary.Share.Global.LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pwBookingId = GetAdditionalExpensesResultData.wBookingRid,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetBookingTravelPackageRp _ul = __repository.GetBookingTravelPackage(_rt);
                    if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                        GetBookingTravelPackageResult result = _ul.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGTRAVELPACKAGEDTL };
                        CreatePopup(typeof(BookingTravelPackageDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("room")) {
                    if (__getRoomBookingResult != null) {
                        ModelBase _param = new ModelBase() { bRowID = __getRoomBookingResult.RowID, bData = __getRoomBookingResult, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
                        CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);
                        var _rp = await Task.Factory.StartNew(() => this.LoadRoomBookingData(GetAdditionalExpensesResultData.wRoomBookingRid));
                        this.LoadRoomBookingDataCallback(_rp);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Info Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (UcAdditionalExpensesDtlVM != null &&
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel != null &&
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails != null &&
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM != null &&
                UcAdditionalExpensesDtlVM.UcDebitDateVM != null &&
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount, wCrtDt = (DateTime)UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (UcAdditionalExpensesDtlVM != null && !string.IsNullOrEmpty(_param.bRefNo) && UcAdditionalExpensesDtlVM.ReceiptNo != _param.bRefNo)
                    UcAdditionalExpensesDtlVM.ReceiptNo = _param.bRefNo;
                UcAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
                await UcAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();

                if (UcAdditionalExpensesDtlVM.UcCashTransferVM != null && UcAdditionalExpensesDtlVM.UcCashTransferVM.CashTransferLst_UserControlData != null
                    && UcAdditionalExpensesDtlVM.UcCashTransferVM.CashTransferLst_UserControlData.Count() > 0) {
                    UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private UcPassengerInfoModel SetPassengerInfoDetails(GetPassengerDetailsByBookingId_BookingResult result) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();
            if (result != null) {
                //Open Passenger Info Page from booking page to update data
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult = result;
                _ucPassengerInfoModel.BookingStatus = this.BookingStatus;
                _ucPassengerInfoModel.BookingClientStatus = result.wPassengerBookingStatus;
                _ucPassengerInfoModel.ReqAgentCodeIn = result.wRequesterAcc;
                _ucPassengerInfoModel.ReqAgentCode = result.wRequesterAcc.ToString();
                _ucPassengerInfoModel.IsPassengerType = true;
                _ucPassengerInfoModel.BookingRid = result.wBookingRid;
                _ucPassengerInfoModel.BookingType = GetParentBookingType(result.wType.ToLower());
                if (BookingResultData != null && !string.IsNullOrEmpty(BookingResultData.wRefNo)) {
                    _ucPassengerInfoModel.BookingRefNo = result.wRefNo;
                }

                _ucPassengerInfoModel.wDebitDt = this.UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate;
                _ucPassengerInfoModel.wExpDt = this.UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime;
                List<SetPassengerTravelDocResult> _setPassengerTravelDocLst = new List<SetPassengerTravelDocResult>();
            }

            return _ucPassengerInfoModel;
        }

        private BookingType GetParentBookingType(string type) {
            switch (type) {
                case "pp":
                    return BookingType.PRIVATEPLANE;
                case "ferry":
                    return BookingType.FERRY;
                case "heli":
                    return BookingType.HELI;
                case "airticket":
                    return BookingType.AIRTICKET;
                case "hotel":
                    return BookingType.HOTEL;
                case "restaurant":
                    return BookingType.RESTAURANT;
                case "showticket":
                    return BookingType.SHOWTICKET;
                case "pickup_service":
                    return BookingType.PICKUPSERVICE;
                case "tour":
                    return BookingType.TOURGUIDE;
                case "cs":
                    return BookingType.CHECKINSERVICE;
                case "leading_service":
                    return BookingType.LEADINGSERVICE;
                case "visa":
                    return BookingType.VISA;
                default:
                    return BookingType.PRIVATEPLANE;
            }
        }

        #endregion

        #region AdditionalExpense lockunlock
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

        private bool __isShowGrid;
        public bool IsShowGrid {
            get { return __isShowGrid; }
            set { Set(() => IsShowGrid, ref __isShowGrid, value); }
        }

        private string __relatedBookingTicketNo;
        public string RelatedBookingTicketNo {
            get { return __relatedBookingTicketNo; }
            set { Set(() => RelatedBookingTicketNo, ref __relatedBookingTicketNo, value); }
        }

        private string __relatedPassengerBookingTicketNo;
        public string RelatedPassengerBookingTicketNo {
            get { return __relatedPassengerBookingTicketNo; }
            set { Set(() => RelatedPassengerBookingTicketNo, ref __relatedPassengerBookingTicketNo, value); }
        }

        private void LockUnLockFields(string status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(status);
            UcAdditionalExpensesDtlVM.IsVoucherAddVisibility = VoucherGridStatusHandler.AddVisibility;
            UcAdditionalExpensesDtlVM.IsVoucherDeleteVisibility = VoucherGridStatusHandler.DeleteVisibility;
            UcAdditionalExpensesDtlVM.IsVoucherEditVisibility = VoucherGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */
            UcAdditionalExpensesDtlVM.IsNotCancelled = false;
            if (status == null) {
                UcAdditionalExpensesDtlVM.IsVoucherEnable = true;
                IsPaymentInProgress = true;
                UcAdditionalExpensesDtlVM.IsNotCancelled = true;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "P";
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "In Progress";
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "P";
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                UcAdditionalExpensesDtlVM.IsPaymentInProgress = true;
                return;
            }

            if (status.ToLower().Equals("p")) { // In progress
                                                //Service Counter Fields
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true;
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                UcAdditionalExpensesDtlVM.IsPaymentInProgress = true;

                // Booking Date fields
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = true;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = true;
                IsPaymentInProgress = true;

                //Voucher grid
                UcAdditionalExpensesDtlVM.IsVoucherEnable = true;

                //Booking details...
                UcAdditionalExpensesDtlVM.IsBookingDetailsEnable = true;

                //Debit Date Control
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;
                UcAdditionalExpensesDtlVM.IsNotCancelled = true;
            } else if (status.ToLower().Equals("c")) {
                //Service Counter Fields
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                UcAdditionalExpensesDtlVM.IsPaymentInProgress = false;
                UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = false;

                // Booking Date fields
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = false;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;

                //Voucher grid
                UcAdditionalExpensesDtlVM.IsVoucherEnable = false;
                UcAdditionalExpensesDtlVM.IsVoucherAddVisibility = false;
                UcAdditionalExpensesDtlVM.IsVoucherDeleteVisibility = false;

                //Booking details...
                UcAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;
                UcAdditionalExpensesDtlVM.IsNotCancelled = true;
                //Debit Date Control
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;

                UcAdditionalExpensesDtlVM.IsVoucherAddVisibility = false;
                UcAdditionalExpensesDtlVM.IsVoucherDeleteVisibility = false;
                UcAdditionalExpensesDtlVM.IsVoucherEditVisibility = false;
            } else if (status.ToLower().Equals("cl")) {
                IsPaymentInProgress = false; // Cancelled
                                             //Service Counter Fields
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                UcAdditionalExpensesDtlVM.IsPaymentInProgress = false;
                UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = false;

                // Booking Date fields
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = false;
                //Alfred
                //ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;

                //Voucher grid
                UcAdditionalExpensesDtlVM.IsVoucherEnable = false;

                //Booking details...
                UcAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;

                //Debit Date Control
                UcAdditionalExpensesDtlVM.IsEnable = true;
                //ucAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelReasonEnable = true;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = false;
            } else if (status.ToLower().Equals("rf")) {
                IsPaymentInProgress = false;// refunded
                                            //Service Counter Fields
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                UcAdditionalExpensesDtlVM.IsPaymentInProgress = false;
                UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = false;

                // Booking Date fields
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = false;
                //Alfred
                //ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;

                //Voucher grid
                UcAdditionalExpensesDtlVM.IsVoucherEnable = false;

                //Booking details...
                UcAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = true;
            } else if (status.ToLower().Equals("dl")) {
                UcAdditionalExpensesDtlVM.IsucCounterEnable = false;
                UcAdditionalExpensesDtlVM.IsBookingEnable = false;
                UcAdditionalExpensesDtlVM.IsRelatedBookingEnable = false;
                UcAdditionalExpensesDtlVM.IsVoucherInfoEnable = false;
                UcAdditionalExpensesDtlVM.IsRelatedDocumentEnable = false;
                UcAdditionalExpensesDtlVM.IsBookingRelatedExpTranEnable = false;
                UcAdditionalExpensesDtlVM.IsCashTransferEnable = false;
            } else {
                //Service Counter Fields
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                UcAdditionalExpensesDtlVM.IsPaymentInProgress = false;
                UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = false;
                // Booking Date fields
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = false;
                //Alfred
                //ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;

                //Voucher grid
                UcAdditionalExpensesDtlVM.IsVoucherEnable = false;

                //Booking details...
                UcAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;

                //Debit Date Control
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;
            }

            UcAdditionalExpensesDtlVM.IsEnableVoucherGrid = VoucherGridStatusHandler.AddVisibility;
        }
        #endregion

        #region Travel Package
        private async Task SetBookingDetailsByTravelPackage(ActionBookingTravelPackageRt travelPackageRt) {
            if (travelPackageRt != null) {
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                await UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(travelPackageRt.pBookingResult.wDebitCounterRid,
                    travelPackageRt.pBookingResult.wReqCounterRid, travelPackageRt.pBookingResult.wReqAgentCodeIn,
                    travelPackageRt.pBookingResult.wDebitAgentCodeIn, travelPackageRt.pBookingResult.wAsstBooker,
                    travelPackageRt.pBookingResult.wAssBookerTel, travelPackageRt.pBookingResult.wReqCustomerRid,
                    travelPackageRt.pBookingResult.wReqDepartment, travelPackageRt.pBookingResult.wReqUserRid,
                    travelPackageRt.pBookingResult.wDebitCustomerRid, travelPackageRt.pBookingResult.wApprovalAgentCodeIn,
                    travelPackageRt.pBookingResult.wAsstBookerEmail, travelPackageRt.pBookingResult.wDeptFollwedCd, travelPackageRt.pBookingResult.wStaffFollwedRid, travelPackageRt.pBookingResult.wStaffTelephone, travelPackageRt.pBookingResult.wOwnerAuthTelephone);

                UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = travelPackageRt.pBookingResult.wDebitDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = travelPackageRt.pBookingResult.wExpDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = travelPackageRt.pBookingResult.wCancelDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = travelPackageRt.pBookingResult.wCancelDebitDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = travelPackageRt.pBookingResult.wCancelReasonCd;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = travelPackageRt.pBookingResult.wOtherReason == null ? string.Empty : travelPackageRt.pBookingResult.wOtherReason;
            }
        }

        private async Task SetServiceCounterAndAccount(AdditionalExpenseServiceCounter seviceCounter) {
            if (seviceCounter != null) {
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                await UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(long.Parse((string.IsNullOrEmpty(seviceCounter.wDebitStrCounter) ? "0" : seviceCounter.wDebitStrCounter)),
                    long.Parse((string.IsNullOrEmpty(seviceCounter.wReqStrCounter) ? "0" : seviceCounter.wReqStrCounter)),
                    seviceCounter.wAccountRequested,
                    seviceCounter.wDebitAccount, seviceCounter.wAssistantBooker,
                    seviceCounter.wAssistantBookerPhn, long.Parse((string.IsNullOrEmpty(seviceCounter.wDebitAccount) ? "0" : seviceCounter.wDebitAccount)),
                    seviceCounter.wDepartmentRequested, long.Parse((string.IsNullOrEmpty(seviceCounter.wStaffRequested) ? "0" : seviceCounter.wStaffRequested)),
                    long.Parse((string.IsNullOrEmpty(seviceCounter.wDebitAccount) ? "0" : seviceCounter.wDebitAccount)), seviceCounter.wDebitAccount,
                    seviceCounter.wAsstBookerEmail, seviceCounter.wDeptFollwedCd, seviceCounter.wStaffFollwedRid, seviceCounter.wStaffTelephone, seviceCounter.wOwnerAuthTelephone, seviceCounter.wDepositAmt);
            }
        }

        private void EnableAddExpFieldsForTravelPkg() {
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsUpdate = false;

            UcAdditionalExpensesDtlVM.IsEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnable = true;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.IsEnable = true;

            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode = "HKD";
            UcAdditionalExpensesDtlVM.OldPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod = "DA";
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
        }

        private async Task LoadBookingDetailsByTravelPackage(GetAddExpDetailsByPackageIdResult objTravelPackage) {
            GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = objTravelPackage.wBookingRid, bIp = LoginInfo.wCurrentIp });
            if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                return;
            }

            BookingResultData = _rp.wLst.FirstOrDefault();
            await UpdateBookingDetailData();
        }

        private void LoadAddExpBookingDetailsByTravelPkg(GetAddExpDetailsByPackageIdResult objTravelPackage) {
            if (objTravelPackage != null) {
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.PaymentMethodName = objTravelPackage.PaymentMethodName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID = objTravelPackage.RowID;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = objTravelPackage.wBookingRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost = objTravelPackage.wCost;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCurrcode = objTravelPackage.wCurrcode;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitAccount = objTravelPackage.wDebitAccountName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitClient = objTravelPackage.wDebitClientName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitDate = objTravelPackage.wDebitDate;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitServiceCounter = objTravelPackage.wDebitServiceCounter;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = objTravelPackage.wExpAmt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtype = objTravelPackage.wExpenseSubtype;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtypeName = objTravelPackage.wExpenseSubtypeName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseType = objTravelPackage.wExpenseType;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseTypeName = objTravelPackage.wExpenseTypeName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard = objTravelPackage.wIsUseBlackCard;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = objTravelPackage.wOrderNo;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wPaymentMethod = objTravelPackage.wPaymentMethod;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo = objTravelPackage.wReceiptNo;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks = objTravelPackage.wRemark;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo = objTravelPackage.wSeqNo;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = objTravelPackage.wBookingStatus;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid = objTravelPackage.wUnqualifiedRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = objTravelPackage.wStatusName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = objTravelPackage.wTotalAmt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdBy = objTravelPackage.wUpdBy;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdDt = objTravelPackage.wUpdDt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtDt = objTravelPackage.wCrtDt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtBy = objTravelPackage.wCrtBy;

                UcAdditionalExpensesDtlVM.ExpenseStatusId = objTravelPackage.wBookingStatus;

                UcAdditionalExpensesDtlVM.OldPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod = objTravelPackage.wPaymentMethod;
                UcAdditionalExpensesDtlVM.PaymentMethodName = objTravelPackage.PaymentMethodName;

                UcAdditionalExpensesDtlVM.ExpenseTypeId = objTravelPackage.wExpenseType;
                UcAdditionalExpensesDtlVM.ExpenseTypeName = objTravelPackage.wExpenseTypeName;
                if (UcAdditionalExpensesDtlVM.ExpenseTypeLst != null && UcAdditionalExpensesDtlVM.ExpenseTypeLst.Count > 0 && UcAdditionalExpensesDtlVM.ExpenseTypeId > 0) {
                    UcAdditionalExpensesDtlVM.ExpenseTypeOption = UcAdditionalExpensesDtlVM.ExpenseTypeLst.Where(obj => obj.Key == UcAdditionalExpensesDtlVM.ExpenseTypeId.ToString()).FirstOrDefault();
                }

                UcAdditionalExpensesDtlVM.ExpenseSubTypeId = objTravelPackage.wExpenseSubtype;
                UcAdditionalExpensesDtlVM.ExpenseSubTypeName = objTravelPackage.wExpenseSubtypeName;

                UcAdditionalExpensesDtlVM.Currency = objTravelPackage.wCurrcode;

                UcAdditionalExpensesDtlVM.TotalAmoumt = objTravelPackage.wTotalAmt;
                UcAdditionalExpensesDtlVM.ExpAmount = objTravelPackage.wExpAmt;

                UcAdditionalExpensesDtlVM.RefreshAdditionalExpensesDtlModel(UcAdditionalExpensesDtlVM.AdditionalExpensesModel);
            }
        }
        #endregion

        #region Set Default Value
        public void SetDefualtValue(ActionBookingAdditionalExpensesRt rt) {
            string pStatus = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus ?? "P";
            if (pStatus == "P" || pStatus == "CL" || pStatus == "RF" || pStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pAdditionalExpenses.wPaymentMethod = rt.pAdditionalExpenses.wPaymentMethod ?? "DA";
            }
        }

        #endregion

        private void UcAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelateAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }

            RaisePropertyChanged("ucAdditionalExpensesDtlViewModel" + "_" + e.PropertyName);
        }

        // Not Finished, Pls don't delete, by Alfred
        #region Copy Order
        private void CopyOrderData(Object pRecord) {
            if (UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails == null || UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveAdditionalExpensesBookingFirst);
                return;
            }

            Before_CloseCommand();
            base.Run_CloseCommand();

            ActionBookingAdditionalExpensesRt actionBooking = new ActionBookingAdditionalExpensesRt();
            actionBooking.pBookingResult = new SetBookingResult {
                wRefNo = "",
                wBookingType = BookingType.ADDITIONALEXPENSES.ToString(),
                wDebitCounterRid = string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter) ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter),
                wReqCounterRid = string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter) ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter),
                wAgentCode = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCode,
                wReqAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount,
                wApprovalAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerCode,
                wReqCustomerRid = string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested) ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested),
                wDebitCustomerRid = string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount) ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount),
                wReqDepartment = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested,
                wReqUserRid = 0,
                wAsstBooker = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText == null ? "" : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText,
                wAssBookerTel = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? "" : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn,
                wDepositAmt = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt,
                wDepositDebitDt = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today,
                wUseTravelPkg = ((UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N',
                wTravePkgRid = (string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid) || !UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid),
                wEventCodeRid = UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd,
                wStaffTelephone = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone,
                wStaffFollwedRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail,
                wOwnerAuthTelephone = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                wGiftReasonCd = string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.SelectedGiftReasonCd) ? string.Empty : UcAdditionalExpensesDtlVM.SelectedGiftReasonCd,
            };

            actionBooking.pBookingResult.wReqUserRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested);
            actionBooking.pAdditionalExpenses = new GetAdditionalExpenseResult {
                RowID = -1,
                wBookingRid = UcAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails?.wBookingId ?? -1,
                wRoomBookingRid = UcAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails?.wRoomBookingRid ?? -1,
                wBookingRefRid = -1,
                wUnqualifiedRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid,
                wStatus = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus,
                wCost = UcAdditionalExpensesDtlVM.Cost,
                wCurrcode = UcAdditionalExpensesDtlVM.Currency,
                wExpAmt = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt,
                wExpenseSubtype = UcAdditionalExpensesDtlVM.ExpenseSubTypeId,
                wExpenseType = UcAdditionalExpensesDtlVM.ExpenseTypeId,
                wIsUseBlackCard = UcAdditionalExpensesDtlVM.IsUseBlackCard == '\0' ? 'N' : UcAdditionalExpensesDtlVM.IsUseBlackCard,
                wOrderNo = UcAdditionalExpensesDtlVM.OrderNo,
                wPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod,
                wTravelAgencyRid = UcAdditionalExpensesDtlVM.TravelAgencyRid,
                wRemark = UcAdditionalExpensesDtlVM.Remarks == null ? "" : UcAdditionalExpensesDtlVM.Remarks,
                wReceiptNo = UcAdditionalExpensesDtlVM.ReceiptNo == null ? "" : UcAdditionalExpensesDtlVM.ReceiptNo,
                wSeqNo = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo,
                wTotalAmt = UcAdditionalExpensesDtlVM.TotalAmoumt,
                wBookingStatus = "",
                wRefNo = "",
            };

            if (UcAdditionalExpensesDtlVM.IsShowExpenseTypeSetting) {
                actionBooking.pAdditionalExpenses.wSpaRid = UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? -1 : UcAdditionalExpensesDtlVM.ExpenseTypeSettingId;
                actionBooking.pAdditionalExpenses.wRestaurantRid = UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? UcAdditionalExpensesDtlVM.ExpenseTypeSettingId : -1;
            } else {
                actionBooking.pAdditionalExpenses.wSpaRid = -1;
                actionBooking.pAdditionalExpenses.wRestaurantRid = -1;
            }

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGFERRYLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, _param.bActionType);
        }

        private async void GetBookingCopy() {
            IsBusy = true;
            try {
                GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid, bIp = LoginInfo.wCurrentIp });
                ;
                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                    GetBookingResult tempBookingResultData = _rp.wLst.FirstOrDefault();
                    BookingResultData = tempBookingResultData;
                    LoadBookingDetailDataCopy(tempBookingResultData);
                    await UpdateBookingDetailData();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format(__errorMessageFormat, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LoadBookingDetailDataCopy(GetBookingResult tempBookingResultData) {
            if (UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails != null) {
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
                BookingResultData.wDepositDebitDt = tempBookingResultData.wDepositDebitDt;
                BookingResultData.wGiftReasonCd = tempBookingResultData.wGiftReasonCd;
            }
        }

        #endregion

        #region Print Receipt
        protected override long? BookingRefRid => this.BookingResultData?.RowID;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.GetAdditionalExpensesResultData?.wCreatedByCName ?? this.ActionAdditionalExpensesResultData.pAdditionalExpenses.wCreatedByCName,
                ReceitNo = this.GetAdditionalExpensesResultData?.wRefNo ?? this.ActionAdditionalExpensesResultData.pAdditionalExpenses.wRefNo,
                CurrencyType = this.GetAdditionalExpensesResultData?.wCurrcode ?? this.ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode,
                PayMethod = this.UcAdditionalExpensesDtlVM.PaymentMethodLst.FirstOrDefault(item => item.Key == this.UcAdditionalExpensesDtlVM.PaymentMethod)?.Title?.Replace($"{this.UcAdditionalExpensesDtlVM.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.GetAdditionalExpensesResultData?.wRefNo ?? this.ActionAdditionalExpensesResultData.pAdditionalExpenses.wRefNo,
                        BookingType = this.GetBookingTypeName(this.GetAdditionalExpensesResultData?.wParentBookingType ?? (this.ActionAdditionalExpensesResultData.pAdditionalExpenses?.wParentBookingType)),
                        UnitPrice = this.UcAdditionalExpensesDtlVM.TotalAmoumt,
                        Quantity = 1,
                        DebitDate = this.UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate,
                        Contents = new AdditionalExpenesInfo[] {
                            new AdditionalExpenesInfo {
                                BookerName = this.UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerName,
                                ExpType = this.UcAdditionalExpensesDtlVM.ExpenseTypeOption?.Title?.Split('-').Last(),
                                ExpSubType = this.UcAdditionalExpensesDtlVM.ExpenseSubTypeLst.FirstOrDefault(item => item.Key == this.UcAdditionalExpensesDtlVM.ExpenseSubTypeId.ToString())?.Title?.Split('-').Last()
                            }
                        }
                    }
                }
            };
        }

        private string GetBookingTypeName(string bookingType) {
            string name = null;
            switch (bookingType?.ToLower()) {
                case "airticket":
                    name = Lang.typeAIR_TICKET_Core;
                    break;
                case "changehotel":
                    name = Lang.typeCHANGECHECKINDATEDTL_Core;
                    break;
                case "chk_in_svc":
                    name = Lang.typeCHECK_IN_SERVICE_Core;
                    break;
                case "ferry":
                    name = Lang.wFerryTicket;
                    break;
                case "heli":
                    name = Lang.wHelicopterTicket;
                    break;
                case "hotel":
                    name = Lang.wHotel1;
                    break;
                case "leading_service":
                    name = Lang.typeLEADINGSERVICE_Core;
                    break;
                case "pickup_service":
                    name = Lang.wPickupService;
                    break;
                case "pp":
                    name = Lang.typePRIVATEPLANETICKET_Core;
                    break;
                case "restaurant":
                    name = Lang.wRestaurant;
                    break;
                case "room":
                    name = Lang.wHotelRoom;
                    break;
                case "showticket":
                    name = Lang.wShow;
                    break;
                case "tour":
                    name = Lang.wBookingTour;
                    break;
                case "travel_package":
                    name = Lang.wTravelPackage;
                    break;
                case "visa":
                    name = Lang.wBookingVisa;
                    break;
                default:
                    name = Lang.typeADDITIONALEXPENSESDTL_Core;
                    break;
            }

            return name;
        }
        #endregion
    }
}