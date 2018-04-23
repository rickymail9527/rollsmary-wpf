using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using RollsMary.TeleBet.View;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Threading;

namespace RollsMary.TeleBet.ViewModel {

    public class TelbApprovalDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelbApprovalDtlViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        private bool __InLoading = false;
        #endregion private properties

        #region Constructor
        public TelbApprovalDtlViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetCustomerTelebetReservation_TelebetResult> _CustomerTelebetReservationResult;
        public ObservableCollection<GetCustomerTelebetReservation_TelebetResult> CustomerTelebetReservationResult {
            get { return _CustomerTelebetReservationResult; }
            set { Set(() => CustomerTelebetReservationResult, ref _CustomerTelebetReservationResult, value); }
        }

        private ObservableCollection<GetCustomerTelebetTran_TelebetResult> _CustomerTelebetTranResult;
        public ObservableCollection<GetCustomerTelebetTran_TelebetResult> CustomerTelebetTranResult {
            get { return _CustomerTelebetTranResult; }
            set { Set(() => CustomerTelebetTranResult, ref _CustomerTelebetTranResult, value); }
        }

        private ObservableCollection<GetCustomerTelebetLog_TelebetResult> _CustomerLoginTelebetLogResult;
        public ObservableCollection<GetCustomerTelebetLog_TelebetResult> CustomerLoginTelebetLogResult {
            get { return _CustomerLoginTelebetLogResult; }
            set { Set(() => CustomerLoginTelebetLogResult, ref _CustomerLoginTelebetLogResult, value); }
        }

        public bool VisCounterDtl {
            get { return !IsFlow; }
        }

        private bool __IsShowAllReservation;
        public bool IsShowAllReservation {
            get { return __IsShowAllReservation; }
            set {
                Set(() => IsShowAllReservation, ref __IsShowAllReservation, value);
                if (IsShowAllReservation) {
                    ShowAllReservation = 'Y';
                } else {
                    ShowAllReservation = 'N';
                }
                RaisePropertyChanged("ShowAllReservation");
            }
        }

        private char __ShowAllReservation = 'N';
        public char ShowAllReservation {
            get { return __ShowAllReservation; }
            set {
                Set(() => ShowAllReservation, ref __ShowAllReservation, value);
                LoadReservationList();
            }
        }

        private bool __IsBusy;
        public bool IsBusy { get { return __IsBusy; } set { Set(() => IsBusy, ref __IsBusy, value); } }

        private bool __IsBusy1;
        public bool IsBusy1 { get { return __IsBusy1; } set { Set(() => IsBusy1, ref __IsBusy1, value); } }

        private bool __IsBusy2;
        public bool IsBusy2 { get { return __IsBusy2; } set { Set(() => IsBusy2, ref __IsBusy2, value); } }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private string __HideColumns1 = "";
        public string HideColumns1 { get { return __HideColumns1; } set { Set(() => HideColumns1, ref __HideColumns1, value); } }

        private string _rtbPrintContenttxt;
        public string rtbPrintContenttxt {
            get { return _rtbPrintContenttxt; }
            set {
                Set(() => rtbPrintContenttxt, ref _rtbPrintContenttxt, value);
            }
        }

        private RichTextBox _rtbPrintContent;
        public RichTextBox rtbPrintContent {
            get { return _rtbPrintContent; }
            set {
                Set(() => rtbPrintContent, ref _rtbPrintContent, value);
            }
        }

        private string __pOperateType;
        private TelbOption __TelbOption;
        private string _TelbCreditType = string.Empty;
        private GetCustomerTelebetLog_TelebetResult _SelectedResult;
        #endregion

        #region Command
        private ICommand _PrintCheckInCommand;
        public ICommand PrintCheckInCommand {
            get {
                if (_PrintCheckInCommand == null) {
                    _PrintCheckInCommand = new RelayCommand(OnPrintCheckInData);
                }
                return _PrintCheckInCommand;
            }
        }

