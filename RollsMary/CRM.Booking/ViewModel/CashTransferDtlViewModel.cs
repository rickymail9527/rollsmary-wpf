using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    public class CashTransferDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucOutAgentVM != null) {
                __ucOutAgentVM.PropertyChanged -= __ucOutAgentVM_PropertyChanged;
                __ucOutAgentVM.Cleanup();
            }
            if (__ucInAgentVM != null) {
                __ucInAgentVM.Cleanup();
            }
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CashTransferDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private GetCashTransferResult __oldCashTransferResultData;
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }

        private bool __isAllChosenRefNoSelected;
        public bool IsAllChosenRefNoSelected {
            get { return __isAllChosenRefNoSelected; }
            set {
                Set(() => IsAllChosenRefNoSelected, ref __isAllChosenRefNoSelected, value);
                SelectedBookingRefNoLstData.Foreach(obj => obj.wIsSelected = value ? 'Y' : 'N');
            }
        }

        private bool __isAllSelected;
        public bool IsAllSelected {
            get { return __isAllSelected; }
            set {
                Set(() => IsAllSelected, ref __isAllSelected, value);
                BookingRefNoLstData.Foreach(obj => obj.wIsSelected = value ? 'Y' : 'N');
            }
        }

        private bool __isCashTransferEnabled;
        public bool IsCashTransferEnabled {
            get { return __isCashTransferEnabled; }
            set { Set(() => IsCashTransferEnabled, ref __isCashTransferEnabled, value); }
        }

        private bool __isShowAutoTransferMsg;
        public bool IsShowAutoTransferMsg {
            get { return __isShowAutoTransferMsg; }
            set { Set(() => IsShowAutoTransferMsg, ref __isShowAutoTransferMsg, value); }
        }

        private bool __isShowCashTransfer;
        public bool IsShowCashTransfer {
            get { return __isShowCashTransfer; }
            set { Set(() => IsShowCashTransfer, ref __isShowCashTransfer, value); }
        }

        private DataList<GetBookingByCashTransferResult> __bookingRefNoLstData;
        public DataList<GetBookingByCashTransferResult> BookingRefNoLstData {
            get { return __bookingRefNoLstData; }
            set { Set(() => BookingRefNoLstData, ref __bookingRefNoLstData, value); }
        }

        private DataList<GetBookingByCashTransferResult> __selectedBookingRefNoLstData;
        public DataList<GetBookingByCashTransferResult> SelectedBookingRefNoLstData {
            get { return __selectedBookingRefNoLstData; }
            set { Set(() => SelectedBookingRefNoLstData, ref __selectedBookingRefNoLstData, value); }
        }

        private DataList<GetCashTransferDtlLstResult> __cashTransferDtlData;
        public DataList<GetCashTransferDtlLstResult> CashTransferDtlData {
            get { return __cashTransferDtlData; }
            set { Set(() => CashTransferDtlData, ref __cashTransferDtlData, value); }
        }

        private GetCashTransferResult __cashTransferResultData;
        public GetCashTransferResult CashTransferResultData {
            get { return __cashTransferResultData; }
            set { Set(() => CashTransferResultData, ref __cashTransferResultData, value); }
        }

        private ICommand __addBookingRefNoCommand;
        public ICommand AddBookingRefNoCommand {
            get {
                if (__addBookingRefNoCommand == null) {
                    __addBookingRefNoCommand = new RelayCommand<object>((param) => AddBookingRefNo());
                }
                return __addBookingRefNoCommand;
            }
        }

        private ICommand __processIVRCommand;
        public ICommand ProcessIVRCommand {
            get {
                if (__processIVRCommand == null) {
                    __processIVRCommand = new RelayCommand<object>((param) => ProcessIVR(param));
                }
                return __processIVRCommand;
            }
        }

        private ICommand __removeSelectedBookingRefNoCommand;
        public ICommand RemoveSelectedBookingRefNoCommand {
            get {
                if (__removeSelectedBookingRefNoCommand == null) {
                    __removeSelectedBookingRefNoCommand = new RelayCommand<object>((param) => RemoveSelectedBookingRefNo());
                }
                return __removeSelectedBookingRefNoCommand;
            }
        }

        private ICommand __resetBookingRefNoCommand;
        public ICommand ResetBookingRefNoCommand {
            get {
                if (__resetBookingRefNoCommand == null) {
                    __resetBookingRefNoCommand = new RelayCommand<object>((param) => ResetBookingRefNo());
                }
                return __resetBookingRefNoCommand;
            }
        }

        private ICommand __resetSelectedBookingRefNoCommand;
        public ICommand ResetSelectedBookingRefNoCommand {
            get {
                if (__resetSelectedBookingRefNoCommand == null) {
                    __resetSelectedBookingRefNoCommand = new RelayCommand<object>((param) => ResetSelectedBookingRefNo());
                }
                return __resetSelectedBookingRefNoCommand;
            }
        }

        private long? __authBy;
        public long? AuthBy {
            get { return __authBy; }
            set { Set(() => AuthBy, ref __authBy, value); }
        }

        private Option __selectedServiceCounter;
        public Option SelectedServiceCounter {
            get {
                return __selectedServiceCounter;
            }
            set {
                Set(() => SelectedServiceCounter, ref __selectedServiceCounter, value);
            }
        }

        private UcAgentViewModel __ucInAgentVM;
        public UcAgentViewModel UcInAgentVM {
            get {
                if (__ucInAgentVM == null) {
                    __ucInAgentVM = new UcAgentViewModel(FunctionCd);
                    __ucInAgentVM.wAgentCodeText = Lang.txtInAgentCodeIn;
                    __ucInAgentVM.wAgentCodeMinWidth = 160;
                    __ucInAgentVM.IsShowAgentRemark = false;
                    __ucInAgentVM.wIsEnabled = false;
                }

                return __ucInAgentVM;
            }
        }

        private UcAgentViewModel __ucOutAgentVM;
        public UcAgentViewModel UcOutAgentVM {
            get {
                if (__ucOutAgentVM == null) {
                    __ucOutAgentVM = new UcAgentViewModel(FunctionCd);
                    __ucOutAgentVM.wAgentCodeText = Lang.txtOutAgentCodeIn;
                    __ucOutAgentVM.wAgentCodeMinWidth = 160;
                    __ucOutAgentVM.IsShowAgentRemark = false;
                    __ucOutAgentVM.wIsEnabled = true;
                    __ucOutAgentVM.PropertyChanged += __ucOutAgentVM_PropertyChanged;
                }

                return __ucOutAgentVM;
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public CashTransferDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override bool Before_CloseCommand() {
            CashTransferResultData.wOutAgentCodeIn = UcOutAgentVM.wAgentCodeIn;

            if (!IsDirty) {
                IsDirty = CompareCashTransfer();
            }

            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (SelectedServiceCounter == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.txtInCounterRidByName)));
                return false;
            } else if (string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.txtOutAgentCodeIn)));
                return false;
            } else if (string.IsNullOrEmpty(UcInAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.txtInAgentCodeIn)));
                return false;
            } else if (CashTransferResultData.wIsAuthorized == 'N') {
                ShowMessage(DialogType.Caution, Lang.msgIVRError);
                return false;
            } else if (string.IsNullOrEmpty(CashTransferResultData.wCurrCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.wCurrCode)));
                return false;
            } else if (CashTransferResultData.wAmount <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCASHTRANSFERDTL_Core, " " + Lang.wAmount)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Preload() {
            __oldCashTransferResultData = new GetCashTransferResult();
            BookingRefNoLstData = new DataList<GetBookingByCashTransferResult>();
            CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>();
            CashTransferResultData = new GetCashTransferResult();
            IsActive = true;
            IsCashTransferEnabled = true;
            IsShowCashTransfer = false;
            IsShowAutoTransferMsg = false;
            SelectedBookingRefNoLstData = new DataList<GetBookingByCashTransferResult>();

            if (ParamIn != null)
                PageActionType = ParamIn.bActionType;

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                long _rowID = ParamIn.bRowID;
                LoadCashTransfer(_rowID);
                LoadCashTransferDtl(_rowID);
                IsShowCashTransfer = true;
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                GenTransferGuid();
                LoadServiceCounter(LoginInfo.wServiceCounterRid);
                CashTransferResultData.wInCounterRid = LoginInfo.wServiceCounterRid;
                CashTransferResultData.wInAgentCodeIn = UcInAgentVM.wAgentCodeIn = SysInfo.mServiceCounter.Where(obj => obj.RowID == LoginInfo.wServiceCounterRid).Select(obj => obj.wStoreAgentCodeIn).FirstOrDefault();
                CashTransferResultData.wStatus = 'A';
                CashTransferResultData.wCurrCd = SysInfo.mServiceCounter.Where(obj => obj.RowID == LoginInfo.wServiceCounterRid).Select(obj => obj.wCurrCode).FirstOrDefault();
                CashTransferResultData.wCurrRate = 1;
                CashTransferResultData.wCashTransferStatus = "P";
                CashTransferResultData.wCrtDt = DateTime.Now;
                if (ParamIn.bData != null && ParamIn.bData is GetBookingByCashTransferResult) {
                    UcOutAgentVM.wAgentCodeIn = CashTransferResultData.wOutAgentCodeIn = (ParamIn.bData as GetBookingByCashTransferResult).wDebitAgentCodeIn;
                }
            }

            __oldCashTransferResultData = CashTransferResultData;
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SetCashTransferResultData();
            if (ParamIn.bActionType.Equals(ActionType.INSERT) && !ConfirmTransfer()) {
                return;
            }

            SaveResult();
            base.Run_SaveCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CASHTRANSFERDTL;
            ModuleTitle = "CASHTRANSFERDTL";
            TitleName = Lang.typeCASHTRANSFERDTL_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void __ucOutAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                if (e.PropertyName != "wAgentCodeIn")
                    return;

                CashTransferResultData.wOutAgentCodeIn = UcOutAgentVM.wAgentCodeIn;
                if (!string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn) && UcOutAgentVM.AgentData != null) {
                    if (UcOutAgentVM.AgentData.wExpAutoTransfer == 'Y') {
                        CashTransferResultData.wIsAuthorized = 'Y';
                        IsShowAutoTransferMsg = true;
                        IsShowCashTransfer = true;
                    }
                }

                IsAllSelected = false;
                IsAllChosenRefNoSelected = false;
                LoadBookingByCashTransfer();

                if (ParamIn.bActionType.Equals(ActionType.INSERT) && ParamIn.bData != null && ParamIn.bData is GetBookingByCashTransferResult) {
                    long _bookingRefNo = (ParamIn.bData as GetBookingByCashTransferResult).RowID;
                    if (BookingRefNoLstData.Any(obj => obj.RowID == _bookingRefNo) && !CashTransferDtlData.Any(obj => obj.wBookingRid == _bookingRefNo)) {
                        IsDirty = true;
                        GetBookingByCashTransferResult _itemCopy = (GetBookingByCashTransferResult)RollsMary.Share.Utils.CloneObject(BookingRefNoLstData.Where(obj => obj.RowID == _bookingRefNo).FirstOrDefault());
                        CashTransferDtlData.Add(new GetCashTransferDtlLstResult() {
                            RowID = 0,
                            wCashTransferRid = CashTransferResultData.RowID,
                            wBookingRid = _itemCopy.RowID,
                            wStatus = 'A',
                            wCrtBy = base.UpdateUserRid ?? 0,
                            RecordState = "I"
                        });
                        BookingRefNoLstData.Where(obj => obj.RowID == _bookingRefNo).Foreach(obj => obj.wIsSelected = 'Y');
                        SelectedBookingRefNoLstData.Add(_itemCopy);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        private async void LoadBookingByCashTransfer() {
            IsBusy = true;
            try {
                if (CashTransferResultData == null)
                    return;

                GetBookingByCashTransferRt _rt = new GetBookingByCashTransferRt() {
                    pCrtDt = CashTransferResultData.wCrtDt,
                    pDebitAgentCodeIn = CashTransferResultData.wOutAgentCodeIn,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageNum = 1,
                    pPageSize = Int32.MaxValue
                };
                GetBookingByCashTransferRp _u = await __repository.GetBookingByCashTransferAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        BookingRefNoLstData = new DataList<GetBookingByCashTransferResult>(_u.wLst);
                        // Set SelectedBookingRefNoLstData
                        if (CashTransferDtlData != null && CashTransferDtlData.Count() > 0) {
                            var _lst = CashTransferDtlData.Where(obj => obj.wStatus == 'A').Select(obj => obj.wBookingRid).ToList();
                            BookingRefNoLstData.Where(obj => _lst.Contains(obj.RowID)).Foreach(obj => { SelectedBookingRefNoLstData.Add((GetBookingByCashTransferResult)RollsMary.Share.Utils.CloneObject(obj)); });
                            BookingRefNoLstData.Where(obj => _lst.Contains(obj.RowID)).Foreach(obj => obj.wIsSelected = 'Y');
                        }
                    } else {
                        if (CashTransferDtlData != null)
                            CashTransferDtlData.Clear();
                        if (BookingRefNoLstData != null)
                            BookingRefNoLstData.Clear();
                        if (SelectedBookingRefNoLstData != null)
                            SelectedBookingRefNoLstData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCashTransfer(long pRowID) {
            IsBusy = true;
            try {
                if (pRowID == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    return;
                }

                GetCashTransferRt _rt = new GetCashTransferRt() {
                    pRowID = pRowID
                };
                GetCashTransferRp _u = await __repository.GetCashTransferAsync(_rt);

                if (_u.msg == "OK") {
                    CashTransferResultData = _u.wLst.FirstOrDefault();

                    SetUpdateDateVM();
                    LoadServiceCounter(CashTransferResultData.wInCounterRid);
                    UcInAgentVM.wAgentCodeIn = CashTransferResultData.wInAgentCodeIn;
                    UcOutAgentVM.wAgentCodeIn = CashTransferResultData.wOutAgentCodeIn;
                    UcOutAgentVM.wIsEnabled = (CashTransferResultData.wCashTransferStatus != "DL" && CashTransferResultData.wCashTransferStatus != "C");
                    IsActive = (CashTransferResultData.wCashTransferStatus != "DL");
                    IsCashTransferEnabled = (CashTransferResultData.wCashTransferStatus != "DL" && CashTransferResultData.wCashTransferStatus != "C");
                    __oldCashTransferResultData = CashTransferResultData;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCashTransferDtl(long pRowID) {
            IsBusy = true;
            try {
                if (pRowID == 0)
                    return;

                GetCashTransferDtlLstRt _rt = new GetCashTransferDtlLstRt() {
                    pCashTransferRid = pRowID,
                    pBookingRid = 0,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageNum = 1,
                    pPageSize = Int32.MaxValue
                };
                GetCashTransferDtlLstRp _u = await __repository.GetCashTransferDtlLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>(_u.wLst);
                    } else {
                        if (CashTransferDtlData != null)
                            CashTransferDtlData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveResult() {
            IsBusy = true;
            try {
                ActionCashTransferRt _rt = new ActionCashTransferRt();
                _rt.pCashTransferResult = GetUpdatedCashTransferResultData();
                _rt.pCashTransferDtlResult = GetUpdatedCashTransferDtlResultData();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                _rt.bMainCounter = LoginInfo.wCounterMain;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.bCageCodeIn = LoginInfo.wCageCodeIn;
                _rt.pAuthBy = AuthBy;
                _rt.pType = string.Empty;
                _rt.pRemark = string.Empty;
                _rt.bNonceToken = __nonceGuid;
                ActionCashTransferRp _rp = await __repository.ActionCashTransferAsync(_rt);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Cash Transfer Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp.wCashTransferRid > 0) {
                        long _rowID = (long)_rp.wCashTransferRid;
                        //Reset
                        CashTransferResultData = new GetCashTransferResult();
                        BookingRefNoLstData.Clear();
                        CashTransferDtlData.Clear();
                        SelectedBookingRefNoLstData.Clear();

                        LoadCashTransfer(_rowID);
                        LoadCashTransferDtl(_rowID);
                        await Task.Delay(500);
                        LoadBookingByCashTransfer();

                        ParamIn.bActionType = ActionType.UPDATE;
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Cash Transfer Details", ParamIn.bActionType.ToString(), _ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void AddBookingRefNo() {
            try {
                foreach (GetBookingByCashTransferResult _item in BookingRefNoLstData.Where(obj => obj.wIsSelected == 'Y')) {
                    GetBookingByCashTransferResult _itemCopy = new GetBookingByCashTransferResult();
                    _itemCopy = (GetBookingByCashTransferResult)RollsMary.Share.Utils.CloneObject(_item);
                    _itemCopy.wIsSelected = 'N';
                    GetCashTransferDtlLstResult _dtlRecord = CashTransferDtlData.Where(obj => obj.wBookingRid == _item.RowID).FirstOrDefault();

                    if (_dtlRecord == null) {
                        IsDirty = true;
                        CashTransferDtlData.Add(new GetCashTransferDtlLstResult() {
                            RowID = 0,
                            wCashTransferRid = CashTransferResultData.RowID,
                            wBookingRid = _item.RowID,
                            wStatus = 'A',
                            wCrtBy = base.UpdateUserRid ?? 0,
                            RecordState = "I"
                        });
                        SelectedBookingRefNoLstData.Add(_itemCopy);
                    } else if ((_dtlRecord.RecordState == "N" || _dtlRecord.RecordState == "U") && _dtlRecord.wStatus != 'A') {
                        IsDirty = true;
                        _dtlRecord.wStatus = 'A';
                        _dtlRecord.RecordState = "U";
                        SelectedBookingRefNoLstData.Add(_itemCopy);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private bool CompareCashTransfer() {
            if (CashTransferResultData.wOutAgentCodeIn != __oldCashTransferResultData.wOutAgentCodeIn)
                return true;
            else if (CashTransferResultData.wIsAuthorized != __oldCashTransferResultData.wIsAuthorized)
                return true;
            else if (CashTransferResultData.wCurrRate != __oldCashTransferResultData.wCurrRate)
                return true;
            else if (CashTransferResultData.wAmount != __oldCashTransferResultData.wAmount)
                return true;
            else if (CashTransferResultData.wRemark != __oldCashTransferResultData.wRemark)
                return true;

            return false;
        }

        private bool ConfirmTransfer() {
            TransferCentreModel pTCM = new TransferCentreModel();
            pTCM.pGUID = CashTransferResultData.wTransferGUID;
            bool _isConfirmTransfer = false;
            string _currCodeName = SysInfo.CurrencyList.Where(q => q.wCurrCode == CashTransferResultData.wCurrCd).Select(q => q.wCName).FirstOrDefault();
            string _remark_Fm = string.Concat(Convert_10K(CashTransferResultData.wAmount), Lang.tenk, " ", _currCodeName, Lang.global_btnTransfer, Lang.txtTo, "[", UcInAgentVM.wAgentCode_DisPlay, " ", UcInAgentVM.wAgentCName, "]"); ;
            string _remark_To = string.Concat(Lang.txtFrom, "[", UcOutAgentVM.wAgentCode_DisPlay, " ", UcOutAgentVM.wAgentCName, "]", Lang.txtTransferIn);
            string _smsRemark_Org = string.Concat(CashTransferResultData.wRemark, string.IsNullOrEmpty(_remark_Fm) ? "" : "\r\n", _remark_To);

            TransferModel pTM = new TransferModel();
            pTM.wDepositor = UcInAgentVM.wAgentCName;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new List<TransferModelDtl>();
            pTM.wSearchOverSea = 'N';
            pTM.wRemark = CashTransferResultData.wRemark;
            pTM.wSMSRemark = _remark_Fm;
            pTM.wRateBase = 'D';
            pTM.wCanVoid = 'N';
            pTM.wMainCompNo = LoginInfo.wCompMainNo;
            pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
            pTM.wMainCounter = LoginInfo.wCounterMain;
            pTM.wCompNo = LoginInfo.wCompNo;
            pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
            pTM.wCounter = LoginInfo.wCounter;
            pTM.wUpdBy = CashTransferResultData.wUpdBy;
            pTM.wAuthBy = UpdateAuthRid;
            pTM.wAgentCodeIn = __PageAgentCodeIn;
            pTM.wCheckGuid = 'Y';

            pTM.TransferDtl.Add((new TransferModelDtl() {
                TranID = 1,
                DtlID = 1,
                wTranSeq = 1,
                wTransferTranType = TransferTranType.FROM,
                wTransferType = TransferType.CHIP,
                RowID = 0,
                wAgentCodeIn = CashTransferResultData.wOutAgentCodeIn,
                wType = "B",
                wCompNo = 0,
                wCageCodeIn = "",
                wAmount = CashTransferResultData.wAmount,
                wCurrCode = CashTransferResultData.wCurrCd,
                wFxRate = CashTransferResultData.wCurrRate,
                wFxRateToHKD = CashTransferResultData.wCurrRate,
                wRefNo = "",
                wRemark = CashTransferResultData.wRemark,
                wSysRemark = _smsRemark_Org,
                ChipDtl = new ChipTranDtl() { DtlID = 1, wStoreType = "" }
            }));

            pTM.TransferDtl.Add(new TransferModelDtl() {
                TranID = 1,
                DtlID = 2,
                wTranSeq = 2,
                wTransferTranType = TransferTranType.TO,
                wTransferType = TransferType.CHIP,
                RowID = 0,
                wAgentCodeIn = CashTransferResultData.wInAgentCodeIn,
                wType = "B",
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCounter = LoginInfo.wCounter,
                wAmount = CashTransferResultData.wAmount,
                wCurrCode = CashTransferResultData.wCurrCd,
                wFxRate = CashTransferResultData.wCurrRate,
                wFxRateToHKD = CashTransferResultData.wCurrRate,
                wRefNo = "",
                wRemark = "",
                wSysRemark = _smsRemark_Org,
                ChipDtl = new ChipTranDtl() { DtlID = 2, wStoreType = "STORE_C" } //轉帳後一定係STORE_C
            });

            pTCM.pTM = pTM;
            _isConfirmTransfer = Set_Transfer(ref pTCM, true);
            AuthBy = pTCM.pTM.wAuthBy;

            return _isConfirmTransfer;
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(RollsMary.Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        private SetCashTransferDtlResult[] GetUpdatedCashTransferDtlResultData() {
            List<SetCashTransferDtlResult> _cashTransferDtlData = new List<SetCashTransferDtlResult>();
            CashTransferDtlData.Foreach(obj => _cashTransferDtlData.Add(new SetCashTransferDtlResult() {
                RowID = obj.RowID,
                wCashTransferRid = obj.wCashTransferRid,
                wBookingRid = obj.wBookingRid,
                wStatus = obj.wStatus,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.Now,
                RecordState = obj.RecordState
            }));
            return _cashTransferDtlData.ToArray();
        }

        private SetCashTransferResult GetUpdatedCashTransferResultData() {
            SetCashTransferResult _cashTransferLstData = new SetCashTransferResult() {
                RowID = CashTransferResultData.RowID,
                wRefNo = CashTransferResultData.wRefNo,
                wInCounterRid = CashTransferResultData.wInCounterRid,
                wInAgentCodeIn = CashTransferResultData.wInAgentCodeIn,
                wOutAgentCodeIn = CashTransferResultData.wOutAgentCodeIn,
                wIsAuthorized = CashTransferResultData.wIsAuthorized,
                wCurrCd = CashTransferResultData.wCurrCd,
                wCurrRate = CashTransferResultData.wCurrRate,
                wAmount = CashTransferResultData.wAmount,
                wRemark = CashTransferResultData.wRemark,
                wStatus = CashTransferResultData.wStatus,
                wCashTransferStatus = CashTransferResultData.wCashTransferStatus,
                wTransferGUID = CashTransferResultData.wTransferGUID,
                wRelatedBookingRefNo = CashTransferResultData.wRelatedBookingRefNo,
                wUpdBy = CashTransferResultData.wUpdBy,
                wUpdDt = CashTransferResultData.wUpdDt,
                RecordState = Utils.ParseActionType(PageActionType).ToString()
            };
            return _cashTransferLstData;
        }

        private void LoadServiceCounter(long pCounterKey) {
            if (pCounterKey > 0) {
                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    mServiceCounterModel _result = SysInfo.mServiceCounter.Where(obj => obj.RowID == pCounterKey).FirstOrDefault();
                    SelectedServiceCounter = new Option() { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() };
                }
            }
        }

        private void ProcessIVR(object param) {
            if (!string.IsNullOrEmpty(UcOutAgentVM.wAgentCodeIn)) {
                bool _rtnResult = false;
                _rtnResult = CreatePopup(typeof(PopupIVRView), "CheckIVR", new ActionByModel() {
                    IVRType = IVRType.CHECKING_PWD,
                    pAgentCodeIn = UcOutAgentVM.wAgentCodeIn,
                    pUpLvlAgentCodeIn = UcOutAgentVM.AgentData.wUpLvlAgentCodeIn,
                    pType = UcOutAgentVM.AgentData.wType
                });

                if (CashTransferResultData.wIsAuthorized != 'Y')
                    CashTransferResultData.wIsAuthorized = _rtnResult ? 'Y' : 'N';

                if (CashTransferResultData.wIsAuthorized == 'Y') {
                    IsShowCashTransfer = true;

                    if (ParamIn.bActionType.Equals(ActionType.INSERT) && ParamIn.bData != null && ParamIn.bData is GetBookingByCashTransferResult) {
                        long _bookingRefNo = (ParamIn.bData as GetBookingByCashTransferResult).RowID;
                        if (BookingRefNoLstData.Any(obj => obj.RowID == _bookingRefNo) && !CashTransferDtlData.Any(obj => obj.wBookingRid == _bookingRefNo)) {
                            IsDirty = true;
                            GetBookingByCashTransferResult _itemCopy = (GetBookingByCashTransferResult)RollsMary.Share.Utils.CloneObject(BookingRefNoLstData.Where(obj => obj.RowID == _bookingRefNo).FirstOrDefault());
                            CashTransferDtlData.Add(new GetCashTransferDtlLstResult() {
                                RowID = 0,
                                wCashTransferRid = CashTransferResultData.RowID,
                                wBookingRid = _itemCopy.RowID,
                                wStatus = 'A',
                                wCrtBy = base.UpdateUserRid ?? 0,
                                RecordState = "I"
                            });
                            BookingRefNoLstData.Where(obj => obj.RowID == _bookingRefNo).Foreach(obj => obj.wIsSelected = 'Y');
                            SelectedBookingRefNoLstData.Add(_itemCopy);
                        }
                    }
                }
            }
        }

        private void RemoveSelectedBookingRefNo() {
            try {
                DataList<GetBookingByCashTransferResult> _selectedBookingRefNoLstDataForLoop = new DataList<GetBookingByCashTransferResult>(SelectedBookingRefNoLstData);

                foreach (GetBookingByCashTransferResult _item in _selectedBookingRefNoLstDataForLoop.Where(obj => obj.wIsSelected == 'Y')) {
                    if (CashTransferDtlData.Any(obj => obj.wBookingRid == _item.RowID)) {
                        IsDirty = true;
                        GetCashTransferDtlLstResult _itemToRemove = CashTransferDtlData.Where(obj => obj.wBookingRid == _item.RowID).FirstOrDefault();

                        if (_itemToRemove != null) {
                            if (_itemToRemove.RecordState == "I") {
                                CashTransferDtlData.Remove(_itemToRemove);
                            } else {
                                //CashTransferDtlData.Where(obj => obj.wBookingRid == _itemToRemove.RowID).Foreach(obj => {
                                //    obj.wStatus = 'T';
                                //    obj.RecordState = "U";
                                //});
                                _itemToRemove.wStatus = 'T';
                                _itemToRemove.RecordState = "U";
                            }
                        }
                        SelectedBookingRefNoLstData.Remove(_item);
                        BookingRefNoLstData.Where(obj => obj.RowID == _item.RowID).Foreach(obj => obj.wIsSelected = 'N');
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void ResetBookingRefNo() {
            try {
                IsDirty = true;
                BookingRefNoLstData.Foreach(obj => obj.wIsSelected = 'N');
                DataList<GetCashTransferDtlLstResult> _remainingBookingRefNoLstData = new DataList<GetCashTransferDtlLstResult>(CashTransferDtlData.Where(obj => obj.RecordState == "N" || obj.RecordState == "U").ToList());
                _remainingBookingRefNoLstData.Foreach(obj => {
                    obj.wStatus = 'T';
                    obj.RecordState = "U";
                });
                CashTransferDtlData.Clear();
                CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>(_remainingBookingRefNoLstData);
                SelectedBookingRefNoLstData.Clear();
                IsAllSelected = false;
                IsAllChosenRefNoSelected = false;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void ResetSelectedBookingRefNo() {
            try {
                SelectedBookingRefNoLstData.Foreach(obj => obj.wIsSelected = 'N');
                IsAllChosenRefNoSelected = false;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void SetCashTransferResultData() {
            string _relatedBookingRefNo = string.Empty;
            CashTransferResultData.wOutAgentCodeIn = UcOutAgentVM.wAgentCodeIn;
            CashTransferResultData.wCashTransferStatus = "C";
            CashTransferResultData.wRemark = CashTransferResultData.wRemark ?? string.Empty;
            CashTransferResultData.wTransferGUID = ParamIn.bActionType.Equals(ActionType.INSERT) ? TransferGuid : (CashTransferResultData.wTransferGUID ?? string.Empty);
            if (SelectedBookingRefNoLstData != null && SelectedBookingRefNoLstData.Count() > 0) {
                _relatedBookingRefNo = string.Join(", ", SelectedBookingRefNoLstData.Select(obj => obj.wRefNo));
            }
            CashTransferResultData.wRelatedBookingRefNo = _relatedBookingRefNo;
            CashTransferResultData.wUpdBy = base.UpdateUserRid ?? 0;
            CashTransferResultData.wUpdDt = DateTime.Now;
        }

        private void SetUpdateDateVM() {
            UcUpdatedbyVM.wUpdByCName = CashTransferResultData.wUpdByCName;
            UcUpdatedbyVM.wUpdDt = CashTransferResultData.wUpdDt;
            UcUpdatedbyVM.wCreatedByCName = CashTransferResultData.wCreatedByCName;
            UcUpdatedbyVM.wCreateDate = CashTransferResultData.wCrtDt;
            UcUpdatedbyVM.IsShow = true;
        }
        #endregion PRIVATE FUNCTIONS
    }
}