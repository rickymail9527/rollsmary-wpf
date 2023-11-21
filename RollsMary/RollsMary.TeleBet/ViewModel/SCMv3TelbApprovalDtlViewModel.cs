using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using RollsMary.TeleBet.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Threading;


namespace RollsMary.TeleBet.ViewModel {
    public class SCMv3TelbApprovalDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SCMv3TelbApprovalDtlViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        private bool __InLoading = false;
        private long? __UpdateAuthRid;
        #endregion private properties

        #region Constructor
        public SCMv3TelbApprovalDtlViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetTelebetTranFundInRequestResult> _TelebetTranFundInRequestResult;
        public ObservableCollection<GetTelebetTranFundInRequestResult> TelebetTranFundInRequestResult {
            get { return _TelebetTranFundInRequestResult; }
            set { Set(() => TelebetTranFundInRequestResult, ref _TelebetTranFundInRequestResult, value); }
        }

        private ObservableCollection<GetTelebetTranFundInRequestResult> _EasyBetTranFundInRequestResult;
        public ObservableCollection<GetTelebetTranFundInRequestResult> EasyBetTranFundInRequestResult {
            get { return _EasyBetTranFundInRequestResult; }
            set { Set(() => EasyBetTranFundInRequestResult, ref _EasyBetTranFundInRequestResult, value); }
        }

        private ObservableCollection<GetTelebetPropsChipTranListRequestResult> _TelebetPropsChipTranLstRequestResult;
        public ObservableCollection<GetTelebetPropsChipTranListRequestResult> TelebetPropsChipTranLstRequestResult {
            get { return _TelebetPropsChipTranLstRequestResult; }
            set { Set(() => TelebetPropsChipTranLstRequestResult, ref _TelebetPropsChipTranLstRequestResult, value); }
        }

        public bool VisCounterDtl {
            get { return !IsFlow; }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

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

        private bool _IsEasyBusy;
        public bool IsEasyBusy { get { return _IsEasyBusy; } set { Set(() => IsEasyBusy, ref _IsEasyBusy, value); } }

        private bool _IsShowEasyBet;
        public bool IsShowEasyBet { get { return _IsShowEasyBet; } set { Set(() => IsShowEasyBet, ref _IsShowEasyBet, value); } }
        #endregion

        #region Command
        private ICommand _ReserveCommand;
        public ICommand ReserveCommand {
            get {
                if (_ReserveCommand == null) {
                    _ReserveCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => OnReserved(param));
                }
                return _ReserveCommand;
            }
        }

        private ICommand _ReserveTelebetPropsChipCommand;
        public ICommand ReserveTelebetPropsChipCommand {
            get {
                if (_ReserveTelebetPropsChipCommand == null) {
                    _ReserveTelebetPropsChipCommand = new RelayCommand<GetTelebetPropsChipTranListRequestResult>((param) => OnReserveTelebetPropsChip(param));
                }
                return _ReserveTelebetPropsChipCommand;
            }
        }