        private ICommand _ReserveCommand;
        public ICommand ReserveCommand {
            get {
                if (_ReserveCommand == null) {
                    _ReserveCommand = new RelayCommand<GetCustomerTelebetTran_TelebetResult>((param) => OnReserved(param));
                }
                return _ReserveCommand;
            }
        }


        private ICommand _RejectCommand;
        public ICommand RejectCommand {
            get {
                if (_RejectCommand == null) {
                    _RejectCommand = new RelayCommand<GetCustomerTelebetTran_TelebetResult>((param) => OnRejectData(param));
                }
                return _RejectCommand;
            }
        }

        private ICommand _ApproveCommand;
        public ICommand ApproveCommand {
            get {
                if (_ApproveCommand == null) {
                    _ApproveCommand = new RelayCommand<GetCustomerTelebetTran_TelebetResult>((param) => OnApproveData(param, "Telebet"));
                }
                return _ApproveCommand;
            }
        }

        private ICommand _BPlayApproveCommand;
        public ICommand BPlayApproveCommand {
            get {
                if (_BPlayApproveCommand == null) {
                    _BPlayApproveCommand = new RelayCommand<GetCustomerTelebetTran_TelebetResult>((param) => OnApproveData(param, "TelebetB"));
                }
                return _BPlayApproveCommand;
            }
        }

        private ICommand _PrintTelebetTranCommand;
        public ICommand PrintTelebetTranCommand {
            get {
                if (_PrintTelebetTranCommand == null) {
                    _PrintTelebetTranCommand = new RelayCommand<GetCustomerTelebetTran_TelebetResult>((param) => PrintTelebetTranData(param));
                }
                return _PrintTelebetTranCommand;
            }
        }

        private ICommand _Call_GroupMarkerInfoCommand;
        public ICommand Call_GroupMarkerInfoCommand {
            get {
                if (_Call_GroupMarkerInfoCommand == null) {
                    _Call_GroupMarkerInfoCommand = new RelayCommand<GetCustomerTelebetTran_TelebetResult>((param) => Call_GroupMarkerInfo(param));
                }
                return _Call_GroupMarkerInfoCommand;
            }
        }


