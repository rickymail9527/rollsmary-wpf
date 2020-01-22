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
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel {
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
        private string __oldBookingStatus = "P"; // 订单Get到数据后，Save后的状态，Save时此值需要回传，除了LoadAdditionalExpeneDataCallback，其他地方禁止设置此值 

        private IBookingRepository __repository;

        private const string __errorMessageFormat = "Additional Expense Detail {0} - {1}";
        private string __nonceGuid = Guid.NewGuid().ToString();

        // SMS
        private long? __originalBookingRid = null;
        private string __originalBookingStatus = "P";

        private GetAdditionalExpenseByBookingRefRidResult __oldAdditionalExpenseResult;
        private ObservableCollection<VoucherDetails> __oldVoucherLst;
        #endregion private properties

        #region PROPERTY
        private UcAdditionalExpensesDtlViewModel __ucAdditionalExpensesDtlVM;
        public UcAdditionalExpensesDtlViewModel UcAdditionalExpensesDtlVM {
            get {
                //Load when using control
                if (__ucAdditionalExpensesDtlVM == null) {
                    __ucAdditionalExpensesDtlVM = new UcAdditionalExpensesDtlViewModel();
                    __ucAdditionalExpensesDtlVM.PropertyChanged += UcAdditionalExpensesDtlVM_PropertyChanged;
                    __ucAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.PropertyChanged += UcAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged;
                    __ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails = new AdditionalExpensesDetails();
                    __ucAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesServiceCounter = new AdditionalExpenseServiceCounter();
                    __ucAdditionalExpensesDtlVM.OpenBookingCommand = new RelayCommand(OpenBooking);
                    __ucAdditionalExpensesDtlVM.OpenPassengerCommand = new RelayCommand<object>(OpenPassenger);
                    __ucAdditionalExpensesDtlVM.OpenRelatedCashTransferCommand = new RelayCommand(OpenRelatedCashTransfer);
                    __ucAdditionalExpensesDtlVM.CopyBookingCommand = new RelayCommand(CopyBooking);
                }

                return __ucAdditionalExpensesDtlVM;
            }
        }

        private GetBookingResult __bookingResult;
        public GetBookingResult BookingResult {
            get { return __bookingResult ?? (__bookingResult = new GetBookingResult()); }
            set { Set(() => BookingResult, ref __bookingResult, value); }
        }

        private GetAdditionalExpenseByBookingRefRidResult __additionalExpenseResult;
        public GetAdditionalExpenseByBookingRefRidResult AdditionalExpenseResult {
            get { return __additionalExpenseResult ?? (__additionalExpenseResult = new GetAdditionalExpenseByBookingRefRidResult()); }
            set { Set(() => AdditionalExpenseResult, ref __additionalExpenseResult, value); }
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
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await UcAdditionalExpensesDtlVM.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                long pBookingRid = ParamIn.bRowID;

                bool hasError = await this.LoadData(pBookingRid);

                //No Record, close the detail window
                if (hasError) {
                    base.PopupClose();
                    return;
                }
            }

            // 2019-07-24: OP#31780
            if (ParamIn.bActionType == ActionType.INSERT) {
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedDepartment = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.DepartmentLst?.FirstOrDefault(item => item.Key == "ROOM");
            }

            var _bookingStatus = AdditionalExpenseResult.wBookingStatus?.ToUpper() ?? "P";

            if (ParamIn?.bActionType == ActionType.INSERT && ParamIn.bRowID > 0) {
                if (new[] { "ROOM", "HELI", "PASSANGER", "PRIVATE PLANE", "AIR TICKET" }.Contains(ParamIn.bMsg?.ToUpper())) {
                    var _addExp = ParamIn.bData as AdditionalExpensesDetails;
                    if (_addExp != null) {
                        UcAdditionalExpensesDtlVM.OldPaymentMethod = _addExp.wPaymentMethod;
                        UcAdditionalExpensesDtlVM.PaymentMethod = _addExp.wPaymentMethod;
                        UcAdditionalExpensesDtlVM.OrderNo = _addExp.wOrderNo;
                        UcAdditionalExpensesDtlVM.TotalAmoumt = _addExp.wTotalAmt;
                        UcAdditionalExpensesDtlVM.ExpenseSubTypeId = _addExp.wExpenseSubtype;
                        UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid = _addExp.wRoomBookingRid;
                        await SetServiceCounterAndAccountForRelatedBooking(_addExp.pAdditionalExpensesServiceCounter);
                    }
                } else if (string.Compare(ParamIn.bMsg, "Travel Package", true) != 0) {
                    await SetServiceCounterAndAccountForRelatedBooking((ParamIn.bData as AdditionalExpenseServiceCounter));
                }

                // 根據【預訂類型】設置默認消費類型
                UcAdditionalExpensesDtlVM.SetBookingDefaultExpenseType(ParamIn.bMsg);
                // 【相關訂務】.wBookingRid
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = ParamIn.bRowID;
                // 【其他消費】默認跟【相關訂務】的服務櫃檯等信息一致
                await SetServiceCounterAndAccount(ParamIn.bData as AdditionalExpenseServiceCounter);

                // 保存一份Comapre緩存信息
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                KeepOldBookingResult();
            }

            if (string.Compare(ParamIn.bMsg, "Travel Package", true) == 0) {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    SetAdditionalExpensesDefaultValue();
                    SetDefaultValueForTravelPkg();

                    var _travelPkg = (ParamIn?.bData as ActionBookingTravelPkgRt);
                    if (_travelPkg != null) {
                        UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID.ToString();
                        BookingResult.wTravePkgRid = _travelPkg.pBookingTravelPkgResult.RowID;
                        await SetBookingDetailByTravelPkg(_travelPkg);
                    }

                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                    KeepOldBookingResult();
                }
            } else {
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                    SetAdditionalExpensesDefaultValue();

                } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    UcAdditionalExpensesDtlVM.BookingStatus = _bookingStatus;

                    // 是否顯示【相關預訂】
                    // AdditionalExpensesResult.wBookingRid == AdditionalExpensesResult.wBookingRefRid 非預訂產生的【其他消費】
                    // 預訂 --> Edit【其他消費】： ParamIn.bPageActionType = "additionalexpensedetails"
                    // 【其他消費管理】 --> Edit: ParamIn.bPageActionType = "ActionAdditionalExpenses"
                    // 只有在【其他消費管理】Edit的Record才顯示相關訂務
                    // 在【其他消費管理】創建的Record不顯示相關訂務
                    // 從其他預訂Edit，不顯示相關預訂
                    if (AdditionalExpenseResult.wBookingRid == AdditionalExpenseResult.wBookingRefRid
                    || (string.Compare(ParamIn.bPageActionType?.ToString(), "additionalexpensedetails", true) == 0)) {
                        UcAdditionalExpensesDtlVM.IsRelatedBookingVisible = false;
                    } else {
                        UcAdditionalExpensesDtlVM.IsRelatedBookingVisible = true;
                    }

                    UcAdditionalExpensesDtlVM.BookingRefNo = BookingResult.wRefNo; // 其他消費預訂編號
                    UcAdditionalExpensesDtlVM.RelatedBookingRefNo = AdditionalExpenseResult.wParentRefNo; // 相關訂務編號
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = _bookingStatus;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wUpdByCName = AdditionalExpenseResult.wUpdByCName;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wUpdDt = AdditionalExpenseResult.wUpdDt;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wCreateDate = AdditionalExpenseResult.wCrtDt;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.wCreatedByCName = AdditionalExpenseResult.wCreatedByCName;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.IsShow = true;

                    //如果該條record是昨天createb，按金 = 0 ,訂單 = 處理中，按金日期= 昨天的日期，但今天再開的時候，就要自動update至今天的日期
                    if (BookingResult?.wDepositAmt == 0 && _bookingStatus == "P") {
                        BookingResult.wDepositDebitDt = DateTime.Now.Date;
                    }

                    await this.UpdateBookingData();
                    this.UpdateAdditionalExpenseData();

                    UcAdditionalExpensesDtlVM.ReceiptNo = AdditionalExpenseResult.wReceiptNo;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;

                    //工作日誌
                    UcAdditionalExpensesDtlVM.IsVisAddMode = Visibility.Visible;
                    UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedRid = BookingResult.RowID;
                    UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedType = "eBooking";

                    // 相關文件
                    UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefRID = BookingResult.RowID;
                    UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";

                    //相關消費（射數）
                    UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.IsVisible = true;
                    UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.Status = 'A';
                    UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.LangCd = LoginInfo.wUsrSysLang;
                    UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.BookingRid = BookingResult.RowID;
                    UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.LoadData();

                    UcAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = BookingResult.RowID;
                    await UcAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();

                    UcAdditionalExpensesDtlVM.IsShowCopy = LoginInfo.RoleFunctionList.Any(x => x.wFunctionCd == FunctionCd && x.wActionType == "COPY") ? Visibility.Visible : Visibility.Hidden;

                    __originalBookingStatus = _bookingStatus;
                    __originalBookingRid = BookingResult.RowID;
                    __oldVoucherLst = UcAdditionalExpensesDtlVM.VoucherLst;
                } else if (ParamIn.bActionType.Equals(ActionType.COPY)) {
                    ParamIn.bActionType = ActionType.INSERT;

                    var actionBooking = ParamIn.bData as ActionBookingAdditionalExpensesRt;
                    var bookingResult = new GetBookingResult();
                    var addExpResult = new GetAdditionalExpenseByBookingRefRidResult();
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pBookingResult, ref bookingResult);
                    RollsMary.Share.Utils.CopyClassProperties(actionBooking.pAdditionalExpenseResult, ref addExpResult);
                    BookingResult = bookingResult;
                    AdditionalExpenseResult = addExpResult;

                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;

                    await this.UpdateBookingData();
                    this.UpdateAdditionalExpenseData();

                    UcAdditionalExpensesDtlVM.BookingStatus = "P";
                    UcAdditionalExpensesDtlVM.ReceiptNo = AdditionalExpenseResult.wReceiptNo;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = DateTime.Now.Date;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = DateTime.Now;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.UcUpdatedbyVM.IsShow = false;
                }

                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                KeepOldBookingResult();
            }


            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A", "I" }.Contains(_bookingStatus));

            if (ParamIn != null) {
                this.PageActionType = ParamIn.bActionType;
                UcAdditionalExpensesDtlVM.PageActionType = ParamIn.bActionType;
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.PageActionType = ParamIn.bActionType;
            }

            if (_bookingStatus == "RF")
                UcAdditionalExpensesDtlVM.UcDebitDateVM.IsEnableCancelDebitDate = false;

            if (UcAdditionalExpensesDtlVM.PaymentMethod == "DC"
                && UcAdditionalExpensesDtlVM?.UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0)
                UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = false;

            // 使用戶口Program Setting
            if (AdditionalExpenseResult.wPaymentMethod == "PR") {
                await UcAdditionalExpensesDtlVM.LoadProgramLst(BookingResult.wReqAgentCodeIn);
            }

            if (BookingResult.wProgramCentreRid > 0) {
                UcAdditionalExpensesDtlVM.SelectedProgram = UcAdditionalExpensesDtlVM.ProgramLst?.FirstOrDefault(item => item.Key == BookingResult.wProgramCentreRid.ToString());
            }


            base.Preload();

            UcAdditionalExpensesDtlVM.IsFirstLoad = false;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsInitState = false;
            this.IsDirty = ParamIn.bActionType == ActionType.INSERT;
            this.IsBusy = false;
        }

        protected override void PreCheckUpdateActionBar() {
            // 新建訂單，未保存前，不能做【確認消費】、【取消】、【不達標】操作
            if (!string.IsNullOrWhiteSpace(BookingResult?.wRefNo)) {
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.BookingStatus)) {
                    LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = LabelExt5 = string.Empty;

                    if (UcAdditionalExpensesDtlVM.BookingStatus.ToLower().Equals("p")) { // In progress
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
                    } else if (UcAdditionalExpensesDtlVM.BookingStatus.ToLower().Equals("c")) { // Completed                                  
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

                Set_CommandEnable();
                ReinitializeCommandBarState();
            }

            LockUnLockFields(UcAdditionalExpensesDtlVM.BookingStatus);

            base.PreCheckUpdateActionBar();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateBooking() || !ValidateAdditionalExpensesDtl()) {
                return false;
            }

            string _bookingStatus = UcAdditionalExpensesDtlVM.BookingStatus ?? "P";
            if (_bookingStatus == "C"
                && __originalBookingStatus != "C"
                && BookingResult.wDepositAmt > 0
                && Convert.ToDateTime(UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate).Date != Convert.ToDateTime(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositDebitDate).Date) {
                if (MessageBox.Show(Lang.msg_DifferenceDates_IsSave, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            var hasError = await this.SaveBookingResult(base.UpdateUserRid.GetValueOrDefault(0));
            if (!hasError) {
                this.PreCheckUpdateActionBar();
                base.Run_SaveCommand();
            }
        }

        public override void Run_Ext1Command() {
            switch (Ext1ActionType) {
                case "CONFIRMPAYMENT": // 確認消費
                    string _oldBookingStatus = UcAdditionalExpensesDtlVM.BookingStatus;
                    UcAdditionalExpensesDtlVM.BookingStatus = "C";
                    //CHECKE 必填项
                    if (!ValidateBooking() || !ValidateAdditionalExpensesDtl()) {
                        UcAdditionalExpensesDtlVM.BookingStatus = _oldBookingStatus;
                    } else {
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                        UcAdditionalExpensesDtlVM.UcDebitDateVM.IsOtherReasonVisible = false;
                        UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;
                    }
                    break;
                case "REFUND": //退款
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = "RF";
                    UcAdditionalExpensesDtlVM.BookingStatus = "RF";
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = DateTime.Now.Date;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = DateTime.Now.Date;
                    UcAdditionalExpensesDtlVM.IsDebitDateViewEnable = true;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = true;
                    break;
            }
        }

        public override void Run_Ext2Command() { // 取消
            UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = "CL";
            UcAdditionalExpensesDtlVM.BookingStatus = "CL";
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = false;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = DateTime.Now.Date;
        }

        public override async void Run_Ext3Command() { // 不達標
            //取消按金的日期 不可早於 確認該筆按金時的日期
            if (BookingResult != null && BookingResult.wDepositAmt > 0 &&
                (Convert.ToDateTime(UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate).Date < BookingResult.wDepositDebitDt.Date)) {
                ShowMessage(DialogType.Caution, Lang.msgCancelDepositError);
                return;
            }
            if (this.BookingResult?.RowID > 0) {
                var _result = new GetUnqualifiedResult {
                    wAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn,
                    wBookingRid = BookingResult.RowID,
                    wBookingType = "eBooking"
                };
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ADDITIONALEXPENESINFODTL };
                CreatePopup(typeof(UnqualifiedDtlView), "", _param, true, ActionType.INSERT, true, false);

                if (_param.bRefNo == "UNQUILIFED" && _param.bRowID > 0) {
                    Set_CommandEnable(CommandLst.Ext1Command, false);
                    Set_CommandEnable(CommandLst.Ext2Command, false);
                    Set_CommandEnable(CommandLst.Ext3Command, false);

                    UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = "UQ";
                    UcAdditionalExpensesDtlVM.BookingStatus = "UQ";
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt = 0;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = false;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsOtherReasonVisible = false;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;

                    _result = _param.bData as GetUnqualifiedResult;
                    if (_result?.wUpdBy > 0) {
                        // Save RF Result
                        var hasError = await this.SaveBookingResult(_result.wUpdBy);
                        if (!hasError) {
                            this.PreCheckUpdateActionBar();
                            base.Run_SaveCommand();
                        }
                    }
                }
            }
        }

        public override async void Run_DelCommand() {
            var hasError = await this.DeleteBookingResult();
            if (!hasError) {
                base.Run_DelCommand();
                base.Run_CloseCommand();
            }
        }

        #region Booking Receipt
        protected override long? BookingRefRid => this.BookingResult?.RowID;

        protected override GetBookingReceiptRt GetBookingReceiptRt() {
            return new GetBookingReceiptRt {
                FunctionCd = this.FunctionCd,
                CustomerName = this.UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerName,
                CustomerPhone = this.UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone,
                CreateUsrName = this.AdditionalExpenseResult?.wCreatedByCName,
                ReceitNo = this.AdditionalExpenseResult?.wRefNo,
                CurrencyType = this.AdditionalExpenseResult?.wCurrcode,
                PayMethod = this.UcAdditionalExpensesDtlVM.PaymentMethodLst.FirstOrDefault(item => item.Key == this.UcAdditionalExpensesDtlVM.PaymentMethod)?.Title?.Replace($"{this.UcAdditionalExpensesDtlVM.PaymentMethod} - ", ""),
                Bookings = new BookingRt[] {
                    new BookingRt {
                        BookingRid = this.BookingRefRid,
                        BookingRefNo = this.AdditionalExpenseResult?.wRefNo,
                        BookingType = this.GetRelatedBookingName(this.AdditionalExpenseResult?.wParentBookingType),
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

        private string GetRelatedBookingName(string pBookingType) {
            string name = null;
            switch (pBookingType?.ToUpper()) {
                case "AIRTICKET":
                    name = Lang.typeAIR_TICKET_Core;
                    break;
                case "CHANGEHOTEL":
                    name = Lang.typeCHANGECHECKINDATEDTL_Core;
                    break;
                case "CHK_IN_SVC":
                    name = Lang.typeCHECK_IN_SERVICE_Core;
                    break;
                case "FERRY":
                    name = Lang.wFerryTicket;
                    break;
                case "HELI":
                    name = Lang.wHelicopterTicket;
                    break;
                case "HOTEL":
                    name = Lang.wHotel1;
                    break;
                case "LEADING_SERVICE":
                    name = Lang.typeLEADINGSERVICE_Core;
                    break;
                case "PICKUP_SERVICE":
                    name = Lang.wPickupService;
                    break;
                case "PP":
                    name = Lang.typePRIVATEPLANETICKET_Core;
                    break;
                case "RESTAURANT":
                    name = Lang.wRestaurant;
                    break;
                case "ROOM":
                    name = Lang.wHotelRoom;
                    break;
                case "SHOWTICKET":
                    name = Lang.wShow;
                    break;
                case "TOUR":
                    name = Lang.wBookingTour;
                    break;
                case "TRAVEL_PACKAGE":
                    name = Lang.wTravelPackage;
                    break;
                case "VISA":
                    name = Lang.wBookingVisa;
                    break;
                default:
                    name = Lang.typeADDITIONALEXPENSESDTL_Core;
                    break;
            }

            return name;
        }
        #endregion
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void UcAdditionalExpensesDtlVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcAdditionalExpensesDtlVM" + "_" + e.PropertyName);
        }

        private async void UcAdditionalExpensesDtlVM_UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelateAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn;
                    if (!this.IsInitState) {
                        var _programAgent = UcAdditionalExpensesDtlVM.ProgramAgentLst?.FirstOrDefault(ma => ma.wAgentCodeIn == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCodeIn);
                        UcAdditionalExpensesDtlVM.PaymentMethodLst.Where(item => item.Key == "PR").Foreach(item => item.IsEnabled = _programAgent != null);
                        UcAdditionalExpensesDtlVM.PaymentMethod = _programAgent != null ? "PR" : (UcAdditionalExpensesDtlVM.PaymentMethod == "PR" ? "DA" : UcAdditionalExpensesDtlVM.PaymentMethod);

                        if (_programAgent != null) {
                            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wAgentCode = string.Compare(_programAgent.wLocation, "macau", true) == 0 ? "ZZ2992" : "ZZ2994";
                            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wAgentCodeIn = null;
                            await UcAdditionalExpensesDtlVM.LoadProgramLst(_programAgent.wAgentCodeIn);
                        } else {
                            UcAdditionalExpensesDtlVM.ProgramLst?.Clear();
                        }

                        UcAdditionalExpensesDtlVM.SelectedProgram = UcAdditionalExpensesDtlVM.ProgramLst?.Where(item => item.IsEnabled).FirstOrDefault();
                        UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = UcAdditionalExpensesDtlVM.PaymentMethod != "PR";
                        var _isProgramAgent = UcAdditionalExpensesDtlVM.ProgramAgentLst?.Count(item => item.wAgentCodeIn == UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM?.wAgentCodeIn) > 0;
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = UcAdditionalExpensesDtlVM.PaymentMethod != "PR" || !_isProgramAgent;
                    }

                    break;
            }

            RaisePropertyChanged("UcAdditionalExpensesDtlVM" + "_" + e.PropertyName);
        }
        #endregion

        #region Load Data
        private async Task<bool> LoadData(long pBookingRid) {
            bool hasError = false;
            if (pBookingRid > 0) {
                try {
                    GetBookingRp _bookingRp = null;
                    GetAdditionalExpenseByBookingRefRidRp _addExpRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _bookingRp = this.LoadBookingData(pBookingRid),
                            () => _addExpRp = this.LoadAdditionalExpenseData(pBookingRid));
                    });

                    if (!hasError)
                        hasError = this.LoadBookingDataCallback(_bookingRp);

                    if (!hasError)
                        hasError = this.LoadAdditionalExpenseDataCallback(_addExpRp);

                    if (!hasError)
                        await this.LoadBookingRelatedData(pBookingRid);
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wAddExp, ParamIn.bActionType.ToString(), e.Message));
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
                        BookingResult = _rp.wLst.First();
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

        private GetAdditionalExpenseByBookingRefRidRp LoadAdditionalExpenseData(long pBookingRefRid) {
            var _rt = new GetAdditionalExpenseByBookingRefRidRt() {
                pBookingRefRid = pBookingRefRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRefRid <= 0 ? null : __repository.GetAdditionalExpenseByBookingRefRid(_rt);
        }

        private bool LoadAdditionalExpenseDataCallback(GetAdditionalExpenseByBookingRefRidRp _rp) {
            bool hasError = true;
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        AdditionalExpenseResult = _rp.wLst.First();
                        this.__oldBookingStatus = AdditionalExpenseResult.wBookingStatus; // 唯一设置此值的地方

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

        private async Task LoadBookingRelatedData(long pBookingRid) {
            GetVoucherByBookingRidRp _voucherRp = null;
            GetBookingRoomByBookingRidRp _roomBookingRp = null;
            GetPassengerByBookingRidRp _passengerRp = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _voucherRp = this.LoadVoucherData(pBookingRid),
                    () => _passengerRp = this.LoadPassengerLink(AdditionalExpenseResult, ParamIn.bPageActionType?.ToString()),
                    // hotel --> room（如果不是房間預訂，pRoomBookingRid = 0，pRoomBookingRid <= 0，不Call api，直接返回null）
                    () => _roomBookingRp = this.LoadRoomBookingData(string.Compare(AdditionalExpenseResult.wParentBookingType, "room", true) == 0 ? AdditionalExpenseResult.wRoomBookingRid : 0));
            });

            this.LoadRoomBookingDataCallback(_roomBookingRp);
            this.LoadVoucherDataCallback(_voucherRp);
            this.LoadPassengerLinkCallback(_passengerRp, AdditionalExpenseResult?.wPersonRid);
        }

        private GetVoucherByBookingRidRp LoadVoucherData(long pBookingRid) {
            var _rt = new GetVoucherByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pBookingRid <= 0 ? null : __repository.GetVoucherByBookingRid(_rt);
        }

        private void LoadVoucherDataCallback(GetVoucherByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                UcAdditionalExpensesDtlVM.VoucherLst = new ObservableCollection<VoucherDetails>(
                    _rp.wLst.Select(item => new VoucherDetails {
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
                UcAdditionalExpensesDtlVM.VoucherLst = new ObservableCollection<VoucherDetails>();
            }
        }

        private GetPassengerByBookingRidRp LoadPassengerLink(GetAdditionalExpenseByBookingRefRidResult pAdditionalExpenseResult, string pPageActionType) {
            if (pAdditionalExpenseResult == null
                || pAdditionalExpenseResult.wBookingRid <= 0
                || pAdditionalExpenseResult.wBookingRefRid <= 0
                || string.IsNullOrWhiteSpace(pAdditionalExpenseResult.wPersonRid) // 沒有關聯到客人，不Call api
                || pAdditionalExpenseResult.wPersonRid == "0"
                || pAdditionalExpenseResult.wPersonRid == "-1"
                || pAdditionalExpenseResult.wBookingRid == pAdditionalExpenseResult.wBookingRefRid
                || (string.Compare(pPageActionType, "additionalexpensedetails", true) == 0))
                return null;

            long _bookingRid = pAdditionalExpenseResult.wBookingRid;
            string _bookingType = pAdditionalExpenseResult.wParentBookingType;

            if (pAdditionalExpenseResult.wParentBookingType == "CHK_IN_SVC")
                _bookingType = "CS";
            else if (pAdditionalExpenseResult.wParentBookingType == "TOUR")
                _bookingType = "TOURGUIDE";
            else if (pAdditionalExpenseResult.wParentBookingType == "HOTEL")
                _bookingRid = pAdditionalExpenseResult.wRoomBookingRid;


            var _rt = new GetPassengerByBookingRidRt() {
                pBookingRid = _bookingRid,
                pType = _bookingType,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetPassengerByBookingRid(_rt);
        }

        private void LoadPassengerLinkCallback(GetPassengerByBookingRidRp _rp, string pPersonRidStr) {
            if (_rp?.wLst?.Length > 0 && !string.IsNullOrWhiteSpace(pPersonRidStr)) {
                string[] bookingType = new[] { "AIRTICKET", "CS", "HELI", "FERRY", "TRAVEL_PACKAGE", "PP", "VISA", "PICKUPSERVICE", "TOURGUIDE", "HOTEL" };
                foreach (var result in _rp.wLst) {
                    result.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == result.wPersonRole.Trim())?.wTitle;
                    result.wPersonTravelDocTypeName = bookingType.Contains(result.wPersonTravelDocTypeName) ? result.wPersonTravelDocTypeName : SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "ID_TYPE" && x.wCode == result.wPersonTravelDocTypeName.Trim())?.wTitle;
                }

                //过滤非本消费的客户
                UcAdditionalExpensesDtlVM.RelatedPassengerLst = _rp.wLst?.Where(item => pPersonRidStr.Contains(item.wPersonRid.ToString()) == true).Select(item => new GetPassengerByBookingRidResult {
                    ExtensionData = item.ExtensionData,
                    RowID = item.RowID,
                    wAccount = item.wAccount,
                    wAgentCode_Display = item.wAgentCode_Display,
                    wAirportTravelClass = item.wAirportTravelClass,
                    wAmount = item.wAmount,
                    wArrivalAirport = item.wArrivalAirport,
                    wArrivalTime = item.wArrivalTime,
                    wBookingRid = item.wBookingRid,
                    wCancelBy = item.wCancelBy,
                    wCancelDebitDt = item.wCancelDebitDt,
                    wCancelDt = item.wCancelDt,
                    wCancelReasonCd = item.wCancelReasonCd,
                    wChangeOrderCount = item.wChangeOrderCount,
                    wChangeOrderStatus = item.wChangeOrderStatus,
                    wClientTicketNo = item.wClientTicketNo,
                    wCName = item.wCName,
                    wCost = item.wCost,
                    wCrtBy = item.wCrtBy,
                    wCrtDt = item.wCrtDt,
                    wDepartureAirport = item.wDepartureAirport,
                    wDepartureTime = item.wDepartureTime,
                    wEName = item.wEName,
                    wGender = item.wGender,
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
                    wPersonTravelDocTypeName = item.wPersonTravelDocTypeName,
                    wRecordCount = item.wRecordCount,
                    wRefNo = item.wRefNo,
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

        private GetBookingRoomByBookingRidRp LoadRoomBookingData(long pRoomBookingRid) {
            var _rt = new GetBookingRoomByBookingRidRt() {
                pBookingRoomRid = pRoomBookingRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pRoomBookingRid <= 0 ? null : __repository.GetBookingRoomByBookingRid(_rt);
        }

        private void LoadRoomBookingDataCallback(GetBookingRoomByBookingRidRp _rp) {
            if (_rp?.wLst?.Length > 0) {
                var _roomBookingResult = _rp.wLst.First();
                UcAdditionalExpensesDtlVM.IsShowRoomBookingRelatedSection = true;
                UcAdditionalExpensesDtlVM.RoomNo = _roomBookingResult.wRoomNo;
                UcAdditionalExpensesDtlVM.RelatedBookingRefNo = _roomBookingResult.wRefNo;
                UcAdditionalExpensesDtlVM.CheckInDate = _roomBookingResult.wStartDate.ToString(ConstantString.STR_DATE);
                UcAdditionalExpensesDtlVM.CheckOutDate = _roomBookingResult.wEndtDate.ToString(ConstantString.STR_DATE);
            }
        }

        #endregion

        #region Save Booking
        private async Task<bool> SaveBookingResult(long pUpdBy) {
            bool hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    if (string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.BookingStatus))
                        UcAdditionalExpensesDtlVM.BookingStatus = "P";

                    var _bookingStatus = UcAdditionalExpensesDtlVM.BookingStatus.ToUpper();

                    var _rt = new ActionBookingAdditionalExpensesRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bNonceToken = __nonceGuid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pBookingResult = SetBookingResult(_bookingStatus, pUpdBy);
                    _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(_bookingStatus, pUpdBy);
                    _rt.pVoucherLst = SetVoucherLst(_bookingStatus, pUpdBy);
                    //if status is P
                    this.SetDefualtValue(_rt, _bookingStatus);

                    //其它消费 关联到小单（客户、房间）
                    var ade = ParamIn.bData as AdditionalExpensesDetails;
                    if (!string.IsNullOrEmpty(ade?.wPersonRid)) {
                        _rt.pAdditionalExpenseResult.wPersonRid = ade.wPersonRid;
                    } else {
                        _rt.pAdditionalExpenseResult.wPersonRid = (ParamIn.bData as GetAdditionalExpenseResult)?.wPersonRid ?? string.Empty;
                    }

                    //获取扣數櫃台的貨幣
                    _rt.pAdditionalExpenseResult.wCurrcode = this.GetDebitCounterCurrrCode(_rt.pBookingResult.wDebitCounterRid);

                    //datime 转string 转到WCF 解决时区
                    _rt.pBookingResult.wCancelDate = _rt.pBookingResult.wCancelDt?.ToString(ConstantString.STR_DATETIME);
                    _rt.pBookingResult.wDepositDebitDate = _rt.pBookingResult.wDepositDebitDt.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wCancelDebitDate = _rt.pBookingResult.wCancelDebitDt?.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wDebitDate = _rt.pBookingResult.wDebitDt.ToString(ConstantString.STR_DATE);
                    _rt.pBookingResult.wExpDateTime = UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime?.ToString(ConstantString.STR_DATETIME);

                    var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, BookingResult.RowID, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else if (_rp.wBookingRid > 0) {
                        hasError = false;

                        await this.LoadData(_rp.wBookingRid);

                        await this.UpdateBookingData();
                        this.UpdateAdditionalExpenseData();

                        BookingStatus = _bookingStatus;
                        UcAdditionalExpensesDtlVM.BookingRefNo = BookingResult.wRefNo;

                        UcAdditionalExpensesDtlVM.IsVisAddMode = Visibility.Visible;
                        UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedRid = BookingResult.RowID;
                        UcAdditionalExpensesDtlVM.TaskSheetLstRt.pRelatedType = "eBooking";

                        UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefRID = BookingResult.RowID;
                        UcAdditionalExpensesDtlVM.GetDocumentByRefTableRt.pRefTable = "eBooking";

                        //Booking Related Expenses Transaction
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.BookingRid = BookingResult.RowID;
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.LangCd = LoginInfo.wUsrSysLang;
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.Status = 'A';
                        UcAdditionalExpensesDtlVM.UcBookingRelatedExpTranLstVM.LoadData();

                        UcAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = BookingResult.RowID;
                        await UcAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();

                        if (_bookingStatus == "RF")
                            UcAdditionalExpensesDtlVM.UcDebitDateVM.IsEnableCancelDebitDate = false;

                        UcAdditionalExpensesDtlVM.OldPaymentMethod = AdditionalExpenseResult.wPaymentMethod;
                        UcAdditionalExpensesDtlVM.PaymentMethod = AdditionalExpenseResult.wPaymentMethod;
                        UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetOldObject();
                        KeepOldBookingResult();

                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        if (ParamIn.bActionType == ActionType.INSERT)
                            ParamIn.bActionType = ActionType.UPDATE;

                        // Send SMS
                        //----------------------------------------------------------
                        if (ParamIn.bActionType != ActionType.INSERT && !(ParamIn.bMsg != null && (ParamIn.bMsg.Equals("Heli") || ParamIn.bMsg.Equals("Air Ticket")))) {
                            if (__originalBookingStatus != _bookingStatus && (_bookingStatus == "C" || _bookingStatus == "RF")) {
                                string _smsTemplateType = "";
                                if (_bookingStatus == "C") {
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING;
                                } else if (_bookingStatus == "RF") {
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND;
                                }

                                try {
                                    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                                        bPageActionType = _smsTemplateType,
                                        bRowID = _rp.wBookingRid,
                                        bMsg = AdditionalExpenseResult.wRoomBookingRid.ToString(),
                                        bRefNo = "SMS_CRM_ADDITIONALEXPENSESBOOKING",
                                        bGuid = __nonceGuid
                                    }, true);

                                    __originalBookingStatus = _bookingStatus;
                                } catch (Exception ex) {
                                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.global_msgErrSMS, ParamIn.bActionType.ToString(), ex.Message));
                                }
                            }
                        }
                        //------------------------------------
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Info Detail", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;

                    ParamOut = ParamIn;
                    ParamOut.bGuid = __nonceGuid;
                }
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus?.ToUpper() ?? "P";

            var _bookingResult = new SetBookingResult {
                RowID = this.BookingResult.RowID,
                wRefNo = this.BookingResult.wRefNo,
                wGUID = Guid.NewGuid(),
                wBookingType = BookingType.ADDITIONALEXPENSES.ToString(),
                wDebitCounterRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(0),
                wReqCounterRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(0),
                wAgentCode = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCode,
                wReqAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAccountRequested,
                wDebitAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount,
                wApprovalAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerCode,
                wReqCustomerRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested.TryParse<long>(0),
                wDebitCustomerRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>(0),
                wReqDepartment = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested,
                wReqUserRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(0),
                wAsstBooker = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText ?? string.Empty,
                wAssBookerTel = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn ?? string.Empty,
                wDepositAmt = new[] { "C", "CL", "UQ", "RF" }.Contains(pBookingStatus) ? 0 : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositAmt,
                wDepositDebitDt = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today,
                wDebitDt = UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate.GetValueOrDefault(),
                wExpDt = UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime.GetValueOrDefault(),
                wGiftReasonCd = UcAdditionalExpensesDtlVM.SelectedGiftReasonCd,
                wUseTravelPkg = UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                wTravePkgRid = !UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage ? 0 : UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid.TryParse<long>(0),
                wEventCodeRid = UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid,
                wDeptFollwedCd = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                wStaffTelephone = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                wStaffFollwedRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid <= 0 ? -1 : UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid,
                wAsstBookerEmail = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                wOwnerAuthTelephone = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                wCancelReasonCd = string.Empty,
                wOtherReason = string.Empty,
                wCancelBy = BookingResult.wCancelBy,
                wCancelDebitDt = BookingResult.wCancelDebitDt,
                wCancelDt = BookingResult.wCancelDt,
                wBookingStatus = pBookingStatus,
                wCrtBy = BookingResult.RowID > 0 ? BookingResult.wCrtBy : pUpdBy,
                wCrtDt = BookingResult.RowID > 0 ? BookingResult.wCrtDt : RollsMary.Share.Utils.Now,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now,
                wCoordinator = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wCoordinator,
                wIsUser = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                wUser = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wUser,
                wProgramCentreRid = UcAdditionalExpensesDtlVM.ProgramRid
            };

            if (new[] { "RF", "CL" }.Contains(pBookingStatus)) {
                _bookingResult.wCancelDt = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate;
                _bookingResult.wCancelBy = pUpdBy;
                _bookingResult.wCancelReasonCd = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason;
                _bookingResult.wOtherReason = UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason ?? string.Empty;
                if (pBookingStatus == "RF")
                    _bookingResult.wCancelDebitDt = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate;
            }

            return _bookingResult;
        }

        private GetAdditionalExpenseResult SetAdditionalExpenseResult(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus?.ToUpper() ?? "P";

            GetAdditionalExpenseResult _addExpResult = null;
            if (UcAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails != null) {
                _addExpResult = new GetAdditionalExpenseResult {
                    RowID = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID,
                    wBookingRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId,
                    wRoomBookingRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid > 0 ? UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid : -1,
                    wBookingRefRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid,
                    wUnqualifiedRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid,
                    wStatus = new[] { 'A', 'T' }.Contains(UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus) ? UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus : 'A',
                    wCost = UcAdditionalExpensesDtlVM.Cost,
                    wCurrcode = UcAdditionalExpensesDtlVM.Currency.IsNull("HKD"),
                    wExpAmt = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt,
                    wExpenseSubtype = UcAdditionalExpensesDtlVM.ExpenseSubTypeId <= 0 ? 0 : UcAdditionalExpensesDtlVM.ExpenseSubTypeId,
                    wExpenseType = UcAdditionalExpensesDtlVM.ExpenseTypeId,
                    wIsUseBlackCard = UcAdditionalExpensesDtlVM.IsUseBlackCard == 'Y' ? 'Y' : 'N',
                    wOrderNo = UcAdditionalExpensesDtlVM.OrderNo ?? string.Empty,
                    wPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod,
                    wSpaRid = UcAdditionalExpensesDtlVM.IsShowExpenseTypeSetting && !UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? UcAdditionalExpensesDtlVM.ExpenseTypeSettingId : -1,
                    wRestaurantRid = UcAdditionalExpensesDtlVM.IsShowExpenseTypeSetting && UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? UcAdditionalExpensesDtlVM.ExpenseTypeSettingId : -1,
                    wTravelAgencyRid = UcAdditionalExpensesDtlVM.TravelAgencyRid,
                    wRemark = UcAdditionalExpensesDtlVM.Remarks ?? string.Empty,
                    wReceiptNo = UcAdditionalExpensesDtlVM.ReceiptNo ?? string.Empty,
                    wSeqNo = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo,
                    wTotalAmt = UcAdditionalExpensesDtlVM.TotalAmoumt,
                    wCrtBy = AdditionalExpenseResult.RowID > 0 ? AdditionalExpenseResult.wCrtBy : pUpdBy,
                    wCrtDt = AdditionalExpenseResult.RowID > 0 ? AdditionalExpenseResult.wCrtDt : RollsMary.Share.Utils.Now,
                    wUpdBy = pUpdBy,
                    wUpdDt = RollsMary.Share.Utils.Now,
                    wPersonRid = AdditionalExpenseResult.wPersonRid,
                    wBookingStatus = pBookingStatus,
                    wOldBookingStatus = this.__oldBookingStatus // 返回此值用来判断订单是否被其他用户做了状态转换操作（确认消费等）
                };
            }

            return _addExpResult;
        }

        private SeteVoucherResult[] SetVoucherLst(string pBookingStatus, long pUpdBy) {
            pBookingStatus = pBookingStatus?.ToUpper() ?? "P";

            return UcAdditionalExpensesDtlVM?.VoucherLst?.Select(item => new SeteVoucherResult {
                RowID = item.RowID,
                wVoucherRid = item.wVoucherRid,
                wBookingRid = item.wBookingRid,
                wVoucherNo = item.wVoucherNo,
                wVoucherType = item.wVoucherType,
                wAmount = item.wAmount,
                wServiceCounterName = item.wServiceCounterName,
                wServiceCounterRid = item.wServiceCounterRid,
                wLineGrp = item.wLineGrp,
                wCurrCode = item.wCurrCode,
                wRemark = item.wRemark,
                wTicketType = item.wTicketType,
                wSeqNo = item.wSeqNo,
                wStatus = new[] { "CL", "UQ", "RF" }.Contains(pBookingStatus) ? "T" : item.wStatus,
                wCrtDt = item.RowID > 0 ? item.wCrtDt : RollsMary.Share.Utils.Now,
                wCrtBy = item.wCrtBy > 0 ? item.wCrtBy : pUpdBy,
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            }).ToArray();
        }

        private void SetDefualtValue(ActionBookingAdditionalExpensesRt rt, string pBookingStatus) {
            if (new[] { "P", "CL", "RF", "UQ" }.Contains(pBookingStatus?.ToUpper() ?? "P")) {
                rt.pBookingResult.wReqDepartment = string.IsNullOrWhiteSpace(rt.pBookingResult.wReqDepartment) ? "0" : rt.pBookingResult.wReqDepartment;
                rt.pAdditionalExpenseResult.wPaymentMethod = rt.pAdditionalExpenseResult.wPaymentMethod ?? "DA";
            }
        }
        #endregion

        #region Delete Booking
        private async Task<bool> DeleteBookingResult() {
            var hasError = true;

            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var result = this.AdditionalExpenseResult;

                var _rt = new ActionBookingAdditionalExpensesRt() {
                    bActionType = 'D',
                    bNonceToken = __nonceGuid,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pBookingResult = SetBookingResult(result, _wUpdBy);
                _rt.pAdditionalExpenseResult = SetAdditionalExpenseResult(result, _wUpdBy);
                _rt.pVoucherLst = null;

                var _rp = await Task.Factory.StartNew(() => __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    hasError = false;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Additional Expenses Booking", e.Message));
            } finally {
                this.IsBusy = false;
            }

            return hasError;
        }

        private SetBookingResult SetBookingResult(GetAdditionalExpenseByBookingRefRidResult result, long pUpdBy) {
            return result == null ? null : new SetBookingResult {
                RowID = result.wBookingRefRid,
                wCancelBy = pUpdBy,
                wUpdBy = pUpdBy,
                wBookingStatus = "DL"
            };
        }

        private GetAdditionalExpenseResult SetAdditionalExpenseResult(GetAdditionalExpenseByBookingRefRidResult result, long pUpdBy) {
            return result == null ? null : new GetAdditionalExpenseResult {
                RowID = result.RowID,
                wBookingRefRid = result.wBookingRefRid,
                wBookingStatus = string.Compare(result.wBookingStatus, "C", true) == 0 ? "RF" : "CL",
                wOldBookingStatus = result.wBookingStatus,
                wStatus = 'T',
                wUpdBy = pUpdBy,
                wUpdDt = RollsMary.Share.Utils.Now
            };
        }
        #endregion

        #region PopUp Booking

        private async void OpenBooking() {
            try {
                // 相關訂務 pBookingRefRid = eBooking.RowID
                long pBookingRefRid = AdditionalExpenseResult.wBookingRid;
                // 房間訂務需要傳eBookingRoom.RowID
                long pRoomBookingRid = AdditionalExpenseResult.wRoomBookingRid;
                string pParentBookingType = AdditionalExpenseResult.wParentBookingType?.ToUpper();

                // 相關預訂跳轉需要的參數
                long pRelatedBookingRid = -1; //pBookingRefRid、pRoomBookingRid
                Type pRelatedBookingView = null;
                string pRelatedBookingFunctionCd = string.Empty;


                switch (pParentBookingType) {
                    case "HELI":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingHeliDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGDTL;
                        break;
                    case "AIRTICKET":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingAirTicketDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.BOOKINGAIRTICKETDTL;
                        break;
                    case "FERRY":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingFerryDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.BOOKINGFERRYDTL;
                        break;
                    case "SHOWTICKET":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingShowTicketDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.BOOKINGSHOWTICKETDTL;
                        break;
                    case "LEADING_SERVICE":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(LeadingServiceDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.LEADINGSERVICEDTL;
                        break;
                    case "TOUR":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(TourGuideDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.TOURGUIDEDTL;
                        break;
                    case "PICKUP_SERVICE":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(PickupServiceDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.PICKUPSERVICEDTL;
                        break;
                    case "PP":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingPrivatePlaneDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGDTL;
                        break;
                    case "CHK_IN_SVC":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingCheckInDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.BOOKINGCHECKINDTL;
                        break;
                    case "VISA":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingVisaApplicationDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGDTL;
                        break;
                    case "RESTAURANT":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingRestaurantDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.BOOKINGRESTAURANTDETAIL;
                        break;
                    case "TRAVEL_PACKAGE":
                        pRelatedBookingRid = pBookingRefRid;
                        pRelatedBookingView = typeof(BookingTravelPackageDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.BOOKINGTRAVELPACKAGEDTL;
                        break;
                    case "ROOM":
                        pRelatedBookingRid = pRoomBookingRid;
                        pRelatedBookingView = typeof(RoomBookingDtlView);
                        pRelatedBookingFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS;
                        break;
                    default:
                        break;
                }

                if (pRelatedBookingRid > 0 && pRelatedBookingView != null && !string.IsNullOrWhiteSpace(pRelatedBookingFunctionCd)) {
                    ModelBase _param = new ModelBase() { bRowID = pRelatedBookingRid, bActionType = ActionType.UPDATE, bFunctionCd = pRelatedBookingFunctionCd };
                    CreatePopup(pRelatedBookingView, "", _param, true, ActionType.UPDATE);

                    // 房間Open可能修改了房間資料，此處需要更新一次（例如：入住日期、退房日期）
                    if (pParentBookingType == "ROOM") {
                        var _rp = await Task.Run(() => this.LoadRoomBookingData(pRelatedBookingRid));
                        this.LoadRoomBookingDataCallback(_rp);
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Related Booking", ParamIn.bActionType.ToString(), e.Message));
            }
        }

        private async void OpenRelatedCashTransfer() {
            if (UcAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails?.wBookingRefRid > 0 &&
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM != null &&
                UcAdditionalExpensesDtlVM.UcDebitDateVM != null) {
                GetCashTransferByBookingResult _item = new GetCashTransferByBookingResult() { wOutAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount, wCrtDt = (DateTime)UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate };
                ModelBase _param = new ModelBase() { bData = _item, bFunctionCd = FunctionCd, bRowID = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid, bRefNo = "" };
                CreatePopup(typeof(UcRelatedCashTransferView), "", _param, true);

                if (UcAdditionalExpensesDtlVM != null && !string.IsNullOrEmpty(_param.bRefNo) && UcAdditionalExpensesDtlVM.ReceiptNo != _param.bRefNo)
                    UcAdditionalExpensesDtlVM.ReceiptNo = _param.bRefNo;

                UcAdditionalExpensesDtlVM.UcCashTransferVM.BookingRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid;
                await UcAdditionalExpensesDtlVM.UcCashTransferVM.LoadData();

                if (UcAdditionalExpensesDtlVM?.UcCashTransferVM?.CashTransferLst_UserControlData?.Count > 0)
                    UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = false;
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveHeliBookingFirst);
            }
        }

        private async void OpenPassenger(object pRecord) {
            var _result = Utils.CopyTo<object, GetPassengerByBookingRidResult>(pRecord);
            var _passenger = SetPassengerInfoDetails(_result);

            this.IsBusy = true;
            // 獲取機票、直升機航線等信息
            switch (_passenger.BookingType) {
                case BookingType.AIRTICKET:
                    var airTicket = await Task.Factory.StartNew(() => this.LoadAirTicket(AdditionalExpenseResult.wBookingRid));
                    if (airTicket != null) {
                        _passenger.BookingFlightTypeName = Utils.GetLookupList("AIR_TICKET_TYPE").FirstOrDefault(x => x.Key == airTicket.wFlightType)?.Title;
                        _passenger.Currency = Utils.GetLookupList("CURRENCY", false).FirstOrDefault(x => x.Key == airTicket.wCurrCode)?.Title;
                    }

                    break;
                case BookingType.HELI:
                    var heliTicket = await Task.Factory.StartNew(() => this.LoadHeliTicket(AdditionalExpenseResult.wBookingRid));
                    if (heliTicket != null) {
                        _passenger.wRouteRid = heliTicket.wRouteRid;
                        _passenger.wTicketPrice = heliTicket.wUnitAmt;
                        _passenger.wDepartDt = heliTicket.wDepartDt;
                    }

                    break;
                default:
                    break;
            }

            this.IsBusy = false;

            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = _result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = _passenger;
            _param.bMsg = BookingType.AIRTICKET.ToString();
            _param.bPageActionType = ViewModelCode.UCPASSENGERINFO;
            CreatePopup(typeof(UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
        }

        private GetBookingAirTicketByBookingRidResult LoadAirTicket(long pBookingRid) {
            var _rt = new GetBookingAirTicketByBookingRidRt() {
                pBookingRid = pBookingRid,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = pBookingRid <= 0 ? null : __repository.GetBookingAirTicketByBookingRid(_rt);

            return _rp?.wLst?.FirstOrDefault();
        }

        private GetBookingHeliByBookingRidResult LoadHeliTicket(long pBookingRid) {
            var _rt = new GetBookingHeliByBookingRidRt() {
                pBookingRid = pBookingRid,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = pBookingRid <= 0 ? null : __repository.GetBookingHeliByBookingRid(_rt);

            return _rp?.wLst?.FirstOrDefault();
        }

        private UcPassengerInfoModel SetPassengerInfoDetails(GetPassengerByBookingRidResult result) {
            var _passenger = new UcPassengerInfoModel();
            if (result != null) {
                _passenger.GetPassengerDetailsResult = result;
                _passenger.BookingStatus = this.BookingStatus;
                _passenger.PassengerBookingStatus = result.wPassengerBookingStatus;
                _passenger.ReqAgentCodeIn = result.wRequesterAcc;
                _passenger.ReqAgentCode = result.wRequesterAcc.ToString();
                _passenger.IsPassengerType = true;
                _passenger.BookingRid = result.wBookingRid;
                _passenger.BookingType = GetParentBookingType(result.wType);
                if (!string.IsNullOrEmpty(BookingResult?.wRefNo)) {
                    _passenger.BookingRefNo = result.wRefNo;
                }

                _passenger.wDebitDt = this.UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate;
                _passenger.wExpDt = this.UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime;
            }

            return _passenger;
        }

        private BookingType GetParentBookingType(string type) {
            switch (type?.ToUpper()) {
                case "PP":
                    return BookingType.PRIVATEPLANE;
                case "FERRY":
                    return BookingType.FERRY;
                case "HELI":
                    return BookingType.HELI;
                case "AIRTICKET":
                    return BookingType.AIRTICKET;
                case "HOTEL":
                    return BookingType.HOTEL;
                case "RESTAURANT":
                    return BookingType.RESTAURANT;
                case "SHOWTICKET":
                    return BookingType.SHOWTICKET;
                case "PICKUP_SERVICE":
                    return BookingType.PICKUPSERVICE;
                case "TOUR":
                    return BookingType.TOURGUIDE;
                case "CS":
                    return BookingType.CHECKINSERVICE;
                case "LEADING_SERVICE":
                    return BookingType.LEADINGSERVICE;
                case "VISA":
                    return BookingType.VISA;
                default:
                    return BookingType.PRIVATEPLANE;
            }
        }
        #endregion

        #region Private Functions.
        private async Task SetServiceCounterAndAccount(AdditionalExpenseServiceCounter pSeviceCounter) {
            if (pSeviceCounter != null) {
                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                await UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    pSeviceCounter.wDebitStrCounter.TryParse<long>(),
                    pSeviceCounter.wReqStrCounter.TryParse<long>(),
                    pSeviceCounter.wAccountRequested,
                    pSeviceCounter.wDebitAccount, pSeviceCounter.wAssistantBooker,
                    pSeviceCounter.wAssistantBookerPhn,
                    pSeviceCounter.wDebitAccount.TryParse<long>(),
                    "ROOM", // pSeviceCounter.wDepartmentRequested,
                    0, //pSeviceCounter.wStaffRequested.TryParse<long>(),
                    pSeviceCounter.wDebitAccount.TryParse<long>(),
                    pSeviceCounter.wDebitAccount,
                    pSeviceCounter.wCoordinator,
                    pSeviceCounter.wIsUser,
                    pSeviceCounter.wUser,
                    pSeviceCounter.wAsstBookerEmail,
                    pSeviceCounter.wDeptFollwedCd,
                    pSeviceCounter.wStaffFollwedRid,
                    pSeviceCounter.wStaffTelephone,
                    pSeviceCounter.wOwnerAuthTelephone);
            }
        }

        private async Task SetServiceCounterAndAccountForRelatedBooking(AdditionalExpenseServiceCounter pServiceCounter) {
            if (pServiceCounter != null) {
                await UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    pServiceCounter.wDebitStrCounter.TryParse<long>(),
                    pServiceCounter.wReqStrCounter.TryParse<long>(),
                    pServiceCounter.wAccountRequested,
                    pServiceCounter.wDebitAccount,
                    pServiceCounter.wAssistantBooker,
                    pServiceCounter.wAssistantBookerPhn,
                    pServiceCounter.wClientRequested.TryParse<long>(),
                    "ROOM", //pServiceCounter.wDepartmentRequested,
                    0, // pServiceCounter.wStaffRequested.TryParse<long>(),
                    pServiceCounter.wDebitClientAccount.TryParse<long>(),
                    pServiceCounter.wOwnerCode,
                    pServiceCounter.wCoordinator,
                    pServiceCounter.wIsUser,
                    pServiceCounter.wUser,
                    pServiceCounter.wAsstBookerEmail,
                    pServiceCounter.wDeptFollwedCd,
                    pServiceCounter.wStaffFollwedRid,
                    pServiceCounter.wStaffTelephone,
                    pServiceCounter.wOwnerAuthTelephone,
                    0);
            }
        }

        private async Task UpdateBookingData() {
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;

            UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitAccount = BookingResult.wDebitAgentCodeIn;
            UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesServiceCounter.wDebitStrCounter = BookingResult.wDebitCounterRid.ToString();

            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = "Y";
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = "Y";
            await UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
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
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.IncludeTerminate = string.Empty;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.IncludeTerminate = string.Empty;

            UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = BookingResult.wDebitDt;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = BookingResult.wExpDateTime.TryParse<DateTime>(BookingResult.wExpDt);
            UcAdditionalExpensesDtlVM.UcDebitDateVM.Status = UcAdditionalExpensesDtlVM.BookingStatus;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = BookingResult.wCancelDt;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = BookingResult.wCancelDebitDt;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = BookingResult.wCancelReasonCd;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = BookingResult.wOtherReason;
            UcAdditionalExpensesDtlVM.SelectedGiftReasonCd = BookingResult.wGiftReasonCd;

            //Assign Travel Package Id
            UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage = BookingResult.wUseTravelPkg == 'Y' ? true : false;
            UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid = BookingResult.wTravePkgRid.ToString();
            UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid = BookingResult.wEventCodeRid;
            if (UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst?.Count > 0 && UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid > 0) {
                UcAdditionalExpensesDtlVM.UcTravelPackageVM.SelectedEventCode = UcAdditionalExpensesDtlVM.UcTravelPackageVM.EventCodeLst.FirstOrDefault(item => item.Key == UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid.ToString());
            }
        }

        private void UpdateAdditionalExpenseData() {
            if (UcAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails != null) {
                if (ParamIn.bActionType != ActionType.COPY) {
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.RowID = AdditionalExpenseResult.RowID;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo = AdditionalExpenseResult.wSeqNo;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingStatus = AdditionalExpenseResult.wBookingStatus;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatusName = AdditionalExpenseResult.wBookingStatus;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wStatus = AdditionalExpenseResult.wStatus;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdBy = AdditionalExpenseResult.wUpdBy;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUpdDt = AdditionalExpenseResult.wUpdDt;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtDt = AdditionalExpenseResult.wCrtDt;
                    UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCrtBy = AdditionalExpenseResult.wCrtBy;
                }

                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.PaymentMethodName = AdditionalExpenseResult.wPaymentMethod;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingId = AdditionalExpenseResult.wBookingRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRoomBookingRid = AdditionalExpenseResult.wRoomBookingRid <= 0 ? -1 : AdditionalExpenseResult.wRoomBookingRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wBookingRefRid = AdditionalExpenseResult.wBookingRefRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCost = AdditionalExpenseResult.wCost;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wCurrcode = AdditionalExpenseResult.wCurrcode;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitAccount = AdditionalExpenseResult.wAgentCode_Display;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitClient = AdditionalExpenseResult.wDebitClientName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wDebitServiceCounter = AdditionalExpenseResult.wDebitServiceCounter;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt = AdditionalExpenseResult.wExpAmt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtype = AdditionalExpenseResult.wExpenseSubtype;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseSubtypeName = AdditionalExpenseResult.wExpenseSubtypeName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseType = AdditionalExpenseResult.wExpenseType;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpenseTypeName = AdditionalExpenseResult.wExpenseTypeName;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wIsUseBlackCard = AdditionalExpenseResult.wIsUseBlackCard;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wOrderNo = AdditionalExpenseResult.wOrderNo;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wPaymentMethod = AdditionalExpenseResult.wPaymentMethod;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wReceiptNo = AdditionalExpenseResult.wReceiptNo;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRemarks = AdditionalExpenseResult.wRemark;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTotalAmt = AdditionalExpenseResult.wTotalAmt;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid = AdditionalExpenseResult.wSpaRid <= 0 ? -1 : AdditionalExpenseResult.wSpaRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid = AdditionalExpenseResult.wRestaurantRid <= 0 ? -1 : AdditionalExpenseResult.wRestaurantRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid = AdditionalExpenseResult.wTravelAgencyRid;
                UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wUnqualifiedRid = AdditionalExpenseResult.wUnqualifiedRid;

                UcAdditionalExpensesDtlVM.BookingStatus = AdditionalExpenseResult.wBookingStatus;

                UcAdditionalExpensesDtlVM.OldPaymentMethod = AdditionalExpenseResult.wPaymentMethod;
                UcAdditionalExpensesDtlVM.PaymentMethod = AdditionalExpenseResult.wPaymentMethod;
                UcAdditionalExpensesDtlVM.PaymentMethodName = AdditionalExpenseResult.wPaymentMethod;

                UcAdditionalExpensesDtlVM.ExpenseTypeId = AdditionalExpenseResult.wExpenseType;
                UcAdditionalExpensesDtlVM.ExpenseTypeName = AdditionalExpenseResult.wExpenseTypeName;
                if (UcAdditionalExpensesDtlVM.ExpenseTypeAllLst?.Count > 0 && UcAdditionalExpensesDtlVM.ExpenseTypeId > 0) {
                    UcAdditionalExpensesDtlVM.ExpenseTypeOption = UcAdditionalExpensesDtlVM.ExpenseTypeAllLst.FirstOrDefault(x => x.Key == UcAdditionalExpensesDtlVM.ExpenseTypeId.ToString());
                }

                UcAdditionalExpensesDtlVM.ExpenseSubTypeId = AdditionalExpenseResult.wExpenseSubtype;
                UcAdditionalExpensesDtlVM.ExpenseSubTypeName = AdditionalExpenseResult.wExpenseSubtypeName;
                if (UcAdditionalExpensesDtlVM.IsShowExpenseTypeSetting)
                    UcAdditionalExpensesDtlVM.ExpenseTypeSettingId = UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? AdditionalExpenseResult.wRestaurantRid : AdditionalExpenseResult.wSpaRid;

                UcAdditionalExpensesDtlVM.Currency = AdditionalExpenseResult.wCurrcode;

                UcAdditionalExpensesDtlVM.TotalAmoumt = AdditionalExpenseResult.wTotalAmt;
                UcAdditionalExpensesDtlVM.ExpAmount = AdditionalExpenseResult.wExpAmt;

                UcAdditionalExpensesDtlVM.RefreshAdditionalExpensesDtlModel(UcAdditionalExpensesDtlVM.AdditionalExpensesModel);

                UcAdditionalExpensesDtlVM.OrderNo = AdditionalExpenseResult.wOrderNo;
                UcAdditionalExpensesDtlVM.TravelAgencyRid = AdditionalExpenseResult.wTravelAgencyRid;
                if (UcAdditionalExpensesDtlVM.SupplierLst?.Count > 0 && UcAdditionalExpensesDtlVM.TravelAgencyRid > 0) {
                    UcAdditionalExpensesDtlVM.SelectedSupplier = UcAdditionalExpensesDtlVM.SupplierLst.FirstOrDefault(x => x.Key == UcAdditionalExpensesDtlVM.TravelAgencyRid.ToString());
                }

                UcAdditionalExpensesDtlVM.Remarks = AdditionalExpenseResult.wRemark;
                UcAdditionalExpensesDtlVM.IsUseBlackCard = AdditionalExpenseResult.wIsUseBlackCard;
                UcAdditionalExpensesDtlVM.Cost = AdditionalExpenseResult.wCost;
            }
        }

        private async Task SetBookingDetailByTravelPkg(ActionBookingTravelPkgRt pTravelPkg) {
            if (pTravelPkg?.pBookingResult != null) {
                var pBookingResult = pTravelPkg.pBookingResult;

                UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEditMode = true;
                await UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SetServiceCounterAndAccount(
                    pBookingResult.wDebitCounterRid,
                    pBookingResult.wReqCounterRid,
                    pBookingResult.wReqAgentCodeIn,
                    pBookingResult.wDebitAgentCodeIn,
                    pBookingResult.wAsstBooker,
                    pBookingResult.wAssBookerTel,
                    pBookingResult.wReqCustomerRid,
                    "ROOM", // pBookingResult.wReqDepartment,
                    0, //pBookingResult.wReqUserRid,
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

                UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = pBookingResult.wDebitDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = pBookingResult.wExpDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate = pBookingResult.wCancelDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate = pBookingResult.wCancelDebitDt;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason = pBookingResult.wCancelReasonCd;
                UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason = pBookingResult.wOtherReason ?? string.Empty;
            }
        }

        private void SetAdditionalExpensesDefaultValue() {
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wDebitDate = DateTime.Now.Date;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = DateTime.Now;
            UcAdditionalExpensesDtlVM.BookingStatus = "P";
            UcAdditionalExpensesDtlVM.Currency = "HKD";
            if (string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.PaymentMethod)) {
                UcAdditionalExpensesDtlVM.OldPaymentMethod = "DA";
                UcAdditionalExpensesDtlVM.PaymentMethod = "DA";
            }
        }

        private void SetDefaultValueForTravelPkg() {
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsUpdate = false;

            UcAdditionalExpensesDtlVM.IsDebitDateViewEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnable = true;
            UcAdditionalExpensesDtlVM.UcDebitDateVM.IsEnable = true;

            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = true;
            UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = true;

            AdditionalExpenseResult.wCurrcode = "HKD";
            UcAdditionalExpensesDtlVM.OldPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod = "DA";
            UcAdditionalExpensesDtlVM.UcDebitDateVM.wExpenseDateTime = DateTime.Now;
        }

        private void LockUnLockFields(string pBookingStatus) {
            /* ----- Grid Visibility Common Code Started ----- */
            UpdateGridVisibilityHandler(pBookingStatus);
            /* ----- Grid Visibility Common Code Ended ----- */
            UcAdditionalExpensesDtlVM.IsNotCancelled = false;

            switch (pBookingStatus?.ToUpper()) {
                case null:
                    UcAdditionalExpensesDtlVM.IsVoucherEnable = true;
                    UcAdditionalExpensesDtlVM.IsNotCancelled = true;
                    UcAdditionalExpensesDtlVM.BookingStatus = "P";
                    UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                    UcAdditionalExpensesDtlVM.IsPaymentInProgress = true;
                    break;

                case "P":
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitServiceCounterEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsReqServiceCounterEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM1.wIsEnabled = UcAdditionalExpensesDtlVM.PaymentMethod != "PR";
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAccReqEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsAsstBookerPhoneEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsClientReqEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDebitClientEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsDeptReqEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsStaffReqEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsOwnerEnable = true;
                    UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsEnableDepositAmt = true;
                    UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsEnable = true;
                    UcAdditionalExpensesDtlVM.IsPaymentInProgress = true;

                    // Booking Date fields
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsExpenseDateEnable = true;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsDebitDateEnable = true;

                    //Voucher grid
                    UcAdditionalExpensesDtlVM.IsVoucherEnable = true;

                    //Booking details...
                    UcAdditionalExpensesDtlVM.IsBookingDetailsEnable = true;

                    //Debit Date Control
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;
                    UcAdditionalExpensesDtlVM.IsNotCancelled = true;

                    UcAdditionalExpensesDtlVM.IsPaymentMethod_DC = UcAdditionalExpensesDtlVM.PaymentMethod != "PR";
                    UcAdditionalExpensesDtlVM.IsProgramIDEnabled = true;
                    break;

                case "C":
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

                    //Booking details...
                    UcAdditionalExpensesDtlVM.IsBookingDetailsEnable = false;
                    UcAdditionalExpensesDtlVM.IsNotCancelled = true;
                    //Debit Date Control
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = false;

                    UcAdditionalExpensesDtlVM.IsProgramIDEnabled = false;
                    break;

                case "CL":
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
                    UcAdditionalExpensesDtlVM.IsDebitDateViewEnable = true;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelVisible = true;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelReasonEnable = true;
                    UcAdditionalExpensesDtlVM.UcDebitDateVM.IsCancelDebitVisible = false;

                    UcAdditionalExpensesDtlVM.IsProgramIDEnabled = false;
                    break;

                case "RF":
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

                    UcAdditionalExpensesDtlVM.IsProgramIDEnabled = false;
                    break;

                case "DL":
                    UcAdditionalExpensesDtlVM.IsCounterViewEnable = false;
                    UcAdditionalExpensesDtlVM.IsBookingEnable = false;
                    UcAdditionalExpensesDtlVM.IsRelatedBookingEnable = false;
                    UcAdditionalExpensesDtlVM.IsRelatedDocumentEnable = false;
                    UcAdditionalExpensesDtlVM.IsBookingRelatedExpTranEnable = false;
                    UcAdditionalExpensesDtlVM.IsCashTransferEnable = false;

                    //Voucher grid
                    UcAdditionalExpensesDtlVM.IsVoucherEnable = false;

                    UcAdditionalExpensesDtlVM.IsProgramIDEnabled = false;
                    break;

                default:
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

                    UcAdditionalExpensesDtlVM.IsProgramIDEnabled = false;
                    break;
            }
        }

        private void KeepOldBookingResult() {
            if (__oldAdditionalExpenseResult == null)
                __oldAdditionalExpenseResult = (GetAdditionalExpenseByBookingRefRidResult)RollsMary.Share.Utils.CloneObject(AdditionalExpenseResult);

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
            __oldAdditionalExpenseResult.wBookingStatus = UcAdditionalExpensesDtlVM.BookingStatus;
            __oldAdditionalExpenseResult.wTotalAmt = UcAdditionalExpensesDtlVM.TotalAmoumt;
            __oldAdditionalExpenseResult.wSpaRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSpaRid;
            __oldAdditionalExpenseResult.wRestaurantRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wRestaurantRid;
            __oldAdditionalExpenseResult.wTravelAgencyRid = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wTravelAgencyRid;

            __oldVoucherLst = UcAdditionalExpensesDtlVM.VoucherLst;
        }
        #endregion

        #region Copy Booking
        private void CopyBooking() {
            if ((UcAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails?.RowID ?? 0) <= 0) {
                ShowMessage(DialogType.Information, Lang.msg_saveAdditionalExpensesBookingFirst);
            } else {
                var actionBooking = new ActionBookingAdditionalExpensesRt();
                actionBooking.pBookingResult = new SetBookingResult {
                    wRefNo = "",
                    wBookingType = BookingType.ADDITIONALEXPENSES.ToString(),
                    wDebitCounterRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitStrCounter.TryParse<long>(),
                    wReqCounterRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wReqStrCounter.TryParse<long>(),
                    wAgentCode = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.wAgentCode,
                    wReqAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAccountRequested,
                    wDebitAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitAccount,
                    wApprovalAgentCodeIn = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerCode,
                    wReqCustomerRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wClientRequested.TryParse<long>(),
                    wDebitCustomerRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDebitClientAccount.TryParse<long>(),
                    wReqDepartment = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDepartmentRequested,
                    wReqUserRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffRequested.TryParse<long>(),
                    wAsstBooker = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.ComboText ?? string.Empty,
                    wAssBookerTel = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAssistantBookerPhn ?? string.Empty,
                    wDepositAmt = 0,
                    wDepositDebitDt = DateTime.Today,
                    wUseTravelPkg = UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage ? 'Y' : 'N',
                    wTravePkgRid = UcAdditionalExpensesDtlVM.UcTravelPackageVM.IsUseTravelPackage ? UcAdditionalExpensesDtlVM.UcTravelPackageVM.wTravePkgRid.TryParse<long>() : 0,
                    wEventCodeRid = UcAdditionalExpensesDtlVM.UcTravelPackageVM.wEventCodeRid,
                    wDeptFollwedCd = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wDeptFollwedCd.IsNull(string.Empty),
                    wStaffTelephone = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffTelephone.IsNull(string.Empty),
                    wStaffFollwedRid = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid > 0 ? UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wStaffFollwedRid : -1,
                    wAsstBookerEmail = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wAsstBookerEmail.IsNull(string.Empty),
                    wOwnerAuthTelephone = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wOwnerAuthTelephone.IsNull(string.Empty),
                    wGiftReasonCd = UcAdditionalExpensesDtlVM.SelectedGiftReasonCd.IsNull(string.Empty),
                    wCoordinator = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wCoordinator,
                    wIsUser = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.IsUser ? 'Y' : 'N',
                    wUser = UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wUser,
                    wProgramCentreRid = UcAdditionalExpensesDtlVM.ProgramRid
                };
                actionBooking.pAdditionalExpenseResult = new GetAdditionalExpenseResult {
                    RowID = -1,
                    wStatus = 'A',
                    wCost = UcAdditionalExpensesDtlVM.Cost,
                    wCurrcode = UcAdditionalExpensesDtlVM.Currency,
                    wExpAmt = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wExpAmt,
                    wExpenseSubtype = UcAdditionalExpensesDtlVM.ExpenseSubTypeId,
                    wExpenseType = UcAdditionalExpensesDtlVM.ExpenseTypeId,
                    wIsUseBlackCard = UcAdditionalExpensesDtlVM.IsUseBlackCard == 'Y' ? 'Y' : 'N',
                    wOrderNo = UcAdditionalExpensesDtlVM.OrderNo,
                    wPaymentMethod = UcAdditionalExpensesDtlVM.PaymentMethod,
                    wTravelAgencyRid = UcAdditionalExpensesDtlVM.TravelAgencyRid,
                    wRemark = UcAdditionalExpensesDtlVM.Remarks.IsNull(string.Empty),
                    wReceiptNo = UcAdditionalExpensesDtlVM.ReceiptNo.IsNull(string.Empty),
                    wSeqNo = UcAdditionalExpensesDtlVM.AdditionalExpensesModel.pAdditionalExpensesDetails.wSeqNo,
                    wTotalAmt = UcAdditionalExpensesDtlVM.TotalAmoumt,
                    wSpaRid = UcAdditionalExpensesDtlVM.IsShowExpenseTypeSetting && !UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? UcAdditionalExpensesDtlVM.ExpenseTypeSettingId : -1,
                    wRestaurantRid = UcAdditionalExpensesDtlVM.IsShowExpenseTypeSetting && UcAdditionalExpensesDtlVM.IsExpenseTypeRestaurant ? UcAdditionalExpensesDtlVM.ExpenseTypeSettingId : -1,
                    wBookingStatus = "P"
                };

                Before_CloseCommand();
                base.Run_CloseCommand();

                ModelBase _param = new ModelBase() { bData = actionBooking, bActionType = ActionType.COPY, bFunctionCd = ViewModelCode.ADDITIONALEXPENESINFODTL, bPageActionType = "ActionAdditionalExpenses" };
                CreatePopup(typeof(AdditionalExpensesInfoDtlView), string.Empty, _param, true, _param.bActionType);
            }
        }



        #endregion

        #region Validate Or Compare
        private bool ValidateBooking() {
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

            string tempStatus = UcAdditionalExpensesDtlVM.BookingStatus;
            if (tempStatus != "P" && tempStatus != "CL" && tempStatus != "UQ" && tempStatus != "RF") {
                //确认消费时要check確認戶主/授權人 
                if (UcAdditionalExpensesDtlVM.BookingStatus == "C" && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.UcAgentVM.AgentData.wType == "AGENT" && string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.cmbOwnerText)) {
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
                if ((string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wCoordinator))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wCoordinator)));
                    return false;
                } else if ((string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.wUser))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wUser)));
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
                var _restauranOptionLst = UcAdditionalExpensesDtlVM.RestaurantSettingsLst;
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.RestaurantName) && _restauranOptionLst != null) {
                    if (!_restauranOptionLst.Where(w => w.Title == UcAdditionalExpensesDtlVM.RestaurantName).Any()) {
                        UcAdditionalExpensesDtlVM.RestaurantName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.RestaurantOption = _restauranOptionLst.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.RestaurantName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.RestaurantName) && (_restauranOptionLst == null)) {
                    UcAdditionalExpensesDtlVM.RestaurantName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRestaurantNameError);
                    return false;
                }
            }
            //spa
            if (UcAdditionalExpensesDtlVM.SpaOption == null) {
                var _spaTypeList = UcAdditionalExpensesDtlVM.SpaLst;
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.SpaName) && _spaTypeList != null) {
                    if (!_spaTypeList.Where(w => w.Title == UcAdditionalExpensesDtlVM.SpaName).Any()) {
                        UcAdditionalExpensesDtlVM.SpaName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgSpaError);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.SpaOption = _spaTypeList.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.SpaName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.SpaName) && (_spaTypeList == null)) {
                    UcAdditionalExpensesDtlVM.SpaName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgSpaError);
                    return false;
                }
            }
            //program id
            if (UcAdditionalExpensesDtlVM.SelectedProgram == null) {
                var _programLst = UcAdditionalExpensesDtlVM.ProgramLst;
                if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.ProgramName) && _programLst != null) {
                    if (!_programLst.Where(w => w.Title == UcAdditionalExpensesDtlVM.ProgramName).Any()) {
                        UcAdditionalExpensesDtlVM.ProgramName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgProgramIDError);
                        return false;
                    } else {
                        UcAdditionalExpensesDtlVM.SelectedProgram = _programLst.Where(dl => dl.Title == UcAdditionalExpensesDtlVM.ProgramName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.ProgramName) && (_programLst == null)) {
                    UcAdditionalExpensesDtlVM.ProgramName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgProgramIDError);
                    return false;
                }

            }
            return true;
        }

        private bool ValidateAdditionalExpensesDtl() {
            //status is 'P'  not need checking
            if ((UcAdditionalExpensesDtlVM.BookingStatus ?? "p") != "P") {
                if (UcAdditionalExpensesDtlVM?.AdditionalExpensesModel?.pAdditionalExpensesDetails == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wBookingDetails)));
                    return false;
                }

                string strStatus = UcAdditionalExpensesDtlVM.BookingStatus ?? "P";

                if (strStatus != "P" && strStatus != "CL" && strStatus != "UQ" && strStatus != "RF") {
                    if (string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.PaymentMethod) || UcAdditionalExpensesDtlVM.PaymentMethod.Trim() == "") {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgPaymentMethodError));
                        return false;
                    }
                    if ((UcAdditionalExpensesDtlVM.PaymentMethod == "GC" || UcAdditionalExpensesDtlVM.PaymentMethod == "GC0") && UcAdditionalExpensesDtlVM.UcStrCounterAndAccountVM.SelectedStaffReq == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wStaffReqForBooking)));
                        return false;
                    }
                    //現在成本可以為負數
                    // else if (ucAdditionalExpensesDtlVM.Cost < 0) {
                    // ShowMessage(DialogType.Caution, Lang.msgCostMustBeGreaterThanZero);
                    // return false;
                    // }
                    if (string.IsNullOrEmpty(UcAdditionalExpensesDtlVM.BookingStatus) || UcAdditionalExpensesDtlVM.BookingStatus.Trim() == "")
                        UcAdditionalExpensesDtlVM.BookingStatus = "P";
                    if (string.IsNullOrWhiteSpace(UcAdditionalExpensesDtlVM.ReceiptNo)) {
                        UcAdditionalExpensesDtlVM.ReceiptNo = string.Empty;
                    }
                    if (UcAdditionalExpensesDtlVM.PaymentMethod == "PR" && BookingResult.wProgramCentreRid <= 0) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAddExp, " " + Lang.wProgramID)));
                        return false;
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
        #endregion
    }
}