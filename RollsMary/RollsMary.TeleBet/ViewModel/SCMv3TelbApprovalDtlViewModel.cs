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
            if (SysInfo.GetLoginInfoSysParam("SCMV3_SHOW_EASYBET_COMPLST", "").Split(',').Contains(LoginInfo.wCompNo.ToString())) {//R#56462,OP#25694,好E投部分需要處理所有Request 都到菲律賓中央確認,所以暫時E城出碼部分只有菲律賓中央確認可以顯示
                IsShowEasyBet = true;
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
                if (_Result.ChipType == "A") {
                    __TelbOption = TelbOption.APlayBuyChip;
                } else if (_Result.ChipType == "B") {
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

        private async void CallPropsChipComplete(GetTelebetPropsChipTranListRequestResult pData, bool pIsUpdateSysStatus, bool pReLoad = false , bool isApprove = false ) {
            if (pData != null) {
                GetTelebetPropsChipTranListRequestResult _requestResult = pData;

                try {
                    IsBusy = true;
                    CallPropsChipCompleteRt __fundInCompleteRt = new CallPropsChipCompleteRt {
                        pExternalFundInOutId = _requestResult.RowID,
                        pFundInOutId = (long)_requestResult.RefRID,
                        pIsApproved = isApprove,
                        pUpdBy = base.UpdateUserRid ?? 0
                    };

                    CallPropsChipCompleteRp _fundInCompleteRp = await _repository.CallPropsChipCompleteAsync(__fundInCompleteRt);
                    if (_fundInCompleteRp.msg == "OK") {
                        if (pReLoad) {
                            LoadData();
                        } else {
                            //_requestResult.ResponseStatus = 'S';//call api 成功之後不可以再選擇不批准
                            //LoadData();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _fundInCompleteRp.msg);
                    }
                } finally {
                    IsBusy = false;
                    LoadData();
                }
            }
        }

        public override async void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam.bData is GetTelebetPropsChipTranListRequestResult) {
                GetTelebetPropsChipTranListRequestResult _RequestResult = pParam.bData as GetTelebetPropsChipTranListRequestResult;

                if (_RequestResult.SysStatus == 'I') {
                    //reject 
                    if (__TelbOption == TelbOption.Reject) {
                        CallPropsChipComplete(_RequestResult, true, true,false);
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
                                var _rp2 = await _repository.GetTelebetPropsChipTranListByRowIDAsync(new GetTelebetPropsChipTranListByRowIDRt { pRowID = _RequestResult.RowID });
                                if (_rp2.wLst.FirstOrDefault().SysStatus =='S') {
                                    CallPropsChipComplete(_RequestResult, true, true, true);
                                }

                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                            }

                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                        }
                    }
                }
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
                        }else {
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