        private ICommand _SelectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_SelectionChangedCommand == null) {
                    _SelectionChangedCommand = new RelayCommand<GetCustomerTelebetLog_TelebetResult>((param) => SelectionChangedData(param));
                }
                return _SelectionChangedCommand;
            }
        }

        private ICommand _RejectReserveRollingCommand;
        public ICommand RejectReserveRollingCommand {
            get {
                if (_RejectReserveRollingCommand == null) {
                    _RejectReserveRollingCommand = new RelayCommand<GetCustomerTelebetReservation_TelebetResult>((param) => OnRejectReserveRollingCommand(param));
                }
                return _RejectReserveRollingCommand;
            }
        }


        private ICommand _ApproveBuyChipOnceCommand;
        public ICommand ApproveBuyChipOnceCommand {
            get {
                if (_ApproveBuyChipOnceCommand == null) {
                    _ApproveBuyChipOnceCommand = new RelayCommand<GetCustomerTelebetReservation_TelebetResult>((param) => OnApproveBuyChipOnceCommand(param));
                }
                return _ApproveBuyChipOnceCommand;
            }
        }

        private ICommand _PopupPageCommand;
        public ICommand PopupPageCommand {
            get {
                if (_PopupPageCommand == null) {
                    _PopupPageCommand = new RelayCommand<object>((param) => PopupCommand(param));
                }
                return _PopupPageCommand;
            }
        }

        //Call_GroupMarkerInfoCommand = new RelayCommand(Call_GroupMarkerInfo);
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELBAPPROVALDTL;
            ModuleTitle = Lang.typeTELBAPPROVALDTL_Core;
            TitleName = Lang.typeTELBAPPROVALDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            RaisePropertyChanged("VisCounterDtl");
            if (!IsFlow) {
                RegisterMessage();
            }
            Set_CommandEnable(CommandLst.SearchCommand, false);
            __pOperateType = ((ModelBase)ParamIn).bRefNo;
            if (__pOperateType == "PLACE") {
                Set_CommandEnable(CommandLst.PrintCommand, false);
                HideColumns = "0,1,2,3";
                HideColumns1 = "0,1";
            }
            LoadData();
            base.Preload();
        }

        public override void Run_ResetCommand() {
            //Run_Base_Command(CommandLst.SearchCommand);
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_PrintCommand() {
            OnPrintCheckInData();
            return base.Before_PrintCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //	base.Base_ListViewExport<GetCustomerTelebetLog_TelebetResult>(pListView);
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_ResetCommand();

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region private function
        private async void LoadData() {
            try {
                if (!__InLoading) {
                    __InLoading = true;
                    if (!IsFlow) {
                        LoadReservationList();

                        LoadRequestList();

                        //Load telebet cust log
                        IsBusy2 = true;
                        GetCustomerTelebetLog_TelebetRt _rtLog = new GetCustomerTelebetLog_TelebetRt();
                        _rtLog.pCompNo = LoginInfo.wCompNo;
                        _rtLog.pLineGrp = LoginInfo.wLineGrp;
                        GetCustomerTelebetLog_TelebetRp _logRp = await _repository.GetCustomerTelebetLog_Telebet(_rtLog);
                        if (_logRp.msg == "OK") {
                            await Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                                if (_logRp.wRecordCount > 0) {
                                    CustomerLoginTelebetLogResult = new ObservableCollection<GetCustomerTelebetLog_TelebetResult>(_logRp.wLst);
                                } else {
                                    if (CustomerLoginTelebetLogResult != null) {
                                        CustomerLoginTelebetLogResult.Clear();
                                    }
                                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);

                                }
                            });
                            IsBusy2 = false;
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _logRp.msg);
                            IsBusy2 = false;
                        }
                    }

                    __InLoading = false;
                }
            } catch (Exception ex) {
                throw ex;
            }
        }

        private async void LoadReservationList() {
            // Reservation request record.
            IsBusy = true;
            GetCustomerTelebetReservation_TelebetRt _rtReservation = new GetCustomerTelebetReservation_TelebetRt();
            _rtReservation.pCompNo = LoginInfo.wCompNo;
            _rtReservation.pOperateType = __pOperateType;
            _rtReservation.pLineGrp = LoginInfo.wLineGrp;
            _rtReservation.pShowAll = ShowAllReservation;

            GetCustomerTelebetReservation_TelebetRp _RpReservation = await _repository.GetCustomerTelebetReservation_Telebet(_rtReservation);
            if (_RpReservation.msg == "OK") {
                await Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                    if (_RpReservation.wRecordCount > 0) {
                        CustomerTelebetReservationResult = new ObservableCollection<GetCustomerTelebetReservation_TelebetResult>(_RpReservation.wLst);
                    } else {
                        if (CustomerTelebetReservationResult != null) {
                            CustomerTelebetReservationResult.Clear();
                        }
                        //ShowMessage(DialogType.Information, Lang.global_msgNoReservationRecord);

                    }
                }
                );

                IsBusy = false;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _RpReservation.msg);
                IsBusy = false;
            }
        }

        private async void LoadRequestList() {
            // Current request record.
            IsBusy1 = true;
            GetCustomerTelebetTran_TelebetRt _rtTran = new GetCustomerTelebetTran_TelebetRt();
            _rtTran.pCompNo = LoginInfo.wCompNo;
            _rtTran.pOperateType = "CAGE";
            _rtTran.pLineGrp = LoginInfo.wLineGrp;

            GetCustomerTelebetTran_TelebetRp _tranRp = await _repository.GetCustomerTelebetTran_Telebet(_rtTran);
            if (_tranRp.msg == "OK") {
                await Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                    if (_tranRp.wRecordCount > 0) {
                        CustomerTelebetTranResult = new ObservableCollection<GetCustomerTelebetTran_TelebetResult>(_tranRp.wLst);
                    } else {
                        if (CustomerTelebetTranResult != null) {
                            CustomerTelebetTranResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);

                    }
                }
                );

                IsBusy1 = false;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _tranRp.msg);
                IsBusy1 = false;
            }
        }

        private void Call_GroupMarkerInfo(GetCustomerTelebetTran_TelebetResult pData) {
            __TelbOption = TelbOption.GroupMarker;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pData }, ViewModelCode.TELBAPPROVALDTL);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void PrintTelebetTranData(GetCustomerTelebetTran_TelebetResult pData) {
            if (pData.wInProgress == 'Y') {
                PrintCheckInData(pData.wTelbCustomerID, pData.wCustCName, (pData.wExtNo ?? ""));
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgBuyChipRequestNotReady);
                LoadData();
            }
        }

        private void OnPrintCheckInData() {
            if (_SelectedResult != null) {
                PrintCheckInData(_SelectedResult.wTelbCustomerID, _SelectedResult.wCustCName, _SelectedResult.wExtNo);
            } else {
                ShowMessage(DialogType.Error, Lang.global_btnCustomer);
            }
        }

        private void PrintCheckInData(string pTelbCustomerID, string pCustCName, string pExtNo) {
            Paragraph _pHeader = new Paragraph();
            _pHeader.TextAlignment = TextAlignment.Center;
            _pHeader.Inlines.Add(new Run() { Text = LoginInfo.wLineGrpCompCName, FontSize = 20, FontWeight = FontWeights.Bold });
            Paragraph _p = new Paragraph();
            _p.Inlines.Add(new Run() { Text = Lang.wTelbCustomerID + ": " + pTelbCustomerID + "\r\n" });
            _p.Inlines.Add(new Run() { Text = Lang.txtTelbCName + ": " + pCustCName + "\r\n" });
            _p.Inlines.Add(new Run() { Text = Lang.wExtNo + ": " + pExtNo + "\r\n" });

            rtbPrintContent = new RichTextBox();
            FlowDocument myFlowDoc = new FlowDocument();
            myFlowDoc.Blocks.Add(_pHeader);
            myFlowDoc.Blocks.Add(_p);
            rtbPrintContent.Document = myFlowDoc;

            string richTextData = "";
            richTextData += LoginInfo.wLineGrpCompCName + "\r\n";
            richTextData += Lang.wTelbCustomerID + ": " + pTelbCustomerID + "\r\n";
            richTextData += Lang.txtTelbCName + ": " + pCustCName + "\r\n";
            richTextData += Lang.wExtNo + ": " + pExtNo + "\r\n";

            rtbPrintContenttxt = richTextData;
            BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);
        }

        public void PrintSlipAction() {
            try {
                BasePrintSlip(Application.Current.Windows[0].Content, "richTextPrint", "Rolling Slip", LoginInfo.wPrinterRolling);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoPrinterSettingNotFound);
            }
        }

        private void OnReserved(GetCustomerTelebetTran_TelebetResult _Result) {
            __TelbOption = TelbOption.Reserve;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.TELBAPPROVALDTL);
                if (base.UpdateUserRid == null || base.UpdateUserRid == 0) _Result.wIsReserved = "N";


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                _Result.wIsReserved = "N";
            }
        }

        private void OnRejectData(GetCustomerTelebetTran_TelebetResult _Result) {
            __TelbOption = TelbOption.Reject;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.TELBAPPROVALDTL);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnApproveData(GetCustomerTelebetTran_TelebetResult _Result, string pFlowCd) {
            if (_Result.wStatus == 'A') {

                if (pFlowCd == "Telebet") {
                    __TelbOption = TelbOption.APlayBuyChip;
                } else {
                    __TelbOption = TelbOption.BPlayBuyChip;
                }
                try {
                    Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFlowCd = pFlowCd }, ViewModelCode.TELBAPPROVALDTL);

                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgCustStatusTerminated);
            }
        }

        private void SelectionChangedData(GetCustomerTelebetLog_TelebetResult pRecord) {
            _SelectedResult = pRecord;
        }

        private void PopupCommand(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();

            if (_pPage == "ExtNoOnClick") {
                long _pRowID = (long)(pValue as object[])[1];
                GetCustomerTelebetLog_TelebetResult pRecord = new GetCustomerTelebetLog_TelebetResult();
                pRecord = CustomerLoginTelebetLogResult.Where(w => w.RowID == _pRowID).FirstOrDefault();
                if (pRecord != null) {
                    Model.TelebetCustLogDtlModel _param = new Model.TelebetCustLogDtlModel() {
                        wTelbCustomerID = pRecord.wTelbCustomerID,
                        wCustCName = pRecord.wCustCName,
                        wExtNo = pRecord.wExtNo,
                        wTel = pRecord.wTelSMS,
                        wAgentCode_Display = pRecord.wAgentCode_Display
                    };
                    Check_ActionCodeProcess("SEARCH", _param, ViewModelCode.TELBAPPROVALDTL);
                }
            }
        }

        private void OnRejectReserveRollingCommand(GetCustomerTelebetReservation_TelebetResult pRecord) {
            __TelbOption = TelbOption.RejectReserveRolling;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord }, ViewModelCode.TELBAPPROVALDTL);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnApproveBuyChipOnceCommand(GetCustomerTelebetReservation_TelebetResult pRecord) {
            CreatePopup(typeof(TelbOneTimeView), "", new ModelBase() {
                bRowID = pRecord.RowID,
                bData = pRecord,
                bFunctionCd = ViewModelCode.TELBONETIME,
            }, true, ActionType.EDIT);

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            GetCustomerTelebetTran_TelebetResult _Result = new GetCustomerTelebetTran_TelebetResult();
            GetCustomerTelebetReservation_TelebetResult _reserveRollingResult = new GetCustomerTelebetReservation_TelebetResult();

            long _telebetLogRid = 0;
            if (pParam is Model.TelebetCustLogDtlModel) {
                //Popup Telphone number
                CreatePopup(typeof(View.Popup.PopupTelebetCustLogDtlView), ViewModelCode.TELEBETCUSTLOGDTL, pParam);
            } else {
                if (pParam.bData is GetCustomerTelebetTran_TelebetResult) {
                    _Result = (GetCustomerTelebetTran_TelebetResult)pParam.bData;
                    _telebetLogRid = _Result.RowID ?? 0;
                } else if (pParam.bData is GetCustomerTelebetReservation_TelebetResult) {
                    _reserveRollingResult = (GetCustomerTelebetReservation_TelebetResult)pParam.bData;
                    _telebetLogRid = _reserveRollingResult.RowID;
                }



                if (__TelbOption == TelbOption.RejectReserveRolling) {
                    if (_reserveRollingResult != null) {
                        _repository.RejectReserveRolling(
                                        new RejectReserveRollingRt() {
                                            pCustomerID = _reserveRollingResult.wTelbCustomerID,
                                            pRolling = _reserveRollingResult.wRolling,
                                            pCurrCode = _reserveRollingResult.wTelbCurrCode,
                                            pActivationDt = _reserveRollingResult.wActivationDt,
                                            pCompNo = LoginInfo.wCompNo,
                                            pCageCodeIn = LoginInfo.wCageCodeIn,
                                            pTelSMS = _reserveRollingResult.wTelSMS,
                                            pRowID = _reserveRollingResult.RowID,
                                            pRequestStatus = 'F',

                                        });
                        Run_ResetCommand();
                    }
                } else if (__TelbOption == TelbOption.Reserve) {
                    SetCustomerTelebetLogRp _SetCustomerTelebetLogRp = new TelebetService.SetCustomerTelebetLogRp();
                    _SetCustomerTelebetLogRp = _repository.SetCustomerTelebetLog(new SetCustomerTelebetLogRt {
                        pCompNo = LoginInfo.wCompNo,
                        pTelebetRid = _telebetLogRid,
                        pUpdBy = base.UpdateUserRid ?? 0

                    });
                    Run_ResetCommand();

                } else {
                    if (string.IsNullOrEmpty(_Result.wExtNo)) {
                        _repository.UpdateTelebetExtNo(
                                    new UpdateTelebetExtNoRt {
                                        pTelbCustId = _Result.wTelbCustomerID,
                                        pRollTranID = _Result.wRollTranID,
                                        pCompNo = LoginInfo.wCompNo,
                                        pCageCodeIn = LoginInfo.wCageCodeIn,
                                        pTelSMS = _Result.wTelSMS,
                                        pUpdBy = __TelbOption == TelbOption.Reject ? 0 : base.UpdateUserRid ?? 0
                                    });

                        ShowMessage(DialogType.Information, Lang.glabal_msgRetryPhoneMapping);
                        LoadData();
                    } else if (_Result.wSessionID <= 0) {
                        _repository.CallPreFundInRequest(
                                    new CallPreFundInRequestRt {
                                        pTelbCustId = _Result.wTelbCustomerID,
                                        pCompNo = LoginInfo.wCompNo,
                                        pCageCodeIn = LoginInfo.wCageCodeIn,
                                        pRequestID = _Result.RowID ?? 0,
                                        pRolling = _Result.wRolling ?? 0,
                                        pCurrCode = _Result.wTelbCurrCode,
                                        pExtNo = _Result.wExtNo,
                                        pTel = _Result.wTelSMS,
                                        pUpdBy = base.UpdateUserRid ?? 0,
                                        pReservationRid = _Result.wReservationRid,
                                        pIsVoiceCall = _Result.wIsVoiceCall
                                    });

                        ShowMessage(DialogType.Information, Lang.msgSystemBusy);
                        LoadData();
                    } else {
                        LockCustomerTelebetRequestRp _lockCustomerTelebetRequestRp = new LockCustomerTelebetRequestRp();
                        _lockCustomerTelebetRequestRp = _repository.LockCustomerTelebetRequest(new LockCustomerTelebetRequestRt {
                            pCompNo = LoginInfo.wCompNo,
                            pTelebetRid = _telebetLogRid,
                            pUpdBy = base.UpdateUserRid ?? 0,
                            pReservedBy = __TelbOption == TelbOption.Reject ? 0 : base.UpdateUserRid ?? 0
                        });
                        if (_lockCustomerTelebetRequestRp.pResult) {
                            if (__TelbOption == TelbOption.Reject) {
                                if (_Result.wInProgress == 'N') {
                                    long? _SessionID = _Result.wSessionID;
                                    _repository.UpdateTelbStatus(
                                        new UpdateTelbStatusRt {
                                            pCompNo = LoginInfo.wCompNo,
                                            pCageCodeIn = LoginInfo.wCageCodeIn,
                                            pLogType = _Result.wType,
                                            pTelebetRid = _Result.RowID ?? 0,
                                            pOperateType = "CAGE",
                                            pTelbCustId = _Result.wTelbCustomerID,
                                            pSessionID = _Result.wSessionID,
                                            pRollTranID = _Result.wRollTranID,
                                            pRolling = _Result.wRolling,
                                            pRtnStatus = 'F',
                                            pRtnResponse = "",
                                            pUpdBy = base.UpdateUserRid ?? 0,
                                            pCurrCode = _Result.wTelbCurrCode,
                                            pExtNo = _Result.wExtNo,
                                            pTelSMS = _Result.wTelSMS,
                                            pIsVoiceCall = _Result.wIsVoiceCall//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y
                                        });
                                    Run_ResetCommand();
                                } else {
                                    ShowMessage(DialogType.Error, Lang.msgRequestInProgress);
                                }
                            } else if (__TelbOption == TelbOption.APlayBuyChip || __TelbOption == TelbOption.BPlayBuyChip || __TelbOption == TelbOption.GroupMarker) {
                                CallFundInReadyFastStartRp _fastStartRp = new CallFundInReadyFastStartRp();

                                if ((_Result.wType == "BUYCHIP" || _Result.wType == "ADDCAPITAL") && _Result.wRolling > 0) {
                                    _fastStartRp = _repository.CallFundInReadyFastStart(
                                        new CallFundInReadyFastStartRt {
                                            pTelbCustId = _Result.wTelbCustomerID,
                                            pRollTranID = _Result.wRollTranID ?? -1,
                                            pRtnStatus = 'S',
                                            pRolling = _Result.wRolling ?? 0,
                                            pRequestID = _Result.RowID ?? 0,
                                            pCurrCode = _Result.wTelbCurrCode,
                                            pUpdBy = base.UpdateUserRid ?? 0
                                        });
                                    if (_fastStartRp.pRtnCode != "0001") {
                                        ShowMessage(DialogType.Information, Lang.msgSystemBusy);
                                        LoadData();
                                        return;
                                    }

                                } else if (_Result.wType == "BUYCHIPONCE" && _Result.wRolling > 0) {
                                    _repository.CallPreFundInFastStart(
                                        new CallPreFundInFastStartRt {
                                            pTelbCustId = _Result.wTelbCustomerID,
                                            pCompNo = LoginInfo.wCompNo,
                                            pCageCodeIn = LoginInfo.wCageCodeIn,
                                            pRequestID = _Result.RowID ?? 0,
                                            pRolling = _Result.wRolling ?? 0,
                                            pCurrCode = _Result.wTelbCurrCode,
                                            pExtNo = _Result.wExtNo,
                                            pTel = _Result.wTelSMS,
                                            pSessionID = _Result.wSessionID ?? -1
                                        });
                                }

                                if (__TelbOption == TelbOption.GroupMarker) {
                                    CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.GroupMarkerInfoView", "GROUP_MARKER_INFO", new TelebetGroupMarkerModel {
                                        bFlowCd = "TelbGroupMarker",
                                        bAgentCodeIn = _Result.wAgentCodeIn,
                                        pTelebetSessionID = _Result.wSessionID ?? 0,
                                        pTelebetRid = _Result.RowID ?? 0,
                                        pTelbType = _Result.wType,
                                        pTelbCustomerID = _Result.wCustomerID,
                                        pExtNo = _Result.wExtNo,
                                        pCreditType = _Result.wTelbCreditType,
                                        pAmount = _Result.wRolling ?? 0
                                    }, true, ActionType.NONE, false);
                                } else {
                                    CreateFlowPopup(
                                    typeof(View.TelbEmptyPageView).Module.Name,
                                    typeof(View.TelbEmptyPageView).FullName,
                                    ViewModelCode.TELBAPPROVALDTL,
                                    new FlowModel() {
                                        bFlowCd = pParam.bFlowCd,
                                        pTelebetRowID = _Result.RowID ?? 0,
                                        pTelbSessionID = (_Result.wSessionID < 0 ? "T" : "") + Math.Abs(_Result.wSessionID ?? 1).ToString() + "_" + _Result.RowID.ToString(),
                                        pSessionID = _Result.wSessionID ?? 0,
                                        bActionType = ActionType.NONE,
                                        pCapitalType = _Result.wCapitalType,
                                        pCapLimit = _Result.wCapLimit ?? 'N',
                                        pTelbCreditType = _Result.wTelbCreditType,
                                        pTelbNotifyAgent = _Result.wTelbNotifyAgent,
                                        pBPlayRollSource = _Result.wRollSource
                                    },
                                    new ModelBase() { }, ActionType.NONE
                                 );
                                }
                            }
                            LoadData();
                        } else {
                            if (_Result.wUpdby != base.UpdateUserRid) {
                                ShowMessage(DialogType.Error, Lang.msgDifferentUpdBy);
                            } else {
                                ShowMessage(DialogType.Error, Lang.msgRequestInProgress);
                            }
                        }
                    }

                }
            }
        }




        private void RegisterMessage() {
            //Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Unregister<UpdateCustomerTelebetLogMessage>(this, OnUpdateCustomerTelebetLogMessage);

            //Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Register<UpdateCustomerTelebetLogMessage>(this, OnUpdateCustomerTelebetLogMessage);
        }

        //private void OnUpdateCountMessage(UpdateCountMessage pMsg) {
        //    if (pMsg.Type == Share.Global.Constants.SignalRCode.CustTelB_ROLLING) {
        //        LoadData();
        //    }
        //}

        private void OnUpdateCustomerTelebetLogMessage(UpdateCustomerTelebetLogMessage pMessage) {
            LoadData();
        }
        #endregion
    }
}
