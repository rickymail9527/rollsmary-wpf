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
                __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;
                __ucAdditionalExpensesDtlVM.PropertyChanged -= __ucAdditionalExpensesDtlVM_PropertyChanged;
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
        private GetAdditionalExpenseResult __oldAdditionalExpenseResult;
        private ObservableCollection<VoucherDetails> __oldVoucherLstData;
        private const string __errorMessageFormat = "Additional Expense Detail {0} - {1}";
        #endregion private properties

        public AdditionalExpenesInfoDtlViewModel() {
            __repository = new BookingRepository();
            __oldAdditionalExpenseResult = new GetAdditionalExpenseResult();
            __oldVoucherLstData = new ObservableCollection<VoucherDetails>();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADDITIONALEXPENESINFODTL;
            ModuleTitle = "ADDITIONALEXPENESINFODTL";
            TitleName = Lang.typeADDITIONALEXPENSESDTL_Core;

            base.Set_ViewModel();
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

        public async override void Preload() {
            //工作日誌、不達標【相關訂務】
            //Convert GetAdditionalExpense_MasterResult to GetAdditionalExpenseResult, which come from worklog
            if (ParamIn.bActionType == ActionType.UPDATE && ParamIn.bPageActionType?.Equals("WorkLogLst") == true)
                ParamIn.bData = Utils.CopyTo<object, GetAdditionalExpenseResult>(ParamIn.bData);

            if (ParamIn.bActionType == ActionType.UPDATE && new[] { "TaskSheetDtl", "UnqualifiedDtl" }.Contains(ParamIn.bPageActionType?.ToString())) {
                ParamIn.bData = null;
                var result = await Task.Factory.StartNew(() => this.__repository.GetAdditionalExpense(new GetAdditionalExpenseRt() {
                    pwBookingId = ParamIn.bRowID,
                    bLangCd = LoginInfo.wUsrSysLang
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

            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt();
            ActionAdditionalExpensesResultData.pBookingResult = new BookingService.SetBookingResult();
            ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

            //ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsUpdate = false;
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnable = true;
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsInitState = true;

            ucAdditionalExpensesDtlVM.IsVoucherEnable = false;
            ucAdditionalExpensesDtlVM.IsOrderEnable = true;

            ucAdditionalExpensesDtlVM.IsVisAddMode = Visibility.Collapsed;
            // Not Finished, Pls don't delete, by Alfred
            #region Copy Order
            ucAdditionalExpensesDtlVM.IsShowCopy = Visibility.Hidden;
            #endregion

            if (ParamIn != null && ParamIn.bRowID > 0 && ParamIn.bActionType == ActionType.INSERT) {
                if (!string.IsNullOrEmpty(ParamIn.bMsg) && (ParamIn.bMsg.Equals("Room") || ParamIn.bMsg.Equals("Heli") || ParamIn.bMsg.Equals("Passanger") || ParamIn.bMsg.Equals("Private Plane") || ParamIn.bMsg.Equals("Air Ticket"))) {
                    var _additionalExpensesDetails = ParamIn.bData as AdditionalExpensesDetails;
                    if (_additionalExpensesDetails != null) {
                        ucAdditionalExpensesDtlVM.OldPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod = _additionalExpensesDetails.wPaymentMethod;
                        ucAdditionalExpensesDtlVM.OrderNo = _additionalExpensesDetails.wOrderNo;
                        ucAdditionalExpensesDtlVM.TotalAmoumt = _additionalExpensesDetails.wTotalAmt;
                        ucAdditionalExpensesDtlVM.ExpenseSubTypeId = _additionalExpensesDetails.wExpenseSubtype;
                        ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid = _additionalExpensesDetails.wRoomBookingRid;
                        SetServiceCounterAndAccountForRelatedBooking((_additionalExpensesDetails.pAdditionalExpensesServiceCounter));
                    }
                } else {
                    if (!ParamIn.bMsg.Equals("Travel Package"))
                        SetServiceCounterAndAccountForRelatedBooking((ParamIn.bData as AdditionalExpenseServiceCounter));
                }

                ucAdditionalExpensesDtlVM.SetExpenseTypeValue(ParamIn.bMsg);
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = ParamIn.bRowID;
                AdditionalExpenseServiceCounter serveCounter = ParamIn.bData as AdditionalExpenseServiceCounter;
                if (serveCounter != null) {
                    LoadServiceCounterAndAccount(serveCounter);
                }

                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                SetOldValues();
            }

            if ((ParamIn.bMsg != null && ParamIn.bMsg.Equals("Travel Package"))) {//ParamIn.bPageActionType.Equals("AdditionalExpensesTravelPackage")
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    BindDefaultData();
                    EnableAddExpFieldsForTravelPkg();
                    if (ParamIn != null && ParamIn.bData != null) {
                        ActionBookingTravelPkgResultData = (ParamIn.bData as ActionBookingTravelPackageRt);
                        if (ActionBookingTravelPkgResultData != null) {
                            ucAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID.ToString();
                            ActionAdditionalExpensesResultData.pBookingResult.wTravePkgRid = ActionBookingTravelPkgResultData.pBookingTravelPackageResult.RowID;
                            LoadBookingDetailsByTravelPackage(ActionBookingTravelPkgResultData);
                        }
                    }

                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                    SetOldValues();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    EnableAddExpFieldsForTravelPkg();
                    GetAddExpDetailsByPackageIdResult = (ParamIn.bData as GetAddExpDetailsByPackageIdResult);
                    ucAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefRID = GetAdditionalExpensesResultData.wBookingRefRid;
                    ucAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";
                    ucAdditionalExpensesDtlVM.ExpenseStatusId = GetAddExpDetailsByPackageIdResult.wBookingStatus;
                    if (!string.IsNullOrEmpty(GetAddExpDetailsByPackageIdResult.wRefNo)) {
                        RelatedBookingTicketNo = Lang.wBookingRefNo + " " + GetAddExpDetailsByPackageIdResult.wRefNo;
                    }

                    ucAdditionalExpensesDtlVM.BookingRefNo = RelatedBookingTicketNo;
                    ucAdditionalExpensesDtlVM.ExpenseStatusId = GetAddExpDetailsByPackageIdResult.wBookingStatus;
                    if (GetAddExpDetailsByPackageIdResult != null) {
                        ActionAdditionalExpensesResultData.pBookingResult.wTravePkgRid = GetAddExpDetailsByPackageIdResult.wTravePkgRid;
                        ucAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;

                        LoadBookingDetailsByTravelPackage(GetAddExpDetailsByPackageIdResult);
                        List<Task> _taskList = new List<Task>();
                        _taskList.Add(Task.Factory.StartNew(() => LoadAddExpBookingDetailsByTravelPkg(GetAddExpDetailsByPackageIdResult)));
                        _taskList.Add(Task.Factory.StartNew(() => LoadOtherDataByTravelPkg(GetAddExpDetailsByPackageIdResult)));
                        Task.WaitAll(_taskList.ToArray());
                    }

                    __originalBookingStatus = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
                    __originalBookingRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = ucAdditionalExpensesDtlVM.ExpenseStatusId;
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                    SetOldValues();
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                    BindDefaultData();
                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    GetAdditionalExpenseRp _rpAdditioanalExp = __repository.GetAdditionalExpense(new GetAdditionalExpenseRt() { pwBookingId = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang });
                    if (_rpAdditioanalExp.msg.Equals("OK")) {
                        ParamIn.bData = _rpAdditioanalExp.wLst.FirstOrDefault();
                        __originalBookingStatus = _rpAdditioanalExp.wLst.FirstOrDefault().wBookingStatus;
                        __originalBookingRid = _rpAdditioanalExp.wLst.FirstOrDefault().wBookingRefRid;
                    }

                    if (!string.IsNullOrEmpty((ParamIn.bData as GetAdditionalExpenseResult).wRefNo)) {
                        RelatedBookingTicketNo = Lang.wBookingRefNo + " " + (ParamIn.bData as GetAdditionalExpenseResult).wRefNo;
                    }

                    GetAdditionalExpensesResultData = (ParamIn.bData as GetAdditionalExpenseResult);
                    ucAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefRID = GetAdditionalExpensesResultData.wBookingRefRid;
                    ucAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";
                    ucAdditionalExpensesDtlVM.ExpenseStatusId = GetAdditionalExpensesResultData.wBookingStatus;

                    if (GetAdditionalExpensesResultData != null) {
                        if ((!string.IsNullOrEmpty(GetAdditionalExpensesResultData.wBookingType) && GetAdditionalExpensesResultData.wBookingRid == GetAdditionalExpensesResultData.wBookingRefRid)
                            || (ParamIn.bPageActionType != null && ParamIn.bPageActionType.ToString().ToLower() == "additionalexpensedetails")) {
                            ucAdditionalExpensesDtlVM.IsRelatedBookingVisible = false;
                        } else {
                            ucAdditionalExpensesDtlVM.IsRelatedBookingVisible = true;
                            ucAdditionalExpensesDtlVM.TicketPassengerNo = GetAdditionalExpensesResultData.wRefNo;
                            ucAdditionalExpensesDtlVM.BookingType = GetAdditionalExpensesResultData.wBookingType;
                            ucAdditionalExpensesDtlVM.BookingId = GetAdditionalExpensesResultData.wBookingRid;
                        }

                        ucAdditionalExpensesDtlVM.BookingRefNo = RelatedBookingTicketNo;
                        ucAdditionalExpensesDtlVM.RelatedBookingTicketNo = GetAdditionalExpensesResultData.wParentRefNo;

                        // hotel --> room
                        if (string.Compare(GetAdditionalExpensesResultData.wParentBookingType, "room", true) == 0) {
                            GetRoomBookingDetails();
                        }

                        ucAdditionalExpensesDtlVM.UcDebitDateVM.Status = GetAdditionalExpensesResultData.wBookingStatus;
                        ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = GetAdditionalExpensesResultData.wUpdByCName;
                        ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wUpdDt = GetAdditionalExpensesResultData.wUpdDt;
                        ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wCreateDate = GetAdditionalExpensesResultData.wCrtDt;
                        ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = GetAdditionalExpensesResultData.wCreatedByCName;
                        this.IsBusy = true;
                        try {
                            GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = (ParamIn.bData as GetAdditionalExpenseResult).wBookingRefRid });
                            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                                BookingResultData = _rp.wLst.FirstOrDefault();
                                LoadBookingDetailData();
                            }
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Info Detail", ParamIn.bActionType.ToString(), ex.Message));
                        } finally {
                            this.IsBusy = false;
                        }

                        ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.IsShow = true;

                        LoadAdditionalExpenseData();
                        LoadVoucherList(GetAdditionalExpensesResultData.wBookingRefRid);

                        if (ucAdditionalExpensesDtlVM.VoucherLstData != null)
                            __oldVoucherLstData = ucAdditionalExpensesDtlVM.VoucherLstData;

                        if (ucAdditionalExpensesDtlVM.IsRelatedBookingVisible)
                            LoadPassengerLink(GetAdditionalExpensesResultData);

                        ucAdditionalExpensesDtlVM.ReceiptNo = GetAdditionalExpensesResultData.wReceiptNo;

                        ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                        ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                        ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                        ucAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                        ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = ucAdditionalExpensesDtlVM.ExpenseStatusId;

                        //UC TaskSheetLst
                        if (BookingResultData.RowID > 0) {
                            ucAdditionalExpensesDtlVM.IsVisAddMode = Visibility.Visible;
                            ucAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedRid = BookingResultData.RowID;
                            ucAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedType = "eBooking";

                            #region Booking Related Expenses Transaction
                            ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.IsVisible = true;
                            ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.BookingRid = BookingResultData.RowID;
                            ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                            ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.Status = 'A';
                            ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.LoadData();
                            #endregion

                            ucAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = BookingResultData.RowID;
                            await ucAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();
                        }
                    }

                    // Not Finished, Pls don't delete, by Alfred
                    #region Copy Order
                    ucAdditionalExpensesDtlVM.IsShowCopy = Visibility.Visible;
                    ucAdditionalExpensesDtlVM.CopyOrder = new RelayCommand<object>((param) => CopyOrderData(param));
                    #endregion
                    // Not Finished, Pls don't delete, by Alfred
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    ActionBookingAdditionalExpensesRt actionBooking = ParamIn.bData as ActionBookingAdditionalExpensesRt;
                    GetBookingResult tempResult = new GetBookingResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref tempResult);
                    BookingResultData = tempResult;
                    ParamIn.bData = GetAdditionalExpensesResultData = actionBooking.pAdditionalExpenses;

                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                    LoadBookingDetailData();
                    LoadAdditionalExpenseData();

                    ucAdditionalExpensesDtlVM.ExpenseStatusId = "P";
                    ucAdditionalExpensesDtlVM.ReceiptNo = GetAdditionalExpensesResultData.wReceiptNo;
                    ucAdditionalExpensesDtlVM.BookingRefNo = Lang.wBookingRefNo;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = RollsMary.Share.Utils.Now;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.IsShow = false;

                    ParamIn.bActionType = ActionType.INSERT;
                    //GetAdditionalExpenseRp _rpAdditioanalExp = __repository.GetAdditionalExpense(new GetAdditionalExpenseRt() { pwBookingId = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang });
                    //if (_rpAdditioanalExp.msg.Equals("OK") && _rpAdditioanalExp.wRecordCount > 0) {
                    //    ParamIn.bData = _rpAdditioanalExp.wLst.FirstOrDefault();
                    //}

                    //GetAdditionalExpensesResultData = (ParamIn.bData as GetAdditionalExpenseResult);
                    //ucAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";

                    //if (GetAdditionalExpensesResultData != null) {
                    //    GetBookingCopy();
                    //    LoadAdditionalExpenseData();
                    //    ParamIn.bActionType = ActionType.INSERT;
                    //}
                }

                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                SetOldValues();
            }

            this.Set_ViewModel();
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                               (string.Equals(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus, "P", StringComparison.OrdinalIgnoreCase) ||
                               string.Equals(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus, "A", StringComparison.OrdinalIgnoreCase) ||
                               string.Equals(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus, "I", StringComparison.OrdinalIgnoreCase)));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;

                if (ucAdditionalExpensesDtlVM != null) {
                    ucAdditionalExpensesDtlVM.PageActionType = ParamIn.bActionType;
                }

                if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM != null) {
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.PageActionType = this.PageActionType;
                }
            }

            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsInitState = false;

            if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus != null &&
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus.ToLower().Equals("rf")) {
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsEnableCancelDebitDate = false;
            }

            base.Preload();
        }

        #region Data Binding
        private ucAdditionalExpensesDtlViewModel __ucAdditionalExpensesDtlVM;
        public ucAdditionalExpensesDtlViewModel ucAdditionalExpensesDtlVM {
            get {
                //Load when using control
                if (__ucAdditionalExpensesDtlVM == null) {
                    __ucAdditionalExpensesDtlVM = new ucAdditionalExpensesDtlViewModel();
                    __ucAdditionalExpensesDtlVM.AdditionalExpensesModel = new Share.Model.AdditionalExpensesModel();
                    __ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails = new Share.Model.AdditionalExpensesDetails();
                    __ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesServiceCounter = new Share.Model.AdditionalExpenseServiceCounter();
                    __ucAdditionalExpensesDtlVM.OpenBookingCmd = new RelayCommand(() => OpenBookingPopup());
                    __ucAdditionalExpensesDtlVM.OpenPassengerBookingCmd = new RelayCommand<object>((param) => OpenPassengerPopup(param));
                    __ucAdditionalExpensesDtlVM.OpenRelatedCashTransferCommand = new RelayCommand(() => OpenRelatedCashTransfer());
                    __ucAdditionalExpensesDtlVM.PageActionType = this.PageActionType;

                    __ucAdditionalExpensesDtlVM.LoadData();
                    __ucAdditionalExpensesDtlVM.PropertyChanged += __ucAdditionalExpensesDtlVM_PropertyChanged;
                    __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __ucAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;
                }

                return __ucAdditionalExpensesDtlVM;
            }

            set {
                if (__ucAdditionalExpensesDtlVM != null)
                    __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged -= __ucAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;

                Set(() => ucAdditionalExpensesDtlVM, ref __ucAdditionalExpensesDtlVM, value);

                if (__ucAdditionalExpensesDtlVM != null)
                    __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += __ucAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;

                RaisePropertyChanged("ucAdditionalExpensesDtlVM");
            }
        }

        private void __ucAdditionalExpensesDtlVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("ucAdditionalExpensesDtlViewModel" + "_" + e.PropertyName);
        }

        private ActionBookingAdditionalExpensesRt __actionAdditionalExpensesResultData;
        public ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData {
            get {
                return __actionAdditionalExpensesResultData;
            }

            set {
                Set(() => ActionAdditionalExpensesResultData, ref __actionAdditionalExpensesResultData, value);
            }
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

        #region Travel Package
        private ActionBookingTravelPackageRt __actionBookingTravelPkgResultData;
        public ActionBookingTravelPackageRt ActionBookingTravelPkgResultData {
            get {
                if (__actionBookingTravelPkgResultData == null) {
                    __actionBookingTravelPkgResultData = new ActionBookingTravelPackageRt();
                }

                return __actionBookingTravelPkgResultData;
            }

            set {
                Set(() => ActionBookingTravelPkgResultData, ref __actionBookingTravelPkgResultData, value);
            }
        }

        private GetAddExpDetailsByPackageIdResult __getAddExpDetailsByPackageIdResult;
        public GetAddExpDetailsByPackageIdResult GetAddExpDetailsByPackageIdResult {
            get {
                if (__getAddExpDetailsByPackageIdResult == null) {
                    __getAddExpDetailsByPackageIdResult = new GetAddExpDetailsByPackageIdResult();
                }

                return __getAddExpDetailsByPackageIdResult;
            }

            set {
                Set(() => GetAddExpDetailsByPackageIdResult, ref __getAddExpDetailsByPackageIdResult, value);
            }
        }

        #endregion

        #endregion

        #region Command

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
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
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "P";
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "In Progress";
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
                        ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid = _rp.wBookingId;
                        ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = _rp.wBookingId;
                        GetBookingRp _BookingRp = await Task.Factory.StartNew(() => __repository.GetBooking(new GetBookingRt() { pBookingId = _rp.wBookingId }));
                        if (_BookingRp.msg.Equals("OK") && _BookingRp.wRecordCount > 0) {
                            BookingResultData = _BookingRp.wLst.FirstOrDefault();
                            RelatedBookingTicketNo = Lang.wBookingRefNo + " " + BookingResultData.wRefNo;
                            ucAdditionalExpensesDtlVM.BookingRefNo = RelatedBookingTicketNo;
                            //ucAdditionalExpensesDtlVM.RelatedBookingTicketNo = BookingResultData.wRefNo;

                            if (GetAdditionalExpensesResultData != null && GetAdditionalExpensesResultData.wParentBookingType != null && GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("hotel")) {
                                ucAdditionalExpensesDtlVM.IsRelatedBookingVisible = true;
                                GetRoomBookingDetails();
                            }
                        }

                        ucAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefRID = _rp.wBookingId;
                        ucAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";

                        #region Booking Related Expenses Transaction
                        ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.BookingRid = _rp.wBookingId;
                        ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.LangCd = LoginInfo.wUsrSysLang;
                        ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.Status = 'A';
                        ucAdditionalExpensesDtlVM.UcBookingRelatedExpTranVM.LoadData();
                        #endregion

                        ucAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = _rp.wBookingId;
                        await ucAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();

                        if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus.ToLower().Equals("rf")) {
                            ucAdditionalExpensesDtlVM.UcDebitDateVM.IsEnableCancelDebitDate = false;
                        }

                        Set_ViewModel();
                        LoadBookingDetailData();

                        ucAdditionalExpensesDtlVM.OldPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod = ActionAdditionalExpensesResultData.pAdditionalExpenses.wPaymentMethod;
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                        SetOldValues();
                    }

                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    __ucAdditionalExpensesDtlVM.IsVisAddMode = Visibility.Visible;
                    __ucAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedRid = (long)_rp.wBookingId;
                    __ucAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedType = "eBooking";

                    // Send SMS
                    //----------------------------------------------------------
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        __bookingRid = _rp.wBookingId;
                        __originalBookingStatus = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
                    }

                    if (ParamIn.bActionType != ActionType.INSERT && !(ParamIn.bMsg != null && (ParamIn.bMsg.Equals("Heli") || ParamIn.bMsg.Equals("Air Ticket")))) {
                        // Send SMS
                        //----------------------------------------------------------                        
                        if (__originalBookingStatus != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus &&
                                      (ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "C" ||
                                       ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "RF")) {
                            string _smsTemplateType = "";
                            if (ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "C") {
                                _smsTemplateType = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING;
                            } else if (ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus == "RF") {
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

                                __originalBookingStatus = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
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
                    string tempBookingStatus = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus;
                    string tempStatusName = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName;
                    string tempWBookingStatus = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
                    string tempExpenseStatusId = ucAdditionalExpensesDtlVM.ExpenseStatusId;

                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "C";
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "Completed";
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "C";
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                    ucAdditionalExpensesDtlVM.ExpenseStatusId = "C";
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    //CHECKE 必填项
                    if (!ValidateCommonBooking() || !ValidateAdditionalExpensesDtl()) {
                        ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = tempBookingStatus;
                        ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = tempStatusName;
                        ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = tempWBookingStatus;
                        ucAdditionalExpensesDtlVM.ExpenseStatusId = tempExpenseStatusId;
                        return;
                    }
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.IsOtherReasonVisible = false;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;

                    break;
                case "REFUND":
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "RF";
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "RF";
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
                    ucAdditionalExpensesDtlVM.ExpenseStatusId = "RF";
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "Refunded";
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date.AddHours(12);
                    ActionAdditionalExpensesResultData.pBookingResult.wCancelDt = RollsMary.Share.Utils.Now;
                    ucAdditionalExpensesDtlVM.IsEnable = true;
                    BookingResultData.wCancelBy = (long)LoginInfo.wUserRid;
                    //if (ActionAdditionalExpensesResultData != null)
                    //    LockUnLockFields(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus);
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = true;
                    break;
            }
        }

        public override void Run_Ext2Command() {
            ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "CL";
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "CL";
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            ucAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
            ucAdditionalExpensesDtlVM.ExpenseStatusId = "CL";
            ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "Cancelled";
            ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = RollsMary.Share.Utils.Now;

            ActionAdditionalExpensesResultData.pBookingResult.wCancelDt = RollsMary.Share.Utils.Now;
            //ActionAdditionalExpensesResultData.pBookingResult.wCancelDebitDt = ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate;

            //if (ActionAdditionalExpensesResultData != null)
            //    LockUnLockFields(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus);
            ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = false;
            ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
        }

        public override void Run_Ext3Command() {
            if (this.BookingResultData?.RowID > 0) {
                var result = new GetUnqualifiedResult {
                    wAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn,
                    wBookingRid = BookingResultData.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ADDITIONALEXPENESINFODTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid = _param.bRowID;
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "UQ";
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "UQ";
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
                    ucAdditionalExpensesDtlVM.ExpenseStatusId = "UQ";
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "Unqualified";

                    //if (ActionAdditionalExpensesResultData != null)
                    //    LockUnLockFields(ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus);
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.IsOtherReasonVisible = false;
                    ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;
                }
            }
        }

        #region Close Command
        public override bool Before_CloseCommand() {
            return base.Before_CloseCommand();
        }

        #endregion

        #region DeleteCommand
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
                var response = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid });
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

        #endregion

        #endregion

        #region Private Functions.

        private void SetServiceCounterAndAccountForRelatedBooking(AdditionalExpenseServiceCounter pAddExpServiceCounter) {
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

            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(wDebitStrCounter, wReqStrCounter,
                       pAddExpServiceCounter.wAccountRequested, pAddExpServiceCounter.wDebitAccount, pAddExpServiceCounter.wAssistantBooker, pAddExpServiceCounter.wAssistantBookerPhn,
                       wClientRequested, pAddExpServiceCounter.wDepartmentRequested, wStaffRequested, wDebitClientAccount, pAddExpServiceCounter.wOwnerCode,
                       pAddExpServiceCounter.wAsstBookerEmail, pAddExpServiceCounter.wDeptFollwedCd, pAddExpServiceCounter.wStaffFollwedRid, pAddExpServiceCounter.wStaffTelephone,
                       pAddExpServiceCounter.wOwnerAuthTelephone, 0);
        }

        private void BindDefaultData() {
            ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = RollsMary.Share.Utils.Now;
            ucAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
            ucAdditionalExpensesDtlVM.ExpenseStatusId = "P";
            if (string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.PaymentMethod))
                ucAdditionalExpensesDtlVM.OldPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod = "DA";
            ucAdditionalExpensesDtlVM.BookingRefNo = Lang.wBookingRefNo;

            //ucAdditionalExpensesDtlVM.Currency = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
            //if (ucAdditionalExpensesDtlVM.Currency == null) {
            ucAdditionalExpensesDtlVM.Currency = "HKD";
            //}
        }

        private bool ValidateCommonBooking() {
            if (!ValiAutoCompleteData()) return false;

            if (string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wDebitServiceCounter)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wStrCntRequestedForBooking)));
                return false;
            } else if ((string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wAccountRequest)));
                return false;
            } else if ((string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wDebitAccount)));
                return false;
            }

            string tempStatus = ucAdditionalExpensesDtlVM.ExpenseStatusId;
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                //确认消费时要check確認戶主/授權人 
                if (ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails?.wBookingStatus == "C" && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.AgentData.wType == "AGENT" && string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.cmbOwnerText)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wAccOwnerAuthorizer)));
                    return false;
                }
                if (string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested) || ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wDepReqForBooking)));
                    return false;
                } else if ((!((!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid) ? Convert.ToInt64(ucAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid) : 0) > 0) && ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterAndAccount, " " + Lang.wTravelPackage)));
                    return false;
                }
            }

            if (tempStatus != "P") {
                if (ucAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterAndAccount, " " + Lang.txtExpenseDateTime)));
                    return false;
                } else if (ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounterAndAccount, " " + Lang.txtDebitDate)));
                    return false;
                }
            }
            return true;
        }
        private bool ValiAutoCompleteData() {
            //要求同事
            if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                if (!string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst != null && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Where(obj => obj.wCName + obj.Ename == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName).ToList().Count == 0) {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedStaffReq = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName) && (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst == null || ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Count == 0)) {
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
                    return false;
                }
            }
            //跟進同事
            if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectStaffFoll == null) {
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst != null && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst.Where(obj => obj.wCName + obj.Ename == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName).ToList().Count == 0) {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectStaffFoll = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName) && (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst == null || ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollLst.Count == 0)) {
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffFollName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStaffFollwedNotExists);
                    return false;
                }
            }
            //要求部門
            if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst != null && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName).ToList().Count == 0) {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDepartment = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst == null) {
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDepNotExists);
                    return false;
                }
            }
            //跟進部門
            if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst != null && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Where(obj => obj.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName).ToList().Count == 0) {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptCd = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst.Where(w => w.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst == null) {
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.FollowUpDeptName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDeptFollowedNotExists);
                    return false;
                }
            }
            //扣數服務櫃檯
            if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDebitStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst != null && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName).ToList().Count == 0) {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDebitStrCounter = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName) && (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst == null || ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DebitStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wDebitServiceCounterNotExists);
                    return false;
                }
            }
            //使用服務櫃檯
            if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedRequestedStrCounter == null) {
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst != null && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Where(obj => obj.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName).ToList().Count == 0) {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedRequestedStrCounter = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Where(dl => dl.Title == ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName) && (ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst == null || ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ServiceCountLst.Count == 0)) {
                    ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.RequestedStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.wStrCntRequestedForBookingNotExists);
                    return false;
                }
            }
            //活動代碼
            if (!string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeText)) {
                if (ucAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst != null && ucAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst.Where(obj => obj.Title.ToString() == ucAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgEventCodeError));
                        return false;
                    }
                }
            }
            //供應商
            if (ucAdditionalExpensesDtlVM.SelectedSupplier == null) {
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.SupplierName) && ucAdditionalExpensesDtlVM.SupplierLst != null && ucAdditionalExpensesDtlVM.SupplierLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.SupplierLst.Where(obj => obj.Title == ucAdditionalExpensesDtlVM.SupplierName).ToList().Count == 0) {
                        ucAdditionalExpensesDtlVM.SupplierName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.SelectedSupplier = ucAdditionalExpensesDtlVM.SupplierLst.Where(dl => dl.Title == ucAdditionalExpensesDtlVM.SupplierName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.SupplierName) && (ucAdditionalExpensesDtlVM.SupplierLst == null || ucAdditionalExpensesDtlVM.SupplierLst.Count == 0)) {
                    ucAdditionalExpensesDtlVM.SupplierName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSupplierError);
                    return false;
                }
            }
            //消費類型
            if (ucAdditionalExpensesDtlVM.ExpenseTypeOption == null) {
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.ExpenseTypeTextName) && ucAdditionalExpensesDtlVM.ExpenseTypeLst != null && ucAdditionalExpensesDtlVM.ExpenseTypeLst.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.ExpenseTypeLst.Where(obj => obj.Title == ucAdditionalExpensesDtlVM.ExpenseTypeTextName).ToList().Count == 0) {
                        ucAdditionalExpensesDtlVM.ExpenseTypeTextName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgExpenseTypeError);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.ExpenseTypeOption = ucAdditionalExpensesDtlVM.ExpenseTypeLst.Where(dl => dl.Title == ucAdditionalExpensesDtlVM.ExpenseTypeTextName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.ExpenseTypeTextName) && (ucAdditionalExpensesDtlVM.ExpenseTypeLst == null || ucAdditionalExpensesDtlVM.ExpenseTypeLst.Count == 0)) {
                    ucAdditionalExpensesDtlVM.ExpenseTypeTextName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgExpenseTypeError);
                    return false;
                }
            }
            //餐廳
            if (ucAdditionalExpensesDtlVM.RestaurantOption == null) {
                Provider.RestaurantOptionProvider _restauranOptionLst = new Provider.RestaurantOptionProvider();
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.RestaurantName) && _restauranOptionLst.RestaurantTypeList != null) {
                    if (!_restauranOptionLst.RestaurantTypeList.Where(w => w.Title == ucAdditionalExpensesDtlVM.RestaurantName).Any()) {
                        ucAdditionalExpensesDtlVM.RestaurantName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.RestaurantOption = _restauranOptionLst.RestaurantTypeList.Where(dl => dl.Title == ucAdditionalExpensesDtlVM.RestaurantName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.RestaurantName) && (_restauranOptionLst.RestaurantTypeList == null)) {
                    ucAdditionalExpensesDtlVM.RestaurantName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                    return false;
                }
            }
            //spa
            if (ucAdditionalExpensesDtlVM.SpaOption == null) {
                Provider.SpaOptionProvider _spaTypeList = new Provider.SpaOptionProvider();
                if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.SpaName) && _spaTypeList.SpaTypeList != null) {
                    if (!_spaTypeList.SpaTypeList.Where(w => w.Title == ucAdditionalExpensesDtlVM.SpaName).Any()) {
                        ucAdditionalExpensesDtlVM.SpaName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSpaError);
                        return false;
                    } else {
                        ucAdditionalExpensesDtlVM.SpaOption = _spaTypeList.SpaTypeList.Where(dl => dl.Title == ucAdditionalExpensesDtlVM.SpaName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.SpaName) && (_spaTypeList.SpaTypeList == null)) {
                    ucAdditionalExpensesDtlVM.SpaName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSpaError);
                    return false;
                }
            }
            return true;
        }

        private BookingService.SetBookingResult SetBookingDetailObject() {
            ActionAdditionalExpensesResultData.pBookingResult.wRefNo = this.BookingResultData?.wRefNo;

            ActionAdditionalExpensesResultData.pBookingResult.wGUID = Guid.NewGuid();
            ActionAdditionalExpensesResultData.pBookingResult.wBookingType = BookingType.ADDITIONALEXPENSES.ToString();

            ActionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid = Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter);
            ActionAdditionalExpensesResultData.pBookingResult.wReqCounterRid = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter == "" ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter);
            ActionAdditionalExpensesResultData.pBookingResult.wAgentCode = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCode;

            ActionAdditionalExpensesResultData.pBookingResult.wReqAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAccountRequested;

            ActionAdditionalExpensesResultData.pBookingResult.wDebitAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount;
            ActionAdditionalExpensesResultData.pBookingResult.wApprovalAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerCode;

            ActionAdditionalExpensesResultData.pBookingResult.wReqCustomerRid = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested == "" ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested);
            ActionAdditionalExpensesResultData.pBookingResult.wDebitCustomerRid = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount == "" ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount);

            ActionAdditionalExpensesResultData.pBookingResult.wReqDepartment = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested;

            ActionAdditionalExpensesResultData.pBookingResult.wReqUserRid = 0;
            //if ((!string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested)) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst != null && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //    string staffSelected = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.cmbStaffReqText;
            //    GetUsers_ByDeptResult staff = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //    if (staff != null)
            //        ActionAdditionalExpensesResultData.pBookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
            //}
            ActionAdditionalExpensesResultData.pBookingResult.wReqUserRid = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested);

            ActionAdditionalExpensesResultData.pBookingResult.wAsstBooker = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText == null ? "" : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText;
            ActionAdditionalExpensesResultData.pBookingResult.wAssBookerTel = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? "" : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn;
            ActionAdditionalExpensesResultData.pBookingResult.wDepositAmt = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt;
            ActionAdditionalExpensesResultData.pBookingResult.wDepositDebitDt = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            ActionAdditionalExpensesResultData.pBookingResult.wDepositDebitDate = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositDebitDate?.ToString() ?? DateTime.Today.ToString();
            ActionAdditionalExpensesResultData.pBookingResult.wBookingStatus = ucAdditionalExpensesDtlVM.ExpenseStatusId;

            ActionAdditionalExpensesResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            ActionAdditionalExpensesResultData.pBookingResult.wCrtBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;

            ActionAdditionalExpensesResultData.pBookingResult.wDebitDt = (DateTime)ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate;
            ActionAdditionalExpensesResultData.pBookingResult.wDebitDate = ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate.ToString();
            ActionAdditionalExpensesResultData.pBookingResult.wExpDt = (DateTime)ucAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime;
            ActionAdditionalExpensesResultData.pBookingResult.wGiftReasonCd = ucAdditionalExpensesDtlVM.SelectedGiftReasonCd;

            ActionAdditionalExpensesResultData.pBookingResult.wOtherReason = string.Empty;
            if (new string[] { "RF", "CL" }.Contains(ucAdditionalExpensesDtlVM.ExpenseStatusId)) {
                ActionAdditionalExpensesResultData.pBookingResult.wCancelDt = ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate;
                ActionAdditionalExpensesResultData.pBookingResult.wCancelDate = ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate.ToString();
                ActionAdditionalExpensesResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
                ActionAdditionalExpensesResultData.pBookingResult.wCancelReasonCd = ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason;
                ActionAdditionalExpensesResultData.pBookingResult.wOtherReason = ucAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason == null ? string.Empty : ucAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason;
                if (ucAdditionalExpensesDtlVM.ExpenseStatusId == "RF") {
                    ActionAdditionalExpensesResultData.pBookingResult.wCancelDebitDt = ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate;
                    ActionAdditionalExpensesResultData.pBookingResult.wCancelDebitDate = ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate.ToString();
                }
            }

            ActionAdditionalExpensesResultData.pBookingResult.wUseTravelPkg = ((ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N';
            ActionAdditionalExpensesResultData.pBookingResult.wTravePkgRid = (string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid) || !ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid);
            ActionAdditionalExpensesResultData.pBookingResult.wEventCodeRid = ucAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid == 0 ? 0 : ucAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid;

            ActionAdditionalExpensesResultData.pBookingResult.wDeptFollwedCd = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd;
            ActionAdditionalExpensesResultData.pBookingResult.wStaffTelephone = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone;
            ActionAdditionalExpensesResultData.pBookingResult.wStaffFollwedRid = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid : -1;
            ActionAdditionalExpensesResultData.pBookingResult.wAsstBookerEmail = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail;
            ActionAdditionalExpensesResultData.pBookingResult.wOwnerAuthTelephone = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone;

            return ActionAdditionalExpensesResultData.pBookingResult;
        }

        private bool ValidateAdditionalExpensesDtl() {
            //status is 'P'  not need checking
            if ((ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus ?? "p") != "P") {
                if (ucAdditionalExpensesDtlVM == null || ucAdditionalExpensesDtlVM.AdditionalExpensesModel == null || ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wBookingDetails)));
                    return false;
                    //} else if (ucAdditionalExpensesDtlVM.TravelAgencyRid <= 0) {
                    //    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wAddExp, " " + Lang.msgSupplierError)));
                    //    return false;
                }

                string strStatus = ucAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails?.wBookingStatus ?? "P";

                if (strStatus != "P" && strStatus != "CL" && strStatus != "UQ" && strStatus != "RF") {
                    if (string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.PaymentMethod) || ucAdditionalExpensesDtlVM.PaymentMethod.Trim() == "") {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                        return false;
                    }
                    //現在成本可以為負數
                    // else if (ucAdditionalExpensesDtlVM.Cost < 0) {
                    // ShowMessage(DialogType.Caution, Lang.msgCostMustBeGreaterThanZero);
                    // return false;
                    // }
                    if (string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.ExpenseStatusId) || ucAdditionalExpensesDtlVM.ExpenseStatusId.Trim() == "")
                        ucAdditionalExpensesDtlVM.ExpenseStatusId = "P";
                    if (string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.ReceiptNo)) {
                        ucAdditionalExpensesDtlVM.ReceiptNo = string.Empty;
                    }
                }
                if (ucAdditionalExpensesDtlVM.ExpenseTypeId <= 0 && strStatus != "CL" && strStatus != "UQ") {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wAddExp, " " + Lang.msgExpenseTypeError)));
                    return false;
                } else if (!ucAdditionalExpensesDtlVM.UcDebitDateVM.ValidateCancelStatus(strStatus, Lang.wAddExp)) {
                    return false;
                }
            }

            return true;
        }

        private void SetAdditionalExpensesDetails() {
            if (ucAdditionalExpensesDtlVM != null && ucAdditionalExpensesDtlVM.AdditionalExpensesModel != null && ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails != null) {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.RowID = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wRoomBookingRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid > 0 ? ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid : -1;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingRefRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid; // for this Additional Exp wBookingRefRid = wBookingId
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wUnqualifiedRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wStatus = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCost = ucAdditionalExpensesDtlVM.Cost;

                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode = ucAdditionalExpensesDtlVM.Currency;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wExpAmt = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wExpenseSubtype = ucAdditionalExpensesDtlVM.ExpenseSubTypeId;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wExpenseType = ucAdditionalExpensesDtlVM.ExpenseTypeId;

                if (ucAdditionalExpensesDtlVM.IsUseBlackCard == '\0') {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wIsUseBlackCard = 'N';
                } else {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wIsUseBlackCard = ucAdditionalExpensesDtlVM.IsUseBlackCard;
                }

                ActionAdditionalExpensesResultData.pAdditionalExpenses.wOrderNo = ucAdditionalExpensesDtlVM.OrderNo;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wReceiptNo = ucAdditionalExpensesDtlVM.ReceiptNo;
                if (ucAdditionalExpensesDtlVM.IsShowExpenseTypeSetting) {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wSpaRid = ucAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? -1 : ucAdditionalExpensesDtlVM.ExpenseTypeSettingId;
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wRestaurantRid = ucAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? ucAdditionalExpensesDtlVM.ExpenseTypeSettingId : -1;
                } else {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wSpaRid = -1;
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wRestaurantRid = -1;
                }

                ActionAdditionalExpensesResultData.pAdditionalExpenses.wTravelAgencyRid = ucAdditionalExpensesDtlVM.TravelAgencyRid;

                if (string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.Remarks)) {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wRemark = "";
                } else {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wRemark = ucAdditionalExpensesDtlVM.Remarks;
                }

                if (string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.ReceiptNo)) {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wReceiptNo = string.Empty;
                } else {
                    ActionAdditionalExpensesResultData.pAdditionalExpenses.wReceiptNo = ucAdditionalExpensesDtlVM.ReceiptNo;
                }

                ActionAdditionalExpensesResultData.pAdditionalExpenses.wSeqNo = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = ucAdditionalExpensesDtlVM.ExpenseStatusId;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wTotalAmt = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wTotalAmt = ucAdditionalExpensesDtlVM.TotalAmoumt;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCrtBy = base.UpdateUserRid ?? 0;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCrtDt = RollsMary.Share.Utils.Now;
                //ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdBy = (long)LoginInfo.wUserRid;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdBy = base.UpdateUserRid ?? 0;
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdDt = RollsMary.Share.Utils.Now;
                AdditionalExpensesSetDefault();
            }
        }

        private void SetVoucherList() {
            if (ucAdditionalExpensesDtlVM != null && ucAdditionalExpensesDtlVM.VoucherLstData != null && ucAdditionalExpensesDtlVM.VoucherLstData.Count > 0) {
                List<SeteVoucherResult> tmpSeteVoucherResult = new List<SeteVoucherResult>();
                SeteVoucherResult seteVoucherResult = null;

                foreach (VoucherDetails item in ucAdditionalExpensesDtlVM.VoucherLstData) {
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

        private void LoadBookingDetailData() {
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

                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(BookingResultData.wDebitCounterRid, BookingResultData.wReqCounterRid,
                    BookingResultData.wReqAgentCodeIn, BookingResultData.wDebitAgentCodeIn, BookingResultData.wAsstBooker, BookingResultData.wAssBookerTel,
                    BookingResultData.wReqCustomerRid, BookingResultData.wReqDepartment, BookingResultData.wReqUserRid,
                    BookingResultData.wDebitCustomerRid, BookingResultData.wApprovalAgentCodeIn,
                    BookingResultData.wAsstBookerEmail, BookingResultData.wDeptFollwedCd, BookingResultData.wStaffFollwedRid, BookingResultData.wStaffTelephone,
                    BookingResultData.wOwnerAuthTelephone, BookingResultData.wDepositAmt, BookingResultData.wDepositDebitDt);

                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = BookingResultData.wDebitDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = BookingResultData.wExpDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.Status = ucAdditionalExpensesDtlVM.ExpenseStatusId;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = BookingResultData.wCancelDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = BookingResultData.wCancelDebitDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = BookingResultData.wCancelReasonCd;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = BookingResultData.wOtherReason;
                ucAdditionalExpensesDtlVM.SelectedGiftReasonCd = BookingResultData.wGiftReasonCd;

                ActionAdditionalExpensesResultData.pBookingResult.wCancelReasonCd = BookingResultData.wCancelReasonCd;

                //Assign Travel Package Id
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage = BookingResultData.wUseTravelPkg == 'Y' ? true : false;
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid = BookingResultData.wTravePkgRid.ToString();
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid = BookingResultData.wEventCodeRid;
                if (ucAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst != null && ucAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst.Count > 0 && ucAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid > 0) {
                    ucAdditionalExpensesDtlVM.UcTravelPackageVM.SelectedEventCode = ucAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst.Where(obj => obj.Key == ucAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid.ToString()).FirstOrDefault();
                }
            }
        }

        private void LoadAdditionalExpenseData() {
            if (GetAdditionalExpensesResultData != null && ucAdditionalExpensesDtlVM != null && ucAdditionalExpensesDtlVM.AdditionalExpensesModel != null && ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails != null) {
                // Not Finished, Pls don't delete, by Alfred
                if (!ParamIn.bActionType.Equals(ActionType.COPY)) {
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID = GetAdditionalExpensesResultData.RowID;
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo = GetAdditionalExpensesResultData.wSeqNo;
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = GetAdditionalExpensesResultData.wBookingStatus;
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus = GetAdditionalExpensesResultData.wStatus;
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = GetAdditionalExpensesResultData.wBookingStatus;
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdBy = GetAdditionalExpensesResultData.wUpdBy;
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdDt = GetAdditionalExpensesResultData.wUpdDt;
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtDt = GetAdditionalExpensesResultData.wCrtDt;
                    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtBy = GetAdditionalExpensesResultData.wCrtBy;

                    ucAdditionalExpensesDtlVM.ExpenseStatusId = GetAdditionalExpensesResultData.wBookingStatus;
                    //ucAdditionalExpensesDtlVM.ExpenseStatusName = GetAdditionalExpensesResultData.wBookingStatus;
                }

                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.PaymentMethodName = GetAdditionalExpensesResultData.wPaymentMethod;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = GetAdditionalExpensesResultData.wBookingRid;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid = GetAdditionalExpensesResultData.wRoomBookingRid > 0 ? GetAdditionalExpensesResultData.wRoomBookingRid : -1;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid = GetAdditionalExpensesResultData.wBookingRefRid;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost = GetAdditionalExpensesResultData.wCost;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCurrcode = GetAdditionalExpensesResultData.wCurrcode;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitAccount = GetAdditionalExpensesResultData.wAgentCode_Display;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitClient = GetAdditionalExpensesResultData.wDebitClientName;
                //ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitDate = GetAdditionalExpensesResultData.wDebitDt;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitServiceCounter = GetAdditionalExpensesResultData.wDebitServiceCounter;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = GetAdditionalExpensesResultData.wExpAmt;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtype = GetAdditionalExpensesResultData.wExpenseSubtype;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtypeName = GetAdditionalExpensesResultData.wExpenseSubtypeName;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseType = GetAdditionalExpensesResultData.wExpenseType;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseTypeName = GetAdditionalExpensesResultData.wExpenseTypeName;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard = GetAdditionalExpensesResultData.wIsUseBlackCard;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = GetAdditionalExpensesResultData.wOrderNo;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wPaymentMethod = GetAdditionalExpensesResultData.wPaymentMethod;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo = GetAdditionalExpensesResultData.wReceiptNo;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks = GetAdditionalExpensesResultData.wRemark;

                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = GetAdditionalExpensesResultData.wTotalAmt;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid = Convert.ToInt64(GetAdditionalExpensesResultData.wSpaRid <= 0 ? -1 : GetAdditionalExpensesResultData.wSpaRid);
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid = Convert.ToInt64(GetAdditionalExpensesResultData.wRestaurantRid <= 0 ? -1 : GetAdditionalExpensesResultData.wRestaurantRid);
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid = GetAdditionalExpensesResultData.wTravelAgencyRid;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid = GetAdditionalExpensesResultData.wUnqualifiedRid;
                //ActionAdditionalExpensesResultData.pAdditionalExpenses.wStatus = ucAdditionalExpensesDtlVM.ExpenseStatusId;
                ucAdditionalExpensesDtlVM.ExpenseStatusId = GetAdditionalExpensesResultData.wBookingStatus;

                ucAdditionalExpensesDtlVM.OldPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod = GetAdditionalExpensesResultData.wPaymentMethod;
                ucAdditionalExpensesDtlVM.PaymentMethodName = GetAdditionalExpensesResultData.wPaymentMethod;

                ucAdditionalExpensesDtlVM.ExpenseTypeId = GetAdditionalExpensesResultData.wExpenseType;
                ucAdditionalExpensesDtlVM.ExpenseTypeName = GetAdditionalExpensesResultData.wExpenseTypeName;
                if (ucAdditionalExpensesDtlVM.ExpenseTypeLst != null && ucAdditionalExpensesDtlVM.ExpenseTypeLst.Count > 0 && ucAdditionalExpensesDtlVM.ExpenseTypeId > 0) {
                    ucAdditionalExpensesDtlVM.ExpenseTypeOption = ucAdditionalExpensesDtlVM.ExpenseTypeLst.Where(obj => obj.Key == ucAdditionalExpensesDtlVM.ExpenseTypeId.ToString()).FirstOrDefault();
                }

                ucAdditionalExpensesDtlVM.ExpenseSubTypeId = GetAdditionalExpensesResultData.wExpenseSubtype;
                ucAdditionalExpensesDtlVM.ExpenseSubTypeName = GetAdditionalExpensesResultData.wExpenseSubtypeName;
                if (ucAdditionalExpensesDtlVM.IsShowExpenseTypeSetting) {
                    if (ucAdditionalExpensesDtlVM.IsExpenseTypeRestaurant) {
                        ucAdditionalExpensesDtlVM.ExpenseTypeSettingId = Convert.ToInt64(GetAdditionalExpensesResultData.wRestaurantRid);
                    } else {
                        ucAdditionalExpensesDtlVM.ExpenseTypeSettingId = Convert.ToInt64(GetAdditionalExpensesResultData.wSpaRid);
                    }
                }

                ucAdditionalExpensesDtlVM.Currency = GetAdditionalExpensesResultData.wCurrcode;

                ucAdditionalExpensesDtlVM.TotalAmoumt = GetAdditionalExpensesResultData.wTotalAmt;
                ucAdditionalExpensesDtlVM.ExpAmount = GetAdditionalExpensesResultData.wExpAmt;

                ucAdditionalExpensesDtlVM.RefreshAdditionalExpensesDtlModel(ucAdditionalExpensesDtlVM.AdditionalExpensesModel);

                ucAdditionalExpensesDtlVM.OrderNo = GetAdditionalExpensesResultData.wOrderNo;
                ucAdditionalExpensesDtlVM.TravelAgencyRid = GetAdditionalExpensesResultData.wTravelAgencyRid;
                if (ucAdditionalExpensesDtlVM.SupplierLst != null && ucAdditionalExpensesDtlVM.SupplierLst.Count > 0 && ucAdditionalExpensesDtlVM.TravelAgencyRid > 0) {
                    ucAdditionalExpensesDtlVM.SelectedSupplier = ucAdditionalExpensesDtlVM.SupplierLst.Where(obj => obj.Key == ucAdditionalExpensesDtlVM.TravelAgencyRid.ToString()).FirstOrDefault();
                }

                ucAdditionalExpensesDtlVM.Remarks = GetAdditionalExpensesResultData.wRemark;
                ucAdditionalExpensesDtlVM.IsUseBlackCard = GetAdditionalExpensesResultData.wIsUseBlackCard;
                ucAdditionalExpensesDtlVM.Cost = GetAdditionalExpensesResultData.wCost;
            }
        }

        private void LoadVoucherList(Int64 bookingId) {
            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = bookingId });
            if (_eVoucherLst.wRecordCount > 0) {
                ObservableCollection<VoucherDetails> tmpSeteVoucherResult = new ObservableCollection<VoucherDetails>();
                VoucherDetails rt;
                if (_eVoucherLst.wLst != null && _eVoucherLst.wLst.Length > 0) {
                    foreach (GeteVoucherResult item in _eVoucherLst.wLst) {
                        rt = new VoucherDetails();
                        rt.RowID = item.RowID;
                        rt.wBookingRid = item.wBookingRid;
                        rt.wVoucherRid = item.wVoucherRid;
                        rt.wVoucherNo = item.wVoucherNo.ToString();
                        rt.wVoucherType = item.wVoucherType;
                        rt.wAmount = item.wAmount;
                        rt.wServiceCounterName = item.wServiceCounterName;
                        rt.wServiceCounterRid = item.wServiceCounterRid;
                        rt.wLineGrp = item.wLineGrp;
                        rt.wCurrCode = item.wCurrCode;
                        rt.wRemark = item.wRemark;
                        rt.wTicketType = item.wVoucherType;
                        rt.wSeqNo = item.wSeqNo;
                        rt.wStatus = item.wStatus;
                        rt.wCrtDt = item.wCrtDt;
                        rt.wCrtBy = item.wCrtBy;
                        rt.wUpdBy = item.wUpdBy;
                        rt.wUpdDt = item.wUpdDt;

                        tmpSeteVoucherResult.Add(rt);
                    }
                }

                if (tmpSeteVoucherResult != null && tmpSeteVoucherResult.Count > 0) {
                    if (ucAdditionalExpensesDtlVM.VoucherLstData == null) {
                        ucAdditionalExpensesDtlVM.VoucherLstData = new ObservableCollection<VoucherDetails>();
                    }

                    ucAdditionalExpensesDtlVM.VoucherLstData = tmpSeteVoucherResult;
                }
            }
        }

        private async void LoadPassengerLink(GetAdditionalExpenseResult getAdditionalExpensesResult) {
            string __bookingType = string.Empty;
            long _bookingRid = getAdditionalExpensesResult.wBookingRid;
            __bookingType = getAdditionalExpensesResult.wParentBookingType;
            if (getAdditionalExpensesResult.wParentBookingType != null && getAdditionalExpensesResult.wParentBookingType.Equals("CHK_IN_SVC"))
                __bookingType = "CS";
            if (getAdditionalExpensesResult.wParentBookingType != null && getAdditionalExpensesResult.wParentBookingType.Equals("TOUR"))
                __bookingType = "TOURGUIDE";
            if (getAdditionalExpensesResult.wParentBookingType != null && getAdditionalExpensesResult.wParentBookingType.Equals("HOTEL"))
                _bookingRid = getAdditionalExpensesResult.wRoomBookingRid;
            string[] temp = new[] { "AIRTICKET", "CS", "HELI", "FERRY", "TRAVEL_PACKAGE", "PP", "VISA", "PICKUPSERVICE", "TOURGUIDE", "HOTEL" };
            var response = await __repository.GetPassengerDetailsIdAsync(new BookingService.GetPassengerDetailsByBookingIdRt() { pBookingRid = _bookingRid, pwType = __bookingType, pwLangCd = LoginInfo.wUsrSysLang });
            if (response != null && response.wRecordCount > 0 && response.wLst != null && response.wLst.Length > 0) {
                foreach (var result in response.wLst) {
                    result.wPersonRole = SysInfo.mCRMDBLookup.Where(x => x.wType == "PERSON_ROLE" && x.wCode == result.wPersonRole.Trim()).FirstOrDefault()?.wTitle;
                    result.wPersonTravelDocTypeName = temp.Contains(result.wPersonTravelDocTypeName) ? result.wPersonTravelDocTypeName : SysInfo.mCRMDBLookup.Where(x => x.wType == "ID_TYPE" && x.wCode == result.wPersonTravelDocTypeName.Trim()).FirstOrDefault()?.wTitle;
                    if (result.wRefNo != null) {
                        result.wRefNo = result.wRefNo;
                    }
                }

                //过滤非本消费的客户
                ucAdditionalExpensesDtlVM.RelatedPassengerBookingTicketNo = response.wLst?.Where(item => getAdditionalExpensesResult.wPersonRid.ToString().Contains(item.wPersonRid.ToString())).Select(item => new GetPassengerDetailsByBookingId_BookingResult {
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

        private bool CheckBookingDetailChange() {
            if (__oldAdditionalExpenseResult.wReceiptNo == null)
                __oldAdditionalExpenseResult.wReceiptNo = string.Empty;
            if (__oldAdditionalExpenseResult.RowID != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID)
                return true;
            else if (__oldAdditionalExpenseResult.wCost != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost)
                return true;
            else if (__oldAdditionalExpenseResult.wCurrcode != ucAdditionalExpensesDtlVM.Currency)
                return true;
            else if (__oldAdditionalExpenseResult.wExpAmt != ucAdditionalExpensesDtlVM.ExpAmount)
                return true;
            else if (__oldAdditionalExpenseResult.wExpenseSubtype != ucAdditionalExpensesDtlVM.ExpenseSubTypeId)
                return true;
            else if (__oldAdditionalExpenseResult.wExpenseType != ucAdditionalExpensesDtlVM.ExpenseTypeId)
                return true;
            else if (__oldAdditionalExpenseResult.wIsUseBlackCard != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard)
                return true;
            else if (__oldAdditionalExpenseResult.wOrderNo != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo)
                return true;
            else if (__oldAdditionalExpenseResult.wPaymentMethod != ucAdditionalExpensesDtlVM.PaymentMethod)
                return true;
            else if (ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo != null && __oldAdditionalExpenseResult.wReceiptNo != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo)
                return true;
            else if (__oldAdditionalExpenseResult.wRemark != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks)
                return true;
            else if (__oldAdditionalExpenseResult.wSeqNo != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo)
                return true;
            else if (__oldAdditionalExpenseResult.wBookingStatus != ucAdditionalExpensesDtlVM.ExpenseStatusId)
                return true;
            else if (__oldAdditionalExpenseResult.wTotalAmt != ucAdditionalExpensesDtlVM.TotalAmoumt)
                return true;
            else if (__oldAdditionalExpenseResult.wSpaRid != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid)
                return true;
            else if (__oldAdditionalExpenseResult.wRestaurantRid != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid)
                return true;
            else if (__oldAdditionalExpenseResult.wTravelAgencyRid != ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid)
                return true;
            return false;
        }

        private void SetOldValues() {
            if (__oldAdditionalExpenseResult == null)
                __oldAdditionalExpenseResult = (GetAdditionalExpenseResult)RollsMary.Share.Utils.CloneObject(GetAdditionalExpensesResultData);
            __oldAdditionalExpenseResult.RowID = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID;
            __oldAdditionalExpenseResult.wCost = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost;
            __oldAdditionalExpenseResult.wCurrcode = ucAdditionalExpensesDtlVM.Currency;
            __oldAdditionalExpenseResult.wExpAmt = ucAdditionalExpensesDtlVM.ExpAmount;
            __oldAdditionalExpenseResult.wExpenseSubtype = ucAdditionalExpensesDtlVM.ExpenseSubTypeId;
            __oldAdditionalExpenseResult.wExpenseType = ucAdditionalExpensesDtlVM.ExpenseTypeId;
            __oldAdditionalExpenseResult.wIsUseBlackCard = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard;
            __oldAdditionalExpenseResult.wOrderNo = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo;
            __oldAdditionalExpenseResult.wPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod;
            __oldAdditionalExpenseResult.wReceiptNo = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo;
            __oldAdditionalExpenseResult.wRemark = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks;
            __oldAdditionalExpenseResult.wSeqNo = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo;
            __oldAdditionalExpenseResult.wBookingStatus = ucAdditionalExpensesDtlVM.ExpenseStatusId;
            __oldAdditionalExpenseResult.wTotalAmt = ucAdditionalExpensesDtlVM.TotalAmoumt;
            __oldAdditionalExpenseResult.wSpaRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid;
            __oldAdditionalExpenseResult.wRestaurantRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid;
            __oldAdditionalExpenseResult.wTravelAgencyRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid;
            __oldVoucherLstData = ucAdditionalExpensesDtlVM.VoucherLstData;
        }

        private bool CheckVoucherChanges() {
            // Voucher check
            if (__oldVoucherLstData == null && ucAdditionalExpensesDtlVM.VoucherLstData != null && ucAdditionalExpensesDtlVM.VoucherLstData.Count > 0)
                return true;
            if (__oldVoucherLstData != null && ucAdditionalExpensesDtlVM.VoucherLstData != null && __oldVoucherLstData.Count != ucAdditionalExpensesDtlVM.VoucherLstData.Count)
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
                pBookingRid = GetAdditionalExpensesResultData.wBookingRid
            };
            var response = __repository.GetBookingAirTicket(request);
            return response.msg == "OK" ? response.wLst?.FirstOrDefault() : null;
        }

        private GetBookingHeliResult LoadHeliTicket() {
            var request = new GetBookingHeliRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                pBookingRefRid = GetAdditionalExpensesResultData.wBookingRid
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

                if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("heli")) {
                    GetBookingHeliResult result = await Task.Factory.StartNew(() => this.LoadHeliTicket());
                    this.IsBusy = false;
                    if (result != null) {
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST };
                        CreatePopup(typeof(BookingHeliDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("airticket")) {
                    GetBookingAirTicketResult result = await Task.Factory.StartNew(() => this.LoadAirTicket());
                    this.IsBusy = false;
                    if (result != null) {
                        ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGAIRTICKETLST };
                        CreatePopup(typeof(BookingAirTicketDtlView), "", _param, true, ActionType.UPDATE);
                    }
                } else if (GetAdditionalExpensesResultData.wParentBookingType.ToLower().Equals("ferry")) {
                    GetBookingFerryRt _rt = new GetBookingFerryRt() {
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999,
                        pBookingRefRid = GetAdditionalExpensesResultData.wBookingRid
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
                        pBookingRefRid = GetAdditionalExpensesResultData.wBookingRid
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
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid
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
                        bLangCd = RollsMary.Share.Global.LoginInfo.wUsrSysLang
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
                        pLangCd = LoginInfo.wUsrSysLang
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
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid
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
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid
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
                        pBookingRid = GetAdditionalExpensesResultData.wBookingRid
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
                        pwBookingId = GetAdditionalExpensesResultData.wBookingRid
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
                        GetRoomBookingDetails();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Info Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (ucAdditionalExpensesDtlVM != null &&
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel != null &&
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails != null &&
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM != null &&
                ucAdditionalExpensesDtlVM.UcDebitDateVM != null &&
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid > 0) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount, wCrtDt = (DateTime)ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);
                if (ucAdditionalExpensesDtlVM != null && !string.IsNullOrEmpty(_param.bRefNo) && ucAdditionalExpensesDtlVM.ReceiptNo != _param.bRefNo)
                    ucAdditionalExpensesDtlVM.ReceiptNo = _param.bRefNo;
                ucAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
                await ucAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private GetRoomBookingDetailsResult __getRoomBookingResult { get; set; }

        private void GetRoomBookingDetails() {
            GetRoomBookingDetailsRt _rt = new GetRoomBookingDetailsRt() {
                bLangCd = RollsMary.Share.Global.LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                pRoomBookingRID = GetAdditionalExpensesResultData.wRoomBookingRid,
            };
            GetRoomBookingDetailsRp _ul = __repository.GetRoomBookingDetails(_rt);
            if (_ul.msg == "OK" && _ul.wRecordCount > 0) {
                __getRoomBookingResult = _ul.wLst[0];
                //RelatedBookingTicketNo = string.Format("{0}-{1}", __getRoomBookingResult.wRefNo, __getRoomBookingResult.wBookingSeqNo.ToString("D3"));
                RelatedBookingTicketNo = __getRoomBookingResult.wRefNo;
                ucAdditionalExpensesDtlVM.IsShowRoomBookingRelatedSection = true;
                ucAdditionalExpensesDtlVM.RoomNo = __getRoomBookingResult.wRoomNo;
                ucAdditionalExpensesDtlVM.CheckInDate = __getRoomBookingResult.wStartDate.ToString(ConstantString.STR_DATE);
                ucAdditionalExpensesDtlVM.CheckOutDate = __getRoomBookingResult.wEndtDate.ToString(ConstantString.STR_DATE);
                ucAdditionalExpensesDtlVM.RelatedBookingTicketNo = RelatedBookingTicketNo;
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

                _ucPassengerInfoModel.wDebitDt = this.ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate;
                _ucPassengerInfoModel.wExpDt = this.ucAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime;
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
            set {
                Set(() => IsNotCancelled, ref __isNotCancelled, value);
            }
        }

        private bool __isPaymentInProgress;
        public bool IsPaymentInProgress {
            get { return __isPaymentInProgress; }
            set {
                Set(() => IsPaymentInProgress, ref __isPaymentInProgress, value);
            }
        }

        private bool __isShowGrid;
        public bool IsShowGrid {
            get { return __isShowGrid; }
            set {
                Set(() => IsShowGrid, ref __isShowGrid, value);
            }
        }

        private string __relatedBookingTicketNo;
        public string RelatedBookingTicketNo {
            get { return __relatedBookingTicketNo; }
            set {
                Set(() => RelatedBookingTicketNo, ref __relatedBookingTicketNo, value);
            }
        }

        private string __relatedPassengerBookingTicketNo;
        public string RelatedPassengerBookingTicketNo {
            get { return __relatedPassengerBookingTicketNo; }
            set {
                Set(() => RelatedPassengerBookingTicketNo, ref __relatedPassengerBookingTicketNo, value);
            }
        }

        private void LockUnLockFields(string status) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(status);
            ucAdditionalExpensesDtlVM.IsVoucherAddVisibility = VoucherGridStatusHandler.AddVisibility;
            ucAdditionalExpensesDtlVM.IsVoucherDeleteVisibility = VoucherGridStatusHandler.DeleteVisibility;
            ucAdditionalExpensesDtlVM.IsVoucherEditVisibility = VoucherGridStatusHandler.EditVisibility;
            /* ----- Grid Visibility Common Code Ended ----- */
            ucAdditionalExpensesDtlVM.IsNotCancelled = false;
            if (status == null) {
                ucAdditionalExpensesDtlVM.IsVoucherEnable = true;
                IsPaymentInProgress = true;
                ucAdditionalExpensesDtlVM.IsNotCancelled = true;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = "P";
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = "In Progress";
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "P";
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                ucAdditionalExpensesDtlVM.IsPaymentInProgress = true;
                return;
            }

            if (status.ToLower().Equals("p")) { // In progress
                                                //Service Counter Fields
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = true;
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                ucAdditionalExpensesDtlVM.IsPaymentInProgress = true;

                // Booking Date fields
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = true;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = true;
                IsPaymentInProgress = true;

                //Voucher grid
                ucAdditionalExpensesDtlVM.IsVoucherEnable = true;

                //Booking details...
                ucAdditionalExpensesDtlVM.IsBookingDetailsEnable = true;

                //Debit Date Control
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;
                ucAdditionalExpensesDtlVM.IsNotCancelled = true;
            } else if (status.ToLower().Equals("c")) {
                //Service Counter Fields
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                ucAdditionalExpensesDtlVM.IsPaymentInProgress = false;

                // Booking Date fields
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = false;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;

                //Voucher grid
                ucAdditionalExpensesDtlVM.IsVoucherEnable = false;
                ucAdditionalExpensesDtlVM.IsVoucherAddVisibility = false;
                ucAdditionalExpensesDtlVM.IsVoucherDeleteVisibility = false;

                //Booking details...
                ucAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;
                ucAdditionalExpensesDtlVM.IsNotCancelled = true;
                //Debit Date Control
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;

                ucAdditionalExpensesDtlVM.IsVoucherAddVisibility = false;
                ucAdditionalExpensesDtlVM.IsVoucherDeleteVisibility = false;
                ucAdditionalExpensesDtlVM.IsVoucherEditVisibility = false;
            } else if (status.ToLower().Equals("cl")) {
                IsPaymentInProgress = false; // Cancelled
                                             //Service Counter Fields
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                ucAdditionalExpensesDtlVM.IsPaymentInProgress = false;

                // Booking Date fields
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = false;
                //Alfred
                //ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;

                //Voucher grid
                ucAdditionalExpensesDtlVM.IsVoucherEnable = false;

                //Booking details...
                ucAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;

                //Debit Date Control
                ucAdditionalExpensesDtlVM.IsEnable = true;
                //ucAdditionalExpensesDtlVM.UcDebitDateVM.Status = ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelReasonEnable = true;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = false;
            } else if (status.ToLower().Equals("rf")) {
                IsPaymentInProgress = false;// refunded
                                            //Service Counter Fields
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                ucAdditionalExpensesDtlVM.IsPaymentInProgress = false;

                // Booking Date fields
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = false;
                //Alfred
                //ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;

                //Voucher grid
                ucAdditionalExpensesDtlVM.IsVoucherEnable = false;

                //Booking details...
                ucAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = true;
            } else if (status.ToLower().Equals("dl")) {
                ucAdditionalExpensesDtlVM.IsucCounterEnable = false;
                ucAdditionalExpensesDtlVM.IsBookingEnable = false;
                ucAdditionalExpensesDtlVM.IsRelatedBookingEnable = false;
                ucAdditionalExpensesDtlVM.IsVoucherInfoEnable = false;
                ucAdditionalExpensesDtlVM.IsRelatedDocumentEnable = false;
                ucAdditionalExpensesDtlVM.IsBookingRelatedExpTranEnable = false;
                ucAdditionalExpensesDtlVM.IsCashTransferEnable = false;
            } else {
                //Service Counter Fields
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = false;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                ucAdditionalExpensesDtlVM.IsPaymentInProgress = false;
                // Booking Date fields
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = false;
                //Alfred
                //ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = false;

                //Voucher grid
                ucAdditionalExpensesDtlVM.IsVoucherEnable = false;

                //Booking details...
                ucAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;

                //Debit Date Control
                ucAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;
            }

            ucAdditionalExpensesDtlVM.IsEnableVoucherGrid = VoucherGridStatusHandler.AddVisibility;
        }

        #endregion

        #region Travel Package
        private void LoadBookingDetailsByTravelPackage(ActionBookingTravelPackageRt objTravelPackage) {
            if (objTravelPackage != null) {
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(objTravelPackage.pBookingResult.wDebitCounterRid,
                    objTravelPackage.pBookingResult.wReqCounterRid, objTravelPackage.pBookingResult.wReqAgentCodeIn,
                    objTravelPackage.pBookingResult.wDebitAgentCodeIn, objTravelPackage.pBookingResult.wAsstBooker,
                    objTravelPackage.pBookingResult.wAssBookerTel, objTravelPackage.pBookingResult.wReqCustomerRid,
                    objTravelPackage.pBookingResult.wReqDepartment, objTravelPackage.pBookingResult.wReqUserRid,
                    objTravelPackage.pBookingResult.wDebitCustomerRid, objTravelPackage.pBookingResult.wApprovalAgentCodeIn,
                    objTravelPackage.pBookingResult.wAsstBookerEmail, objTravelPackage.pBookingResult.wDeptFollwedCd, objTravelPackage.pBookingResult.wStaffFollwedRid, objTravelPackage.pBookingResult.wStaffTelephone, objTravelPackage.pBookingResult.wOwnerAuthTelephone);

                ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = objTravelPackage.pBookingResult.wDebitDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = objTravelPackage.pBookingResult.wExpDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = objTravelPackage.pBookingResult.wCancelDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = objTravelPackage.pBookingResult.wCancelDebitDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = objTravelPackage.pBookingResult.wCancelReasonCd;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = objTravelPackage.pBookingResult.wOtherReason == null ? string.Empty : objTravelPackage.pBookingResult.wOtherReason;
            }
        }

        private void LoadServiceCounterAndAccount(AdditionalExpenseServiceCounter objTravelPackage) {
            if (objTravelPackage != null) {
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(long.Parse((string.IsNullOrEmpty(objTravelPackage.wDebitStrCounter) ? "0" : objTravelPackage.wDebitStrCounter)),
                    long.Parse((string.IsNullOrEmpty(objTravelPackage.wReqStrCounter) ? "0" : objTravelPackage.wReqStrCounter)),
                    objTravelPackage.wAccountRequested,
                    objTravelPackage.wDebitAccount, objTravelPackage.wAssistantBooker,
                    objTravelPackage.wAssistantBookerPhn, long.Parse((string.IsNullOrEmpty(objTravelPackage.wDebitAccount) ? "0" : objTravelPackage.wDebitAccount)),
                    objTravelPackage.wDepartmentRequested, long.Parse((string.IsNullOrEmpty(objTravelPackage.wStaffRequested) ? "0" : objTravelPackage.wStaffRequested)),
                    long.Parse((string.IsNullOrEmpty(objTravelPackage.wDebitAccount) ? "0" : objTravelPackage.wDebitAccount)), objTravelPackage.wDebitAccount,
                    objTravelPackage.wAsstBookerEmail, objTravelPackage.wDeptFollwedCd, objTravelPackage.wStaffFollwedRid, objTravelPackage.wStaffTelephone, objTravelPackage.wOwnerAuthTelephone, objTravelPackage.wDepositAmt);
            }
        }

        private void EnableAddExpFieldsForTravelPkg() {
            //ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM = new UcStrCounterAndAccountViewModel(Visibility.Visible, false, false);
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsUpdate = false;

            ucAdditionalExpensesDtlVM.IsEnable = true;
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnable = true;
            ucAdditionalExpensesDtlVM.UcDebitDateVM.IsEnable = true;

            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = true;
            ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode = "HKD";
            ucAdditionalExpensesDtlVM.OldPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod = "DA";
            ucAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = RollsMary.Share.Utils.Now;
        }

        private void LoadBookingDetailsByTravelPackage(GetAddExpDetailsByPackageIdResult objTravelPackage) {
            GetBookingRp _rp = __repository.GetBooking(new GetBookingRt() { pBookingId = objTravelPackage.wBookingRid });
            if (!_rp.msg.Equals("OK") || _rp.wRecordCount <= 0) {
                return;
            }

            BookingResultData = _rp.wLst.FirstOrDefault();
            LoadBookingDetailData();
        }

        private void LoadAddExpBookingDetailsByTravelPkg(GetAddExpDetailsByPackageIdResult objTravelPackage) {
            if (objTravelPackage != null) {
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.PaymentMethodName = objTravelPackage.PaymentMethodName;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID = objTravelPackage.RowID;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = objTravelPackage.wBookingRid;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost = objTravelPackage.wCost;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCurrcode = objTravelPackage.wCurrcode;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitAccount = objTravelPackage.wDebitAccountName;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitClient = objTravelPackage.wDebitClientName;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitDate = objTravelPackage.wDebitDate;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitServiceCounter = objTravelPackage.wDebitServiceCounter;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = objTravelPackage.wExpAmt;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtype = objTravelPackage.wExpenseSubtype;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtypeName = objTravelPackage.wExpenseSubtypeName;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseType = objTravelPackage.wExpenseType;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseTypeName = objTravelPackage.wExpenseTypeName;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard = objTravelPackage.wIsUseBlackCard;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = objTravelPackage.wOrderNo;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wPaymentMethod = objTravelPackage.wPaymentMethod;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo = objTravelPackage.wReceiptNo;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks = objTravelPackage.wRemark;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo = objTravelPackage.wSeqNo;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = objTravelPackage.wBookingStatus;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid = objTravelPackage.wUnqualifiedRid;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = objTravelPackage.wStatusName;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = objTravelPackage.wTotalAmt;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdBy = objTravelPackage.wUpdBy;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdDt = objTravelPackage.wUpdDt;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtDt = objTravelPackage.wCrtDt;
                ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtBy = objTravelPackage.wCrtBy;

                ucAdditionalExpensesDtlVM.ExpenseStatusId = objTravelPackage.wBookingStatus;

                ucAdditionalExpensesDtlVM.OldPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod = objTravelPackage.wPaymentMethod;
                ucAdditionalExpensesDtlVM.PaymentMethodName = objTravelPackage.PaymentMethodName;

                ucAdditionalExpensesDtlVM.ExpenseTypeId = objTravelPackage.wExpenseType;
                ucAdditionalExpensesDtlVM.ExpenseTypeName = objTravelPackage.wExpenseTypeName;
                if (ucAdditionalExpensesDtlVM.ExpenseTypeLst != null && ucAdditionalExpensesDtlVM.ExpenseTypeLst.Count > 0 && ucAdditionalExpensesDtlVM.ExpenseTypeId > 0) {
                    ucAdditionalExpensesDtlVM.ExpenseTypeOption = ucAdditionalExpensesDtlVM.ExpenseTypeLst.Where(obj => obj.Key == ucAdditionalExpensesDtlVM.ExpenseTypeId.ToString()).FirstOrDefault();
                }

                ucAdditionalExpensesDtlVM.ExpenseSubTypeId = objTravelPackage.wExpenseSubtype;
                ucAdditionalExpensesDtlVM.ExpenseSubTypeName = objTravelPackage.wExpenseSubtypeName;

                ucAdditionalExpensesDtlVM.Currency = objTravelPackage.wCurrcode;

                ucAdditionalExpensesDtlVM.TotalAmoumt = objTravelPackage.wTotalAmt;
                ucAdditionalExpensesDtlVM.ExpAmount = objTravelPackage.wExpAmt;

                ucAdditionalExpensesDtlVM.RefreshAdditionalExpensesDtlModel(ucAdditionalExpensesDtlVM.AdditionalExpensesModel);
            }
        }

        private void LoadOtherDataByTravelPkg(GetAddExpDetailsByPackageIdResult objTravelPackage) {
            if (objTravelPackage != null) {
                ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = objTravelPackage.wUpdByCName;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wUpdDt = objTravelPackage.wUpdDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wCreateDate = objTravelPackage.wCrtDt;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = objTravelPackage.wCreatedByCName;
                ucAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.IsShow = true;

                LoadVoucherList(objTravelPackage.wBookingRid);
            }
        }

        #endregion

        #region Set Default Value
        public void SetDefualtValue(ActionBookingAdditionalExpensesRt rt) {
            string pStatus = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus ?? "P";
            if (pStatus == "P" || pStatus == "CL" || pStatus == "RF" || pStatus == "UQ") {
                rt.pBookingResult.wReqDepartment = (rt.pBookingResult.wReqDepartment ?? "") == "" ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pAdditionalExpenses.wPaymentMethod = rt.pAdditionalExpenses.wPaymentMethod ?? "DA";
            }
        }

        #endregion

        private void __ucAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    ucAdditionalExpensesDtlVM.TaskSheetLstRt.pRelateAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    break;
            }

            RaisePropertyChanged("ucAdditionalExpensesDtlViewModel" + "_" + e.PropertyName);
        }

        // Not Finished, Pls don't delete, by Alfred
        #region Copy Order
        private void CopyOrderData(Object pRecord) {
            if (ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails == null || ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveAdditionalExpensesBookingFirst);
                return;
            }

            Before_CloseCommand();
            base.Run_CloseCommand();

            ActionBookingAdditionalExpensesRt actionBooking = new ActionBookingAdditionalExpensesRt();
            actionBooking.pBookingResult = new SetBookingResult {
                wRefNo = "",
                wBookingType = BookingType.ADDITIONALEXPENSES.ToString(),
                wDebitCounterRid = string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter) ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter),
                wReqCounterRid = string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter) ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter),
                wAgentCode = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCode,
                wReqAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount,
                wApprovalAgentCodeIn = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerCode,
                wReqCustomerRid = string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested) ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested),
                wDebitCustomerRid = string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount) ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount),
                wReqDepartment = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested,
                wReqUserRid = 0,
                wAsstBooker = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText == null ? "" : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText,
                wAssBookerTel = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn == null ? "" : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn,
                wDepositAmt = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt,
                wDepositDebitDt = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today,
                wUseTravelPkg = ((ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage)) ? 'Y' : 'N',
                wTravePkgRid = (string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid) || !ucAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage) ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid),
                wEventCodeRid = ucAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd) ? string.Empty : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd,
                wStaffTelephone = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone) ? string.Empty : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone,
                wStaffFollwedRid = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                wAsstBookerEmail = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail) ? string.Empty : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail,
                wOwnerAuthTelephone = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone) ? string.Empty : ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                wGiftReasonCd = string.IsNullOrWhiteSpace(ucAdditionalExpensesDtlVM.SelectedGiftReasonCd) ? string.Empty : ucAdditionalExpensesDtlVM.SelectedGiftReasonCd,
            };

            //if ((!string.IsNullOrEmpty(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested)) && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst != null && ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //    string staffSelected = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.cmbStaffReqText;
            //    GetUsers_ByDeptResult staff = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //    if (staff != null)
            //        actionBooking.pBookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
            //}

            actionBooking.pBookingResult.wReqUserRid = ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested == "" ? 0 : Convert.ToInt64(ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested);
            actionBooking.pAdditionalExpenses = new GetAdditionalExpenseResult {
                RowID = -1,
                wBookingRid = ucAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails?.wBookingId ?? -1,
                wRoomBookingRid = ucAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails?.wRoomBookingRid ?? -1,
                wBookingRefRid = -1,
                wUnqualifiedRid = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid,
                wStatus = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus,
                wCost = ucAdditionalExpensesDtlVM.Cost,
                wCurrcode = ucAdditionalExpensesDtlVM.Currency,
                wExpAmt = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt,
                wExpenseSubtype = ucAdditionalExpensesDtlVM.ExpenseSubTypeId,
                wExpenseType = ucAdditionalExpensesDtlVM.ExpenseTypeId,
                wIsUseBlackCard = ucAdditionalExpensesDtlVM.IsUseBlackCard == '\0' ? 'N' : ucAdditionalExpensesDtlVM.IsUseBlackCard,
                wOrderNo = ucAdditionalExpensesDtlVM.OrderNo,
                wPaymentMethod = ucAdditionalExpensesDtlVM.PaymentMethod,
                wTravelAgencyRid = ucAdditionalExpensesDtlVM.TravelAgencyRid,
                wRemark = ucAdditionalExpensesDtlVM.Remarks == null ? "" : ucAdditionalExpensesDtlVM.Remarks,
                wReceiptNo = ucAdditionalExpensesDtlVM.ReceiptNo == null ? "" : ucAdditionalExpensesDtlVM.ReceiptNo,
                wSeqNo = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo,
                wTotalAmt = ucAdditionalExpensesDtlVM.TotalAmoumt,
                wBookingStatus = "",
                wRefNo = "",
            };

            if (ucAdditionalExpensesDtlVM.IsShowExpenseTypeSetting) {
                actionBooking.pAdditionalExpenses.wSpaRid = ucAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? -1 : ucAdditionalExpensesDtlVM.ExpenseTypeSettingId;
                actionBooking.pAdditionalExpenses.wRestaurantRid = ucAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? ucAdditionalExpensesDtlVM.ExpenseTypeSettingId : -1;
            } else {
                actionBooking.pAdditionalExpenses.wSpaRid = -1;
                actionBooking.pAdditionalExpenses.wRestaurantRid = -1;
            }

            ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.BOOKINGFERRYLST, bRowID = ParamIn.bRowID };
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, _param.bActionType);
        }

        //private void GetAdditionalExpenseCopy() {
        //    GetAdditionalExpenseRp _rpAdditioanalExp = __repository.GetAdditionalExpense(new GetAdditionalExpenseRt() { pwBookingId = ParamIn.bRowID, bLangCd = LoginInfo.wUsrSysLang });
        //    if (_rpAdditioanalExp.msg.Equals("OK") && _rpAdditioanalExp.wRecordCount > 0) {
        //        ParamIn.bData = _rpAdditioanalExp.wLst.FirstOrDefault();
        //    }

        //    GetAdditionalExpenseResult tempAdditionalExpenseResultData = ParamIn.bData as GetAdditionalExpenseResult;
        //    GetAdditionalExpensesResultData = ParamIn.bData as GetAdditionalExpenseResult;

        //    ucAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";
        //    ucAdditionalExpensesDtlVM.IsRelatedBookingVisible = false;

        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid = tempAdditionalExpenseResultData.wBookingRefRid;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost = tempAdditionalExpenseResultData.wCost;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCurrcode = tempAdditionalExpenseResultData.wCurrcode;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitDate = tempAdditionalExpenseResultData.wDebitDt;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = tempAdditionalExpenseResultData.wExpAmt;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseType = tempAdditionalExpenseResultData.wExpenseType;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtype = tempAdditionalExpenseResultData.wExpenseSubtype;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard = tempAdditionalExpenseResultData.wIsUseBlackCard;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = tempAdditionalExpenseResultData.wOrderNo;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wPaymentMethod = tempAdditionalExpenseResultData.wPaymentMethod;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo = tempAdditionalExpenseResultData.wReceiptNo;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks = tempAdditionalExpenseResultData.wRemark;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid = tempAdditionalExpenseResultData.wRestaurantRid;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid = tempAdditionalExpenseResultData.wRoomBookingRid;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid = tempAdditionalExpenseResultData.wSpaRid;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = tempAdditionalExpenseResultData.wTotalAmt;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid = tempAdditionalExpenseResultData.wTravelAgencyRid;
        //    ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid = tempAdditionalExpenseResultData.wUnqualifiedRid;
        //}

        private async void GetBookingCopy() {
            IsBusy = true;
            try {
                GetBookingRp _rp = await __repository.GetBookingAsync(new GetBookingRt() { pBookingId = ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid });
                ;
                if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0) {
                    GetBookingResult tempBookingResultData = _rp.wLst.FirstOrDefault();
                    BookingResultData = tempBookingResultData;
                    LoadBookingDetailDataCopy(tempBookingResultData);
                    LoadBookingDetailData();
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
            if (ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails != null) {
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
        #region 获取扣數櫃台的貨幣
        private void getDebitCounterCurrrCode() {
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode = SysInfo.mServiceCounter.Where(x => x.RowID == ActionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
            if (ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode == null)
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode = "HKD";
        }

        #endregion

        #region Print Receipt
        protected override long? BookingRefRid => this.BookingResultData?.RowID;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.GetAdditionalExpensesResultData?.wCreatedByCName ?? this.ActionAdditionalExpensesResultData.pAdditionalExpenses.wCreatedByCName,
                ReceitNo = this.GetAdditionalExpensesResultData?.wRefNo ?? this.ActionAdditionalExpensesResultData.pAdditionalExpenses.wRefNo,
                CurrencyType = this.GetAdditionalExpensesResultData?.wCurrcode ?? this.ActionAdditionalExpensesResultData.pAdditionalExpenses.wCurrcode,
                PayMethod = this.ucAdditionalExpensesDtlVM.PaymentMethodLst.FirstOrDefault(item => item.Key == this.ucAdditionalExpensesDtlVM.PaymentMethod)?.Title?.Replace($"{this.ucAdditionalExpensesDtlVM.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.GetAdditionalExpensesResultData?.wRefNo ?? this.ActionAdditionalExpensesResultData.pAdditionalExpenses.wRefNo,
                        BookingType = this.GetBookingTypeName(this.GetAdditionalExpensesResultData?.wParentBookingType ?? (this.ActionAdditionalExpensesResultData.pAdditionalExpenses?.wParentBookingType)),
                        UnitPrice = this.ucAdditionalExpensesDtlVM.TotalAmoumt,
                        Quantity = 1,
                        DebitDate = this.ucAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate,
                        Contents = new AdditionalExpenesInfo[] {
                            new AdditionalExpenesInfo {
                                BookerName = this.ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerName,
                                ExpType = this.ucAdditionalExpensesDtlVM.ExpenseTypeOption?.Title?.Split('-').Last(),
                                ExpSubType = this.ucAdditionalExpensesDtlVM.ExpenseSubTypeLst.FirstOrDefault(item => item.Key == this.ucAdditionalExpensesDtlVM.ExpenseSubTypeId.ToString())?.Title?.Split('-').Last()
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