        private ICommand _RejectCommand;
        public ICommand RejectCommand {
            get {
                if (_RejectCommand == null) {
                    _RejectCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => OnRejectData(param));
                }
                return _RejectCommand;
            }
        }

        private ICommand _ApproveCommand;
        public ICommand ApproveCommand {
            get {
                if (_ApproveCommand == null) {
                    _ApproveCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => OnApproveData(param));
                }
                return _ApproveCommand;
            }
        }

        private ICommand _PrintTelebetTranCommand;
        public ICommand PrintTelebetTranCommand {
            get {
                if (_PrintTelebetTranCommand == null) {
                    _PrintTelebetTranCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => PrintTelebetTranData(param));
                }
                return _PrintTelebetTranCommand;
            }
        }

        private ICommand _Call_GroupMarkerInfoCommand;
        public ICommand Call_GroupMarkerInfoCommand {
            get {
                if (_Call_GroupMarkerInfoCommand == null) {
                    _Call_GroupMarkerInfoCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => Call_GroupMarkerInfo(param));
                }
                return _Call_GroupMarkerInfoCommand;
            }
        }

        private ICommand _EasyBetRejectCommand;
        public ICommand EasyBetRejectCommand {
            get {
                if (_EasyBetRejectCommand == null) {
                    _EasyBetRejectCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => OnEasyBetRejectData(param));
                }
                return _EasyBetRejectCommand;
            }
        }

        private ICommand _EasyBetApproveCommand;
        public ICommand EasyBetApproveCommand {
            get {
                if (_EasyBetApproveCommand == null) {
                    _EasyBetApproveCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => OnEasyBetApproveData(param));
                }
                return _EasyBetApproveCommand;
            }
        }

        private ICommand _Reject_TeletbetPropsChip_Command;
        public ICommand Reject_TeletbetPropsChip_Command {
            get {
                if (_Reject_TeletbetPropsChip_Command == null) {
                    _Reject_TeletbetPropsChip_Command = new RelayCommand<GetTelebetPropsChipTranListRequestResult>((param) => OnRejectData_TeletbetPropsChip(param));
                }
                return _Reject_TeletbetPropsChip_Command;
            }
        }

        private ICommand _Approve_TeletbetPropsChip_Command;
        public ICommand Approve_TeletbetPropsChip_Command {
            get {
                if (_Approve_TeletbetPropsChip_Command == null) {
                    _Approve_TeletbetPropsChip_Command = new RelayCommand<GetTelebetPropsChipTranListRequestResult>((param) => OnApproveData_TeletbetPropsChip(param));
                }
                return _Approve_TeletbetPropsChip_Command;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SCMV3TELBAPPROVALDTL;
            ModuleTitle = Lang.typeSCMV3TELBAPPROVALDTL_Core;
            TitleName = Lang.typeSCMV3TELBAPPROVALDTL_Core;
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
            }
            IsShowEasyBet = false;//20190409 fix 從菲律賓中央轉場到晨麗2 晨麗2顯示好E投部分的bug
                                  //  if (SysInfo.GetLoginInfoSysParam("SCMV3_SHOW_EASYBET_COMPLST", "").Split(',').Contains(LoginInfo.wCompNo.ToString())) {//R#56462,OP#25694,好E投部分需要處理所有Request 都到菲律賓中央確認,所以暫時E城出碼部分只有菲律賓中央確認可以顯示
                                  //        IsShowEasyBet = true;
                                  //  }
            LoadData();
            base.Preload();
        }

        public override void Run_ResetCommand() {
            //Run_Base_Command(CommandLst.SearchCommand);
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_PrintCommand() {
            //OnPrintCheckInData();
            return base.Before_PrintCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success && pFunctionCd == "TRANSFERCENTRE") {
                __UpdateAuthRid = ((TransferCentreModel)pRtn).pTM.wAuthBy;
            } else if (pRtnType == PopupResultType.Success) {
                Run_ResetCommand();
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region private function
        private void LoadData() {
            try {
                if (!__InLoading) {
                    __InLoading = true;
                    if (!IsFlow) {
                        LoadRequestList();
                    }

                    __InLoading = false;
                }
            } catch (Exception ex) {
                throw ex;
            }
        }

        private async void LoadRequestList() {
            //telebetpropschip list
            IsBusy = true;
            GetTelebetPropsChipTranListRequestRt objTPCHTRList_Request = new GetTelebetPropsChipTranListRequestRt();
            GetTelebetPropsChipTranListRequestRp objTPCHTRList_Response = new GetTelebetPropsChipTranListRequestRp();
            objTPCHTRList_Request.pCompNo = LoginInfo.wCompNo;
            objTPCHTRList_Request.pCageCodeIn = LoginInfo.wCageCodeIn;

            objTPCHTRList_Response = await _repository.GetTelebetPropsChipTranListRequestAsync(objTPCHTRList_Request);
            if (objTPCHTRList_Response.msg == "OK") {
                TelebetPropsChipTranLstRequestResult = new ObservableCollection<GetTelebetPropsChipTranListRequestResult>(objTPCHTRList_Response.wLst);


                TelebetPropsChipTranLstRequestResult.Where(r => (r.CanClickRejectButton.Equals("Y")))
                                .ToList()
                                .ForEach(r => r.IsShowRejectButton = true);
            }
            IsBusy = false;

            // Current request record.
            IsBusy = true;
            GetTelebetTranFundInRequestRt _rt = new GetTelebetTranFundInRequestRt();
            _rt.pCompNo = LoginInfo.wCompNo;
            _rt.pCageCodeIn = LoginInfo.wCageCodeIn;

            GetTelebetTranFundInRequestRp _rp = await _repository.GetTelebetTranFundInRequestAsync(_rt);
            if (_rp.msg == "OK") {
                await Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                    if (_rp.wRecordCount > 0) {

                        if (_rp.wLst.Count(obj => obj.TelbTranVer == 1) > 0) {
                            TelebetTranFundInRequestResult = new ObservableCollection<GetTelebetTranFundInRequestResult>(_rp.wLst.Where(obj => obj.TelbTranVer == 1));
                        } else {
                            TelebetTranFundInRequestResult?.Clear();
                        }

                        if (_rp.wLst.Count(obj => obj.TelbTranVer == 2) > 0) {
                            EasyBetTranFundInRequestResult = new ObservableCollection<GetTelebetTranFundInRequestResult>(_rp.wLst.Where(obj => obj.TelbTranVer == 2));
                        } else {
                            EasyBetTranFundInRequestResult?.Clear();
                        }
                    } else {
                        TelebetTranFundInRequestResult?.Clear();
                        EasyBetTranFundInRequestResult?.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                );

                IsBusy = false;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                IsBusy = false;
            }
        }

        private void Call_GroupMarkerInfo(GetTelebetTranFundInRequestResult pData) {
            //__TelbOption = TelbOption.GroupMarker;
            //try {
            //    Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pData }, ViewModelCode.SCMV3TELBAPPROVALDTL);

            //} catch (Exception _ex) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            //}
        }

        private void PrintTelebetTranData(GetTelebetTranFundInRequestResult pData) {
            //if (pData.wInProgress == 'Y') {
            //    PrintCheckInData(pData.wTelbCustomerID, pData.wCustCName, (pData.wExtNo ?? ""));
            //} else {
            //    ShowMessage(DialogType.Information, Lang.global_msgBuyChipRequestNotReady);
            //    LoadData();
            //}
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
        private void OnReserveTelebetPropsChip(GetTelebetPropsChipTranListRequestResult _Result) {
            __TelbOption = TelbOption.Reserve;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);
                if (base.UpdateUserRid == null || base.UpdateUserRid == 0) _Result.IsReserved = "N";


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                _Result.IsReserved = "N";
            }
        }

        private void OnReserved(GetTelebetTranFundInRequestResult _Result) {
            __TelbOption = TelbOption.Reserve;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);
                if (base.UpdateUserRid == null || base.UpdateUserRid == 0) _Result.IsReserved = "N";


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                _Result.IsReserved = "N";
            }
        }

        private void OnRejectData(GetTelebetTranFundInRequestResult _Result) {
            __TelbOption = TelbOption.Reject;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnApproveData(GetTelebetTranFundInRequestResult _Result) {
            if (_Result.CustStatus == 'A') {
                if (_Result.ChipType == "AB") {
                    __TelbOption = TelbOption.APlayBuyChip;
                } else if (_Result.ChipType == "SECRET") {
                    __TelbOption = TelbOption.BPlayBuyChip;
                } else if (_Result.ChipType == "EG") {
                    __TelbOption = TelbOption.GroupMarker;
                } else {
                    ShowMessage(DialogType.Caution, Lang.global_msgErrPleaseSelectANumberOrBNumber);
                    return;
                }

                try {
                    Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);

                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgCustStatusTerminated);
            }
        }

        private void OnRejectData_TeletbetPropsChip(GetTelebetPropsChipTranListRequestResult _Result) {
            if (_Result.SysStatus == 'I') {
                __TelbOption = TelbOption.Reject;
                try {
                    Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);

                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgCustStatusTerminated);
            }
        }

        private void OnApproveData_TeletbetPropsChip(GetTelebetPropsChipTranListRequestResult _Result) {
            if (_Result.SysStatus == 'I') {
                __TelbOption = TelbOption.ATELEBETPROPSCHIP;
                try {
                    Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);

                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgCustStatusTerminated);
            }
        }

        private async void CallPropsChipComplete(GetTelebetPropsChipTranListRequestResult pData, bool pIsUpdateSysStatus, bool pReLoad = false, bool isApprove = false) {
            if (pData != null) {
                GetTelebetPropsChipTranListRequestResult _requestResult = pData;

                try {
                    IsBusy = true;
                    CallPropsChipCompleteRt __fundInCompleteRt = new CallPropsChipCompleteRt();
                    __fundInCompleteRt.externalFundInOutId = _requestResult.RowID;
                    __fundInCompleteRt.fundInOutId = (long)_requestResult.RefRID;
                    __fundInCompleteRt.isApproved = isApprove;
                    __fundInCompleteRt.pUpdBy = base.UpdateUserRid ?? 0;

                    CallPropsChipCompleteRp _fundInCompleteRp = await _repository.CallPropsChipCompleteAsync(__fundInCompleteRt);
                    if (_fundInCompleteRp.msg != "OK") {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _fundInCompleteRp.msg);
                    }
                } finally {
                    IsBusy = false;
                }

                try {
                    LoadData();
                } catch (Exception ex) {
                }
            }
        }

        public override async void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam.bData is GetTelebetPropsChipTranListRequestResult) {
                GetTelebetPropsChipTranListRequestResult _RequestResult = pParam.bData as GetTelebetPropsChipTranListRequestResult;

                if (_RequestResult.ReservedBy > 0 && _RequestResult.ReservedBy != (base.UpdateUserRid ?? 0)) {
                    ShowMessage(DialogType.Error, Lang.msgDifferentUpdBy);
                    return;
                }
                if (_RequestResult.IsReserved == "N" && __TelbOption == TelbOption.ATELEBETPROPSCHIP) {
                    SetTelebetPropsChipTranRt SetTelebetPropsChipTranRt = new SetTelebetPropsChipTranRt() { };
                    TelebetPropsChipTran item = new TelebetPropsChipTran() { RecordState = "U", RowID = _RequestResult.RowID, UpdBy = base.UpdateUserRid ?? 0, ReservedBy = base.UpdateUserRid ?? 0 };
                    SetTelebetPropsChipTranRt.pData = item;
                    SetTelebetPropsChipTranRt.bActionType = 'U';
                    SetTelebetPropsChipTranRp SetTelebetPropsChipTranRp = await _repository.SetTelebetPropsChipTran(SetTelebetPropsChipTranRt);
                    if (SetTelebetPropsChipTranRp.msg == "OK") {
                        _RequestResult.IsReserved = "Y";
                        _RequestResult.ReservedBy = base.UpdateUserRid ?? 0;
                    } else {
                        ShowMessage(DialogType.Error, SetTelebetPropsChipTranRp.msg);
                        return;
                    }
                }

                if (_RequestResult.SysStatus == 'I') {
                    //reject 
                    if (__TelbOption == TelbOption.Reject) {
                        CallPropsChipComplete(_RequestResult, true, true, false);
                    }

                    //approve
                    if (__TelbOption == TelbOption.ATELEBETPROPSCHIP) {
                        var _rp = await _repository.GetTelebetPropsChipTranListByRowIDAsync(new GetTelebetPropsChipTranListByRowIDRt { pRowID = _RequestResult.RowID });
                        if (_rp.msg == "OK") {
                            if (_rp.wLst.Length > 0) {

                                CreateFlowPopup(
                                    typeof(SCMv3TelebetPropsChipTranDtlView).Module.Name
                                    , typeof(SCMv3TelebetPropsChipTranDtlView).FullName
                                    , ViewModelCode.SCMV3TELEBETPROPSCHIPTRANDTL
                                    , new FlowModel() {
                                        bFlowCd = "SCMv3_PropsChip"
                                        , pPropsChipRowID = _RequestResult.RowID
                                        , bActionType = ActionType.EDIT
                                    }
                                    , new Model.SCMv3TelbApprovalTelebetPropChips_Model() {
                                        wRowID = _RequestResult.RowID,
                                        bFlowCd = "SCMv3_PropsChip",
                                        bData = _rp.wLst.FirstOrDefault()
                                    }
                                    , ActionType.EDIT);

                                //checking system status is updated.
                                var _rp2 = _repository.GetTelebetPropsChipTranListByRowID(new GetTelebetPropsChipTranListByRowIDRt { pRowID = _RequestResult.RowID });
                                if (_rp2.wLst.FirstOrDefault().SysStatus == 'S') {
                                    CallPropsChipComplete(_RequestResult, true, true, true);
                                }

                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                            }

                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                        }
                    }
                    //SetTelebetPropsChipTran
                }

            } else if (pParam.bData is GetTelebetTranFundInRequestResult) {
                GetTelebetTranFundInRequestResult _fundInRequestResult = pParam.bData as GetTelebetTranFundInRequestResult;

                if (_fundInRequestResult.ReservedBy > 0 && _fundInRequestResult.ReservedBy != (base.UpdateUserRid ?? 0)) {
                    ShowMessage(DialogType.Error, Lang.msgDifferentUpdBy);
                    return;
                }
                //019-03-19 Mary問題PART8.docx->2.按完確認，自動幫我tick 跟進中
                if (_fundInRequestResult.IsReserved == "N" && (__TelbOption == TelbOption.APlayBuyChip || __TelbOption == TelbOption.BPlayBuyChip)) {
                    SCMv3_SetTelebetTranDtlRp _SCMv3_SetTelebetTranDtlRp = await _repository.SCMv3_SetTelebetTranDtlAsync(new SCMv3_SetTelebetTranDtlRt {
                        pTelebetTranDtlRID = _fundInRequestResult.RowID,
                        pUpdBy = base.UpdateUserRid ?? 0
                    });
                    if (_SCMv3_SetTelebetTranDtlRp.msg == "OK") {
                        _fundInRequestResult.IsReserved = "Y";
                        _fundInRequestResult.ReservedBy = base.UpdateUserRid ?? 0;
                    } else {
                        ShowMessage(DialogType.Error, _SCMv3_SetTelebetTranDtlRp.msg);
                        return;
                    }
                }

                if (_fundInRequestResult.TelbTranVer == 1) {
                    //電投確認，取消的時候要直接call api，確認的時候,放在綜合理財完全做完才call api
                    if (__TelbOption == TelbOption.Reject) {
                        CallFundInComplete(_fundInRequestResult, true, true);
                    }

                    if (__TelbOption == TelbOption.APlayBuyChip || __TelbOption == TelbOption.BPlayBuyChip) {
                        var _rp = await _repository.GetTelebetTranFundInRequestByRowIDAsync(new GetTelebetTranFundInRequestByRowIDRt { pTelebetTranDtlRowID = _fundInRequestResult.RowID });
                        if (_rp.msg == "OK") {
                            if (_rp.wLst.Length > 0) {
                                GetTelebetTranFundInRequestByRowIDResult _TelebetTranFundInRequestByRowIDResult = _rp.wLst.FirstOrDefault();
                                CreateFlowPopup(
                                    typeof(View.SCMv3TelbApprovalInfoView).Module.Name,
                                    typeof(View.SCMv3TelbApprovalInfoView).FullName,
                                    ViewModelCode.SCMV3TELBAPPROVALINFO,
                                    new FlowModel() {
                                        //bFlowCd = __TelbOption == TelbOption.APlayBuyChip ? "SCMv3_APlay" : "SCMv3_BPlay",
                                        bFlowCd = __TelbOption == TelbOption.APlayBuyChip ? "MTB_APlay" : "MTB_BPlay",
                                        pTelebetTranDtlRowID = _fundInRequestResult.RowID,
                                        pAgentCodeIn = "",
                                        bCompNo = LoginInfo.wCompNo,
                                        bCageCodeIn = LoginInfo.wCageCodeIn,
                                        bActionType = (!string.IsNullOrWhiteSpace(_TelebetTranFundInRequestByRowIDResult.ActionType) || !string.IsNullOrWhiteSpace(_TelebetTranFundInRequestByRowIDResult.CapitalType)) ? ActionType.EDIT : ActionType.INSERT,
                                        bData = _TelebetTranFundInRequestByRowIDResult,
                                        pCapitalType = _TelebetTranFundInRequestByRowIDResult.CapitalType,
                                        pCapLimit = _TelebetTranFundInRequestByRowIDResult.CapLimit ?? Char.MinValue,
                                        pRateType = _TelebetTranFundInRequestByRowIDResult.RateType ?? Char.MinValue,
                                        pBPlayRollSource = _TelebetTranFundInRequestByRowIDResult.RollSource,
                                        pBPlayRefNo = _TelebetTranFundInRequestByRowIDResult.BPlayRefNo,
                                        bType = _TelebetTranFundInRequestByRowIDResult.ActionType
                                    },
                                new Model.SCMv3TelbApprovalModel() {
                                    wTelebetTranDtlRowID = _fundInRequestResult.RowID,
                                    //bFlowCd = __TelbOption == TelbOption.APlayBuyChip ? "SCMv3_APlay" : "SCMv3_BPlay",
                                    bFlowCd = __TelbOption == TelbOption.APlayBuyChip ? "MTB_APlay" : "MTB_BPlay",
                                    bData = _TelebetTranFundInRequestByRowIDResult,
                                    RecType = _fundInRequestResult.RecType //2019-03-10 R#56560 修改 ：B數單加彩的話，讓Save Button可以按(按Save的作用是爲了跳過去，這個版面不做任何實質的Save)

                                }, ActionType.INSERT);
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                            }

                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                        }

                    }

                    if (__TelbOption == TelbOption.GroupMarker) {//R#56964,OP#26234,團M確認
                        IsBusy = true;
                        SCMv3_ActionExtGrpConfirmRt rt = new SCMv3_ActionExtGrpConfirmRt() {
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                            bMainCounter = LoginInfo.wCounterMain,
                            pTelebetTranDtlRID = _fundInRequestResult.RowID,
                            pUpdBy = UpdateUserRid ?? 0,
                            pAuthBy = __UpdateAuthRid ?? 0,
                            pTryRun = 'Y'
                        };

                        SCMv3_ActionExtGrpConfirmRp _rp = await _repository.SCMv3_ActionExtGrpConfirmAsync(rt);


                        if (_rp.msg == "OK") {
                            TransferCentreModel pTCM = new TransferCentreModel();
                            TransferModel pTM = new TransferModel() { wFuncCd = "SCMV3ACTIONEXTGRPCONFIRM" };
                            pTCM.pTM = pTM;
                            pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                            if (_rp.wLst != null)
                                _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>()));


                            bool rtn = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTransferCentreView), "SCMV3ACTIONEXTGRPCONFIRM", pTCM);

                            pTCM.pTM.wAuthBy = __UpdateAuthRid;

                            if (rtn) {
                                rt.pAuthBy = __UpdateAuthRid ?? 0;
                                rt.pTryRun = 'N';
                                SCMv3_ActionExtGrpConfirmRp _rp_Confirm = await _repository.SCMv3_ActionExtGrpConfirmAsync(rt);
                                if (_rp_Confirm.msg == "OK") {
                                    SendSCMv3BuyChipSMS(_fundInRequestResult.RowID);//需要發送買碼的SMS
                                    Run_ResetCommand();
                                    //IsBusy = false;//Run_ResetCommand這個裡面已經包含了IsBusy
                                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                } else {
                                    IsBusy = false;
                                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                                }

                            } else {
                                IsBusy = false;
                                ShowMessage(DialogType.Information, Lang.global_btnCancel);
                            }

                        } else {
                            IsBusy = false;
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                        }
                    }


                } else if (_fundInRequestResult.TelbTranVer == 2) {
                    if (__TelbOption == TelbOption.APlayBuyChip) {
                        var _rp = await _repository.GetTelebetTranFundInRequestByRowIDAsync(new GetTelebetTranFundInRequestByRowIDRt { pTelebetTranDtlRowID = _fundInRequestResult.RowID });
                        if (_rp.msg == "OK") {
                            if (_rp.wLst.Length > 0) {
                                GetTelebetTranFundInRequestByRowIDResult _TelebetTranFundInRequestByRowIDResult = _rp.wLst.FirstOrDefault();
                                CreateFlowPopup(
                                typeof(View.TelebetWalletTranDtlView).Module.Name,
                                typeof(View.TelebetWalletTranDtlView).FullName,
                                ViewModelCode.TELEBETWALLETTRANDTL,
                                new FlowModel() {
                                    //bFlowCd = "SCMv3_EasyBet", //2018-11-14 R#52752  SCM V3 
                                    bFlowCd = "MTBEasyBetRequest",
                                    pTelebetTranDtlRowID = _fundInRequestResult.RowID,
                                    pTelebetWalletRowID = _TelebetTranFundInRequestByRowIDResult.TelebetWalletTranRID ?? -1,
                                    pAgentCodeIn = string.Empty,
                                    bCompNo = LoginInfo.wCompNo,
                                    bCageCodeIn = LoginInfo.wCageCodeIn,
                                    bActionType = _TelebetTranFundInRequestByRowIDResult.TelebetWalletTranRID > 0 ? ActionType.EDIT : ActionType.INSERT
                                },
                                new Model.EasyBetWalletModel() { wTelebetWalletRowID = _rp.wLst[0].TelebetWalletTranRID ?? -1, bActionType = ActionType.INSERT, bRowID = -1, bData = _fundInRequestResult, bFlowCd = "MTBEasyBetRequest" },
                                ActionType.INSERT
                                );
                            }
                        }
                    }

                    //取消的時候,V1和V2可以直接call api，確認的時候需要分別流程走完之後再call api
                    if (__TelbOption == TelbOption.Reject) {
                        CallFundInComplete(_fundInRequestResult, true, true);
                    }
                }

                if (__TelbOption == TelbOption.Reserve) {
                    SCMv3_SetTelebetTranDtlRp _SCMv3_SetTelebetTranDtlRp = await _repository.SCMv3_SetTelebetTranDtlAsync(new SCMv3_SetTelebetTranDtlRt {
                        pTelebetTranDtlRID = _fundInRequestResult.RowID,
                        pUpdBy = base.UpdateUserRid ?? 0
                    });
                    if (_SCMv3_SetTelebetTranDtlRp.msg == "OK") {
                        Run_ResetCommand();
                    } else {
                        ShowMessage(DialogType.Error, _SCMv3_SetTelebetTranDtlRp.msg);
                    }
                }

                ////這裡隻是demo,需要傳參數的
                //if (__TelbOption == TelbOption.APlayBuyChip || __TelbOption == TelbOption.BPlayBuyChip || __TelbOption == TelbOption.Reject) {
                //    CallFundInComplete(_fundInRequestResult);
                //}
            }
        }

        private async void CallFundInComplete(GetTelebetTranFundInRequestResult pData, bool pIsUpdateSysStatus, bool pReLoad = false) {
            if (pData != null) {
                GetTelebetTranFundInRequestResult _requestResult = pData;

                try {
                    IsBusy = true;
                    CallFundInCompleteRt __fundInCompleteRt = new CallFundInCompleteRt {
                        pAdmissionId = _requestResult.AdmissionID,
                        pExternalFundInOutId = _requestResult.RowID,
                        pFundInOutId = _requestResult.RefRID,
                        pIsApproved = __TelbOption == TelbOption.Reject ? false : true,
                        pMmemberLogin = _requestResult.TelbCustomerID,
                        pAmount = _requestResult.Amount,
                        pIsUpdateSysStatus = pIsUpdateSysStatus,
                        pUpdBy = base.UpdateUserRid ?? 0
                    };
                    CallFundInCompleteRp _fundInCompleteRp = await _repository.CallFundInCompleteAsync(__fundInCompleteRt);
                    if (_fundInCompleteRp.msg == "OK") {
                        if (pReLoad) {
                            LoadData();
                        } else {
                            _requestResult.ResponseStatus = 'S';//call api 成功之後不可以再選擇不批准
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _fundInCompleteRp.msg);
                    }
                } finally {
                    IsBusy = false;
                }

            }
        }

        private void RegisterMessage() {
            Messenger.Default.Unregister<UpdateTelebetTranFundInRequestCountMessage>(this, OnUpdateTelebetTranFundInRequestCountMessage);

            Messenger.Default.Register<UpdateTelebetTranFundInRequestCountMessage>(this, OnUpdateTelebetTranFundInRequestCountMessage);
        }

        private void OnUpdateTelebetTranFundInRequestCountMessage(UpdateTelebetTranFundInRequestCountMessage pMessage) {
            LoadData();
        }

        private void OnEasyBetRejectData(GetTelebetTranFundInRequestResult _Result) {
            __TelbOption = TelbOption.Reject;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnEasyBetApproveData(GetTelebetTranFundInRequestResult _Result) {
            if (_Result.CustStatus == 'A') {
                __TelbOption = TelbOption.APlayBuyChip;
                try {
                    Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);

                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgCustStatusTerminated);
            }
        }

        private void SendSCMv3BuyChipSMS(long pTelebetTranDtlRowID) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.RowID = pTelebetTranDtlRowID;
            _smsModel.SMSType = SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }
        #endregion
    }
}
